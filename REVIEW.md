# Bugs to review

Everything that waits for a decision. Confirmed = a way to trigger the fault was traced in our code. Plausible = the faulty code is there, whether it can be reached was not settled.

## Confirmed bugs whose repair changes how the game plays (7)

### C0067. Sounds behind illusory walls are silent although the player can fly through

`arch/sdl/digi.c` digi_get_sound_loc, line 613 · wrong sound · normal play, 1.5 data · source: DXX-Redux, current code, DXX-Rebirth, current code

Not repaired: the original DOS Descent 1.5 behaves the same; making sounds pass illusory walls changes play (sounds give away secret areas) in a way a player of the original could call intended.

The sound path search passes only WID_RENDPAST_FLAG, and find_connected_distance tests WALL_IS_DOORWAY(...) & wid_flag. An illusory wall returns WID_ILLUSORY_WALL (3 = fly|render, no rendpast bit), so the search stops there and path_distance is -1: robots, energy centres and other sounds behind a fake wall are inaudible. This is the same in the original DOS 1.5 main/digi.c; Parallax changed it to WID_RENDPAST_FLAG+WID_FLY_FLAG in Descent 2's digiobj.c, and Rebirth/Redux carry that into D1. Closed doors (WID_WALL) still block with the fix.

Ours:
```c
path_distance = find_connected_distance(listener_pos, listener_seg, sound_pos, sound_seg, num_search_segs, WID_RENDPAST_FLAG );
```

Proposed repair:
```c
path_distance = find_connected_distance(listener_pos, listener_seg, sound_pos, sound_seg, num_search_segs, WID_RENDPAST_FLAG+WID_FLY_FLAG );
```

### C0097. Homing-missile robot out of sight fires from world origin instead of its gun

`main/ai.c` ai_do_actual_firing_stuff, line 2664 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth cce8acf90](https://github.com/dxx-rebirth/dxx-rebirth/commit/cce8acf9083c9b0ee721bc8884f423c7eed1ba66), [DXX-Redux d3d8d1dc9](https://github.com/dxx-redux/dxx-redux/commit/d3d8d1dc9ebdb2c3fc3244b4ad556f359a4dda1c)

Not repaired: Needs a design decision with visible play effect: either the boss and robot type 16 start firing homing missiles from beyond 200 units (real gun point) or their fire, reload and boss teleport timing changes (no shot).

do_ai_frame computes gun_point only when next_fire <= 0, dist_to_player < 200 units, n_guns != 0 and attack_type == 0; otherwise it zeroes it. The homing branch (player_visibility != 2) does not need visibility, so a homing robot with next_fire <= 0 and the player 200 units or more away passes the zero vector to ai_fire_laser_at_player. Laser_create_new_easy then casts a ray from the robot to world (0,0,0): normally it hits a wall and nothing is fired, but next_fire, the awareness event and (multiplayer) the robot fire message still happen; with a clear ray the missile appears at the origin and flies from there. The 1.5 pig has two such robots: robot type 16 (weapon 21) and the final boss, type 23 (weapon 28), both with homing_flag 1 and n_guns > 0 (read from DESCENT.PIG). In single player the branch is reached in state AIS_FIRE (ai.c:3485) when the player is not visible.

Ours:
```c
if ((ailp->next_fire <= 0) && (dist_to_player < F1_0*200) && (robptr->n_guns) && !(robptr->attack_type)) {
	calc_gun_point(&gun_point, obj, aip->CURRENT_GUN);
...
} else {
	vis_vec_pos = obj->pos;
	vm_vec_zero(&gun_point);
...
} else if (Weapon_info[Robot_info[obj->id].weapon_type].homing_flag == 1) {
...
		ai_fire_laser_at_player(obj, gun_point);
```

Proposed repair:
```c
			if (!ai_multiplayer_awareness(obj, ROBOT_FIRE_AGITATION))
				return;
			if ((gun_point->x == 0) && (gun_point->y == 0) && (gun_point->z == 0))
				calc_gun_point(gun_point, obj, aip->CURRENT_GUN);
			ai_fire_laser_at_player(obj, gun_point);
```

### C0193. Robots fly through the reactor

`main/collide.c` collide_robot_and_controlcen, line 1037 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth 3dd8b6011](https://github.com/dxx-rebirth/dxx-rebirth/commit/3dd8b60118093c19174336e458c144b924a59cae)

Not repaired: Robots passing through the reactor is how the original (and Descent 2's unchanged code) plays, and stopping them there changes robot movement in stock levels, so it is not a plain fault fix.

bump_one_object scales the direction by its third argument, here 0, so the force is a zero vector and the robot's velocity is unchanged (the direction also points towards the reactor). do_physics_sim (physics.c:990-994) then puts the reactor on the ignore list because the velocity did not change and retries the move, so the robot continues through the reactor model. Trigger: any robot that moves into the reactor in a reactor room. The reactor has no physics movement, so bump_two_objects would stop the robot.

Ours:
```c
if (obj1->type == OBJ_ROBOT) {
	vms_vector	hitvec;
	vm_vec_normalize_quick(vm_vec_sub(&hitvec, &obj2->pos, &obj1->pos));
	bump_one_object(obj1, &hitvec, 0);
```

Proposed repair:
```c
void collide_robot_and_controlcen( object * obj1, object * obj2, vms_vector *collision_point )
{
	bump_two_objects(obj1, obj2, 0);
}
```

### C0216. Idle ship wiggle grows with the frame rate and shrinks on slow machines

`main/controls.c` read_flying_controls, line 254 · wrong game behaviour · high frame rate · source: DXX-Rebirth, current code, DXX-Redux, current code

Not repaired: Scaling the wiggle by FrameTime needs a chosen reference frame rate, which changes the idle motion players knew at their own frame rate: a design decision.

Every frame fixmul(sin(GameTime), Player_ship->wiggle) is added to the player's velocity without scaling by FrameTime. The added velocity per second is therefore proportional to the number of frames per second, so the bobbing amplitude is about five times larger at the 150 fps limit than at 30 fps, and about a third at 10 fps (m68k). Drag in the physics is FrameTime scaled and does not compensate.

Ours:
```c
if (obj->mtype.phys_info.flags & PF_WIGGLE) {
	fix swiggle;
	fix_fastsincos(GameTime, &swiggle, NULL);
	vm_vec_scale_add2(&obj->mtype.phys_info.velocity,&obj->orient.uvec,fixmul(swiggle,Player_ship->wiggle));
}
```

Proposed repair:
```c
fix_fastsincos(GameTime, &swiggle, NULL);
if (FrameTime < F1_0)	//tuned for 30 fps
	swiggle = fixmul(swiggle*30, FrameTime);
vm_vec_scale_add2(&obj->mtype.phys_info.velocity,&obj->orient.uvec,fixmul(swiggle,Player_ship->wiggle));
```

### C0298. Demo playback ends invulnerability 15 s early with an extra 'off' sound

`main/game.c` do_invulnerable_stuff, line 1627 · wrong sound · demo file · source: [DXX-Redux 8477f052b](https://github.com/dxx-redux/dxx-redux/commit/8477f052b0bab88bb3e27f56fec72d446ade8188)

Not repaired: The fault does not occur here: newdemo_playback_one_frame() sets invulnerable_time to GameTime - INVULNERABLE_TIME_MAX/2 at every playback frame, and a 19 s playback with invulnerability on never reached the toggle in do_invulnerable_stuff().

do_invulnerable_stuff runs every frame also during playback. When the demo turns invulnerability on, newdemo.c sets invulnerable_time = GameTime - INVULNERABLE_TIME_MAX/2, so the local timer expires after 15 s instead of 30: the flag is cleared and SOUND_INVULNERABILITY_OFF is played, and the recorded sound event plays it again when the recording really expired. do_cloak_stuff has the same pattern for the cloak.

Ours:
```c
if (GameTime - Players[Player_num].invulnerable_time > INVULNERABLE_TIME_MAX) {
	Players[Player_num].flags ^= PLAYER_FLAGS_INVULNERABLE;
	...
	digi_play_sample( SOUND_INVULNERABILITY_OFF, F1_0);
```

Proposed repair:
```c
if ((Players[Player_num].flags & PLAYER_FLAGS_INVULNERABLE) && (Newdemo_state != ND_STATE_PLAYBACK)) {
```

### C0314. Demo fast forward and rewind speed scales with the frame rate

`main/game.c` ReadControls, line 2366 · minor · high frame rate · source: DXX-Rebirth, current code

Not repaired: Stepping demo fast forward and rewind by time instead of a frame count needs a redesign of newdemo_playback_one_frame (time per recorded frame, rewind side), a design decision beyond a small repair.

While Shift+Right/Left is held the state is set every rendered frame, and newdemo_playback_one_frame then reads 10 recorded frames forward (or goes 10 back) per rendered frame. The speed is therefore 10 x render fps / recording fps: at 150 fps fast forward runs five times faster than at 30 fps.

Ours:
```c
if ((keyd_pressed[KEY_LSHIFT] || keyd_pressed[KEY_RSHIFT]) && keyd_pressed[KEY_RIGHT])
	Newdemo_vcr_state = ND_STATE_FASTFORWARD;
else if ((keyd_pressed[KEY_LSHIFT] || keyd_pressed[KEY_RSHIFT]) && keyd_pressed[KEY_LEFT])
	Newdemo_vcr_state = ND_STATE_REWINDING;
```

Proposed repair:
```c
In newdemo_playback_one_frame step by time instead of a fixed count, e.g. for fast forward:
static fix ff_time;
ff_time += FrameTime*10;
while (ff_time > 0 && !Newdemo_at_eof) {
	ff_time -= nd_recorded_time;	//length of the frame just read
	if (newdemo_read_frame_information() == -1) break;
}
```

### C0458. A homing target found by the re-search is forgotten after one frame

`main/laser.c` Laser_do_weapon_sequence, line 958 · wrong game behaviour · normal play, 1.5 data · source: DXX-Rebirth, current code

Not repaired: storing the re-searched goal makes missiles fired without a lock home much harder than in the original game, a gameplay change a player could call intended.

track_track_goal returns a newly found target, but the result stays in the local track_goal and is never stored in obj->ctype.laser_info.track_goal. A missile fired without a target in its cone (goal -1), or whose target left the cone, finds one only when ((objnum ^ FrameCount) % 4) == 0 and steers on that frame only; on the other three frames the old goal fails object_is_trackable and -1 is returned. So such missiles steer on 1 frame in 4 and search again each time. Descent 2 has the same code; Rebirth stores the result only in its new homing code. Storing it makes these missiles home harder than in 1.5.

Ours:
```c
int	track_goal = obj->ctype.laser_info.track_goal;
...
//	Make sure the object we are tracking is still trackable.
track_goal = track_track_goal(track_goal, obj);
```

Proposed repair:
```c
track_goal = track_track_goal(track_goal, obj);
obj->ctype.laser_info.track_goal = track_goal;
```

## Confirmed bugs whose repair needs a design decision or a larger change (8)

### C0163. Robot table indices from the pig are used unchecked

`main/bm.c` bm_read_all, line 139 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

Not repaired: Checking every index field of Robot_info (models, vclips, sounds, contained objects, boss flag) needs a decision on which fields and limits to enforce and goes beyond a small repair.

Robot_info is copied raw from descent.pig. model_num, the explosion vclip and sound numbers, contains_type/id and boss_flag are later used as indices (Polygon_models, Vclip, Sounds, object_create_egg) without range checks, so a modified or damaged pig gives out of bounds reads. Same class as the count checks; the pig is otherwise trusted throughout.

Ours:
```c
cfread( &N_robot_types, sizeof(int), 1, fp );
cfread( Robot_info, sizeof(robot_info), MAX_ROBOT_TYPES, fp );
```

Proposed repair:
```c
for (i=0; i<N_robot_types; i++)
	if ((unsigned)Robot_info[i].model_num >= N_polygon_models)
		Error("Bad model for robot %d in piggy file", i);
(similar for the vclip and sound numbers)
```

### C0207. Lava scrape push and kicks applied per call, stronger at higher frame rates

`main/collide.c` scrape_object_on_wall, line 732 · wrong game behaviour · high frame rate · source: [DXX-Rebirth b36c6f20c](https://github.com/dxx-rebirth/dxx-rebirth/commit/b36c6f20c705d5eae78f349794a337612c9c8d14), [DXX-Rebirth aeedadba8](https://github.com/dxx-rebirth/dxx-rebirth/commit/aeedadba891b384549dc9b65eec1be6abe4328f2), [DXX-Rebirth 0548384d2](https://github.com/dxx-rebirth/dxx-rebirth/commit/0548384d2abd953f0657ee03da052c097adc788c)

Not repaired: The repair throttles lava scrapes to a chosen 30 Hz reference rate and also changes how repeated scrapes within one frame act at original frame rates, a design decision.

Each call applies bump_one_object(obj, &hit_dir, F1_0*8), an impulse that phys_apply_force adds to the velocity without FrameTime, and sets a new random rotvel. Physics calls the function on every slide retry against the lava wall (up to 8 retries per frame, physics.c:702-707, try_again at 954), so the push away from lava per second grows with frame rate and the number of retries. Damage is fixmul(d,FrameTime) per call, so it is right only with one call per frame, and PALETTE_FLASH_ADD(f2i(damage*4)) rounds to 0 once d*FrameTime*4 < F1_0, so the red flash disappears at high frame rates. Trigger: touching a lava wall.

Ours:
```c
fix damage = fixmul(d,FrameTime);
...
PALETTE_FLASH_ADD(f2i(damage*4), 0, 0);	//flash red
...
bump_one_object(obj, &hit_dir, F1_0*8);

obj->mtype.phys_info.rotvel.x = (rand() - 16384)/2;
obj->mtype.phys_info.rotvel.z = (rand() - 16384)/2;
```

Proposed repair:
```c
fix Last_volatile_scrape_time;
...
if ((GameTime < Last_volatile_scrape_time + F1_0/30) && (GameTime >= Last_volatile_scrape_time))
	break;
Last_volatile_scrape_time = GameTime;
fix damage = fixmul(d, max(FrameTime, F1_0/30));
(at the start of the damaging branch; reset the time when a level starts)
```

### C0202. Fusion damages the reactor once per frame while passing through it

`main/collide.c` collide_weapon_and_controlcen, line 1199 · wrong game behaviour · normal play, 1.5 data · source: DXX-Rebirth, current code, DXX-Redux, current code

Not repaired: Hitting the reactor once per fusion bolt changes reactor damage at every frame rate and needs a balance decision (the reference repair doubles the damage to compensate).

collide_weapon_and_controlcen has no last_hitobj check and maybe_kill_weapon keeps a persistent weapon alive. The reactor does not move, so the weapon's velocity is unchanged and physics (physics.c:990-994) only ignores the reactor for the rest of that frame; in each following frame of the overlap the bolt hits it again with full damage. The total damage of one fusion shot at the reactor therefore depends on reactor size, bolt speed and frame rate. Trigger: firing fusion at the reactor. Descent 2's own code is unchanged here; Rebirth hits once with double damage.

Ours:
```c
if (weapon->ctype.laser_info.parent_type == OBJ_PLAYER) {
	fix	damage = weapon->shields;
...
	damage = fixmul(damage, weapon->ctype.laser_info.multiplier);

	apply_damage_to_controlcen(controlcen, damage, weapon->ctype.laser_info.parent_num);

	maybe_kill_weapon(weapon,controlcen);
```

Proposed repair:
```c
if (weapon->mtype.phys_info.flags & PF_PERSISTENT) {
	if (weapon->ctype.laser_info.last_hitobj == controlcen-Objects)
		return;
	weapon->ctype.laser_info.last_hitobj = controlcen-Objects;
}
(at the start of the OBJ_PLAYER branch; Rebirth also doubles the damage to keep the balance)
```

### C0199. Fusion bolt through two robots at once hits both again in every frame

`main/collide.c` collide_robot_and_weapon, line 1285 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth 6ecba7802](https://github.com/dxx-rebirth/dxx-rebirth/commit/6ecba78025e060d09c392c11a42d80ce4186c362)

Not repaired: The repair needs a new per-weapon hit table (memory size, savegame and demo interaction), a design decision beyond a small fix.

A persistent weapon remembers only the last object hit. When the bolt overlaps robots A and B, physics hits A (last_hitobj = A), ignores it for the retry, hits B (last_hitobj = B). In the next frame the bolt still overlaps A, last_hitobj is B, so A is damaged again, then B again, and so on for every frame of the overlap; the number of hits follows the frame rate. collide_player_and_weapon (line 1602) has the same one-entry memory. Trigger: fusion fired at two robots close together, or a robot next to the player in a network game.

Ours:
```c
if (weapon->mtype.phys_info.flags & PF_PERSISTENT) {
	if (weapon->ctype.laser_info.last_hitobj == robot-Objects)
		return;
	else
		weapon->ctype.laser_info.last_hitobj = robot-Objects;
```

Proposed repair:
```c
Keep a bit table ubyte Persistent_hits[MAX_OBJECTS][(MAX_OBJECTS+7)/8] indexed by weapon number, cleared for the weapon in obj_create (object.c:1466); in collide_robot_and_weapon and collide_player_and_weapon:
int w = weapon-Objects, o = robot-Objects;
if (Persistent_hits[w][o>>3] & (1<<(o&7)))
	return;
Persistent_hits[w][o>>3] |= 1<<(o&7);
(laser_info is part of the object structure saved in savegames, so it is not enlarged.)
```

### C0265. Ship rocks harder after reactor destruction at higher frame rates

`main/fuelcen.c` controlcen_proc, line 754 · wrong game behaviour · high frame rate · source: DXX-Rebirth, current code

Not repaired: Making the reactor shake frame-rate independent needs a chosen reference rate and changes the feel of the countdown; a design decision.

Every frame a random impulse of up to about +-16384*(3/16+(16-fc)/32) is added to the player's rotvel x and z without scaling by FrameTime, while the physics damps rotvel with frame-time scaled drag (physics.c:488-508). More frames per second means more impulses per second for the same damping, so the shaking grows with the frame rate (as a random walk roughly with its square root) and is weaker on slow machines.

Ours:
```c
ConsoleObject->mtype.phys_info.rotvel.x += fixmul(rand() - 16384, 3*F1_0/16 + (F1_0*(16-fc))/32);
ConsoleObject->mtype.phys_info.rotvel.z += fixmul(rand() - 16384, 3*F1_0/16 + (F1_0*(16-fc))/32);
```

Proposed repair:
```c
Apply the impulse at a fixed rate, e.g. accumulate RealFrameTime in a static and add one impulse per 1/30 s (Rebirth: only on d_tick_step).
```

### C0301. Fusion charging shakes the ship harder at higher frame rates

`main/game.c` GameLoop, line 3301 · wrong game behaviour · high frame rate · source: DXX-Rebirth, current code

Not repaired: Making the fusion shake frame rate independent needs a chosen fixed kick rate and a tick mechanism the tree does not have, a design decision that also changes the feel at high frame rates.

While Auto_fire_fusion_cannon_time is pending, every frame adds a random rotvel kick of up to 2048 and calls bump_one_object, which adds force/mass to the velocity through phys_apply_force without any FrameTime factor. The kicks form a random walk damped per unit time by drag, so the shake amplitude grows with the number of frames per second (roughly with its square root). At 150 fps the ship shakes clearly more than at the 20-30 fps of DOS.

Ours:
```c
ConsoleObject->mtype.phys_info.rotvel.x += (rand() - 16384)/8;
ConsoleObject->mtype.phys_info.rotvel.z += (rand() - 16384)/8;
make_random_vector(&rand_vec);
...
bump_one_object(ConsoleObject, &rand_vec, bump_amount);
```

Proposed repair:
```c
Do the kick at a fixed rate, e.g. 30 times a second:
static fix fusion_shake_time;
fusion_shake_time += FrameTime;
if (fusion_shake_time >= F1_0/30) {
	fusion_shake_time = 0;
	...rotvel and bump_one_object as now...
}
```

### C0437. Proximity bomb counter for net powerup drops carries over between games

`main/laser.c` do_missile_firing, line 1369 · minor · multiplayer (not reachable now) · source: DXX-Redux, current code

Not repaired: the counter would need a reset site chosen for new games, levels and deaths alike, a design decision for an effect limited to when the first replacement bomb pack appears.

The function static counts every proximity bomb, also in single player, and is never reset. maybe_drop_net_powerup only acts in non-coop multiplayer (fireball.c:534), so the first replacement bomb pack of a new anarchy game appears after 1 to 4 bombs depending on earlier games.

Ours:
```c
static int proximity = 0;
...
proximity ++;
if (proximity == 4)
{
	proximity = 0;
```

Proposed repair:
```c
/* global, cleared where a new game or level starts */
int Proximity_dropped = 0;
```

### C0472. Dim dynamic lights flicker between single and double brightness every frame

`main/lighting.c` apply_light, line 168 · wrong drawing · normal play, 1.5 data · source: DXX-Rebirth, current code

Not repaired: Repair needs a design decision: zeroing and lighting every vertex each frame doubles the per-frame lighting work, the alternative is passing vertex parity to apply_light.

set_dynamic_light zeroes only the render vertices of index parity FrameCount&1, and the bright branch of apply_light adds only to that same half, so bright lights are consistent. The dim branch (obj_intensity*64 <= 8.0, i.e. intensity <= 1/8: weak powerups/weapons, the tail of every muzzle flash) adds to all 8 vertices of the object's segment every frame. A vertex that was not zeroed this frame keeps last frame's sum and gets the light added again, so it shows L and 2L on alternate frames. Vertices of a muzzle flash segment that is not in the render list are never zeroed and keep the accumulated light until the segment is rendered again.

Ours:
```c
for (vertnum=FrameCount&1; vertnum<n_render_vertices; vertnum+=2) {
	Dynamic_light[render_vertices[vertnum]] = 0;
}
...
if (obji_64 <= F1_0*8) {
	short *vp = Segments[obj_seg].verts;
	for (vv=0; vv<MAX_VERTICES_PER_SEGMENT; vv++) {
		...
		Dynamic_light[vertnum] += fixdiv(obj_intensity, dist);
```

Proposed repair:
```c
In set_dynamic_light zero every render vertex each frame:
for (vertnum=0; vertnum<n_render_vertices; vertnum++)
	Dynamic_light[render_vertices[vertnum]] = 0;
and in the bright branch of apply_light use vv=0; vv++ (costs twice the work per frame; Rebirth limits the update to 60 per second).
```

## Confirmed bugs not repaired for other reasons (5)

### C0063. Picture buffer leaks when a truncated PCX fails to load

`2d/pcx.c` pcx_read_bitmap, line 126 · minor · damaged or hostile file · source: DXX-Rebirth, current code

Not repaired: nm_draw_background ignores the PCX error for SCORES.PCX and remaps nm_background right after, so freeing the buffer on error turns a partly drawn picture into a NULL dereference; needs a caller change as well.

When the caller passes bm_data == NULL, pcx_read_bitmap mallocs xsize*ysize and stores it in bmp, then returns PCX_ERROR_READING or PCX_ERROR_NO_PALETTE on a short file without freeing it. Callers free bm_data only on success (state.c thumbnails, show_title_screen with a local title_bm, credits.c backdrop), so each failed load of a truncated file loses up to xsize*ysize bytes (64000 for a 320x200 picture). Only a damaged file triggers it and the amount is small.

Ours:
```c
bmp->bm_data = malloc( xsize * ysize );
...
if (cfread( &data, 1, 1, PCXfile )!=1 )	{
	cfclose( PCXfile );	
	return PCX_ERROR_READING;
}
```

Proposed repair:
```c
Remember whether the buffer was allocated here (int allocated = 1 after the malloc) and on each error return:
	if ( allocated ) { free( bmp->bm_data ); bmp->bm_data = NULL; }
```

### C0188. Level with a moving reactor or clutter object ends the game with an error

`main/collide.c` collide_object_with_wall, line 2054 · minor · damaged or hostile file · source: [DXX-Rebirth f8ccfe672](https://github.com/dxx-rebirth/dxx-rebirth/commit/f8ccfe6727ddb01c4c5b5ea07dfdbe8bd15e31e5)

Not repaired: The code already refuses such a level with a clean Error() exit; replacing it with silent continuation runs against refusing bad data, and a load-time fix needs deciding which object types may move.

read_object takes movement_type and velocity from the level file and verify_object does not force the movement type of a reactor (it sets only render and control type) or of other types. An OBJ_CNTRLCEN, OBJ_CLUTTER or other unlisted type with MT_PHYSICS and a non-zero velocity is moved by do_physics_sim, hits a wall and reaches the default case, which calls Error() and leaves the game. A clean exit with a message, no memory fault.

Ours:
```c
default:
	Error( "Unhandled object type hit wall in collide.c\n" );
```

Proposed repair:
```c
default:
	break;		//other object types ignore walls
```

### C0469. Object light ramps from a stale value after viewer change or slot reuse

`main/lighting.c` compute_object_light, line 446 · minor · normal play, 1.5 data · source: DXX-Rebirth, current code

Not repaired: A sub-quarter-second light ramp on single objects that the original's smoothing produces anyway for every object coming back into view; each repair changes frames for no visible gain, see explain/C0469.md.

old_viewer is written at the end of every call, so after Viewer changes (death camera, exit sequence, demo) only the first object of that frame is re-initialised; all others keep ramping from the light they had under the old viewer. A slot is recognised only by obj->id, so a new object in a freed slot with the same id (matcen robot of the same type, a new laser of the same weapon) starts from the light of the object that used the slot before and ramps at LIGHT_RATE (4.0/s) to its own value. The result is a lighting transient of a fraction of a second on that object; the static light itself does not depend on the viewer.

Ours:
```c
if (Viewer==old_viewer && object_id[objnum] == obj->id) {
...
else {		//new object, initialize
	object_id[objnum] = obj->id;
	object_light[objnum] = light;
}
...
old_viewer = Viewer;
```

Proposed repair:
```c
Keep obj->signature in object_id[] instead of obj->id, and set a reset flag once per frame (render_frame) when Viewer != old_viewer instead of updating old_viewer per call.
```

### C0515. Remote homing missiles chase the object with the sender's local number

`main/multi.c` multi_do_fire, line 1181 · wrong game behaviour · multiplayer (not reachable now) · source: DXX-Rebirth, current code

Not repaired: Mapping the homing target through remote_to_local needs a new MULTI_FIRE layout with an owner byte, a protocol change that breaks compatibility with the original game.

multi_send_fire sends Network_laser_track, the sender's local object number of the homing target; the receiver stores it unchanged and Laser_create_new copies it to track_goal (laser.c:838). Objects created at run time (matcen and boss robots, dropped powerups) have different numbers on each machine and are mapped through remote_to_local elsewhere, so in robot games the copy of the missile homes on a different object. An out-of-range value from a damaged packet is used as an Objects[] index in object_is_trackable.

Ours:
```c
Network_laser_track = *(short *)(buf+6);
...
(laser.c) Objects[objnum].ctype.laser_info.track_goal = Network_laser_track;
```

Proposed repair:
```c
/* sender: */
byte owner;
short remote = objnum_local_to_remote(Network_laser_track, &owner);
/* needs a new message layout with the owner byte; receiver:
   Network_laser_track = objnum_remote_to_local(remote, owner); */
```

### C0616. alt_textures from a savegame indexes multi_player_textures out of bounds

`main/object.c` draw_polygon_object, line 653 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

Not repaired: Not reachable: state_restore_all_sub sets alt_textures to -1 for every object after reading the savegame, and demos never read it.

state_restore_all_sub freads the objects raw (state.c:938), so alt_textures (int) keeps whatever the file holds; level loading sets it to 0 and multi sets 1..8. draw_polygon_object only tests > 0 and then uses multi_player_textures[alt_textures-1] (8 rows). A damaged or hostile savegame with alt_textures > 8 makes draw_polygon_model take texture indices from unrelated memory and index GameBitmaps with them, which can crash.

Ours:
```c
#ifdef NETWORK
if ( obj->rtype.pobj_info.alt_textures > 0 )
	alt_textures = multi_player_textures[obj->rtype.pobj_info.alt_textures-1];
#endif
```

Proposed repair:
```c
if ( obj->rtype.pobj_info.alt_textures > 0 && obj->rtype.pobj_info.alt_textures <= MAX_NUM_NET_PLAYERS )
	alt_textures = multi_player_textures[obj->rtype.pobj_info.alt_textures-1];
```

## From the comparison with D1X and our own notes: bug or not, repair or not (63)

### A11. gr_update_buffer writes 4 bytes too far. Nothing calls it

`2d/linear.asm` gr_update_buffer_, line 512

BUGS.md A11 (2d/linear.asm gr_update_buffer): writes 4 bytes too far. Nothing calls it. It is the one bug of section 1 ("Bugs in the PC assembly") that was not fixed. Our tree (reading of the code, not tested): after repe cmpsd, esi points one dword past the mismatching one, and the destination address is computed from esi, so the dword lands 4 bytes after its place; gr_update_buffer is only declared in 2d/gr.h, no code calls it.

Ours:
```asm
FindNextMismatch:
		repe    cmpsd

		mov     eax, [esi-4]

		mov     edx, ebx
		add     edx, esi
		sub     edx, ebp
		mov     [edx], eax       ; EDX = dest + size - bytes to end

		cmp     ecx, 0
		jne     FindNextMismatch
```

### T01. Clipping divides without an overflow check; faults only with out-of-range coordinates

`3d/clipper.asm` clip_value, line 111

BUGS.md section 1, found while testing the assembly fixes, open and harmless in the game as far as known: 3d/clipper.asm:107, 3d/rod.asm:315 and vecmat/vecmat.asm:389 divide without an overflow check. Faults only with coordinates outside the range the game uses (random tests). BUGS.md lists the three places in one bullet; T01, T02 and T03 are one entry per place. This entry: clipper.asm, the idiv of the macro clip_value.

Ours:
```asm
clip_value	macro	ofs
	mov	eax,[edi].ofs	;end
	sub	eax,[esi].ofs	;-start
	imul	ebx
	idiv	ecx
	add	eax,[esi].ofs	;+start
	mov	[ebp].ofs,eax
```

### T04. A clipped polygon gets one vertex twice

`3d/clipper.asm` clip_plane, line 284

BUGS.md section 1, found while testing the assembly fixes, open and harmless in the game as far as known: 3d/clipper.asm:284: a clipped polygon gets one vertex twice. The documents give no cause or repair.

Ours:
```asm
prev_off:
	mov	ebx,[esi]	;get next
	test	[ebx].p3_codes,cl	;next off?
	jnz	next_off	;..yes

	push	eax	;save current point

;must clip cur (off screen) to next (on screen)
	pushm	edx,esi,edi	;save codes,list pointers

	mov	esi,ebx	;esi=on screen
	mov	edi,eax	;edi=off screen
```

### T05. Reads 8 bytes past the texture coordinates of a materialising robot's polygon

`3d/interp.asm` morph_tmappoly, line 915

BUGS.md section 1, found while testing the assembly fixes, open and harmless in the game as far as known: 3d/interp.asm:915: reads 8 bytes past the texture coordinates of a materialising robot's polygon. Our tree (reading): the triangle loop loads the u and v of the next vertex at [ebx] and 4[ebx] on every pass, also on the last one.

Ours:
```asm
	mov	edx,[ebx]
	mov	morph_uvls+24,edx
	mov	edx,4[ebx]
	mov	morph_uvls+28,edx
	add	ebx,12
	pop	edx
```

### T02. Rod corner calculation divides without an overflow check

`3d/rod.asm` calc_rod_corners, line 315

BUGS.md section 1, found while testing the assembly fixes, open and harmless in the game as far as known: 3d/clipper.asm:107, 3d/rod.asm:315 and vecmat/vecmat.asm:389 divide without an overflow check. Faults only with coordinates outside the range the game uses (random tests). BUGS.md lists the three places in one bullet; T01, T02 and T03 are one entry per place. This entry: rod.asm, the fixdiv by matrix_scale in calc_rod_corners.

Ours:
```asm
;unscale for aspect
	mov	eax,delta_vec.x
	fixdiv	matrix_scale.x
	mov	delta_vec.x,eax
	mov	eax,delta_vec.y
	fixdiv	matrix_scale.y
	mov	delta_vec.y,eax
```

### G19. Random numbers: own copy of the Watcom generator, same sequence as DOS

`arch/dos/dos.c` dos_rand, line 118 · source: D1X bugfix

All rand/srand calls became d_rand/d_srand, which use the Watcom constants (0x41c64e6d, 0x3039, 15-bit result). Places with a fixed seed (weapon, collision and multi-robot code) therefore give the same numbers as the original, which matters in multiplayer. The C library rand must not be used. The seed starts at 0 instead of Watcom's 1 until the first d_srand. The palette code also draws from this generator when its colour cache is full, as in the original. (Engine, D1X `maths/rand.c:24`, confidence high) Our tree: the game's rand()/srand() map to dos_rand/dos_srand (arch/dos/watcom.h) which use the Watcom constants 1103515245 (0x41c64e6d) and 12345 (0x3039) with a 15-bit result, so the sequence matches DOS; the seed starts at 1 as in Watcom. The D1X d_rand code does not exist in our tree.

Ours:
```c
static unsigned long rand_next = 1;

int dos_rand(void)
{
	rand_next = rand_next * 1103515245 + 12345;
	return (rand_next >> 16) & 0x7fff;
}

void dos_srand(unsigned seed)
{
	rand_next = seed;
}
```

Proposed repair:
```c
All rand/srand calls became d_rand/d_srand, which use the Watcom constants (0x41c64e6d, 0x3039, 15-bit result). Places with a fixed seed (weapon, collision and multi-robot code) therefore give the same numbers as the original, which matters in multiplayer. The C library rand must not be used. The seed starts at 0 instead of Watcom's 1 until the first d_srand. The palette code also draws from this generator when its colour cache is full, as in the original.
```

### O03. Sound volumes above 0x7fff are clamped; not compared with DOS

`arch/sdl/digi.c` voice_set_gain, line 115

BUGS.md section 4 (our own port): arch/sdl/digi.c: volumes above 0x7fff are clamped; not compared with DOS.

Ours:
```c
static void voice_set_gain( voice *v )
{
	int volume = v->volume, pan = v->pan;

	if ( volume > 0x7fff ) volume = 0x7fff;
	if ( volume < 0 ) volume = 0;
```

### O04. The 0.1 to 0.6 s lead-in before a song's loop point is skipped

`arch/sdl/midi.c` hmp_track, line 109

BUGS.md section 4 (our own port): arch/sdl/midi.c: the 0.1 to 0.6 s lead-in before a song's loop point is skipped. Our tree: hmp_track moves every event before the loop start (controller 110) to time 0 when the song loops.

Ours:
```c
		t = tick;
		if ( looped )	{
			if ( t >= hmp_loop_end ) break;
			t = t > hmp_loop_start ? t - hmp_loop_start : 0;
		}
		q = mid_put_delta( q, t - last );
		last = t;
```

### G27. SDL clock counts whole milliseconds instead of the DOS timer chip ticks

`arch/sdl/timer.c` timer_get_fixed_seconds, line 105 · source: D1X bugfix

The frame time comes from SDL_GetTicks, so it is quantised to 1 ms; the original read the 1.19 MHz timer. At high frame rates the physics step gets a coarse value (at 200 fps, 5 ms give or take 1 ms). The clock still wraps after about 9 hours, as in the original. (Engine, D1X `../tar/d1x-20030225/d1x/arch/sdl/timer.c:6`, confidence high) Our tree: arch/sdl/timer.c counts 1.19 MHz pulses from clock_gettime(CLOCK_MONOTONIC) (millisecond SDL_GetTicks only as a fallback without CLOCK_MONOTONIC) and converts them to fixed seconds, so frame time is not quantised to 1 ms. The D1X arch/sdl/timer.c does not exist in our tree.

Ours:
```c
static fix timer_stamp_to_fix(unsigned long long stamp)
{
	return (fix)((stamp << 16) / TIMER_FREQUENCY);
}
fix timer_get_fixed_seconds()
{
	return timer_stamp_to_fix(timer_get_stamp64());
}
```

Proposed repair:
```c
The frame time comes from SDL_GetTicks, so it is quantised to 1 ms; the original read the 1.19 MHz timer. At high frame rates the physics step gets a coarse value (at 200 fps, 5 ms give or take 1 ms). The clock still wraps after about 9 hours, as in the original.
```

### O02. A screen drawn just before a long load (the "Loading" box) is not shown

`arch/sdl/video.c` video_update, line 115

BUGS.md section 4 (our own port): arch/sdl/video.c: a screen drawn just before a long load (the "Loading" box) is not shown. BUGS.md gives no cause. Our tree (my reading, not tested): video memory is copied to the window only by video_update, which is called from sdl_pump_events (arch/sdl/main.c:38) and shows a frame at most once per emulated retrace; a frame drawn right before a load that pumps no events stays unseen until the load ends.

Ours:
```c
void video_update(void)
{
	Uint32 n;

	if (!screen)
		return;
	n = retrace_count();
	if (n != shown_retrace) {
		shown_retrace = n;
		video_show();
	}
```

### G22. C arcsine and arccosine return the wrong result for exactly -1.0

`fix/fix.asm` fix_asin, line 1033 · source: D1X bugfix

The original gives -90 and 180 degrees; the C version gives +90 and 0. Two exactly opposite vectors are then reported as having no angle between them. Reached from physics auto-levelling, D1X homing and pitch extraction port. (looking exactly straight up or down). atan2 is not affected. Comes from the Mac C source. Easy to correct in a (Engine, D1X `maths/fixc.c:502`, confidence high, checked) Our tree: fix_asin/fix_acos in fix.asm take the absolute value, look up the table and restore the sign afterwards, so -1.0 gives -90 degrees (original behaviour). The D1X C version does not exist in our tree.

Ours:
```asm
	abs_eax		;get abs value
	push	edx	;save sign

	cmp	eax,10000h
	jle	no_asin_oflow
	mov	eax,10000h
	pop	edx	;get sign back
	xor	eax,edx	;make sign correct
	sub	eax,edx
```

Proposed repair:
```asm
The original gives -90 and 180 degrees; the C version gives +90 and 0. Two exactly opposite vectors are then reported as having no angle between them. Reached from physics auto-levelling, D1X homing and pitch extraction port.
```

### G20. D1X assembly atan2 uses the wrong table for negative sines, up to 3 degrees off

`fix/fix.asm` fix_atan2, line 1078 · source: D1X bugfix

An extra sign flip makes the test compare |cos| with the signed sine, so every negative sine uses the arcsine table, which is coarse near 90 degrees. In a Python model of both versions about 3% of random inputs differ by 10 or more angle units, worst 596 units (3.3 degrees). It affects headings and pitches taken from vectors and matrices. Used by all D1X builds with assembly. Do not copy it; the original assembly and the C version are right. (Engine, D1X `maths/fix.asm:1313`, confidence high) Our tree: fix_atan2 in fix.asm compares |x| with |y| (abs_eax on both) before choosing the arcsin or arccos table, the original and correct form. The D1X fix.asm code in question does not exist in our tree.

Ours:
```asm
	pushm	eax,ebx	;save
	abs_eax
	xchg	eax,ebx
	abs_eax
	cmp	ebx,eax	;compare x to y
	popm	eax,ebx
	jl	use_cos
```

Proposed repair:
```asm
An extra sign flip makes the test compare |cos| with the signed sine, so every negative sine uses the arcsine table, which is coarse near 90 degrees. In a Python model of both versions about 3% of random inputs differ by 10 or more angle units, worst 596 units (3.3 degrees). It affects headings and pitches taken from vectors and matrices. Used by all D1X builds with assembly. Do not copy it; the original assembly and the C version are right.
```

### G21. C atan2 uses floating point instead of the original integer square root and divide

`fix/fix.asm` fix_atan2, line 1088 · source: D1X bugfix

Taken from the PowerPC branch of the Mac source. Modelled over 300000 random inputs, 97% give the same angle, 3% differ by one unit and about 0.02% by 2 or more. Not noticeable in play, but not bit-exact. The integer branch is still in mac/fix/fix.c and can be used instead. (Engine, D1X `maths/fixc.c:182`, confidence high) Our tree: atan2 is assembly (fix.asm) using integer squares and quad_sqrt and an integer fixdiv, not floating point. The D1X C atan2 does not exist in our tree.

Ours:
```asm
	imul	eax
	xchg	eax,ebx
	mov	ecx,edx
	imul	eax
	add	eax,ebx
	adc	edx,ecx
	call	quad_sqrt
	mov	ecx,eax	;ecx = mag
```

Proposed repair:
```asm
Taken from the PowerPC branch of the Mac source. Modelled over 300000 random inputs, 97% give the same angle, 3% differ by one unit and about 0.02% by 2 or more. Not noticeable in play, but not bit-exact. The integer branch is still in mac/fix/fix.c and can be used instead.
```

### G23. C square roots are one unit smaller for values just below a perfect square

`fix/fix.asm` long_sqrt, line 1233 · source: D1X bugfix

After the last step the original assembly rounds up using the remainder of its final division; the C version recomputes a different remainder. Modelled on 646000 inputs, the results differ only when value+1 is a perfect square. The 64-bit version behaves the same and in addition gives garbage or never ends for lengths of 32768 units or more, because it divides with a signed routine. It shifts vector lengths by 1/65536 unit in rare cases. (Engine, D1X `maths/fixc.c:337`, confidence high) Our tree: long_sqrt and quad_sqrt in fix.asm round up with the remainder of the last division (or dx,dx / inc ax), the original behaviour. The D1X C sqrt does not exist in our tree.

Ours:
```asm
almost_got_it:	mov	ax,bx
	or	dx,dx	;check remainder
	jz	got_it
	inc	ax
q_almost_got_it:	mov	eax,ebx
	or	edx,edx	;check remainder
	jz	q_got_it
	inc	eax
```

Proposed repair:
```asm
After the last step the original assembly rounds up using the remainder of its final division; the C version recomputes a different remainder. Modelled on 646000 inputs, the results differ only when value+1 is a perfect square. The 64-bit version behaves the same and in addition gives garbage or never ends for lengths of 32768 units or more, because it divides with a signed routine. It shifts vector lengths by 1/65536 unit in rare cases.
```

### B06. No stars in the sky of the mine exit sequence

`main/bm.c` bm_init, line 113 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "No stars in the sky of the mine exit sequence (main/bm.c:113)". MAP.md B06 (Gameplay, original main/bm.c:113, D1X main/bm.c:127, confidence medium, checked): The star positions are generated only by the start-up path that reads bitmaps.tbl, which is compiled for the editor. The normal path that reads descent.pig never calls it, so all 500 stars sit at the origin and are rejected as behind the viewer. Seen in the released source (PC and Mac); whether the shipped executable behaved the same could not be checked. Our tree: init_endlevel(), which calls generate_starfield(), was called only from bmread.c, which has been removed; nothing calls it now (the call at endlevel.c:511 is commented out).

Checked in the original v1.5 executable: generate_starfield has one caller, init_endlevel, and init_endlevel has none, so the shipped game shows no stars either; the star table stays zero and every star is rejected as behind the viewer. Repaired the way DXX-Rebirth does it: the table is filled when the exit sequence starts. The random numbers drawn at that moment change the random explosions of the exit tunnel.

The other ports: Still open in our code: the only call of init_endlevel is commented out and nothing else calls generate_starfield. Ports differ in the fix: Choco calls init_endlevel() at the end of bm_read_all, Rebirth calls generate_starfield() in start_endlevel_sequence. init_endlevel also registers free_endlevel_data with atexit, which is then never registered (only a memory release at exit). (Chocolate Descent, current code, DXX-Rebirth, current code)

Ours:
```c
int bm_init()
{
	init_polygon_models();
	piggy_init();				// This calls bm_read_all
	piggy_read_sounds();
	return 0;
}
```

### H02. Average texture colour read pixels as signed characters

`main/bmread.c` · source: D1X bugfix

MAP.md H02 "Average texture colour read pixels as signed characters" (Gameplay, original main/bmread.c:187, D1X main/bmread.c:196, confidence high): pixels are read through a plain char pointer. Watcom treats char as unsigned; with gcc, colours above 127 become negative palette indexes and read outside the palette. Editor and shareware builds only. BUGS.md: "H02 H06 H08 H21 (unsigned char) are covered by -funsigned-char in the Makefile"; ud1/Makefile compiles with -funsigned-char, so the code was left as it is. The file no longer exists: main/bmread.c was removed with the level editor (commit "Remove the rest of the level editor").

### P02. SHAREWARE does not compile: netgame_info has no control_invul_time

`main/collide.c` apply_damage_to_controlcen, line 1102

BUGS.md section 3, found while porting: main/collide.c:1105: a SHAREWARE build does not compile: netgame_info has no control_invul_time. Our tree: the field is declared only under #ifndef SHAREWARE (main/multi.h:507-509), and collide.c uses it under #ifdef NETWORK only. The documents give no repair.

Ours:
```c
	#ifdef NETWORK
	if ((Game_mode & GM_MULTI) && !(Game_mode & GM_MULTI_COOP) && (Players[Player_num].time_level < Netgame.control_invul_time))
	{
		if (Objects[who].id == Player_num) {
			int secs = f2i(Netgame.control_invul_time-Players[Player_num].time_level) % 60;
			int mins = f2i(Netgame.control_invul_time-Players[Player_num].time_level) / 60;
			HUD_init_message("%s %d:%02d.", TXT_CNTRLCEN_INVUL, mins, secs);
		}
		return;
	}
```

### G04. Multiplayer: a dead player's vulcan ammunition is spread over the cannon and ammo packs

`main/collide.c` drop_player_eggs, line 1475 · source: D1X bugfix

The original puts all rounds into the dropped cannon. D1X puts 2500 into it and drops the rest as packs of 1250, at most three, although its documentation says all of it. Original 1.5 players create fewer objects from the same message, so the items after the packs (missiles, shield, energy) are matched wrongly in mixed games. Single player drops are unchanged. (Gameplay, D1X `main/collide.c:1505`, confidence high) Our tree: collide.c drop_player_eggs puts the player's whole vulcan ammo into the dropped cannon (original behaviour).

Ours:
```c
		//	Drop the primary weapons
		objnum = maybe_drop_primary_weapon_egg(player, HAS_VULCAN_FLAG, POW_VULCAN_WEAPON);
		if (objnum!=-1)
			Objects[objnum].ctype.powerup_info.count = Players[pnum].primary_ammo[VULCAN_INDEX];
```

Proposed repair:
```c
The original puts all rounds into the dropped cannon. D1X puts 2500 into it and drops the rest as packs of 1250, at most three, although its documentation says all of it. Original 1.5 players create fewer objects from the same message, so the items after the packs (missiles, shield, energy) are matched wrongly in mixed games. Single player drops are unchanged.
```

### G17. Player can turn the view while dead; weapon and thrust input is ignored

`main/controls.c` read_flying_controls, line 223 · source: D1X bugfix

The original zeroes all movement while dead (main/controls.c:224). D1X moved that check so turning still works, and made controls_read_all() skip weapon selection, thrust, firing and rear view while dead. On by default, affects only the dead player's own camera. The other half of the change is in main/controls.c and main/game.c. (Menus, controls, D1X `main/kconfig.c:2276`, confidence high) Our tree: controls.c read_flying_controls zeroes thrust and rotthrust and returns at once while Player_is_dead (original behaviour).

Ours:
```c
	if (Player_is_dead) {
		vm_vec_zero(&obj->mtype.phys_info.rotthrust);
		vm_vec_zero(&obj->mtype.phys_info.thrust);
		return;
	}
```

Proposed repair:
```c
The original zeroes all movement while dead (main/controls.c:224). D1X moved that check so turning still works, and made controls_read_all() skip weapon selection, thrust, firing and rear view while dead. On by default, affects only the dead player's own camera. The other half of the change is in main/controls.c and main/game.c.
```

### B04. Energy centre started its sound, and sent a network packet, on every frame

`main/fuelcen.c` fuelcen_give_fuel, line 889 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Energy centre started its sound, and sent a network packet, on every frame (main/fuelcen.c:938)". MAP.md B04 (Gameplay, original main/fuelcen.c:938, D1X main/fuelcen.c:953, confidence high, checked): While refuelling, the sample is restarted every frame and in multiplayer an urgent sound message is sent every frame, instead of the normal 10 packets a second, which floods slow links. D1X limits both to 3 a second and stays compatible with 1.5. Its timer is not reset when a savegame with an earlier clock is loaded, so the sound can then stay silent for a while.

The other ports: Same as B04 (MAP.md). Rebirth's version also resets when last_play_time > GameTime, which covers the savegame case MAP.md notes D1X misses. (DXX-Rebirth, current code)

Ours:
```c
		digi_play_sample( SOUND_REFUEL_STATION_GIVING_FUEL, F1_0/2 );

		#ifdef NETWORK
		if (Game_mode & GM_MULTI)
			multi_send_play_sound(SOUND_REFUEL_STATION_GIVING_FUEL, F1_0/2);
		#endif
```

Proposed repair:
```c
D1X limits the sample and the network sound message to 3 a second (compatible with 1.5). Its timer is not reset when a savegame with an earlier clock is loaded, so a copy needs that reset too.
```

### G13. Frame rate limited to 80 by default

`main/game.c` calc_frame_time, line 1075 · source: D1X bugfix

Always active, changeable from 1 to 80 with -maxfps or in the options menu (the help text says 1-100). The original has no limit. Behaviour that depends on the number of frames therefore differs on fast machines. (Main loop, HUD, D1X `main/game.c:1544`, confidence high) Our tree: game.c waits (delay(1)) until a frame is at least 1/150 s long, i.e. a limit of 150 fps; this is not the original, which has no limit, and not D1X's 80 fps either (the 1/150 s wait was added in our port as the repair of H07, commit "Fix faults of the original which DOS hid").

Ours:
```c
	// Frames shorter than the 1/150 s limit below would run the game clock ahead of real time
	while ((FrameTime = (timer_value = timer_get_fixed_seconds()) - last_timer_value) >= 0 && FrameTime < F1_0/150)
		delay(1);
```

Proposed repair:
```c
Always active, changeable from 1 to 80 with -maxfps or in the options menu (the help text says 1-100). The original has no limit. Behaviour that depends on the number of frames therefore differs on fast machines.
```

### G12. Upper limit of 1/5 second per frame removed

`main/game.c` calc_frame_time, line 1100 · source: D1X bugfix

Below 5 frames per second, or after a stall such as disk access, the original slows the game down; D1X advances everything by the full elapsed time in one step, so objects can move very far in a single frame. The Mac release keeps this limit, and a port should keep it too. A zero frame time is set to 1 in debug builds only. (Main loop, HUD, D1X `main/game.c:1593`, confidence high) Our tree: game.c clamps FrameTime to the range 1/150 s to 1/5 s, so the upper limit of 1/5 s per frame is present (original behaviour).

Ours:
```c
	RealFrameTime = FrameTime;
	if ( FrameTime < F1_0/150 ) FrameTime = F1_0/150;
	if ( FrameTime > F1_0/5 ) FrameTime = F1_0/5;
```

Proposed repair:
```c
Below 5 frames per second, or after a stall such as disk access, the original slows the game down; D1X advances everything by the full elapsed time in one step, so objects can move very far in a single frame. The Mac release keeps this limit, and a port should keep it too. A zero frame time is set to 1 in debug builds only.
```

### B21. Screenshots overwrite those taken in an earlier session

`main/game.c` save_screen_shot, line 1481 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Screenshots overwrite those taken in an earlier session (main/game.c:1961)". MAP.md B21 (Main loop, HUD, original main/game.c:1961, D1X main/game.c:2044, confidence medium, checked): The file number starts at 0 on every start and the original never checks for an existing file, so the first Print Screen of a new session replaces screen00.pcx. D1X uses scrnNNNN.pcx and skips existing names. Confidence is medium only because this could be seen as a limitation rather than a defect.

Ours:
```c
	if ( savenum > 99 ) savenum = 0;
	sprintf(savename,"screen%02d.pcx",savenum++);
```

Proposed repair:
```c
D1X uses scrnNNNN.pcx and skips existing names.
```

### G14. Camera can be rotated while the player is dead

`main/game.c` ReadControls, line 2300 · source: D1X bugfix

Controls are now read during the death sequence, limited to rotation inside kconfig.c, and keys, joystick and mouse buttons assigned to rotation no longer trigger the respawn. Active by default, so holding a turn key no longer skips the death sequence as in the original. No effect on the network format. (Main loop, HUD, D1X `main/game.c:3058`, confidence high) Our tree: game.c ReadControls skips controls while Player_is_dead and any key, joystick or mouse button aborts the death sequence once the player has exploded (original behaviour).

Ours:
```c
		if (!Endlevel_sequence && !Player_is_dead) {
				for (i=0; i<4; i++ )	
					if (joy_get_button_down_cnt(i)>0) Death_sequence_aborted = 1;
				for (i=0; i<3; i++ )	
					if (mouse_button_down_count(i)>0) Death_sequence_aborted = 1;
				for (i=0; i<256; i++ )	
					if (key_down_count(i)>0) Death_sequence_aborted = 1;
				if (Death_sequence_aborted)
					game_flush_inputs();
```

Proposed repair:
```c
Controls are now read during the death sequence, limited to rotation inside kconfig.c, and keys, joystick and mouse buttons assigned to rotation no longer trigger the respawn. Active by default, so holding a turn key no longer skips the death sequence as in the original. No effect on the network format.
```

### B20. Typing a multiplayer message while dead ends the death sequence at once

`main/game.c` ReadControls, line 2357 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Typing a multiplayer message while dead ends the death sequence at once (main/game.c:2974)". MAP.md B20 (Main loop, HUD, original main/game.c:2974, D1X main/game.c:3213, confidence medium, checked): While the player explodes, the original checks the press counters of all 256 keys and respawns on any of them, including the letters of a message being typed, although it removes the same keys from normal handling. The player respawns with the controls switched off because the message line is still open. D1X skips the check while a message or macro is being entered.

The other ports: Same as B20: the key_down_count loop over all 256 keys runs while the player is exploded, including the letters of a message being typed. Code is as claimed. (DXX-Redux, current code)

Ours:
```c
				for (i=0; i<4; i++ )	
					if (joy_get_button_down_cnt(i)>0) Death_sequence_aborted = 1;
				for (i=0; i<3; i++ )	
					if (mouse_button_down_count(i)>0) Death_sequence_aborted = 1;
				for (i=0; i<256; i++ )	
					if (key_down_count(i)>0) Death_sequence_aborted = 1;
				if (Death_sequence_aborted)
					game_flush_inputs();
```

Proposed repair:
```c
D1X skips the key check while a message or macro is being entered.
```

### G16. Other players hear a fusion cannon being overcharged

`main/game.c` GameLoop, line 3273 · source: D1X bugfix

The damage sound of an overcharged fusion cannon is now also sent to the other players; the original sends only the warm-up sound. It uses the existing play-sound message, so it stays compatible with Descent 1.5. Active by default. (Main loop, HUD, D1X `main/game.c:4445`, confidence high) Our tree: game.c GameLoop plays the overcharge damage sound (sample 11) locally only; only the warm-up sound goes through multi_send_play_sound (original behaviour).

Ours:
```c
						if (Fusion_next_sound_time < GameTime) {
							if (Fusion_charge > F1_0*2) {
								digi_play_sample( 11, F1_0 );
								apply_damage_to_player(ConsoleObject, ConsoleObject, rand() * 4);
							} else {
								create_awareness_event(ConsoleObject, PA_WEAPON_ROBOT_COLLISION);
								digi_play_sample( SOUND_FUSION_WARMUP, F1_0 );
								#ifdef NETWORK
								if (Game_mode & GM_MULTI)
									multi_send_play_sound(SOUND_FUSION_WARMUP, F1_0);
								#endif
							}
```

Proposed repair:
```c
The damage sound of an overcharged fusion cannon is now also sent to the other players; the original sends only the warm-up sound. It uses the existing play-sound message, so it stays compatible with Descent 1.5. Active by default.
```

### H19. Score table and controls screens draw a background one pixel too large

`main/kconfig.c` kconfig_sub, line 685 · source: D1X bugfix

MAP.md H19 "Score table and controls screens draw a background one pixel too large" (Menus, controls, original main/kconfig.c:686, D1X main/kconfig.c:879, confidence high): both pass width and height where nm_draw_background() expects the last x and y. The original clips the size to 320x200, which hides it; D1X removed that clipping for higher resolutions and had to correct the callers. BUGS.md: "H03 and H19 were left as they are." Our tree: kconfig.c:685 (kconfig_sub) and, as far as I can tell the score table call, scores.c:570 (scores_view) still pass bm_w and bm_h.

### G18. Joystick is read 20 times a second on Linux instead of 10

`main/kconfig.c` controls_read_all, line 1387 · source: D1X bugfix

The original limits joystick reading to 10 Hz (except Thrustmaster FCS). D1X keeps that on DOS and Windows but uses 20 Hz on Linux, so the stick responds faster there. (Menus, controls, D1X `main/kconfig.c:1742`, confidence high) Our tree: kconfig.c reads the joystick at 10 Hz (JOYSTICK_READ_TIME = F1_0/10) except for the Thrustmaster FCS (original behaviour, applies on all platforms).

Ours:
```c
#define	JOYSTICK_READ_TIME	(F1_0/10)		//	Read joystick at 10 Hz.
	if ( (LastReadTime + JOYSTICK_READ_TIME > ctime) && (Config_control_type!=CONTROL_THRUSTMASTER_FCS) ) {
```

Proposed repair:
```c
The original limits joystick reading to 10 Hz (except Thrustmaster FCS). D1X keeps that on DOS and Windows but uses 20 Hz on Linux, so the stick responds faster there.
```

### G02. Multiplayer: overcharged fusion does up to double damage for D1X players

`main/laser.c` Laser_create_new, line 256 · source: D1X bugfix

The single player limit (multiplier 4 instead of 2, halved in multiplayer) is used if the shooter is known to run D1X. Original 1.5 players still compute the old damage, so the two disagree in mixed games. (Gameplay, D1X `main/laser.c:273`, confidence high) Our tree: laser.c picks fusion_scale 2 in multiplayer and 4 in single player regardless of what the shooter runs (original behaviour).

Ours:
```c
		if (weapon_type == FUSION_ID) {
			int	fusion_scale;
	
			if (Game_mode & GM_MULTI)
				fusion_scale = 2;
			else
				fusion_scale = 4;


			if (Fusion_charge <= 0)
				obj->ctype.laser_info.multiplier = F1_0;
			else if (Fusion_charge <= F1_0*fusion_scale)
```

Proposed repair:
```c
The single player limit (multiplier 4 instead of 2, halved in multiplayer) is used if the shooter is known to run D1X. Original 1.5 players still compute the old damage, so the two disagree in mixed games.
```

### B01. Shots could start on the far side of a closed door

`main/laser.c` Laser_create_new, line 362 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Shots could start on the far side of a closed door (main/laser.c:1127)". MAP.md B01 (Gameplay, original main/laser.c:1127, D1X main/laser.c:1248, confidence high, checked): Every shot is moved forward by a random 0-1.8 units plus half its own length, and the new position is accepted without testing for a door or wall in between. Close to a door, shots appear behind it. D1X only sets the random part to 0: long (polygon) shots can still get through, and the random start distance of all shots is gone. Our tree: the random part is set in do_laser_firing (laser.c:1129), the move is in Laser_create_new.

Ours:
```c
	 	vm_vec_scale_add( &end_pos, &obj->pos, direction, Laser_offset+(laser_length/2) );
		end_segnum = find_point_seg(&end_pos, obj->segnum);
		if (end_segnum != obj->segnum) {
			// mprintf(0, "Warning: Laser tip not in same segment as player.\n");
			if (end_segnum != -1) {
				obj->pos = end_pos;
				obj_relink(obj-Objects, end_segnum);
			} else
				mprintf((0, "Warning: Laser tip outside mine.  Laser not being moved to end of gun.\n"));
		} else
			obj->pos = end_pos;
```

Proposed repair:
```c
D1X sets the random part (Laser_offset) to 0; long polygon shots can still get through and the random start distance of all shots is gone, so it is no full repair.
```

### G03. Proximity bombs are dropped 3 units further back

`main/laser.c` Laser_create_new, line 377 · source: D1X bugfix

Keeps the player's own plasma from setting off the bomb. The offset is a global that stays in force until the next primary shot, so following missiles and robot shots also start 3 units further back. Remote players' bombs are not shifted. (Gameplay, D1X `main/laser.c:1519`, confidence high) Our tree: laser.c sets no backward offset for PROXIMITY_ID; only the parent speed sign is evaluated here (original behaviour).

Ours:
```c
	if (weapon_type == PROXIMITY_ID) {
		parent_speed = vm_vec_mag_quick(&Objects[parent].mtype.phys_info.velocity);
		if (vm_vec_dot(&Objects[parent].mtype.phys_info.velocity, &Objects[parent].orient.fvec) < 0)
			parent_speed = -parent_speed;
	} else
		parent_speed = 0;
```

Proposed repair:
```c
Keeps the player's own plasma from setting off the bomb. The offset is a global that stays in force until the next primary shot, so following missiles and robot shots also start 3 units further back. Remote players' bombs are not shifted.
```

### B05. Homing missiles turn faster at higher frame rates (D1X's fix has no effect)

`main/laser.c` Laser_do_weapon_sequence, line 983 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Homing missiles turn faster at higher frame rates (D1X's fix has no effect) (main/laser.c:981)". MAP.md B05 (Gameplay, original main/laser.c:981, D1X main/laser.c:1059, confidence high, checked): The missile direction is averaged with the target direction once per frame, with no scaling by frame time, so fast machines get much tighter homing. D1X adds a maximum turn angle, but the limit is in the wrong units: at 100 fps it is 613080 to 7153910 against an angle that cannot exceed 32767, so it never applies. A real fix has to be written anew. Reported by players on the descent-source list in February 1998. The targeting cone (Min_trackable_dot, main/game.c:1327) is already constant above 16 fps, so the per-frame steering is the part to fix. DXX-Redux steers at a fixed 25 updates a second in single player. BUGS.md notes from the mailing list: B05 was reported by players in 1998; the targeting cone is already constant above 16 fps, only the steering per frame needs fixing; DXX-Redux steers at a fixed 25 updates a second.

The other ports: MAP.md B05 already notes that the cone is constant above 16 fps (the two formulas meet at FrameTime = 1/16); it only narrows/widens below 16 fps. Rebirth's constant is the value used above 16 fps. ([DXX-Rebirth 0bf2b7d4a](https://github.com/dxx-rebirth/dxx-rebirth/commit/0bf2b7d4a9569646a7ec2db6579578f77243db89))

The other ports: B05: the unit vector to the target is added to the velocity direction once per frame without FrameTime scaling. Additions from these candidates: the re-search for a new target in track_track_goal runs when ((objnum ^ FrameCount) % 4) == 0, so its rate per second also follows the frame rate; the check that deletes weapons slower than 2 units/s also runs every 4th frame, which only delays the deletion by up to 3 frames. The speed gain (max_speed*FrameTime/2) is already scaled by FrameTime. ([DXX-Rebirth bbaa3c21f](https://github.com/dxx-rebirth/dxx-rebirth/commit/bbaa3c21f34283b8783522de5d722d07d8aed750), [DXX-Rebirth 2028abb6d](https://github.com/dxx-rebirth/dxx-rebirth/commit/2028abb6d5816be37819fefbd5c451a6b138a26a), [DXX-Rebirth 7ba3d1317](https://github.com/dxx-rebirth/dxx-rebirth/commit/7ba3d1317bad709d0771e9307c810859c8e00370), [DXX-Redux a9ee22e77](https://github.com/dxx-redux/dxx-redux/commit/a9ee22e77e10ad7d271ea3a6e9f5a39cee59e799), [DXX-Rebirth 3e96a3185](https://github.com/dxx-rebirth/dxx-rebirth/commit/3e96a3185b8593c419d07d8230490bede0f3d1a4), [DXX-Rebirth 8967ae77f](https://github.com/dxx-rebirth/dxx-rebirth/commit/8967ae77fefce9419500fc02ff8f14564ab9058f))

Ours:
```c
				dot = vm_vec_dot(&temp_vec, &vector_to_object);
				vm_vec_add2(&temp_vec, &vector_to_object);
				//	The boss' smart children track better...
				if (Weapon_info[obj->id].render_type != WEAPON_RENDER_POLYMODEL)
					vm_vec_add2(&temp_vec, &vector_to_object);
				vm_vec_normalize_quick(&temp_vec);
```

Proposed repair:
```c
D1X's maximum turn angle never applies (wrong units). A real fix has to be written anew: make the per-frame steering independent of the frame rate, for example steer at a fixed 25 updates a second as DXX-Redux does in single player.
```

### B10. Dying while charging the fusion cannon fired a shot after respawn

`main/laser.c` do_laser_firing_player, line 1049 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Dying while charging the fusion cannon fired a shot after respawn (main/laser.c:1047)". MAP.md B10 (Gameplay, original main/laser.c:1047, D1X main/gameseq.c:664, confidence high, partly): The delayed fusion shot becomes due while the player is dead. The firing function returns at once for a dead player without clearing the request, so one laser shot goes off as soon as the new ship appears. Our tree: the delayed shot sets Global_laser_firing_count = 1 in GameLoop (game.c:3292-3294).

The other ports: Same mechanism as B10: the delayed fusion shot sets Global_laser_firing_count = 1 while the player is dead, do_laser_firing_player returns 0 at once for a dead player without clearing it. The candidate adds the fix site: clear the count in allowed_to_fire_laser next to Global_missile_firing_count, or when the new ship is set up.

Ours:
```c
	if (Player_is_dead)
		return 0;
```

Proposed repair:
```c
D1X clears the request at the respawn (D1X main/gameseq.c:664).
```

### B02. Holding fire without energy gave a burst of shots on entering an energy centre

`main/laser.c` do_laser_firing_player, line 1067 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Holding fire without energy gave a burst of shots on entering an energy centre (main/laser.c:1065)". MAP.md B02 (Gameplay, original main/laser.c:1065, D1X main/laser.c:1175, confidence high, checked): The last-shot time is updated even when no shot could be fired, so the next-shot time stays in the past and the firing loop catches up on all missed shots. A player with empty lasers who holds fire and enters an energy centre (or takes an energy boost) fires with no rate limit.

The other ports: The symptom is B02, but the mechanism given is wrong for our code: do_laser_firing_player sets Global_laser_firing_count = 0 at its end, and our gcc build reads the count after the call (obj/main/game.o: call, then load, sub, cmovs clamp), so the += never accumulates over frames. The burst comes from Next_laser_fire_time staying in the past (B02). ([DXX-Rebirth c5e0bf60e](https://github.com/dxx-rebirth/dxx-rebirth/commit/c5e0bf60e7a055945fa0b71301b9be8efd3cc54e))

Ours:
```c
	if (Last_laser_fired_time + 2*FrameTime < GameTime)
		Next_laser_fire_time = GameTime;

	Last_laser_fired_time = GameTime;

	while (Next_laser_fire_time <= GameTime) {
		if	((plp->energy >= energy_used) || ((Primary_weapon == VULCAN_INDEX) && (plp->primary_ammo[Primary_weapon] >= ammo_used)) ) {
```

### H06. Serial link framing depends on 'char' being unsigned

`main/modem.c` com_send_ptr, line 890 · source: D1X bugfix

MAP.md H06 "Serial link framing depends on 'char' being unsigned" (Network, original main/modem.c:888, D1X main/modem.c:922, confidence high): bytes equal to the 0xAA end marker must be doubled when sent. The original compares a plain char with 0xAA, which works only if char is unsigned (Watcom's default). With gcc on x86 the test is never true, so such bytes are not doubled and messages get cut. D1X casts to unsigned. The same habit (player number taken from a char buffer) is fixed in several multi.c functions by using int or unsigned char. BUGS.md: "H02 H06 H08 H21 (unsigned char) are covered by -funsigned-char in the Makefile"; ud1/Makefile compiles with -funsigned-char, so the code was left as it is.

### G09. Game no longer returns to the menu after a lost opponent or consistency error

`main/multi.c` multi_do_frame, line 782 · source: D1X bugfix

The original checks multi_quit_game every frame and leaves the game. D1X removed the check to cure a 'non-quitting' problem, but nothing else in D1X reads the flag for leaving, so after 'opponent left' on a serial link or a consistency error the player stays in a broken game. Seems unintended; the original code looks correct. (Network, original `main/multi.c:788`, D1X `main/multi.c:968`, confidence medium) Our tree: multi.c checks multi_quit_game every frame and leaves the game via longjmp(LeaveGame) (original behaviour).

Ours:
```c
	if (multi_quit_game && !multi_in_menu)
	{
		multi_quit_game = 0;
		longjmp(LeaveGame, 0);
	}
```

Proposed repair:
```c
The original checks multi_quit_game every frame and leaves the game. D1X removed the check to cure a 'non-quitting' problem, but nothing else in D1X reads the flag for leaving, so after 'opponent left' on a serial link or a consistency error the player stays in a broken game. Seems unintended; the original code looks correct.
```

### B16. Shift-ESC (quit to DOS) only returns to the main menu in a multiplayer game

`main/multi.c` multi_leave_game, line 834 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Shift-ESC (quit to DOS) only returns to the main menu in a multiplayer game (main/multi.c:840 (overwrites main/game.c:3565))". MAP.md B16 (Network, original main/multi.c:840 (overwrites main/game.c:3565), D1X main/multi.c:1058, confidence high, checked): The key sets the mode to 'exit program', but leaving the multiplayer game then overwrites it with 'menu'. D1X keeps the exit request. Our tree: the key sets Function_mode=FMODE_EXIT in ReadControls (game.c:2944).

Ours:
```c
	if ((Game_mode & GM_SERIAL) || (Game_mode & GM_MODEM))
		serial_leave_game();
	if (Game_mode & GM_NETWORK)
		network_leave_game();

	Game_mode |= GM_GAME_OVER;
	Function_mode = FMODE_MENU;
```

Proposed repair:
```c
D1X keeps the exit request (does not overwrite FMODE_EXIT with FMODE_MENU).
```

### G11. Menus stay open in multiplayer after your ship has exploded

`main/multi.c` multi_menu_poll, line 904 · source: D1X bugfix

The original closes any open menu as long as you are dead. D1X closes it only until the ship has exploded, and then no longer limits the menu to about 20 frames per second while a key is waiting. (Network, original `main/multi.c:915`, D1X `main/multi.c:1137`, confidence high) Our tree: multi.c multi_menu_poll waits 1/18 s per call (about 18-20 polls per second) and leaves the menu whenever Player_is_dead is set (original behaviour).

Ours:
```c
	t1 = TICKER + 1;		// Wait 1/18th of a second...
	while (TICKER < t1)
		;
	
		
	if (Endlevel_sequence || (Fuelcen_control_center_destroyed && !was_fuelcen_alive) || Player_is_dead || (Players[Player_num].shields < old_shields))
	{
		multi_leave_menu = 1;
		return(-1);
```

Proposed repair:
```c
The original closes any open menu as long as you are dead. D1X closes it only until the ship has exploded, and then no longer limits the menu to about 20 frames per second while a key is waiting.
```

### B18. Rejoining a full open game is refused even though the slot is your own

`main/network.c` can_join_netgame, line 406 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Rejoining a full open game is refused even though the slot is your own (main/network.c:406)". MAP.md B18 (Network, original main/network.c:406, D1X main/network.c:468, confidence low): The search for your own old slot is only reached for closed games. In an open game with all slots taken you are refused until the other machines have timed you out. D1X does the search first. Low confidence that this is a fault: the original comment mentions closed games only, and the host ignores the request until the timeout anyway.

Ours:
```c
	if (!(game->game_flags & NETGAME_FLAG_CLOSED)) {
		// Look for player that is not connected
		if (game->numplayers < game->max_numplayers)
			return 1;

		for (i = 0; i < num_players; i++) {
			if (game->players[i].connected == 0)
				return 1;
		}
		return 0;
	}
```

Proposed repair:
```c
D1X searches for your own old slot first, for open and closed games.
```

### B15. Ship of a player who left stays frozen if his quit message is lost

`main/network.c` network_read_endlevel_packet, line 1390 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Ship of a player who left stays frozen in the level if his quit message is lost (main/network.c:1390 (sets the state without hiding the ship), 2860 (timeout check))". MAP.md B15 (Network, original main/network.c:1390 (sets the state without hiding the ship), 2860 (timeout check), D1X main/network.c:3652, confidence high, partly): A leaving player sends a quit message and then an end-of-level packet with 'not connected'. If only the second one arrives, the original marks the player as gone but never hides the ship, and the timeout check skips him because he is already marked as gone. D1X checks once per second and hides any ship whose player is no longer connected. Players reported it on the descent-source list in June 1998 as the "phantom ship"; the GHOST command was added because of it. BUGS.md notes from the mailing list: B15 was reported by players in 1998. Our tree: the timeout check is in network_do_frame (network.c:2846-2854).

Ours:
```c
	if ((Network_status == NETSTAT_PLAYING) && (end->connected != 0))
		return; // Only accept disconnect packets if we're not out of the level yet

	Players[playernum].connected = end->connected;
...
			if ((i != Player_num) && (Players[i].connected == 1))
			{
				if ((LastPacketTime[i] == 0) || (LastPacketTime[i] > approx_time))
```

Proposed repair:
```c
D1X checks once per second and hides any ship whose player is no longer connected.
```

### G10. Host may start robot or co-op games on missions marked 'anarchy only'

`main/network.c` network_get_game_params, line 1795 · source: D1X bugfix

The check and its message were removed with the switch to setup profiles; the flag is still read but not used for network games (the serial menu keeps the check). Looks unintended. (Network, original `main/network.c:1806`, D1X `main/network.c:2377`, confidence high) Our tree: network.c still refuses robot anarchy and co-op for anarchy-only missions with TXT_ANARCHY_ONLY_MISSION (original behaviour).

Ours:
```c
		} else if (anarchy_only) {
			nm_messagebox(NULL, 1, TXT_OK, TXT_ANARCHY_ONLY_MISSION);
			m[opt_mode+2].value = 0;
			m[opt_mode+3].value = 0;
			m[opt_mode].value = 1;
			goto menu;
		} else if ( m[opt_mode+3].value )	
			*mode = NETGAME_ROBOT_ANARCHY;
```

Proposed repair:
```c
The check and its message were removed with the switch to setup profiles; the flag is still read but not used for network games (the serial menu keeps the check). Looks unintended.
```

### B14. Levels with too few multiplayer start points put ships in wrong or stale places

`main/network.c` network_send_sync, line 2004 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Levels with too few multiplayer start points put ships in wrong or stale places (main/network.c:2016 (choice), 1985 (use); main/gameseq.c:433 (real count))". MAP.md B14 (Network, original main/network.c:2016 (choice), 1985 (use); main/gameseq.c:433 (real count), D1X main/network.c:2671, confidence high, partly): The host hands out start positions 0..7 (0..3 in co-op) without checking how many the level really has. For the missing ones, position, segment and object number are left over from an earlier level or zero, and the read loop moves those objects even when only two people play, so ships can share an object or sit in a wrong segment. Seen with user-made levels only; D1X shows an error and cancels the game, and also draws from all start points of the level. Our tree: the choice is in network_send_sync (network.c:2004), the use in network_read_sync_packet (network.c:1972-1977), the real count is NumNetPlayerPositions (gameseq.c:428). The branch port-fixes has "Delete player starts beyond MAX_PLAYERS" and "Avoid division by zero on levels without starts", which handle too many and zero starts, not this case.

Ours:
```c
			do 
			{
				np = rand() % MaxNumNetPlayers;
				for (j=0; j<i; j++ )	
				{
					if (Netgame.locations[j]==np)	
					{
						np =-1;
						break;
					}
				}
			} while (np<0);
```

Proposed repair:
```c
D1X shows an error and cancels the game when the level has too few start points, and draws from all start points of the level (NumNetPlayerPositions) instead of MaxNumNetPlayers.
```

### H03. Game still forming announces player limit 255, or the limit of the previous game

`main/network.c` network_start_game, line 2261 · source: D1X bugfix

MAP.md H03 "Game still forming announces player limit 255, or the limit of the previous game" (Network, original main/network.c:2273 (before 2282); main/gameseq.c:347, D1X main/network.c:1421, confidence high): the limit is copied into the announcement before the game mode sets it, and it starts at -1. The original never shows or uses the value at that point, so nobody noticed. D1X displays it, so D1X repairs the value on receipt (4 or 8 depending on mode) and computes it in the right order as host. A port that shows the limit needs the same repair when it meets original hosts. BUGS.md: "H03 and H19 were left as they are." Our tree: network_start_game copies MaxNumNetPlayers at network.c:2261 and calls network_set_game_mode at 2270; MaxNumNetPlayers starts at -1 (gameseq.c:342).

### B13. Host crashes when he cancels the wait for other players before the first level

`main/network.c` network_wait_for_requests, line 2518 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Host crashes when he cancels the wait for other players before the first level (main/network.c:2530 (jump), 2235 (network_start_game without setjmp))". MAP.md B13 (Network, original main/network.c:2530 (jump), 2235 (network_start_game without setjmp), D1X main/network.c:2945, confidence high, checked): When the host presses ESC and confirms in the 'waiting for players' box, the game jumps to the saved exit point LeaveGame. Only network_join_game, the modem menu and game() ever set that point; network_start_game does not, so for a freshly hosted game the jump goes to an unset or already dead stack frame. D1X sets the exit point at the start of network_start_game. Our tree: network_start_game starts at network.c:2223.

Ours:
```c
		// User confirmed abort
		
		for (i=0; i < N_players; i++)
			if ((Players[i].connected != 0) && (i != Player_num))
				network_dump_player(Netgame.players[i].server, Netgame.players[i].node, DUMP_ABORTED);

		longjmp(LeaveGame, 0);
```

Proposed repair:
```c
D1X sets the exit point (setjmp(LeaveGame)) at the start of network_start_game.
```

### B17. A game that has ended stays in other people's join list

`main/network.c` network_leave_game, line 2676 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "A game that has ended stays in other people's join list (main/network.c:2688)". MAP.md B17 (Network, original main/network.c:2688, D1X main/network.c:3433, confidence medium, checked): The 'game is gone' broadcast (zero players) is only sent if the host quits while the game is still forming. A host who quits a running game leaves a joinable-looking entry until the other person reopens the list. D1X also sends it when nobody else ever joined that game, so the case of a host leaving last after others had joined is still not covered.

Ours:
```c
void network_leave_game()
{
	network_do_frame(1, 1);

	if ((network_i_am_master()) && (Network_status == NETSTAT_STARTING))
	{
		Netgame.numplayers = 0;
		network_send_game_info(0);
	}
```

Proposed repair:
```c
D1X also sends the 'game is gone' broadcast when nobody else ever joined that game; a host leaving last after others had joined is still not covered.
```

### G07. A silent player is removed after 10 seconds instead of 5

`main/network.c` network_do_frame, line 2853 · source: D1X bugfix

Applies to all network games. An original 1.5 player in the same game still drops him after 5 seconds, so the two can disagree for a moment. (Network, D1X `main/network.c:128`, confidence high) Our tree: network.c drops a silent player after 5*F1_0 (5 seconds) (original behaviour).

Ours:
```c
				if ((approx_time - LastPacketTime[i]) > (5*F1_0))
					network_timeout_player(i);
```

Proposed repair:
```c
Applies to all network games. An original 1.5 player in the same game still drops him after 5 seconds, so the two can disagree for a moment.
```

### G08. Safety net for invisible ships removed

`main/network.c` network_read_pdata_packet, line 2954 · source: D1X bugfix

In the original a position packet marked 'visible' makes a hidden ship appear again, which covers a lost 'reappear' message. D1X disabled it because it undid the ignore command. Since D1X does not confirm 'reappear' messages either, a player whose message is lost stays invisible until he fires. A port without the ignore command should keep the original lines. (Network, original `main/network.c:2966`, D1X `main/network.c:3776`, confidence high) Our tree: network.c still turns a ghosted ship visible when a position packet says it is a polygon object (the original safety net is present).

Ours:
```c
	if ((TheirObj->render_type != pd->obj_render_type) && (pd->obj_render_type == RT_POLYOBJ))
		multi_make_ghost_player(TheirPlayernum);
```

Proposed repair:
```c
In the original a position packet marked 'visible' makes a hidden ship appear again, which covers a lost 'reappear' message. D1X disabled it because it undid the ignore command. Since D1X does not confirm 'reappear' messages either, a player whose message is lost stays invisible until he fires. A port without the ignore command should keep the original lines.
```

### D01. Demo playback draws the rod of a materialising robot with random orientation

`main/newdemo.c` nd_read_shortpos, line 1065

BUGS.md section 3, found while comparing demos: main/newdemo.c: nd_read_shortpos does not read the orientation of the rod of a materialising robot, so it is drawn with random orientation; miniboss.dem shows it. Our tree: nd_read_shortpos (and nd_write_shortpos) handle the orientation only for polygon, hostage, morph and camera objects; for the materialising effect (VCLIP_MORPHING_ROBOT, RT_FIREBALL) it is taken from the segment. The documents give no repair. The branch port-fixes only adds a segment number check there.

Ours:
```c
	render_type = obj->render_type;
	if (((render_type == RT_POLYOBJ) || (render_type == RT_HOSTAGE) || (render_type == RT_MORPH)) || (obj->type == OBJ_CAMERA)) {
		for (i = 0; i < 9; i++)
			nd_read_byte(&(sp.bytemat[i]));
	}
...
	my_extract_shortpos(obj, &sp);
	if ((obj->id == VCLIP_MORPHING_ROBOT) && (render_type == RT_FIREBALL) && (obj->control_type == CT_EXPLOSION))
		extract_orient_from_segment(&obj->orient,&Segments[obj->segnum]);
```

### B19. Recording a demo until the disk is nearly full throws the player out

`main/newdemo.c` newdemo_record_start_frame, line 1511 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Recording a demo until the disk is nearly full throws the player out of the game (main/newdemo.c:1529)". MAP.md B19 (Main loop, HUD, original main/newdemo.c:1529, D1X main/render.c:1766, confidence high, checked): When the demo reaches the free space measured at the start (minus 100 KB), newdemo_write sets Newdemo_no_space and the next frame calls newdemo_stop_playback instead of newdemo_stop_recording: it closes the playback file, jumps to the main menu and never saves the demo. D1X only avoids this by checking free disk space every frame in render_frame; the wrong call is still in its newdemo.c, and outside DOS and Windows its free-space function returns a constant, so nothing is protected there. For a port, correct the call in newdemo_record_start_frame instead.

The other ports: Known as B19. Addition: newdemo_stop_playback does fclose(infile); infile is NULL if no demo was played in this session (glibc fclose(NULL) faults) or a FILE already closed by the last playback (double fclose, undefined behaviour), so on Linux this is a crash rather than a return to the menu. outfile stays open and tmpdemo.dem is never renamed. Our _dos_getdiskfree caps free space at 65535 clusters of 32 KB, so Newdemo_size is at most about 2 GB minus 100000 bytes; with less free disk space the limit comes earlier. (DXX-Rebirth, current code)

Ours:
```c
void newdemo_record_start_frame(int frame_number, fix frame_time )
{
	if (Newdemo_no_space) {
		newdemo_stop_playback();
		return;
	}
```

Proposed repair:
```c
Call newdemo_stop_recording instead of newdemo_stop_playback in newdemo_record_start_frame.
```

### B11. Rewinding a demo could show the player cloaked, invulnerable and with all keys

`main/newdemo.c` newdemo_read_frame_information, line 2382 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Rewinding a demo could show the player cloaked, invulnerable and with all keys (main/newdemo.c:2404)". MAP.md B11 (Gameplay, original main/newdemo.c:2404, D1X main/newdemo.c:2433, confidence high, checked): The marker 0xffff means 'previous state unknown', but an operator precedence mistake ignores it in continuous rewind and loads it as real flags. It is recorded at the start of a level and whenever the cockpit is set up again, and lasts until the next flag event. Our tree: the commit "Fix compiler warnings" added brackets that keep the original meaning, so the test of oflags still applies only to ND_STATE_ONEFRAMEBACKWARD.

Ours:
```c
			oflags = Players[Player_num].flags >> 16;
			Players[Player_num].flags &= 0xffff;

			if ((Newdemo_vcr_state == ND_STATE_REWINDING) || ((Newdemo_vcr_state == ND_STATE_ONEFRAMEBACKWARD) && (oflags != 0xffff))) {
```

Proposed repair:
```c
Apply the 0xffff test to both rewind states: ((Newdemo_vcr_state == ND_STATE_REWINDING) || (Newdemo_vcr_state == ND_STATE_ONEFRAMEBACKWARD)) && (oflags != 0xffff).
```

### G06. Destroyed objects still move for one frame while the player is dead

`main/object.c` object_move_all, line 2010 · source: D1X bugfix

A side effect of the movable death camera. Objects that expire in that frame are passed to the physics code; a slow weapon that has just been deleted has no valid segment at that point, which is a possible crash. Not a fix, do not copy. (Gameplay, D1X `main/object.c:2039`, confidence medium) Our tree: object_move_all skips objects flagged OF_SHOULD_BE_DEAD, so nothing that expired is passed to the physics code (original behaviour).

Ours:
```c
	#ifndef DEMO_ONLY
	for (i=0;i<=Highest_object_index;i++) {
		if ( (objp->type != OBJ_NONE) && (!(objp->flags&OF_SHOULD_BE_DEAD)) )	{
			object_move_one( objp );
		}
		objp++;
```

Proposed repair:
```c
A side effect of the movable death camera. Objects that expire in that frame are passed to the physics code; a slow weapon that has just been deleted has no valid segment at that point, which is a possible crash. Not a fix, do not copy.
```

### B09. First vulcan ammo pickup blocked firing for a second without changing weapon

`main/powerup.c` pick_up_vulcan_ammo, line 335 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "First vulcan ammo pickup blocked firing for a second without changing weapon (main/powerup.c:364)". MAP.md B09 (Gameplay, original main/powerup.c:364, D1X main/powerup.c:377, confidence high, partly): With an empty vulcan owned and lasers selected, picking up ammo runs the full weapon change (sound, 1 second delay, demo record), then the old weapon number is put back. The player hears a weapon change, stays on lasers and cannot fire for a second. D1X lets the change to vulcan happen if autoselect allows it.

Ours:
```c
	int	pwsave = Primary_weapon;		// Ugh, save selected primary weapon around the picking up of the ammo.  I apologize for this code.  Matthew A. Toschlog
	if (pick_up_ammo(CLASS_PRIMARY, VULCAN_INDEX, VULCAN_AMMO_AMOUNT)) {
		powerup_basic(7, 14, 21, VULCAN_AMMO_SCORE, "%s!", TXT_VULCAN_AMMO);
		used = 1;
	} else {
		HUD_init_message("%s %d %s!",TXT_ALREADY_HAVE,f2i(VULCAN_AMMO_SCALE * Primary_ammo_max[VULCAN_INDEX]),TXT_VULCAN_ROUNDS);
		used = 0;
	}
	Primary_weapon = pwsave;
```

Proposed repair:
```c
D1X lets the change to vulcan happen if autoselect allows it (no restore of the old weapon number).
```

### B07. Multiplayer: a second vulcan cannon was used up as ammunition

`main/powerup.c` do_powerup, line 443 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Multiplayer: a second vulcan cannon was used up as ammunition (main/powerup.c:486)". MAP.md B07 (Gameplay, original main/powerup.c:486, D1X main/powerup.c:534, confidence medium, partly): All other weapon pickups leave the item in place in multiplayer if the player already has that weapon. The vulcan case lacks this test, so flying over a second cannon removes it from the level and gives only 1250 rounds (98 internal units), whatever it contained. Judged a defect because the other weapons have the test; it also changes multiplayer balance. Compatible with 1.5. Disputed on the descent-source list in 1998: some players called it intended. In Descent 2 Parallax changed it: in multiplayer the cannon stays and only its spare ammunition is taken. BUGS.md: "B07 was disputed as intended; in Descent 2 Parallax leaves the cannon in place in multiplayer."

Ours:
```c
		case	POW_VULCAN_WEAPON:
			if ((used = pick_up_primary(VULCAN_INDEX)) != 0) {
				vulcan_ammo_to_add_with_cannon = obj->ctype.powerup_info.count;
				if (vulcan_ammo_to_add_with_cannon < VULCAN_WEAPON_AMMO_AMOUNT) vulcan_ammo_to_add_with_cannon = VULCAN_WEAPON_AMMO_AMOUNT;
				pick_up_ammo(CLASS_PRIMARY, VULCAN_INDEX, vulcan_ammo_to_add_with_cannon);
			}
			if (!used)
				used = pick_up_vulcan_ammo();
			break;
```

### D02. Reads a short at an odd address: faults on a 68000, fine on 68020+

`main/render.c` rotate_list, line 722

BUGS.md section 3, found while comparing demos: main/render.c:927: reads a short at an odd address: faults on a 68000, fine on 68020 and up. Our tree: rotate_list reads the vertex numbers it is given (seg->verts) as shorts. The documents give no repair.

Ours:
```c
g3s_codes rotate_list(int nv,short *pointnumlist)
{
	int i,pnum;
	g3s_point *pnt;
	g3s_codes cc;

	cc.and = 0xff;  cc.or = 0;

	for (i=0;i<nv;i++) {

		pnum = pointnumlist[i];
```

### H08. Segments are drawn more than once if char is signed

`main/render.c` render_mine, line 1884 · source: D1X bugfix

MAP.md H08 "Segments are drawn more than once if char is signed" (Main loop, HUD, original main/render.c:2118, D1X main/render.c:2199, confidence high, partly): visited[] is declared as plain char, set to 255 and then compared with 255. Watcom's char is unsigned, so it works in the original; with gcc on x86 the comparison never matches and the check against drawing a segment twice is lost. D1X casts at the comparison; declaring the array as ubyte is cleaner. BUGS.md: "H02 H06 H08 H21 (unsigned char) are covered by -funsigned-char in the Makefile"; ud1/Makefile compiles with -funsigned-char, so the code was left as it is. Our tree: visited is still declared as char (render.c:953).

### B08. Fusion cannon without energy stayed selected instead of switching weapon

`main/weapon.c` player_has_weapon, line 284 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Fusion cannon without energy stayed selected instead of switching weapon (main/weapon.c:284)". MAP.md B08 (Gameplay, original main/weapon.c:284, D1X main/weapon.c:326, confidence medium, partly): The weapon data gives fusion an energy cost of 0, so it always counts as ready although the firing code needs 2 units. With less energy the trigger does nothing and no other weapon is chosen. Do not copy only this test: the original selection loop (vanilla main/weapon.c:423) skips fusion before its exit test and would then never end if no other weapon can fire. Our tree: the selection loop is at weapon.c:421-427 (auto_select_weapon).

The other ports: The FUSION_INDEX continue comes before the cur_weapon == Primary_weapon exit test, so with Primary_weapon == FUSION_INDEX and no other weapon at HAS_ALL the loop spins forever. With the current player_has_weapon fusion is always HAS_ALL when owned (energy_usage 0, ammo_usage 0, energy clamped to >= 0) and primary_weapon_flags are only cleared together with Primary_weapon = 0 (gameseq.c:598), so it is unreachable now. It becomes reachable as soon as B08 is fixed by changing only the energy test; B08's note says so.

The other ports: Fusion's energy_usage is 0, so HAS_ENERGY_FLAG is always set, while game.c refuses to charge below F1_0*2. Still open in our code. Fixing it with Rebirth's energy >= F1_0*2 test alone makes the auto_select_weapon loop hang (C0786, B08 note), so both must change together. ([DXX-Rebirth a2b7e663d](https://github.com/dxx-rebirth/dxx-rebirth/commit/a2b7e663df5310bfad11a03e64dda97caf5ef043))

Ours:
```c
		if (Weapon_info[weapon_index].ammo_usage <= Players[Player_num].primary_ammo[weapon_num])
			return_value |= HAS_AMMO_FLAG;

		if (Weapon_info[weapon_index].energy_usage <= Players[Player_num].energy)
			return_value |= HAS_ENERGY_FLAG;
```

Proposed repair:
```c
D1X tests the 2 units fusion needs. Do not copy only this test: the selection loop (weapon.c:421) skips fusion before its exit test and would then never end if no other weapon can fire.
```

### B03. Fusion cannon kept its charge when switching to another weapon

`main/weapon.c` select_weapon, line 327 · source: D1X bugfix

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Fusion cannon kept its charge when switching to another weapon (main/weapon.c:316)". MAP.md B03 (Gameplay, original main/weapon.c:316, D1X main/weapon.c:381, confidence high, checked): Changing the primary weapon cancels the pending shot but leaves the accumulated charge. A player can charge, switch away, and later switch back and fire at once with full charge. Our tree: select_weapon clears Global_laser_firing_count, not Fusion_charge.

The other ports: select_weapon clears Global_laser_firing_count but not Fusion_charge; still open. Addition to B03: game.c subtracts the 2 energy start cost only when Fusion_charge == 0, so the next charge after switching back skips that cost, and a kept charge above F1_0*2 goes straight into the overcharge damage branch. Auto_fire_fusion_cannon_time is cleared when the weapon is not fusion, so no shot goes off meanwhile. ([DXX-Rebirth 66827b4b1](https://github.com/dxx-rebirth/dxx-rebirth/commit/66827b4b18fc0eaad8b21a37df95f8eb3d4e3c54))

Ours:
```c
		if (Primary_weapon != weapon_num) {
			if (wait_for_rearm) digi_play_sample_once( SOUND_GOOD_SELECTION_PRIMARY, F1_0 );
			#ifdef NETWORK
			if (Game_mode & GM_MULTI)	{
				if (wait_for_rearm) multi_send_play_sound(SOUND_GOOD_SELECTION_PRIMARY, F1_0);
			}
			#endif
			if (wait_for_rearm)
				Next_laser_fire_time = GameTime + REARM_TIME;
			else
				Next_laser_fire_time = 0;
			Global_laser_firing_count = 0;
```

### G05. Automatic weapon choice follows a priority list and prefers the vulcan when out of energy

`main/weapon.c` auto_select_weapon, line 417 · source: D1X bugfix

Default differences: an empty weapon is replaced by a loaded vulcan first, then by the highest priority including fusion (the original steps down one weapon at a time and never picks fusion). Concussion and homing pickups now also replace selected bombs, and running out of bombs selects a missile. (Gameplay, D1X `main/weapon.c:552`, confidence high) Our tree: weapon.c auto_select_weapon steps down one primary weapon at a time and never selects FUSION_INDEX; there is no vulcan-first rule or priority list, and pick_up_secondary selects a better missile only for higher indices (original behaviour).

Ours:
```c
				if (cur_weapon == FUSION_INDEX)
					continue;

				if (cur_weapon == Primary_weapon) {
					HUD_init_message(TXT_NO_PRIMARY);
					try_again = 0;				// Tried all weapons!
					select_weapon(0, 0, 0, 1);
				} else if (player_has_weapon(cur_weapon, 0) == HAS_ALL) {
```

Proposed repair:
```c
Default differences: an empty weapon is replaced by a loaded vulcan first, then by the highest priority including fusion (the original steps down one weapon at a time and never picks fusion). Concussion and homing pickups now also replace selected bombs, and running out of bombs selects a missile.
```

### G15. Different weapon is chosen when the current one runs out

`main/weapon.c` auto_select_weapon, line 423 · source: D1X bugfix

The default order tables rank fusion and the mega missile highest, so both can be chosen when the current weapon is empty; the vulcan is taken first if it has ammunition. In that situation the original never chooses fusion or the mega, and falls back to homing, then concussion (smart only after a mega). Weapons picked up are ranked the same way in both by default. The selection code itself is in weapon.c. (Main loop, HUD, D1X `main/reorder.c:15`, confidence high) Our tree: weapon.c auto_select_weapon steps down one primary weapon at a time and skips FUSION_INDEX; secondary falls back to smart (after mega), homing, then concussion (original behaviour). There is no reorder.c/priority table in our tree.

Ours:
```c
				if (cur_weapon == FUSION_INDEX)
					continue;
				if (Secondary_weapon > SMART_INDEX)
					if (player_has_weapon(SMART_INDEX, 1) == HAS_ALL) {
						select_weapon(SMART_INDEX, 1, 1, 1);
						goto weapon_selected;
					}
				if (player_has_weapon(HOMING_INDEX, 1) == HAS_ALL)
					select_weapon(HOMING_INDEX, 1, 1, 1);
				else if (player_has_weapon(CONCUSSION_INDEX, 1) == HAS_ALL)
					select_weapon(CONCUSSION_INDEX, 1, 1, 1);
```

Proposed repair:
```c
The default order tables rank fusion and the mega missile highest, so both can be chosen when the current weapon is empty; the vulcan is taken first if it has ammunition. In that situation the original never chooses fusion or the mega, and falls back to homing, then concussion (smart only after a mega). Weapons picked up are ranked the same way in both by default. The selection code itself is in weapon.c.
```

### G26. C vector average rounds towards zero, original rounds down

`vecmat/vecmat.asm` vm_vec_avg, line 307 · source: D1X bugfix

Divide by 2 replaces an arithmetic shift, so negative odd sums differ by one unit (1/65536). Used for boss teleport points, explosion points and debris centres. No visible effect, but not bit-exact. (Engine, D1X `maths/vecmat.c:115`, confidence high) Our tree: vm_vec_avg in vecmat.asm uses sar ebx,1 (round down) for each component (original behaviour). The D1X C version does not exist in our tree.

Ours:
```asm
	for	ofs,<x,y,z>
	 mov	ebx,[esi].ofs
	 add	ebx,[edi].ofs
	 sar	ebx,1
	 mov	[eax].ofs,ebx
	endm
```

Proposed repair:
```asm
Divide by 2 replaces an arithmetic shift, so negative odd sums differ by one unit (1/65536). Used for boss teleport points, explosion points and debris centres. No visible effect, but not bit-exact.
```

### T03. vm_vec_scale2 divides without an overflow check

`vecmat/vecmat.asm` vm_vec_scale2, line 389

BUGS.md section 1, found while testing the assembly fixes, open and harmless in the game as far as known: 3d/clipper.asm:107, 3d/rod.asm:315 and vecmat/vecmat.asm:389 divide without an overflow check. Faults only with coordinates outside the range the game uses (random tests). BUGS.md lists the three places in one bullet; T01, T02 and T03 are one entry per place. This entry: vecmat.asm, the idiv of vm_vec_scale2.

Ours:
```asm
	or	ecx,ecx	; @mk, 01/04/94, prevent divide overflow
	je	vmvs_out
	for	ofs,<x,y,z>
	 mov	eax,[edi].ofs
	 imul	ebx
	 idiv	ecx
	 mov	[edi].ofs,eax
	endm

vmvs_out:	popm	eax,edx
	ret
```

### G25. C dot product wraps on overflow where the original clamps

`vecmat/vecmat.asm` vm_vec_dotprod, line 681 · source: D1X bugfix

The assembly returns +/-32767.99 when the result does not fit; the C version returns the low bits, possibly with the wrong sign. Most callers pass normalised vectors, so it should rarely matter, but a port should add the clamp to vm_vec_dotprod. The matrix multiply and rotate did not clamp in the original either, yet the C vm_vec_rotate uses vm_vec_dotprod, so clamp only outside it. (Engine, D1X `maths/vecmat.c:190`, confidence high) Our tree: vm_vec_dotprod in vecmat.asm clamps to +/-7fffffffh on overflow (original behaviour). The D1X C version does not exist in our tree.

Ours:
```asm
	sar	edx,16	;get real sign from high word
	mov	ebx,edx
	cdq		;get sign of our result 
	cmp	bx,dx	;same sign?
	je	no_oflow
	;;debug_brk	'overflow in vm_vec_dotprod'
	mov	eax,7fffffffh
	or	ebx,ebx	;check desired sign
	jns	no_oflow
	neg	eax
no_oflow:
```

Proposed repair:
```asm
The assembly returns +/-32767.99 when the result does not fit; the C version returns the low bits, possibly with the wrong sign. Most callers pass normalised vectors, so it should rarely matter, but a port should add the clamp to vm_vec_dotprod. The matrix multiply and rotate did not clamp in the original either, yet the C vm_vec_rotate uses vm_vec_dotprod, so clamp only outside it.
```

### G24. C cross-product helper shrinks tiny vectors instead of enlarging them

`vecmat/vecmat.asm` check_vec, line 828 · source: D1X bugfix

Before computing a surface normal, the original shifts small edge vectors left for precision; the C version shifts right. In a model, edges below 1/2 unit lose precision and edges of 1/16 unit or less give a wrong or almost zero normal. This can affect very small walls in add-on levels and polygons of robots that are just materialising. Error from the Mac source; D1X builds without assembly have it. Change the second group of >>= to <<=. (Engine, D1X `maths/vecmat.c:436`, confidence high, checked) Our tree: check_vec in vecmat.asm shifts small edge vectors left (sal) before the cross product, the original behaviour. The D1X C vecmat.c code does not exist in our tree.

Ours:
```asm
not_too_big:	test	ebx,0ffff8000h
	jnz	not_too_small
check_4_up:	test	ebx,0fffff000h
	jnz	check_2_up
	add	cl,4
	sal	ebx,4
	jmp	check_4_up
	sal	[esi].x,cl
	sal	[esi].y,cl
	sal	[esi].z,cl
```

Proposed repair:
```asm
Before computing a surface normal, the original shifts small edge vectors left for precision; the C version shifts right. In a model, edges below 1/2 unit lose precision and edges of 1/16 unit or less give a wrong or almost zero normal. This can affect very small walls in add-on levels and polygons of robots that are just materialising. Error from the Mac source; D1X builds without assembly have it. Change the second group of >>= to <<=.
```

## Plausible (74)

### C0054. Colour cache keeps indices of the old palette after credits switch palettes

`2d/palette.c` gr_use_palette_table, line 210 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth ae3dc7f93](https://github.com/dxx-rebirth/dxx-rebirth/commit/ae3dc7f934b9137c57ae0f629f413cc8f67eb07b), [DXX-Rebirth 8b74c5fcf](https://github.com/dxx-rebirth/dxx-rebirth/commit/8b74c5fcff2fd1324a3469fe5004197e01a1c19c)

Num_computed_colors is never reset anywhere in our tree (not in gr_use_palette_table, not in gr_palette_load), so the 32 entry cache of gr_find_closest_color survives palette changes. credits.c loads credits.256 and then remaps colour fonts (build_colormap_good) and stars.pcx through gr_find_closest_color, and later loads palette.256 again while the cache holds credits.256 indices. credits.256 and palette.256 agree in only 2 of 256 entries (checked in the stock hog), e.g. palette.256 index 48 (61,61,61) is (63,57,26) in credits.256. Not settled: which (r,g,b) triples are in the cache at the moment of the switch and whether a later request hits one exactly (font1-1/font2-2 palettes equal palette.256, so hits during credits are likely, but which glyph colours change I did not trace).

Ours:
```c
cfread( gr_palette, 256*3, 1, fp );
cfread( gr_fade_table, 256*34, 1, fp );
cfclose(fp);

// This is the TRANSPARENCY COLOR
for (i=0; i<GR_FADE_LEVELS; i++ )	{
	gr_fade_table[i*256+255] = 255;
}
```

Proposed repair:
```c
Move 'int Num_computed_colors=0;' above gr_use_palette_table and add after the loop:
	Num_computed_colors = 0;	// cached indices belong to the old palette
```

### C0795. Concave model polygon clipped by several screen edges can overrun Vbuf and the temp point pool

`3d/clipper.asm` get_temp_point, line 86 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth cdf0d887f](https://github.com/dxx-rebirth/dxx-rebirth/commit/cdf0d887f6091193b8f7348c68c9cfaed75b3bcb)

clip_plane writes one output entry per kept vertex and two per off-plane vertex whose neighbours are both on, with no limit on the destination list (Vbuf0/Vbuf1, 100 entries each, and it also appends two entries at [src+nverts*4]). get_temp_point takes free_points[free_point_num] with the range check only in debug builds, so past 100 live temp points it uses the dword free_point_num as a point pointer and writes p3_flags through it. A convex polygon gains at most one vertex per plane, so stock models and 3/4-vertex level sides cannot get there; it needs a concave or self-intersecting model polygon whose vertices alternate across the planes. Not settled: whether a polygon of at most 25 vertices (more already overruns point_list, BUGS.md C0005) can really pass 100 points through the four planes.

Ours:
```asm
get_temp_point:	mov	ebp,free_point_num
	mov	ebp,free_points[ebp*4]
	inc	free_point_num
	mov	[ebp].p3_flags,PF_TEMP_POINT	;clear proj,set temp
...
	mov	[edi],eax	;store in dest list
	add	edi,4
```

Proposed repair:
```asm
In get_temp_point, when free_point_num >= MAX_POINTS_IN_POLY, set a flag that makes g3_draw_poly/g3_draw_tmap give up the polygon (free the points and return), or reject model polygons that are not convex when the model is validated.
```

### C0805. Engine glow of a back-facing polygon lights the next textured polygon of the model instead

`3d/interp.asm` op_tmappoly, line 315 · wrong drawing · older or shareware data · source: [DXX-Rebirth 8208ab9e5](https://github.com/dxx-rebirth/dxx-rebirth/commit/8208ab9e53b0198f08ea033b8463e1c8b39ff0a7)

op_glow sets the global glow_num; op_tmappoly clears it only on the facing path (mov glow_num,-1 after using it), and only g3_draw_polygon_model's entry resets it, not op_sortnorm/op_subcall. So when the polygon after a GLOW record faces away, the next facing TMAPPOLY anywhere later in the walk gets glow_values[0] (engine_glow_value, 0.2..1.0) as its light. The Mac C original resets glow_num on every recursive entry, which limits this to the rest of one list. Simulated on the 1.5 DESCENT.PIG with all sortnorm orders: the only models with GLOW are 43 (player ship), 44 (its simpler model) and 45 (dying ship); 43 and 44 end with their glow polygons, and only model 45 drawn whole leaks (into one later polygon), but model 45 is drawn only per submodel (explode_model sets subobj_flags=1 right after switching to it), where no leak occurs. Not settled: other data versions or modified pigs.

Ours:
```asm
	call	g3_check_normal_facing
	jng	tmap_not_facing
...
	mov	eax,[esi+eax*4]
	mov	glow_num,-1
...
;op_sortnorm/op_subcall: call_next without resetting glow_num
```

Proposed repair:
```asm
tmap_not_facing:	mov	glow_num,-1	;a glow applies to the next polygon only
	mov	ebx,ecx
```

### C0393. Level sounds started during level load use the previous level's viewer index

`arch/sdl/digi.c` digi_link_sound_to_pos2, line 784 · wrong sound · normal play, 1.5 data · source: [DXX-Rebirth d2640462c](https://github.com/dxx-rebirth/dxx-rebirth/commit/d2640462cb9e816e72816b3b8ad8635484f873da)

LoadLevel calls set_sound_sources (gameseq.c:906) before StartNewLevelSub sets Viewer (gameseq.c:1392). Viewer still points at Objects[old player objnum], which now holds whatever object of the new level has that index, and digi_link_sound_to_pos2 computes the first volume and pan of every forever sound from its position and segnum; digi_sync_sounds recomputes them on the next frame, so normally this is one wrong frame. If that slot is unused in the new level, reset_objects gave it segnum -1 and find_connected_distance starts from Segments[-1]. Whether a stock level change hits an unused slot (player object index of one level beyond the object count of the next) was not checked.

Ours:
```c
digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum,
                   &SoundObjects[i].position, SoundObjects[i].segnum, SoundObjects[i].max_volume,
                   &SoundObjects[i].volume, &SoundObjects[i].pan, SoundObjects[i].max_distance );
```

Proposed repair:
```c
if (Viewer->segnum >= 0 && Viewer->segnum <= Highest_segment_index)
	digi_get_sound_loc( &Viewer->orient, &Viewer->pos, Viewer->segnum,
	                   &SoundObjects[i].position, SoundObjects[i].segnum, SoundObjects[i].max_volume,
	                   &SoundObjects[i].volume, &SoundObjects[i].pan, SoundObjects[i].max_distance );
```

### C0069. Boss looping sound stops when the boss signature exceeds 32767

`arch/sdl/digi.c` digi_sync_sounds, line 889 · wrong sound · third-party levels or missions · source: DXX-Rebirth, current code

SoundObjects[].objsignature is a short, object.signature an int; a signature above 32767 is stored truncated and the comparison in digi_sync_sounds fails, so the sound is treated as orphaned and stopped. Only forever sounds are linked to objects (non-forever ones return early), and the only forever callers are SOUND_BOSS_SHARE_SEE in ai.c (boss teleport) and multibot.c. A boss loaded from the level file gets a signature below the level's object count, and savegames keep it, so stock levels never reach it. Not settled: whether a level creates a boss after more than 32767 objects (e.g. a custom level whose matcen robot_flags include a boss type).

Ours:
```c
short			objsignature;
...
SoundObjects[i].objsignature = Objects[objnum].signature;
...
if ((objp->type==OBJ_NONE) || (objp->signature!=SoundObjects[i].objsignature))	{
```

Proposed repair:
```c
int			objsignature;
```

### C0082. Truncated level or data file leaves the previous level's data in use

`cfile/cfile.c` cfread, line 360 · memory or data corruption · damaged or hostile file · source: [Chocolate Descent fedfe43ac](https://github.com/InsanityBringer/ChocolateDescent/commit/fedfe43ac26ce31acf815b3f4e692f09f69fabcf)

cfread returns EOF without reading anything when the request passes the end of the file, and the level loaders (load_mine_data_compiled_new, gamesave.c) ignore the result, so a truncated .rdl keeps vertices, segments and objects of the previous level or uninitialised values. What I could not settle is whether this alone leads to a memory fault: the stale values stay within the arrays of the previous level, but they no longer match the counts of the new one. Choco makes the read helpers call Error() on a short read.

Ours:
```c
if ((fp->raw_position+(elsize*nelem)) > fp->size ) return EOF;
...
cfread( &temp_ushort, sizeof(ushort), 1, LoadFile );		// 2 bytes = Num_vertices
Num_vertices = temp_ushort;
```

Proposed repair:
```c
/* level loaders: count short reads and fail the load, e.g. */
if (cfread( Vertices, sizeof(vms_vector), Num_vertices, LoadFile ) != Num_vertices)
	return 1;
```

### C0117. Hit hiding robots never leave their hiding spot: switch uses mode constants

`main/ai.c` do_ai_robot_hit, line 1786 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth 6e1a1873c](https://github.com/dxx-rebirth/dxx-rebirth/commit/6e1a1873ccf64e0b4f203c9a78c3e76d3a764b9f)

The switch is on ai_info.behavior, which do_ai_frame and init_ai_object keep in 0x80..0x85 (AIB_*), but the cases are AIM_HIDE (5) and AIM_STILL (0), so neither can match and the function does nothing. Intended: a hit AIB_HIDE robot gets SUBMODE = AISM_GOHIDE, which ai_follow_path needs to move again (it returns while SUBMODE == AISM_HIDING and behavior == AIB_HIDE); a hit AIB_STILL robot would start chasing. Not settled: whether stock levels contain AIB_HIDE robots (behavior comes only from level files; not checked). Rebirth repairs only the AIB_HIDE case and leaves AIB_STILL empty on purpose, because chasing made bosses move; both are changes to original 1.5 behaviour.

Ours:
```c
switch (objp->ctype.ai_info.behavior) {
	case AIM_HIDE:
		objp->ctype.ai_info.SUBMODE = AISM_GOHIDE;
		break;
	case AIM_STILL:
		Ai_local_info[objp-Objects].mode = AIM_CHASE_OBJECT;
		break;
}
```

Proposed repair:
```c
switch (objp->ctype.ai_info.behavior) {
	case AIB_HIDE:
		objp->ctype.ai_info.SUBMODE = AISM_GOHIDE;
		break;
}
```

### C0144. Distant path-following robots jump to the next point 4 times too often

`main/aipath.c` ai_follow_path, line 894 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth aa8286c1d](https://github.com/dxx-rebirth/dxx-rebirth/commit/aa8286c1d6967d82e780e1fbf1bf730c1abe51e4)

prob is a fix fraction below F1_0 (0..65535), rand() is the 15 bit Watcom one, so rand_num>>1 is 0..16383. The jump happens with probability prob/16384 instead of prob/65536, and always once distance_travellable >= dist_to_goal/4. Robots more than 200 units from the player therefore advance about 4 times faster than the max_speed/2 the code computes. Open: whether Parallax tuned this on purpose; their Descent 2 code has the whole shortcut under #if 0 and Rebirth removed it for D1.

Ours:
```c
fix	prob = fixdiv(distance_travellable, dist_to_goal);

int	rand_num = rand();
if ( (rand_num >> 1) < prob)
	move_object_to_goal(objp, &goal_point, goal_seg);
```

Proposed repair:
```c
if ( (rand_num << 1) < prob)	//	rand() is 15 bits, prob a 16 bit fraction
```

### C0160. Large custom level: opening the automap ends the game with "Edge list full!"

`main/automap.c` automap_find_edge, line 899 · crash or hang · third-party levels or missions · source: DXX-Rebirth, current code

Max_edges = min(4*Num_vertices, 6000). add_one_edge() stops adding at Max_edges, which leaves no empty slot; add_one_unknown_edge() has no such test, and its probe for an edge not in the full table wraps around and calls Error(). Stock levels fit (the 6000 was measured on them). Open: whether real custom levels (up to 800 segments, many grates with 2 extra edges each) exceed the limit.

Ours:
```c
Max_edges = min(MAX_EDGES_FROM_VERTS(Num_vertices),MAX_EDGES);
...
if (++hash==Max_edges) hash=0;
if (hash==oldhash) Error("Edge list full!");
```

Proposed repair:
```c
void add_one_unknown_edge( short va, short vb )	{
	...
	if ( Num_edges >= Max_edges)
		return;
	found = automap_find_edge(va,vb,&e);
```

### C0157. Reactor segment drawn red in the automap on levels without a reactor

`main/automap.c` add_segment_edges, line 1014 · wrong drawing · normal play, 1.5 data · source: DXX-Rebirth, current code, DXX-Redux, current code

Segments with special SEGMENT_IS_CONTROLCEN get the reactor colour regardless of Control_center_present, which is 0 on boss levels in single player (init_controlcen_for_level ghosts the reactor). Descent 2 tests Control_center_present here. Open: whether any stock D1 boss level has a SEGMENT_IS_CONTROLCEN segment that the map shows (e.g. with the map powerup); not checked in the level files.

Ours:
```c
case SEGMENT_IS_CONTROLCEN:
	color = BM_XRGB( 29, 0, 0 );
	break;
```

Proposed repair:
```c
case SEGMENT_IS_CONTROLCEN:
	if (Control_center_present)
		color = BM_XRGB( 29, 0, 0 );
	break;
```

### C0167. Dead reactor keeps making fireballs after the local player left the level

`main/cntrlcen.c` do_controlcen_dead_frame, line 201 · minor · multiplayer (not reachable now) · source: DXX-Rebirth, current code

The code is as claimed: there is no test of Players[Player_num].connected, so while the countdown runs fireballs are created on the dead reactor also after the local player has escaped in a multiplayer game. Multiplayer only, not checked further.

Ours:
```c
if (!Control_center_present)
	return;

if ((Dead_controlcen_object_num != -1) && (Fuelcen_seconds_left > 0))
	if (rand() < FrameTime*4)
```

Proposed repair:
```c
if ((Game_mode & GM_MULTI) && (Players[Player_num].connected != 1))
	return;
```

### C0181. Score for a robot killed by bumping depends on unrelated union bytes

`main/collide.c` apply_force_damage, line 542 · minor · normal play, 1.5 data · source: [DXX-Rebirth bcb3f6b48](https://github.com/dxx-rebirth/dxx-rebirth/commit/bcb3f6b486ea70bce5d772c7848d820fa9d3d177)

Force damage comes only from bump_two_objects with damage_flag 1, so other_obj is a player, robot or clutter, never a weapon; ctype.laser_info.parent_signature then reads bytes 4-7 of another union member. For a robot it is ai_info.flags[3..6] (PATH_DIR, SUBMODE, GOALSIDE, CLOAKED); for the player object read_object never sets ctype (CT_FLYING), so it holds zero from the start or stale bytes of the previous level's object in that slot. Whether ramming a robot to death scores therefore depends on the console object's number (its signature is its index at load, gamesave.c:932) and on those bytes; a robot killed by another robot's bump can score. Not settled which stock levels give which result.

Ours:
```c
if (result && (other_obj->ctype.laser_info.parent_signature == ConsoleObject->signature))
	add_points_to_score(Robot_info[obj->id].score_value);
```

Proposed repair:
```c
if (result && (other_obj == ConsoleObject))
	add_points_to_score(Robot_info[obj->id].score_value);
```

### C0180. Bump damage from robots and objects in contact is applied per collision, grows with frame rate

`main/collide.c` apply_force_damage, line 548 · wrong game behaviour · high frame rate · source: [DXX-Rebirth f1544295d](https://github.com/dxx-rebirth/dxx-rebirth/commit/f1544295dd5e183a687a4f0e828db7c0c10b23d5)

bump_two_objects(...,1) is called for robot-player, robot-robot, player-clutter, player-player and player-reactor contacts, and apply_force_damage turns each bump into damage from the relative velocity, without FrameTime and without a minimum. A claw robot (attack_type) that keeps pushing into the player collides again in each frame, so the damage per second rises with the frame rate. Descent 2 added damage = fixmul(damage, FrameTime*2) for claw robots and a FORCE_DAMAGE_THRESHOLD of F1_0/3 for all force damage. Not settled: how many contact collisions per second happen in practice at a given frame rate (bump pushes the objects apart); this needs a measurement.

Ours:
```c
damage = fixdiv(force,obj->mtype.phys_info.mass) / 8;
...
case OBJ_PLAYER:

	apply_damage_to_player(obj,other_obj,damage);
	break;
```

Proposed repair:
```c
case OBJ_PLAYER:
	if ((other_obj->type == OBJ_ROBOT) && (Robot_info[other_obj->id].attack_type))
		damage = fixmul(damage, FrameTime*2);
	apply_damage_to_player(obj,other_obj,damage);
	break;
```

### C0196. Network: robot touched by a remote player is bumped and damaged on both machines

`main/collide.c` collide_robot_and_player, line 1058 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth 83f64ec08](https://github.com/dxx-rebirth/dxx-rebirth/commit/83f64ec08027fc1e8fad7471d44029d9ae7574a8)

The code is as claimed: for a remote player the function only requests control of the robot and then still runs bump_two_objects with damage, which the remote machine does as well. Multiplayer only, not checked further.

Ours:
```c
else
	multi_robot_request_change(robot, player->id);
#endif

digi_link_sound_to_pos( SOUND_ROBOT_HIT_PLAYER, player->segnum, 0, collision_point, 0, F1_0 );
bump_two_objects(robot, player, 1);
```

Proposed repair:
```c
else {
	multi_robot_request_change(robot, player->id);
	return;
}
```

### C0198. Contact sound started on every collision, more often at higher frame rates

`main/collide.c` collide_robot_and_player, line 1061 · wrong sound · high frame rate · source: DXX-Rebirth, current code

collide_robot_and_player, collide_player_and_controlcen, collide_player_and_clutter and collide_player_and_player start SOUND_ROBOT_HIT_PLAYER on each collision without a time limit. While objects stay in contact the collision repeats in consecutive frames, so the number of sounds per second follows the frame rate. Not settled: how many contact collisions per second actually occur (bumps push the objects apart).

Ours:
```c
digi_link_sound_to_pos( SOUND_ROBOT_HIT_PLAYER, player->segnum, 0, collision_point, 0, F1_0 );
bump_two_objects(robot, player, 1);
```

Proposed repair:
```c
static fix Last_contact_sound_time;
if ((GameTime > Last_contact_sound_time + F1_0/3) || (GameTime < Last_contact_sound_time)) {
	Last_contact_sound_time = GameTime;
	digi_link_sound_to_pos( SOUND_ROBOT_HIT_PLAYER, player->segnum, 0, collision_point, 0, F1_0 );
}
```

### C0170. Anarchy reactor becomes invulnerable again for control_invul_time at the start of every hour

`main/collide.c` apply_damage_to_controlcen, line 1102 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth 9990b806a](https://github.com/dxx-rebirth/dxx-rebirth/commit/9990b806a5649a3fe71e0eac6a7d3a3514f4188d)

The code is as claimed: update_player_stats (gameseq.c:661-664) subtracts i2f(3600) from time_level and increments hours_level every hour, but the invulnerability test and the displayed minutes/seconds use only time_level. In a non-coop network game that stays on one level for over an hour the reactor is invulnerable again for control_invul_time. network.c:980 also sends only time_level as level_time. Multiplayer only, not checked further.

Ours:
```c
if ((Game_mode & GM_MULTI) && !(Game_mode & GM_MULTI_COOP) && (Players[Player_num].time_level < Netgame.control_invul_time))
{
	if (Objects[who].id == Player_num) {
		int secs = f2i(Netgame.control_invul_time-Players[Player_num].time_level) % 60;
```

Proposed repair:
```c
if ((Game_mode & GM_MULTI) && !(Game_mode & GM_MULTI_COOP) && (Players[Player_num].hours_level == 0) && (Players[Player_num].time_level < Netgame.control_invul_time))
```

### C0189. Player/reactor collision checks the reactor's id instead of the player's

`main/collide.c` collide_player_and_controlcen, line 1144 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 5f51e4d68](https://github.com/dxx-rebirth/dxx-rebirth/commit/5f51e4d683e5435530d9125b4c866d009b88caef)

DO_COLLISION(OBJ_PLAYER, OBJ_CNTRLCEN, ...) calls the function with (player, reactor), but its parameters are named (controlcen, player). So player->id is the reactor's id and player->segnum the reactor's segment. In single player the reactor's id (0 in level files) equals Player_num 0 and the result is right by accident; with Player_num != 0 bumping the reactor does not set Control_center_been_hit. bump_two_objects is symmetric and unaffected. A custom level with a reactor id other than 0 would show it in single player too (guess, not checked in data).

Ours:
```c
void collide_player_and_controlcen( object * controlcen, object * player, vms_vector *collision_point )
{ 
	if (player->id == Player_num) {
		Control_center_been_hit = 1;
		ai_do_cloak_stuff();
```

Proposed repair:
```c
void collide_player_and_controlcen( object * player, object * controlcen, vms_vector *collision_point )
```

### C0201. Fusion bolt damages a clutter object in every frame of overlap

`main/collide.c` collide_weapon_and_clutter, line 1213 · minor · third-party levels or missions

There is no last_hitobj check here and maybe_kill_weapon does not kill a persistent weapon, so the bolt subtracts its shields from the clutter object in each frame it overlaps it. Not settled: whether any stock level contains OBJ_CLUTTER objects; if none does, only custom levels are affected.

Ours:
```c
if ( clutter->shields >= 0 )
	clutter->shields -= weapon->shields;
...
maybe_kill_weapon(weapon,clutter);
```

Proposed repair:
```c
if (weapon->mtype.phys_info.flags & PF_PERSISTENT) {
	if (weapon->ctype.laser_info.last_hitobj == clutter-Objects)
		return;
	weapon->ctype.laser_info.last_hitobj = clutter-Objects;
}
```

### C0176. Robot kills not counted in multiplayer, matcens stop producing in co-op

`main/collide.c` apply_damage_to_robot, line 1259 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth eec2fb39d](https://github.com/dxx-rebirth/dxx-rebirth/commit/eec2fb39d655335ac9a59ee3fc3eb9d867e29e13), [DXX-Rebirth 6dd25cc06](https://github.com/dxx-rebirth/dxx-rebirth/commit/6dd25cc06408857ea50ff990f9ef15ef6cab9b7b), [DXX-Redux 3f53b590c](https://github.com/dxx-redux/dxx-redux/commit/3f53b590c2c5d75779f31c0a619f41b1de0e1aa7), [DXX-Redux 9360de25c](https://github.com/dxx-redux/dxx-redux/commit/9360de25cf65a5f5dc0565ffe1a76fb8c71ff0b1)

The code is as claimed: in GM_MULTI the function returns before num_kills_level/num_kills_total are incremented, and no other place increments num_kills_level (grep: only collide.c:1259). The matcen limit in fuelcen.c:587 (num_robots_level - num_kills_level >= Gamesave_num_org_robots + Num_extry_robots) therefore never sees kills in multiplayer and matcens stop after the limit. Multiplayer only, not checked further.

Ours:
```c
if (Game_mode & GM_MULTI) {
	if (multi_explode_robot_sub(robot-Objects, killer_objnum))
	{
		multi_send_robot_explode(robot-Objects, killer_objnum);
		return 1;
	}
	else
		return 0;
}
#endif
#endif

Players[Player_num].num_kills_level++;
```

Proposed repair:
```c
Move the two num_kills increments before the GM_MULTI block; in multi_do_robot_explode (multibot.c) count a successful remote kill on Players[0] (the player who runs the matcens).
```

### C0192. Network: bump damage between players repeats every frame until a position packet arrives

`main/collide.c` collide_player_and_player, line 1420 · wrong game behaviour · multiplayer (not reachable now) · source: DXX-Rebirth, current code

The code is as claimed: the bump is applied locally with damage on every collision, while the remote ship's position only changes when its packets arrive, so the collision and its damage repeat each frame in between. Multiplayer only, not checked further.

Ours:
```c
digi_link_sound_to_pos( SOUND_ROBOT_HIT_PLAYER, player1->segnum, 0, collision_point, 0, F1_0 );
bump_two_objects(player1, player2, 1);
```

### C0173. Kill credited to the last object that hit the player in his death frame

`main/collide.c` apply_damage_to_player, line 1579 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 26cb93d24](https://github.com/dxx-rebirth/dxx-rebirth/commit/26cb93d24f1753ed61d70bf867f9c2377981845c)

Player_is_dead is set only later in the frame, so after shields went below 0 every further hit in the same frame passes the checks, subtracts again and overwrites killer_objnum. killer_objnum is read only by multi_send_kill (multi.c:2250), so only the network kill tally is affected. Multiplayer only, not checked further.

Ours:
```c
Players[Player_num].shields -= damage;
...
if (Players[Player_num].shields < 0)	{
	Players[Player_num].killer_objnum = killer-Objects;
	player->flags |= OF_SHOULD_BE_DEAD;
```

Proposed repair:
```c
if (player->id == Player_num) {
	if (Players[Player_num].shields < 0)
		return;		//already dead this frame, keep first killer
```

### C0174. Death by matcen or ownerless shot stores a garbage killer object number

`main/collide.c` apply_damage_to_player, line 1579 · minor · multiplayer (not reachable now) · source: DXX-Rebirth, current code

collide_player_and_materialization_center passes killer NULL (line 1696) and collide_player_and_weapon passes NULL when parent_num is -1 (line 1596/1637). killer-Objects with killer NULL is a pointer difference with a null pointer: the result is minus the address of Objects divided by sizeof(object), truncated to the short killer_objnum. Only multi_send_kill uses it: multi_compute_kill and objnum_local_to_remote range check it, so the death is either not tallied or credited to whatever object has that number. In single player the value is never read.

Ours:
```c
Players[Player_num].killer_objnum = killer-Objects;
```

Proposed repair:
```c
Players[Player_num].killer_objnum = killer ? killer-Objects : -1;
```

### C0190. Matcen bump of a player uses an uninitialised direction vector

`main/collide.c` collide_player_and_materialization_center, line 1694 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth ecb39298f](https://github.com/dxx-rebirth/dxx-rebirth/commit/ecb39298f14bb8a757c4310d35310b8f3766af94)

exit_dir is assigned only for sides with WID_FLY_FLAG. If no side of the matcen segment is open (all exits are walls or closed doors) bump_one_object scales the stack garbage by 64*F1_0 and applies it as force, so the ship gets a random and possibly huge kick. Not settled: whether any stock matcen segment can have all its exits closed while the player is inside (a door that closes behind him); a custom level can do it. The robot version is a separate entry.

Ours:
```c
vms_vector	exit_dir;
...
for (side=0; side<MAX_SIDES_PER_SEGMENT; side++)
	if (WALL_IS_DOORWAY(segp, side) & WID_FLY_FLAG) {
...
		vm_vec_sub(&exit_dir, &exit_point, &objp->pos);
...
bump_one_object(objp, &exit_dir, 64*F1_0);
```

Proposed repair:
```c
vm_vec_zero(&exit_dir);
for (side=0; side<MAX_SIDES_PER_SEGMENT; side++)
```

### C0194. Matcen bump of a robot uses an uninitialised direction vector

`main/collide.c` collide_robot_and_materialization_center, line 1723 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth 2196bdae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2196bdae0d0f9cd7fe93dad97efadda63eb5747b)

Same pattern as the player version: exit_dir is set only for sides with WID_FLY_FLAG; with all exits of the matcen segment closed (walls or closed doors) bump_one_object applies stack garbage times 8*F1_0 as force to the robot still sitting in the matcen. Not settled: whether a stock matcen segment can be closed off while a robot is in it.

Ours:
```c
vms_vector	exit_dir;
...
for (side=0; side<MAX_SIDES_PER_SEGMENT; side++)
	if (WALL_IS_DOORWAY(segp, side) & WID_FLY_FLAG) {
...
bump_one_object(objp, &exit_dir, 8*F1_0);
```

Proposed repair:
```c
vm_vec_zero(&exit_dir);
for (side=0; side<MAX_SIDES_PER_SEGMENT; side++)
```

### C0227. Flythrough reads Side_opposite[-1] when the new segment does not link back

`main/endlevel.c` do_endlevel_flythrough, line 1311 · minor · normal play, 1.5 data · source: [DXX-Rebirth 781ca0c97](https://github.com/dxx-rebirth/dxx-rebirth/commit/781ca0c97d40813b82a6aba66c81498c2b8d35b4)

If update_object_seg moves the fly object into a segment that is not a direct neighbour of the previous one (more than one segment per frame, or a one-way connection), matt_find_connect_side returns -1 and Side_opposite[-1] reads the byte before the 6-byte static array. The value is discarded because entry_side==-1 short-circuits to find_exit_side, so the only fault is the one-byte read. Whether a two-segment step happens with stock tunnels depends on fly speed against frame time (low frame rates make it likelier); not settled.

Ours:
```c
entry_side = matt_find_connect_side(obj->segnum,old_player_seg);
exit_side = Side_opposite[entry_side];
...
if (flydata->first_time || entry_side==-1 || pseg->children[exit_side]==-1)
	exit_side = find_exit_side(obj);
```

Proposed repair:
```c
entry_side = matt_find_connect_side(obj->segnum,old_player_seg);
if (entry_side != -1)
	exit_side = Side_opposite[entry_side];
```

### C0233. Mission briefing .txb with a level's base name is parsed as exit data: game aborts

`main/endlevel.c` load_endlevel_data, line 1536 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 99b00be28](https://github.com/dxx-rebirth/dxx-rebirth/commit/99b00be2827433ac5cd17bb400f91855ee8e2274)

Without a .END file the level name is changed to .TXB and that file is read as exit sequence data. If a custom mission's briefing or ending text is a .txb with the same base name as a level, its first non-empty line is passed to iff_read_bitmap as the terrain bitmap, which fails and calls Error(), ending the game at level start (Rebirth only gets a warning because it no longer calls Error there). Whether released missions use such names was not checked.

Ours:
```c
if (!ifile) {

	convert_ext(filename,"TXB");

	ifile = cfopen(filename,"rb");
```

Proposed repair:
```c
convert_ext(filename,"TXB");
if (!stricmp(filename,Briefing_text_filename) || !stricmp(filename,Ending_text_filename))
	return;	//a briefing is not exit data
(compare also with the names' .tex converted to .txb, since the .msn gives them as .tex)
```

### C0264. No reactor countdown on a level without a reactor segment

`main/fuelcen.c` controlcen_proc, line 748 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth 4b1faafc1](https://github.com/dxx-rebirth/dxx-rebirth/commit/4b1faafc15b19185b1303b5f977d32d14f6b1a7c)

Fuelcen_seconds_left and the self-destruct only advance in controlcen_proc, which fuelcen_update_all runs only for a Station of type SEGMENT_IS_CONTROLCEN. do_controlcen_destroyed_stuff sets Fuelcen_control_center_destroyed also for boss deaths (ai.c:2414) and the kill-reactor cheat (ai.c:577). On a level without a segment marked as reactor segment the countdown never starts, the mine never blows up, and Fuelcen_seconds_left keeps the value of the previous level. Not settled: whether any 1.5 boss level lacks a reactor segment (level data not checked); not a hang, the exit still works.

Ours:
```c
} else if ( Station[i].Type == SEGMENT_IS_CONTROLCEN )	{
	controlcen_proc( &Station[i] );
```

Proposed repair:
```c
Keep the countdown timer in a global, advance it from do_controlcen_dead_frame whenever Fuelcen_control_center_destroyed is set, and leave controlcen_proc only the explosions at the reactor segment (Rebirth: do_countdown_frame).
```

### C0274. Matcen segment without a matcen record uses robot types left from an earlier level

`main/fuelcen.c` init_all_matcens, line 1262 · minor · third-party levels or missions · source: [DXX-Rebirth b5915abdc](https://github.com/dxx-rebirth/dxx-rebirth/commit/b5915abdccb88407b4d9806fd163874f98288a00)

The check that each robot-maker station has a RobotCenters record is inside #ifndef NDEBUG and is compiled out. If a level has more robot-maker segments than game_fileinfo.matcen_howmany, matcen_create still gives the extra segments RobotCenters entries beyond matcen_howmany, whose robot_flags are never loaded and keep whatever an earlier level left there (or 0); Num_robot_centers is then set to matcen_howmany. A trigger on such a segment produces robots of stale types or none. No out of range access found; the exact effect depends on the stale data.

Ours:
```c
#ifndef NDEBUG
{
	//	Make sure this fuelcen is pointed at by a matcen.
	...
	Assert(j != Num_robot_centers);
}
#endif
```

Proposed repair:
```c
Without NDEBUG guard: if no RobotCenters[j].fuelcen_num == i for j < Num_robot_centers, set Station[i].Lives = 0.
```

### C0280. Nearly parallel edge and move: fixdiv overflow, SIGFPE crash in collision test

`main/fvi.c` check_line_to_line, line 544 · crash or hang · third-party levels or missions

oflow_check (arch/x86/inline.asm) returns true when |a|*|b| >= 2^47, i.e. it tests whether fixmul(a,b) overflows. check_line_to_line uses it before fixdiv(d,cross_mag2), whose idiv overflows when |d| >= 32768*cross_mag2. With both vectors normalised (special_check_line_to_face, active because NEW_FVI_STUFF is 1), t = in-plane offset / sin(angle); cross_mag2 is 0 below about 0.22 degrees (caught), so an overflow needs |t| >= 32768 units with an in-plane offset of about 128 units or more between the edge line and the move line. Then oflow_check passes, idiv raises #DE and the program dies (no SIGFPE handler in arch/). Guess from the arithmetic: needs segments/faces of roughly 128 units or more; whether a stock level has them was not checked.

Ours:
```c
d = calc_det_value(&det);
if (oflow_check(d,cross_mag2))
	return 0;
else
	*t1 = fixdiv(d,cross_mag2);
```

Proposed repair:
```c
d = calc_det_value(&det);
if (labs(d)/(f1_0/2) >= cross_mag2)	//fixdiv would overflow
	return 0;
*t1 = fixdiv(d,cross_mag2);
(same for t2; the caller must then test the return value, see special_check_line_to_face)
```

### C0294. Large object in many small segments overruns the visited segment list

`main/fvi.c` sphere_intersects_wall, line 1471 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth ffb5e8821](https://github.com/dxx-rebirth/dxx-rebirth/commit/ffb5e8821c61b57e71c643c950bbe7af2a6e6c02)

sphere_intersects_wall appends every segment it enters to short segs_visited[100] without the bound that fvi_sub has. It recurses only into unvisited children through faces the sphere crosses and returns at the first solid wall, so the count is bounded by the number of segments the sphere overlaps. An object whose radius covers more than 100 segments without touching a wall writes past the array into following globals. Callers: boss_fits_in_seg (boss teleport segment list at level start), move_towards_segment_center and move_object_to_legal_spot. Not settled: whether any stock object (the bosses) is big enough relative to stock segment sizes.

Ours:
```c
int sphere_intersects_wall(vms_vector *pnt,int segnum,fix rad)
{
	int facemask;
	segment *seg;

	segs_visited[n_segs_visited++] = segnum;
```

Proposed repair:
```c
if (n_segs_visited >= MAX_SEGS_VISITED)
	return 1;		//searched too far, treat as not fitting
segs_visited[n_segs_visited++] = segnum;
```

### C0312. Cheats work during demo playback and the exit sequence, warp loads a level under them

`main/game.c` ReadControls, line 2404 · wrong game behaviour · normal play, 1.5 data · source: DXX-Rebirth, current code

The cheat checks run for every key before the 'if (Endlevel_sequence) break' and before the playback key handling; during single player playback Game_mode is GM_NORMAL, so 'gabbagabbahey' and the cheats are accepted. 'farmerjoe' calls StartNewLevel, which does not clear Endlevel_sequence (only stop_endlevel_sequence and game() do) and does not stop playback. So the exit sequence continues with its old state in the new level, or the demo keeps feeding events of the old level into the new one. Not traced: what do_endlevel_frame or newdemo_playback_one_frame then do with the new level's data (could be anything from a wrong flythrough to a crash).

Ours:
```c
if (!(Game_mode&GM_MULTI) && key == cheat_enable_keys[cheat_enable_index]) {
...
#ifdef FINAL_CHEATS
	if (Cheats_enabled) {
...
			StartNewLevel(new_level_num);
...
	if (Endlevel_sequence) {
```

Proposed repair:
```c
Wrap the cheat block:
#ifdef FINAL_CHEATS
	if (Cheats_enabled && !Endlevel_sequence && (Newdemo_state != ND_STATE_PLAYBACK)) {
and skip the cheat_enable_keys test under the same two conditions.
```

### C0308. Exit path cheat can write past the AI path buffer

`main/game.c` mark_player_path_to_segment, line 3397 · memory or data corruption · normal play, 1.5 data

create_path_points is called with max_depth 100 and writes up to 101 point_segs at Point_segs_free_ptr; the room check comes only after the write. The AI keeps the free pointer below MAX_POINT_SEGS - MAX_PATH_LENGTH (2470) with garbage collection every 16 frames above 1875 and every 256 frames above 1250. With the free pointer above about 2400 and an exit 100 segments away, the path runs past Point_segs[2500] (16 bytes per entry) into the following globals. Not settled: how high the free pointer gets in real play; the cheat ('flash') must be used.

Ours:
```c
if (create_path_points(objp, objp->segnum, segnum, Point_segs_free_ptr, &player_path_length, 100, 0, 0, -1) == -1) {
...
if (Point_segs_free_ptr - Point_segs + MAX_PATH_LENGTH*2 > MAX_POINT_SEGS) {
	mprintf((1, "Can't create path.  Not enough point_segs.\n"));
	ai_reset_all_paths();
```

Proposed repair:
```c
if (Point_segs_free_ptr - Point_segs + 101 + MAX_PATH_LENGTH*2 > MAX_POINT_SEGS)
	ai_reset_all_paths();
if (create_path_points(objp, objp->segnum, segnum, Point_segs_free_ptr, &player_path_length, 100, 0, 0, -1) == -1) {
```

### C0342. Level without reactor trigger record keeps the previous level's reactor links

`main/gamesave.c` load_game_data, line 1061 · wrong game behaviour · third-party levels or missions · source: DXX-Rebirth, current code

ControlCenterTriggers is only written when control_offset > -1 and control_howmany > 0; nothing else clears it (fuelcen_reset does not). A level without that record keeps the links of the level played before, and destroying its reactor toggles walls by the old segment/side numbers: Segments is a static array, so no out of bounds access, but wrong doors may open. All 30 stock levels have control_howmany 1. Not settled: whether any custom level is saved without the record.

Ours:
```c
if (game_fileinfo.control_offset > -1)
{
	if (!cfseek( LoadFile, game_fileinfo.control_offset,SEEK_SET ))	{
		for (i=0;i<game_fileinfo.control_howmany;i++)
```

Proposed repair:
```c
ControlCenterTriggers.num_links = 0;
if (game_fileinfo.control_offset > -1)
{
```

### C0372. Asymmetric segment links of user levels are accepted; side lookups then return -1

`main/gameseg.c` check_segment_connections, line 745 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth c816a79c4](https://github.com/dxx-rebirth/dxx-rebirth/commit/c816a79c471737f687b3c9212c2d7368eb6fb051)

check_segment_connections, the only test for a child that does not link back, runs only under #ifndef NDEBUG (validate_segment_all, line 1823), so our release build never runs it. For such a link find_connect_side returns -1 and many callers use it unchecked because their Assert() is compiled out: render.c:1088 passes it to find_seg_side, wall.c (Connectside) and fireball.c:1209 index csegp->sides[-1], which is the end of the previous segment structure. Rebirth hit this with the user level 'Stalactite Volcano' (Descent Vignettes). Which of these callers that level reaches in our code was not traced.

Ours:
```c
#ifndef NDEBUG
#ifndef COMPACT_SEGS
if (check_segment_connections())
	Int3();		//Get Matt, si vous plait.
#endif
#endif
```

Proposed repair:
```c
/* validate_segment_all(), release builds too */
for (s=0; s<=Highest_segment_index; s++)
	for (side=0; side<MAX_SIDES_PER_SEGMENT; side++) {
		int c = Segments[s].children[side];
		if (IS_CHILD(c) && find_connect_side(&Segments[s], &Segments[c]) == -1)
			Segments[s].children[side] = -1;
	}
```

### C0391. Player_eggs_dropped not cleared for a new ship

`main/gameseq.c` init_player_stats_new_ship, line 609 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth 9990b806a](https://github.com/dxx-rebirth/dxx-rebirth/commit/9990b806a5649a3fe71e0eac6a7d3a3514f4188d)

The code is as claimed: init_player_stats_new_ship clears Player_is_dead but not Player_eggs_dropped. Rebirth's consequence (no eggs on a second disconnect) uses disconnect code we do not have; Player_eggs_dropped is read only in object.c:1701. In ours it stays 1 only when Player_is_dead is cleared without dead_player_end, e.g. by multi_new_game (multi.c:481); then a later death aborted before the explosion time does not drop the ship's powerups. Multiplayer only.

Ours:
```c
Player_is_dead = 0;		//player no longer dead

Players[Player_num].homing_object_dist = -F1_0; // Added by RH
```

Proposed repair:
```c
	Player_is_dead = 0;		//player no longer dead
	Player_eggs_dropped = 0;
```

### C0413. HUD message over 154 characters overflows its slot before the length check

`main/hud.c` HUD_init_message, line 284 · memory or data corruption · multiplayer (not reachable now) · source: DXX-Rebirth, current code

vsprintf writes into HUD_messages[hud_last] (155 bytes) without a bound; the strlen check against 150 runs afterwards and then calls Error, so a long text first overwrites the next slot or the following globals and then quits. Stock single player messages and feedback_result (8 callsigns, about 100 characters) stay far below 150. A long text can come from remote chat in multi_do_message (buf+loc is not terminated by the receiver, a hostile or broken peer) - mp only, our IPX layer is a stub. Not settled: whether the network receive path terminates the 37 byte message. Seen while checking (separate fault): newdemo.c reads a HUD message of up to 255 bytes (byte len, -funsigned-char... len is 'byte', i.e. signed, so 0..127 usable, negative lengths become huge size_t reads) into char hud_msg[60] on the stack.

Ours:
```c
message = &HUD_messages[hud_last][0];
vsprintf(message,format,args);
...
if (strlen(message) >= HUD_MESSAGE_LENGTH)
	Error( "Your message to HUD is too long.  Limit is %i characters.\n", HUD_MESSAGE_LENGTH);
```

Proposed repair:
```c
vsnprintf(message, HUD_MESSAGE_LENGTH, format, args);
/* and drop the Error() check */
```

### C0419. Joystick slide up/down direction opposite to keyboard and mouse slide

`main/kconfig.c` controls_read_all, line 1561 · minor · normal play, 1.5 data · source: [DXX-Rebirth 2c05c0749](https://github.com/dxx-rebirth/dxx-rebirth/commit/2c05c074936c2b463c642873c05f1801e58d6754)

In slide mode the pitch axis (13) adds joy_axis to vertical_thrust_time, while pitch subtracts it; the pitch-forward keys add to vertical thrust in slide mode and the mouse pitch axis subtracts in both cases. So stick forward slides the opposite way to the pitch-forward key and to mouse forward. The dedicated slide axis 19 and mouse axis 19 use the same sign as joystick axis 13, so the code itself is not consistent and the intended direction cannot be settled from it; the invert flag works around it. Rebirth swapped the signs for axes 13 and 19.

Ours:
```c
if ((use_joystick)&&( kc_joystick[13].value < 255 ))	{
	if ( !kc_joystick[14].value )		// If not inverted...
		Controls.vertical_thrust_time += joy_axis[kc_joystick[13].value];
	else
		Controls.vertical_thrust_time -= joy_axis[kc_joystick[13].value];
}
```

Proposed repair:
```c
if ( !kc_joystick[14].value )		// If not inverted...
	Controls.vertical_thrust_time -= joy_axis[kc_joystick[13].value];
else
	Controls.vertical_thrust_time += joy_axis[kc_joystick[13].value];
```

### C0420. Joystick slide left/right axis moves the ship the opposite way

`main/kconfig.c` controls_read_all, line 1690 · minor · normal play, 1.5 data · source: [DXX-Rebirth 2c05c0749](https://github.com/dxx-rebirth/dxx-rebirth/commit/2c05c074936c2b463c642873c05f1801e58d6754)

The slide L/R axis (17) subtracts joy_axis from sideways_thrust_time when not inverted. The heading axis 15 in slide mode adds it (stick right = slide right), and the mouse slide axis 17 adds it, so axis 17 alone slides left when pushed right. Not bound by default (default_kconfig_settings has 0xff there); a player who binds it gets the reversed direction unless he sets invert. Not settled: whether Parallax meant it for a device that reads reversed (e.g. pedals).

Ours:
```c
if ( (use_joystick)&&(kc_joystick[17].value < 255 ))	{
	if ( !kc_joystick[18].value )		// If not inverted...
		Controls.sideways_thrust_time -= joy_axis[kc_joystick[17].value];
	else
		Controls.sideways_thrust_time += joy_axis[kc_joystick[17].value];
}
```

Proposed repair:
```c
if ( !kc_joystick[18].value )		// If not inverted...
	Controls.sideways_thrust_time += joy_axis[kc_joystick[17].value];
else
	Controls.sideways_thrust_time -= joy_axis[kc_joystick[17].value];
```

### C0459. Vulcan round or flare created in the wrong segment when the gun ray hits an object

`main/laser.c` Laser_player_fire_spread_delay, line 776 · minor · normal play, 1.5 data · source: DXX-Rebirth, current code

The ray from the ship centre to the gun point uses FQ_CHECK_OBJS; on HIT_OBJECT the shot is still created at LaserPos, but with hit_data.hit_seg, the segment of the hit point on the object. Laser_create_new moves and relinks the shot later only for weapons that are drawn and not flares, so vulcan rounds (render type none) and flares keep the segment. If LaserPos is in the next segment, the next physics step gets HIT_BAD_P0 from find_vector_intersection (fvi.c:899), which returns the start point, so the round does not move or hit anything until its life ends. Not settled: how often the ship overlaps an object (e.g. a powerup it cannot pick up) with a segment boundary between the hit point and the gun point.

Ours:
```c
fq.flags					= FQ_CHECK_OBJS;

Fate = find_vector_intersection(&fq, &hit_data);

LaserSeg = hit_data.hit_seg;
```

Proposed repair:
```c
if (Fate==HIT_OBJECT) {
	LaserSeg = find_point_seg(&LaserPos, obj->segnum);
	if (LaserSeg == -1)
		return;
}
```

### C0430. Energy or a missile is used up although the shot was not created

`main/laser.c` do_missile_firing, line 1377 · minor · normal play, 1.5 data · source: [DXX-Rebirth b6fd9eafd](https://github.com/dxx-rebirth/dxx-rebirth/commit/b6fd9eafd7c1ac6f7018be759ba622104edad87a)

do_missile_firing decrements the ammo and sets the fire delay before Laser_player_fire, and do_laser_firing returns nfires whatever happened, so do_laser_firing_player charges energy and ammo. Laser_player_fire_spread_delay returns without a shot when the gun point is behind a wall (HIT_WALL), the segment is -1, the point is more than 5 units away, or Laser_create_new finds no free object (350). The player then loses the missile or energy, and in multiplayer the fire packet is still sent so other machines create the shot. Not settled: all gun points of the ship are 2.5 to 4.5 units from its centre and the ship radius is 4.74, so the wall case needs physics to push the sphere into a wall; the 350 object limit was not measured in stock play.

Ours:
```c
Players[Player_num].secondary_ammo[Secondary_weapon]--;
...
case CONCUSSION_INDEX:
	Laser_player_fire( ConsoleObject, CONCUSSION_ID, CONCUSSION_GUN+(Missile_gun & 1), 1, 0 ); 
(do_laser_firing)
return nfires;
```

Proposed repair:
```c
/* Laser_player_fire* return objnum or -1; do_missile_firing: */
objnum = Laser_player_fire( ConsoleObject, CONCUSSION_ID, CONCUSSION_GUN+(Missile_gun & 1), 1, 0 );
if (objnum == -1)
	return;		/* before ammo, delay and Network_laser_fired */
Players[Player_num].secondary_ammo[Secondary_weapon]--;
```

### C0502. Model with over 200 points overflows the morph arrays of a materialising robot

`main/morph.c` init_points, line 237 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth a9057c7c0](https://github.com/dxx-rebirth/dxx-rebirth/commit/a9057c7c061f736bf972bf92a0251e9ae14b7e80), [Chocolate Descent 04cad35f3](https://github.com/InsanityBringer/ChocolateDescent/commit/04cad35f39a0607ec5e29f76005b12f344683cae)

morph_vecs, morph_deltas and morph_times hold MAX_VECS (200) entries per morph slot, while the polygon interpreter's point buffer robot_points has 1000. init_points and update_points write index start+nverts taken from the model data with only Assert(i+nverts < MAX_VECS), which is compiled out; a submodel ending past 200 writes into morph_deltas/morph_times and the next slots. find_min_max decrements the ushort nverts before the loop, so a submodel with 0 points walks 65535 vectors. Not settled: whether any robot model of the shareware, 1.0, 1.4 or 1.5 descent.pig exceeds 199 points; models come only from descent.pig in our build, so a modified pig is needed (guess: stock data fits, since the original shipped with this limit).

Ours:
```c
#define MAX_VECS 200
...
Assert(i+nverts < MAX_VECS);
md->submodel_startpoints[submodel_num] = i;
vp = (vms_vector *) data;
while (nverts--) {
...
*minv = *maxv = *vp++; nverts--;
while (nverts--) {
```

Proposed repair:
```c
init_points:
if (i+nverts > MAX_VECS)
	Error("Model has too many points to morph");
find_min_max:
if (nverts == 0) { vm_vec_zero(minv); vm_vec_zero(maxv); return; }
```

### C0532. connected of unused player slots keeps values from the previous net game

`main/multi.c` multi_new_game, line 462 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 2b02639bd](https://github.com/dxx-rebirth/dxx-rebirth/commit/2b02639bd2aa360cdcf8feb87cb022c3c2ccdce3)

Neither multi_new_game nor network_init (init_player_stats_game does not touch it) resets Players[i].connected. A joining client sets it only for i < N_players from the sync packet (network.c:1938); the host copies all 8 slots into Netgame.players[i].connected in network_update_netgame (network.c:1113), which is broadcast, so a slot used in an earlier, larger game can be announced as connected. Whether any receiver acts on such a slot was not traced. The other per-player stats named in C0535 are reset: network_init runs init_player_stats_game for all 8 players before multi_new_game (network.c:169).

Ours:
```c
for (i = 0; i < MAX_NUM_NET_PLAYERS; i++)
{
	sorted_kills[i] = i;
	Players[i].net_killed_total = 0;
	Players[i].net_kills_total = 0;
	Players[i].flags = 0;
}
```

Proposed repair:
```c
	Players[i].flags = 0;
	Players[i].connected = 0;
}
```

### C0508. Reactor death lowers the player's kills but not the team score

`main/multi.c` multi_compute_kill, line 647 · minor · multiplayer (not reachable now) · source: [DXX-Redux a9ee22e77](https://github.com/dxx-redux/dxx-redux/commit/a9ee22e77e10ad7d271ea3a6e9f5a39cee59e799)

A suicide decrements both team_kills and net_kills_total (line 697-700), a death by the reactor decrements only net_kills_total (line 647), so in team anarchy the team score and the players' totals drift apart. Not settled whether Parallax meant it: Descent 2's original code (choco main_d2/multi.cpp:721) is the same; Redux adds the team decrement. The team-kill part of C0509 (+1 personal kill) is original behaviour, see C0507.

Ours:
```c
if (killer_type == OBJ_CNTRLCEN)
{
	Players[killed_pnum].net_killed_total++;
	Players[killed_pnum].net_kills_total--;
```

Proposed repair:
```c
if (killer_type == OBJ_CNTRLCEN)
{
	Players[killed_pnum].net_killed_total++;
	Players[killed_pnum].net_kills_total--;
	if (Game_mode & GM_TEAM)
		team_kills[get_team(killed_pnum)] -= 1;
```

### C0526. Leaving a net game during the death sequence drops the player's powerups twice

`main/multi.c` multi_leave_game, line 813 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth c918f54d5](https://github.com/dxx-rebirth/dxx-rebirth/commit/c918f54d5642aaed59c6bd698b2e349c64a451f7)

dead_player_frame drops the eggs at the explosion and sets Player_eggs_dropped (object.c:1672); the inventory is reset and the flag cleared only at the end of the death sequence (dead_player_end, object.c:1558). multi_leave_game calls drop_player_eggs again without testing the flag and sends MULTI_PLAYER_DROP with the full inventory, so every machine creates the powerups a second time. Not settled how often it is reached: the ESC abort menu is not reachable while dead (ReadControls breaks before it, game.c:2646-2666), so it needs another exit in that window, e.g. a consistency error (network.c:2885 sets multi_quit_game) or the end-level 'leave game' prompt.

Ours:
```c
Net_create_loc = 0;
drop_player_eggs(ConsoleObject);
multi_send_position(Players[Player_num].objnum);
multi_send_player_explode(MULTI_PLAYER_DROP);
```

Proposed repair:
```c
Net_create_loc = 0;
if (!Player_eggs_dropped) {
	Player_eggs_dropped = 1;
	drop_player_eggs(ConsoleObject);
}
multi_send_position(Players[Player_num].objnum);
multi_send_player_explode(MULTI_PLAYER_DROP);
```

### C0539. Restoring a multiplayer save keeps robot control claims of the replaced game

`main/multi.c` multi_restore_game, line 2825 · wrong game behaviour · multiplayer (not reachable now) · source: DXX-Rebirth, current code, DXX-Redux, current code

robot_controlled[], robot_agitation[] and robot_fired[] hold local object numbers of the game being replaced; multi_restore_game restores the objects (with the REMOTE_OWNER values saved in them) but leaves these arrays, so after the restore they name other or no robots and disagree with the restored owners. What multibot.c then does with the mismatch (releases, timeouts, firing of the wrong object) was not traced.

Ours:
```c
saved_player = Players[Player_num];
sprintf( filename, "%s.mg%d", Players[Player_num].callsign, slot );
state_game_id = 0;
state_restore_all_sub( filename, 1 );
```

Proposed repair:
```c
int i;
...
for (i = 0; i < N_players; i++)
	multi_strip_robots(i);
saved_player = Players[Player_num];
```

### C0561. Demo interpolation divides by zero recorded time at a level change

`main/newdemo.c` interpolate_frame, line 3032 · crash or hang · demo file · source: [DXX-Rebirth e5cc87f4a](https://github.com/dxx-rebirth/dxx-rebirth/commit/e5cc87f4a2578ec5cf61763fb1a44c003ce661d7)

fixdiv is the raw shl/idiv pragma (fix/fix.h), no guard. In INTERPOLATE playback newdemo_playback_one_frame sets d_recorded = nd_recorded_total - nd_playback_total, which is below FrameTime and may be 0 or negative. Normally the while loop adds recorded frame times until the difference is >= FrameTime, so d_recorded > 0 at the call. When the first frame read in that loop changes the level (multi-level demo) or malloc fails, the loop breaks before adding anything and interpolate_frame gets the raw difference: exactly 0 raises #DE (SIGFPE); a negative value gives a negative, unclamped factor that moves objects backwards for one frame. Not settled: how often the difference is exactly 0 (fix units of 1/65536 s) at a level change.

Ours:
```c
factor = fixdiv(d_play, d_recorded);
if (factor > F1_0)
	factor = F1_0;
...
if (level != Current_level_num) {
	free(cur_objs);
	if (newdemo_read_frame_information() == -1)
		newdemo_stop_playback();
	break;
}
```

Proposed repair:
```c
if (d_recorded <= 0 || d_play >= d_recorded)
	factor = F1_0;
else if (d_play <= 0)
	factor = 0;
else
	factor = fixdiv(d_play, d_recorded);
```

### C0606. File list hangs when a letter is typed right after deleting the last entry

`main/newmenu.c` newmenu_get_filename, line 1763 · crash or hang · normal play, 1.5 data · source: [DXX-Rebirth 685137d5f](https://github.com/dxx-rebirth/dxx-rebirth/commit/685137d5f5e145e85a41a59d0583fec7767450ec)

The type-ahead search starts at citem+1, wraps at NumFiles and stops only at a match or when it comes back to citem. After Ctrl-D deletes the last pilot or demo the code jumps to ReadFileNames with citem still pointing at the deleted entry, so citem == NumFiles; the clamp to NumFiles-1 is only done after the key switch. If the first key read in that pass is a letter that no remaining file starts with, cc cycles 0..NumFiles-1 forever and never equals citem. Not settled: whether a letter key can already be in the key buffer at that first pass (the window is one loop pass after the delete). newmenu_listbox1 (2001) cannot hang: its callers pass n_missions >= 1 and citem is clamped before the loop.

Ours:
```c
cc=cc1=citem+1;
if (cc1 < 0 )  cc1 = 0;
if (cc1 >= NumFiles )  cc1 = 0;
while(1) {
	if ( cc < 0 ) cc = 0;
	if ( cc >= NumFiles ) cc = 0;
	if ( citem == cc ) break;
	if ( toupper(filenames[cc*14]) == toupper(ascii) )	{
		citem = cc;
		break;
	}
	cc++;
}
```

Proposed repair:
```c
/* after the file sort, before while(!done) */
if (citem >= NumFiles)
	citem = NumFiles-1;
```

### C0621. After 65536 objects in one level, demo interpolation can mix up two objects

`main/object.c` obj_create, line 1414 · wrong drawing · long session · source: [DXX-Rebirth 61e67d9fe](https://github.com/dxx-rebirth/dxx-rebirth/commit/61e67d9fe94670e36fb10cc4f5e1f4955c7626e3)

Object_next_signature is an int that only grows within a level (reset in gamesave.c:917 and state.c:949). Demos store only its low 16 bits (nd_write_short / nd_read_short into the int field). Once more than 65535 objects have been created in one level, a new object can carry the same 16 bit signature as an object created early that still exists (robots, reactor, powerups placed by the level). The interpolating playback (newdemo.c:3055 and 3317) matches objects of two frames by signature and copies position and orientation from the first match, so one object is drawn for a frame at the other's place. Not settled: how often a level reaches 65536 created objects (every shot, explosion and debris counts) while being recorded, and how often interpolating playback is used.

Ours:
```c
obj->signature				= Object_next_signature++;
/* newdemo.c */
nd_write_short((short)obj->signature);
...
if (cur_objs[i].signature == Objects[j].signature) {
```

Proposed repair:
```c
/* when recording, skip 16 bit values still in use */
for (;;) {
	obj->signature = Object_next_signature++;
	for (i=0; i<=Highest_object_index; i++)
		if (Objects[i].type != OBJ_NONE && &Objects[i] != obj && (short)Objects[i].signature == (short)obj->signature)
			break;
	if (i > Highest_object_index) break;
}
```

### C0629. Multiplayer death sequence can start for a player who has already left the level

`main/object.c` start_player_death_sequence, line 1727 · wrong game behaviour · multiplayer (not reachable now) · source: DXX-Rebirth, current code

The code is as claimed: the only guard is Player_is_dead / Dead_player_camera, there is no test of Players[Player_num].connected (2 = finished, 4 = secret level, set in gameseq.c:1108-1110). Whether our D1 game loop can still damage the local player after he escaped in a network game was not checked (guess: the end-of-level wait does not run collisions). The IPX layer is a stub, so this cannot run now.

Ours:
```c
Assert(player == ConsoleObject);
if ((Player_is_dead != 0) || (Dead_player_camera != NULL))
	return;
```

Proposed repair:
```c
if ((Player_is_dead != 0) || (Dead_player_camera != NULL))
	return;
if ((Game_mode & GM_MULTI) && Players[Player_num].connected != 1)
	return;
```

### C0630. Death camera fallback deletes the player object when no camera could be made

`main/object.c` start_player_death_sequence, line 1765 · memory or data corruption · third-party levels or missions

If obj_create for the camera fails, Dead_player_camera = Viewer (= Viewer_save, normally ConsoleObject). dead_player_frame retries every frame; meanwhile set_camera_pos moves the player object itself and fvec becomes a zero vector for vm_vector_2_matrix. If no retry succeeds, dead_player_end calls obj_delete(0): the player is unlinked from its segment, slot 0 goes onto the free list, and the next obj_create memsets the player object for a new shot or explosion. Not settled: obj_create fails only when all 350 slots are in use or the player's position is outside its segment; free_object_slots frees debris, fireballs and shots each frame, so the table must be full of robots, powerups and similar for the whole death sequence, which stock levels do not reach as far as known.

Ours:
```c
else {
	mprintf((1, "Can't create dead player camera.\n"));
	Int3();
	Dead_player_camera = Viewer;
}
/* dead_player_end */
obj_delete(Dead_player_camera-Objects);
```

Proposed repair:
```c
/* dead_player_end */
if (Dead_player_camera != Viewer_save)
	obj_delete(Dead_player_camera-Objects);
```

### C0631. Override texture of polygon objects not paged in at level start

`main/paging.c` paging_touch_object, line 270 · minor · normal play, 1.5 data · source: [DXX-Rebirth be4910621](https://github.com/dxx-rebirth/dxx-rebirth/commit/be4910621e58541b3e35d4a31cb2c974b8bb2cd6)

For RT_POLYOBJ paging_touch_object pages in the model's own textures even when tmap_override is set, and never Textures[tmap_override]. draw_polygon_model pages in what it draws, so the override texture is still shown, but it is read from the pig during play the first time the object is seen (and the model's unused textures were loaded for nothing). Not settled: whether the stock levels contain polygon objects with tmap_override != -1 (not parsed); without them nothing changes.

Ours:
```c
case RT_POLYOBJ:
	paging_touch_model(obj->rtype.pobj_info.model_num);
	break;
```

Proposed repair:
```c
case RT_POLYOBJ:
	if (obj->rtype.pobj_info.tmap_override != -1)
		PIGGY_PAGE_IN( Textures[obj->rtype.pobj_info.tmap_override] );
	else
		paging_touch_model(obj->rtype.pobj_info.model_num);
	break;
```

### C0649. Robot bank can swing the wrong way round when its turn rate reverses sharply

`main/physics.c` set_object_turnroll, line 417 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth 340091d07](https://github.com/dxx-rebirth/dxx-rebirth/commit/340091d07f298a1018c35c819e8fdfae2864e04b)

desired_bank and turnroll are fixang (short); delta_ang = desired_bank - turnroll is computed in int and truncated to short. phys_apply_rot can give a robot rotvel.y up to about +-2.0 (rate >= 1/4), i.e. desired_bank up to +-20164. When turnroll is above about 12600 and desired_bank flips to below about -12600 (or the reverse), the difference exceeds 32767, wraps, and the robot banks through upside down instead of through level. Needs a robot hit hard twice in opposite directions; how often that happens is not known. FrameTime is limited to 1/5 s, so max_roll cannot wrap.

Ours:
```c
desired_bank = -fixmul(obj->mtype.phys_info.rotvel.y,TURNROLL_SCALE);
...
max_roll = fixmul(ROLL_RATE,FrameTime);

delta_ang = desired_bank - obj->mtype.phys_info.turnroll;

if (labs(delta_ang) < max_roll)
	max_roll = delta_ang;
```

Proposed repair:
```c
fix delta;	/* instead of fixang delta_ang */
...
delta = (fix)desired_bank - obj->mtype.phys_info.turnroll;
if (labs(delta) < max_roll)
	max_roll = delta;
else if (delta < 0)
	max_roll = -max_roll;
```

### C0639. Player flying through many powerups in one frame stops for the rest of that frame

`main/physics.c` do_physics_sim, line 753 · minor · normal play, 1.5 data · source: [DXX-Rebirth 5b6c028c6](https://github.com/dxx-rebirth/dxx-rebirth/commit/5b6c028c60c8dee2fa4cc79f03a746625eee2d8f)

Every pass of the retry loop increments count; only hits on proximity bombs are taken back. A player touching a powerup keeps his velocity, so the powerup goes into ignore_obj_list and the loop retries with count+1. After 8 such passes (3 for other objects) the loop breaks and the remaining movement of that frame is lost. Needs 8 or more powerups on one frame's path (a cluster of dropped items); the effect is a one-frame stall.

Ours:
```c
if (fate == HIT_OBJECT) {
	object	*objp = &Objects[hit_info.hit_object];

	if ((objp->type == OBJ_WEAPON) && (objp->id == PROXIMITY_ID))
		count--;
}
```

Proposed repair:
```c
if (((objp->type == OBJ_WEAPON) && (objp->id == PROXIMITY_ID)) || objp->type == OBJ_POWERUP)
	count--;
```

### C0642. Volatile wall scrape damage applied several times in one frame

`main/physics.c` do_physics_sim, line 916 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth ffb68756e](https://github.com/dxx-rebirth/dxx-rebirth/commit/ffb68756e3fb2e8662149d3c09ba80e88370d6da)

scrape_object_on_wall is called in every pass of the retry loop that hits a wall without a positive hit speed (moved_time 0 when the player did not move, or sliding). For a lava wall each call applies fixmul(damage,FrameTime), a red flash and an 8 unit bump. The loop runs up to 8 passes for the player, so pressing into a lava corner or sliding along lava can deal the per-frame damage more than once per frame. How often several passes in one frame end in scrapes depends on geometry; not measured.

Ours:
```c
if (wall_part != 0 && moved_time>0 && (hit_speed=-fixdiv(wall_part,moved_time))>0)
	collide_object_with_wall( obj, hit_speed, WallHitSeg, WallHitSide, &hit_info.hit_pnt );
else
	scrape_object_on_wall(obj, WallHitSeg, WallHitSide, &hit_info.hit_pnt );
```

Proposed repair:
```c
int scraped = 0;		/* at top of do_physics_sim */
...
else if (!scraped || obj->type != OBJ_PLAYER) {
	scrape_object_on_wall(obj, WallHitSeg, WallHitSide, &hit_info.hit_pnt );
	scraped = 1;
}
```

### C0645. ignore_obj_list overflows when one object passes 100 proximity bombs in a frame

`main/physics.c` do_physics_sim, line 993 · memory or data corruption · third-party levels or missions · source: DXX-Rebirth, current code

ignore_obj_list has MAX_IGNORE_OBJS (100) entries and is appended in the HIT_OBJECT case without a bound; the terminator write at line 720 also uses index n_ignore_objs. The pass limit (count > 3, or > 8 for the player) bounds the list except for hits on proximity bombs, which decrement count. An object whose velocity is unchanged by the hit (player, persistent weapon) that touches about 92+ proximity bombs within one frame's path writes past the stack array. Needs that many bombs packed together, e.g. weapon objects placed in a custom level; not seen with stock data.

Ours:
```c
ignore_obj_list[n_ignore_objs] = -1;
...
if ((objp->type == OBJ_WEAPON) && (objp->id == PROXIMITY_ID))
	count--;
...
	ignore_obj_list[n_ignore_objs++] = hit_info.hit_object;
try_again = 1;
```

Proposed repair:
```c
if (n_ignore_objs < MAX_IGNORE_OBJS-1) {
	ignore_obj_list[n_ignore_objs++] = hit_info.hit_object;
	try_again = 1;
}
```

### C0637. Stuck player is pushed towards the segment centre faster at higher frame rates

`main/physics.c` do_physics_sim, line 1040 · minor · high frame rate · source: [DXX-Rebirth 3192ab5b5](https://github.com/dxx-rebirth/dxx-rebirth/commit/3192ab5b5481ece5aa33b4d7c32c78aa88ddb235)

BUMP_HACK moves the player obj->size/5 (about 0.9 units for the ship) towards the segment centre in every frame in which the computed velocity is exactly 0 while thrust is non-zero. The amount does not depend on FrameTime, so while the player stays blocked the displacement per second is proportional to the frame rate (FrameTime is limited to 1/150..1/5 s, so up to 150 bumps per second). Whether a player stays at velocity 0 for several consecutive frames (e.g. pressed against a robot or the reactor) depends on geometry; after one bump he usually moves again.

Ours:
```c
if (obj==ConsoleObject && (obj->mtype.phys_info.velocity.x==0 && obj->mtype.phys_info.velocity.y==0 && obj->mtype.phys_info.velocity.z==0) &&
	  !(obj->mtype.phys_info.thrust.x==0 && obj->mtype.phys_info.thrust.y==0 && obj->mtype.phys_info.thrust.z==0)) {
...
	vm_vec_scale_add2(&obj->pos,&bump_vec,obj->size/5);
```

Proposed repair:
```c
static fix last_bump=0;
...
if (obj==ConsoleObject && <velocity 0> && <thrust non-zero> &&
    (GameTime > last_bump+F1_0/33 || GameTime < last_bump)) {
	...
	vm_vec_scale_add2(&obj->pos,&bump_vec,obj->size/5);
	last_bump = GameTime;
}
```

### C0648. Division by zero when force is applied to a physics object of mass 0

`main/physics.c` phys_apply_force, line 1169 · crash or hang · third-party levels or missions · source: DXX-Rebirth, current code

fixdiv is a bare idiv (fix.h / arch/x86/inline.asm), so mass 0 raises a divide error (SIGFPE). obj_create sets mass 0 for MT_PHYSICS objects; robots, debris, powerups, weapons and the player get a mass afterwards, robots from Robot_info, so stock levels do not reach it. Level objects that are not robots keep the mass read from the file (gamesave.c read_fix); a reactor or clutter object stored with MT_PHYSICS and mass 0 is passed to phys_apply_force by bump_two_objects/bump_this_object when the player rams it. Whether any shipped or third-party level contains such an object is not known.

Ours:
```c
if (obj->movement_type != MT_PHYSICS)
	return;

//Add in acceleration due to force
vm_vec_scale_add2(&obj->mtype.phys_info.velocity,force_vec,fixdiv(f1_0,obj->mtype.phys_info.mass));
```

Proposed repair:
```c
if (obj->movement_type != MT_PHYSICS || obj->mtype.phys_info.mass == 0)
	return;
```

### D038. Version 7 shareware pilot file read with 35 byte taunt macros

`main/playsave.c` read_player_file, line 450 · memory or data corruption · older or shareware data · source: [DXX-Rebirth 7df6125eb](https://github.com/dxx-rebirth/dxx-rebirth/commit/7df6125ebe56e09946297b13fa07d464f509e32c), [DXX-Rebirth 950a373f4](https://github.com/dxx-rebirth/dxx-rebirth/commit/950a373f43f029dcf8820391ed279ce19c67123e)

Only version 4 selects the 25 byte macro length. Our own source writes SAVED_GAME_VERSION 7 unconditionally and multi.h has '#ifdef SHAREWARE #define MAX_MESSAGE_LEN 25', so a shareware build of this code base writes v7 pilots with 4*25 macro bytes. Reading 4*35 bytes shifts kconfig_settings, Config_control_type and Config_joystick_sensitivity by 40 bytes and the last fread hits EOF; fread at EOF does not set errno, so errno_ret stays EZERO, kc_set_controls() runs with garbage and the next write_player_file stores it.

Ours:
```c
len = (info.saved_game_version == 4)?SHAREWARE_MAX_MESSAGE_LEN:MAX_MESSAGE_LEN;
```

Proposed repair:
```c
For version 7 decide by file size like rebirth/redux read_player_file (2212/2252 - sizeof(saved_games) + sizeof(hli)*n): with our layout shareware = 472 + 10*n, registered = 512 + 10*n bytes; unknown size -> refuse the file.
```

### C0673. Extra lives beyond 255 wrap to 0; the lives display vanishes

`main/powerup.c` do_powerup, line 351 · minor · third-party levels or missions · source: DXX-Redux, current code

player.lives is a ubyte. An extra-life powerup (powerup.c) or the score bonus (gauges.c, every EXTRA_SHIP_SCORE points) at 255 lives makes it 0 and the HUD shows no spare ships. The finder's 'game over on next death' does not follow: gameseq.c decrements first, 0 becomes 255, and the test lives == 0 fails, so play goes on. Reaching 255 lives needs about 250 extra lives (12 million points or that many powerups), so only a custom mission or extreme play; only the life cheat is capped at 50.

Ours:
```c
case POW_EXTRA_LIFE:
	Players[Player_num].lives++;
```

Proposed repair:
```c
case POW_EXTRA_LIFE:
	if (Players[Player_num].lives < 255)
		Players[Player_num].lives++;
```

### C0679. Segment child sorting indexes edge and side tables with -1 on odd level geometry

`main/render.c` find_seg_side, line 1051 · wrong drawing · third-party levels or missions · source: [DXX-Rebirth 4fdbda168](https://github.com/dxx-rebirth/dxx-rebirth/commit/4fdbda1689b319c7f6f1f33be74d38a0bf4e0e45), [DXX-Rebirth bd1ca6bf4](https://github.com/dxx-rebirth/dxx-rebirth/commit/bd1ca6bf4d7b43d33a2b02d5aab1e0077b4e778b), [DXX-Rebirth 1581891df](https://github.com/dxx-rebirth/dxx-rebirth/commit/1581891df8154e32f1c9e2f1cf5d7b1cce67a5a7)

compare_children (from sort_seg_children in render_mine) takes two adjacent sides s0,s1 of a rendered segment and looks for the shared edge's two vertex numbers in each child. If a child does not contain one of them, vv0 or vv1 stays -1 and Edge_to_sides[-1][..] reads the end of Two_sides_to_edge (values -1..7); if the found pair is not an edge, side0/side1 are -1. The result (-1, 6 or 7) is then used by find_joining_side_norms as seg0->sides[edgeside], and through Side_to_verts[edgeside] as a vertex index into Vertices, reading neighbouring memory; the Asserts do nothing (empty function). The return value of find_joining_side_norms is ignored. Expected result is a wrong child order (drawing errors); a far vertex index read is a guess at worst. It needs joined segments that do not share the edge's vertex numbers, or a segment with duplicated vertex numbers; stock levels were not scanned.

Ours:
```c
Assert(vv0!=-1 && vv1!=-1);
eptr = Edge_to_sides[vv0][vv1];
side0 = eptr[0];
side1 = eptr[1];
Assert(side0!=-1 && side1!=-1);
...
find_joining_side_norms(&norm0_0,&norm0_1,&norm1_0,&norm1_1,&pnt0,&pnt1,seg,c0,c1);
//if (!t)
// return 0;
```

Proposed repair:
```c
find_seg_side:
	if (vv0==-1 || vv1==-1) return -1;
	...
	if (side0==-1 || side1==-1) return -1;
find_joining_side_norms, after the two calls:
	if (edgeside0==-1 || edgeside1==-1) return 0;
compare_children:
	if (!find_joining_side_norms(...)) return 0;
```

### C0676. Free extra object list search reads one row past render_obj_list when all are used

`main/render.c` add_obj_to_seglist, line 1279 · minor · normal play, 1.5 data · source: [DXX-Rebirth 1d0ba034a](https://github.com/dxx-rebirth/dxx-rebirth/commit/1d0ba034a5c4072d2f6856710ef67532c535a34d)

The loop tests render_obj_list[lookn][0] before the bound, so when all 50 extra lists (N_EXTRA_OBJ_LISTS) are in use it reads render_obj_list[550][0], one short past the array. The loop still ends there because the second condition is false, and the following check returns, so the value read has no effect; it is a 2 byte read of whatever static follows. Reaching it needs all 50 extra lists in use in one frame (each primary or extra list holds 4 objects, so at least about 250 objects spread over 50 visible segments, or about 204 in one); MAX_OBJECTS is 350, but whether normal play gets there is not settled. The second claim of C0676 (slot search without terminator) is wrong: every list keeps a -1 or a negative chain marker, line 1272 or 1287.

Ours:
```c
for (lookn=MAX_RENDER_SEGS;render_obj_list[lookn][0]!=-1 && lookn<MAX_RENDER_SEGS+N_EXTRA_OBJ_LISTS;lookn++);
```

Proposed repair:
```c
for (lookn=MAX_RENDER_SEGS;lookn<MAX_RENDER_SEGS+N_EXTRA_OBJ_LISTS && render_obj_list[lookn][0]!=-1;lookn++);
```

### C0678. Objects beyond the 49th in one segment's render list are not drawn

`main/render.c` build_object_lists, line 1431 · wrong drawing · normal play, 1.5 data · source: DXX-Rebirth, current code

Only SORT_LIST_SIZE-1 = 49 objects of a segment's list (including objects migrated into it) are copied into sort_list. The copy-back writes those 49 and then puts -1 at the next slot, cutting off the rest of the chain, so the remaining objects of that segment are skipped by render_mine for that frame. The cap is deliberate in the original ("add if room"); the visible result is objects flickering out. Whether 50 objects in one segment occur in normal play (debris and fireballs of several robots killed at once, dropped powerups) is not settled.

Ours:
```c
if (n_sort_items < SORT_LIST_SIZE-1) {		//add if room
...
while ((t=render_obj_list[lookn][i])!=-1 && n>0)
	if (t<0)
		{lookn = -t; i=0;}
	else
		render_obj_list[lookn][i++] = sort_list[--n].objnum;
render_obj_list[lookn][i] = -1;	//mark (possibly new) end
```

Proposed repair:
```c
#define SORT_LIST_SIZE (MAX_OBJECTS+1)
(the lists can hold at most MAX_OBJECTS objects, so nothing is cut)
```

### D009. Truncated descent.sng of a 1.0 hog patched to 1.5 limits level music to 7 songs

`main/songs.c` songs_init, line 82 · wrong sound · older or shareware data · source: [DXX-Rebirth e60fadff9](https://github.com/dxx-rebirth/dxx-rebirth/commit/e60fadff942b14e53c72d34377a40ffbc21ecfa6), [DXX-Rebirth 473336121](https://github.com/dxx-rebirth/dxx-rebirth/commit/4733361212edb5b7fa8a253494c4e1eb08039e85), [DXX-Rebirth f0edc5447](https://github.com/dxx-rebirth/dxx-rebirth/commit/f0edc54479049bbf5d9b916b3731c7752ab74d7c), [DXX-Rebirth 4725ca5f7](https://github.com/dxx-rebirth/dxx-rebirth/commit/4725ca5f736543aa483414c8a8081b280a197be3), [DXX-Rebirth c0daa89ad](https://github.com/dxx-rebirth/dxx-rebirth/commit/c0daa89ad59c05b30f9d23dce7bfc5d3e0eecfda)

A registered 1.0 descent.hog patched to 1.5 keeps a 422 byte descent.sng with 12 entries although game08..game22.hmp are in the hog. songs_init takes Num_songs = 12, so songs_play_level_song uses n_level_songs = 12 - 5 = 7 and every level plays one of game01..game07.

Ours:
```c
Songs_initialized = 1;
	Num_songs = i;
...
if (Num_songs > SONG_LEVEL_MUSIC && Num_songs - SONG_LEVEL_MUSIC < NUM_GAME_SONGS)
	n_level_songs = Num_songs - SONG_LEVEL_MUSIC;
```

Proposed repair:
```c
After reading: if i == 12 and cfilelength(descent.sng) == 422, append game08..game22.hmp with the bank names of rebirth e60fadff9 (equal to lines 13-27 of the 1.5 descent.sng, verified) and set i = 27.
```

### C0725. Savegame reopened after the briefing without checking fopen

`main/state.c` state_restore_all_sub, line 897 · crash or hang · not reachable

For a between-levels save the file is closed for do_briefing_screens and reopened; the result of fopen is not checked and fseek/fread get a NULL FILE*. The file was readable a moment before and the game itself does not delete it, so this needs another process to remove or lock the file during the briefing (or no free file handle). Not settled whether anything in the game can cause that.

Ours:
```c
fclose( fp );
do_briefing_screens(next_level);
fp = fopen( filename, "rb" );
fseek( fp, saved_offset, SEEK_SET );
```

Proposed repair:
```c
fp = fopen( filename, "rb" );
if ( !fp ) {
	nm_messagebox( NULL, 1, "Ok", "Error!\nUnable to reopen\n'%s'", filename );
	return 0;
}
```

### C0727. Secret exit in multiplayer skips one extra endlevel packet

`main/switch.c` check_trigger_sub, line 275 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 8c0c5d4d8](https://github.com/dxx-rebirth/dxx-rebirth/commit/8c0c5d4d81abc5b6efd74d28db2d6dab23e1c510)

Code is as claimed: Fuelcen_control_center_destroyed is cleared before multi_send_endlevel_start(1) and network_do_frame(1,1). network_do_frame sends network_send_endlevel_packet() only when Fuelcen_control_center_destroyed is set, so that copy is skipped. multi_send_endlevel_start itself still sends one endlevel packet (connected is set to 5 first, so the Assert on the flag in network_send_endlevel_sub is not involved). Effect is one packet less; not testable while the IPX layer is a stub.

Ours:
```c
Fuelcen_control_center_destroyed = 0;
...
if (Game_mode & GM_MULTI)
	multi_send_endlevel_start(1);
...
if (Game_mode & GM_NETWORK)
	network_do_frame(1, 1);
...
PlayerFinishedLevel(1);
```

Proposed repair:
```c
move  Fuelcen_control_center_destroyed = 0;  after  PlayerFinishedLevel(1);
```

### C0739. Exit camera outside the terrain grid makes the renderer index out of bounds

`main/terrain.c` render_terrain, line 257 · memory or data corruption · third-party levels or missions · source: [Chocolate Descent c6cfea974](https://github.com/InsanityBringer/ChocolateDescent/commit/c6cfea974180fc45b6f95c97d2d106a31f2cae77)

viewer_i and viewer_j are the camera's cell and are not clamped. viewer_i > high_i makes the first loop read HEIGHT(i+1,..) and LIGHT() past the map; a negative viewer_j makes the second j loop run down to negative j, read save_row[j] and write save_row[j+1] and save_row[viewer_j] before the array. With SHORT_SEQUENCE defined the camera only backs away about 200 units (5 cells of 40) from the exit point; stock exit points are 8,8, 8,10 and 5,10 in a 16x16 grid, which keeps it inside as far as can be estimated (guess, not measured). An exit point near the grid edge in custom endlevel data could put it outside. Choco added only the upper clamp, in a slew-mode change.

Ours:
```c
viewer_i = vm_vec_dot(&tv,&surface_orient.rvec) / GRID_SCALE;
viewer_j = vm_vec_dot(&tv,&surface_orient.fvec) / GRID_SCALE;
```

Proposed repair:
```c
if (viewer_i < low_i) viewer_i = low_i;
if (viewer_i > high_i) viewer_i = high_i;
if (viewer_j < low_j) viewer_j = low_j;
if (viewer_j > high_j) viewer_j = high_j;
```

### C0776. Reopening a closing door not in ActiveDoors uses NULL or another door's entry

`main/wall.c` wall_open_door, line 398 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 2cb3bac25](https://github.com/dxx-rebirth/dxx-rebirth/commit/2cb3bac259992b62e78366a44a24c9a2705f6c88), [DXX-Rebirth 46ffb9d3f](https://github.com/dxx-rebirth/dxx-rebirth/commit/46ffb9d3f883661a1192b94c517a833c51418319)

For a wall whose state is neither CLOSED, OPENING nor WAITING, wall_open_door() searches ActiveDoors; when nothing matches, d is NULL (Num_open_doors 0, NULL dereference) or the last entry, whose time and wall numbers are then overwritten. In our code all state changes go through the ActiveDoors list (non-auto doors leave the list but keep state OPENING, which returns early), savegames store both, and stock levels have all walls CLOSED and no stored doors (checked). The state can disagree with the list when a level file stores a wall in state CLOSING without a door record (v20+ levels read Walls[] raw) or through multiplayer messages; whether any real file or packet sequence does that was not settled.

Ours:
```c
d = NULL;
for (i=0;i<Num_open_doors;i++) {		//find door
	d = &ActiveDoors[i];
	if (d->front_wallnum[0]==w-Walls || d->back_wallnum[0]==w-Walls || (d->n_parts==2 && (d->front_wallnum[1]==w-Walls || d->back_wallnum[1]==w-Walls)))
		break;
}
...
d->time = WallAnims[w->clip_num].play_time - d->time;
```

Proposed repair:
```c
if (i < Num_open_doors) {
	d->time = WallAnims[w->clip_num].play_time - d->time;
	if (d->time < 0)
		d->time = 0;
} else {	//not in the list: start a new door
	d = &ActiveDoors[Num_open_doors++];
	d->time = 0;
}
```

### C0782. More than 49 doors moving at once, or a level file with more, overruns ActiveDoors[]

`main/wall.c` wall_open_door, line 405 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 329ff6771](https://github.com/dxx-rebirth/dxx-rebirth/commit/329ff677188e6b8dc252289ef2035ab7c04ff976)

ActiveDoors has MAX_DOORS = 50 entries; wall_open_door appends at Num_open_doors and the only check is an Assert, compiled out. The removal loops in wall_close_door and do_door_open copy ActiveDoors[i+1] for i up to Num_open_doors-1, so they read the slot after the last live one, ActiveDoors[50] when the table is full; do_door_open/do_door_close also write ActiveDoors[Num_open_doors].time, i.e. the same slot past the live entries. Auto doors stay in the table while open and waiting, so in play the overrun needs about 50 doors opened by the player and robots within one door wait time; whether that happens in any level (stock or custom) was not settled. load_game_data sets Num_open_doors = doors_howmany and reads that many records into ActiveDoors[] with no bound, so a level file with doors_howmany > 50 overruns it directly (badfile).

Ours:
```c
d = &ActiveDoors[Num_open_doors];
d->time = 0;
Num_open_doors++;
Assert( Num_open_doors < MAX_DOORS );
...
for (i=door_num;i<Num_open_doors;i++)
	ActiveDoors[i] = ActiveDoors[i+1];
```

Proposed repair:
```c
else {							//create new door
	if (Num_open_doors >= MAX_DOORS)
		return;
	d = &ActiveDoors[Num_open_doors];
...
for (i=door_num;i<Num_open_doors-1;i++)
	ActiveDoors[i] = ActiveDoors[i+1];
/* load_game_data: if (game_fileinfo.doors_howmany > MAX_DOORS) Error(...) */
```

### C0765. Linked two-part door removed from ActiveDoors inside its own part loop

`main/wall.c` do_door_close, line 699 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 915172478](https://github.com/dxx-rebirth/dxx-rebirth/commit/915172478f3e07faaa8a02e4cacc8c915e35ab2f)

do_door_close() calls wall_close_door(door_num) inside for (p=0;p<d->n_parts;p++); wall_close_door() shifts ActiveDoors down and decrements Num_open_doors. For n_parts 2 the p=1 pass then works on the next door (advancing its time a second time) or, for the last entry, on the stale copy of ActiveDoors[door_num+1], whose own n_parts/time can call wall_close_door() again and drive Num_open_doors negative. do_door_open() does the same removal for non-auto doors, and the obstruction check loop in do_door_close() tests part 0's wall w for both parts. Reachable only with doors whose linked_wall is set: no stock level has one (the two linked walls of level17 are illusion walls, never opened by wall_open_door), nor do the add-ons in ~/descent1/missions; whether other add-on levels have linked doors is not known.

Ours:
```c
for (p=0;p<d->n_parts;p++) {
...
	if (i > 0) {
...
	} else 
		wall_close_door(door_num);
}
```

Proposed repair:
```c
int remove = 0;
for (p=0;p<d->n_parts;p++) {
...
	} else
		remove = 1;
}
if (remove)
	wall_close_door(door_num);
(do_door_open: same flag, shift the list once after the loop; obstruction loop: w = &Walls[d->front_wallnum[p]];)
```

### C0094. Error or Warning message over 248 characters overruns its 256 byte buffer

`misc/error.c` Error, line 147 · minor · normal play, 1.5 data · source: [DXX-Rebirth 2cd7748e9](https://github.com/dxx-rebirth/dxx-rebirth/commit/2cd7748e938ea566c6e7f955da849917d341c1de)

Error and Warning vsprintf into 256-byte globals without a limit. In our tree all arguments from data are short: file names up to 13 characters, endlevel lines up to 80, so those messages stay under about 150 characters. The only unbounded argument is SDL_GetError() in arch/sdl/main.c and video.c; whether SDL (sdl12-compat over SDL2/SDL3) ever returns a text over about 240 characters I could not settle. set_exit_message and error_init check the length only after writing, but their only callers pass NULL or an empty string.

Ours:
```c
strcpy(exit_message,"\nError: ");

va_start(arglist,fmt);
vsprintf(exit_message+strlen(exit_message),fmt,arglist);
```

Proposed repair:
```c
	vsnprintf(exit_message+strlen(exit_message),sizeof(exit_message)-strlen(exit_message),fmt,arglist);
/* Warning: the same with warn_message */
```

### C0024. Edge vertex with smaller rounded y gives negative dy: fix_recip[-n] read, garbage edge

`texmap/ntmap.c` ntexture_map_lighted, line 658 · wrong drawing · normal play, 1.5 data · source: [Chocolate Descent 48713dd97](https://github.com/InsanityBringer/ChocolateDescent/commit/48713dd971c15785ca4a4042d60942dd6bec8436), [DXX-Rebirth 90300d54d](https://github.com/dxx-rebirth/dxx-rebirth/commit/90300d54d95b17115927fb8eb3651015d9ebd44c)

At an edge break the walker moves to the next vertex whose integer y differs from y. If that vertex has a smaller integer y (a non-monotone edge chain), dy is negative, passes 'dy < FIX_RECIP_TABLE_SIZE' and fix_recip[dy] reads the global before the table. The garbage slope bends the edge, and next_break_left/right lies above y so the edge is never updated again: the rest of the polygon is drawn with wrong spans (x is clipped to the window, so no write outside). Same code in ntexture_map_lighted_linear and texture_map_flat (tmapflat.c:203, 222). Not settled: whether projection and clipping rounding really produce such a chain; floor keeps the order of monotone values, so it needs a near-horizontal or near-duplicate vertex pair whose order flips by rounding, or a non-planar model polygon seen edge-on. Choco's comment says it happens rarely.

Ours:
```c
dy = f2i(t->verts[vlb].y2d) - f2i(t->verts[vlt].y2d);
if (dy < FIX_RECIP_TABLE_SIZE)
	recip_dy = fix_recip[dy];
else
	recip_dy = F1_0/dy;
```

Proposed repair:
```c
if (dy < 0)
	dy = 0;
if (dy < FIX_RECIP_TABLE_SIZE)
	recip_dy = fix_recip[dy];
else
	recip_dy = F1_0/dy;
(at all 4 places in ntexture_map_lighted, 4 in ntexture_map_lighted_linear, 4 in texture_map_flat)
```

### C0025. Polygon whose vertices all round to y = -1 draws a span through y_pointers[-1]

`texmap/ntmap.c` ntexture_map_lighted, line 745 · crash or hang · normal play, 1.5 data

The loop skips rows above Window_clip_top, but the last call after the loop does not. When topy == boty == -1 the loop does not run and ntmap_scanline_lighted is called with y = -1; asm_tmap_scanline_per has its row check commented out and loads y_pointers[-1] (the global before the table) as row offset, then writes the span at write_buffer plus that value. tmap_lin/tmap_ll/tmap_flt/tmapfade reject y = -1 by an unsigned compare, so only the perspective path is affected. Not settled: whether the clipper can deliver a polygon whose projected y values all lie in (-1, 0), e.g. a sliver along the top plane where every vertex is a clip point rounded down.

Ours:
```c
			if (y >= Window_clip_top)
				ntmap_scanline_lighted(srcb,y,xleft,xright,uleft,uright,vleft,vright,zleft,zright,lleft,lright);
...
	}
	ntmap_scanline_lighted(srcb,y,xleft,xright,uleft,uright,vleft,vright,zleft,zright,lleft,lright);
(tmap_per.asm:)
	mov	edi,_fx_y
;;	cmp	edi,_window_bottom
;;	ja	goto_none_to_do
	mov	edi,_y_pointers[edi*4]
```

Proposed repair:
```c
	if (y >= Window_clip_top)
		ntmap_scanline_lighted(srcb,y,xleft,xright,uleft,uright,vleft,vright,zleft,zright,lleft,lright);
```

### C0814. Perspective mapper divides by the span's start z unchecked: z 0 traps (SIGFPE)

`texmap/tmap_per.asm` asm_tmap_scanline_per_, line 258 · crash or hang · third-party levels or missions · source: [Chocolate Descent 2ebb26141](https://github.com/InsanityBringer/ChocolateDescent/commit/2ebb261411f6111b0f1c06ff3be3dab8167eaed2)

ecx = _fx_z (zleft from ntexture_map_lighted) is used by idiv for the first pixel in tmap_loop0, NotDwordAligned1, NotDwordAligned1_nolight and the initial U0/V0 division at DwordAligned1; the 'je _div_0_abort' test only follows the first add of _fx_dz_dx. zleft starts at a vertex z (fixdiv(12.0, depth), at least 1 raw unit) and is stepped by dz_dy = fixmul(dz, recip_dy), which rounds down, so on an edge running from near to far it can undershoot the far vertex by up to one raw unit per row and reach 0. That needs the far vertex's raw z below the edge height in rows, i.e. a vertex more than about 4000 units away (raw z < 200) on a tall edge of a face that is still within Max_perspective_depth (at most 8 segments) of the viewer. Not settled: whether any level, stock or custom with very long segments, produces such a face; stock segments make it practically impossible.

Ours:
```asm
	mov	ecx,_fx_z
...
tmap_loop0:
	mov	eax, ebp	; get v
	mov	edx, eax
	sar	edx, 31
	idiv	ecx	; eax = (v/z)
```

Proposed repair:
```asm
	mov	ecx,_fx_z
	test	ecx,ecx
	jle	_none_to_do	; z 0 or wrapped: nothing sensible to draw
```

### C0816. Exit flythrough through degenerate segments extracts angles from an unset matrix: divide trap

`vecmat/vecmat.asm` vm_extract_angles_matrix, line 1537 · crash or hang · third-party levels or missions

vm_extract_angles_matrix divides with the raw fixdiv macro (shl/sar + idiv), which raises #DE (SIGFPE, game ends) when the quotient does not fit 32 bits. For any matrix the first division is harmless: the divisor is the larger of |sin h|,|cos h| (>= 0.707) of the heading taken from the same fvec, so the quotient is the horizontal length of fvec; it overflows only for |fvec| >= 32768. The second pair, m4/cp and m5/cp, overflows when cp is small against m4/m5. do_endlevel_flythrough passes dest_orient, a local that vm_vector_2_matrix leaves untouched when headvec (centre of the next segment minus centre of the current one) is zero (bad_vector returns without writing). Stack garbage there can exceed both limits. Not settled: whether a level can have two connected exit-path segments with the same centre (only broken custom levels) and what the stack holds at that point.

Ours:
```asm
get_cosp:	fixdiv	ebx	;cp = chcp / ch
...
	mov	eax,[esi].m4	;m4 = sbcp
	fixdiv	ecx	;get sb
	mov	ebx,eax	;save sb
	mov	eax,[esi].m5	;get cbcp
	fixdiv	ecx	;get cb
```

Proposed repair:
```asm
endlevel.c do_endlevel_flythrough: start from a valid matrix, so a zero headvec keeps the old orientation:
	vms_matrix dest_orient = obj->orient;
```

## Judged not to be bugs (133)

One line each with the reason.

- C0072 ``: Looping sounds ignore loop_start/loop_end. Descent 1 has no loop range API: our tree has no loop_start/loop_end, digi_play_sample_looping or digi_link_sound_to_object3 (they are Descent 2 features), and every D1 looping sound loops whole. (source: [DXX-Rebirth 4bdbb2cf9](https://github.com/dxx-rebirth/dxx-rebirth/commit/4bdbb2cf9c5f7602ce860369d5be7193c914a298))
- C0073 ``: MIDI buffer freed while SDL_mixer still reads it. In SDL_mixer 1.2.12 (tools/build/sdl-src) every MIDI loader (Timidity_LoadSong_RW, fluidsynth_loadsong_RW, native_midi) reads the whole RWops and closes it inside Mix_LoadMUSType_RW, so freeing mid afterwards is safe. (source: DXX-Rebirth, current code)
- C0083 ``: Long hog= value overflows AltHogFilename. Guarded in our code: load_mission accepts the hog= value only when strlen(v) < 64 and get_value returns NULL when there is no '=' (commit 'Parse the hog line of mission files safely').
- C0122 ``: Cloak info and Believed_player_pos not set at ship start. Every way to become cloaked (powerup.c POW_CLOAK, the cloak cheat, multi.c) calls ai_do_cloak_stuff, and the cloak flag is cleared at level start and for a new ship (gameseq.c), so stale cloak data is never read. (source: [DXX-Rebirth f16c4def1](https://github.com/dxx-rebirth/dxx-rebirth/commit/f16c4def1d37134893d9e927d12f5177124f547e))
- C0124 ``: danger_laser_num not reset by init_ai_object. danger_laser_num is only ever set to -1 or to a valid object number (object.c Player_fired_laser_this_frame), the level loader does not read it and obj_create zeroes it, so the Objects[] index is always in range; a stale value only matters if type and signature also match, and ai_move_relative_to_player resets it to -1 otherwise. (source: [DXX-Rebirth 2da48e128](https://github.com/dxx-rebirth/dxx-rebirth/commit/2da48e12872b78e73b640b3a09352320a5a27e92))
- C0127 ``: init_ai_objects initialises freed slots that still have control_type CT_AI. Freed robot slots keep a valid robot id and only their own unused ai_info/Ai_local_info fields are written, which obj_create clears again (the object) or init_ai_object rewrites; ai_path_garbage_collect already tests type == OBJ_ROBOT. The set_player_awareness_all part is the C0141/C0142 line. (source: [DXX-Rebirth 4a2c9325b](https://github.com/dxx-rebirth/dxx-rebirth/commit/4a2c9325bb41fa6f1fcabe86f3b46a501bc3459e))
- C0129 ``: Boss cloak, teleport and gate times carry over between levels. GameTime is never reset, so the stale times lie further in the past than every boss interval and the boss cloaks, teleports and gates at the start exactly as with freshly reset values; Boss_hit_this_frame only forces a cloak that is due anyway. (source: DXX-Rebirth, current code)
- C0131 ``: Boss start segment added to the teleport list without a size check. The level places the boss in that segment, so it fits there; teleporting back to it is the original design, Rebirth's change is a behaviour change. (source: [DXX-Rebirth c2ea427f7](https://github.com/dxx-rebirth/dxx-rebirth/commit/c2ea427f798d36d263a1168c8a32cfa4e6fec471))
- C0134 ``: Division by zero for a robot with strength 0. Robot strength comes only from the robot table of descent.pig (D1 1.5 has no per-level robot data); all stock robots have a non-zero strength, and the table is not validated anywhere, so only a modified pig reaches it. (source: [DXX-Rebirth 3563bfb85](https://github.com/dxx-rebirth/dxx-rebirth/commit/3563bfb85a123b891df49a1269773f480eaea4a6))
- C0138 ``: move_towards_segment_center moves pos without relinking the object. The move is shorter than the distance to the centre of the object's own segment, so from a position inside that (convex) segment it stays inside; pos and segnum only disagree afterwards if they already did before, and Rebirth's change is a rewrite of the behaviour. (source: DXX-Rebirth, current code)
- C0139 ``: Other objects block robot line of sight to the player. FQ_CHECK_OBJS is the intended Descent 1 behaviour; Descent 2 changed the design. (source: [DXX-Rebirth 46e7f8e3d](https://github.com/dxx-rebirth/dxx-rebirth/commit/46e7f8e3d54459ea07f36d70abfe72396185f696))
- C0507 ``: Team kill still adds a personal kill. Original behaviour: Descent 2's multi_compute_kill (choco main_d2/multi.cpp:824-829) keeps the same rule; Rebirth changed the scoring rule by design. (source: [DXX-Rebirth 3553ea3cf](https://github.com/dxx-rebirth/dxx-rebirth/commit/3553ea3cf7f58c6366ea8514114807d118beaf73))
- C0519 ``: Player explode loop reads past the message for large remote_created. Entries that are used (i < Net_create_loc <= MAX_NET_CREATE_OBJECTS = 20) lie inside the 57 byte message; for larger i the read value only selects between two empty mprintf branches, which NDEBUG compiles out. (source: DXX-Rebirth, current code)
- C0533 ``: multi_new_game does not reset per-player stats and the reactor flag. Both network entry points (network_start_game, network_join_game) call network_init, which runs init_player_stats_game for all 8 players and clears Fuelcen_control_center_destroyed right around multi_new_game (network.c:169-175); the serial path does the same for the reactor in com_reset_game. (source: [DXX-Rebirth 2a15431ec](https://github.com/dxx-rebirth/dxx-rebirth/commit/2a15431ec77617f0d53d6e60a00794ed95c8718f), [DXX-Rebirth 897a6aaf6](https://github.com/dxx-rebirth/dxx-rebirth/commit/897a6aaf6bd298c8733e12e2afc55595d60300d0))
- C0538 ``: Player ship texture copy fixed at 6 entries. The loop matches the D1 player ship (the code itself replaces textures 4 and 5 with the multiplayer colours); a model with another texture count needs a modified descent.pig, and Rebirth's change serves replacement ship models that D1 1.5 cannot load. (source: [DXX-Rebirth 32ebfab29](https://github.com/dxx-rebirth/dxx-rebirth/commit/32ebfab29d5b8dda8234c91ad6538bec85552d73))
- C0544 ``: Play-sound message stores an int at an unaligned offset. The *(int *) store is in the #ifdef SHAREWARE branch of multi_send_play_sound; our build writes single bytes (multibuf[count] = (char)sound_num). (source: [DXX-Rebirth 822249304](https://github.com/dxx-rebirth/dxx-rebirth/commit/822249304ccc00fd27d82808cc3b9e490c73ca2d))
- C0043 `2d/bitblt.c` gr_bm_bitblt: Clipped blit accepts non-positive width or negative source offset. Every caller (newmenu.c, kconfig.c via nm_restore_background with constant 0,INFO_Y,310) passes non-negative coordinates and positive sizes that fit the 320x200 canvas, so neither a negative width nor a negative dx/sx reaches gr_bm_ubitblt.
- C0049 `2d/font.c` gr_printf: gr_printf formats into a 1000 byte buffer with vsprintf, no va_end. Every gr_printf/gr_uprintf caller formats short bounded strings (TXT_ texts, callsigns of 9 bytes, score names, the 50 byte cool saying, credits lines of at most 80 bytes), far below 1000 bytes, and va_end is a no-op on i386 gcc. (source: [DXX-Rebirth 609f4e926](https://github.com/dxx-rebirth/dxx-rebirth/commit/609f4e9261d0a88b744abee10bd4e9ef58a2ceb4), [DXX-Rebirth 347292d86](https://github.com/dxx-rebirth/dxx-rebirth/commit/347292d8666dbaed6e97f28737571d88a9be1d8f), [DXX-Rebirth ab4975bab](https://github.com/dxx-rebirth/dxx-rebirth/commit/ab4975bab0fc1aae6f945d158df802506c2e82f9), [DXX-Rebirth 60727dd7d](https://github.com/dxx-rebirth/dxx-rebirth/commit/60727dd7d5c56075b9751dc00f8b2b13908fc936))
- C0057 `2d/palette.c` gr_use_palette_table: Palette file size only checked by a compiled-out Assert. cfread reads at most the fixed 768+8704 bytes into the static arrays, so a short or long palette file only gives wrong colours (the rest keeps the previous palette), with no out of bounds access. (source: [DXX-Rebirth 372ab2a8d](https://github.com/dxx-rebirth/dxx-rebirth/commit/372ab2a8ddbae9b929ae72207d4059955c5f0575))
- C0055 `2d/palette.c` gr_find_closest_color: Closest colour search never returns palette index 254. Index 254 is the super-transparent colour (bitmap.c maps super_transparent_color to 254, texmerge.c skips c==254), so excluding it from remapping is intended; returning 254 would punch holes into overlay textures. (source: DXX-Rebirth, current code)
- C0059 `2d/pcx.c` pcx_errormsg: pcx_errormsg walks past the message list for a large error number. The highest code is PCX_ERROR_MEMORY (7), which lands on the array's implicit final NUL inside pcx_error_messages (an empty message), so no code reaches past the array. (source: [DXX-Rebirth f6125b5f2](https://github.com/dxx-rebirth/dxx-rebirth/commit/f6125b5f2d8e0fb142d8b29f365fe476d4a28341))
- C0014 `3d/points.asm` g3_code_point: Point exactly 32768.0 units behind the eye not coded as behind. Needs a rotated z of exactly 0x80000000; stock levels stay within 2338 units of the origin and at such distances the rotation itself already overflows, so the single value is not a separate fault. (source: [Chocolate Descent c5904b668](https://github.com/InsanityBringer/ChocolateDescent/commit/c5904b668abc835f7e0ec7dfcea3881fb9ad1634))
- C0015 `3d/setup.asm` g3_end_frame: Temporary clip points are never reset between frames. Only matters if a path leaks temporary points; the leaks found (A02-A07 in BUGS.md) are fixed and the finder names no remaining one. (source: [DXX-Rebirth cdf0d887f](https://github.com/dxx-rebirth/dxx-rebirth/commit/cdf0d887f6091193b8f7348c68c9cfaed75b3bcb))
- C0016 `arch/x86/inline.asm` fixdiv: fixdiv/fixmuldiv trap on a zero divisor or oversized quotient. Not a fault by itself and the same as the DOS build (MAP.md M03); a finding needs a caller that can pass such values, and those are judged at their call sites. (source: [DXX-Rebirth f34a57f3f](https://github.com/dxx-rebirth/dxx-rebirth/commit/f34a57f3f7d712cc6c471384aac7fedd437d5395))
- C0810 `fix/fix.asm` fix_acos: fix_acos/fix_asin index far before the table for input 0x80000000. Every caller passes a value bounded near +-1.0: fix_atan2 divides the smaller component by the magnitude, vm_vec_delta_ang normalizes both vectors, vm_extract_angles_vector normalizes first, and the only _norm/_normalized users (digi.c with vm_vec_normalized_dir_quick, physics.c via vm_vec_delta_ang) give dot products or components of (near) unit vectors, so 0x80000000 cannot arrive; larger values are clamped by the existing jle.
- C0102 `main/ai.c` ai_fire_laser_at_player: abs() around the comparison in the robot lead-aim test. player_direction_vector is bpp_diff - bpp_diff, always 0, so the test is true with either abs placement and moving the parentheses changes nothing; making robots really lead the player would change original gameplay. (source: [DXX-Rebirth 5c476ddcc](https://github.com/dxx-rebirth/dxx-rebirth/commit/5c476ddcc339caa6ffcc75f3c861528e05cc791f))
- C0119 `main/ai.c` do_boss_dying_frame: Boss death end block repeats or never fires after loading a game. explode_object sets control_type = CT_NONE, so the AI and this block run only once, and GameTime is saved and restored with Boss_dying_start_time (state.c:669/873), so it does not go back after loading. (source: [DXX-Rebirth d09569b56](https://github.com/dxx-rebirth/dxx-rebirth/commit/d09569b56c5885ae39bdbf8a5536700f9942995e))
- C0098 `main/ai.c` ai_do_actual_firing_stuff: Robot whose gun is exactly at 0,0,0 never fires. gun_point is a world position from calc_gun_point; all three 16.16 coordinates being exactly 0 is one point in space and has no practical effect, the change in Rebirth is a refactoring. (source: [DXX-Rebirth dbab38b8e](https://github.com/dxx-rebirth/dxx-rebirth/commit/dbab38b8eada155abf3b154a3cea683a4a9c7f6c))
- C0096 `main/ai.c` add_awareness_event: Non-weapon object with id VULCAN_ID dropped from awareness events. The only non-weapon callers pass the player object (collide.c collide_player_and_wall, game.c fusion warm-up), whose id is a player number 0..7 and never VULCAN_ID (11). (source: [DXX-Rebirth 9f26e2211](https://github.com/dxx-rebirth/dxx-rebirth/commit/9f26e2211e71036a155aad9a7ca3ff92d7b49c3c))
- C0152 `main/aipath.c` maybe_ai_path_garbage_collect: Path garbage collection intervals count frames. Only the moment of compaction changes; the buffer limits are enforced by fill level, and at high frame rates the reset branch (collected in this or the previous frame) gets rarer, not more likely; no game-visible effect. (source: DXX-Rebirth, current code)
- C0159 `main/automap.c` do_automap: FrameTime spike after leaving the paused automap. stop_time() at entry and start_time() at exit shift last_timer_value by the paused span, so the next calc_frame_time() sees no jump. (source: [DXX-Redux 0e5a05891](https://github.com/dxx-redux/dxx-redux/commit/0e5a0589176c55c2bfebe8abbd28dbeb8d651705))
- C0205 `main/collide.c` collide_weapon_and_wall: Mega missile on lava makes a weak explosion with the volatile vclip. Gameplay change backported from Descent 2, not a fault of the Descent 1 code. (source: [DXX-Rebirth a4f06f1f5](https://github.com/dxx-rebirth/dxx-rebirth/commit/a4f06f1f51d4b42b9ed58b159f27b3abcd448382))
- C0204 `main/collide.c` collide_weapon_and_wall: Flare hitting lava is not removed. Original behaviour: a player flare is never killed by a wall hit, it has PF_STICK and stops on lava as on any wall after one volatile explosion; making flares die in lava is a Descent 2 design change. (source: [DXX-Rebirth 1a89c345a](https://github.com/dxx-rebirth/dxx-rebirth/commit/1a89c345a8bd6831da693d620de8935c45425fd5))
- C0187 `main/collide.c` collide_hostage_and_player: Hostage beyond the tenth not counted as rescued. load_hostage_data, which reassigns hostage ids by slot, is under HOSTAGE_FACES and not compiled; verify_object (gamesave.c:542) limits a hostage id to 0..N_hostage_types (MAX_HOSTAGE_TYPES 1), so hostage_rescue always gets 0 or 1 and counts the rescue. (source: DXX-Rebirth, current code)
- C0203 `main/collide.c` collide_weapon_and_debris: Fusion bolt dies when it touches debris. Intended original behaviour: the unconditional OF_SHOULD_BE_DEAD is an explicit statement and Parallax kept it unchanged in Descent 2's collide_weapon_and_debris. (source: DXX-Rebirth, current code)
- C0217 `main/controls.c` read_flying_controls: Second divide guard for max_rotthrust recomputes ft from max_thrust. FrameTime is at least F1_0/150 here (game.c clamps it), so the guard and the overflow both need max_rotthrust of 218.0 or more; the stock ship value is far below and no data path supplies such a value.
- C0230 `main/endlevel.c` do_endlevel_frame: Big exit explosion created inside the exit model. Original intended look; Rebirth's offset toward the viewer and black exit cover are cosmetic additions, and the finder only guesses at a visible fault. (source: DXX-Rebirth, current code)
- C0243 `main/fireball.c` choose_drop_segment: Net powerup drop falls back to a random segment. The random fallback is the documented original behaviour (comment above the function: 'After a few tries, use a random segment'); Rebirth's retry with lower depth is a design change. (source: [DXX-Rebirth 728442ff9](https://github.com/dxx-rebirth/dxx-rebirth/commit/728442ff96700321547965de98d07274261a013b))
- C0277 `main/fuelcen.c` robotmaker_proc: robotmaker_proc indexes RobotCenters with an unchecked matcen_num from the level. For robot-maker segments matcen_num is not taken from the file: matcen_create (via fuelcen_activate at load) sets it to the running Num_robot_centers, so it exceeds the array only when RobotCenters already overflowed, which is the C0269 cluster. (source: DXX-Rebirth, current code)
- C0286 `main/fvi.c` find_vector_intersection: find_vector_intersection checks startseg only with Assert. Speculative: no caller with an invalid startseg was named or found; callers pass the segnum of a linked object or a just validated segment, so the Rebirth check is defensive. (source: DXX-Rebirth, current code)
- C0287 `main/fvi.c` fvi_sub: stackavail guard in fvi_sub never fires. The guard only prints a debug message; recursion depth is bounded by MAX_SEGS_VISITED (100, goto quit_looking), about 100 frames of roughly 1 KB, which fits the Linux stack (worth remembering for the m68k stack size). (source: [DXX-Rebirth dbf4d5583](https://github.com/dxx-rebirth/dxx-rebirth/commit/dbf4d55839212f652a5e7d5600853560ec7be35b))
- C0309 `main/game.c` mark_player_path_to_segment: Exit path cheat flag never reset. Wrong: StartNewLevelSub (gameseq.c, last line) resets Last_level_path_created to -1, and new games, restarts and savegame restores all go through it. (source: DXX-Rebirth, current code)
- C0305 `main/game.c` ReadControls: Alt-F3 restores a savegame while the player is dead. Guarded: while Player_is_dead the key loop in ReadControls leaves with break before the key switch (line 2666), so Alt-F3 is never handled when dead. (source: [DXX-Rebirth ee5dff5c4](https://github.com/dxx-rebirth/dxx-rebirth/commit/ee5dff5c416c2e4902b76677974602c82e40f72c))
- C0304 `main/game.c` GameLoop: Global_laser_firing_count -= call that also writes it. Not undefined: the function call is a sequence point, only the read order is unspecified, and our gcc build reads the count after the call (0 - rval, then clamped to 0), which is the intended result. (source: [DXX-Retro 54cb19185](https://github.com/CDarrow/DXX-Retro/commit/54cb191850e4fc295929870302ca029ae5e1facb))
- C0316 `main/gamemine.c` load_mine_data_compiled_new: Segment special type from the level not validated. Every segment's special goes through fuelcen_activate at load, and fuelcen_create stops with Error("Invalid station type") for any value other than 0..4, so no out-of-range value survives to be used as an index; a clean error exit on a broken level is the intended original behaviour. (source: [DXX-Rebirth b0b53c271](https://github.com/dxx-rebirth/dxx-rebirth/commit/b0b53c2711106f363735ec8978a7002bb958c205), [DXX-Rebirth b550a5aa1](https://github.com/dxx-rebirth/dxx-rebirth/commit/b550a5aa13228b296c6a11c540328390a5b73aa6))
- C0371 `main/gamesave.c` verify_object: Invalid powerup id becomes an extra life with the old animation. This is the original's own repair of a broken level file; which powerup to substitute is a choice, and the leftover vclip only matters for a damaged file (out-of-range vclip_num is covered by the C0360 cluster). (source: DXX-Rebirth, current code)
- C0361 `main/gamesave.c` read_object: Hostage with id POW_VULCAN_WEAPON gets a vulcan ammo count. ctype.powerup_info.count is read only in powerup.c when a powerup is picked up; for a hostage the written value is never used. (source: [DXX-Rebirth 9f26e2211](https://github.com/dxx-rebirth/dxx-rebirth/commit/9f26e2211e71036a155aad9a7ca3ff92d7b49c3c))
- C0352 `main/gamesave.c` load_game_data: WALL_EXPLODING flag loaded raw. Our D1 code has no WALL_EXPLODING flag (wall.h defines only BLASTED, DOOR_OPENED, DOOR_LOCKED, DOOR_AUTO), so a raw flag byte cannot leave such a state. (source: DXX-Rebirth, current code)
- C0358 `main/gamesave.c` load_level: First Strike level 19 overlapping rooms need a vertex hack. A quirk of the stock level data, not of the code; rebirth's commit replaced an OpenGL depth-test hack with this vertex move, and our software portal renderer is the DOS one and draws the level as DOS did. (source: [DXX-Rebirth 81baeaeaa](https://github.com/dxx-rebirth/dxx-rebirth/commit/81baeaeaa45ce7bc55bd250af1d33e38bff00c48))
- C0388 `main/gameseq.c` init_player_stats_level: hours_level not reset at level start. hours_level is only incremented (gameseq.c:664) and reset at a new game; nothing in our code reads it, so carrying it over has no effect. (source: [DXX-Rebirth 67407d211](https://github.com/dxx-rebirth/dxx-rebirth/commit/67407d211e78f741943a56bae0e326757843bf9b))
- C0386 `main/gameseq.c` init_player_stats_level: Stale Dead_player_camera after loading a game while dead. Our game.c handles only Print Screen, Pause, Esc and Backspace while Player_is_dead and breaks before the Alt+F3 restore case (game.c:2646-2665); every end of a death sequence goes through DoPlayerDead, which calls dead_player_end and clears Dead_player_camera, so the stale camera needs Rebirth's own 'load while dead' feature. (source: [DXX-Rebirth b5adb1838](https://github.com/dxx-rebirth/dxx-rebirth/commit/b5adb1838a3723d481d346019632a5e94f65d63d), [DXX-Rebirth 61a5524e4](https://github.com/dxx-rebirth/dxx-rebirth/commit/61a5524e4eadfd6f9108909e6fbf77eb45aae9e2))
- C0384 `main/gameseq.c` init_player_stats_level: Missile and flare fire times not reset at level start. allowed_to_fire_missile and allowed_to_fire_flare ignore a stamp more than 5 s (missile) or 1 s (flare) in the future, and state.c resets Next_missile_fire_time on restore, so a stale stamp after GameTime goes back can delay firing by at most those few seconds and only if the new GameTime lands just below it. (source: [DXX-Rebirth 4e3bf9243](https://github.com/dxx-rebirth/dxx-rebirth/commit/4e3bf92435c31cb5242333f32d48622654be6af4))
- C0382 `main/gameseq.c` DoEndLevelScoreGlitz: End level bonus rows of 30 bytes overflow with long texts. With the 1.5 and OEM texts the longest row, all_hostage_text ('Full Rescue bonus:    \t' + number + newline), needs 30 bytes up to 5 digits; 6 or 7 digits (20+ hostages at Insane) spill only into the next row of the same array, which is written afterwards, and the last row needs at most 24 bytes; a longer row needs a modified descent.txb. (source: DXX-Rebirth, current code)
- C0381 `main/gameseq.c` AdvanceLevel: Secret level linked to the last level leads to Last_level+1. A secret level whose table entry equals Last_level can never be entered: AdvanceLevel ends the game when Current_level_num == Last_level before it looks at secret_flag, and the warp cheats only accept positive numbers, so the +1 path is unreachable.
- C0402 `main/gauges.c` gauge_boxes: Status bar secondary weapon box one line taller than the primary box. Row 196 under both weapon boxes is black (palette 0) in the 'status' bitmap of the 1.5 DESCENT.PIG, so clearing it with the secondary box changes no pixel. (source: [DXX-Rebirth 8c2a40408](https://github.com/dxx-rebirth/dxx-rebirth/commit/8c2a40408570446989f4441f94f3e18adf18a65b))
- C0411 `main/gauges.c` hud_show_weapons: Data strings passed to gr_printf as format. The strings passed as format in gauges.c are numbers formatted by sprintf or descent.txb texts without '%'; no player name goes through this path. (source: [DXX-Rebirth 1c261a137](https://github.com/dxx-rebirth/dxx-rebirth/commit/1c261a137faac5bf85c5258d951d7da7fc8e78b7))
- C0401 `main/gauges.c` draw_weapon_info_sub: Laser level text buffer of 7 bytes overflows with a longer TXT_LVL. TXT_LVL is 'LVL' in the 1.5 and OEM text files, so "LVL: 0" plus terminator fills temp_str[7] exactly; an overflow needs a modified descent.txb. (source: DXX-Rebirth, current code)
- C0410 `main/gauges.c` sb_draw_shield_num: Shield number erase colour read from an RLE status bar bitmap. The 'status' bitmap in the 1.5 DESCENT.PIG has flags 0 (not RLE), so gr_gpixel reads real pixels. (source: DXX-Rebirth, current code)
- C0428 `main/kconfig.c` controls_read_all: Turbo cheat said to have no effect on thrust because of the FrameTime clamp. calc_frame_time doubles FrameTime in turbo mode while key_down_time is real time, so speed_factor*key_down_time equals the doubled FrameTime and the clamp does not cut it; redux needed the change because its key times derive from FrameTime. (source: [DXX-Redux 9edc5405d](https://github.com/dxx-redux/dxx-redux/commit/9edc5405d70bf5e08229ea4daa988eb989f87689))
- C0460 `main/laser.c` Laser_render: Unsupported weapon render type stops the game in Laser_render. Laser_render only runs for RT_LASER objects, which Laser_create_new makes only for WEAPON_RENDER_BLOB, so the VCLIP and default cases cannot be reached. (source: [DXX-Rebirth 0161e9870](https://github.com/dxx-rebirth/dxx-rebirth/commit/0161e98707b03d04f3ca4ff720e4bf2efc0587d0))
- C0450 `main/laser.c` Laser_create_new: Weapon render type LASER creates the object with rtype -1 and unset laser_length. No stock weapon that is fired uses render type 0 (only the empty entry 7); with a modified descent.pig the object gets render type 255 and render_object stops the game with Error("Unknown render_type"), a controlled exit. (source: DXX-Rebirth, current code)
- C0445 `main/laser.c` Laser_create_new: Multiplayer fusion reduction also applies in coop. The comment says the boost is wanted only in single player games, and coop is multiplayer, so the code does what it says. (source: [DXX-Rebirth 1fd7cb892](https://github.com/dxx-rebirth/dxx-rebirth/commit/1fd7cb8929e4170097fc2356940cf52b26690460))
- C0444 `main/laser.c` Laser_create_new: Quad laser damage reduction never applies because LASER_ID is 10. The branch is dead (player lasers use ids 0-3), but four full-damage bolts is how Descent 1 1.0-1.5 shipped and was balanced; Rebirth's current code excludes D1 from the reduction again (!EMULATING_D1, laser.cpp:778). (source: [DXX-Rebirth 553dc95b0](https://github.com/dxx-rebirth/dxx-rebirth/commit/553dc95b0575fdc87d2054032a216baad3f4e935), [DXX-Redux ef9d2c340](https://github.com/dxx-redux/dxx-redux/commit/ef9d2c34000391bbc813c58f77ab4b3e17d31ae1))
- C0452 `main/laser.c` Laser_create_new_easy: Robot does not fire when an object crosses the ray from its centre to its gun point. Original design: the code and its warning ('stuck in wall or object, didn't fire') reject the object case on purpose, and colliding objects are bounced apart, so the ray inside the robot is rarely crossed. (source: DXX-Rebirth, current code)
- C0438 `main/laser.c` find_homing_object: Player homing missile can lock onto powerups, weapons or debris in single player. Ordered_rendered_object_list only receives OBJ_ROBOT and OBJ_PLAYER objects (render.c:643), and it is filled by the render of the same frame before ReadControls fires missiles, so no other object types are in it. (source: DXX-Rebirth, current code)
- C0439 `main/laser.c` find_homing_object_complete: Homing target search uses quick magnitude and normalize. Precision choice of the original: the quick versions only gate the 250 unit range and rank the cone dot, there is no fault. (source: [DXX-Rebirth 65679c7c0](https://github.com/dxx-rebirth/dxx-rebirth/commit/65679c7c0f685925709a050c19a4077d6cc417cc))
- C0446 `main/laser.c` Laser_player_fire_spread_delay: Robot homing weapons take the stale Network_laser_track. That else branch is in Laser_player_fire_spread_delay, which only players reach (do_laser_firing, Flare_create, net_missile_firing); robots fire through Laser_create_new_easy. (source: [DXX-Rebirth bf662e0bc](https://github.com/dxx-rebirth/dxx-rebirth/commit/bf662e0bcc3302ccaf7b07db55958bbaeaec2582))
- C0441 `main/laser.c` homing_missile_turn_towards_velocity: Homing missile orientation turn depends on frame rate. The turn of the visible orientation is already scaled by FrameTime*8, so it is about the same per second above roughly 8 frames per second; only the velocity steering (B05) lacks the scaling. (source: [DXX-Rebirth 685216ca8](https://github.com/dxx-rebirth/dxx-rebirth/commit/685216ca8d75797ef3542152135fe20f676c3a78))
- C0453 `main/laser.c` Laser_do_weapon_sequence: Homing missiles stop accelerating 1 unit/s below their maximum speed. Original tuning; the missing 1 unit/s out of 60-90 is not a fault. (source: [DXX-Rebirth 046b534f3](https://github.com/dxx-rebirth/dxx-rebirth/commit/046b534f3a8c0a10fac114db5ee5171d0c8aac96))
- C0432 `main/laser.c` do_laser_firing_player: Fire rate depends on frame rate because Next_laser_fire_time accumulates. Adding fire_wait to Next_laser_fire_time keeps the average rate at exactly 1/fire_wait at any frame rate (several shots per frame when behind); Rebirth's change only caps it to one shot per frame. (source: [DXX-Rebirth ac095f84c](https://github.com/dxx-rebirth/dxx-rebirth/commit/ac095f84c70a0cc5072eb31483b7d03c6ed83856))
- C0433 `main/laser.c` do_laser_firing_player: Spreadfire toggle not reset for a new game or loaded savegame. Only decides whether the first spreadfire volley of a game is horizontal or vertical; the toggled flag is sent in the fire packet (Network_laser_flags) and demos record the objects, so nothing goes out of step. (source: [DXX-Rebirth 4d8d244bb](https://github.com/dxx-rebirth/dxx-rebirth/commit/4d8d244bb99e5106e6be0b637b95943d59a80a06))
- C0435 `main/laser.c` do_laser_firing_player: Weapon changed by auto_select_weapon inside the firing loop fires on the old weapon's terms. Whenever auto_select_weapon really changes Primary_weapon it calls select_weapon with wait_for_rearm 1, which sets Next_laser_fire_time = GameTime + REARM_TIME (weapon.c:324), so the loop ends at once. (source: DXX-Rebirth, current code)
- C0471 `main/lighting.c` set_dynamic_light: Object loop of set_dynamic_light reads Segments[-1] from Render_list. no_migrate_segs is #defined 1 under NDEBUG, so build_segment_list writes -1 only to Render_list[lcnt] and jumps to no_add without lcnt++; that slot lies outside N_render_segs and is overwritten by the next added segment, so no -1 is inside the counted list. (source: DXX-Rebirth, current code)
- C0476 `main/menu.c` DoMenu: Main menu items left partly uninitialised on the stack. newmenu_do3 reads value/min_value/max_value/group/text_len only under a type test for slider, input, radio, check and number items; the NM_TYPE_MENU items of the main menu set type and text, and newmenu fills the internal fields itself. (source: [DXX-Rebirth 6cbf0ca11](https://github.com/dxx-rebirth/dxx-rebirth/commit/6cbf0ca1104e9a7a84f1633eb503cfff4e046687))
- C0487 `main/mission.c` load_mission: briefing= and ending= of a mission file accept any name. An empty value cannot get through (get_value returns NULL when nothing follows '='), names are cut by add_term and checked for length < 13, a name without extension is handled since H13, and any other name is opened as given, which is the original behaviour. (source: [DXX-Rebirth 52b57dbd3](https://github.com/dxx-rebirth/dxx-rebirth/commit/52b57dbd31443369dbec4f51dc01a2a7af99ac2a))
- C0549 `main/multibot.c` multi_do_create_robot_powerups: del_obj in multi_do_create_robot_powerups partly uninitialised. object_create_egg reads only contains_count/type/id, segnum, pos and mtype.phys_info.velocity, all of which are set before the call; the unset fields are never read. (source: [DXX-Rebirth 9726c06b6](https://github.com/dxx-rebirth/dxx-rebirth/commit/9726c06b6acbbd5621eaabd926a17393005ef8b7))
- C0556 `main/multibot.c` multi_robot_request_change: multi_robot_request_change passes robot_controlled[slot] == -1 to the senders. multi_send_robot_position and multi_send_release_robot both return on objnum < 0 before touching Objects (Int3 is an empty function), so no Objects[-1] access happens. (source: [DXX-Rebirth bb9930bf5](https://github.com/dxx-rebirth/dxx-rebirth/commit/bb9930bf5b187aaf9aab0831f0c981f617adf3ea))
- C0570 `main/newdemo.c` nd_read_shortpos: Morphing-robot orientation fixup lacks an OBJ_FIREBALL type test. The condition can never be true where it stands (control_type is still 0 from the memset when nd_read_shortpos runs; that is the known BUGS.md rod-orientation row), and RT_FIREBALL with CT_EXPLOSION only occurs on fireball objects, so the extra type test changes nothing. (source: [DXX-Rebirth af97689d9](https://github.com/dxx-rebirth/dxx-rebirth/commit/af97689d98ef7bfcd9809131b7689edf9466f8c2))
- C0582 `main/newdemo.c` newdemo_read_demo_start: Demo start energy/shield bytes sign-extended where char is signed. We build with -funsigned-char, so char energy, shield hold 0..255 and i2f() gets the right value; it only matters if a later build drops that flag. (source: [Chocolate Descent 31b3df05d](https://github.com/InsanityBringer/ChocolateDescent/commit/31b3df05d6fadf6b82a04cdaf5d015e05c4113a0))
- C0589 `main/newdemo.c` newdemo_read_frame_information: Rewind applies the last of several energy/shield events of a frame. Our build records at most one PLAYER_ENERGY and one PLAYER_SHIELD event per recorded frame: render_frame writes START_FRAME once per rendered frame, rendering is mono only, and draw_hud (CM_FULL_SCREEN) and render_gauges (CM_FULL_COCKPIT/CM_STATUS_BAR) record in mutually exclusive cockpit modes, so the 'several events in one frame' case does not arise from recorded data. (source: [DXX-Redux 8dee408f2](https://github.com/dxx-redux/dxx-redux/commit/8dee408f23558126f42b2410f38c98bca9123303))
- C0562 `main/newdemo.c` interpolate_frame: interpolate_frame runs before the first demo frame was read. Not reachable in our flow: INTERPOLATE is chosen only after frame 10, and after newdemo_goto_beginning (NewdemoFrameCount 0) nd_playback_total is set to nd_recorded_total, so the read loop always reads frame 1 before interpolate_frame, whose two back_frames then stop at frame 0's events, never inside the header. (source: [DXX-Rebirth c02ca51f4](https://github.com/dxx-rebirth/dxx-rebirth/commit/c02ca51f4eb950157e69b35db058f7314b35a177))
- C0560 `main/newdemo.c` interpolate_frame: Demo interpolation also turns RT_WEAPON_VCLIP orientations. Harmless: RT_WEAPON_VCLIP objects are drawn by draw_weapon_vclip/draw_vclip_object, which reads orient only for VF_ROD clips; interpolating an unused matrix only costs time (its garbage source is the known nd_read_shortpos row). (source: [DXX-Rebirth f34a57f3f](https://github.com/dxx-rebirth/dxx-rebirth/commit/f34a57f3f7d712cc6c471384aac7fedd437d5395))
- C0607 `main/newmenu.c` nm_draw_background: Missing SCORES.PCX leaves the menu background with a NULL data pointer. pcx_read_bitmap fails before it sets the size, so nm_background stays 0x0 (global, zero initialised): gr_bm_bitblt returns at its clip test (sx1 >= bm_w) and the sub bitmap made at newmenu.c:1102 is only freed, so nothing reads the NULL pointer. (source: DXX-Rebirth, current code)
- C0604 `main/newmenu.c` draw_item: Slider text built in the 51 byte saved_text without a length check. Every slider in our code fits: the longest is the reactor life slider ("Reactor life: 75 min" + tab + 18 slider characters, about 40 bytes), other labels are short descent.txb strings with ranges of 9 or 16 steps; only a hand-edited text file could overflow it. (source: DXX-Rebirth, current code)
- C0614 `main/object.c` draw_polygon_object: bm_ptrs[10] filled only for the main model's textures, simpler model may read more. In the 1.5 descent.pig no simpler model has more textures than the model it replaces (parsed: all 78 models, e.g. 0:3->2:3, 16:6->18:5) and the largest n_textures is 6, so neither the uninitialised entries nor the 10 entry limit are reached with stock data. (source: DXX-Rebirth, current code)
- C0628 `main/object.c` reset_player_object: reset_player_object ORs the player's physics flags. No code in our tree sets other physics flags on the player object (automap only clears and restores PF_WIGGLE, object.c:2003 toggles PF_LEVELLING), so OR and assignment give the same result; the assert was in Rebirth's own multiplayer code. (source: [DXX-Rebirth e76c8cf26](https://github.com/dxx-rebirth/dxx-rebirth/commit/e76c8cf264d5cc105434e85bddab459511df1c70))
- C0620 `main/object.c` init_objects: Free object slots keep stale fields from the previous level. obj_create memsets every new object and level, demo and savegame loading overwrite the used slots completely; the candidate names no code that reads a field of an OBJ_NONE slot, Rebirth's memset is defensive. (source: [DXX-Rebirth 2196bdae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2196bdae0d0f9cd7fe93dad97efadda63eb5747b))
- C0623 `main/object.c` obj_free: obj_free can walk below Objects[0] when searching the new highest index. Slot 0 always holds the console player (OBJ_PLAYER or OBJ_GHOST, never OBJ_NONE) when obj_free runs, so the decrement stops at 0 at the latest; the only freeing of slot 0 (camera fallback, see C0630) happens with other objects above it and the type is restored right after. (source: [DXX-Rebirth caaf44e35](https://github.com/dxx-rebirth/dxx-rebirth/commit/caaf44e3587f430dcbca4d785fead51699e25e83))
- C0622 `main/object.c` obj_create: obj_create only Asserts the segment number. No caller passes an unchecked external segment number: internal callers use the segnum of an existing object, the multiplayer handlers check segnum against Highest_segment_index before creating (multi.c:1683), and level and demo objects are linked with obj_link, not created with obj_create. (source: [DXX-Rebirth 4e299e4f8](https://github.com/dxx-rebirth/dxx-rebirth/commit/4e299e4f836ca7930820f50f683664ca146d02e7))
- C0612 `main/object.c` dead_player_frame: hostages_on_board kept during the death sequence. Our pause screen shows only TXT_PAUSE and no other screen reads hostages_on_board during the death sequence; init_player_stats_new_ship and DoPlayerDead clear it before it is counted, so only Rebirth's own pause statistics needed this. (source: [DXX-Rebirth e7c86fd11](https://github.com/dxx-rebirth/dxx-rebirth/commit/e7c86fd11d4ba95e8f1bb13f6dbb3e81ce4ecf1d))
- C0626 `main/object.c` object_move_one: CT_SLEW object makes object_move_one call Error in RELEASE builds. The console's CT_SLEW from init_player_object and the level file is replaced by CT_FLYING before play (gameseq.c:928, 1568), unused player starts are removed or ghosted, so only a hand-made savegame reaches the default case, and Error() is a controlled exit. (source: [DXX-Rebirth 20ecff4e4](https://github.com/dxx-rebirth/dxx-rebirth/commit/20ecff4e4b7ae0426e284bc51fa0cb4b88a67b88))
- C0625 `main/object.c` object_move_one: Non-weapon object dying of old age tests Weapon_info[obj->id].damage_radius. The only non-weapons that reach lifeleft < 0 are debris and matcen lights (id 0) and dropped powerups (ids 1, 2, 10, 11), whose Weapon_info damage_radius is 0 in the 1.5 pig (non-zero only for ids 8, 15-18, 21, 22, 28); explosions are clamped to lifeleft 0 by do_explosion_sequence and loaded objects are immortal. (source: [DXX-Rebirth ef3d72cd7](https://github.com/dxx-rebirth/dxx-rebirth/commit/ef3d72cd7fff988fba17f6e138bf6b120ca8061f))
- C0634 `main/paging.c` paging_touch_weapon: paging_touch_weapon accepts weapon_type == N_weapon_types. The off-by-one is in the code, but no caller reaches it: the loop passes s < N_weapon_types, CONTROLCEN_WEAPON_NUM is 6, and robot weapon types in the 1.5 pig are at most 28 with N_weapon_types 30; robot data cannot come from levels in our tree. (source: [DXX-Rebirth 6a50a904a](https://github.com/dxx-rebirth/dxx-rebirth/commit/6a50a904a34239f7ef1a9a7cff01f35c958a643c))
- C0647 `main/physics.c` do_physics_sim_rot: Rotation angle per frame truncated to 16 bit fixang. An angle wrapping modulo 0x10000 is the same rotation (sin/cos are periodic), and with FrameTime <= 1/5 s and rotvel up to about 2 turns/s from phys_apply_rot the product stays below 0x8000 anyway. (source: [DXX-Rebirth 5ac56d8eb](https://github.com/dxx-rebirth/dxx-rebirth/commit/5ac56d8eb161194aa46058d3bf0ab32e4267fb35))
- C0643 `main/physics.c` do_physics_sim: Stale phys_seglist used after early return of a motionless player. object_move_one walks phys_seglist only if obj->segnum changed during this call, and only do_physics_sim past the n_phys_segs=0 reset can change it; the early return leaves segnum unchanged. (source: [DXX-Rebirth 03cca2b3d](https://github.com/dxx-rebirth/dxx-rebirth/commit/03cca2b3dce62ae29c1ab7509df5105423365b4a))
- C0641 `main/physics.c` do_physics_sim: Seglist merge reads hit_info.seglist[0] when it is empty or unset. At top level fvi_sub always returns n_segs>=1 (only nested calls set 0); hit_info is unset only after HIT_BAD_P0, which can occur only on the first pass (n_phys_segs==0, line 767 not evaluated) and then returns at line 834 without changing obj->segnum (last_pos equals pos there), so object_move_one never walks the copied garbage. (source: [DXX-Rebirth 9ec82b685](https://github.com/dxx-rebirth/dxx-rebirth/commit/9ec82b6856212720a85ee1f68b41ae77a2b54153))
- C0646 `main/physics.c` do_physics_sim: Small wall_part lets objects stick on walls. Rebirth's clamping of wall_part to at least one unit and the raised retry limit change the original sliding behaviour; no fault in our code. (source: DXX-Rebirth, current code)
- C0638 `main/physics.c` do_physics_sim: Velocity re-derived from movement for every object type. Original design; the finder names no concrete wrong result in our code and Rebirth's restriction to player/robot/debris is a behaviour change. (source: [DXX-Rebirth 134f6dc38](https://github.com/dxx-rebirth/dxx-rebirth/commit/134f6dc38873d568f0b8832059bc162d8bc9b4c7))
- C0640 `main/physics.c` do_physics_sim: BUMP_HACK only unsticks the player, not robots. Rebirth replaced BUMP_HACK by a new unsticking loop for players and robots; that is a redesign of the original behaviour, not a fault fix. (source: [DXX-Rebirth 6263db852](https://github.com/dxx-rebirth/dxx-rebirth/commit/6263db852153968b8c46022a87f309f61a8e35fc))
- C0636 `main/physics.c` do_physics_sim: BUMP_HACK also bumps the player after an object collision. Bumping whenever the player is held still while thrusting is the original design of BUMP_HACK; Rebirth's fate==HIT_WALL restriction (4902db888) was removed again by Rebirth itself in 3192ab5b5. (source: [DXX-Rebirth 4902db888](https://github.com/dxx-rebirth/dxx-rebirth/commit/4902db888420353981563ac5886c475e30ee4ae2))
- C0661 `main/playsave.c` read_player_file: Unchecked default difficulty from the pilot file. The value only reaches Difficulty_level through newmenu, which clamps the initial menu item (newmenu.c 1163-1164) and the slider value (810-811), and a new game starts only after the difficulty menu returns a valid choice. (source: DXX-Rebirth, current code)
- C0659 `main/playsave.c` find_hli_entry: Unterminated shortname from the pilot file read past its field by stricmp. stricmp stops at the first difference; the other string (Mission_list[].filename, char[9], or "DESTSAT") ends within 9 bytes, so the comparison never reads past shortname[8]. (source: DXX-Rebirth, current code)
- C0664 `main/polyobj.c` pof_read_int: POF readers do not bound reads by the real file size. read_model_file has no caller in our build (no bitmaps.tbl loader, STATION_ENABLED off), so POF files are never parsed; it matters only if bitmaps.tbl loading for shareware or 1.0 data is added. (source: [DXX-Rebirth bfb7ed7ef](https://github.com/dxx-rebirth/dxx-rebirth/commit/bfb7ed7efc390726553ab5e07bf5a18e7d103b93))
- C0666 `main/polyobj.c` read_model_file: POF larger than 32 KB overflows the stack buffer. read_model_file has no caller in our build (no bitmaps.tbl loader, STATION_ENABLED off), so POF files are never parsed; it matters only if bitmaps.tbl loading for shareware or 1.0 data is added. (read_model_guns has no caller either.) (source: [DXX-Rebirth 15e8ceeaa](https://github.com/dxx-rebirth/dxx-rebirth/commit/15e8ceeaa44f06d02c2c7e0ed7163ec000fbc8b7))
- C0669 `main/polyobj.c` read_model_file: POF submodel count unchecked. read_model_file has no caller in our build (no bitmaps.tbl loader, STATION_ENABLED off), so POF files are never parsed; it matters only if bitmaps.tbl loading for shareware or 1.0 data is added. (source: [DXX-Rebirth a398091b6](https://github.com/dxx-rebirth/dxx-rebirth/commit/a398091b61cae729b3269cb0a3bf81ef833fa713), [DXX-Rebirth e4a619ced](https://github.com/dxx-rebirth/dxx-rebirth/commit/e4a619ced88ff6afba7c5f66c63f8865b1c92780))
- C0668 `main/polyobj.c` read_model_file: POF submodel index of an SOBJ chunk unchecked. read_model_file has no caller in our build (no bitmaps.tbl loader, STATION_ENABLED off), so POF files are never parsed; it matters only if bitmaps.tbl loading for shareware or 1.0 data is added. (source: [DXX-Rebirth ab62cf73d](https://github.com/dxx-rebirth/dxx-rebirth/commit/ab62cf73dcc69f70e3c3fcca1ef9f4d6c6a6ce03))
- C0667 `main/polyobj.c` read_model_file: POF gun id and gun count index robot_info gun arrays unchecked. read_model_file has no caller in our build (no bitmaps.tbl loader, STATION_ENABLED off), so POF files are never parsed; it matters only if bitmaps.tbl loading for shareware or 1.0 data is added. Note for that work: Rebirth says the 1.0 boss02.pof has gun id 4 with n_guns 4, which would write past gun_points. (source: [DXX-Rebirth c64a584bf](https://github.com/dxx-rebirth/dxx-rebirth/commit/c64a584bfdc15246e128edfd0d8cdd479c96b737))
- C0665 `main/polyobj.c` read_model_file: POF frame count overflows anim_angs. read_model_file has no caller in our build (no bitmaps.tbl loader, STATION_ENABLED off), so POF files are never parsed; it matters only if bitmaps.tbl loading for shareware or 1.0 data is added. (source: [DXX-Rebirth 90fbebf8f](https://github.com/dxx-rebirth/dxx-rebirth/commit/90fbebf8fd2a7bae8ca305ed37b56460985a5997))
- C0671 `main/powerup.c` do_megawow_powerup: Mega-wow sets weapon flag bits of weapons that do not exist. The flags are only tested as 1<<weapon with weapon < 5, so bits 5-7 have no effect. (source: [DXX-Rebirth 58958e091](https://github.com/dxx-rebirth/dxx-rebirth/commit/58958e091b40f4fc975f24c7ef077064de3f50f2))
- C0672 `main/powerup.c` do_powerup: Powerups can be collected in the frame the player's shields drop below 0. Order of processing in the original; nothing is lost but a boost: collected weapons are dropped as eggs on death (collide.c drop_player_eggs) and keys stay with the player (init_player_stats_new_ship does not clear them). (source: DXX-Rebirth, current code, DXX-Redux, current code)
- C0694 `main/scores.c` scores_view: High score time column can touch the levels column. Column positions are the original layout; Rebirth's change is a layout choice of their own, and an overlap needs a game of 100 or more hours. (source: [DXX-Rebirth b31119879](https://github.com/dxx-rebirth/dxx-rebirth/commit/b31119879cffff2ab1434c8db386de272c233235))
- C0700 `main/songs.c` songs_init: 0x1A end-of-file byte in descent.sng stored as a song. In the stock 1.5 descent.sng the 0x1A is the last byte with no newline after it, and our cfgets returns NULL at end of file and drops that partial line, so Num_songs is 27. (source: [DXX-Rebirth b4ab453ce](https://github.com/dxx-rebirth/dxx-rebirth/commit/b4ab453ce1a2b455fdf857477aa5dcea94c61cdc))
- C0705 `main/songs.c` songs_play_song: songs_play_song plays unchecked empty entries of a short descent.sng. All callers pass constants 0-4 or a MAX_SONGS bounded menu index, Songs[] is static so missing entries are empty strings, not null, and digi_play_midi_song returns harmlessly when the empty name cannot be opened or read. (source: [DXX-Rebirth f0edc5447](https://github.com/dxx-rebirth/dxx-rebirth/commit/f0edc54479049bbf5d9b916b3731c7752ab74d7c), [DXX-Rebirth 74531d1f7](https://github.com/dxx-rebirth/dxx-rebirth/commit/74531d1f750d0bd7d982091fc21286f239e35618))
- C0703 `main/songs.c` songs_play_level_song: Short descent.sng: level music asks for empty song entries. With 5 or fewer entries there are no level songs; the empty name makes digi_play_midi_song fail to open a file and return without music, which is the right result, and n_level_songs is never 0 so there is no division by zero (H17 covers the rest). (source: [DXX-Rebirth ea5e30823](https://github.com/dxx-rebirth/dxx-rebirth/commit/ea5e30823c8dd7d0d9cb40e220d242d75678e42e), [DXX-Rebirth cb9afb9bd](https://github.com/dxx-rebirth/dxx-rebirth/commit/cb9afb9bdf943ad930fb10f307074c8db1abb711))
- C0726 `main/state.c` state_save_all_sub: Current canvas left pointing to the freed thumbnail canvas. grd_curcanv does dangle after gr_free_canvas, but every following path checked sets a canvas before dereferencing it: game_render_frame_mono sets its canvas, newmenu_do3 calls gr_set_current_canvas(NULL) before reading cv_font, titles.c restores save_canv, and the multi save path needs MULTI_SAVE, which is not defined. (source: DXX-Redux, current code)
- C0709 `main/state.c` state_restore_all_sub: Uninitialised tmp_object copied on a truncated Saturn-format savegame. A short fread leaves invalid object data in every path (no fread result is checked anywhere); zeroing tmp_object does not make the objects of a truncated file valid, so the memset repairs nothing. (source: [Chocolate Descent 1e653e5c2](https://github.com/InsanityBringer/ChocolateDescent/commit/1e653e5c2bc9e30ba780d2c5f67a6d3fc0acd789))
- C0714 `main/state.c` state_restore_all_sub: Fusion charge carried into a restored game. The restore calls StartNewLevelSub, which ends in StartLevel(0), and StartLevel sets Fusion_charge = 0 and Auto_fire_fusion_cannon_time = 0 (gameseq.c). (source: [DXX-Rebirth f62ed8020](https://github.com/dxx-rebirth/dxx-rebirth/commit/f62ed80205875778a49485e8dcd79e5bb09d6386))
- C0758 `main/titles.c` show_title_screen: Title picture leaked when its fade is aborted by a key. gr_palette_fade_in() and gr_palette_fade_out() in our 2d/palette.c always return 0, so the early returns never run (MAP.md P31 says the same). (source: [DXX-Rebirth 822f23c57](https://github.com/dxx-rebirth/dxx-rebirth/commit/822f23c5767bebb773a621e75439bbd627571b98))
- C0750 `main/titles.c` load_screen_text: Missing briefing file named in a mission stops the game with Error(). Intended original behaviour: Error() is a deliberate exit with a message for a mission that names a file it does not contain; skipping the briefing is a feature change, not a fault. (source: DXX-Redux, current code)
- C0771 `main/wall.c` wall_frame_process: Waiting door may lack the WALL_DOOR_OPENED flag in netgames. WALL_DOOR_WAITING is only set by do_door_open() after it has set WALL_DOOR_OPENED (i > n/2 comes before i >= n-1 for any clip of 2 or more frames), and a lost open packet leaves the door CLOSED, not WAITING; the D2 fallback has no counterpart cause in our code. (source: [DXX-Rebirth 387645f7c](https://github.com/dxx-rebirth/dxx-rebirth/commit/387645f7c861e9dad5d517bb5f0ac291c4b3a258))
- C0785 `main/weapon.c` auto_select_weapon: Already-selected sound repeated every frame when no primary weapon can fire. In our code auto_select_weapon(0) runs only after a shot was actually fired (laser.c:1103) or when a flare empties the energy (laser.c:873); with lasers selected and no energy the fire loop breaks before it, so the sound plays once on the shot that drains the energy, not every frame (an empty selected vulcan, Rebirth's case, is switched to lasers by the same loop). (source: [DXX-Rebirth 2e682e140](https://github.com/dxx-rebirth/dxx-rebirth/commit/2e682e140dab8bcab8573036ab949f60d8269e67))
- C0020 `texmap/ntmap.c` draw_tmap: draw_tmap clamps z of the shared 3D point in place. Only points closer than 256/65536 units are changed, every later user clamps the same way and the clip codes were already computed, so there is no visible effect. (source: [DXX-Rebirth 84fd2b027](https://github.com/dxx-rebirth/dxx-rebirth/commit/84fd2b027a9367e3b805b535d87079694fb930bd))
- C0817 `vecmat/vecmat.asm` vm_vec_delta_ang: vm_vec_delta_ang normalizes its input vectors in place. The only caller (physics.c auto-levelling) passes obj->orient.uvec and temp_matrix.uvec, both unit vectors of orientation matrices; normalizing them in place changes only rounding-sized length errors, not direction, so orthogonality and behaviour are unaffected (and it is the original DOS behaviour).
- C0818 `vecmat/vecmat.asm` vm_vec_delta_ang: vm_vec_delta_ang reports 90 degrees for a zero-length vector. In the only caller (physics.c:383) temp_matrix is always written by vm_vector_2_matrix (a zero or parallel desired_upvec falls back to the forward-vector-only path), so a zero uvec needs a zero obj->orient.fvec or uvec, i.e. an already broken object orientation, which no code path produces. (source: [DXX-Rebirth 5e4bd5c73](https://github.com/dxx-rebirth/dxx-rebirth/commit/5e4bd5c73f24a36654038cef8cfe242bf49e0b83))
- C0040 `vecmat/vecmat.asm` vm_extract_angles_vector: vm_extract_angles_vector leaves the angles unchanged for a zero vector. physics_turn_towards_vector returns on a null vector first, and get_angs_to_object writes into globals that keep their previous angles, so nothing uninitialised is used. (source: [DXX-Rebirth dac7f5e13](https://github.com/dxx-rebirth/dxx-rebirth/commit/dac7f5e13b838e68ee0405f9114479cb75761a5f))
- H20 `texmap/scanline.c`: Darkening a line reads and writes the same pointer in one statement. MAP.md H20 "Darkening a line reads and writes the same pointer in one statement" (Engine, original texmap/scanline.c:72, D1X texmap/scanline.c:92, confidence high): the original C routine does "*dest++ = table[... *dest]", where the order is undefined, so a compiler may darken using the next pixel. Harmless in the original because the assembly version was used. D1X fixed it in c_tmap_scanline_shaded but added the same mistake in its own C gr_linear_darken (2d/2dsline.c:135), which draws the darkened menu boxes. Not listed in BUGS.md. Our tree: texmap/scanline.c no longer exists (removed by commit "Remove files not used by the game build"); the game uses the assembly (texmap/tmapfade.asm), and gr_linear_darken is the original inline assembly (arch/x86/inline.asm), so the fault is not in our build.
- H21 `2d/font.c` find_kern_entry: Text code relies on char being unsigned. Covered by the build: the Makefile compiles with -funsigned-char, which is also what the original Watcom build used. The same option covers H02, H06 and H08. With it, 27 of the 36 casts on char values in the code do nothing; they stay, because gcc warns about char subscripts even with that option.
- W04 `main/gameseg.c` get_num_faces: get_num_faces returns nothing for a bad side type; Error() exits. BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/gameseg.c:290: get_num_faces returns nothing for a bad side type; not a bug, Error() exits.
- W11 `main/piggy.c` piggy_bitmap_page_in: org_i unset only if piggy_low_memory changes meanwhile; it does not. BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/piggy.c:918: org_i is unset only if piggy_low_memory changes meanwhile; it does not. Not a bug. The commit "Fix faults of the original which DOS hid" sets org_i = i outside the condition all the same.
- B12 `main/dumpmine.c`: Level dump error message printed a null pointer instead of the file name (editor only). BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Level dump error message printed a null pointer instead of the file name (editor only) (main/dumpmine.c:653): -, the level editor is gone". MAP.md B12 (Gameplay, original main/dumpmine.c:653, D1X main/dumpmine.c:665, confidence high, checked): If the text dump of a level cannot be opened, the message formats the null file handle as a string. Never reached in the normal game. The file no longer exists: it was removed with the level editor (commit "Remove the rest of the level editor").
- B25 `ui/menubar.c`: Level editor: Edit menu has more entries than its table (editor only). BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Level editor: Edit menu has more entries than its table (editor only) (ui/menubar.c:82): -, see B12". MAP.md B25 (Engine, original ui/menubar.c:82, D1X ui/menubar.c:85, confidence high, checked): med.mnu defines 32 entries for the Edit menu, but the table holds 30, so loading it writes into the next menu. Releasing Alt then crashed the editor. Found by Arne de Bruijn in February 1998; D1X raised the limit to 40. The file no longer exists (removed by commit "Remove files not used by the game build"); the level editor is gone.
- O01 `arch/x86/x86.c` write_entry: Texture mappers need LDT selectors; without them the game stops with an error. BUGS.md section 4 (our own port): arch/x86/x86.c: the texture mappers need LDT selectors (modify_ldt); on kernels without them the game stops with "Error allocating fade table selector!". Status "-": nothing to do. The message is raised in arch/sdl/video.c:247.
- G01 `main/laser.c` Laser_do_weapon_sequence: Homing weapons burn out twice as fast while tracking a target. Not in our code. The entry described a change D1X made in 1998: a constant extra loss of life for every tracking homing weapon, on top of the original loss in proportion to how hard the weapon turns. Our code is the Parallax original, which only has the loss by turn. D1X-Rebirth removed the D1X addition in 2010 to restore the original game.

## Notes for a big-endian or strict-alignment port, not bugs (14)

- P04 `2d/ibitblt.c` move_and_draw: Misaligned int writes in the cockpit copy code generator; fine on x86 and 68020+. The cockpit copy code generator (2d/ibitblt.c) writes x86 machine code into a buffer; its 32-bit operands land at odd addresses, which x86 allows for data writes. On every 68k an instruction must start at an even address, and on the 68000 data access must be even too, so for an m68k port the generator has to be replaced, not repaired. Parallax's Mac version (archives/d1srcmac.tar.gz, 2d/ibitblt.c) uses tables of hole start and length per scanline instead.
- C0044 `2d/font.c` gr_init_font, line 662: Font file magic compared as a little-endian multi-character constant. file_id is read as a native int and compared with 'NFSP'; on a big-endian CPU the bytes "PSFN" give a different int and every font is rejected with Error(). The m68k port must compare the 4 bytes (memcmp with "PSFN") and also swap datasize and the header fields (see MAP.md P44).
- C0062 `2d/pcx.c` pcx_read_bitmap, line 91: PCX header read and written as a raw little-endian structure. PCXHeader (packed, short Xmin..BytesPerLine) is read with one cfread and written with one fwrite in pcx_write_bitmap. On a big-endian CPU the sizes come out byte-swapped, so every title, briefing and backdrop picture fails or decodes with a wrong size, and screenshots get swapped headers. The m68k port must read and write the short fields as little-endian (as Redux's PCXHeader_read_n does).
- C0086 `iff/iff.c` get_sig, line 269: IFF chunk tags assembled through a host-order long. get_sig stores the bytes into s[3..0] and returns *(long *)s, which equals MAKE_SIG(...) only on a little-endian CPU; on m68k no FORM/BMHD/BODY/CMAP tag matches and no IFF loads. Use return MAKE_SIG(s[3],s[2],s[1],s[0]) (put_sig needs the mirror change, editor only). C0086's second point, the uninitialised bmheader, is the C0090 line.
- C0158 `main/automap.c` automap_find_edge, line 896: Big endian: automap never finds existing edges, then dies with "Edge list full!". Edges are stored as verts[0]=v0, verts[1]=v1 and compared through the union member vv against (v1<<16)+v0. On little endian vv equals that; on big endian vv is (v0<<16)+v1, so an existing edge only matches when v0 == v1. Every shared edge is added again, num_faces stays 1 (the curvature test and frontier marks fail), and the table fills; once Num_edges reaches Max_edges every add_one_unknown_edge() probe walks the full table and calls Error("Edge list full!"). Not covered by MAP.md P23, which is about long being 64 bits.
- C0353 `main/gamesave.c` load_game_data, line 854: Level loader reads little-endian raw data, every level fails on big-endian m68k. game_top_fileinfo, Walls, ActiveDoors, RobotCenters and ControlCenterTriggers are read with raw cfread, read_short/read_int/read_fix do no swapping, and gamemine.c reads vertices and segment fields the same way. On big endian the signature test against 0x6705 already fails, so load_game_data returns -1 for every level. N_save_pof_names gets the 2 bytes in the upper half of the int. MAP.md P44 covers byte order only for IFF tags and fonts, not the level loader.
- C0512 `main/multi.c` multi_do_create_powerup, line 1687: Powerup position read from the packet through an unaligned vms_vector cast. new_pos is copied from buf+7 through a vms_vector pointer, and the shorts before it are read the same way; fine on x86. A 68000 faults on the odd-address word/long access and a big-endian port must also convert the little-endian fields: read the bytes with memcpy and swap each fix.
- C0540 `main/multi.c` multi_send_*/multi_do_*, line 2079: Multiplayer messages use host byte order and raw structures. Every multiplayer message writes and reads shorts, ints, fixes, shortpos, vms_vector and netplayer_stats through casts in host byte order, mostly at odd offsets. On a big-endian m68k port the messages would not match x86 peers and a 68000 would fault on the unaligned accesses: each field needs byte-wise little-endian packing (GET_INTEL_SHORT/INT style helpers).
- C0525 `main/multi.c` multi_initiate_save_game, line 2768: Game id built from callsigns through an unaligned uint read. The first 4 callsign bytes of each player are read through a uint pointer; with packed structures the address need not be even, which faults on a 68000 (68020+ is fine). -fno-strict-aliasing makes the type pun harmless. Only the initiator computes the id and sends it, so byte order does not matter; a port should memcpy the 4 bytes.
- C0565 `main/newdemo.c` nd_read_object, line 1101: Demo bytes and shorts read into the low bytes of int fields. nd_read_short((short *)&obj->signature), nd_read_byte((ubyte *)&obj->lifeleft) and, in newdemo_read_demo_start/newdemo_goto_end, nd_read_byte((byte *)&N_players / &Primary_weapon / &Secondary_weapon) fill the first bytes of an int; on little endian that is the low part (signature and lifeleft were zeroed by the memset), on m68k it is the high part, giving signatures value<<16, huge lifeleft, N_players and weapon indices. A big-endian port must read into a local of the file's size, swap it, and assign. Side note from C0566 (not endian): signatures are ints but only 16 bits go into the demo, so after 65536 object creations in one level two live objects can share a demo signature and the interpolation code copies position and orientation between them for a frame (minor).
- C0587 `main/newdemo.c` nd_read_object, line 1157: Object lifeleft read as one byte into the low byte of a fix. On x86 this is correct: nd_read_object starts with memset(obj, 0, sizeof(object)), so the upper three bytes of lifeleft are zero and the byte lands in the low byte (the 'stale high bits' of the claim do not exist). On a big-endian CPU the byte lands in the most significant byte, so lifeleft becomes byte<<24<<12. A big-endian port has to read into a ubyte and assign: { ubyte b; nd_read_byte(&b); obj->lifeleft = (fix)b << 12; }.
- C0588 `main/newdemo.c` newdemo_read_demo_start, line 1985: int N_players filled through a byte pointer from the demo. On little-endian x86 the byte goes into the low byte and the upper bytes are zero because N_players never exceeds 8. On big-endian the byte goes into the most significant byte and N_players becomes count<<24. The same pattern is in newdemo_goto_end (line 2964). A big-endian port reads into a byte variable and assigns it to N_players (together with the range check of C0583).
- C0662 `main/playsave.c` read_player_file, line 389: Pilot files read and written as raw little-endian structures. save_info (ints, 'DPLR' id), hli and the saved_games block are read and written with fread/fwrite of whole packed structures. A big-endian port must read and write the int and short fields byte-swapped, or PC pilot files fail the SAVE_FILE_ID check and files written on m68k are unreadable on PC.
- C0693 `main/scores.c` scores_read, line 354: DESCENT.HI read and written as raw little-endian packed struct. scores_read/scores_write fread/fwrite all_scores (packed, 294 bytes) directly. A big-endian port has to swap score, kill_ratio, hostage_ratio and seconds of each stats_info after reading and before writing (or serialise field by field) to stay compatible with DOS DESCENT.HI files.

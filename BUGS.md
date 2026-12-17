# Bugs of Descent 1 (ud1/)

Every bug known in this tree, whatever its origin: the original Parallax source, the comparison with D1X, the comparison with DXX-Rebirth, DXX-Redux, DXX-Retro and Chocolate Descent, and our own reading. One entry per bug. "Source" names the project a repair or finding was taken from; a commit of ours that repairs such a bug names the same source in its message.
Everything that still needs a decision (repairs that change behaviour, findings that may not be reachable, things judged not to be bugs) is in REVIEW.md.

51 fixed, 284 open, 83 open and waiting for a decision.

## Index

| ID | Where | What | Source | Status |
|---|---|---|---|---|
| C0048 | `2d/font.c` gr_internal_string0 | Text ending in '&' runs past its terminator and draws leftover bytes | DXX-Rebirth | open |
| C0045 | `2d/font.c` gr_init_font | Damaged font file corrupts memory: header size and offsets used unchecked | DXX-Rebirth | open |
| A11 | `2d/linear.asm` gr_update_buffer_ | gr_update_buffer writes 4 bytes too far. Nothing calls it |  | open, see REVIEW.md |
| C0063 | `2d/pcx.c` pcx_read_bitmap | Picture buffer leaks when a truncated PCX fails to load | DXX-Rebirth | open, see REVIEW.md |
| C0060 | `2d/pcx.c` pcx_read_bitmap | Oversized or badly encoded PCX writes past the screen or bitmap buffer | DXX-Rebirth | open |
| C0064 | `2d/pcx.c` pcx_read_bitmap | PCX without 256 colour palette returns success with the palette unset | DXX-Rebirth | open |
| C0065 | `2d/rle.c` rle_expand_texture | After 2^31 texture expansions the RLE cache shrinks to one slot, merged textures break | DXX-Rebirth | open |
| C0066 | `2d/rle.c` rle_expand_texture_sub | Damaged RLE texture in the pig writes past the 64x64 cache bitmap | DXX-Rebirth | open |
| C0793 | `2d/scale.c` scale_bitmap | Scaled-up sprite showing only two texel columns at the screen edge is not drawn |  | open |
| C0794 | `2d/scalea.asm` rls_do_cc_setup_asm_ | Sprite wider than 321 texels scaled up in 640x480 patches code outside the scaler, crash |  | open |
| A09 | `3d/3d.inc` divcheck | Projection overflow test negates only the upper half of the product, so it is inexact |  | fixed |
| T01 | `3d/clipper.asm` clip_value | Clipping divides without an overflow check; faults only with out-of-range coordinates |  | open, see REVIEW.md |
| T04 | `3d/clipper.asm` clip_plane | A clipped polygon gets one vertex twice |  | open, see REVIEW.md |
| A07 | `3d/draw.asm` g3_draw_line | Line clipping can call itself without limit, crash |  | fixed |
| A04 | `3d/draw.asm` g3_draw_poly | Flat polygon that overflows after clipping: clips old lists again, frees points twice |  | fixed |
| A02 | `3d/draw.asm` g3_draw_poly | Flat polygon clipped away completely: walks 4 billion entries, crash |  | fixed |
| A03 | `3d/draw.asm` g3_draw_tmap | Textured polygon clipped away completely: reads before the list, can free a wrong point |  | fixed |
| C0001 | `3d/instance.asm` g3_start_instance_matrix | Polygon model nested deeper than 4 submodels overwrites instance_depth, crash | Chocolate Descent, DXX-Rebirth, DXX-Redux | open |
| C0007 | `3d/interp.asm` next/call_next | Unknown opcode in a damaged model jumps through data past opcode_table | DXX-Rebirth | open |
| C0009 | `3d/interp.asm` op_defpoints | Model point count or start index past 1000 overruns robot_points; count 0 loops 2^32 | Chocolate Descent | open |
| C0005 | `3d/interp.asm` op_flatpoly | Model polygon with more than 25 vertices overruns point_list; 0 vertices loops 2^32 times | DXX-Rebirth, Chocolate Descent | open |
| C0800 | `3d/interp.asm` op_flatpoly | Model polygon vertex number of 1000 or more reads and writes past robot_points | DXX-Rebirth | open |
| C0804 | `3d/interp.asm` op_tmappoly | Model texture number past the model's texture count draws a stale, NULL or wild bitmap | DXX-Rebirth | open |
| C0013 | `3d/interp.asm` op_tmappoly | Glow index other than 0 in a model reads light from past engine_glow_value | DXX-Rebirth | open |
| A10 | `3d/interp.asm` op_rodbm | Rod drawing: light value is whatever is left in ecx |  | fixed |
| C0802 | `3d/interp.asm` op_subcall | SUBCALL submodel number of 10 or more reads rotation angles from outside the object | DXX-Rebirth | open |
| C0004 | `3d/interp.asm` op_subcall | Damaged model in the pig: SORTNORM/SUBCALL offsets followed outside the model data | DXX-Rebirth | open |
| A01 | `3d/interp.asm` morph_tmappoly | Materialising robots: triangles use a memory address as light value, also written into the model |  | fixed |
| T05 | `3d/interp.asm` morph_tmappoly | Reads 8 bytes past the texture coordinates of a materialising robot's polygon |  | open, see REVIEW.md |
| A06 | `3d/points.asm` g3_project_point | Projection overflow clears the "temporary point" flag: points leak until the next frame |  | fixed |
| C0806 | `3d/rod.asm` g3_draw_bitmap | Blob centred just in front of the eye wraps its screen width: one frame of garbage |  | open |
| T02 | `3d/rod.asm` calc_rod_corners | Rod corner calculation divides without an overflow check |  | open, see REVIEW.md |
| G19 | `arch/dos/dos.c` dos_rand | Random numbers: own copy of the Watcom generator, same sequence as DOS | D1X bugfix | open, see REVIEW.md |
| O03 | `arch/sdl/digi.c` voice_set_gain | Sound volumes above 0x7fff are clamped; not compared with DOS |  | open, see REVIEW.md |
| C0067 | `arch/sdl/digi.c` digi_get_sound_loc | Sounds behind illusory walls are silent although the player can fly through | DXX-Redux, DXX-Rebirth | open, see REVIEW.md |
| O04 | `arch/sdl/midi.c` hmp_track | The 0.1 to 0.6 s lead-in before a song's loop point is skipped |  | open, see REVIEW.md |
| G27 | `arch/sdl/timer.c` timer_get_fixed_seconds | SDL clock counts whole milliseconds instead of the DOS timer chip ticks | D1X bugfix | open, see REVIEW.md |
| O02 | `arch/sdl/video.c` video_update | A screen drawn just before a long load (the "Loading" box) is not shown |  | open, see REVIEW.md |
| A12 | `arch/x86/inline.asm` gr_linear_movsd | Strip under 4 pixels wide to an unaligned address: the count goes negative, huge copy | D1X bugfix | fixed |
| C0018 | `arch/x86/inline.asm` gr_linear_rep_movsdm | Zero-width font character or empty picture makes the copy loops run 2^32 times | DXX-Rebirth | open |
| C0019 | `arch/x86/inline.asm` gr_rle_decode_asm | RLE row without end code in a damaged pig writes past the decode buffer | DXX-Rebirth | open |
| C0809 | `arch/x86/inline.asm` scale_row_asm_transparent | Zero-width briefing PCX in a mission makes the savegame thumbnail read 64 KB past the picture |  | open |
| C0808 | `arch/x86/inline.asm` gr_linear_darken | Menu background narrower than 6 pixels or missing SCORES.PCX darkens memory 2^32 times, crash | DXX-Rebirth | open |
| C0079 | `cfile/cfile.c` cfile_init_hogfile | Hog with a negative entry length or over 250 entries quits the game | DXX-Rebirth | open |
| C0077 | `cfile/cfile.c` cfgets | Last line of a text file without final newline is lost | DXX-Rebirth | open |
| C0084 | `cfile/cfile.c` cfread | Negative size from a damaged file passes cfread's end check and overflows the buffer | Chocolate Descent | open |
| G22 | `fix/fix.asm` fix_asin | C arcsine and arccosine return the wrong result for exactly -1.0 | D1X bugfix | open, see REVIEW.md |
| G20 | `fix/fix.asm` fix_atan2 | D1X assembly atan2 uses the wrong table for negative sines, up to 3 degrees off | D1X bugfix | open, see REVIEW.md |
| G21 | `fix/fix.asm` fix_atan2 | C atan2 uses floating point instead of the original integer square root and divide | D1X bugfix | open, see REVIEW.md |
| G23 | `fix/fix.asm` long_sqrt | C square roots are one unit smaller for values just below a perfect square | D1X bugfix | open, see REVIEW.md |
| C0088 | `iff/iff.c` get_word | IFF picture 255 or 511 pixels wide or high is misread: load error or heap overflow | DXX-Rebirth | open |
| W13 | `iff/iff.c` parse_body | Size unset for a picture that is neither PBM nor ILBM |  | fixed |
| C0093 | `iff/iff.c` parse_body | ILBM picture with a width not divisible by 8 overflows the bitmap buffer |  | open |
| C0085 | `iff/iff.c` parse_body | Damaged IFF picture reads past the file buffer and writes past the bitmap | DXX-Rebirth | open |
| C0091 | `iff/iff.c` iff_parse_ilbm_pbm | IFF with a CMAP chunk over 768 bytes overwrites the stack | DXX-Rebirth | open |
| C0090 | `iff/iff.c` iff_parse_bitmap | IFF picture without CMAP chunk gets random colours | Chocolate Descent | open |
| H22 | `iff/iff.c` iff_parse_bitmap | IFF reader passes an uninitialised width and height to the parser | D1X bugfix | fixed |
| C0123 | `main/ai.c` init_ai_object | Robots reusing an object slot inherit the previous robot's AI timers and joint goals | DXX-Rebirth | open |
| C0108 | `main/ai.c` ai_turn_towards_vector | Robot with turn_time 0 in a modified pig crashes with a division by zero | DXX-Rebirth | open |
| C0121 | `main/ai.c` do_silly_animation | Robot AI state out of range in a savegame reads past the animation tables | DXX-Rebirth | open |
| C0103 | `main/ai.c` ai_frame_animation | Robot joint animation speed depends on frame rate and direction | DXX-Rebirth | open |
| C0133 | `main/ai.c` move_around_player | Robot evasion direction changes faster at high frame rates | DXX-Rebirth | open |
| C0135 | `main/ai.c` move_around_player | Robots keep full shot evasion while the player is cloaked | DXX-Rebirth | open |
| C0101 | `main/ai.c` ai_door_is_openable | Exit path cheat reads Walls[-1] for every solid side the path search tests | DXX-Rebirth | open |
| C0130 | `main/ai.c` init_boss_segments | Boss area over 99 segments writes past the boss teleport/gate segment lists | DXX-Rebirth | open |
| C0128 | `main/ai.c` teleport_boss | Boss made by a robot maker or dropped by a robot teleports into a stale segment | DXX-Rebirth | open |
| C0126 | `main/ai.c` ai_do_actual_firing_stuff | Robot gun number from the level file unchecked: writes outside Ai_local_info goal states | DXX-Rebirth | open |
| C0097 | `main/ai.c` ai_do_actual_firing_stuff | Homing-missile robot out of sight fires from world origin instead of its gun | DXX-Rebirth, DXX-Redux | open, see REVIEW.md |
| C0109 | `main/ai.c` do_ai_frame | Robots wandering near the dead player never path through segment 1 | DXX-Rebirth | open |
| C0110 | `main/ai.c` do_ai_frame | Station robot on a reset path reads Point_segs[-2] | DXX-Rebirth, DXX-Retro | open |
| C0116 | `main/ai.c` do_ai_frame | Damaged savegame: brain robot door side indexes side vertex table out of bounds | DXX-Rebirth | open |
| C0106 | `main/ai.c` do_ai_frame | Damaged savegame AI states index the robot state table out of bounds | DXX-Rebirth | open |
| C0140 | `main/ai.c` process_awareness_events | Awareness events of the old level wake robots in the next level |  | open |
| C0141 | `main/ai.c` set_player_awareness_all | Dead robots read New_awareness[-1] every frame | DXX-Rebirth, DXX-Retro | open |
| C0105 | `main/ai.c` ai_restore_state | Boss loses its looping presence sound after loading a savegame until it teleports | DXX-Rebirth | open |
| C0151 | `main/aipath.c` create_path_points | Robot path search through a door on an unconnected side writes visited[-1/-2] | DXX-Rebirth | open |
| C0147 | `main/aipath.c` create_path_points | Path search reads seg_queue[-1] from the stack when nothing was queued | DXX-Rebirth, Chocolate Descent | open |
| C0143 | `main/aipath.c` ai_follow_path | Station robot reads Point_segs[-2] or [-1] after its path is reset | DXX-Rebirth | open |
| C0146 | `main/aipath.c` ai_path_set_orient_and_vel | Path-following robots turn their velocity faster at high frame rates | DXX-Rebirth | open |
| C0145 | `main/aipath.c` ai_path_garbage_collect | Matcen robot follows other robots' path points after morphing, can teleport | DXX-Rebirth | open |
| C0153 | `main/args.c` InitArgs | More than 100 command line arguments overwrite globals after Args[] | DXX-Rebirth, DXX-Redux | open |
| H11 | `main/automap.c` do_automap | Automap view turns too slowly at very high frame rates | D1X bugfix | fixed |
| C0155 | `main/automap.c` add_segment_edges | Automap reads sides[-1] and a wild Walls[] entry for a door not linked back | DXX-Rebirth | open |
| B06 | `main/bm.c` bm_init | No stars in the sky of the mine exit sequence | D1X bugfix | open, see REVIEW.md |
| C0163 | `main/bm.c` bm_read_all | Robot table indices from the pig are used unchecked | DXX-Rebirth | open, see REVIEW.md |
| C0161 | `main/bm.c` bm_read_all | Damaged pig with too many polygon models overflows Polygon_models[85] | Chocolate Descent | open |
| C0162 | `main/bm.c` bm_read_all | Reactor gun count from the pig not limited to the 4 gun arrays | DXX-Rebirth | open |
| H01 | `main/bmread.c` bm_init_use_tbl | Null pointers used while reading bitmaps.tbl (blank lines, unlit weapon models) | D1X bugfix | fixed |
| H02 | `main/bmread.c` | Average texture colour read pixels as signed characters | D1X bugfix | left as is, see REVIEW.md |
| C0168 | `main/cntrlcen.c` init_controlcen_for_level | Level without reactor and boss writes shields into Objects[-1] | Chocolate Descent | open |
| C0207 | `main/collide.c` scrape_object_on_wall | Lava scrape push and kicks applied per call, stronger at higher frame rates | DXX-Rebirth | open, see REVIEW.md |
| C0186 | `main/collide.c` check_effect_blowup | Level side texture number of 800 or more indexes TmapInfo and Textures out of bounds | DXX-Rebirth | open |
| C0185 | `main/collide.c` check_effect_blowup | Damaged descent.pig: texture effect number indexes Effects[] out of bounds | DXX-Rebirth | open |
| C0193 | `main/collide.c` collide_robot_and_controlcen | Robots fly through the reactor | DXX-Rebirth | open, see REVIEW.md |
| P02 | `main/collide.c` apply_damage_to_controlcen | SHAREWARE does not compile: netgame_info has no control_invul_time |  | open, see REVIEW.md |
| C0202 | `main/collide.c` collide_weapon_and_controlcen | Fusion damages the reactor once per frame while passing through it | DXX-Rebirth, DXX-Redux | open, see REVIEW.md |
| C0199 | `main/collide.c` collide_robot_and_weapon | Fusion bolt through two robots at once hits both again in every frame | DXX-Rebirth | open, see REVIEW.md |
| G04 | `main/collide.c` drop_player_eggs | Multiplayer: a dead player's vulcan ammunition is spread over the cannon and ammo packs | D1X bugfix | open, see REVIEW.md |
| C0188 | `main/collide.c` collide_object_with_wall | Level with a moving reactor or clutter object ends the game with an error | DXX-Rebirth | open, see REVIEW.md |
| C0210 | `main/config.c` ReadConfigFile | descent.cfg line without value or made only of '=' crashes the game at start | DXX-Rebirth | open |
| C0212 | `main/config.c` ReadConfigFile | Out of range detail values in descent.cfg index the detail tables out of bounds | DXX-Rebirth | open |
| C0213 | `main/config.c` ReadConfigFile | CRLF descent.cfg from the DOS game: last pilot and mission are not preselected | DXX-Rebirth | open |
| C0214 | `main/config.c` ReadConfigFile | Option -volume, -text, -piggy or -socket given last on the command line crashes | DXX-Rebirth | open |
| G17 | `main/controls.c` read_flying_controls | Player can turn the view while dead; weapon and thrust input is ignored | D1X bugfix | open, see REVIEW.md |
| C0216 | `main/controls.c` read_flying_controls | Idle ship wiggle grows with the frame rate and shrinks on slow machines | DXX-Rebirth, DXX-Redux | open, see REVIEW.md |
| C0221 | `main/credits.c` credits_show | Missing stars.pcx: credits return with three fonts leaked and the credits palette active | DXX-Rebirth | open |
| C0218 | `main/credits.c` credits_show | Empty decoded line in credits.txb makes the decode loop overwrite the stack | DXX-Rebirth | open |
| C0222 | `main/credits.c` credits_show | A '%' in a credits line is used as printf format: garbage text or crash | DXX-Rebirth | open |
| C0223 | `main/effects.c` do_special_effects | Effect clip with frame time 0 in the pig freezes the game in an endless loop | DXX-Rebirth | open |
| C0238 | `main/endlevel.c` start_endlevel_sequence | Demo recorded leaving a level in rear view keeps rear view on in the next level | DXX-Rebirth | open |
| C0239 | `main/endlevel.c` start_endlevel_sequence | Exit tunnel walk reads Segments[-2] or hangs in levels with a short or odd tunnel | DXX-Rebirth | open |
| W15 | `main/endlevel.c` do_endlevel_flythrough | entry_side unset on the first segment of the exit flythrough |  | fixed |
| C0225 | `main/endlevel.c` do_endlevel_flythrough | Every exit flythrough reads Segments[-2] and wild vertices in the exit segment | DXX-Rebirth, Chocolate Descent | open |
| C0232 | `main/endlevel.c` load_endlevel_data | Empty decoded line in a level .txb makes the decode loop overwrite the stack | DXX-Rebirth | open |
| C0234 | `main/endlevel.c` load_endlevel_data | Missing terrain or planet bitmap of a custom mission ends the game instead of skipping exit | DXX-Rebirth | open |
| C0236 | `main/endlevel.c` load_endlevel_data | Incomplete .END/.TXB file still enables the exit sequence with null bitmaps | Chocolate Descent | open |
| W09 | `main/endlevel.c` load_endlevel_data | exit_side unset when the level has no exit side |  | fixed |
| C0258 | `main/fireball.c` object_create_explosion_sub | Exploding wall reads Objects[-1] to decide whether robots are damaged | DXX-Rebirth | open |
| W01 | `main/fireball.c` object_create_explosion_sub | Explosion spin force: y and z of the player's own blasts halved once too often |  | fixed |
| S01 | `main/fireball.c` door_is_openable_by_player | Reads Walls[-1] when a side has no wall |  | fixed |
| C0262 | `main/fireball.c` pick_connected_segment | Net drop path search follows an openable wall without a child segment | DXX-Rebirth | open |
| C0244 | `main/fireball.c` choose_drop_segment | Net powerup drop reads Segments[-1].special when no segment is found | DXX-Rebirth, DXX-Redux | open |
| C0261 | `main/fireball.c` object_nearby_aux | Robot dropping a weapon at the exit walks the object list of Segments[-2] |  | open |
| W02 | `main/fireball.c` object_create_egg | object_create_egg returns an unset object number when nothing is contained |  | fixed |
| C0255 | `main/fireball.c` object_create_egg | Level object with a bad contained id indexes Powerup_info/Robot_info out of range | DXX-Rebirth | open |
| C0251 | `main/fireball.c` object_create_egg | Robots dropped by robots get the collision radius of robot 1 | DXX-Rebirth | open |
| C0256 | `main/fireball.c` object_create_egg | Robots dropped by robots are not counted, so matcens exceed their robot limit | DXX-Rebirth | open |
| C0257 | `main/fireball.c` object_create_egg | Robot egg in multiplayer writes past Net_create_objnums |  | open |
| C0254 | `main/fireball.c` object_create_egg | Robots dropped by robots start with the AI state of the slot's previous object | DXX-Rebirth | open |
| C0249 | `main/fireball.c` init_exploding_walls | Wall explosion from the last level continues on a side of the next level | DXX-Rebirth | open |
| C0269 | `main/fuelcen.c` fuelcen_create | Level with more than 50 special segments or 20 matcens overflows Station/RobotCenters | DXX-Rebirth, DXX-Redux | open |
| C0278 | `main/fuelcen.c` trigger_matcen | Matcen trigger aimed at a non-matcen segment writes a random Station entry | DXX-Rebirth | open |
| C0266 | `main/fuelcen.c` create_morph_robot | Failed matcen robot creation still counts a robot | DXX-Rebirth | open |
| C0275 | `main/fuelcen.c` robotmaker_proc | Per-matcen limit of Difficulty+3 living robots never applies | Chocolate Descent | open |
| C0265 | `main/fuelcen.c` controlcen_proc | Ship rocks harder after reactor destruction at higher frame rates | DXX-Rebirth | open, see REVIEW.md |
| B04 | `main/fuelcen.c` fuelcen_give_fuel | Energy centre started its sound, and sent a network packet, on every frame | D1X bugfix | open, see REVIEW.md |
| C0267 | `main/fuelcen.c` disable_matcens | Respawn disables the wrong stations; later matcens keep producing | DXX-Rebirth | open |
| C0281 | `main/fvi.c` check_point_to_face | Wall collision misses or invents hits on faces larger than about 180 units | DXX-Rebirth | open |
| C0291 | `main/fvi.c` special_check_line_to_face | Uninitialised edge_t/move_t decide wall hits when moving parallel to a face edge | DXX-Rebirth | open |
| C0284 | `main/fvi.c` check_vector_to_sphere_1 | Shots and ships hit an object one frame early, at the start of their move | DXX-Redux | open |
| C0288 | `main/fvi.c` fvi_sub | Triggers skipped when the player crosses two segments and hits something in one frame | DXX-Rebirth | open |
| B22 | `main/game.c` ReadControls | Shift+F1 to F4 and Shift+F8 show stereo headset messages in a normal game | D1X bugfix | fixed |
| C0819 | `main/game.c` ReadControls | Typing a cheat code reads one entry past cheat_enable_keys |  | open |
| C0306 | `main/game.c` init_game | Wall explosion of the previous level continues in the loaded level, writes before Segments | DXX-Rebirth | open |
| W10 | `main/game.c` toggle_cockpit | new_mode unset for an unknown cockpit mode |  | fixed |
| G13 | `main/game.c` calc_frame_time | Frame rate limited to 80 by default | D1X bugfix | open, see REVIEW.md |
| H07 | `main/game.c` calc_frame_time | Game runs too fast above 150 frames per second | D1X bugfix | fixed |
| G12 | `main/game.c` calc_frame_time | Upper limit of 1/5 second per frame removed | D1X bugfix | open, see REVIEW.md |
| W03 | `main/game.c` game_draw_hud_stuff | "CRUISE 0%" is drawn also when not cruising |  | fixed |
| B21 | `main/game.c` save_screen_shot | Screenshots overwrite those taken in an earlier session | D1X bugfix | open, see REVIEW.md |
| C0298 | `main/game.c` do_invulnerable_stuff | Demo playback ends invulnerability 15 s early with an extra 'off' sound | DXX-Redux | open, see REVIEW.md |
| C0297 | `main/game.c` check_rear_view | Demo rear view switched off at once after the viewer once held the rear-view key | DXX-Rebirth | open |
| G14 | `main/game.c` ReadControls | Camera can be rotated while the player is dead | D1X bugfix | open, see REVIEW.md |
| B20 | `main/game.c` ReadControls | Typing a multiplayer message while dead ends the death sequence at once | D1X bugfix | open, see REVIEW.md |
| C0314 | `main/game.c` ReadControls | Demo fast forward and rewind speed scales with the frame rate | DXX-Rebirth | open, see REVIEW.md |
| C0311 | `main/game.c` ReadControls | Typing 10 characters into the level warp cheat writes past the stack buffer | DXX-Rebirth | open |
| C0310 | `main/game.c` ReadControls | After the turbo cheat the next key is compared with a byte past new_cheats | DXX-Rebirth | open |
| M01 | `main/game.c` GameLoop | The game clock overflows after 9.1 hours of play | descent-source mailing list, 1998 | open |
| C0299 | `main/game.c` GameLoop | After a demo the fusion cannon charges silently and never overcharges for a long time | DXX-Rebirth | open |
| G16 | `main/game.c` GameLoop | Other players hear a fusion cannon being overcharged | D1X bugfix | open, see REVIEW.md |
| C0301 | `main/game.c` GameLoop | Fusion charging shakes the ship harder at higher frame rates | DXX-Rebirth | open, see REVIEW.md |
| C0307 | `main/game.c` mark_player_path_to_segment | Exit path cheat does nothing on the first secret level | DXX-Rebirth | open |
| C0315 | `main/gamemine.c` load_mine_data_compiled_new | Level with more than 900 segments or 3600 vertices overwrites memory | DXX-Redux, Chocolate Descent | open |
| C0319 | `main/gamemine.c` load_mine_data_compiled_new | Bad child or vertex numbers in a level file read outside Segments[] and Vertices[] | DXX-Rebirth | open |
| C0320 | `main/gamemine.c` load_mine_data_compiled_new | Texture number above 799 in a level file reads past Textures[], crash when drawn | DXX-Rebirth | open |
| C0362 | `main/gamesave.c` read_object | Level robots keep the previous slot's matcen_creator; boss-gated mark removes energy drops | DXX-Rebirth | open |
| C0369 | `main/gamesave.c` read_object | Invalid object type from the level is kept; collision table read out of range | DXX-Rebirth | open |
| C0365 | `main/gamesave.c` read_object | Contained object id from the level unchecked: destroyed robot drops from out-of-range tables | DXX-Rebirth | open |
| C0363 | `main/gamesave.c` read_object | Robot gun number from level or savegame unchecked: writes past Ai_local_info gun states | DXX-Rebirth | open |
| C0360 | `main/gamesave.c` read_object | Object model, texture override, vclip and wall clip numbers from the level used unchecked | DXX-Rebirth | open |
| C0329 | `main/gamesave.c` load_game_data | Long or unterminated level name in the level file overruns Current_level_name | DXX-Rebirth | open |
| C0325 | `main/gamesave.c` load_game_data | POF name count from the level file overruns Save_pof_names | Chocolate Descent, DXX-Redux, DXX-Rebirth | open |
| C0357 | `main/gamesave.c` load_game_data | Level pof name count and model numbers unchecked: global overrun and out-of-range name read | DXX-Rebirth | open |
| C0324 | `main/gamesave.c` load_game_data | Level with too many objects, walls, doors, triggers or matcens overruns the global arrays | Chocolate Descent, DXX-Redux | open |
| C0783 | `main/gamesave.c` load_game_data | Level with more than 175 walls overwrites memory behind Walls[] while loading | DXX-Rebirth, DXX-Redux | open |
| C0346 | `main/gamesave.c` load_game_data | Record sizes from the level file are used as read lengths into Walls, ActiveDoors, RobotCenters | DXX-Rebirth | open |
| C0354 | `main/gamesave.c` load_game_data | Level trigger links unchecked: bad segment, side or link count corrupts memory when triggered | DXX-Rebirth | open |
| C0335 | `main/gamesave.c` load_game_data | Reactor and wall trigger link counts and segment/side values are not checked | DXX-Rebirth | open |
| C0355 | `main/gamesave.c` load_game_data | Reactor trigger links unchecked: destroying the reactor toggles walls outside the arrays | DXX-Rebirth | open |
| P01 | `main/gamesave.c` load_game_data | Stray ';' after two for loops: reactor triggers of non-42-byte records read wrongly |  | fixed |
| C0347 | `main/gamesave.c` load_game_data | Object with negative segment number in a level writes Segments[-1] | DXX-Rebirth | open |
| C0364 | `main/gamesave.c` load_game_data | Object with negative segment in a level is linked into Segments[negative] | DXX-Rebirth | open |
| C0351 | `main/gamesave.c` load_game_data | Muzzle flash fired before a level change lights spots of the new level | DXX-Rebirth | open |
| C0359 | `main/gamesave.c` load_game_data | Wall explosion still running at level change continues on the new level, corrupts segments | DXX-Rebirth | open |
| C0333 | `main/gamesave.c` load_game_data | Door wall without a back wall or child segment makes door code write out of bounds | DXX-Rebirth | open |
| C0334 | `main/gamesave.c` load_game_data | Bad wall trigger number, or one-shot trigger with plain back wall, indexes Triggers out of bounds | DXX-Rebirth | open |
| C0378 | `main/gameseg.c` trace_segs | trace_segs can recurse without end and overflow the stack; the DOS guard is stubbed out | Chocolate Descent, DXX-Rebirth | open |
| C0373 | `main/gameseg.c` set_segment_depths | Automap reads Automap_visited[-2] at the exit side; other layouts write out of bounds | DXX-Rebirth | open |
| C0374 | `main/gameseg.c` set_segment_depths | Segments over 255 steps away vanish from the automap and lose their visited flag | DXX-Rebirth | open |
| C0383 | `main/gameseq.c` gameseq_init_network_players | Level with more than 8 player starts writes past Player_init and Players | DXX-Rebirth | open |
| C0385 | `main/gameseq.c` init_player_stats_level | After a demo has played, fusion gives no warm-up sound and no overcharge damage for a long time | DXX-Rebirth | open |
| C0394 | `main/gameseq.c` set_sound_sources | Overlay texture number from the level file indexes TmapInfo out of bounds | DXX-Rebirth | open |
| W14 | `main/gameseq.c` | strncpy leaves a text unterminated when it fills the buffer |  | fixed |
| C0396 | `main/gameseq.c` DoPlayerDead | Anarchy player dying in the mine on the last level enters the high score list | DXX-Rebirth | open |
| C0691 | `main/gameseq.c` DoPlayerDead | Anarchy game ending after death in the mine enters the high score table | DXX-Rebirth | open |
| C0397 | `main/gameseq.c` StartNewLevelSub | Wall explosion still running when the level changes continues on the new level | DXX-Redux | open |
| C0392 | `main/gameseq.c` InitPlayerPosition | Deathmatch respawn divides by zero on a level without player starts | DXX-Rebirth | open |
| C0395 | `main/gameseq.c` StartLevel | Multiplayer respawn deletes all shots and explosions and disables matcens locally | DXX-Rebirth | open |
| C0408 | `main/gauges.c` play_homing_warning | Homing warning beeps twice in demo playback | DXX-Redux | open |
| C0406 | `main/gauges.c` play_homing_warning | Homing missile warning beep stays silent after loading a game | DXX-Rebirth | open |
| C0405 | `main/gauges.c` hud_show_weapons | Bad primary weapon number from a savegame prints an uninitialised string | DXX-Rebirth | open |
| C0404 | `main/gauges.c` hud_show_lives | Demo playback shows the lives left from the last game played | DXX-Rebirth | open |
| C0398 | `main/gauges.c` add_points_to_score | Lives counter wraps from 255 to 0 | DXX-Redux | open |
| C0403 | `main/gauges.c` hud_show_kill_list | Unterminated callsign from a damaged demo overflows the kill list name buffer | DXX-Rebirth | open |
| C0400 | `main/gauges.c` draw_gauges | Cloak 'about to end' redraw test is not wrap safe | DXX-Rebirth | listed as BUGS.md section 3, row main/game.c, Game |
| C0412 | `main/hud.c` HUD_render_message_frame | HUD message text containing '%' is re-used as printf format: garbage or crash | DXX-Rebirth | open |
| C0414 | `main/hud.c` HUD_init_message | Repeated HUD message deletes the oldest of three shown messages | DXX-Rebirth | open |
| P03 | `main/iglasses.c` initHistory | Pointer to history[-1] in the i-glasses head tracking filter |  | fixed |
| W06 | `main/iglasses.c` iglasses_init_tracking | Reads Iport->status while Iport is null |  | fixed |
| W05 | `main/inferno.c` check_dos_version | DOS version text printed with "%d.d" instead of "%d.%d" |  | fixed |
| C0417 | `main/inferno.c` main | '-socket' as last command line argument crashes at start-up | DXX-Rebirth | open |
| H19 | `main/kconfig.c` kconfig_sub | Score table and controls screens draw a background one pixel too large | D1X bugfix | left as is, see REVIEW.md |
| C0426 | `main/kconfig.c` kc_drawitem | Controls screen reads past label tables for bad pilot file bindings, may crash | DXX-Rebirth | open |
| G18 | `main/kconfig.c` controls_read_all | Joystick is read 20 times a second on Linux instead of 10 | D1X bugfix | open, see REVIEW.md |
| C0425 | `main/kconfig.c` controls_read_all | After 9.1 h uptime joystick input is applied although keyboard or mouse is selected | DXX-Rebirth | open |
| C0418 | `main/kconfig.c` controls_read_all | Mouse turning gets slower the higher the frame rate | DXX-Rebirth | open |
| C0424 | `main/kconfig.c` controls_read_all | Keyboard turn and pitch ramp takes 8 frames, so its duration depends on fps | DXX-Rebirth | open |
| C0421 | `main/kconfig.c` controls_read_all | Damaged pilot file control bindings index mouse and axis arrays out of range | DXX-Rebirth | open |
| C0423 | `main/kconfig.c` controls_read_all | Cruise control speed ramps per frame: much faster at high frame rate | DXX-Rebirth | open |
| H04 | `main/kmatrix.c` kmatrix_view | Score table between levels can close at once because of an unset variable | D1X bugfix | fixed |
| G02 | `main/laser.c` Laser_create_new | Multiplayer: overcharged fusion does up to double damage for D1X players | D1X bugfix | open, see REVIEW.md |
| C0442 | `main/laser.c` Laser_create_new | Game hangs when a smart blob reuses the dead boss's object slot | Chocolate Descent, DXX-Rebirth | open |
| C0449 | `main/laser.c` Laser_create_new | Robot homing missiles target object 0 and search for its type | DXX-Rebirth | open |
| C0451 | `main/laser.c` Laser_create_new | Weapon flash_vclip above 69 in descent.pig indexes past Vclip | DXX-Rebirth | open |
| B01 | `main/laser.c` Laser_create_new | Shots could start on the far side of a closed door | D1X bugfix | open, see REVIEW.md |
| G03 | `main/laser.c` Laser_create_new | Proximity bombs are dropped 3 units further back | D1X bugfix | open, see REVIEW.md |
| C0462 | `main/laser.c` object_is_trackable | Homing tracking in multiplayer: coop drops every lock, remote cloak and ghosts ignored | DXX-Rebirth | open |
| C0467 | `main/laser.c` track_track_goal | Re-search of a missile follows the current occupant of reused parent and goal slots | DXX-Rebirth | open |
| C0458 | `main/laser.c` Laser_do_weapon_sequence | A homing target found by the re-search is forgotten after one frame | DXX-Rebirth | open, see REVIEW.md |
| B05 | `main/laser.c` Laser_do_weapon_sequence | Homing missiles turn faster at higher frame rates (D1X's fix has no effect) | D1X bugfix | open, see REVIEW.md |
| B10 | `main/laser.c` do_laser_firing_player | Dying while charging the fusion cannon fired a shot after respawn | D1X bugfix | open, see REVIEW.md |
| C0431 | `main/laser.c` do_laser_firing_player | After the GameTime wrap the first held trigger press does not fire | DXX-Rebirth | listed as BUGS.md section 3: main/game.c, GameTime |
| B02 | `main/laser.c` do_laser_firing_player | Holding fire without energy gave a burst of shots on entering an energy centre | D1X bugfix | open, see REVIEW.md |
| C0434 | `main/laser.c` do_laser_firing_player | Several primary shots in one frame charge energy for 1+2+...+N shots | DXX-Rebirth | open |
| C0429 | `main/laser.c` create_smart_children | Smart missile children are aimed at cloaked players | DXX-Rebirth | open |
| C0437 | `main/laser.c` do_missile_firing | Proximity bomb counter for net powerup drops carries over between games | DXX-Redux | open, see REVIEW.md |
| C0472 | `main/lighting.c` apply_light | Dim dynamic lights flicker between single and double brightness every frame | DXX-Rebirth | open, see REVIEW.md |
| C0461 | `main/lighting.c` cast_muzzle_flash_light | Stale robot muzzle flash lights up the next level after a load | DXX-Rebirth | open |
| C0468 | `main/lighting.c` cast_muzzle_flash_light | Muzzle flash lights up again, up to 2.5x brighter, after a pause or long frame |  | open |
| C0470 | `main/lighting.c` set_dynamic_light | Fireball object with a bad id reads light values past the Vclip table | DXX-Rebirth | open |
| C0469 | `main/lighting.c` compute_object_light | Object light ramps from a stale value after viewer change or slot reuse | DXX-Rebirth | open, see REVIEW.md |
| C0477 | `main/menu.c` set_custom_detail_vars | Out-of-range detail values in descent.cfg index the detail tables out of bounds |  | open |
| C0474 | `main/menu.c` do_new_game_menu | Typing 10 digits for start level or level warp writes past a stack buffer | Chocolate Descent | open |
| C0605 | `main/menu.c` do_new_game_menu | Typing 10 digits for start level or level warp cheat writes past a stack buffer | DXX-Rebirth | open |
| C0478 | `main/mission.c` mfgets | DOS line ends of mission files stay in mission name and hog file name | DXX-Rebirth, Chocolate Descent | open |
| C0499 | `main/mission.c` mfgets | Mission file line starting with a NUL byte reads one byte before the buffer |  | open |
| C0481 | `main/mission.c` get_value | Mission file line without '=' crashes the mission list | Chocolate Descent, DXX-Rebirth | open |
| C0479 | `main/mission.c` build_mission_list | Failed in-game restore switches the running custom mission to the built-in one | DXX-Rebirth | open |
| C0497 | `main/mission.c` load_mission | hog line without '=' or with a long name overruns stack and AltHogFilename | DXX-Rebirth | open |
| C0485 | `main/mission.c` load_mission | Mission with more than 30 levels or 5 secret levels overwrites global arrays | Chocolate Descent, DXX-Rebirth | open |
| C0496 | `main/mission.c` load_mission | Two num_levels or num_secrets blocks push the level count past the name arrays | DXX-Rebirth | open |
| H06 | `main/modem.c` com_send_ptr | Serial link framing depends on 'char' being unsigned | D1X bugfix | left as is, see REVIEW.md |
| C0500 | `main/morph.c` find_morph_data | Demo playback draws a stale extra copy of a materialising robot | DXX-Rebirth | open |
| C0501 | `main/morph.c` draw_morph_object | Level object with render type RT_MORPH crashes the renderer | DXX-Rebirth | open |
| C0506 | `main/multi.c` map_objnum_local_to_remote | Remote object number from a packet writes outside remote_to_local |  | open |
| C0545 | `main/multi.c` multi_sort_kill_list | Demo with more than 8 players makes the kill list sort write past sorted_kills | DXX-Rebirth | open |
| G09 | `main/multi.c` multi_do_frame | Game no longer returns to the menu after a lost opponent or consistency error | D1X bugfix | open, see REVIEW.md |
| B16 | `main/multi.c` multi_leave_game | Shift-ESC (quit to DOS) only returns to the main menu in a multiplayer game | D1X bugfix | open, see REVIEW.md |
| G11 | `main/multi.c` multi_menu_poll | Menus stay open in multiplayer after your ship has exploded | D1X bugfix | open, see REVIEW.md |
| W17 | `main/multi.c` multi_message_feedback | Loops over the players to search the two team names, reads past team_name |  | fixed |
| W18 | `main/multi.c` multi_message_feedback | Player names copied into the 200 byte feedback_result without a bound |  | fixed |
| C0528 | `main/multi.c` multi_message_feedback | Message feedback line with '%' in a name is used as printf format | DXX-Rebirth | open |
| C0543 | `main/multi.c` multi_send_macro | Taunt macro without terminator from the pilot file overflows Network_message | DXX-Rebirth | open |
| C0530 | `main/multi.c` multi_message_input_sub | Splitting an over-long chat line copies between overlapping parts with strcpy | DXX-Rebirth | open |
| C0515 | `main/multi.c` multi_do_fire | Remote homing missiles chase the object with the sender's local number | DXX-Rebirth | open, see REVIEW.md |
| C0518 | `main/multi.c` multi_do_message | Received chat text without terminator is read past its 35 byte field |  | open |
| C0520 | `main/multi.c` multi_do_position | Position message: segment number used unchecked, also accepted in network games | DXX-Rebirth | open |
| C0521 | `main/multi.c` multi_do_reappear | Reappear packet: object number and object type not checked | DXX-Rebirth | open |
| C0510 | `main/multi.c` multi_do_controlcen_destroy | Reactor-destroyed packet: unchecked object number and negative player index | DXX-Rebirth | open |
| C0523 | `main/multi.c` multi_do_remobj | Remove-object packet with owner -1 indexes Objects[] with any number | DXX-Rebirth | open |
| C0516 | `main/multi.c` multi_do_cloak | Player number byte of many messages used unchecked as Players[] index | DXX-Rebirth | open |
| C0511 | `main/multi.c` multi_do_controlcen_fire | Reactor-fire packet: gun number and parent object used unchecked | DXX-Rebirth | open |
| C0513 | `main/multi.c` multi_do_create_powerup | Create-powerup packet: powerup type used unchecked as table index | DXX-Rebirth | open |
| C0517 | `main/multi.c` multi_do_hostage_door_status | Hostage door packet accepts wall number equal to Num_walls | DXX-Rebirth | open |
| C0524 | `main/multi.c` multi_do_save_game | Save-game packet description not terminated before it is printed | DXX-Rebirth | open |
| C0541 | `main/multi.c` multi_send_destroy_controlcen | Reactor kill by player 0 shows the generic message instead of his name | DXX-Redux | open |
| C0537 | `main/multi.c` multi_prep_level | Level with more than 8 player starts makes multi_prep_level write past Players[] | DXX-Rebirth | open |
| C0536 | `main/multi.c` multi_prep_level | Powerups changed into shield orbs keep the old type's size | DXX-Rebirth | open |
| C0558 | `main/multibot.c` multi_send_robot_position | Forced robot position never marks the packet urgent (bitwise & instead of &&) |  | open |
| C0553 | `main/multibot.c` multi_do_robot_position | Robot position packet with bad segment number corrupts segment links | DXX-Rebirth | open |
| C0552 | `main/multibot.c` multi_do_robot_fire | Robot fire packet with negative gun number reads gun tables out of bounds | DXX-Rebirth | open |
| C0554 | `main/multibot.c` multi_explode_robot_sub | Robots nobody controls drop none of their contained powerups when killed | DXX-Rebirth | open |
| C0551 | `main/multibot.c` multi_do_robot_explode | Multiplayer robot games: master's matcens stop for the level after about 15 robots | DXX-Rebirth, DXX-Redux | open |
| C0548 | `main/multibot.c` multi_do_create_robot | Create-robot packet: robot type and object number unchecked, Robot_info out of bounds | DXX-Rebirth | open |
| C0547 | `main/multibot.c` multi_do_boss_actions | Boss teleport index check off by one: boss can teleport to a stale segment | DXX-Rebirth | open |
| C0546 | `main/multibot.c` multi_do_boss_actions | Boss gate/teleport packet: robot type and player number used unchecked, out of bounds | DXX-Rebirth | open |
| C0550 | `main/multibot.c` multi_do_create_robot_powerups | Robot powerup packet: unchecked type/id/segment/count, game exit or out of bounds writes | DXX-Rebirth | open |
| C0557 | `main/multibot.c` multi_robot_request_change | Robot owned by us without a control slot gets hands-off slot 5: writes past 3-entry arrays | DXX-Rebirth | open |
| B18 | `main/network.c` can_join_netgame | Rejoining a full open game is refused even though the slot is your own | D1X bugfix | open, see REVIEW.md |
| C0559 | `main/network.c` network_send_game_list_request | Game list request and quit-joining packets send 3 uninitialised stack bytes | DXX-Rebirth | open |
| H05 | `main/network.c` network_send_endlevel_sub | Uninitialised stack bytes are sent in end-of-level and refusal packets | D1X bugfix | fixed |
| B15 | `main/network.c` network_read_endlevel_packet | Ship of a player who left stays frozen if his quit message is lost | D1X bugfix | open, see REVIEW.md |
| G10 | `main/network.c` network_get_game_params | Host may start robot or co-op games on missions marked 'anarchy only' | D1X bugfix | open, see REVIEW.md |
| B14 | `main/network.c` network_send_sync | Levels with too few multiplayer start points put ships in wrong or stale places | D1X bugfix | open, see REVIEW.md |
| H03 | `main/network.c` network_start_game | Game still forming announces player limit 255, or the limit of the previous game | D1X bugfix | left as is, see REVIEW.md |
| B13 | `main/network.c` network_wait_for_requests | Host crashes when he cancels the wait for other players before the first level | D1X bugfix | open, see REVIEW.md |
| B17 | `main/network.c` network_leave_game | A game that has ended stays in other people's join list | D1X bugfix | open, see REVIEW.md |
| G07 | `main/network.c` network_do_frame | A silent player is removed after 10 seconds instead of 5 | D1X bugfix | open, see REVIEW.md |
| G08 | `main/network.c` network_read_pdata_packet | Safety net for invisible ships removed | D1X bugfix | open, see REVIEW.md |
| C0575 | `main/newdemo.c` newdemo_get_percent_done | Demo playback percentage wrong for demo files above about 43 MB | DXX-Rebirth | open |
| C0564 | `main/newdemo.c` my_extract_shortpos | Damaged demo: segment and side numbers index Segments/Walls without any check | DXX-Rebirth | open |
| C0602 | `main/newdemo.c` newdemo_write | Write error while recording a demo recurses until the stack overflows | DXX-Rebirth | open |
| C0572 | `main/newdemo.c` nd_read_string | Demo string length unchecked: HUD message or name overflows a stack buffer | DXX-Rebirth | open |
| C0569 | `main/newdemo.c` nd_read_shortpos | Demo objects without recorded matrix get their orientation from stack garbage | DXX-Rebirth | listed as BUGS.md section 3, 'Found while comparin |
| D01 | `main/newdemo.c` nd_read_shortpos | Demo playback draws the rod of a materialising robot with random orientation |  | open, see REVIEW.md |
| C0567 | `main/newdemo.c` nd_read_object | Damaged demo: object id and model number index game tables unchecked | DXX-Rebirth | open |
| C0597 | `main/newdemo.c` newdemo_record_start_demo | Demo recorded mid-level shows already opened or blasted walls as intact | DXX-Rebirth | open |
| B19 | `main/newdemo.c` newdemo_record_start_frame | Recording a demo until the disk is nearly full throws the player out | D1X bugfix | open, see REVIEW.md |
| C0583 | `main/newdemo.c` newdemo_read_demo_start | Multiplayer demo with bad player count or player number writes outside Players[] | DXX-Rebirth | open |
| C0596 | `main/newdemo.c` newdemo_read_demo_start | Weapon numbers from a demo index ammo arrays and weapon tables unchecked | DXX-Rebirth | open |
| C0580 | `main/newdemo.c` newdemo_pop_ctrlcen_triggers | Reactor trigger on a side without wall or child corrupts memory in demo playback | DXX-Rebirth | open |
| C0624 | `main/newdemo.c` newdemo_read_frame_information | Damaged demo with two viewer records in a frame makes a segment list loop forever | DXX-Redux | open |
| C0586 | `main/newdemo.c` newdemo_read_frame_information | Demo HUD message text overflows a 60 byte stack buffer and is used as printf format | DXX-Rebirth | open |
| C0585 | `main/newdemo.c` newdemo_read_frame_information | Demo HUD messages shown a frame early and re-posted on every interpolated frame | DXX-Rebirth | open |
| B11 | `main/newdemo.c` newdemo_read_frame_information | Rewinding a demo could show the player cloaked, invulnerable and with all keys | D1X bugfix | open, see REVIEW.md |
| C0591 | `main/newdemo.c` newdemo_read_frame_information | Homing warning in demo playback always beeps at the fastest rate | DXX-Redux | open |
| C0595 | `main/newdemo.c` newdemo_read_frame_information | Demo stays in letterbox view after jumping to the start while dead | DXX-Rebirth | open |
| C0576 | `main/newdemo.c` newdemo_goto_end | Go-to-end on a truncated demo uses unset locals and ignores read errors | DXX-Rebirth | open |
| C0577 | `main/newdemo.c` newdemo_goto_end | After go-to-end in a network demo cloaked opponents are drawn uncloaked | DXX-Rebirth | open |
| C0578 | `main/newdemo.c` newdemo_playback_one_frame | Demo playback style chosen from a wrapped fix multiply after 0.42 s | DXX-Rebirth | open |
| C0599 | `main/newdemo.c` newdemo_start_recording | Starting demo recording in an unwritable directory crashes | DXX-Rebirth | open |
| C0584 | `main/newdemo.c` newdemo_start_playback | Demo plays in rear view when the game was quit or the last demo ended in rear view | DXX-Rebirth | open |
| C0601 | `main/newdemo.c` newdemo_start_playback | Demo that fails in its first two frames longjmps to a dead or unset jump buffer | DXX-Rebirth | open |
| S02 | `main/newmenu.c` draw_item | Slider text: sprintf from and into the same buffer, 4 times |  | fixed |
| C0608 | `main/newmenu.c` nm_messagebox | Message box text formatted into a 300 byte stack buffer without a bound | DXX-Rebirth | listed as MAP.md D11 |
| W08 | `main/nocomlib.c` HMSendString | HMSendString returns nothing, modem.c uses the result |  | fixed |
| C0820 | `main/object.c` draw_object_blob | A 0x0 bitmap in the pig makes drawing an object blob divide by zero |  | open |
| C0613 | `main/object.c` draw_polygon_object | Texture override number from a level, demo or savegame indexes Textures[] unchecked | DXX-Rebirth | open |
| C0616 | `main/object.c` draw_polygon_object | alt_textures from a savegame indexes multi_player_textures out of bounds | DXX-Rebirth | open, see REVIEW.md |
| C0615 | `main/object.c` draw_polygon_object | Weapon object id from a demo or savegame indexes Weapon_info and a model unchecked | DXX-Rebirth | open |
| C0610 | `main/object.c` create_small_fireball_on_object | Small explosions on the dying boss make no sound | DXX-Rebirth | open |
| C0618 | `main/object.c` free_object_slots | Object table near full: fewer debris, fireballs and shots freed than needed | DXX-Rebirth | open |
| G06 | `main/object.c` object_move_all | Destroyed objects still move for one frame while the player is dead | D1X bugfix | open, see REVIEW.md |
| C0633 | `main/paging.c` paging_touch_side | Level texture number above 799 read past Textures[] already while paging | DXX-Rebirth | open |
| W12 | `main/physics.c` do_physics_align_object | best_side unset with broken level data |  | fixed |
| W19 | `main/piggy.c` piggy_register_sound | strncpy leaves the name of a sound unterminated when it fills 12 bytes |  | fixed |
| C0654 | `main/piggy.c` piggy_init | Missing DESCENT.PIG is not reported; the game runs on empty tables and crashes later | DXX-Rebirth | open |
| C0653 | `main/piggy.c` piggy_init | Bitmap and sound counts from DESCENT.PIG overflow the bitmap and sound tables | DXX-Rebirth | open |
| C0658 | `main/piggy.c` piggy_is_needed | AltSounds values 250 to 254 read past Sounds[] with -lowmem | DXX-Rebirth | open |
| C0652 | `main/piggy.c` piggy_bitmap_page_in | With -lowmem a bad GameBitmapXlat entry in the pig writes outside GameBitmaps | DXX-Rebirth | open |
| C0650 | `main/piggy.c` piggy_bitmap_page_in | Bad RLE size in DESCENT.PIG hangs the loader or overruns the bitmap cache | DXX-Rebirth | open |
| H12 | `main/playsave.c` read_player_file | Pilot file opened with a name padded by spaces | D1X bugfix | fixed |
| C0660 | `main/playsave.c` read_player_file | Highest-level count in a pilot file overflows highest_levels[] | DXX-Rebirth | open |
| H18 | `main/playsave.c` read_player_file | Builds without network support skip the wrong length in pilot files | D1X bugfix | fixed |
| C0663 | `main/polyobj.c` draw_polygon_model | Level object with a negative or too large model number crashes the renderer | DXX-Rebirth | open |
| C0674 | `main/powerup.c` do_powerup_frame | Powerup with a bad vclip from the level file hangs the game or reads past its frames | DXX-Rebirth | open |
| B09 | `main/powerup.c` pick_up_vulcan_ammo | First vulcan ammo pickup blocked firing for a second without changing weapon | D1X bugfix | open, see REVIEW.md |
| B07 | `main/powerup.c` do_powerup | Multiplayer: a second vulcan cannon was used up as ammunition | D1X bugfix | open, see REVIEW.md |
| C0683 | `main/render.c` render_face | Level side with texture number past the table draws with out of range Textures index | DXX-Rebirth | open |
| D02 | `main/render.c` rotate_list | Reads a short at an odd address: faults on a 68000, fine on 68020+ |  | open, see REVIEW.md |
| C0688 | `main/render.c` rotate_list | After 32767 rendered frames the vertex rotation cache never hits again | DXX-Rebirth | open |
| H09 | `main/render.c` build_object_lists | Object sorting uses an inconsistent compare function | D1X bugfix | fixed |
| H08 | `main/render.c` render_mine | Segments are drawn more than once if char is signed | D1X bugfix | left as is, see REVIEW.md |
| C0690 | `main/robot.c` calc_gun_point | Gun position walk trusts submodel numbers from the pig: overrun or endless loop | DXX-Rebirth | open |
| C0692 | `main/scores.c` scores_read | High score file without string terminators is printed past the end of Scores | DXX-Rebirth | open |
| C0695 | `main/songs.c` songs_init | descent.sng with more than 27 entries writes past Songs[] | Chocolate Descent, DXX-Rebirth | open |
| H16 | `main/songs.c` songs_init | Unlimited string reads when parsing the song list | D1X bugfix | fixed |
| H17 | `main/songs.c` songs_play_level_song | Level music assumes the song list always holds 22 level songs | D1X bugfix | fixed |
| C0707 | `main/state.c` state_get_save_file | Savegame description without terminator overruns the stack when that slot is saved over | DXX-Rebirth | open |
| C0120 | `main/state.c` state_save_all_sub | Loading a game saved with the lunacy cheat on turns the difficulty into Insane |  | open |
| C0722 | `main/state.c` state_restore_all_sub | Mission name from a savegame read without terminator | DXX-Rebirth | open |
| C0712 | `main/state.c` state_restore_all_sub | Level number from a savegame indexes the level name tables out of bounds | DXX-Rebirth | open |
| C0715 | `main/state.c` state_restore_all_sub | Difficulty and selected weapons from a savegame index tables out of bounds | DXX-Rebirth | open |
| C0710 | `main/state.c` state_restore_all_sub | Object count from a savegame is not checked, overflows Objects[350] | Chocolate Descent | open |
| C0708 | `main/state.c` state_restore_all_sub | Damaged savegame object fields index AI, model and vclip tables out of bounds | DXX-Rebirth | open |
| C0719 | `main/state.c` state_restore_all_sub | Savegame object segments, wall count and wall records are used unchecked | Chocolate Descent | open |
| C0711 | `main/state.c` state_restore_all_sub | Door and trigger counts from a savegame overflow ActiveDoors and Triggers | Chocolate Descent | open |
| C0718 | `main/state.c` state_restore_all_sub | Matcen and fuel centre counts from a savegame overflow their arrays | DXX-Rebirth | open |
| C0713 | `main/state.c` state_restore_all_sub | Restoring a game keeps Lunacy on, later sets the old game's difficulty | DXX-Rebirth | open |
| C0732 | `main/switch.c` do_link | Trigger links with bad segment or side numbers index out of bounds | DXX-Rebirth | open |
| C0730 | `main/switch.c` check_trigger_sub | Energy drain trigger makes player energy negative | DXX-Rebirth | open |
| C0728 | `main/switch.c` check_trigger | One-shot trigger clears a bit in memory before Triggers[] in custom levels | DXX-Rebirth | open |
| C0737 | `main/terrain.c` load_terrain | Terrain height map larger than 64 overflows save_row[] | DXX-Rebirth | open |
| C0736 | `main/terrain.c` load_terrain | Non-square terrain height map wider than tall corrupts the heap | DXX-Rebirth | open |
| H10 | `main/terrain.c` get_pnt | Exit sequence terrain lighting reads past the end of the height map | D1X bugfix | fixed |
| C0735 | `main/terrain.c` get_avg_light | Terrain vertex light averages two wrong triangles |  | open |
| C0733 | `main/terrain.c` build_light_table | Exit sequence terrain edges drawn with random brightness | DXX-Rebirth | open |
| H15 | `main/text.c` load_text | Text file buffer has no terminator and can be overrun by one byte | D1X bugfix | fixed |
| S03 | `main/text.c` load_text | Overlapping strcpy when expanding escape sequences |  | fixed |
| W16 | `main/titles.c` show_bitmap_frame | bitmap_canv unset for an unknown Animating_bitmap_type |  | fixed |
| C0757 | `main/titles.c` show_spinning_robot_frame | Briefing $R robot number of 30 or more reads past Robot_info | DXX-Rebirth | open |
| H14 | `main/titles.c` load_briefing_screen | Missing briefing picture calls printf with a null format string | D1X bugfix | fixed |
| C0742 | `main/titles.c` get_message_num | Briefing parser loops skip to newline without an end test and run off the text | DXX-Rebirth | open |
| C0759 | `main/titles.c` title_save_game | Each Alt-F2 save from a briefing leaks a full-screen canvas |  | open |
| C0743 | `main/titles.c` get_message_name | Long $N/$O/$B name in a briefing overflows the 32 byte name buffers | DXX-Rebirth | open |
| C0752 | `main/titles.c` show_briefing_message | Briefing $C colour outside 1..2 reads past the two-entry colour tables | DXX-Rebirth, Chocolate Descent | listed as MAP.md F81 |
| C0754 | `main/titles.c` show_briefing_message | Briefing $B picture that cannot be loaded is drawn from a NULL bitmap | DXX-Rebirth | open |
| C0741 | `main/titles.c` get_briefing_message | Briefing without the requested $S screen is read past the end of its heap block | DXX-Rebirth | open |
| H13 | `main/titles.c` load_screen_text | Briefing file name without an extension writes through a null pointer | D1X bugfix | fixed |
| C0760 | `main/vclip.c` draw_weapon_vclip | Weapon vclip with play_time 0 in damaged data hangs the renderer | DXX-Rebirth | open |
| C0764 | `main/wall.c` check_transparency | Level side texture number of 800 or more read out of Textures[] | DXX-Rebirth | open |
| C0248 | `main/wall.c` wall_damage | Shooting a one-sided blastable wall writes Walls[-1] or through Segments[-1] | DXX-Rebirth | open |
| C0763 | `main/wall.c` wall_damage | Blastable wall without a wall on its back side writes Walls[-1] | DXX-Rebirth | open |
| C0774 | `main/wall.c` wall_open_door | Door without a wall on its back side writes Walls[-1] when opened and closed | DXX-Rebirth | open |
| C0772 | `main/wall.c` wall_illusion_off | Trigger switching a one-sided illusion wall writes Walls[-1].flags | DXX-Rebirth | open |
| C0780 | `main/wall.c` wall_toggle | Trigger or demo with a bad segment/side number toggles memory outside the level | DXX-Rebirth | open |
| C0762 | `main/wall.c` remove_obsolete_stuck_objects | Flare stuck in door wall 0 stays hanging in the doorway after it opens | DXX-Rebirth | open |
| C0767 | `main/wall.c` kill_stuck_objects | Opening door can cut short an unrelated shot that reused a dead flare's slot | DXX-Rebirth | open |
| B08 | `main/weapon.c` player_has_weapon | Fusion cannon without energy stayed selected instead of switching weapon | D1X bugfix | open, see REVIEW.md |
| B03 | `main/weapon.c` select_weapon | Fusion cannon kept its charge when switching to another weapon | D1X bugfix | open, see REVIEW.md |
| C0791 | `main/weapon.c` select_weapon | Other players hear the primary selection sound when someone changes missiles | DXX-Rebirth | open |
| G05 | `main/weapon.c` auto_select_weapon | Automatic weapon choice follows a priority list and prefers the vulcan when out of energy | D1X bugfix | open, see REVIEW.md |
| G15 | `main/weapon.c` auto_select_weapon | Different weapon is chosen when the current one runs out | D1X bugfix | open, see REVIEW.md |
| C0787 | `main/weapon.c` pick_up_secondary | Taking one missile from a 4-pack shows "1 ...Missiles" with the bigger flash | DXX-Rebirth | open |
| W07 | `mem/mem.c` mem_malloc | Memory statistic reads before the allocated block, so it is garbage |  | fixed |
| C0021 | `texmap/ntmap.c` draw_tmap | Model polygon of 21-25 vertices clipped at screen edges overruns Tmap1 and stack arrays | Chocolate Descent | open |
| A14 | `texmap/tmap_lin.asm` asm_tmap_scanline_lin | Textures drawn without light: the same 320 pixel span limit as A13 |  | fixed |
| C0028 | `texmap/tmap_lin.asm` asm_tmap_scanline_lin | Unlit linear texture spans starting at x = -1 are one pixel too wide | Chocolate Descent | open |
| C0031 | `texmap/tmap_lin.asm` asm_tmap_scanline_lin | Unlit transparent textures drawn linearly lose the rightmost pixel of each span | DXX-Rebirth, Chocolate Descent | open |
| C0812 | `texmap/tmap_ll.asm` asm_tmap_scanline_lin_lighted_ | Linear lit spans lose one light step per pixel when the light slope is an exact negative multiple of 256 | DXX-Rebirth | open |
| C0813 | `texmap/tmap_ll.asm` asm_tmap_scanline_lin_lighted_ | Lit transparent textures drawn linearly: light gradient stalls on every transparent pixel | DXX-Rebirth, Chocolate Descent | open |
| C0815 | `texmap/tmap_per.asm` asm_tmap_scanline_per_ | Lit transparent textures in perspective: light gradient stalls on every transparent pixel | Chocolate Descent | open |
| C0032 | `texmap/tmap_per.asm` DoEndPixels_nolight | Unlit perspective textures get garbage pixels at span ends when extrapolated z goes negative | Chocolate Descent | open |
| A13 | `texmap/tmapfade.asm` asm_tmap_scanline_shaded | Cloaked object span wider than 320 pixels (640 modes): DOS darkens only the first 320 |  | fixed |
| C0033 | `texmap/tmapfade.asm` asm_tmap_scanline_shaded | Cloaked object darkening skips the bottom row of the view window | DXX-Rebirth | open |
| C0029 | `texmap/tmapflat.c` tmap_scanline_flat | Flat and cloaked polygon spans starting at x = -1 are one pixel too wide | DXX-Rebirth | open |
| C0041 | `vecmat/vecmat.asm` vm_vec_avg | Average of two coordinates beyond 16384 units wraps; boss teleport test uses wrong spot | DXX-Rebirth | open |
| G26 | `vecmat/vecmat.asm` vm_vec_avg | C vector average rounds towards zero, original rounds down | D1X bugfix | open, see REVIEW.md |
| T03 | `vecmat/vecmat.asm` vm_vec_scale2 | vm_vec_scale2 divides without an overflow check |  | open, see REVIEW.md |
| A05 | `vecmat/vecmat.asm` vm_vec_scale2 | vm_vec_scale2 with divisor 0 returns to a garbage address | D1X bugfix | fixed |
| G25 | `vecmat/vecmat.asm` vm_vec_dotprod | C dot product wraps on overflow where the original clamps | D1X bugfix | open, see REVIEW.md |
| A08 | `vecmat/vecmat.asm` check_vec | vm_vec_perp and vm_vec_normal never return for a difference of 0x80000000 |  | fixed |
| G24 | `vecmat/vecmat.asm` check_vec | C cross-product helper shrinks tiny vectors instead of enlarging them | D1X bugfix | open, see REVIEW.md |

## Open

### C0048. Text ending in '&' runs past its terminator and draws leftover bytes

`2d/font.c` gr_internal_string0, line 264 · wrong drawing · normal play, 1.5 data · source: DXX-Rebirth, current code

All four string routines (gr_internal_string0, gr_internal_string0m, gr_internal_string_clipped, gr_internal_string_clipped_m) skip '&' and then use the next byte without testing it. If '&' is the last character, text_ptr lands on the NUL, get_char_width reads one byte past it, the NUL is drawn as a space, text_ptr++ steps past the terminator and while(*text_ptr) draws whatever follows until the next zero. The savegame description box (state.c, NM_TYPE_INPUT_MENU, no allowed-character filter, Shift-7 gives '&') writes only one NUL after the typed text, so typing a shorter description ending in '&' over an old one draws the rest of the old text (desc[i] is 36 bytes, read 20 from the file, the rest is stack). gr_string sized the string with gr_get_string_size, which stops at the NUL, so it picks the unclipped routine and the extra characters can run past the right edge into the next screen rows. '&' followed by '\n' also swallows the line break.

Ours:
```c
underline = 0;
if (*text_ptr == '&' )
{
	if ((r==FBASELINE+2) || (r==FBASELINE+3))
		underline = 1;
	text_ptr++;
}

get_char_width(text_ptr[0],text_ptr[1],&width,&spacing);
```

Proposed repair:
```c
underline = 0;
if (*text_ptr == '&' )
{
	if ((r==FBASELINE+2) || (r==FBASELINE+3))
		underline = 1;
	text_ptr++;
	if ((*text_ptr == 0) || (*text_ptr == '\n'))
		continue;	// the loop test ends the string or handles the newline
}
(same change at the '&' test in the other three routines)
```

### C0045. Damaged font file corrupts memory: header size and offsets used unchecked

`2d/font.c` gr_init_font, line 665 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 74290b515](https://github.com/dxx-rebirth/dxx-rebirth/commit/74290b5150cfb65ed905b9ae42cb1719274c38dd), [DXX-Rebirth 7dc9860a1](https://github.com/dxx-rebirth/dxx-rebirth/commit/7dc9860a139c56c882e709577fe322955bd17503), [DXX-Rebirth ab8f421dd](https://github.com/dxx-rebirth/dxx-rebirth/commit/ab8f421dd65226f5ff55ce2debaf5596cf0d6b71)

gr_init_font mallocs datasize bytes as read from the file and reads that many, without checking that datasize covers the grs_font header or that cfread got them all. ft_widths, ft_data and ft_kerndata are file offsets added to the block without a range check, and the per-character pointers advance by the (signed short) widths, so bad widths run before or past the block; find_kern_entry later scans for a 255 terminator that may be missing. cfopen takes a loose file in the game directory first and an active mission hog before descent.hog, and credits.c reloads font1-1/font2-2/font2-3 at every credits run, so a damaged or crafted font file reaches this. A datasize below the header size already reads ft_maxchar/ft_flags past the malloc block.

Ours:
```c
cfread(&datasize,sizeof(datasize),1,fontfile);
...
font = (grs_font *) malloc(datasize);

cfread(font,1,datasize,fontfile);

nchars = font->ft_maxchar-font->ft_minchar+1;
...
font->ft_widths = (short *) (((int) font->ft_widths) + ((ubyte *) font));
font->ft_data = ((int) font->ft_data) + ((ubyte *) font);
```

Proposed repair:
```c
if ((datasize < sizeof(grs_font)) || ((font = malloc(datasize)) == NULL) ||
    (cfread(font,1,datasize,fontfile) != datasize))
	Error( "Font file %s is damaged", fontname );
nchars = font->ft_maxchar-font->ft_minchar+1;
if ((nchars <= 0) || ((font->ft_flags & FT_PROPORTIONAL) &&
    (((int)font->ft_widths < 0) || ((int)font->ft_widths + nchars*2 > datasize) ||
     ((int)font->ft_data < 0) || ((int)font->ft_data >= datasize))))
	Error( "Font file %s is damaged", fontname );
/* and in the loop: if (ptr > (ubyte *)font + datasize) Error(...); */
```

### C0060. Oversized or badly encoded PCX writes past the screen or bitmap buffer

`2d/pcx.c` pcx_read_bitmap, line 134 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 3a0cca001](https://github.com/dxx-rebirth/dxx-rebirth/commit/3a0cca001f572a733a2264f171a9d144748cbb18)

The image size comes from the header and is never compared with a bitmap the caller passes with bm_data set: load_briefing_screen (titles.c), inferno.c title/exit screens, gameseq.c and kmatrix.c STARS.PCX decode straight into the current 320x200 canvas, so a briefing picture of e.g. 640x480 writes rows far past the canvas. cfopen searches the mission's alternate hog before descent.hog, so a custom mission hog that carries its own brief*.pcx or stars.pcx in another size reaches it. RLE runs are not clipped at the row end either (count up to 63), so a run that crosses the end of the last row writes up to 62 bytes past a buffer that was malloc'd as exactly xsize*ysize.

Ours:
```c
xsize = header.Xmax - header.Xmin + 1;
ysize = header.Ymax - header.Ymin + 1;
...
	pixdata = &bmp->bm_data[bmp->bm_rowsize*row];
...
		count =  data & 0x3F;
...
		memset( pixdata, data, count );
		pixdata += count;
		col += count;
```

Proposed repair:
```c
ysize = header.Ymax - header.Ymin + 1;
if ( (xsize < 1) || (ysize < 1) ||
     (bmp->bm_data && ((xsize > bmp->bm_w) || (ysize > bmp->bm_h))) )	{
	cfclose( PCXfile );
	return PCX_ERROR_WRONG_VERSION;
}
...
		count =  data & 0x3F;
		if ( count > xsize - col ) count = xsize - col;
```

### C0064. PCX without 256 colour palette returns success with the palette unset

`2d/pcx.c` pcx_read_bitmap, line 170 · wrong drawing · third-party levels or missions · source: [DXX-Rebirth 311487471](https://github.com/dxx-rebirth/dxx-rebirth/commit/3114874713fb8f9fa8ca1ae966a7a5825950437a)

After the image data the function reads one byte; if it is not 12 it skips the palette and still returns PCX_ERROR_NONE. state.c (savegame thumbnail, both save paths) passes a local ubyte pcx_palette[768] and then calls gr_remap_bitmap_good with it, so the thumbnail is remapped from uninitialised stack bytes; titles.c keeps the previous New_pal. A briefing picture without the extended palette in a custom mission hog triggers it; the result is wrong colours only.

Ours:
```c
if (cfread( &data, 1, 1, PCXfile )==1)	{
	if ( data == 12 )	{
		if (cfread(palette,768, 1, PCXfile)!=1)	{
...
	}
} else {
	cfclose( PCXfile );	
	return PCX_ERROR_NO_PALETTE;
```

Proposed repair:
```c
if ( (cfread( &data, 1, 1, PCXfile )!=1) || (data != 12) )	{
	cfclose( PCXfile );
	return PCX_ERROR_NO_PALETTE;
}
if (cfread(palette,768, 1, PCXfile)!=1)	{ ... }
```

### C0065. After 2^31 texture expansions the RLE cache shrinks to one slot, merged textures break

`2d/rle.c` rle_expand_texture, line 469 · wrong drawing · long session · source: [DXX-Rebirth 75062a8d9](https://github.com/dxx-rebirth/dxx-rebirth/commit/75062a8d96776312454ab15aa8cee949db1836a9)

rle_counter is a signed int that is never reset (not per level, game or flush); it counts every call from ntmap.c, texmerge.c, collide.c and fvi.c. With -fwrapv it wraps to INT_MIN; the wrap test then clears the cache and sets every last_used to 0, but the counter stays negative. The first miss stores INT_MIN+k in one slot; from then on that slot always has the lowest last_used, so every miss reuses it and the cache has one slot for the next 2^31 calls. texmerge_get_cached_bitmap expands top and then bottom: both misses land in the same 64x64 buffer, top_data == bottom_data, and the merged door/wall texture is built from the bottom texture alone; every RLE texture is also decompressed again on each use. How many hours of play the 2^31 calls take depends on the frame rate and scene (a guess: tens of hours).

Ours:
```c
lc = rle_counter;
rle_counter++;
if ( rle_counter < lc )	{
	for (i=0; i<MAX_CACHE_BITMAPS; i++ )	{
		rle_cache[i].rle_bitmap = NULL;
		rle_cache[i].last_used = 0;
	}
}
```

Proposed repair:
```c
if ( rle_counter < lc )	{
	for (i=0; i<MAX_CACHE_BITMAPS; i++ )	{
		rle_cache[i].rle_bitmap = NULL;
		rle_cache[i].last_used = 0;
	}
	rle_counter = 1;	// keep new entries above the cleared ones
}
```

### C0066. Damaged RLE texture in the pig writes past the 64x64 cache bitmap

`2d/rle.c` rle_expand_texture_sub, line 516 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

gr_rle_decode_asm (arch/x86/inline.asm) decodes until a byte 0xE0 (run code with count 0) and has no source or destination limit; rle_expand_texture_sub calls it for 64 rows into a 64x64 buffer and trusts the per-row lengths in bm_data[4+i] (the Assert that compares the end pointer is compiled out). A pig whose RLE row lacks the terminator or expands to more than 64 bytes writes past the cache bitmap into the heap. Stock data decodes correctly; only a damaged descent.pig reaches it (D1 missions cannot replace pig bitmaps).

Ours:
```c
for (i=0; i < 64; i++ )    {
	dbits1=(unsigned char *)gr_rle_decode_asm( sbits, dbits );
	sbits += (int)bmp->bm_data[4+i];
	dbits += 64;
	Assert( dbits == dbits1 );		// Get John, bogus rle data!
}
```

Proposed repair:
```c
Give the decoder a destination end and stop there (C loop or an extra cmp edi,limit in the asm), e.g. in C:
while (d < dend) { c = *s++; if ((c & 0xE0) != 0xE0) { *d++ = c; continue; }
	if (!(c &= 31)) break; if (c > dend-d) c = dend-d; memset(d, *s++, c); d += c; }
```

### C0793. Scaled-up sprite showing only two texel columns at the screen edge is not drawn

`2d/scale.c` scale_bitmap, line 239 · wrong drawing · normal play, 1.5 data

scale_bitmap takes the compiled-code scaler whenever 0 < dtemp < visible width, dtemp = f2i(clipped_u1)-f2i(clipped_u0). For dtemp == 1 scale_bitmap_cc_asm(_rle) calls rls_stretch_scanline_setup(width, 1), which sets scale_ydelta_minus_1 = 0, and the next line returns without drawing anything. scale_bitmap_asm(_rle) would have drawn the two columns. This happens for every blob (fireball, powerup, hostage, weapon vclip via g3_draw_bitmap) drawn larger than its bitmap whose visible part is clipped by the left or right screen border to texel columns n and n+1 (e.g. only columns 62-63 of a 64 wide sprite visible): the sliver vanishes and reappears when 1 or 3+ columns are visible.

Ours:
```c
dtemp = f2i(clipped_u1)-f2i(clipped_u0);
...
if ( (dtemp < (f2i(clipped_x1)-f2i(clipped_x0))) && (dtemp>0) )
	scale_bitmap_cc_asm(bp, dbp, dx0, dy0, dx1, dy1, clipped_u0, clipped_v0, clipped_u1, clipped_v1  );
...
rls_stretch_scanline_setup( (int)(x1-x0), f2i(u1)-f2i(u0) );
if ( scale_ydelta_minus_1 < 1 ) return;
```

Proposed repair:
```c
In both branches of scale_bitmap use the compiled-code path only for dtemp > 1:
	if ( (dtemp < (f2i(clipped_x1)-f2i(clipped_x0))) && (dtemp>1) )
```

### C0794. Sprite wider than 321 texels scaled up in 640x480 patches code outside the scaler, crash

`2d/scalea.asm` rls_do_cc_setup_asm_, line 200 · crash or hang · damaged or hostile file

The compiled scanline in scale_do_cc_scanline_ holds 320 blocks (scale_cc_start plus REPT 319). rls_do_cc_setup_asm_ computes the entry as last_cc_instruction - scale_ydelta_minus_1 * block size with no limit and then patches scale_ydelta_minus_1 blocks from there. scale_bitmap sends a bitmap to this path when 0 < dtemp < visible width; with more than 321 visible texel columns (pig widths go up to 511 through DBM_FLAG_LARGE, a scaled-up blob needs a destination wider than that, i.e. -640x480) the entry lies before scale_cc_start: the 0x8b check fails and BigError executes int 3 (SIGTRAP ends the game), or, where the byte happens to be 0x8b, the setup first rewrites bytes of the preceding code. No stock D1 blob bitmap is that wide, so a modified pig is needed.

Ours:
```asm
	mov	eax, _scale_ydelta_minus_1
	imul	eax, ebx		; eax = sizeof 1 iteration * numiterations.
	mov	edi, offset last_cc_instruction
	sub	edi, eax
...
BigError:	int 3	; Stop, buddy!!
```

Proposed repair:
```asm
scale.c scale_bitmap, both branches:
	if ( (dtemp < (f2i(clipped_x1)-f2i(clipped_x0))) && (dtemp>1) && (dtemp<=320) )
```

### C0001. Polygon model nested deeper than 4 submodels overwrites instance_depth, crash

`3d/instance.asm` g3_start_instance_matrix, line 109 · memory or data corruption · damaged or hostile file · source: [Chocolate Descent 326d73b7b](https://github.com/InsanityBringer/ChocolateDescent/commit/326d73b7b430d029de1c9661051c386fe4d4b956), [DXX-Rebirth fa0d57961](https://github.com/dxx-rebirth/dxx-rebirth/commit/fa0d57961dd27b5a1c35715b1d044b2fce962f5d), [DXX-Redux 29b77fc6c](https://github.com/dxx-redux/dxx-redux/commit/29b77fc6c677ca7af41d1b34e7264ddd66d63aca)

instance_stack has room for 5 contexts of 48 bytes and instance_depth follows it directly; the depth check is assembled only without NDEBUG. draw_polygon_model uses one context for the object and op_subcall (interp.asm) one per submodel level. A scan of the stock DESCENT.PIG: model 7 nests SUBCALLs 4 deep, so stock data uses exactly all 5 contexts; the debris path (subobj_flags) uses 2 because the submodel code itself has no SUBCALLs. A model with 5 nested levels from a damaged or modified pig writes the 6th context over instance_depth and the following data; g3_done_instance then copies from a garbage index.

Ours:
```asm
MAX_INSTANCE_DEPTH	equ	5
instance_stack	db	MAX_INSTANCE_DEPTH*inst_context_size dup (?)
instance_depth	dd	0
...
	mov	eax,instance_depth
	inc	instance_depth
	ifndef	NDEBUG
	 cmp	eax,MAX_INSTANCE_DEPTH
	 break_if	e,'Already at max depth'
	endif
```

Proposed repair:
```asm
MAX_INSTANCE_DEPTH	equ	10
Validate each model once after bm_read_all loads it (main/bm.c): walk the opcodes like g3_draw_polygon_model and
Error() unless opcode < 9, every SORTNORM/SUBCALL offset and every record lies inside model_data_size,
DEFPOINTS/DEFP_START have n > 0 and start+n <= MAX_POLYGON_VECS, FLATPOLY/TMAPPOLY have 3 <= nv <= 20
(so clipping by 5 planes stays within MAX_TMAP_VERTS 25), GLOW index 0, SUBCALL nesting <= 4.
```

### C0007. Unknown opcode in a damaged model jumps through data past opcode_table

`3d/interp.asm` next/call_next, line 169 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 42a2e3ab0](https://github.com/dxx-rebirth/dxx-rebirth/commit/42a2e3ab0b420c3c7c4b7c3791525c0b15352462), [DXX-Rebirth 8338cc764](https://github.com/dxx-rebirth/dxx-rebirth/commit/8338cc76401bc094942aed483003e6642a0d838f)

The next and call_next macros index opcode_table (9 entries) with the 16-bit opcode from the model; the range check is assembled only without NDEBUG. Opcode 9 or above loads bitmap_ptr, anim_angles, morph_points ... or beyond as a code address and jumps there. The endless loop in init_loop (debug_brk is empty, esi not advanced) is real code but unreachable in our build: g3_init_polygon_model is only called from load_polygon_model for station.pof under STATION_ENABLED, which is not defined.

Ours:
```asm
	xor	ebx,ebx
	mov	bx,[ebp]
	ifndef	NDEBUG
	 cmp	ebx,n_opcodes
	 break_if	ge,'Invalid opcode'
	endif
	mov	ebx,opcode_table[ebx*4]
	jmp	ebx
```

Proposed repair:
```asm
Validate each model once after bm_read_all loads it (main/bm.c): walk the opcodes like g3_draw_polygon_model and
Error() unless opcode < 9, every SORTNORM/SUBCALL offset and every record lies inside model_data_size,
DEFPOINTS/DEFP_START have n > 0 and start+n <= MAX_POLYGON_VECS, FLATPOLY/TMAPPOLY have 3 <= nv <= 20
(so clipping by 5 planes stays within MAX_TMAP_VERTS 25), GLOW index 0, SUBCALL nesting <= 4.
```

### C0009. Model point count or start index past 1000 overruns robot_points; count 0 loops 2^32

`3d/interp.asm` op_defpoints, line 218 · memory or data corruption · damaged or hostile file · source: [Chocolate Descent 36bf847ad](https://github.com/InsanityBringer/ChocolateDescent/commit/36bf847adf4156331efb75512173d450d99b7660), [Chocolate Descent 0fd4a88a6](https://github.com/InsanityBringer/ChocolateDescent/commit/0fd4a88a6dd71458608e62f1832948b7d783cf96), [Chocolate Descent 7c5943a9b](https://github.com/InsanityBringer/ChocolateDescent/commit/7c5943a9b84fb374a7cdfce1c12a007c00f46a3e)

op_defpoints/op_defp_start (and morph_defpoints/morph_defp_start) rotate n points into Interp_point_list = robot_points[MAX_POLYGON_VECS=1000] (polyobj.c) starting at the given index, without any bound. start+n > 1000 writes rotated points past the array; n = 0 makes the dec/jnz rotate_loop run 2^32 times. Stock models use at most 407 points and never n = 0 (scan of DESCENT.PIG). C0010/C0011 also mention the point_list and MAX_TMAP_VERTS limits, which are separate findings.

Ours:
```asm
op_defpoints:	xor	ecx,ecx
	mov	cx,2[ebp]	;num points
	mov	edi,Interp_point_list
	lea	esi,4[ebp]
rotate_loop:	call	g3_rotate_point
	add	edi,size g3s_point
	add	esi,size vms_vector
	dec	ecx
	jnz	rotate_loop
```

Proposed repair:
```asm
Validate each model once after bm_read_all loads it (main/bm.c): walk the opcodes like g3_draw_polygon_model and
Error() unless opcode < 9, every SORTNORM/SUBCALL offset and every record lies inside model_data_size,
DEFPOINTS/DEFP_START have n > 0 and start+n <= MAX_POLYGON_VECS, FLATPOLY/TMAPPOLY have 3 <= nv <= 20
(so clipping by 5 planes stays within MAX_TMAP_VERTS 25), GLOW index 0, SUBCALL nesting <= 4.
```

### C0005. Model polygon with more than 25 vertices overruns point_list; 0 vertices loops 2^32 times

`3d/interp.asm` op_flatpoly, line 269 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 79e4e0a62](https://github.com/dxx-rebirth/dxx-rebirth/commit/79e4e0a628aed986a40267c317f6541352a92c10), [Chocolate Descent 0fd4a88a6](https://github.com/InsanityBringer/ChocolateDescent/commit/0fd4a88a6dd71458608e62f1832948b7d783cf96)

op_flatpoly and op_tmappoly copy nv point pointers into point_list[25]; the bound check exists only without NDEBUG. nv > 25 writes past point_list into the following data. nv = 0 makes copy_loop (inc/cmp/jne) and l_loop (dec/jnz) run 2^32 times over memory, a crash. Stock models have at most 7 (flat) and 10 (textured) vertices per polygon (scan of DESCENT.PIG), so only a damaged or modified pig triggers it.

Ours:
```asm
point_list	dd	MAX_POINTS_PER_POLY dup (?)
...
	ifndef	NDEBUG
	 cmp	ecx,MAX_POINTS_PER_POLY
	 break_if	ge,'Too many points in interp poly'
	endif
	lea	edi,point_list
	xor	ebx,ebx
copy_loop:	xor	eax,eax
	mov	ax,w [esi+ebx*2]	;get point number
```

Proposed repair:
```asm
Validate each model once after bm_read_all loads it (main/bm.c): walk the opcodes like g3_draw_polygon_model and
Error() unless opcode < 9, every SORTNORM/SUBCALL offset and every record lies inside model_data_size,
DEFPOINTS/DEFP_START have n > 0 and start+n <= MAX_POLYGON_VECS, FLATPOLY/TMAPPOLY have 3 <= nv <= 20
(so clipping by 5 planes stays within MAX_TMAP_VERTS 25), GLOW index 0, SUBCALL nesting <= 4.
```

### C0800. Model polygon vertex number of 1000 or more reads and writes past robot_points

`3d/interp.asm` op_flatpoly, line 270 · memory or data corruption · damaged or hostile file · source: DXX-Rebirth, current code

op_flatpoly, op_tmappoly, morph_flatpoly and morph_tmappoly turn each 16-bit vertex number of the model straight into Interp_point_list + n*size(g3s_point); Interp_point_list is robot_points[MAX_POLYGON_VECS=1000] (polyobj.c, morph.c). A damaged or modified pig with a vertex number >= 1000 points up to 65535 entries past the array. g3_draw_tmap then writes p3_u/p3_v/p3_l and p3_flags into that 'point' (t_codes_loop), and g3_draw_poly/g3_draw_tmap project unprojected points in place, so memory behind robot_points is overwritten, besides drawing garbage. The validator on branch port-fixes (polygon_model_ok, C0004) checks record lengths and offsets but not vertex numbers. Stock models use at most 407 points (BUGS.md C0009).

Ours:
```asm
copy_loop:	xor	eax,eax
	mov	ax,w [esi+ebx*2]	;get point number
	imulc	eax,size(g3s_point)
	add	eax,Interp_point_list
	mov	[edi+ebx*4],eax
```

Proposed repair:
```asm
In the model validator (polyobj.c model_list_ok on port-fixes), for OP_FLATPOLY and OP_TMAPPOLY:
	for (i=0;i<n;i++)
		if (model_word(data,ofs+30+i*2) >= MAX_POLYGON_VECS)
			return 0;
```

### C0804. Model texture number past the model's texture count draws a stale, NULL or wild bitmap

`3d/interp.asm` op_tmappoly, line 320 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

op_tmappoly, morph_tmappoly and op_rodbm take the 16-bit bitmap number from the model and load bitmap_ptr[n] unchecked. draw_polygon_model and morph.c fill only po->n_textures entries of the global texture_list[MAX_POLYOBJ_TEXTURES=50]. A damaged or modified pig with n >= n_textures gets the pointer left by an earlier model (possibly a bitmap that is not paged in) or NULL if that slot was never filled; n >= 50 reads past texture_list into texture_list_index and beyond and passes that as a grs_bitmap pointer to g3_draw_tmap/g3_draw_rod_tmap, which dereference it. The validator on branch port-fixes does not check bitmap numbers; g3_init_polygon_model tracks highest_texture_num only for .pof files.

Ours:
```asm
	xor	edx,edx
	mov	dx,28[ebp]	;get bitmap number
	mov	eax,bitmap_ptr
	mov	edx,[eax+edx*4]
```

Proposed repair:
```asm
In the model validator (polyobj.c model_list_ok on port-fixes), pass pm->n_textures down and reject:
	if (op == OP_TMAPPOLY && model_word(data,ofs+28) >= n_textures) return 0;
	if (op == OP_RODBM && model_word(data,ofs+2) >= n_textures) return 0;
and in polygon_model_ok: if (pm->n_textures > MAX_POLYOBJ_TEXTURES) return 0;
```

### C0013. Glow index other than 0 in a model reads light from past engine_glow_value

`3d/interp.asm` op_tmappoly, line 338 · wrong drawing · damaged or hostile file · source: [DXX-Rebirth 8208ab9e5](https://github.com/dxx-rebirth/dxx-rebirth/commit/8208ab9e53b0198f08ea033b8463e1c8b39ff0a7)

op_glow stores the 16-bit glow number from the model, op_tmappoly reads glow_values[glow_num]. The only non-NULL glow_values passed are &engine_glow_value and &new_glow (object.c), single fix variables on the stack. Stock models have 6 GLOW records, all with index 0 (scan of DESCENT.PIG). A damaged pig with a larger index reads stack memory (up to 256 KB away) as the light value: wrong lighting, or a fault if the address is unmapped.

Ours:
```asm
op_glow:	test	glow_values,-1
	jz	skip_glow
	xor	eax,eax
	mov	ax,2[ebp]
	mov	glow_num,eax
...
	mov	eax,glow_num
	mov	esi,glow_values
	mov	eax,[esi+eax*4]
```

Proposed repair:
```asm
Validate each model once after bm_read_all loads it (main/bm.c): walk the opcodes like g3_draw_polygon_model and
Error() unless opcode < 9, every SORTNORM/SUBCALL offset and every record lies inside model_data_size,
DEFPOINTS/DEFP_START have n > 0 and start+n <= MAX_POLYGON_VECS, FLATPOLY/TMAPPOLY have 3 <= nv <= 20
(so clipping by 5 planes stays within MAX_TMAP_VERTS 25), GLOW index 0, SUBCALL nesting <= 4.
```

### C0802. SUBCALL submodel number of 10 or more reads rotation angles from outside the object

`3d/interp.asm` op_subcall, line 492 · wrong drawing · damaged or hostile file · source: DXX-Rebirth, current code

op_subcall multiplies the 16-bit submodel number from the model by size(vms_angvec) and adds it to anim_angles, which object.c passes as obj->rtype.pobj_info.anim_angles[MAX_SUBMODELS=10]. A damaged or modified pig with a number >= 10 makes g3_start_instance_angles read up to 65535*6 bytes past the array (other objects' fields or whatever follows Objects[]), so the submodel is drawn with a garbage rotation; the read is in .bss and is only a fault if it leaves mapped memory (guess: unlikely). Calls with anim_angles NULL use zero_angles and are not affected. The validator on branch port-fixes does not check this number. Stock models use 1 to 8.

Ours:
```asm
op_subcall:	xor	eax,eax
	mov	ax,2[ebp]	;get object number
...
angles_not_null:
	imulc	eax,size(vms_angvec)
	add	edi,eax
```

Proposed repair:
```asm
In the model validator (polyobj.c model_list_ok on port-fixes):
	if (op == OP_SUBCALL && model_word(data,ofs+2) >= MAX_SUBMODELS)
		return 0;
```

### C0004. Damaged model in the pig: SORTNORM/SUBCALL offsets followed outside the model data

`3d/interp.asm` op_subcall, line 502 · crash or hang · damaged or hostile file · source: [DXX-Rebirth a398091b6](https://github.com/dxx-rebirth/dxx-rebirth/commit/a398091b61cae729b3269cb0a3bf81ef833fa713), [DXX-Rebirth 42a2e3ab0](https://github.com/dxx-rebirth/dxx-rebirth/commit/42a2e3ab0b420c3c7c4b7c3791525c0b15352462)

Model data comes straight from DESCENT.PIG (bm.c reads model_data_size bytes). op_sortnorm and op_subcall add a 16-bit offset from the model to ebp and interpret whatever lies there, with no knowledge of the model's length; record lengths (nv, n points) are trusted the same way. An offset past the end makes the interpreter execute heap bytes as opcodes, which ends in a wild jump (see the opcode dispatch finding) or wild writes. g3_init_polygon_model, which C0006 names, is only called by load_polygon_model, and that only runs for station.pof under STATION_ENABLED, which is not defined; the drawing path is the one that matters.

Ours:
```asm
op_subcall:	xor	eax,eax
...
	push	ebp
	xor	eax,eax
	mov	ax,16[ebp]
	add	ebp,eax	;offset of subobject
	call_next		;draw the subobject
```

Proposed repair:
```asm
Validate each model once after bm_read_all loads it (main/bm.c): walk the opcodes like g3_draw_polygon_model and
Error() unless opcode < 9, every SORTNORM/SUBCALL offset and every record lies inside model_data_size,
DEFPOINTS/DEFP_START have n > 0 and start+n <= MAX_POLYGON_VECS, FLATPOLY/TMAPPOLY have 3 <= nv <= 20
(so clipping by 5 planes stays within MAX_TMAP_VERTS 25), GLOW index 0, SUBCALL nesting <= 4.
```

### C0806. Blob centred just in front of the eye wraps its screen width: one frame of garbage

`3d/rod.asm` g3_draw_bitmap, line 271 · wrong drawing · normal play, 1.5 data

divcheck only guarantees that the 2D half width w = size*Canv_w2/z (and half height h) fits below 2^31. g3_draw_bitmap then stores sx-w and sx+w, and scale_bitmap divides by x1-x0 = 2w in FIND_SCALED_NUM. For w >= 2^30 (16384 px) that difference wraps negative, so the clipped u (or v for h) comes out negative, about -bm_w/2. scale_row_asm_transparent takes the texel with 'shr eax,16', so it reads sbits[~65500] per pixel (64 KB past the row, or past scale_rle_data for RLE bitmaps), a negative v starts rows before the bitmap, and the full-screen-clipped blob draws garbage. At 320x200 this needs the blob centre between size/205 and size/102 units in front of the eye, e.g. z 0.05..0.1 for a size 10 robot explosion the player flies through. Whether the far read can fault is a guess (it stays in .bss or the pig buffer in most layouts).

Ours:
```asm
blob_div0:	divcheck	[esi].z,blob_overflow_handler
	idiv	[esi].z	;width3d*canv_w/z
	fixmul	Matrix_scale.x	;*scale
	mov	edi,eax	;save width
...
	sub	eax,edi	;- width
	mov	[edx],eax	;p0.x
	lea	eax,[eax+edi*2]	;+ 2*width
```

Proposed repair:
```asm
after each fixmul (width and height):
	cmp	eax,3fffffffh	;2*w must fit in 32 bits
	ja	blob_off_screen	;unsigned, also catches negatives
```

### C0018. Zero-width font character or empty picture makes the copy loops run 2^32 times

`arch/x86/inline.asm` gr_linear_rep_movsdm, line 62 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

gr_linear_rep_movsdm(_faded) and decode_data_asm test the count only after the first pixel (dec ecx / jne), so a count of 0 runs 2^32 times over source and destination. gr_bitmapm with bm_w = 0 at x > 0 passes the clip tests (dx2 = x-1 >= 0) and calls gr_bm_ubitblt00m with w = 0; font.c draws colour-font characters this way with the width from the font file. gr_remap_bitmap_good on a 0-pixel picture passes bm_w*bm_h = 0 to decode_data_asm. Stock fonts have widths of at least 1 (checked in DESCENT.HOG), so only a damaged font or picture triggers it.

Ours:
```asm
@gr_linear_rep_movsdm_nextpixel:
	mov	al, [esi]
	inc	esi
	cmp	al, 255
	je	@gr_linear_rep_movsdm_skip_it
	mov	[edi], al
@gr_linear_rep_movsdm_skip_it:
	inc	edi
	dec	ecx
	jne	@gr_linear_rep_movsdm_nextpixel
```

Proposed repair:
```asm
	inl	gr_linear_rep_movsdm, esi, edi, ecx
	test	ecx, ecx
	jle	@gr_linear_rep_movsdm_done
@gr_linear_rep_movsdm_nextpixel:
	...
	jne	@gr_linear_rep_movsdm_nextpixel
@gr_linear_rep_movsdm_done:
	inlret
(same test in gr_linear_rep_movsdm_faded and decode_data_asm)
```

### C0019. RLE row without end code in a damaged pig writes past the decode buffer

`arch/x86/inline.asm` gr_rle_decode_asm, line 120 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 3abc33d6c](https://github.com/dxx-rebirth/dxx-rebirth/commit/3abc33d6cc2f52d50cd9e3a22ec1713b01583d34)

gr_rle_decode_asm decodes until it meets a run byte with count 0 and knows neither the source nor the destination length. rle_expand_texture_sub decodes 64 rows into the 64x64 cache bitmap and only Asserts (compiled out) that each row produced 64 bytes; scale.c decodes into the 640-byte scale_rle_data. A row that expands past its width or lacks the end code writes past these buffers and reads past the bitmap.

Ours:
```asm
@gr_rle_decode_asm_NextByte:
	mov	al, [esi]
	inc	esi
	mov	ah, al
	and	ah, 0E0h
	cmp	ah, 0E0h
	jne	@gr_rle_decode_asm_Unique
	mov	cl, al
	and	cl, 31
	je	@gr_rle_decode_asm_done
```

Proposed repair:
```asm
Give gr_rle_decode an end pointer for the destination (dest + row width) and stop the run there:
int gr_rle_decode( ubyte * src, ubyte * dest, ubyte * dest_end );
In the asm: before rep stosw and before the unique store, cmp edi,dest_end / jae done (clip ecx to dest_end-edi).
```

### C0809. Zero-width briefing PCX in a mission makes the savegame thumbnail read 64 KB past the picture

`arch/x86/inline.asm` scale_row_asm_transparent, line 162 · wrong drawing · damaged or hostile file

pcx_read_bitmap accepts Xmax = Xmin-1 (xsize 0, malloc(0), bm_w 0). state.c scales the briefing picture of the next level into the thumbnail with scale_bitmap; with bm_w 0, u1 = i2f(-1), so the clipped u0/u1 are negative (about -0.06 and -0.99 for the -6..100 thumbnail box) and dtemp is 0, which selects scale_bitmap_asm. scale_row_asm_transparent takes the texel index with 'shr eax,16', so every pixel reads sbits[65535], 64 KB past the malloc(0) block (rowsize 0, so every row reads the same place): garbage thumbnail, or a fault if the heap ends there (guess). The C versions use the signed f2i and would read sbits[-1], also outside. Reaching it needs a custom mission hog with such a brief0N.pcx and no briefing text for that level (otherwise the briefing screen draws it first and stops in the known zero-count copy loop, C0018).

Ours:
```asm
@scale_row_asm_transparent_newpixel:
	mov	eax, ebx
	shr	eax, 16
	mov	al, [esi+eax]
```

Proposed repair:
```asm
scale.c scale_bitmap, at the start:
	if ( bp->bm_w < 1 || bp->bm_h < 1 ) return;
```

### C0808. Menu background narrower than 6 pixels or missing SCORES.PCX darkens memory 2^32 times, crash

`arch/x86/inline.asm` gr_linear_darken, line 190 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 75062a8d9](https://github.com/dxx-rebirth/dxx-rebirth/commit/75062a8d96776312454ab15aa8cee949db1836a9)

gr_linear_darken tests the count only after the first pixel (dec ecx / jnz), so 0 or a negative count runs about 2^32 times through memory. gr_uscanline passes x2-x1+1 unchecked; the unclipped darkened caller is nm_draw_background, which clips the box width to nm_background.bm_w and then draws gr_urect(x1+5,y2-5,x2,y2-5) and similar, i.e. counts of w-5 .. w-1. SCORES.PCX narrower than 6 pixels gives a count <= 0, and so does a SCORES.PCX that fails to load (the Assert is compiled out, nm_background.bm_w stays 0, w = 0). Stock data has a 320 wide SCORES.PCX and menu boxes are always wider, so a damaged or replaced descent.hog is needed. gr_rect (gauges) goes through gr_scanline, which orders x1/x2, so its count is at least 1. Not covered by C0018's repair, which handles the copy loops and decode_data_asm.

Ours:
```asm
	inl	gr_linear_darken, edi, eax, ecx, edx
	xor	ebx, ebx
	mov	bh, al
@gr_linear_darken_gld_loop:
	mov	bl, [edi]
	mov	al, [ebx+edx]
	mov	[edi], al
	inc	edi
	dec	ecx
	jnz	@gr_linear_darken_gld_loop
```

Proposed repair:
```asm
	inl	gr_linear_darken, edi, eax, ecx, edx
	test	ecx, ecx
	jle	@gr_linear_darken_gld_done
	xor	ebx, ebx
	mov	bh, al
@gr_linear_darken_gld_loop:
	...
	jnz	@gr_linear_darken_gld_loop
@gr_linear_darken_gld_done:
	inlret
```

### C0079. Hog with a negative entry length or over 250 entries quits the game

`cfile/cfile.c` cfile_init_hogfile, line 201 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 0837b91f5](https://github.com/dxx-rebirth/dxx-rebirth/commit/0837b91f53dc5361682ff0bc2ac9ae378ec7080f)

The entry length is stored and used for fseek(len, SEEK_CUR) unchecked. With len = -17 the loop re-reads the same header until 250 entries are filled and then calls exit(1) with "HOGFILE IS LIMITED TO 250 FILES"; other negative values seek back into earlier data and fill the table with garbage entries. A valid mission hog with more than 250 files ends the game the same way when the mission is chosen. A negative length that stays in the table becomes CFILE size; cfread's check converts it to a huge unsigned value and reads on past the entry. The 13-byte name is not forced to end with 0, but stricmp then stops at the searched name's terminator, so that part only makes such an entry unfindable.

Ours:
```c
i = fread( &len, 4, 1, fp );
...
hog_files[*nfiles].length = len;
hog_files[*nfiles].offset = ftell( fp );
*nfiles = (*nfiles) + 1;
// Skip over
i = fseek( fp, len, SEEK_CUR );
```

Proposed repair:
```c
		if ( i != 1 || len < 0 )	{
			fclose(fp);
			return;
		}
		hog_files[*nfiles].name[12] = 0;
		hog_files[*nfiles].length = len;
/* and stop reading (warn, keep the first 250) instead of exit(1) when the table is full */
```

### C0077. Last line of a text file without final newline is lost

`cfile/cfile.c` cfgets, line 343 · minor · third-party levels or missions · source: [DXX-Rebirth b3c953375](https://github.com/dxx-rebirth/dxx-rebirth/commit/b3c953375c06a5e56bc3f7fb9d6a43ff5b1973fc)

When the end of the file is reached inside a line, cfgets terminates the partial line but returns NULL, so songs_init, the endlevel data reader and credits stop and drop that line. All stock .txb files and descent.sng end with a newline (checked in DESCENT.HOG), so only files from mission hogs or edited files are affected; a mission level .txb without final newline loses its last exit-data line. The CR removal also drops encoded byte 13 in .txb lines (it decodes to 0x93); no stock .txb contains byte 13. Note for the fix: stock descent.sng ends with a ^Z byte after the last newline, which the current code drops and a fixed cfgets would return as a line.

Ours:
```c
do {
	if (fp->raw_position >= fp->size ) {
		*buf = 0;
		return NULL;
	}
	c = fgetc( fp->file );
	fp->raw_position++;
} while ( c == 13 );
```

Proposed repair:
```c
	if (fp->raw_position >= fp->size ) {
		*buf = 0;
		return buf == t ? NULL : t;
	}
/* songs.c: skip lines that start with 0x1a (DOS end of file) */
```

### C0084. Negative size from a damaged file passes cfread's end check and overflows the buffer

`cfile/cfile.c` cfread, line 360 · memory or data corruption · damaged or hostile file · source: Chocolate Descent, current code

raw_position + elsize*nelem is computed in 32-bit size_t and wraps, and fp->size is converted to unsigned. A count read from a file as a negative int passes the test whenever raw_position + count wraps below the size. Concrete path: piggy_bitmap_page_in reads zsize of a compressed bitmap from DESCENT.PIG; the cache check (next+zsize >= cache size) passes for a negative zsize, and cfread(..., 1, zsize-4, Piggy_fp) with zsize-4 >= -raw_position passes the end check and freads the rest of the pig over the bitmap cache and beyond. 2d/font.c reads datasize the same way (malloc of the negative size fails first). The level loaders use 16-bit counts and cannot wrap.

Ours:
```c
size_t cfread( void * buf, size_t elsize, size_t nelem, CFILE * fp ) 
{
	int i;
	if ((fp->raw_position+(elsize*nelem)) > fp->size ) return EOF;
	i = fread( buf, elsize, nelem, fp->file );
```

Proposed repair:
```c
	if ( fp->raw_position > fp->size || (nelem && elsize > (size_t)(fp->size - fp->raw_position) / nelem) )
		return EOF;
```

### C0088. IFF picture 255 or 511 pixels wide or high is misread: load error or heap overflow

`iff/iff.c` get_word, line 296 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 8832e8f70](https://github.com/dxx-rebirth/dxx-rebirth/commit/8832e8f708172bad488ca331b054f22d3694672b)

get_word returns EOF (-1) whenever the low byte is 0xff, so a BMHD width or height of 255, 511, 767 ... becomes -1. w*h is then negative and malloc fails (IFF_NO_MEM), or with w=h=-1 (a 255x255 picture) malloc(1): an uncompressed body runs 'for (y=h;y;y--)' 2^32 times moving only position and then fails, a ByteRun1 body copies whole runs (up to 128 bytes) into the 1-byte buffer before the p < data_end test stops it, a heap overflow. The endlevel terrain/satellite and terrain height map loaders call Error() on any IFF error; titles.c ignores the error (Assert is compiled out) and passes the unloaded bitmap to show_briefing_bitmap. Stock pictures are 16 or 64 wide and high; transparentcolor 255 also hits the EOF path but -1 stored in a ubyte is 255 again. C0088's second point (unchecked reads) is the C0085 line.

Ours:
```c
	if (f->position>=f->length) return EOF;
	c0 = f->data[f->position++];

	if (c0==0xff) return(EOF);

	return(((int)c1<<8) + c0);
```

Proposed repair:
```c
	c0 = f->data[f->position++];

	return(((int)c1<<8) + c0);
/* parse_bmhd: if (bmheader->w <= 0 || bmheader->h <= 0) return IFF_CORRUPT; */
```

### C0093. ILBM picture with a width not divisible by 8 overflows the bitmap buffer

`iff/iff.c` parse_body, line 433 · memory or data corruption · third-party levels or missions

raw_data is allocated w*h bytes, but for ILBM parse_body stores ((w+7)/8)*nplanes bytes per row and data_end allows that many. With 8 planes that exceeds w for any w not divisible by 8 (w=100: 104 bytes per row), and for nplanes > 8 always, so a valid ILBM file of such width writes past the heap block (uncompressed loop unchecked, RLE loop up to data_end). convert_ilbm_to_pbm then reads rows with a stride of 2*((w+15)/16) per plane, which differs from the (w+7)/8 bytes parse_body stored when (w+7)/8 is odd, so the picture is also garbled. Stock pictures are all PBM.

Ours:
```c
bmheader->raw_data=(ubyte *)malloc((bmheader->w * bmheader->h)*sizeof(ubyte));
...
} else if (bmheader->type == TYPE_ILBM) {
	width = (bmheader->w+7)/8;
	depth=bmheader->nplanes;
...
data_end = p + width*bmheader->h*depth;
```

Proposed repair:
```c
/* iff_parse_ilbm_pbm, BMHD case: allocate what parse_body stores */
int size = bmheader->type == TYPE_ILBM ?
	(bmheader->w+7)/8 * bmheader->nplanes * bmheader->h : bmheader->w * bmheader->h;
if (bmheader->type == TYPE_ILBM && (bmheader->nplanes < 1 || bmheader->nplanes > 8))
	return IFF_CORRUPT;
bmheader->raw_data=(ubyte *)malloc(size);
/* convert_ilbm_to_pbm: bytes_per_row = (bmheader->w+7)/8; */
```

### C0085. Damaged IFF picture reads past the file buffer and writes past the bitmap

`iff/iff.c` parse_body, line 486 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 8832e8f70](https://github.com/dxx-rebirth/dxx-rebirth/commit/8832e8f708172bad488ca331b054f22d3694672b)

open_fake_file loads the whole file, but only get_sig/get_word/get_long check position against length. The uncompressed loop of parse_body, the RLE loop, the CMAP loop, get_byte and parse_delta read ifile->data[position++] unchecked, and the RLE loop trusts the chunk length from the file (end_pos), so a truncated or lying file reads past the malloc'd buffer. The RLE loop tests p < data_end only once per run: a literal run (up to 128 bytes) or a repeat run (memset, up to 128 bytes) that starts just before data_end writes up to 127 bytes past raw_data. A DLTA chunk is accepted in any PBM/ILBM form; parse_delta moves p by skip and repeat counts from the file without a bound, and with no BMHD before it raw_data is NULL. Pictures come from mission hogs (briefing robots, exit terrain and satellite).

Ours:
```c
n=ifile->data[ifile->position++];

if (n >= 0) {
	nn = (int) n+1;
	...
		while (nn--) *p++=ifile->data[ifile->position++];
...
	if (plane!=depth)	//not masking row
		{memset(p,c,nn); p+=nn;}
```

Proposed repair:
```c
/* parse_body: reject before every copy */
if (ifile->position + nn > ifile->length || p + nn > data_end)
	return IFF_CORRUPT;
/* same test in the uncompressed loop (width*depth per row) and the CMAP loop;
   end_pos > ifile->length -> IFF_CORRUPT; parse_delta: check p against
   raw_data + w*h, raw_data != NULL, and position against length */
```

### C0091. IFF with a CMAP chunk over 768 bytes overwrites the stack

`iff/iff.c` iff_parse_ilbm_pbm, line 692 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 689c2496d](https://github.com/dxx-rebirth/dxx-rebirth/commit/689c2496d0295032c7856904bcee71892d15e5cb)

ncolors = len/3 comes from the chunk length in the file and is not limited to 256. Entries from 256 on overwrite raw_data and row_size of bmheader and then the stack of iff_parse_bitmap, where bmheader is a local, including its return address; the loop also reads past the file buffer when len exceeds the file. The written bytes are file data shifted right by 2. Pictures come from mission hogs.

Ours:
```c
int ncolors=(int) (len/3),cnum;
...
for (cnum=0;cnum<ncolors;cnum++) {
	r = ifile->data[ifile->position++];
	g = ifile->data[ifile->position++];
	b = ifile->data[ifile->position++];
	r >>= 2; bmheader->palette[cnum].r = r;
```

Proposed repair:
```c
	if (len < 0 || len > 768 || ifile->position + len > ifile->length)
		return IFF_CORRUPT;
```

### C0090. IFF picture without CMAP chunk gets random colours

`iff/iff.c` iff_parse_bitmap, line 878 · wrong drawing · third-party levels or missions · source: [Chocolate Descent 04ad2a4a2](https://github.com/InsanityBringer/ChocolateDescent/commit/04ad2a4a26111ff0769d2f01e55b97533cfcdb8f)

bmheader is a stack local; only raw_data, w and h are set before parsing. If the file has no CMAP chunk, the uninitialised palette is copied to the caller, and endlevel.c remaps the exit terrain and satellite bitmaps with it (gr_remap_bitmap_good(terrain_bitmap, pal, ...)), giving random colours. nplanes, masking and compression are also unset if BODY comes before BMHD, but then w=h=0 and parse_body only returns IFF_CORRUPT. All stock pictures have a 768-byte CMAP.

Ours:
```c
iff_bitmap_header bmheader;
...
bmheader.raw_data = bm->bm_data;
...
if (palette) memcpy(palette,&bmheader.palette,sizeof(bmheader.palette));
```

Proposed repair:
```c
	memset(&bmheader, 0, sizeof(bmheader));
	bmheader.raw_data = bm->bm_data;
```

### C0123. Robots reusing an object slot inherit the previous robot's AI timers and joint goals

`main/ai.c` init_ai_object, line 615 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth 53fca9dd4](https://github.com/dxx-rebirth/dxx-rebirth/commit/53fca9dd4401df2aa009e501d0a23856fa8a69bb)

Ai_local_info[] is never cleared (only written by init_ai_object field by field and by ai_restore_state); obj_create clears only the object. init_ai_object leaves next_fire, rapidfire_count, retry_count, consecutive_retries, wait_time, goal_segment (for normal behaviour), goal_angles, delta_angles, goal_state and achieved_state of the slot's previous occupant. It runs for matcen robots (fuelcen.c create_morph_robot), boss gate robots and, from level 2 on, for level robots in reused slots. do_silly_animation only rewrites goal_angles of a joint whose target differs from the current angle, so a joint with target 0 keeps the stale goal and ai_frame_animation turns it towards it until the next state change; stale achieved_state/next_fire/rapidfire_count change when the robot can first fire.

Ours:
```c
ai_local		*ailp = &Ai_local_info[objnum];

	if (behavior == 0) {
...
	ailp->mode = AIM_STILL;

	ailp->previous_visibility = 0;
```

Proposed repair:
```c
#include <string.h>
...
	ai_local		*ailp = &Ai_local_info[objnum];

	memset(ailp, 0, sizeof(ai_local));

	if (behavior == 0) {
```

### C0108. Robot with turn_time 0 in a modified pig crashes with a division by zero

`main/ai.c` ai_turn_towards_vector, line 824 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 47a4bb1ff](https://github.com/dxx-rebirth/dxx-rebirth/commit/47a4bb1ff11b8f558c900b3f1f2c0ef871d7c6c3)

rate is always Robot_info[id].turn_time[...] (directly, or /2 in aipath.c:1118) and goes unchecked into fixdiv, whose idiv raises a divide error for 0 (and overflows for very small values). All 24 robots of the 1.5 pig have turn times 6553..52428 (read from DESCENT.PIG), so stock data is safe; D1 1.5 loads robot data only from descent.pig, so it takes a modified pig with a turn_time of 0 (or 1, halved to 0 in ai_follow_path).

Ours:
```c
if (dot < (F1_0 - FrameTime/2)) {
	fix	mag;
	fix	new_scale = fixdiv(FrameTime * AI_TURN_SCALE, rate);
```

Proposed repair:
```c
	if (rate == 0)
		return;

	new_fvec = *goal_vector;
```

### C0121. Robot AI state out of range in a savegame reads past the animation tables

`main/ai.c` do_silly_animation, line 1051 · crash or hang · damaged or hostile file · source: [DXX-Rebirth d78c27b32](https://github.com/dxx-rebirth/dxx-rebirth/commit/d78c27b327510881c3873fb70147cc6076a06147)

For level files the claim does not hold: init_ai_objects calls init_ai_object for every CT_AI object, which sets GOAL_STATE = AIS_SRCH and CURRENT_STATE = AIS_REST, and matcen/gate robots get the same; the game itself only stores AIS_* values 0..7. A savegame however restores Objects[] raw (state.c fread( Objects, sizeof(object)*i ...)) after init_ai_objects has run, so GOAL_STATE/CURRENT_STATE (signed bytes) come unchecked from the file. A value outside 0..7 indexes Mike_to_matt_xlate[8], the garbage result indexes anim_states[gun][state] (N_ANIM_STATES 5) and Robot_joints[] with a garbage offset; do_ai_frame also indexes Ai_transition_table[..][CURRENT_STATE][GOAL_STATE]. Whether the out-of-range reads crash is not traced (guess: possible for large offsets). Multiplayer object sync sends whole objects too (mp).

Ours:
```c
robot_state = Mike_to_matt_xlate[aip->GOAL_STATE];
...
	num_joint_positions = robot_get_anim_state(&jp_list, robot_type, gun_num, robot_state);
```

Proposed repair:
```c
In state_restore_all after reading the objects:
	for (i=0; i<=Highest_object_index; i++)
		if (Objects[i].control_type == CT_AI) {
			ai_static *aip = &Objects[i].ctype.ai_info;
			if ((ubyte)aip->GOAL_STATE > AIS_ERR_) aip->GOAL_STATE = AIS_REST;
			if ((ubyte)aip->CURRENT_STATE > AIS_ERR_) aip->CURRENT_STATE = AIS_REST;
		}
```

### C0103. Robot joint animation speed depends on frame rate and direction

`main/ai.c` ai_frame_animation, line 1190 · wrong drawing · high frame rate · source: [DXX-Rebirth 03f5cbf3a](https://github.com/dxx-rebirth/dxx-rebirth/commit/03f5cbf3a40556b5f09f775231b06699800288a6)

delta_angles are ANIM_RATE/DELTA_ANG_SCALE = 256 (x4 when flinching, x24 for attack robots). fixmul (imul + shrd, rounds towards minus infinity) is applied before the *16, so the step loses up to 15/16 of a unit times 16 per frame. At 150 fps (FrameTime 436, the game.c cap) fixmul(256,436) = 1 gives 2400 angle units/s instead of 4096 (59%), while fixmul(-256,436) = -2 gives 4800/s (117%); at 30 fps it is 94%/105%. So joints move slower one way and faster the other, more so at high frame rates; at_goal and with it CURRENT_STATE and achieved_state (which gates the homing-robot shot) follow the animation. It never stalls completely here because FrameTime is limited to 1/150 s.

Ours:
```c
scaled_delta_angle = fixmul(deltaangp->p, FrameTime) * DELTA_ANG_SCALE;
curangp->p += scaled_delta_angle;
...
scaled_delta_angle = fixmul(deltaangp->b, FrameTime) * DELTA_ANG_SCALE;
...
scaled_delta_angle = fixmul(deltaangp->h, FrameTime) * DELTA_ANG_SCALE;
```

Proposed repair:
```c
scaled_delta_angle = fixmul(deltaangp->p * DELTA_ANG_SCALE, FrameTime);
...
scaled_delta_angle = fixmul(deltaangp->b * DELTA_ANG_SCALE, FrameTime);
...
scaled_delta_angle = fixmul(deltaangp->h * DELTA_ANG_SCALE, FrameTime);
```

### C0133. Robot evasion direction changes faster at high frame rates

`main/ai.c` move_around_player, line 1472 · wrong game behaviour · high frame rate · source: [DXX-Rebirth 8967ae77f](https://github.com/dxx-rebirth/dxx-rebirth/commit/8967ae77fefce9419500fc02ff8f14564ab9058f)

move_around_player picks one of four evasion directions from FrameCount; dir_change and the shift scale the frame period with FrameTime only down to 1/32 s (count capped at 3), so above 32 fps the direction changes every 128 frames: 4 s at 32 fps, 0.85 s at 150 fps. move_away_from_player has no scaling at all: (FrameCount + 3*objnum) >> 5 changes every 32 frames, 1 s at 32 fps, 0.2 s at 150 fps. The velocity added per frame is scaled by FrameTime, so at high frame rates the sideways pushes alternate more often and robots circle and dodge less.

Ours:
```c
dir = (FrameCount + (count+1) * (objnum*8 + objnum*4 + objnum)) & dir_change;
dir >>= (4+count);
...
objref = ((objp-Objects) ^ ((FrameCount + 3*(objp-Objects)) >> 5)) & 3;
```

Proposed repair:
```c
Count 1/32 s steps of game time instead of frames:
	int frame = FrameCount;
	...
	if (ft < F1_0/32) {
		dir_change *= 8;
		count += 3;
		frame = GameTime >> 11;
	} else ...
	dir = (frame + (count+1) * (objnum*8 + objnum*4 + objnum)) & dir_change;
In move_away_from_player:
	objref = ((objp-Objects) ^ (((GameTime >> 11) + 3*(objp-Objects)) >> 5)) & 3;
```

### C0135. Robots keep full shot evasion while the player is cloaked

`main/ai.c` move_around_player, line 1508 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth 070444157](https://github.com/dxx-rebirth/dxx-rebirth/commit/070444157ef8b38a5c5e1b1db4475c512b718a4f)

The test meant to stop the fast evasion when the player is cloaked uses ConsoleObject->flags, the object's ubyte flags, with PLAYER_FLAGS_CLOAKED (2048, player.h). The result is always 0, so the condition is always true and a robot that evades a shot scales its evasion by evade speed and shield ratio even when it cannot see the cloaked player. The player's cloak state is in Players[Player_num].flags.

Ours:
```c
if ((dot > robptr->field_of_view[Difficulty_level]) && !(ConsoleObject->flags & PLAYER_FLAGS_CLOAKED)) {
```

Proposed repair:
```c
if ((dot > robptr->field_of_view[Difficulty_level]) && !(Players[Player_num].flags & PLAYER_FLAGS_CLOAKED)) {
```

### C0101. Exit path cheat reads Walls[-1] for every solid side the path search tests

`main/ai.c` ai_door_is_openable, line 1980 · minor · normal play, 1.5 data · source: [DXX-Rebirth 1312369c9](https://github.com/dxx-rebirth/dxx-rebirth/commit/1312369c942a447737ce0413e87d49abd724e1b9)

The exit path cheat (game.c, SHOW_EXIT_PATH and FINAL_CHEATS are defined) calls create_special_path -> mark_player_path_to_segment -> create_path_points with ConsoleObject. For every side without the fly flag create_path_points calls ai_door_is_openable, and the ConsoleObject branch indexes Walls with wall_num without testing -1, so each solid side reads Walls[-1].type, 8 bytes before Walls. In the current x86 binary that byte is WallAnims[29] offset 62 (nm: WallAnims ends where Num_walls/Walls begin), and the 1.5 pig has only 26 wall anims, so it is 0 and the test fails harmlessly. With another layout (m68k build, other compiler) a value of 1 (WALL_DOOR) would make the BFS take child -1 into visited[-1] and Segments[-1]. The robot branch below already checks wall_num != -1.

Ours:
```c
if (objp == ConsoleObject) {
	int	wall_num = segp->sides[sidenum].wall_num;

	if (Walls[wall_num].type == WALL_DOOR)
		return 1;
}
```

Proposed repair:
```c
if (objp == ConsoleObject) {
	int	wall_num = segp->sides[sidenum].wall_num;

	if ((wall_num != -1) && (Walls[wall_num].type == WALL_DOOR))
		return 1;
}
```

### C0130. Boss area over 99 segments writes past the boss teleport/gate segment lists

`main/ai.c` init_boss_segments, line 2317 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 58d187119](https://github.com/dxx-rebirth/dxx-rebirth/commit/58d1871199ecea209ddf197f7e4628c54cd6879d)

When *num_segs reaches MAX_BOSS_TELEPORT_SEGS (100) the code sets tail = head but keeps running the side loop, so further children are appended to segptr[100..]. For the gate list (size_check 0) every queued child is appended, so up to 5 more entries; for the teleport list a child that does not fit is queued without being appended, tail != head again and the search goes on, appending fitting segments without limit. The extra writes land after Boss_teleport_segs/Boss_gate_segs and *num_segs > 100 makes teleport_boss and gate_in_robot read past the arrays. Stock data does not reach it: level07 boss area 78 entries, level27 34 (counted with a script over descent.hog); a custom level with a boss in a larger connected area does.

Ours:
```c
segptr[(*num_segs)++] = segp->children[sidenum];
if (*num_segs >= MAX_BOSS_TELEPORT_SEGS) {
	mprintf((1, "Warning: Too many boss teleport segments.  ..."));
	tail = head;
}
```

Proposed repair:
```c
segptr[(*num_segs)++] = segp->children[sidenum];
if (*num_segs >= MAX_BOSS_TELEPORT_SEGS) {
	mprintf((1, "Warning: Too many boss teleport segments.  ..."));
	tail = head;
	break;
}
```

### C0128. Boss made by a robot maker or dropped by a robot teleports into a stale segment

`main/ai.c` teleport_boss, line 2346 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth 19e4c07bb](https://github.com/dxx-rebirth/dxx-rebirth/commit/19e4c07bb066c8217d3fe51862086317617bf3c3)

The teleport and gate lists are built only in init_ai_objects, from a boss present at level start. In a level whose boss comes later (matcen robot_flags with a boss type, or a robot containing a boss), init_boss_segments set Num_boss_teleport_segs = Num_boss_gate_segs = 0 but left the arrays as they were. teleport_boss then picks rand_seg = (rand()*0)>>15 = 0 and moves the boss to Boss_teleport_segs[0], the boss segment of the last boss level played (716 after level 7) or 0; gate_in_robot does the same with Boss_gate_segs[0]. A segment number above Highest_segment_index puts the boss into stale segment data. Stock levels 7 and 27 place their boss in the level file.

Ours:
```c
rand_seg = (rand() * Num_boss_teleport_segs) >> 15;
rand_segnum = Boss_teleport_segs[rand_seg];
...
if (segnum < 0)
	segnum = Boss_gate_segs[(rand() * Num_boss_gate_segs) >> 15];
```

Proposed repair:
```c
In teleport_boss before the random choice:
	if (Num_boss_teleport_segs == 0)
		return;
In gate_in_robot:
	if (segnum < 0) {
		if (Num_boss_gate_segs == 0)
			return 0;
		segnum = Boss_gate_segs[(rand() * Num_boss_gate_segs) >> 15];
	}
```

### C0126. Robot gun number from the level file unchecked: writes outside Ai_local_info goal states

`main/ai.c` ai_do_actual_firing_stuff, line 2651 · memory or data corruption · damaged or hostile file · source: DXX-Rebirth, current code

CURRENT_GUN is ai_info.flags[0], a signed byte read raw by gamesave.c read_object and never reset by init_ai_object. ailp->goal_state[aip->CURRENT_GUN] = AIS_RECO is written outside the CURRENT_GUN < n_guns test, so a value of -128..-1 or >= 10 writes one byte into a neighbouring Ai_local_info entry (or before/after the array for the first/last slot) before the gun counter wraps to 0. Negative values also pass calc_gun_point's >= n_guns test and read gun_points[]/gun_submodels[] before the robot_info entry. Same fault as C0363/C0366 of vg-13 (gamesave.c read_object).

Ours:
```c
aip->GOAL_STATE = AIS_RECO;
ailp->goal_state[aip->CURRENT_GUN] = AIS_RECO;
...
calc_gun_point(&gun_point, obj, aip->CURRENT_GUN);
```

Proposed repair:
```c
In init_ai_object:
	if ((ubyte)aip->CURRENT_GUN >= Robot_info[objp->id].n_guns)
		aip->CURRENT_GUN = 0;
```

### C0109. Robots wandering near the dead player never path through segment 1

`main/ai.c` do_ai_frame, line 2928 · minor · normal play, 1.5 data · source: [DXX-Rebirth 25e95936d](https://github.com/dxx-rebirth/dxx-rebirth/commit/25e95936d50ffccd94899ce48f7950922e927077)

The third argument of create_n_segment_path is avoid_seg; every other caller passes -1 for 'avoid nothing'. Here the literal 1 (copied from the safety_flag of the create_path_to_player call below it) makes create_path_points mark segment 1 as visited, so when the player is dead and a robot within 30 units picks a random 5 segment path, that path never enters segment 1 of the level unless the robot already stands there; if no path is possible it falls back to -1. Effect is small and limited to the death sequence.

Ours:
```c
if (dist_to_player < F1_0*30)
	create_n_segment_path(obj, 5, 1);
else
	create_path_to_player(obj, 20, 1);
```

Proposed repair:
```c
if (dist_to_player < F1_0*30)
	create_n_segment_path(obj, 5, -1);
```

### C0110. Station robot on a reset path reads Point_segs[-2]

`main/ai.c` do_ai_frame, line 3218 · minor · normal play, 1.5 data · source: [DXX-Rebirth c991f8b10](https://github.com/dxx-rebirth/dxx-rebirth/commit/c991f8b10750326b8ec1b17009deef7121a2b110), [DXX-Retro 49766990e](https://github.com/CDarrow/DXX-Retro/commit/49766990efec1e01a7d941566cdd95b51ed68672)

ai_reset_all_paths sets hide_index = -1 and path_length = 0 for every AI object but leaves ailp->mode alone, so an AIB_STATION robot in AIM_FOLLOW_PATH then evaluates Point_segs[-1+0-1].segnum. In the current binary the 16 bytes before Point_segs belong to Ai_cloak_info, so the read cannot fault, and its only use is anger_level 64/65, which matters only in multiplayer (ai_multiplayer_awareness returns 1 in single player). Not settled: how often Point_segs runs full (ai_reset_all_paths is called only when the free pointer gets within 2*MAX_PATH_LENGTH of the end after garbage collection) in stock levels. Seen in the scripted play test: the address sanitizer reports the read of Point_segs[-2] during normal play of level 1.

Ours:
```c
if (aip->behavior == AIB_STATION)
	if (Point_segs[aip->hide_index + aip->path_length - 1].segnum == aip->hide_segment) {
		anger_level = 64;
```

Proposed repair:
```c
if ((aip->behavior == AIB_STATION) && (aip->hide_index >= 0) && (aip->path_length > 0))
	if (Point_segs[aip->hide_index + aip->path_length - 1].segnum == aip->hide_segment) {
```

### C0116. Damaged savegame: brain robot door side indexes side vertex table out of bounds

`main/ai.c` do_ai_frame, line 3352 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 9fdf6005d](https://github.com/dxx-rebirth/dxx-rebirth/commit/9fdf6005df970cad6fdbb2f545836ccf0ad6f03a)

In the game GOALSIDE is only set together with AIM_OPEN_DOOR from openable_doors_in_segment (0..5), and level files cannot set the mode (init_ai_object resets ailp->mode), so the claim about level data is wrong. A savegame, however, restores Ai_local_info (mode) and the objects (GOALSIDE, a signed byte) raw. With mode AIM_OPEN_DOOR and GOALSIDE e.g. 100, compute_center_point_on_side reads Side_to_verts[100], uses that garbage byte to index sp->verts, and that short to index Vertices; a vertex index up to +-32767 lands up to about 390 KB away, which may fault (guess, not tested).

Ours:
```c
case AIM_OPEN_DOOR: {		// trying to open a door.
	vms_vector	center_point, goal_vector;
	Assert(obj->id == ROBOT_BRAIN);
...
	compute_center_point_on_side(&center_point, &Segments[obj->segnum], aip->GOALSIDE);
```

Proposed repair:
```c
	if ((ubyte)aip->GOALSIDE >= MAX_SIDES_PER_SEGMENT) {
		ailp->mode = AIM_CHASE_OBJECT;
		break;
	}
	compute_center_point_on_side(&center_point, &Segments[obj->segnum], aip->GOALSIDE);
```

### C0106. Damaged savegame AI states index the robot state table out of bounds

`main/ai.c` do_ai_frame, line 3389 · wrong game behaviour · damaged or hostile file · source: [DXX-Rebirth 703b15ec5](https://github.com/dxx-rebirth/dxx-rebirth/commit/703b15ec53f572c3ac1d020613993191641ba326), [DXX-Rebirth 37f3c10dd](https://github.com/dxx-rebirth/dxx-rebirth/commit/37f3c10dd423870a27247bf408b1069427a1521c)

ai_restore_state freads Ai_local_info (player_awareness_type is a signed byte) and Point_segs raw, and state_restore_all_sub freads the objects with ai_info.flags (CURRENT_STATE, GOAL_STATE, signed bytes) raw; nothing checks them, the Asserts before the lookup are compiled out. Ai_transition_table is [4][7][7] bytes, so e.g. GOAL_STATE 100 or player_awareness_type -5 in a damaged save reads up to a few KB outside the table and stores the byte as the new goal state, which is then used as index again (Mike_to_matt_xlate[GOAL_STATE] in do_silly_animation, anim states). Only reads were found on this path. Level files are not affected: init_ai_object resets the states and awareness for every robot at level start. State.c side of the same problem: REPORT.md C0708 (not in BUGS.md/MAP.md).

Ours:
```c
Assert(ailp->player_awareness_type <= AIE_MAX);
Assert(aip->CURRENT_STATE < AIS_MAX);
Assert(aip->GOAL_STATE < AIS_MAX);

if (ailp->player_awareness_type) {
	new_goal_state = Ai_transition_table[ailp->player_awareness_type-1][aip->CURRENT_STATE][aip->GOAL_STATE];
```

Proposed repair:
```c
if (ailp->player_awareness_type) {
	if (((ubyte)(ailp->player_awareness_type-1) < AI_MAX_EVENT) && ((ubyte)aip->CURRENT_STATE < AI_MAX_STATE) && ((ubyte)aip->GOAL_STATE < AI_MAX_STATE))
		new_goal_state = Ai_transition_table[ailp->player_awareness_type-1][aip->CURRENT_STATE][aip->GOAL_STATE];
	else
		new_goal_state = AIS_REST;
(better: clamp the three fields once after loading in state_restore_all_sub)
```

### C0140. Awareness events of the old level wake robots in the next level

`main/ai.c` process_awareness_events, line 3616 · wrong game behaviour · normal play, 1.5 data

Awareness events are queued during object_move_all (robots firing, weapon hits) and processed by do_ai_frame_all later in the same frame. When the level ends during the move (GameLoop returns when Endlevel_sequence starts, and an exit trigger ends the level in the move as well) or the game is left or restored, the queued events stay. Nothing clears Num_awareness_events at level start, so the first do_ai_frame_all of the next level runs pae_aux on the old segment numbers and alerts robots around those segment numbers in the new level (or walks stale segment data above Highest_segment_index).

Ours:
```c
for (i=0; i<Num_awareness_events; i++)
	pae_aux(Awareness_events[i].segnum, Awareness_events[i].type, 1);
...
void init_robots_for_level(void)
{
	Overall_agitation = 0;
}
```

Proposed repair:
```c
void init_robots_for_level(void)
{
	Overall_agitation = 0;
	Num_awareness_events = 0;
}
```

### C0141. Dead robots read New_awareness[-1] every frame

`main/ai.c` set_player_awareness_all, line 3630 · minor · normal play, 1.5 data · source: [DXX-Rebirth a4855dbdb](https://github.com/dxx-rebirth/dxx-rebirth/commit/a4855dbdb378930fe5cecbfa67f7afffa2f0c78a), [DXX-Retro b7f1eaa22](https://github.com/CDarrow/DXX-Retro/commit/b7f1eaa22ca5a79cb55898783e0f3d32411e6a8a)

obj_delete sets type OBJ_NONE and obj_unlink sets segnum = -1, but control_type stays CT_AI. set_player_awareness_all tests only control_type for all slots up to Highest_object_index, so for every killed robot below that index it reads New_awareness[-1], the byte before the array, and if it is larger writes awareness into the free slot's Ai_local_info. The read stays inside the program's data and the written slot is unused (robots dropped by robots inherit it, see C0254 in vg-09), so no visible effect is known.

Ours:
```c
for (i=0; i<=Highest_object_index; i++)
	if (Objects[i].control_type == CT_AI)
		if (New_awareness[Objects[i].segnum] > Ai_local_info[i].player_awareness_type) {
```

Proposed repair:
```c
for (i=0; i<=Highest_object_index; i++)
	if ((Objects[i].control_type == CT_AI) && (Objects[i].type == OBJ_ROBOT))
		if (New_awareness[Objects[i].segnum] > Ai_local_info[i].player_awareness_type) {
```

### C0105. Boss loses its looping presence sound after loading a savegame until it teleports

`main/ai.c` ai_restore_state, line 3799 · wrong sound · savegame · source: [DXX-Rebirth 32286ed4f](https://github.com/dxx-rebirth/dxx-rebirth/commit/32286ed4fc64c54ebd695d731d0955ddeeedfa0a)

SOUND_BOSS_SHARE_SEE is linked to the boss as a looping sound only in teleport_boss (and multibot.c for remote boss actions). Loading a savegame runs StartNewLevelSub -> LoadLevel, whose digi_init_sounds (gameseq.c:697) stops and frees all sound objects, then state_restore_all_sub reads objects and ai_restore_state reads Last_teleport_time etc., but nothing links the boss sound again. So a game saved after the boss has teleported loads with a silent boss until do_boss_stuff teleports it again (next cloak period, at least Boss_teleport_interval later).

Ours:
```c
fread( &Last_teleport_time , sizeof(fix), 1, fp );
...
fread( &Boss_hit_this_frame, sizeof(int), 1, fp );
fread( &Boss_been_hit, sizeof(int), 1, fp );
return 1;
```

Proposed repair:
```c
	fread( &Boss_been_hit, sizeof(int), 1, fp );
	if ((Last_teleport_time != 0) && (Last_teleport_time != Boss_cloak_start_time)) {
		int	i;
		for (i=0; i<=Highest_object_index; i++)
			if ((Objects[i].type == OBJ_ROBOT) && Robot_info[Objects[i].id].boss_flag)
				digi_link_sound_to_object2( SOUND_BOSS_SHARE_SEE, i, 1, F1_0, F1_0*512 );
	}
	return 1;
```

### C0151. Robot path search through a door on an unconnected side writes visited[-1/-2]

`main/aipath.c` create_path_points, line 313 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 3f3120099](https://github.com/dxx-rebirth/dxx-rebirth/commit/3f312009972766bc99b8207d4a5178382b2c1d3d)

WALL_IS_DOORWAY gives no fly flag for children -1 and -2, but ai_door_is_openable() looks only at the wall: for ROBOT_BRAIN or AIB_RUN_FROM robots an unlocked keyless WALL_DOOR on a side whose child is -1 or -2 counts as passable. this_seg is then -1 or -2, visited[this_seg] is read and set to 1 (stack bytes before visited[]), and -1/-2 goes into seg_queue and later into Segments[] via compute_segment_center. Stock levels: door code in wall.c also assumes a real child, so stock doors have one (not checked against the level files). Trigger: a level file with such a door.

Ours:
```c
if ((WALL_IS_DOORWAY(segp, snum) & WID_FLY_FLAG) || (ai_door_is_openable(objp, segp, snum))) {
	int	this_seg = segp->children[snum];

	if (!visited[this_seg]) {
```

Proposed repair:
```c
int	this_seg = segp->children[snum];

if (this_seg < 0)
	continue;
if ((WALL_IS_DOORWAY(segp, snum) & WID_FLY_FLAG) || (ai_door_is_openable(objp, segp, snum))) {
```

### C0147. Path search reads seg_queue[-1] from the stack when nothing was queued

`main/aipath.c` create_path_points, line 330 · minor · normal play, 1.5 data · source: [DXX-Rebirth c298eb435](https://github.com/dxx-rebirth/dxx-rebirth/commit/c298eb4351a30d66418bb3cde45caee627a70df9), [DXX-Rebirth 2196bdae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2196bdae0d0f9cd7fe93dad97efadda63eb5747b), [Chocolate Descent 55580d2f7](https://github.com/InsanityBringer/ChocolateDescent/commit/55580d2f74db58a360ad7fb4b8d89f9bf85ea052)

qtail stays 0 when start_seg == end_seg (station robot calling create_path_to_station in its hide segment from move_object_to_goal, robot in the player's segment) or when the start segment has no passable unvisited side. Then seg_queue[qtail-1] and seg_queue[--qtail] read index -1, stack memory below the array, before the qtail<0 test. With an unreachable goal end_seg is set from that slot and compared with the same slot, so the result is a 1 point path; with start == end the result is -1 with 0 points or a 1 point path depending on the stack content. Callers treat both as path_length < 2, so no gameplay effect was found; it is an out of bounds read on every such call. The parent walk at line 365 always finds its parent and is fine.

Ours:
```c
if (qhead >= qtail) {
	end_seg = seg_queue[qtail-1].end;
	break;
}
...
while (seg_queue[--qtail].end != end_seg)
	if (qtail < 0) {
		return -1;
	}
```

Proposed repair:
```c
if (qhead >= qtail) {
	if (qtail > 0)
		end_seg = seg_queue[qtail-1].end;
	break;
}
...
if (qtail == 0)
	qtail = -1;		//	nothing queued, the path is start_seg alone
else
	while (seg_queue[--qtail].end != end_seg)
		if (qtail <= 0)
			return -1;
```

### C0143. Station robot reads Point_segs[-2] or [-1] after its path is reset

`main/aipath.c` ai_follow_path, line 979 · minor · normal play, 1.5 data · source: DXX-Rebirth, current code

When create_path_to_station() pushes Point_segs_free_ptr past MAX_POINT_SEGS-2*MAX_PATH_LENGTH (2440 of 2500) it calls ai_reset_all_paths(): this robot gets hide_index -1 and path_length 0, so the test reads Point_segs[-2], memory of the global before the array. If create_path_points() itself resets (safety_flag, line 397), path_length is 0 and hide_index the free index after the collection, i.e. 0, so Point_segs[-1] is read. The read value only decides whether the robot goes to AIM_STILL; no write. Open: whether stock levels fill Point_segs that far (collection runs at 1/2 and 3/4 full). Seen in the scripted play test: the address sanitizer reports the read of Point_segs[-2] during normal play of level 1.

Ours:
```c
create_path_to_station(objp, 15);
if (aip->hide_segment != Point_segs[aip->hide_index+aip->path_length-1].segnum) {
```

Proposed repair:
```c
create_path_to_station(objp, 15);
if ((aip->hide_index == -1) || (aip->path_length == 0) ||
    (aip->hide_segment != Point_segs[aip->hide_index+aip->path_length-1].segnum)) {
```

### C0146. Path-following robots turn their velocity faster at high frame rates

`main/aipath.c` ai_path_set_orient_and_vel, line 1098 · wrong game behaviour · high frame rate · source: [DXX-Rebirth 63d2c4a2c](https://github.com/dxx-rebirth/dxx-rebirth/commit/63d2c4a2cfc98000978943f85f0034c360be2bd1)

Every frame half of the normalised goal direction is added to the normalised velocity and the sum is normalised again, with no FrameTime factor. The number of blending steps per second equals the frame rate, so at 150 fps the velocity swings to the goal direction about 5 times as fast as at 30 fps, and on a slow m68k much slower. ai_turn_towards_vector for the orientation is scaled by time; only this velocity blend is not.

Ours:
```c
norm_cur_vel.x += norm_vec_to_goal.x/2;
norm_cur_vel.y += norm_vec_to_goal.y/2;
norm_cur_vel.z += norm_vec_to_goal.z/2;
```

Proposed repair:
```c
fix	scale = fixmul(FrameTime, F1_0*30)/2;	//	1/2 at 30 frames per second

norm_cur_vel.x += fixmul(norm_vec_to_goal.x, scale);
norm_cur_vel.y += fixmul(norm_vec_to_goal.y, scale);
norm_cur_vel.z += fixmul(norm_vec_to_goal.z, scale);
```

### C0145. Matcen robot follows other robots' path points after morphing, can teleport

`main/aipath.c` ai_path_garbage_collect, line 1151 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth, since its first commit](https://github.com/dxx-rebirth/dxx-rebirth/blob/5bdea2b5a41e71a9e5315ed559f1b2021e1c0a98/main/aipath.c)

create_morph_robot() (fuelcen.c:519) gives the new robot a 6 point path, then morph_start() sets control_type to CT_MORPH (morph.c:427) until the morph ends. ai_path_garbage_collect() keeps only paths of CT_AI robots, so a collection during the morph compacts other paths over the robot's range and may move Point_segs_free_ptr below it. After the morph hide_index points at another robot's points: far from the player move_object_to_goal() puts it straight onto them (hop across the level); otherwise it flies toward them, or the check at line 846 resets all robots' paths. ai_reset_all_paths() also skips CT_MORPH. Trigger: a garbage collection (every 256 frames above half full, 16 frames above 3/4) while a matcen robot morphs. Descent 2's original code keeps CT_MORPH paths here.

Ours:
```c
if ((objp->type == OBJ_ROBOT) && (objp->control_type == CT_AI)) {
	ai_static	*aip = &objp->ctype.ai_info;

	if (aip->path_length) {
```

Proposed repair:
```c
if ((objp->type == OBJ_ROBOT) && ((objp->control_type == CT_AI) || (objp->control_type == CT_MORPH))) {
(and the same test in ai_reset_all_paths)
```

### C0153. More than 100 command line arguments overwrite globals after Args[]

`main/args.c` InitArgs, line 87 · memory or data corruption · damaged or hostile file · source: DXX-Rebirth, current code, DXX-Redux, current code

Args[] holds 100 pointers and InitArgs stores one strdup() per argv entry with no limit. Starting the game with 100 or more arguments (argc > 100) writes pointers past Args into whatever globals the linker puts after it. Trigger is the command line, not a file; 'badfile' stands for hostile input here.

Ours:
```c
char * Args[100];
...
for (i=0; i<argc; i++ )	{
	Args[Num_args++] = strdup( argv[i] );
}
```

Proposed repair:
```c
#define MAX_ARGS 100
char * Args[MAX_ARGS];
...
for (i=0; i<argc && Num_args<MAX_ARGS; i++ )	{
```

### C0155. Automap reads sides[-1] and a wild Walls[] entry for a door not linked back

`main/automap.c` add_segment_edges, line 1041 · crash or hang · damaged or hostile file · source: [DXX-Rebirth e7fd31e3a](https://github.com/dxx-rebirth/dxx-rebirth/commit/e7fd31e3a6dd5c2d5af4353698376c1fa0bd6a20)

For a keyless, non-hidden WALL_DOOR the code asks find_connect_side() for the side of the neighbour that leads back. It returns -1 when the neighbour does not list this segment (broken level), and for child -2 Segments[-2] is passed. sides[-1].wall_num then reads bytes of the previous segment, and Walls[] is indexed with that arbitrary short (up to about 32767 entries away), which can fault. Also Walls[-1] is read when the other side has no wall. Reached each time the automap is built with such a segment visited. Stock levels have consistent links (wall.c relies on the same).

Ours:
```c
int connected_side = find_connect_side(seg, &Segments[connected_seg]);
int	keytype = Walls[Segments[connected_seg].sides[connected_side].wall_num].keys;
```

Proposed repair:
```c
if (connected_seg >= 0) {
	int connected_side = find_connect_side(seg, &Segments[connected_seg]);
	int	cwall = (connected_side == -1) ? -1 : Segments[connected_seg].sides[connected_side].wall_num;
	int	keytype = (cwall == -1) ? KEY_NONE : Walls[cwall].keys;
```

### C0161. Damaged pig with too many polygon models overflows Polygon_models[85]

`main/bm.c` bm_read_all, line 151 · memory or data corruption · damaged or hostile file · source: [Chocolate Descent 5692b3b04](https://github.com/InsanityBringer/ChocolateDescent/commit/5692b3b048ed811d19692eac4de3b7d264515a9f)

N_polygon_models is read from descent.pig and used as the element count of the cfread into Polygon_models[MAX_POLYGON_MODELS] (85) and as loop bound for the model data. A value above 85 writes past the array. model_data_size also comes from the file; a failed malloc is only checked by an Assert that is compiled out, so cfread writes through NULL. The other counts and indices read here are not checked either.

Ours:
```c
cfread( &N_polygon_models, sizeof(int), 1, fp );
cfread( Polygon_models, sizeof(polymodel), N_polygon_models, fp );

for (i=0; i<N_polygon_models; i++ )	{
	Polygon_models[i].model_data = malloc(Polygon_models[i].model_data_size);
	Assert( Polygon_models[i].model_data != NULL );
```

Proposed repair:
```c
cfread( &N_polygon_models, sizeof(int), 1, fp );
if (N_polygon_models < 0 || N_polygon_models > MAX_POLYGON_MODELS)
	Error("Too many polymodels in piggy file!");
...
if (Polygon_models[i].model_data == NULL)
	Error("Not enough memory for polygon models");
```

### C0162. Reactor gun count from the pig not limited to the 4 gun arrays

`main/bm.c` bm_read_all, line 182 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 6c37041a4](https://github.com/dxx-rebirth/dxx-rebirth/commit/6c37041a4866a5080107ed72f4108bc547ce7e2d)

N_controlcen_guns is read as a raw int; the arrays it indexes (controlcen_gun_points/dirs, Gun_pos, Gun_dir in cntrlcen.c) have MAX_CONTROLCEN_GUNS = 4 entries. A larger value makes init_controlcen_for_level() write Gun_pos/Gun_dir past their end and calc_best_gun() read past them.

Ours:
```c
cfread( &N_controlcen_guns, sizeof(int), 1, fp );
cfread( controlcen_gun_points, sizeof(vms_vector), MAX_CONTROLCEN_GUNS, fp );
```

Proposed repair:
```c
cfread( &N_controlcen_guns, sizeof(int), 1, fp );
if (N_controlcen_guns < 0 || N_controlcen_guns > MAX_CONTROLCEN_GUNS)
	N_controlcen_guns = MAX_CONTROLCEN_GUNS;
```

### C0168. Level without reactor and boss writes shields into Objects[-1]

`main/cntrlcen.c` init_controlcen_for_level, line 388 · memory or data corruption · third-party levels or missions · source: [Chocolate Descent 1e653e5c2](https://github.com/InsanityBringer/ChocolateDescent/commit/1e653e5c2bc9e30ba780d2c5f67a6d3fc0acd789)

The early return for a missing reactor is inside #ifndef NDEBUG and our build defines NDEBUG. With cntrlcen_objnum == -1 and no boss (or a boss in a multiplayer game without robots) the else branch runs: gun points are computed from Objects[-1], Objects[-1].shields is written (4 bytes of the global before Objects) and Control_center_present becomes 1. Trigger: a custom level without reactor object, e.g. one left through an exit trigger. Also, a boss level without reactor object leaves Control_center_present at the previous level's value (first branch does nothing).

Ours:
```c
} else {
	//	Compute all gun positions.
	objp = &Objects[cntrlcen_objnum];
	for (i=0; i<N_controlcen_guns; i++)
		calc_controlcen_gun_point(&Gun_pos[i], &Gun_dir[i], objp, i);
	Control_center_present = 1;
	...
	objp->shields = F1_0*200 + (F1_0*200/4) * Current_level_num;
```

Proposed repair:
```c
if (cntrlcen_objnum == -1) {
	Control_center_present = 0;
} else if ( (boss_objnum != -1) && !((Game_mode & GM_MULTI) && !(Game_mode & GM_MULTI_ROBOTS)) ) {
	...
} else {
```

### C0186. Level side texture number of 800 or more indexes TmapInfo and Textures out of bounds

`main/collide.c` check_effect_blowup, line 768 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b86072941](https://github.com/dxx-rebirth/dxx-rebirth/commit/b860729412886c9997264208f9f5cb8534db2ea5)

gamemine.c:376-382 stores tmap_num (up to 0x7fff) and tmap_num2 (any short) from the level file without a range check. check_effect_blowup uses tmap_num2&0x3fff (up to 16383) as index into TmapInfo[800] and Textures[800]; collide_player_and_wall, scrape_object_on_wall and collide_weapon_and_wall index TmapInfo with tmap_num. The renderer reads the same values first (see the render_face and check_transparency findings), so a check at load covers all of them. Trigger: an RDL with a side texture number >= 800.

Ours:
```c
if ((tm=seg->sides[side].tmap_num2) != 0)
	if ((ec=TmapInfo[tm&0x3fff].eclip_num)!=-1)
...
		grs_bitmap *bm = &GameBitmaps[Textures[tm&0x3fff].index];
```

Proposed repair:
```c
in gamemine.c after reading the side:
if (Segments[segnum].sides[sidenum].tmap_num >= NumTextures)
	Segments[segnum].sides[sidenum].tmap_num = 0;
if ((Segments[segnum].sides[sidenum].tmap_num2 & 0x3fff) >= NumTextures)
	Segments[segnum].sides[sidenum].tmap_num2 = 0;
```

### C0185. Damaged descent.pig: texture effect number indexes Effects[] out of bounds

`main/collide.c` check_effect_blowup, line 769 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 07afa9fcd](https://github.com/dxx-rebirth/dxx-rebirth/commit/07afa9fcd735f0077e9e35437ff610e80b61765e)

bm_read_all (bm.c:124) reads TmapInfo[] raw from the pig without checking eclip_num. check_effect_blowup only compares it with -1 and then reads Effects[ec] (MAX_EFFECTS 60) and Effects[Effects[ec].dest_eclip]; any other value outside 0..Num_effects-1 reads outside the array, and the values read are used as bitmap, vclip and sound numbers. The same unchecked use is in gameseq.c set_sound_sources and network.c. Trigger: a pig whose tmap_info record has eclip_num < -1 or >= 60.

Ours:
```c
if ((ec=TmapInfo[tm&0x3fff].eclip_num)!=-1)
	if ((db=Effects[ec].dest_bm_num)!=-1 && !(Effects[ec].flags&EF_ONE_SHOT)) {
```

Proposed repair:
```c
in bm_read_all after reading TmapInfo:
for (i=0; i<MAX_TEXTURES; i++)
	if (TmapInfo[i].eclip_num < -1 || TmapInfo[i].eclip_num >= MAX_EFFECTS)
		TmapInfo[i].eclip_num = -1;
(likewise Effects[i].dest_eclip after reading Effects)
```

### C0210. descent.cfg line without value or made only of '=' crashes the game at start

`main/config.c` ReadConfigFile, line 160 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 681a6b3a9](https://github.com/dxx-rebirth/dxx-rebirth/commit/681a6b3a9dd38cf8a2c5cdfdd72f63f16617244b)

strtok skips leading '=' and returns NULL when nothing else is left, so a line consisting only of '=' (e.g. last line '=' without newline) gives token NULL and strcmp(NULL,...) faults. A known key with nothing after '=' and no newline (last line 'LastPlayer=' or 'DigiVolume=' at end of file) gives value NULL, which goes to strtol or strncpy and faults. Our own WriteConfigFile always writes a newline, so only a hand-edited or truncated descent.cfg triggers it.

Ours:
```c
token = strtok(ptr, "=");
value = strtok(NULL, "=");
if (!strcmp(token, digi_volume_str))
	Config_digi_volume = strtol(value, NULL, 10);
```

Proposed repair:
```c
token = strtok(ptr, "=");
value = strtok(NULL, "=");
if (token == NULL || value == NULL)
	continue;
```

### C0212. Out of range detail values in descent.cfg index the detail tables out of bounds

`main/config.c` ReadConfigFile, line 172 · minor · damaged or hostile file · source: DXX-Rebirth, current code

DetailLevel and the six custom values are taken from descent.cfg without a range check. A negative DetailLevel goes to set_detail_level_parameters (inferno.c) and reads Render_depths[] and the other 5-entry byte tables before their start; DetailLevel=5 with custom values above 4 makes set_custom_detail_vars read past them. The values read are neighbouring static bytes, so render depth, debris and model detail limits become garbage; digi_set_max_channels clamps its value and newmenu clamps the default item, so no crash was found.

Ours:
```c
Detail_level = strtol(value, NULL, 10);
if (Detail_level == NUM_DETAIL_LEVELS-1) {
...
	Wall_render_depth = wrd;
	Debris_amount = da;
	SoundChannels = sc;
	set_custom_detail_vars();
```

Proposed repair:
```c
Detail_level = strtol(value, NULL, 10);
if (Detail_level < 0 || Detail_level >= NUM_DETAIL_LEVELS)
	Detail_level = NUM_DETAIL_LEVELS-2;
...
if (count == 7 && oc>=0 && oc<NDL && od>=0 && od<NDL && wd>=0 && wd<NDL
    && wrd>=0 && wrd<NDL && da>=0 && da<NDL && sc>=0 && sc<NDL) {
```

### C0213. CRLF descent.cfg from the DOS game: last pilot and mission are not preselected

`main/config.c` ReadConfigFile, line 200 · minor · older or shareware data · source: [DXX-Rebirth 3bf16e57d](https://github.com/dxx-rebirth/dxx-rebirth/commit/3bf16e57dc6c263db8c2f197b5abdecf016766ea)

The DOS game wrote descent.cfg in text mode, so its lines end in CR LF. On Linux fopen "rt" keeps the CR and only '\n' is cut, so config_last_player becomes "NAME\r" (if the name is shorter than 8 characters) and config_last_mission gets a trailing CR. The pilot list then does not find the last pilot and stricmp in the mission menus does not match the last mission; the first entry is preselected instead. Numeric values are unaffected (strtol and sscanf stop at CR). Trigger: a descent.cfg shared with or copied from the DOS version.

Ours:
```c
strncpy( config_last_player, value, CALLSIGN_LEN );
p = strchr( config_last_player, '\n');
if ( p ) *p = 0;
```

Proposed repair:
```c
strncpy( config_last_player, value, CALLSIGN_LEN );
p = strpbrk( config_last_player, "\r\n");
if ( p ) *p = 0;
(same for config_last_mission)
```

### C0214. Option -volume, -text, -piggy or -socket given last on the command line crashes

`main/config.c` ReadConfigFile, line 218 · crash or hang · damaged or hostile file · source: [DXX-Rebirth f1f4bb9db](https://github.com/dxx-rebirth/dxx-rebirth/commit/f1f4bb9db6ed65d028ff089e116af940fad6963d)

Args[] is a zero-initialised global of 100 pointers filled with argc entries, so Args[Num_args] is NULL. When the option is the last argument, Args[i+1] is NULL: atoi(NULL) in ReadConfigFile and inferno.c (-socket), cfopen(NULL) in load_text (text.c:115, -text) and piggy_init (piggy.c:612, -piggy) fault. Trigger is a mistyped command line, not data. Separately, InitArgs writes past Args[100] with more than 100 arguments.

Ours:
```c
i = FindArg( "-volume" );
if ( i > 0 )	{
	i = atoi( Args[i+1] );
```

Proposed repair:
```c
if ( i > 0 && i+1 < Num_args )	{
	i = atoi( Args[i+1] );
(text.c, piggy.c, inferno.c: add the same i+1 < Num_args test)
```

### C0221. Missing stars.pcx: credits return with three fonts leaked and the credits palette active

`main/credits.c` credits_show, line 230 · wrong drawing · damaged or hostile file · source: [DXX-Rebirth 2ded2b2d0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2ded2b2d0c31c6d1762b3a5107bb134675edad75)

gr_use_palette_table("credits.256") and three gr_init_font calls (each mallocs the font) run before stars.pcx is read. If pcx_read_bitmap fails, the function only closes the file and returns: the fonts are never freed (again on every later try), the palette was faded out by the menu caller and is not faded back in, and credits.256 with its fade table stays loaded instead of palette.256, so the menus are drawn with the credits palette. The stock hog contains stars.pcx.

Ours:
```c
gr_use_palette_table( "credits.256" );
header_font = gr_init_font( "font1-1.fnt" );
title_font = gr_init_font( "font2-3.fnt" );
names_font = gr_init_font( "font2-2.fnt" );
...
if (pcx_error != PCX_ERROR_NONE)		{
	cfclose(file);
	return;
}
```

Proposed repair:
```c
if (pcx_error != PCX_ERROR_NONE)		{
	gr_close_font(header_font);
	gr_close_font(title_font);
	gr_close_font(names_font);
	gr_use_palette_table( "palette.256" );
	cfclose(file);
	return;
}
```

### C0218. Empty decoded line in credits.txb makes the decode loop overwrite the stack

`main/credits.c` credits_show, line 256 · crash or hang · damaged or hostile file · source: [DXX-Rebirth d9e23370f](https://github.com/dxx-rebirth/dxx-rebirth/commit/d9e23370f9046ce14be9bcc11f27a7434a804262), [DXX-Rebirth 1d3395cad](https://github.com/dxx-rebirth/dxx-rebirth/commit/1d3395cad167f88d41839b1e18da44d70b4b9304)

strlen() returns size_t, so for a line whose first byte is 0 strlen()-1 is 0xFFFFFFFF and i < that is true for every int i (after INT_MAX, -fwrapv makes i negative, which converts to a huge unsigned value). The loop rotates and xors bytes from buffer[buffer_line] onward through the stack until it faults. cfgets returns such a line when the raw file has a 0 byte at the start of a line (the encoding of character 0xA7). The stock credits.txb (the 1.5 hog has no credits.tex, so this path is used) has no 0 byte; a damaged or edited file triggers it.

Ours:
```c
for (i = 0; i < strlen(buffer[buffer_line]) - 1; i++) {
	encode_rotate_left(&(buffer[buffer_line][i]));
	buffer[buffer_line][i] ^= BITMAP_TBL_XOR;
	encode_rotate_left(&(buffer[buffer_line][i]));
}
```

Proposed repair:
```c
for (i = 0; i < (int)strlen(buffer[buffer_line]) - 1; i++) {
```

### C0222. A '%' in a credits line is used as printf format: garbage text or crash

`main/credits.c` credits_show, line 308 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b5b72b3ae](https://github.com/dxx-rebirth/dxx-rebirth/commit/b5b72b3ae32a7105e5645fdbcbe802893b8b5da2)

Each credits line is passed as the format string of gr_printf, which runs vsprintf into a 1000 byte stack buffer with no arguments. '%s' or '%n' in the text reads or writes through stack garbage. The decoded stock credits.txb contains no '%' (checked); only an edited credits.tex/txb (a loose file in the game folder is opened before the hog) triggers it.

Ours:
```c
gr_printf( (160-w)/2, y, s );
...
gr_printf( 160+((160-w)/2), y, &tempp[1] );
...
gr_printf( 0x8000, y, s );
```

Proposed repair:
```c
gr_string( (160-w)/2, y, s );
...
gr_string( 160+((160-w)/2), y, &tempp[1] );
...
gr_string( 0x8000, y, s );
```

### C0223. Effect clip with frame time 0 in the pig freezes the game in an endless loop

`main/effects.c` do_special_effects, line 163 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 096a678ff](https://github.com/dxx-rebirth/dxx-rebirth/commit/096a678ff759dd19f5a1d50036931926f17944e1)

Effects[] comes unchecked from descent.pig (bm_read_all). For an animated effect whose vc.frame_time is 0 or negative, time_left goes below 0 after the first frame and adding frame_time never brings it back, so the while loop never ends. The stock pigs have positive frame times, so only a damaged or modified pig triggers it.

Ours:
```c
ec->time_left -= FrameTime;

while (ec->time_left < 0) {

	ec->time_left += ec->vc.frame_time;
```

Proposed repair:
```c
if (ec->vc.frame_time <= 0)
	continue;

ec->time_left -= FrameTime;
```

### C0238. Demo recorded leaving a level in rear view keeps rear view on in the next level

`main/endlevel.c` start_endlevel_sequence, line 411 · wrong drawing · demo file · source: [DXX-Rebirth e2607aaff](https://github.com/dxx-rebirth/dxx-rebirth/commit/e2607aaff139de29cbf9a683bcf8eeed6866f023)

start_endlevel_sequence sets Newdemo_state to ND_STATE_PAUSED before reset_rear_view(), and reset_rear_view writes ND_EVENT_RESTORE_REARVIEW only while the state is ND_STATE_RECORDING. If the player touches the exit with rear view on, the demo has no restore event. On playback ND_EVENT_NEW_LEVEL only calls LoadLevel (StartLevel, which also calls reset_rear_view, is not run), so Rear_view and the rear cockpit stay on in the next level until a rear view event happens to be recorded.

Ours:
```c
if (Newdemo_state == ND_STATE_RECORDING)		// stop demo recording
	Newdemo_state = ND_STATE_PAUSED;
...
reset_rear_view();		//turn off rear view if set
```

Proposed repair:
```c
if (Newdemo_state != ND_STATE_PLAYBACK && !Player_is_dead)
	reset_rear_view();		//before demo recording is paused

if (Newdemo_state == ND_STATE_RECORDING)		// stop demo recording
	Newdemo_state = ND_STATE_PAUSED;
```

### C0239. Exit tunnel walk reads Segments[-2] or hangs in levels with a short or odd tunnel

`main/endlevel.c` start_endlevel_sequence, line 448 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 0104f4f93](https://github.com/dxx-rebirth/dxx-rebirth/commit/0104f4f93861c65fc043b8fa64ebbf2fd4135a3c), [DXX-Rebirth 29c3551fa](https://github.com/dxx-rebirth/dxx-rebirth/commit/29c3551fa9aaa83e46250077639cbefe5ed07a7f)

The exit trigger fires after physics moved the player through the door, so ConsoleObject is already in the first tunnel segment and find_exit_side picks the forward side. If that segment is the exit segment (a one-segment tunnel), segnum is -2 and the do loop calls matt_find_connect_side(-2) and Segments[-2].children, reading before the array; entry_side -1 gives Side_opposite[-1], and the garbage child index then reads Segments[garbage] far away (likely a fault, a guess) or ends the loop at random. A tunnel without a back link has the same Side_opposite[-1] read, and a ring of segments connected through opposite sides with no -2 or -1 makes the loop endless. Stock tunnels are long enough; custom levels trigger it.

Ours:
```c
segnum = Segments[old_segnum].children[exit_side];
tunnel_length = 0;
do {
	entry_side = matt_find_connect_side(segnum,old_segnum);
	exit_side = Side_opposite[entry_side];
	old_segnum = segnum;
	segnum = Segments[segnum].children[exit_side];
	tunnel_length++;
} while (segnum >= 0);
```

Proposed repair:
```c
tunnel_length = 0;
while (segnum >= 0 && tunnel_length <= Highest_segment_index) {
	entry_side = matt_find_connect_side(segnum,old_segnum);
	if (entry_side == -1) { segnum = -1; break; }
	exit_side = Side_opposite[entry_side];
	old_segnum = segnum;
	segnum = Segments[segnum].children[exit_side];
	tunnel_length++;
}
if (segnum != -2 || tunnel_length == 0) { PlayerFinishedLevel(0); return; }
```

### C0225. Every exit flythrough reads Segments[-2] and wild vertices in the exit segment

`main/endlevel.c` do_endlevel_flythrough, line 1376 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth eac771f01](https://github.com/dxx-rebirth/dxx-rebirth/commit/eac771f01e254353a4fcce4af67597d38d1948f7), [Chocolate Descent f3dbcf452](https://github.com/InsanityBringer/ChocolateDescent/commit/f3dbcf45285ab0f4b008d59ea3c2e26968951068)

When the player (and later the camera) enters exit_segnum, matt_find_connect_side finds the entry side and the opposite side is the one whose child is -2. The test only calls find_exit_side for -1, so compute_segment_center is called on Segments[-2], memory before the array, and uses its 8 garbage shorts as indexes into Vertices[] (up to 32767*12 bytes either way). The result sets headvec and the target orientation for the last segment. Whether the wild Vertices read can fault depends on what the linker puts before Segments (not checked); otherwise the ship or camera turns toward a garbage direction in that segment.

Ours:
```c
compute_segment_center(&curcenter,pseg);
compute_segment_center(&nextcenter,&Segments[pseg->children[exit_side]]);
vm_vec_sub(&flydata->headvec,&nextcenter,&curcenter);
```

Proposed repair:
```c
compute_segment_center(&curcenter,pseg);
if (pseg->children[exit_side] == -2)
	nextcenter = dest_point;
else
	compute_segment_center(&nextcenter,&Segments[pseg->children[exit_side]]);
vm_vec_sub(&flydata->headvec,&nextcenter,&curcenter);
```

### C0232. Empty decoded line in a level .txb makes the decode loop overwrite the stack

`main/endlevel.c` load_endlevel_data, line 1562 · crash or hang · damaged or hostile file · source: [DXX-Rebirth d9e23370f](https://github.com/dxx-rebirth/dxx-rebirth/commit/d9e23370f9046ce14be9bcc11f27a7434a804262)

Same size_t wrap as in credits_show: a line whose first raw byte is 0 has strlen 0, strlen(line)-1 is 0xFFFFFFFF, and the loop rotates and xors bytes past the 80 byte line[] through the stack until it faults. The loop also assumes the last character is '\n'; a line longer than 79 characters is split by cfgets and its last character is left undecoded. The stock level*.txb files decode cleanly (checked); a damaged or custom .txb triggers it.

Ours:
```c
for (i = 0; i < strlen(line) - 1; i++) {
	encode_rotate_left(&(line[i]));
	line[i] = line[i] ^ BITMAP_TBL_XOR;
	encode_rotate_left(&(line[i]));
}
```

Proposed repair:
```c
for (i = 0; i < (int)strlen(line) - 1; i++) {
```

### C0234. Missing terrain or planet bitmap of a custom mission ends the game instead of skipping exit

`main/endlevel.c` load_endlevel_data, line 1591 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 6dc900f51](https://github.com/dxx-rebirth/dxx-rebirth/commit/6dc900f51d90cb33e95f99d0b880091b5ad4ec0f)

A terrain or satellite IFF named in a level's .END/.TXB that is missing or unreadable makes iff_read_bitmap fail, and the code calls Error(), which exits the program when the level loads. The exit sequence is optional (endlevel_data_loaded = 0 already makes start_endlevel_sequence skip it), so the level could be played without it.

Ours:
```c
iff_error = iff_read_bitmap(p,&terrain_bm_instance,BM_LINEAR,pal);
if (iff_error != IFF_NO_ERROR) {
	mprintf((1, "File %s - IFF error: %s",p,iff_errormsg(iff_error)));
	Error("File %s - IFF error: %s",p,iff_errormsg(iff_error));
}
```

Proposed repair:
```c
if (iff_error != IFF_NO_ERROR) {
	mprintf((1, "File %s - IFF error: %s",p,iff_errormsg(iff_error)));
	endlevel_data_loaded = 0;
	cfclose(ifile);
	return;
}
(same for the satellite bitmap)
```

### C0236. Incomplete .END/.TXB file still enables the exit sequence with null bitmaps

`main/endlevel.c` load_endlevel_data, line 1667 · crash or hang · third-party levels or missions · source: Chocolate Descent, current code

Assert(var == NUM_VARS) compiles to nothing, so a file with fewer than 8 data lines still sets endlevel_data_loaded = 1. If it stops before line 5 and no earlier level loaded a planet, satellite_bitmap is NULL and is passed to g3_draw_rod_tmap; before line 2 height_array may be NULL or stale from another level. head/pitch also stay uninitialised when sscanf finds no numbers (garbage angles only).

Ours:
```c
Assert(var == NUM_VARS);
...
cfclose(ifile);

endlevel_data_loaded = 1;
```

Proposed repair:
```c
if (var != NUM_VARS) {		//incomplete file, no exit sequence
	cfclose(ifile);
	return;
}
```

### C0258. Exploding wall reads Objects[-1] to decide whether robots are damaged

`main/fireball.c` object_create_explosion_sub, line 184 · minor · normal play, 1.5 data · source: [DXX-Rebirth 22316fa5d](https://github.com/dxx-rebirth/dxx-rebirth/commit/22316fa5d6dbe232e22b88aa941a37c1ee029674), [DXX-Rebirth bfeddc350](https://github.com/dxx-rebirth/dxx-rebirth/commit/bfeddc35014ecde01d2e3ee3e3589669e704b6f0)

do_exploding_wall_frame calls object_create_badass_explosion with parent -1 and damage 4 for every fourth fireball. For each robot in the object list the test reads Objects[parent].type and .id, i.e. Objects[-1], memory before the array. Robots are skipped only if those garbage bytes happen to equal OBJ_ROBOT and the robot's id. Stock 1.5 data has exploding wall clips (wall01, door24). The player and reactor branches already handle parent -1.

Ours:
```c
if ( (obj0p->type == OBJ_CNTRLCEN) || (obj0p->type==OBJ_PLAYER) || ((obj0p->type==OBJ_ROBOT) && ((Objects[parent].type != OBJ_ROBOT) || (Objects[parent].id != obj0p->id)))) {
```

Proposed repair:
```c
if ( (obj0p->type == OBJ_CNTRLCEN) || (obj0p->type==OBJ_PLAYER) || ((obj0p->type==OBJ_ROBOT) && ((parent < 0) || (Objects[parent].type != OBJ_ROBOT) || (Objects[parent].id != obj0p->id)))) {
```

### C0262. Net drop path search follows an openable wall without a child segment

`main/fireball.c` pick_connected_segment, line 459 · memory or data corruption · multiplayer (not reachable now) · source: [DXX-Rebirth c298eb435](https://github.com/dxx-rebirth/dxx-rebirth/commit/c298eb4351a30d66418bb3cde45caee627a70df9)

The condition accepts door_is_openable_by_player (any wall that is not a locked door or WALL_CLOSED) without testing the child, so a wall on a side with children -1 or -2 makes visited[] and depth[] (stack arrays) be written at a negative index and the negative number is queued; the queue check at line 474 then returns -1. Only caller is choose_drop_segment (multiplayer). C0262's point about glibc rand does not apply: our rand() is 15 bit, so ind1/ind2 stay 0..5.

Ours:
```c
if (((wall_num == -1) && (segp->children[snrand] > -1)) || door_is_openable_by_player(segp, snrand)) {
	if (visited[segp->children[snrand]] == 0) {
		seg_queue[head++] = segp->children[snrand];
		visited[segp->children[snrand]] = 1;
```

Proposed repair:
```c
if (((wall_num == -1) || door_is_openable_by_player(segp, snrand)) && IS_CHILD(segp->children[snrand])) {
```

### C0244. Net powerup drop reads Segments[-1].special when no segment is found

`main/fireball.c` choose_drop_segment, line 516 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth abb2c08af](https://github.com/dxx-rebirth/dxx-rebirth/commit/abb2c08af35f2cb78ed1d4fdc484e3f1a65a97b7), [DXX-Rebirth edccaa91f](https://github.com/dxx-rebirth/dxx-rebirth/commit/edccaa91f69e9376c3d88847111bd2efec1ffe57), [DXX-Redux a9ee22e77](https://github.com/dxx-redux/dxx-redux/commit/a9ee22e77e10ad7d271ea3a6e9f5a39cee59e799)

pick_connected_segment returns -1 when the queue runs empty before the wanted depth or the queue is trashed (line 476, 482). choose_drop_segment indexes Segments[segnum].special before testing for -1. The read is of memory before Segments; whatever it holds, segnum stays -1 (or is set to -1), so the loop just continues. Only reached from maybe_drop_net_powerup in non-cooperative multiplayer.

Ours:
```c
segnum = pick_connected_segment(&Objects[Players[pnum].objnum], cur_drop_depth);
if (Segments[segnum].special == SEGMENT_IS_CONTROLCEN)
	segnum = -1;
```

Proposed repair:
```c
segnum = pick_connected_segment(&Objects[Players[pnum].objnum], cur_drop_depth);
if ((segnum != -1) && (Segments[segnum].special == SEGMENT_IS_CONTROLCEN))
	segnum = -1;
```

### C0261. Robot dropping a weapon at the exit walks the object list of Segments[-2]

`main/fireball.c` object_nearby_aux, line 607 · crash or hang · normal play, 1.5 data

The recursion skips only children == -1, but the exit side of every D1 level has children == -2 (endlevel.c:1677). When a robot dies in the exit segment or a segment next to it and drops a cloak, or a vulcan/spread/plasma/fusion/quad the player does not have, maybe_replace_powerup_with_energy calls weapon_nearby (depth 3) and segment_contains_object(-2) passes its -1 test, reads Segments[-2].objects (memory before Segments) and follows Objects[garbage].next until it meets -1: an out of range read, or an endless loop if the garbage chain cycles. If the robot is in the exit segment itself, the garbage Segments[-2].children are also recursed into with depth 1, reading Segments[garbage].objects.

Ours:
```c
int	seg2 = Segments[segnum].children[i];

if (seg2 != -1)
	if (object_nearby_aux(seg2, object_type, object_id, depth-1))
		return 1;
```

Proposed repair:
```c
if (IS_CHILD(seg2))
	if (object_nearby_aux(seg2, object_type, object_id, depth-1))
		return 1;
```

### C0255. Level object with a bad contained id indexes Powerup_info/Robot_info out of range

`main/fireball.c` object_create_egg, line 756 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 639c6b928](https://github.com/dxx-rebirth/dxx-rebirth/commit/639c6b92868d5f410a986ae85b80635f9f13def7)

contains_type/id/count are read with read_byte from the level (gamesave.c:653-655) and never checked. contains_id is a signed byte, so values below 0 or at least MAX_POWERUP_TYPES (29) / MAX_ROBOT_TYPES (30) index Powerup_info[] or Robot_info[] out of range; the created object then carries that id, and Powerup_info[obj->id].vclip_num indexes Vclip[] with garbage. An unknown contains_type with a count above 0 only ends the game through Error(), which is a clean exit.

Ours:
```c
objnum = obj_create( objp->contains_type, objp->contains_id, objp->segnum, &new_pos, &vmd_identity_matrix, Powerup_info[objp->contains_id].size, CT_POWERUP, MT_PHYSICS, RT_POWERUP);
```

Proposed repair:
```c
In read_object (gamesave.c) after reading the three bytes:
if ((obj->contains_type == OBJ_POWERUP && (obj->contains_id < 0 || obj->contains_id >= N_powerup_types)) ||
    (obj->contains_type == OBJ_ROBOT && (obj->contains_id < 0 || obj->contains_id >= N_robot_types)))
	obj->contains_count = 0;
```

### C0251. Robots dropped by robots get the collision radius of robot 1

`main/fireball.c` object_create_egg, line 830 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth d7249052a](https://github.com/dxx-rebirth/dxx-rebirth/commit/d7249052acebc884bf69de7c2a4bbb16677c2596)

The size argument is Polygon_models[Robot_info[ObjId[objp->contains_type]].model_num].rad. ObjId is the editor object table, indexed here by the object type OBJ_ROBOT (2). In the 1.5 descent.pig ObjId[2] is 1, so every dropped robot gets the radius of robot 1's model 2 (5.63) whatever its own model is. Stock case: robot 2 contains up to 4 robots of id 14 (probability 12/16), whose model 22 has radius 3.47, so they collide as a much larger object.

Ours:
```c
objnum = obj_create(OBJ_ROBOT, objp->contains_id, objp->segnum, &new_pos, &vmd_identity_matrix, Polygon_models[Robot_info[ObjId[objp->contains_type]].model_num].rad, CT_AI, MT_PHYSICS, RT_POLYOBJ);
```

Proposed repair:
```c
objnum = obj_create(OBJ_ROBOT, objp->contains_id, objp->segnum, &new_pos, &vmd_identity_matrix, Polygon_models[Robot_info[objp->contains_id].model_num].rad, CT_AI, MT_PHYSICS, RT_POLYOBJ);
```

### C0256. Robots dropped by robots are not counted, so matcens exceed their robot limit

`main/fireball.c` object_create_egg, line 830 · minor · normal play, 1.5 data · source: [DXX-Rebirth c6770c3dd](https://github.com/dxx-rebirth/dxx-rebirth/commit/c6770c3dde4cc301760dbddf434ee35a9b2ff644)

num_robots_level is set from count_number_of_robots at level start and raised for matcen and boss gate robots, but not for robots created by object_create_egg; killing one still raises num_kills_level (collide.c:1259). robotmaker_proc (fuelcen.c:587) estimates living robots as num_robots_level - num_kills_level, so every killed egg robot lowers the estimate by one more than it should and matcens may produce beyond Gamesave_num_org_robots + 15. Stock: robot 2 drops up to 4 robots of id 14. D1 shows no kill ratio, so the limit is the only consequence found.

Ours:
```c
objnum = obj_create(OBJ_ROBOT, objp->contains_id, objp->segnum, &new_pos, &vmd_identity_matrix, ...);
...
if ( objnum < 0 ) {
	...
	return objnum;
}
```

Proposed repair:
```c
after the objnum < 0 test in the OBJ_ROBOT case:
Players[Player_num].num_robots_level++;
Players[Player_num].num_robots_total++;
```

### C0257. Robot egg in multiplayer writes past Net_create_objnums

`main/fireball.c` object_create_egg, line 843 · memory or data corruption · multiplayer (not reachable now)

The OBJ_ROBOT case stores into Net_create_objnums[Net_create_loc++] (20 entries, multi.c:111) without the MAX_NET_CREATE_OBJECTS test the powerup case has. contains_count is a level byte (up to 127), so a robot containing more than 20 robots, or several drops without Net_create_loc being reset, writes past the array. Multiplayer only.

Ours:
```c
#ifdef NETWORK
if (Game_mode & GM_MULTI)
{
	Net_create_objnums[Net_create_loc++] = objnum;
}
#endif
```

Proposed repair:
```c
#ifdef NETWORK
if (Game_mode & GM_MULTI)
{
	if (Net_create_loc >= MAX_NET_CREATE_OBJECTS)
		return objnum;
	Net_create_objnums[Net_create_loc++] = objnum;
}
#endif
(test before obj_create, as the powerup case does, to avoid an untracked object)
```

### C0254. Robots dropped by robots start with the AI state of the slot's previous object

`main/fireball.c` object_create_egg, line 865 · wrong game behaviour · normal play, 1.5 data · source: DXX-Rebirth, current code

obj_create clears the object but not Ai_local_info[objnum], and the OBJ_ROBOT case of object_create_egg never calls init_ai_object (matcen robots in create_morph_robot and boss gate robots do). The dropped robot inherits mode, goal_segment, next_fire, wait_time, time_player_seen, previous_visibility, retry counts and subobject angles of whatever object last used the slot, possibly from an earlier level; PF_BOUNCE|PF_TURNROLL are not set and CLOAKED stays 0 even for a RI_CLOAKED_ALWAYS type. Stock case: robot 2 drops robots of id 14 (1.5 pig). Which visible effect follows depends on the stale data; not traced further.

Ours:
```c
obj->ctype.ai_info.behavior = AIB_NORMAL;
Ai_local_info[obj-Objects].player_awareness_type = PA_WEAPON_ROBOT_COLLISION;
Ai_local_info[obj-Objects].player_awareness_time = F1_0*3;
obj->ctype.ai_info.CURRENT_STATE = AIS_LOCK;
obj->ctype.ai_info.GOAL_STATE = AIS_LOCK;
obj->ctype.ai_info.REMOTE_OWNER = -1;
```

Proposed repair:
```c
init_ai_object(objnum, AIB_NORMAL, -1);
Ai_local_info[objnum].player_awareness_type = PA_WEAPON_ROBOT_COLLISION;
Ai_local_info[objnum].player_awareness_time = F1_0*3;
obj->ctype.ai_info.CURRENT_STATE = AIS_LOCK;
obj->ctype.ai_info.GOAL_STATE = AIS_LOCK;
(init_ai_object zeroes the velocity: set phys_info.velocity after it)
```

### C0249. Wall explosion from the last level continues on a side of the next level

`main/fireball.c` init_exploding_walls, line 1145 · memory or data corruption · normal play, 1.5 data · source: [DXX-Rebirth b316afc30](https://github.com/dxx-rebirth/dxx-rebirth/commit/b316afc30f3676e365ac15edb4c80cecde3adb56)

expl_wall_list is cleared only in init_game (game.c:520). An exploding wall lasts 1 s (EXPL_WALL_TIME). GameLoop returns before do_exploding_wall_frame while Endlevel_sequence runs (game.c:3206-3214), so a wall blown up less than a second before flying into the exit keeps its entry; the same happens on loading a savegame or aborting and starting a new game within that second. On the next level the old segnum/sidenum are used: Walls[seg->sides[sidenum].wall_num] with wall_num possibly -1, WallAnims[garbage], Segments[children] possibly -1, wall_set_tmap_num changes textures of an unrelated side, and badass fireballs appear there. Stock 1.5 data has exploding wall clips (wall01 and door24 have WCF_EXPLODES).

Ours:
```c
void init_exploding_walls()
{
	int i;

	for (i=0;i<MAX_EXPLODING_WALLS;i++)
		expl_wall_list[i].segnum = -1;
}
(only caller: game.c:520 init_game)
```

Proposed repair:
```c
Call init_exploding_walls() where a level is loaded (load_level in gamesave.c, so new levels, savegames and demos all pass through it).
```

### C0269. Level with more than 50 special segments or 20 matcens overflows Station/RobotCenters

`main/fuelcen.c` fuelcen_create, line 353 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 862e203a8](https://github.com/dxx-rebirth/dxx-rebirth/commit/862e203a8dab53ac67efd9385763493a076fdcdd), [DXX-Rebirth 5acbb949d](https://github.com/dxx-rebirth/dxx-rebirth/commit/5acbb949ded8fb5f4ab862d51a44d0cbcda7a54e), [DXX-Redux 18f29bdef](https://github.com/dxx-redux/dxx-redux/commit/18f29bdefea41eedb24566909847b27497373b80)

fuelcen_activate is called for every segment at load (gamemine.c:280, 414). fuelcen_create and matcen_create bound Num_fuelcenters only by Assert, which NDEBUG removes, so the 51st special segment writes past Station[50]; matcen_create also writes RobotCenters[Num_robot_centers] past 20 entries. load_game_data reads game_fileinfo.matcen_howmany entries into RobotCenters[20] with no bound (gamesave.c:1086-1088). Stock levels stay within the limits; levels by others may not.

Ours:
```c
Assert( Num_fuelcenters < MAX_NUM_FUELCENS );
Assert( Num_fuelcenters > -1 );

segp->value = Num_fuelcenters;
Station[Num_fuelcenters].Type = station_type;
...
segp->matcen_num = Num_robot_centers;
Num_robot_centers++;
```

Proposed repair:
```c
fuelcen_create/matcen_create:
if (Num_fuelcenters >= MAX_NUM_FUELCENS)
	Error("Too many special segments (maximum is %d).", MAX_NUM_FUELCENS);
matcen_create also:
if (Num_robot_centers >= MAX_ROBOT_CENTERS)
	Error("Too many robot makers (maximum is %d).", MAX_ROBOT_CENTERS);
gamesave.c: if (game_fileinfo.matcen_howmany > MAX_ROBOT_CENTERS) Error(...);
(Raising the limits changes savegame layout only through Num_* counts; not needed for stock data.)
```

### C0278. Matcen trigger aimed at a non-matcen segment writes a random Station entry

`main/fuelcen.c` trigger_matcen, line 447 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 9916406d8](https://github.com/dxx-rebirth/dxx-rebirth/commit/9916406d8f999ae7193d86c8fecbd28eb9766bfe)

The only check that the triggered segment is a robot maker is an Assert (compiled out). For another segment matcen_num is -1 (gamemine.c:342) or whatever the file holds, so RobotCenters[-1].fuelcen_num (memory before the array) or a stale entry selects a Station; trigger_matcen then writes Lives, Timer, Enabled, Capacity, Disable_time there, possibly out of range, and creates a light object. Needs a level whose TRIGGER_MATCEN links a wrong segment.

Ours:
```c
Assert(segp->special == SEGMENT_IS_ROBOTMAKER);
Assert(segp->matcen_num < Num_fuelcenters);
Assert((segp->matcen_num >= 0) && (segp->matcen_num <= Highest_segment_index));

robotcen = &Station[RobotCenters[segp->matcen_num].fuelcen_num];
```

Proposed repair:
```c
if ((segp->special != SEGMENT_IS_ROBOTMAKER) || (segp->matcen_num < 0) || (segp->matcen_num >= Num_robot_centers))
	return;
```

### C0266. Failed matcen robot creation still counts a robot

`main/fuelcen.c` create_morph_robot, line 484 · minor · normal play, 1.5 data · source: [DXX-Rebirth 600dac43d](https://github.com/dxx-rebirth/dxx-rebirth/commit/600dac43d89da145ce554a2336e56062fb11d9b6)

num_robots_level/num_robots_total are raised before obj_create. When obj_create fails (all 350 object slots used, obj_allocate returns -1) the function returns NULL but the counts stay raised. robotmaker_proc then believes one more robot is alive (num_robots_level - num_kills_level) and stops producing earlier. Needs a full object table, which is rare.

Ours:
```c
Players[Player_num].num_robots_level++;
Players[Player_num].num_robots_total++;

objnum = obj_create(OBJ_ROBOT, object_id, segp-Segments, object_pos,
```

Proposed repair:
```c
Move the two increments after the 'if ( objnum < 0 ) { ... return NULL; }' block.
```

### C0275. Per-matcen limit of Difficulty+3 living robots never applies

`main/fuelcen.c` robotmaker_proc, line 625 · wrong game behaviour · normal play, 1.5 data · source: [Chocolate Descent 07fa08023](https://github.com/InsanityBringer/ChocolateDescent/commit/07fa08023a60fb5cc28af5cdf9ec748025fb9585)

matcen_creator is byte, which types.h defines as signed char (-funsigned-char does not change that). It is stored as (station | 0x80), so it reads back negative, e.g. 0x83 = -125; promoted to int and XORed with 0x80 it gives 0xFFFFFF03, never equal to my_station_num. count stays 0 and the 'center has already put out its max' test never stops production; only Capacity and the global robot limit remain. Same in DOS 1.5.

Ours:
```c
for (i=0; i<=Highest_object_index; i++)
	if (Objects[i].type == OBJ_ROBOT)
		if ((Objects[i].matcen_creator^0x80) == my_station_num)
			count++;
```

Proposed repair:
```c
if ((ubyte)Objects[i].matcen_creator == (my_station_num | 0x80))
	count++;
```

### C0267. Respawn disables the wrong stations; later matcens keep producing

`main/fuelcen.c` disable_matcens, line 1236 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth 8e7b2f7d1](https://github.com/dxx-rebirth/dxx-rebirth/commit/8e7b2f7d15b835b23aab7819070e2d1d2c19f96b)

Station[] holds fuel centres, repair centres, the reactor segment and matcens in segment order, but disable_matcens clears Enabled/Disable_time of Station[0..Num_robot_centers-1]. It is called from StartLevel on every new ship (gameseq.c:1571). Matcens whose station index is Num_robot_centers or higher stay enabled after the player dies and continue until their Disable_time runs out; clearing Enabled of fuel centres has no effect. Whether a given 1.5 level has such an ordering was not checked in the data; any level with a fuel centre or reactor segment numbered below a matcen has it (guess: common).

Ours:
```c
for (i=0; i<Num_robot_centers; i++) {
	Station[i].Enabled = 0;
	Station[i].Disable_time = 0;
}
```

Proposed repair:
```c
for (i=0; i<Num_fuelcenters; i++)
	if (Station[i].Type == SEGMENT_IS_ROBOTMAKER) {
		Station[i].Enabled = 0;
		Station[i].Disable_time = 0;
	}
```

### C0281. Wall collision misses or invents hits on faces larger than about 180 units

`main/fvi.c` check_point_to_face, line 389 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth 4f8a60983](https://github.com/dxx-rebirth/dxx-rebirth/commit/4f8a60983edb1c29735f59392a9d0f146bafae3f)

The 2D inside test multiplies coordinate differences with fixmul, whose asm (imul; shrd eax,edx,16) keeps only the low 32 bits of the shifted product. A product of 32768 square units or more wraps, and the difference of two products wraps from about 16384 square units each. Example: edge vector (200,0) units, check point 200 units along j from v0: fixmul gives 40000 units^2, which wraps and flips the sign of d. The edgemask is then wrong, so check_sphere_to_face/special_check_line_to_face report no hit inside the face (objects pass through the wall) or treat an outside point as inside. Needs faces with edges and distances of roughly 128-180 units or more; stock levels were not checked.

Ours:
```c
edgevec.i = v1->xyz[i] - v0->xyz[i];
edgevec.j = v1->xyz[j] - v0->xyz[j];
checkvec.i = check_i - v0->xyz[i];
checkvec.j = check_j - v0->xyz[j];
d = fixmul(checkvec.i,edgevec.j) - fixmul(checkvec.j,edgevec.i);
if (d < 0)              		//we are outside of triangle
	edgemask |= (1<<edge);
```

Proposed repair:
```c
long long dd;	//gcc extension, fine in gnu89
...
dd = (long long)checkvec.i*edgevec.j - (long long)checkvec.j*edgevec.i;
if (dd < 0)		//we are outside of triangle
	edgemask |= (1<<edge);
```

### C0291. Uninitialised edge_t/move_t decide wall hits when moving parallel to a face edge

`main/fvi.c` special_check_line_to_face, line 611 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth edbdec361](https://github.com/dxx-rebirth/dxx-rebirth/commit/edbdec361cf2fee16516a121db5d9b7860b53888), [DXX-Rebirth 2196bdae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2196bdae0d0f9cd7fe93dad97efadda63eb5747b)

special_check_line_to_face is active (NEW_FVI_STUFF is defined, disable_new_fvi_stuff = 0). check_line_to_line returns 0 without writing t1/t2 when cross_mag2 == 0, which happens for normalised vectors less than about 0.22 degrees apart (|cross| < 256), and when oflow_check rejects. The return value is ignored, so move_t and edge_t are read uninitialised for the range test and the hit point. Reached when p0 and p1 are both behind the face (within rad), p0 lies outside the face's first failing edge and the move is (nearly) parallel to that edge, e.g. flying straight along an axis-aligned corridor past a step in the wall. The result is a random hit or miss.

Ours:
```c
fix edge_t,move_t,edge_t2,move_t2,closest_dist;
...
check_line_to_line(&edge_t,&move_t,edge_v0,&edge_vec,p0,&move_vec);

//make sure t values are in valid range

if (move_t<0 || move_t>move_len+rad)
	return IT_NONE;
```

Proposed repair:
```c
if (!check_line_to_line(&edge_t,&move_t,edge_v0,&edge_vec,p0,&move_vec))
	return IT_NONE;		//parallel or overflow
```

### C0284. Shots and ships hit an object one frame early, at the start of their move

`main/fvi.c` check_vector_to_sphere_1, line 704 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Redux a9ee22e77](https://github.com/dxx-redux/dxx-redux/commit/a9ee22e77e10ad7d271ea3a6e9f5a39cee59e799)

int_dist is the distance along the move to where the line enters the sphere; w_dist >= 0 is guaranteed above. int_dist < 0 means p0 is inside the sphere, but int_dist > mag_d means the move ends before reaching the sphere (allowed because w_dist may be up to mag_d+sphere_rad). Both cases return a hit at p0 with distance 1, which also wins over every other hit in fvi_sub. A laser whose frame step ends just short of a robot explodes at its start point, and the hit counts even if the robot moves away in the next frame; the player bumps robots and powerups early. Longer frame steps (low fps) make the gap larger.

Ours:
```c
int_dist = w_dist-shorten;
if (int_dist > mag_d || int_dist < 0) {
	//past one or the other end of vector, which means we're inside
	*intp = *p0;		//don't move at all
	return 1;
}
```

Proposed repair:
```c
if (int_dist > mag_d || int_dist < 0) {
	if (vm_vec_dist(p0,sphere_pos) >= sphere_rad)
		return 0;		//stopped short of the sphere
	*intp = *p0;		//inside, don't move at all
	return 1;
}
```

### C0288. Triggers skipped when the player crosses two segments and hits something in one frame

`main/fvi.c` fvi_sub, line 1202 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth a7bd19a7c](https://github.com/dxx-rebirth/dxx-rebirth/commit/a7bd19a7cafac3c31a4463c2f4945f2ad707526e)

The copy loop tests i, which still holds the old n_segs_visited (at least 1), instead of ii. A sub-call that returns a hit always has *n_segs == 1: it starts with 1 and can only grow through this same loop, which by induction needs i < 1. So the loop never copies, and the claimed garbage copy cannot happen. Effect: for any hit found through recursion the seglist is just [startseg]; find_vector_intersection then appends hit_seg. If the player moves S0->S1->S2 in one frame and hits a wall or object in S2, phys_seglist is [S0,S2]; object.c finds no connecting side between S2 and S0 and the triggers on the S0/S1 and S1/S2 sides are never checked. Needs thin segments, low fps or a strong push. The n_segs == 0 read claimed in C0288 does not happen: the top level always has n_segs >= 1.

Ours:
```c
if (flags&FQ_GET_SEGLIST) {
	int ii;
	for (ii=0;i<temp_n_segs && *n_segs<MAX_FVI_SEGS-1;)
		seglist[(*n_segs)++] = temp_seglist[ii++];
}
```

Proposed repair:
```c
for (ii=0;ii<temp_n_segs && *n_segs<MAX_FVI_SEGS-1;)
	seglist[(*n_segs)++] = temp_seglist[ii++];
```

### C0819. Typing a cheat code reads one entry past cheat_enable_keys

`main/game.c` ReadControls · minor · normal play, 1.5 data

Seen in the scripted play test: after the cheat code gabbagabbahey is typed, the address sanitizer reports a read of cheat_enable_keys[13] in ReadControls, one past the end of the table. The fault is in the code before any fix commit. The exact line was not analysed yet.

### C0306. Wall explosion of the previous level continues in the loaded level, writes before Segments

`main/game.c` init_game, line 520 · memory or data corruption · savegame · source: [DXX-Rebirth e440bc1b1](https://github.com/dxx-rebirth/dxx-rebirth/commit/e440bc1b1751e5a2334ccedd0f3f3183990f73ef)

expl_wall_list (fireball.c) is cleared only by init_exploding_walls(), called once at program start from init_game(). An entry lives for one second of game time; do_exploding_wall_frame is skipped during the exit sequence and playback. If a savegame is loaded, the game is aborted and a new one started, or the level is left within that second, the entry runs on in the new level with the old segnum/sidenum. After 0.75 s it reads Walls[seg->sides[sidenum].wall_num] (wall_num may be -1), and uses &Segments[seg->children[sidenum]] (children may be -1); wall_set_tmap_num then writes tmap_num/tmap_num2 into that segment, which can be Segments[-1]. It also spawns damaging explosions at that side of the new level.

Ours:
```c
void init_game()
{
	...
	init_exploding_walls();
```

Proposed repair:
```c
In gamesave.c load_level(), which every level start and savegame restore goes through:
	init_exploding_walls();	//forget wall explosions of the previous level
(with an extern declaration of init_exploding_walls from fireball.c)
```

### C0297. Demo rear view switched off at once after the viewer once held the rear-view key

`main/game.c` check_rear_view, line 2009 · wrong drawing · demo file · source: [DXX-Rebirth 127af323e](https://github.com/dxx-rebirth/dxx-rebirth/commit/127af323e067e671be280e5d0872d3e29c6a6fbc)

check_rear_view runs during playback with Controls zeroed. The static leave_mode stays 1 after the player has held the rear-view key longer than LEAVE_TIME once in this session; nothing resets it. When the demo's ND_EVENT_REARVIEW sets Rear_view = 1, the next frame takes the release branch, clears Rear_view and restores the cockpit, so the demo's rear view is not shown. old_cockpit_mode is -1 if rear view was never used in full cockpit mode; then select_cockpit(-1) leaves Cockpit_mode = -1, for which init_cockpit sets up no window (what follows was not traced).

Ours:
```c
if (leave_mode==1 && Rear_view) {
	Rear_view = 0;
	if (Cockpit_mode==CM_REAR_VIEW) {
		select_cockpit(old_cockpit_mode); 
	}
```

Proposed repair:
```c
void check_rear_view()
{
	...
	if (Newdemo_state == ND_STATE_PLAYBACK)
		return;		//the demo controls the rear view
```

### C0311. Typing 10 characters into the level warp cheat writes past the stack buffer

`main/game.c` ReadControls, line 2526 · memory or data corruption · normal play, 1.5 data · source: DXX-Rebirth, current code

newmenu accepts a character while value < text_len, stores it at text[value++] and the terminator at text[value]. With char text[10] and text_len = 10, the tenth character goes to text[9] and the 0 to text[10], one byte past the array on the stack. Reached through the 'farmerjoe' cheat after cheats are enabled. The same pattern under KEY_ALTED+KEY_6 is in debug code that RELEASE compiles out.

Ours:
```c
newmenu_item m;
char text[10]="";
...
m.type=NM_TYPE_INPUT; m.text_len = 10; m.text = text;
```

Proposed repair:
```c
m.type=NM_TYPE_INPUT; m.text_len = sizeof(text)-1; m.text = text;
```

### C0310. After the turbo cheat the next key is compared with a byte past new_cheats

`main/game.c` ReadControls, line 2556 · minor · normal play, 1.5 data · source: [DXX-Rebirth c1e4e9c3d](https://github.com/dxx-rebirth/dxx-rebirth/commit/c1e4e9c3d7a4c0b5b126f5b9a62645f3c4cce56c)

The turbo branch is the only cheat that does not reset its index on success, so cheat_turbomode_index stays 6. The next key is compared with new_cheats[6*5+0] = new_cheats[30], one past the 30 byte array; the index is reset only if that byte does not match. The read hits the neighbouring global; the only visible effect is that typing 'buggin' twice in a row does not toggle the mode back.

Ours:
```c
if (++cheat_turbomode_index == CHEAT_TURBOMODE_LENGTH) {
	Game_turbo_mode ^= 1;
	HUD_init_message("%s %s!", "Turbo mode", Game_turbo_mode?TXT_ON:TXT_OFF);
	digi_play_sample( SOUND_CHEATER, F1_0);
}
```

Proposed repair:
```c
	digi_play_sample( SOUND_CHEATER, F1_0);
	cheat_turbomode_index = 0;
}
```

### M01. The game clock overflows after 9.1 hours of play

`main/game.c` GameLoop, line 3202 · source: descent-source mailing list, 1998

BUGS.md section 3, found on the descent-source mailing list of 1998 (D1X never fixed it): main/game.c, GameTime: the game clock overflows after 9.1 hours of play. It is kept in savegames and never reset. 1.5 repaired only the boss that stopped creating robots. Left: fusion has no warm-up sound and no overcharge damage for up to 18 hours or until a game is loaded; robots of that level make no attack sounds; a boss may cloak only when hit. Descent 2 sets the clock back 10 minutes before the limit. Our tree: GameTime is advanced by FrameTime in GameLoop and saved and restored in state.c. The branch port-fixes has "Recover the fusion sound timer when GameTime goes back", which treats a fusion sound timer far ahead of GameTime as expired; by my reading of the code that also covers the fusion symptom after the wrap, not the robot and boss symptoms.

Ours:
```c
		GameTime += FrameTime;
```

Proposed repair:
```c
Descent 2 sets the clock back 10 minutes before the limit.
```

### C0299. After a demo the fusion cannon charges silently and never overcharges for a long time

`main/game.c` GameLoop, line 3271 · wrong game behaviour · demo file · source: [DXX-Rebirth 2b069acab](https://github.com/dxx-rebirth/dxx-rebirth/commit/2b069acab4c71696059d4d800a242ccc08114e40)

Demo playback loads the recorded clock (newdemo.c: nd_read_fix(&GameTime)), and a new game does not reset GameTime. Fusion_next_sound_time is reset only when a savegame is restored (state.c). If the fusion cannon was charged at a later clock than the demo's, Fusion_next_sound_time stays ahead of GameTime in the next game: no warm-up sound, no awareness event and no overcharge self-damage until the clock catches up (the difference can be hours). This is a cause apart from the known 9.1 hour wrap in BUGS.md.

Ours:
```c
if (Fusion_next_sound_time < GameTime) {
	if (Fusion_charge > F1_0*2) {
		digi_play_sample( 11, F1_0 );
		apply_damage_to_player(ConsoleObject, ConsoleObject, rand() * 4);
	...
	Fusion_next_sound_time = GameTime + F1_0/8 + rand()/4;
```

Proposed repair:
```c
if (Fusion_next_sound_time > GameTime + F1_0/8 + 32767/4)	//clock went back
	Fusion_next_sound_time = GameTime - 1;
if (Fusion_next_sound_time < GameTime) {
```

### C0307. Exit path cheat does nothing on the first secret level

`main/game.c` mark_player_path_to_segment, line 3391 · minor · normal play, 1.5 data · source: [DXX-Rebirth 0c34a4841](https://github.com/dxx-rebirth/dxx-rebirth/commit/0c34a48418b7d43b57208e32b74c2ae8cf5e3e2c)

StartNewLevelSub (gameseq.c) sets Last_level_path_created = -1 to allow the cheat once per level. Secret level 1 has Current_level_num == -1, so the test treats the cheat as already used and returns 0; the 'flash' cheat silently does nothing there. SHOW_EXIT_PATH and FINAL_CHEATS are defined in game.c.

Ours:
```c
if (Last_level_path_created == Current_level_num) {
	return 0;
}
Last_level_path_created = Current_level_num;
```

Proposed repair:
```c
gameseq.c StartNewLevelSub:
	//	Say player can use FLASH cheat to mark path to exit.
	Last_level_path_created = 0;	//no level has number 0, secret levels are negative
```

### C0315. Level with more than 900 segments or 3600 vertices overwrites memory

`main/gamemine.c` load_mine_data_compiled_new, line 309 · crash or hang · damaged or hostile file · source: [DXX-Redux e52ad2d34](https://github.com/dxx-redux/dxx-redux/commit/e52ad2d346ed35ae1f7a4e7b3cf666e9671fe8a1), [Chocolate Descent 71de2495c](https://github.com/InsanityBringer/ChocolateDescent/commit/71de2495c57e1818688af8383a3749156834228e)

Num_vertices and Num_segments come from a ushort in the level file (0..65535) and are only checked by Assert, which compiles to nothing. cfread then fills Vertices[MAX_VERTICES=3600] with up to Num_vertices*12 bytes (cfread only refuses reads past the end of the file, so any level file longer than the array overflows), and the segment loop writes Segments[segnum].objects, children, wall_num, tmap_num etc. for every segnum < Num_segments even when cfread fails at end of file, so Num_segments > 900 writes past Segments[] in any case. The same counts as ints are in load_mine_data_compiled, but that path is dead: New_file_format_load is 1 and nothing changes it. Further: fuelcen_create/matcen_create only Assert Num_fuelcenters < MAX_NUM_FUELCENS (50) and never check Num_robot_centers < MAX_ROBOT_CENTERS (20), so a level with more than 50 special segments or more than 20 robot makers writes past Station[] / RobotCenters[].

Ours:
```c
cfread( &temp_ushort, sizeof(ushort), 1, LoadFile );					// 2 bytes = Num_vertices
Num_vertices = temp_ushort;
Assert( Num_vertices <= MAX_VERTICES );

cfread( &temp_ushort, sizeof(ushort), 1, LoadFile );					// 2 bytes = Num_segments
Num_segments = temp_ushort;
Assert( Num_segments <= MAX_SEGMENTS );

cfread( Vertices, sizeof(vms_vector), Num_vertices, LoadFile );
```

Proposed repair:
```c
	if (Num_vertices > MAX_VERTICES)
		Error("Level has %d vertices, maximum is %d", Num_vertices, MAX_VERTICES);
	if (Num_segments > MAX_SEGMENTS)
		Error("Level has %d segments, maximum is %d", Num_segments, MAX_SEGMENTS);
/* fuelcen.c, fuelcen_create and matcen_create, before using Station[]: */
	if (Num_fuelcenters >= MAX_NUM_FUELCENS)
		Error("Too many special segments");
/* matcen_create: */
	if (Num_robot_centers >= MAX_ROBOT_CENTERS)
		Error("Too many robot makers");
```

### C0319. Bad child or vertex numbers in a level file read outside Segments[] and Vertices[]

`main/gamemine.c` load_mine_data_compiled_new, line 324 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 57a993fbc](https://github.com/dxx-rebirth/dxx-rebirth/commit/57a993fbc4c3b99af9e5b6ae205fe59caf797cfe)

children[] and verts[] are read as raw shorts with no range check. Right after the read, validate_segment_all -> validate_segment_side computes normals from Vertices[sp->verts[...]], so a vertex number >= Num_vertices or negative (up to +-32767*12 bytes away from the 43 KB array) reads garbage or faults. A child other than -1/-2 and >= Num_segments, or below -2, is later used as a Segments[] index by the renderer, physics, AI and path code. The special/matcen_num/value part of C0322 does not hold: special is checked by fuelcen_create's Error(), and matcen_num/value of special segments are overwritten by fuelcen_create/matcen_create.

Ours:
```c
		if (bit_mask & (1 << bit))
			cfread( &Segments[segnum].children[bit], sizeof(short), 1, LoadFile );
		else
			Segments[segnum].children[bit] = -1;
	}

	// Read short Segments[segnum].verts[MAX_VERTICES_PER_SEGMENT]
	cfread( Segments[segnum].verts, sizeof(short), MAX_VERTICES_PER_SEGMENT, LoadFile );
```

Proposed repair:
```c
	for (bit=0; bit<MAX_SIDES_PER_SEGMENT; bit++) {
		short c = Segments[segnum].children[bit];
		if (c < -2 || c >= Num_segments)
			Error("Segment %d has bad child %d", segnum, c);
	}
	for (i=0; i<MAX_VERTICES_PER_SEGMENT; i++)
		if ((ushort)Segments[segnum].verts[i] >= Num_vertices)
			Error("Segment %d has bad vertex %d", segnum, Segments[segnum].verts[i]);
```

### C0320. Texture number above 799 in a level file reads past Textures[], crash when drawn

`main/gamemine.c` load_mine_data_compiled_new, line 376 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b86072941](https://github.com/dxx-rebirth/dxx-rebirth/commit/b860729412886c9997264208f9f5cb8534db2ea5)

tmap_num is stored as temp_ushort & 0x7fff (0..32767) and tmap_num2 raw (its low 14 bits are the texture), with no check against NumTextures or MAX_TEXTURES (800). render.c uses them as GameBitmaps[Textures[tmap1].index] and PIGGY_PAGE_IN(Textures[tmap1]); TmapInfo[] (also 800 entries) is indexed with them in collision, lighting and sound code. A value >= 800 reads past both arrays and yields a garbage bitmap index; values between NumTextures and 799 get an empty entry (bitmap 0). Stock 1.5 levels do not contain such values (not checked level by level; the original game would fail the same way).

Ours:
```c
cfread( &temp_ushort, sizeof(ushort), 1, LoadFile );

Segments[segnum].sides[sidenum].tmap_num = temp_ushort & 0x7fff;

if (!(temp_ushort & 0x8000))
	Segments[segnum].sides[sidenum].tmap_num2 = 0;
else {
	// Read short Segments[segnum].sides[sidenum].tmap_num2;
	cfread( &Segments[segnum].sides[sidenum].tmap_num2, sizeof(short), 1, LoadFile );
}
```

Proposed repair:
```c
	if (Segments[segnum].sides[sidenum].tmap_num >= NumTextures)
		Segments[segnum].sides[sidenum].tmap_num %= NumTextures;
	/* after reading tmap_num2: */
	if ((Segments[segnum].sides[sidenum].tmap_num2 & 0x3fff) >= NumTextures)
		Segments[segnum].sides[sidenum].tmap_num2 =
			((Segments[segnum].sides[sidenum].tmap_num2 & 0x3fff) % NumTextures) |
			(Segments[segnum].sides[sidenum].tmap_num2 & 0xc000);
```

### C0362. Level robots keep the previous slot's matcen_creator; boss-gated mark removes energy drops

`main/gamesave.c` read_object, line 634 · minor · normal play, 1.5 data · source: [DXX-Rebirth 01eb585c7](https://github.com/dxx-rebirth/dxx-rebirth/commit/01eb585c7a900551f9fc70a7d6420857ea496fe3)

read_object never writes matcen_creator and reset_objects/init_objects do not clear Objects[], so a robot loaded into slot i keeps the value of the object that used slot i before. A robot gated in by a boss has matcen_creator BOSS_GATE_MATCEN_NUM (-1): if it is still alive when a boss level ends (or the game is aborted), and the next level loads a robot into the same slot, that robot is treated as boss-gated: a weapon drop that is turned into energy is dropped as nothing (fireball.c:675), and on a boss level it counts against the gate limit (ai.c:2117). The matcen counter in fuelcen.c:625 is not affected: matcen_creator is a signed char, so (matcen_creator^0x80) is negative for matcen robots and never equals a station number (that limit never works, in the original too). Unsettled: whether a stock boss level's gated robots really occupy slots that the next stock level fills with robots (depends on the object counts of the levels, not checked).

Ours:
```c
read_object(&Objects[i],LoadFile,game_top_fileinfo.fileinfo_version);
if ( (del_obj->matcen_creator == BOSS_GATE_MATCEN_NUM) && (del_obj->contains_id == POW_ENERGY) && (del_obj->contains_type == OBJ_POWERUP) ) {
```

Proposed repair:
```c
/* read_object, after obj->attached_obj = -1; */
obj->matcen_creator = 0;
```

### C0369. Invalid object type from the level is kept; collision table read out of range

`main/gamesave.c` read_object, line 634 · minor · damaged or hostile file · source: [DXX-Rebirth 92dc1fae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/92dc1fae00aa7c9da1960f9c2a9c77ee2dc4320c)

obj->type (ubyte) is stored as read; verify_object only acts on known types and leaves 15..254 in place, and such an object is linked into its segment. fvi.c:1062 and 1093 index CollisionResult[MAX_OBJECT_TYPES][MAX_OBJECT_TYPES] (15x15) with Objects[].type, reading up to about 3.8 KB past the array, so whether objects collide with it is decided by unrelated memory. collide_two_objects ends in default: Int3(), which is an empty function in our build, so no Error() as the finder says; the effect seen is erratic collision behaviour, not a crash (guess: other type-indexed uses not checked beyond collide/fvi).

Ours:
```c
obj->type				= read_byte(f);
...
(CollisionResult[Objects[thisobjnum].type][Objects[objnum].type] == RESULT_NOTHING ) &&
```

Proposed repair:
```c
/* verify_object, at the top */
if (obj->type >= MAX_OBJECT_TYPES && obj->type != OBJ_NONE)
	obj->type = OBJ_NONE;
```

### C0365. Contained object id from the level unchecked: destroyed robot drops from out-of-range tables

`main/gamesave.c` read_object, line 654 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

contains_type, contains_id and contains_count are signed bytes taken raw from the file. When the object is destroyed, object_create_egg uses contains_id as Powerup_info[] index (29 entries) for OBJ_POWERUP, then Powerup_info[obj->id].vclip_num as Vclip[] index, and for OBJ_ROBOT creates a robot with that id and reads Robot_info[obj->id] (model, mass, drag, strength). A contains_id outside the table (-128..127) reads out of range and gives garbage vclip and model numbers that later index Vclip and Polygon_models. contains_type itself is harmless: only OBJ_POWERUP and OBJ_ROBOT do something, and the ObjId[objp->contains_type] index in the robot branch is always ObjId[OBJ_ROBOT].

Ours:
```c
obj->contains_type	= read_byte(f);
obj->contains_id		= read_byte(f);
obj->contains_count	= read_byte(f);
...
objnum = obj_create( objp->contains_type, objp->contains_id, objp->segnum, &new_pos, &vmd_identity_matrix, Powerup_info[objp->contains_id].size, CT_POWERUP, MT_PHYSICS, RT_POWERUP);
```

Proposed repair:
```c
/* verify_object */
if (obj->contains_type == OBJ_POWERUP) {
	if (obj->contains_id < 0 || obj->contains_id >= N_powerup_types)
		obj->contains_count = 0;
} else if (obj->contains_type == OBJ_ROBOT) {
	if (obj->contains_id < 0 || obj->contains_id >= N_robot_types)
		obj->contains_count = 0;
}
```

### C0363. Robot gun number from level or savegame unchecked: writes past Ai_local_info gun states

`main/gamesave.c` read_object, line 696 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth c64a584bf](https://github.com/dxx-rebirth/dxx-rebirth/commit/c64a584bfdc15246e128edfd0d8cdd479c96b737)

CURRENT_GUN is flags[0] (signed char) and comes raw from the file; init_ai_object does not reset it. In ai_do_actual_firing_stuff the shot itself is guarded by CURRENT_GUN < n_guns, but ailp->goal_state[aip->CURRENT_GUN] = AIS_RECO is written outside that guard and ailp->achieved_state[aip->CURRENT_GUN] is read in the homing branch; goal_state/achieved_state have MAX_SUBMODELS (10) entries, so a value 10..127 writes a byte into the following Ai_local_info entries. A negative value passes the guard and calc_gun_point (which only bashes gun_num >= n_guns) reads r->gun_points[negative] and gun_submodels[negative]. The value becomes valid after the first increment, so the damage is limited to the first shots of that robot. Savegames restore Objects with fread and are not checked either.

Ours:
```c
for (i=0;i<MAX_AI_FLAGS;i++)
	obj->ctype.ai_info.flags[i]			= read_byte(f);
...
if (aip->CURRENT_GUN < Robot_info[obj->id].n_guns) {
...
aip->GOAL_STATE = AIS_RECO;
ailp->goal_state[aip->CURRENT_GUN] = AIS_RECO;
```

Proposed repair:
```c
/* verify_object, robot branch after the id check */
if (obj->control_type == CT_AI && (obj->ctype.ai_info.CURRENT_GUN < 0 ||
    obj->ctype.ai_info.CURRENT_GUN >= Robot_info[obj->id].n_guns))
	obj->ctype.ai_info.CURRENT_GUN = 0;
```

### C0360. Object model, texture override, vclip and wall clip numbers from the level used unchecked

`main/gamesave.c` read_object, line 783 · crash or hang · damaged or hostile file · source: [DXX-Rebirth da7fd5733](https://github.com/dxx-rebirth/dxx-rebirth/commit/da7fd57332bc8ca4ee3979af6c101a06f224982a), [DXX-Rebirth b7dac2941](https://github.com/dxx-rebirth/dxx-rebirth/commit/b7dac2941c1e0325c1dce6c14a4dd03f5d18e359)

read_object stores model_num, tmap_override and vclip_num straight from the file, and load_game_data copies the wall clip_num (signed byte). Robots, players other than the console and the control center get their model overwritten in verify_object, but any other RT_POLYOBJ whose pof name is not found keeps the raw model_num (Polygon_models[85] index in draw and size code). tmap_override of every polygon object, robots included, is used as Textures[tmap_override] in draw_polygon_object for any value except -1. vclip_num of powerups, hostages and fireballs indexes Vclip[70] when drawn and animated. clip_num != -1 indexes WallAnims[30] already at the end of load_game_data and in door code. A broken or hostile level reads outside these arrays and can crash.

Ours:
```c
obj->rtype.pobj_info.model_num		= read_int(f);
...
tmo = read_int(f);
obj->rtype.pobj_info.tmap_override	= tmo;
...
obj->rtype.vclip_info.vclip_num	= read_int(f);
...
if (WallAnims[Walls[sidep->wall_num].clip_num].flags & WCF_TMAP1) {
```

Proposed repair:
```c
/* read_object */
if (tmo < -1 || tmo >= NumTextures)
	tmo = -1;
...
if (obj->rtype.vclip_info.vclip_num < 0 || obj->rtype.vclip_info.vclip_num >= Num_vclips)
	obj->rtype.vclip_info.vclip_num = 0;
/* verify_object, after the pof name lookup */
if (obj->rtype.pobj_info.model_num < 0 || obj->rtype.pobj_info.model_num >= N_polygon_models)
	obj->rtype.pobj_info.model_num = 0;
/* load_game_data, after reading each wall */
if (Walls[i].clip_num >= Num_wall_anims || Walls[i].clip_num < -1)
	Walls[i].clip_num = -1;
```

### C0329. Long or unterminated level name in the level file overruns Current_level_name

`main/gamesave.c` load_game_data, line 906 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth d9d79d3c9](https://github.com/dxx-rebirth/dxx-rebirth/commit/d9d79d3c9ffa4ee097b53f62b8f2a457d679f805), [DXX-Rebirth c993c5d03](https://github.com/dxx-rebirth/dxx-rebirth/commit/c993c5d039d4fa5781fb610ef6ed90b6c117546d), [DXX-Rebirth 8fe9b8322](https://github.com/dxx-rebirth/dxx-rebirth/commit/8fe9b8322d6cf09fa648ea0688a6e48276e954d9)

For level version >= 14 the name is copied with cfgetc until a 0 byte into Current_level_name[LEVEL_NAME_LEN=36] (gameseq.c) without a bound, so a name of 36 or more characters writes past the array into the next globals. At end of file cfgetc returns EOF (-1), stored as 0xff (char is unsigned) which is not 0, so the loop never ends and writes 0xff until it faults. Stock names are 6-19 characters.

Ours:
```c
char *p=Current_level_name;
//must do read one char at a time, since no cfgets()
do *p = cfgetc(LoadFile); while (*p++!=0);
```

Proposed repair:
```c
char *p=Current_level_name;
int c;
while ((c = cfgetc(LoadFile)) != 0 && c != EOF)
	if (p < Current_level_name+LEVEL_NAME_LEN-1)
		*p++ = c;
*p = 0;
```

### C0325. POF name count from the level file overruns Save_pof_names

`main/gamesave.c` load_game_data, line 912 · memory or data corruption · damaged or hostile file · source: [Chocolate Descent 71de2495c](https://github.com/InsanityBringer/ChocolateDescent/commit/71de2495c57e1818688af8383a3749156834228e), [Chocolate Descent e9d5d893a](https://github.com/InsanityBringer/ChocolateDescent/commit/e9d5d893a4316fec6ccf29a0ca78234c746f5602), [DXX-Redux 3d4c58dd4](https://github.com/dxx-redux/dxx-redux/commit/3d4c58dd412004f1c55ada6dd206fa5bc25eb227), [DXX-Redux 0613a7a65](https://github.com/dxx-redux/dxx-redux/commit/0613a7a656acfe562d3123053bed62007d5e0ee6), [DXX-Rebirth da7fd5733](https://github.com/dxx-rebirth/dxx-rebirth/commit/da7fd57332bc8ca4ee3979af6c101a06f224982a), [DXX-Rebirth 8b713978f](https://github.com/dxx-rebirth/dxx-rebirth/commit/8b713978fcdbb0433ddcb57387f19fee565f9fdd)

N_save_pof_names is filled by a 2 byte cfread and used as the byte multiplier of cfread into Save_pof_names[85][13]. On x86 the upper half of the int stays 0, so the count is 0..65535. cfread only refuses when count*13 goes past the end of the level entry, so any count from 86 up to the remaining file size / 13 (a few thousand for a normal level) writes past the array into the following globals. The DMB beta/GUILE/SPIKE text values 0x614d/0x5547/0x5053 need 267-324 KB left in the file, so cfread refuses them in our code (no overflow; Save_pof_names keeps the previous level's names, which verify_object then uses). On big endian (m68k) the 2 bytes land in the upper half of the int: see the byte order finding.

Ours:
```c
if (game_top_fileinfo.fileinfo_version >= 19) {	//load pof names
	cfread(&N_save_pof_names,2,1,LoadFile);
	cfread(Save_pof_names,N_save_pof_names,13,LoadFile);
}
```

Proposed repair:
```c
if (game_top_fileinfo.fileinfo_version >= 19) {	//load pof names
	N_save_pof_names = read_short(LoadFile);
	if (N_save_pof_names < 0 || N_save_pof_names > MAX_POLYGON_MODELS)
		N_save_pof_names = 0;	//DMB beta, GUILE, SPIKE store text here
	else
		cfread(Save_pof_names,13,N_save_pof_names,LoadFile);
}
```

### C0357. Level pof name count and model numbers unchecked: global overrun and out-of-range name read

`main/gamesave.c` load_game_data, line 913 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 83966f3ef](https://github.com/dxx-rebirth/dxx-rebirth/commit/83966f3efe04dd7db16fb36c017ca7c831162d35)

N_save_pof_names is read as 2 bytes from the level (0..65535) and used as element size for cfread into Save_pof_names[85][13]; any count above 85 writes up to N*13 bytes over the following globals, limited only by the remaining length of the level file (cfread refuses reads past the file end). verify_object then indexes Save_pof_names with the raw model_num of every non-robot RT_POLYOBJ object (players and the control center go through this lookup before their model is overwritten): a value outside 0..84 reads outside the array, a value >= N_save_pof_names matches stale names of an earlier level. The names are not checked for a terminator either. Port note: cfread(&N_save_pof_names,2,1) into an int fills the upper half on a big-endian CPU; read_short avoids that.

Ours:
```c
cfread(&N_save_pof_names,2,1,LoadFile);
cfread(Save_pof_names,N_save_pof_names,13,LoadFile);
...
char *name = Save_pof_names[obj->rtype.pobj_info.model_num];
```

Proposed repair:
```c
N_save_pof_names = read_short(LoadFile);
if (N_save_pof_names < 0 || N_save_pof_names > MAX_POLYGON_MODELS)
	Error("Bad pof name count %d in level", N_save_pof_names);
cfread(Save_pof_names,N_save_pof_names,13,LoadFile);
/* verify_object */
if ( obj->render_type == RT_POLYOBJ && obj->rtype.pobj_info.model_num >= 0
     && obj->rtype.pobj_info.model_num < N_save_pof_names ) {
```

### C0324. Level with too many objects, walls, doors, triggers or matcens overruns the global arrays

`main/gamesave.c` load_game_data, line 928 · crash or hang · third-party levels or missions · source: [Chocolate Descent a5fb1613b](https://github.com/InsanityBringer/ChocolateDescent/commit/a5fb1613b7bcc3decdc1ed9d191c45618b1a84c5), [DXX-Redux e52ad2d34](https://github.com/dxx-redux/dxx-redux/commit/e52ad2d346ed35ae1f7a4e7b3cf666e9671fe8a1)

object_howmany, walls_howmany, doors_howmany, triggers_howmany and matcen_howmany are read with read_int and used directly as loop bounds writing Objects[350], Walls[175], ActiveDoors[50], Triggers[100] and RobotCenters[20]; Assert is compiled out and nothing else checks them. The reads Error() only at end of file, so a file that holds the records is read in full past the array ends. Stock 1.5 levels stay below (most walls: level26 with 172). D1X/Rebirth/Redux raised MAX_WALLS to 254 for D1, so levels built for those ports can exceed 175 (that such levels exist is a guess from the raised limit). reset_objects() and Num_walls/Num_triggers/Num_robot_centers then also take the oversized counts.

Ours:
```c
for (i=0;i<game_fileinfo.object_howmany;i++)	{
	read_object(&Objects[i],LoadFile,game_top_fileinfo.fileinfo_version);
...
for (i=0;i<game_fileinfo.walls_howmany;i++) {
...
for (i=0;i<game_fileinfo.doors_howmany;i++) {
...
for (i=0;i<game_fileinfo.triggers_howmany;i++)	{
...
for (i=0;i<game_fileinfo.matcen_howmany;i++) {
```

Proposed repair:
```c
/* after reading game_fileinfo */
if (game_fileinfo.object_howmany > MAX_OBJECTS || game_fileinfo.walls_howmany > MAX_WALLS ||
    game_fileinfo.doors_howmany > MAX_DOORS || game_fileinfo.triggers_howmany > MAX_TRIGGERS ||
    game_fileinfo.matcen_howmany > MAX_ROBOT_CENTERS)
	Error("Level %s exceeds the object, wall, door, trigger or matcen limit", Gamesave_current_filename);
```

### C0783. Level with more than 175 walls overwrites memory behind Walls[] while loading

`main/gamesave.c` load_game_data, line 943 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth fd2c8df74](https://github.com/dxx-rebirth/dxx-rebirth/commit/fd2c8df74efb44b5c6d270ee69652c663df8dc60), [DXX-Redux 642aae729](https://github.com/dxx-redux/dxx-redux/commit/642aae729c7a33db568cc3844e3737b6af206332)

load_game_data reads game_fileinfo.walls_howmany records into Walls[MAX_WALLS=175] with no bound (the sizeof check is an Assert, compiled out), then sets Num_walls to it; reset_walls then skips its loop. A custom level with more than 175 walls (Rebirth raised the limit to 255 for the BRDECON level) or a damaged count writes past Walls[] into the following globals. side.wall_num is a short, so the level format itself allows more. Same pattern for fuel centres: fuelcen_create/matcen_create append to Station[MAX_NUM_FUELCENS=50] guarded only by an Assert, so a level with more than 50 special segments overruns Station[]. Only state.c checks Num_walls (for savegames). Raising the limits alone (their fix) is not enough against damaged files; a bound check is needed.

Ours:
```c
for (i=0;i<game_fileinfo.walls_howmany;i++) {
	if (game_top_fileinfo.fileinfo_version >= 20) {
		Assert(sizeof(Walls[i]) == game_fileinfo.walls_sizeof);
		if (cfread(&Walls[i], game_fileinfo.walls_sizeof, 1,LoadFile)!=1)
...
Num_walls = game_fileinfo.walls_howmany;
```

Proposed repair:
```c
if (game_fileinfo.walls_howmany < 0 || game_fileinfo.walls_howmany > MAX_WALLS)
	Error("Level has %d walls, max is %d", game_fileinfo.walls_howmany, MAX_WALLS);
/* optionally MAX_WALLS 254 (wall_num 255 must stay free in ubyte users), MAX_NUM_FUELCENS 70;
   fuelcen_create/matcen_create: if (Num_fuelcenters >= MAX_NUM_FUELCENS) Error(...) */
```

### C0346. Record sizes from the level file are used as read lengths into Walls, ActiveDoors, RobotCenters

`main/gamesave.c` load_game_data, line 950 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 0837b91f5](https://github.com/dxx-rebirth/dxx-rebirth/commit/0837b91f53dc5361682ff0bc2ac9ae378ec7080f)

For version >= 20 walls_sizeof, doors_sizeof and matcen_sizeof come from the file and are passed to cfread into one element; the Asserts that compare them with sizeof are compiled out. A larger size spills into the following elements, and for the last element of a full array (Walls[174], ActiveDoors[49], RobotCenters[19]) past the array; a huge size writes far beyond. Versions above 25 are accepted (only < 22 is rejected); Rebirth reads D1 version 26 matcens as 20 bytes and triggers in a different layout, which our code would read with the 16 byte v25 layout, giving wrong matcen fields. Whether D1 version 26 levels exist in practice is not settled.

Ours:
```c
Assert(sizeof(Walls[i]) == game_fileinfo.walls_sizeof);

if (cfread(&Walls[i], game_fileinfo.walls_sizeof, 1,LoadFile)!=1)
...
Assert( sizeof(RobotCenters[i]) == game_fileinfo.matcen_sizeof );
if (cfread(&RobotCenters[i], game_fileinfo.matcen_sizeof,1,LoadFile)!=1)
```

Proposed repair:
```c
/* replace the three Asserts */
if (game_fileinfo.walls_sizeof != sizeof(wall))
	Error("Bad wall record size %d in %s", game_fileinfo.walls_sizeof, Gamesave_current_filename);
/* likewise doors_sizeof vs sizeof(active_door), matcen_sizeof vs sizeof(matcen_info) */
```

### C0354. Level trigger links unchecked: bad segment, side or link count corrupts memory when triggered

`main/gamesave.c` load_game_data, line 1050 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 2659400a9](https://github.com/dxx-rebirth/dxx-rebirth/commit/2659400a9753591b560a07ae7e368aa14655c481)

num_links, seg[] and side[] of every trigger are taken from the level file as they are. do_link, do_il_on, do_il_off and do_matcen in switch.c loop num_links times over the 10 entry seg[]/side[] arrays (num_links > 10 reads into the next trigger and past Triggers[100]) and pass &Segments[seg[i]] and side[i] to wall_toggle / wall_illusion_on/off / trigger_matcen without any check (Assert compiles to nothing). wall_toggle reads seg->sides[side].wall_num and then writes Walls[] state; wall_illusion_off/on also follow seg->children[side] and write Walls[].flags. A broken or hostile level therefore reads and writes outside Segments/Walls when the player flies through the trigger. triggers_howmany itself is not limited to MAX_TRIGGERS either.

Ours:
```c
Triggers[i].num_links = read_short(LoadFile);
for (j=0; j<MAX_WALLS_PER_LINK; j++ )	
	Triggers[i].seg[j] = read_short(LoadFile);
...
for (i=0;i<Triggers[trigger_num].num_links;i++) {
	wall_toggle(&Segments[Triggers[trigger_num].seg[i]], Triggers[trigger_num].side[i]);
```

Proposed repair:
```c
/* after the side[] loop */
if (Triggers[i].num_links < 0 || Triggers[i].num_links > MAX_WALLS_PER_LINK)
	Triggers[i].num_links = 0;
for (j=0; j<Triggers[i].num_links; j++) {
	if (Triggers[i].seg[j] < 0 || Triggers[i].seg[j] > Highest_segment_index) {
		Triggers[i].num_links = j;
		break;
	}
	if (Triggers[i].side[j] < 0 || Triggers[i].side[j] >= MAX_SIDES_PER_SEGMENT)
		Triggers[i].side[j] = 0;
}
```

### C0335. Reactor and wall trigger link counts and segment/side values are not checked

`main/gamesave.c` load_game_data, line 1064 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth c464ddeae](https://github.com/dxx-rebirth/dxx-rebirth/commit/c464ddeae137e2e488b9268c40ae1a2dea564c13), [DXX-Rebirth 887cc34d1](https://github.com/dxx-rebirth/dxx-rebirth/commit/887cc34d1e959f1d300ba9f61eabebb41d597740)

ControlCenterTriggers is read raw (control_sizeof 42 in stock files) and Triggers[i].num_links, seg[] and side[] with read_short, all unchecked. do_controlcen_destroyed_stuff (cntrlcen.c:216), newdemo.c:2083 and do_link/do_matcen/do_il_on/do_il_off (switch.c:203-250) loop to num_links over seg[10]/side[10], so num_links > 10 reads past the arrays into the next structure or global, and a seg outside 0..Highest_segment_index or side outside 0..5 makes wall_toggle use a pointer outside Segments and then index Walls with whatever it finds, and wall_open_door writes there. Stock maxima: 4 reactor links, 9 trigger links.

Ours:
```c
ControlCenterTriggers.num_links = read_short( LoadFile );
...
Triggers[i].num_links = read_short(LoadFile);
...
for (i=0;i<ControlCenterTriggers.num_links;i++)
	wall_toggle(&Segments[ControlCenterTriggers.seg[i]], ControlCenterTriggers.side[i]);
```

Proposed repair:
```c
/* after the reactor and trigger blocks; same for each Triggers[i] */
if (ControlCenterTriggers.num_links > MAX_WALLS_PER_LINK)
	ControlCenterTriggers.num_links = MAX_WALLS_PER_LINK;
for (j=0; j<ControlCenterTriggers.num_links; j++)
	if (ControlCenterTriggers.seg[j] < 0 || ControlCenterTriggers.seg[j] > Highest_segment_index ||
	    ControlCenterTriggers.side[j] < 0 || ControlCenterTriggers.side[j] >= MAX_SIDES_PER_SEGMENT) {
		ControlCenterTriggers.num_links = j;	//drop the rest
		break;
	}
```

### C0355. Reactor trigger links unchecked: destroying the reactor toggles walls outside the arrays

`main/gamesave.c` load_game_data, line 1069 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 94cfeede5](https://github.com/dxx-rebirth/dxx-rebirth/commit/94cfeede5c62dce143d23c027b97daec3a91159a), [DXX-Rebirth f92e5e900](https://github.com/dxx-rebirth/dxx-rebirth/commit/f92e5e900eef391b1c1600023e4bc1dde8f0122b)

ControlCenterTriggers is read raw (record size 42) or field by field, without checking num_links, seg[] or side[]. do_controlcen_destroyed_stuff (cntrlcen.c:216) and the demo code (newdemo.c:2083) loop num_links times over the 10 entry arrays and call wall_toggle(&Segments[seg[i]], side[i]), which reads sides[side].wall_num and writes Walls[] state. num_links > 10 runs past the structure into other globals; a bad seg or side indexes Segments/sides out of range. In addition the structure is never cleared: a level without a control center section (control_offset -1 or control_howmany 0) keeps the links of the previous level, and savegames restore it raw (state.c:1022) without a check.

Ours:
```c
if ( sizeof(ControlCenterTriggers) == game_fileinfo.control_sizeof )	{
	if (cfread(&ControlCenterTriggers, game_fileinfo.control_sizeof,1,LoadFile)!=1)
...
	ControlCenterTriggers.num_links = read_short( LoadFile );
...
for (i=0;i<ControlCenterTriggers.num_links;i++)
	wall_toggle(&Segments[ControlCenterTriggers.seg[i]], ControlCenterTriggers.side[i]);
```

Proposed repair:
```c
/* before the control center section */
ControlCenterTriggers.num_links = 0;
/* after it */
if (ControlCenterTriggers.num_links < 0 || ControlCenterTriggers.num_links > MAX_WALLS_PER_LINK)
	ControlCenterTriggers.num_links = 0;
for (j=0; j<ControlCenterTriggers.num_links; j++)
	if (ControlCenterTriggers.seg[j] < 0 || ControlCenterTriggers.seg[j] > Highest_segment_index ||
	    ControlCenterTriggers.side[j] < 0 || ControlCenterTriggers.side[j] >= MAX_SIDES_PER_SEGMENT) {
		ControlCenterTriggers.num_links = j;
		break;
	}
```

### C0347. Object with negative segment number in a level writes Segments[-1]

`main/gamesave.c` load_game_data, line 1111 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 148c0f44c](https://github.com/dxx-rebirth/dxx-rebirth/commit/148c0f44c8579efe5babcde15b0e144e6b96eaad)

read_object reads segnum with read_short; the bogus-object test only rejects values above Highest_segment_index. An object with segnum -1 (or any negative value) is passed to obj_link, whose range Assert is compiled out, and it writes Segments[segnum].objects before the array.

Ours:
```c
if (objsegnum > Highest_segment_index)		//bogus object
	Objects[i].type = OBJ_NONE;
else {
	Objects[i].segnum = -1;			//avoid Assert()
	obj_link(i,objsegnum);
}
```

Proposed repair:
```c
if (objsegnum < 0 || objsegnum > Highest_segment_index)		//bogus object
	Objects[i].type = OBJ_NONE;
```

### C0364. Object with negative segment in a level is linked into Segments[negative]

`main/gamesave.c` load_game_data, line 1111 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 703b15ec5](https://github.com/dxx-rebirth/dxx-rebirth/commit/703b15ec53f572c3ac1d020613993191641ba326)

obj->segnum is a short read from the file; load_game_data only rejects values above Highest_segment_index. A negative value (other than via OBJ_NONE) goes to obj_link(i,objsegnum), which links the object into Segments[objsegnum].objects, writing before the Segments array, and every later use of the object's segment reads out of range.

Ours:
```c
int objsegnum = Objects[i].segnum;

if (objsegnum > Highest_segment_index)		//bogus object
	Objects[i].type = OBJ_NONE;
else {
	Objects[i].segnum = -1;			//avoid Assert()
	obj_link(i,objsegnum);
```

Proposed repair:
```c
if (objsegnum < 0 || objsegnum > Highest_segment_index)		//bogus object
	Objects[i].type = OBJ_NONE;
```

### C0351. Muzzle flash fired before a level change lights spots of the new level

`main/gamesave.c` load_game_data, line 1120 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth ead00cf5d](https://github.com/dxx-rebirth/dxx-rebirth/commit/ead00cf5d397f00e01b93703e2c617fa0c333cf6)

Muzzle_data is never cleared on level load. cast_muzzle_flash_light computes time_since_flash as a short from the real-time clock, so after a gap of seconds the value is the low 16 bits taken as signed: with about 83% probability it is below FLASH_LEN (F1_0/3) and the flash is applied with the old segnum and position in the new mine, negative values even brighter than a fresh flash, until a frame falls into the 1/6 s window per second that clears it. Concrete case: firing while flying into the secret exit (switch.c calls PlayerFinishedLevel(1) without a rendered exit sequence). The same short wrap makes a flash shot just before opening a menu or pausing reappear afterwards.

Ours:
```c
short	time_since_flash;
...
if (Muzzle_data[i].create_time) {
	time_since_flash = current_time - Muzzle_data[i].create_time;
	if (time_since_flash < FLASH_LEN_FIXED_SECONDS)
```

Proposed repair:
```c
/* gamesave.c (include laser.h), load_game_data */
for (i=0; i<MUZZLE_QUEUE_MAX; i++)
	Muzzle_data[i].create_time = 0;
/* lighting.c cast_muzzle_flash_light */
fix	time_since_flash;
```

### C0359. Wall explosion still running at level change continues on the new level, corrupts segments

`main/gamesave.c` load_game_data, line 1120 · memory or data corruption · normal play, 1.5 data · source: DXX-Rebirth, current code

expl_wall_list is cleared only by init_exploding_walls() in init_game() (game.c:520), which runs once at startup. An entry lives 1 s of game frames; frames stop while a menu is open and do_exploding_wall_frame is also skipped during the endlevel sequence and demo playback. Blowing a blastable wall and then aborting the game (Esc, Yes) or loading a savegame within that second leaves the entry; the first frames of the next level (new game, savegame or demo load all go through load_level) use the old segnum/sidenum on the new mine. After 3/4 s it reads Walls[seg->sides[sidenum].wall_num] (Walls[-1] if that side has no wall), WallAnims[garbage], Segments[seg->children[sidenum]] (Segments[-1] for a solid side) and wall_set_tmap_num writes csegp->sides[cside] with cside possibly -1; it also spawns up to 32 explosions, a quarter of them damaging, on that side of the new level.

Ours:
```c
game.c init_game():	init_exploding_walls();
fireball.c do_exploding_wall_frame():
a = Walls[seg->sides[sidenum].wall_num].clip_num;
n = WallAnims[a].num_frames;
csegp = &Segments[seg->children[sidenum]];
cside = find_connect_side(seg, csegp);
wall_set_tmap_num(seg,sidenum,csegp,cside,a,n-1);
```

Proposed repair:
```c
#include "fireball.h"
...
	clear_transient_objects(1);		//1 means clear proximity bombs
	init_exploding_walls();
```

### C0333. Door wall without a back wall or child segment makes door code write out of bounds

`main/gamesave.c` load_game_data, line 1123 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 57bf5d6e4](https://github.com/dxx-rebirth/dxx-rebirth/commit/57bf5d6e411b5f9497e08753948f39b73c082030)

load_game_data accepts any WALL_DOOR. wall_open_door (wall.c:414-418) takes Segments[seg->children[side]] and find_connect_side; with child -1 it uses Segments[-1], with a back side that has no wall it executes Walls[-1].state = WALL_DOOR_OPENING, a write before the Walls array; the result is also stored as back_wallnum. The Assert(Connectside != -1) is compiled out; wall_close_door and the other find_connect_side users at wall.c:281-734 do the same. Stock levels pair their doors; one-sided doors come only from damaged or foreign-editor levels (whether real custom levels contain them is not settled).

Ours:
```c
csegp = &Segments[seg->children[side]];
Connectside = find_connect_side(seg, csegp);
Assert(Connectside != -1);

Walls[csegp->sides[Connectside].wall_num].state = WALL_DOOR_OPENING;
```

Proposed repair:
```c
/* load_game_data, after Num_walls is set */
for (i=0; i<=Highest_segment_index; i++)
	for (j=0; j<MAX_SIDES_PER_SEGMENT; j++) {
		int w = Segments[i].sides[j].wall_num, c = Segments[i].children[j], cs;
		if (w == -1 || Walls[w].type != WALL_DOOR) continue;
		cs = (c < 0) ? -1 : find_connect_side(&Segments[i], &Segments[c]);
		if (cs == -1 || Segments[c].sides[cs].wall_num == -1)
			Segments[i].sides[j].wall_num = -1;
	}
```

### C0334. Bad wall trigger number, or one-shot trigger with plain back wall, indexes Triggers out of bounds

`main/gamesave.c` load_game_data, line 1141 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth c58d26a79](https://github.com/dxx-rebirth/dxx-rebirth/commit/c58d26a7918f6c7de5d0a59a6e3362bf0ff7e6ab)

Walls[i].trigger (signed char) is copied from the file unchecked. check_trigger only tests -1, so values 100..127 or -2..-128 index past Triggers[100] in check_trigger_sub/do_link and are written by 'flags &= ~TRIGGER_ON'; values >= Num_triggers but < 100 use a stale trigger of an earlier level. Separately, in check_trigger the TRIGGER_ONE_SHOT path takes the back wall's trigger without a -1 test, so a one-shot trigger whose back wall has no trigger clears bit 16 in the byte at Triggers[-1].flags, memory before the array. No stock 1.5 level has a one-shot trigger (checked all 30 levels in DESCENT.HOG), so this needs custom levels.

Ours:
```c
trigger_num = Walls[wall_num].trigger;

if (trigger_num == -1)
	return;
...
ctrigger_num = Walls[wall_num].trigger;

Triggers[ctrigger_num].flags &= ~TRIGGER_ON;
```

Proposed repair:
```c
/* load_game_data, after Num_triggers is set */
for (i=0; i<Num_walls; i++)
	if (Walls[i].trigger < -1 || Walls[i].trigger >= Num_triggers)
		Walls[i].trigger = -1;
/* switch.c check_trigger */
ctrigger_num = Walls[wall_num].trigger;
if (ctrigger_num != -1)
	Triggers[ctrigger_num].flags &= ~TRIGGER_ON;
```

### C0378. trace_segs can recurse without end and overflow the stack; the DOS guard is stubbed out

`main/gameseg.c` trace_segs, line 852 · crash or hang · normal play, 1.5 data · source: [Chocolate Descent c04984e22](https://github.com/InsanityBringer/ChocolateDescent/commit/c04984e22ab853f63da9274b912df8417cc008c1), [DXX-Rebirth dbf4d5583](https://github.com/dxx-rebirth/dxx-rebirth/commit/dbf4d55839212f652a5e7d5600853560ec7be35b)

The only recursion limit is stackavail() < 1024, and our stackavail() (arch/dos/dos.c:113) always returns 64*1024, so it never fires; on DOS it ended deep recursion by returning oldsegnum. trace_segs has no visited marks: side_dists is local, so after A recurses into B, B can recurse back into A, which picks B again. That happens when both segments see the point behind their shared side: for a slightly bent two-face side whose bend is within PLANE_DIST_TOLERANCE both sides count as 'pokes in' and use 'behind either face', and a point far enough from the hinge between the two face planes is behind one face for A and behind the other for B. Choco removed the same check and got a reported stack overflow; whether stock levels and object positions produce such a point was not settled. Seen in the scripted play test: the unfixed game crashed on level 25 with a stack overflow from endless recursion in trace_segs.

Ours:
```c
if (stackavail() < 1024) {		//if no debugging, we'll get past assert
...
	return oldsegnum;				//just say we're in this segment and be done with it
}
...
check = trace_segs(p0,seg->children[biggest_side]);	//trace into adjacent segment
```

Proposed repair:
```c
int trace_segs(vms_vector *p0,int oldsegnum,int depth)
...
	if (depth > 1024)		/* replaces the stackavail() test */
		return oldsegnum;
...
				check = trace_segs(p0,seg->children[biggest_side],depth+1);
/* find_point_seg: */
		newseg = trace_segs(p,segnum,0);
```

### C0373. Automap reads Automap_visited[-2] at the exit side; other layouts write out of bounds

`main/gameseg.c` set_segment_depths, line 1883 · minor · normal play, 1.5 data · source: [DXX-Rebirth f817a7e60](https://github.com/dxx-rebirth/dxx-rebirth/commit/f817a7e603d5a97084379b94245f01b57c6b8ee9)

Stock D1 levels mark the exit side with child -2 (endlevel.c:1677 and game.c:3445 search for it). set_segment_depths only skips -1, so when the BFS from the player reaches the exit segment (it is marked visited as soon as render_segment draws it, render.c:776) it reads segbuf[-2], two bytes before Automap_visited. If that byte is nonzero it writes visited[-2] on its own stack, writes segbuf[-2], queues -2 and then reads Segments[-2].children. In our current i386 binary Automap_visited is at 0x08238260 and the two bytes before it are alignment padding after the 4 byte pointer name_canv, so they read 0 and nothing else happens; any other link layout (the planned m68k build) can turn this into stack and data writes.

Ours:
```c
childnum = Segments[curseg].children[i];
if (childnum != -1)
	if (segbuf[childnum])
		if (!visited[childnum]) {
			visited[childnum] = 1;
			segbuf[childnum] = parent_depth+1;
			queue[tail++] = childnum;
		}
```

Proposed repair:
```c
childnum = Segments[curseg].children[i];
if (IS_CHILD(childnum))
	if (segbuf[childnum])
		if (!visited[childnum]) {
```

### C0374. Segments over 255 steps away vanish from the automap and lose their visited flag

`main/gameseg.c` set_segment_depths, line 1887 · wrong drawing · third-party levels or missions · source: [DXX-Rebirth f817a7e60](https://github.com/dxx-rebirth/dxx-rebirth/commit/f817a7e603d5a97084379b94245f01b57c6b8ee9), [DXX-Rebirth 05244122b](https://github.com/dxx-rebirth/dxx-rebirth/commit/05244122bde75921535d567e47ffe2ea7bcbc5d6)

The BFS depths are written into Automap_visited itself (ubyte). A visited segment 255 steps from the player gets parent_depth+1 = 256, stored as 0, which means 'not visited': the automap does not draw it, its children restart at depth 1, and the 0 stays in Automap_visited (and in savegames, state.c:756) until the segment is rendered again. The 'if (depth == 0) depth = 255' after the first store tests the wrong variable and never fires. Needs a chain of more than 255 seen segments; whether a stock level has one was not checked, a user level with a long tunnel has.

Ours:
```c
segbuf[start_seg] = depth++;

if (depth == 0)
	depth = 255;
...
			segbuf[childnum] = parent_depth+1;
```

Proposed repair:
```c
			segbuf[childnum] = (parent_depth < 255) ? parent_depth+1 : 255;
```

### C0383. Level with more than 8 player starts writes past Player_init and Players

`main/gameseq.c` gameseq_init_network_players, line 414 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 5a64ee513](https://github.com/dxx-rebirth/dxx-rebirth/commit/5a64ee5132fb6028f987bf46f5ab125fcda0a735)

Every OBJ_PLAYER/OBJ_GHOST object of the level (in single player and anarchy; in coop the first one plus all OBJ_COOP) is stored at index k++ without a bound. Player_init and Players have MAX_PLAYERS = 8 entries (gameseq.c:338-339). A level file with 9 or more player objects writes Player_init[8..] over the globals that follow (MaxNumNetPlayers, NumNetPlayerPositions, ...) and Players[8..].objnum past the Players array, and NumNetPlayerPositions becomes larger than 8, which later loops use as a bound.

Ours:
```c
Player_init[k].pos = Objects[i].pos;
Player_init[k].orient = Objects[i].orient;
Player_init[k].segnum = Objects[i].segnum;
Players[k].objnum = i;
Objects[i].id = k;
k++;
```

Proposed repair:
```c
if (k < MAX_PLAYERS) {
	Player_init[k].pos = Objects[i].pos;
	...
	k++;
} else
	obj_delete(i);
```

### C0385. After a demo has played, fusion gives no warm-up sound and no overcharge damage for a long time

`main/gameseq.c` init_player_stats_level, line 569 · wrong game behaviour · demo file · source: [DXX-Rebirth 34db780db](https://github.com/dxx-rebirth/dxx-rebirth/commit/34db780dbf47f70e84dbf5e44cfe2a45c2496d1c)

Fusion_next_sound_time is reset only in state.c:1040 (restoring a savegame). Demo playback loads GameTime from the demo (newdemo.c:1956), including the title-screen demos, so after a game, a demo and a new game GameTime can be far below the stamp left by the earlier charging. game.c:3271 tests 'Fusion_next_sound_time < GameTime' without a plausibility bound, so the warm-up sound, the robot awareness event and the self damage at overcharge stay off until GameTime catches up (minutes to hours). This is a cause separate from the 9.1 hour GameTime wrap in BUGS.md.

Ours:
```c
Last_laser_fired_time = Next_laser_fire_time = GameTime; // added by RH, solved demo playback bug
(game.c:3271)
if (Fusion_next_sound_time < GameTime) {
```

Proposed repair:
```c
extern fix Fusion_next_sound_time;
...
	Last_laser_fired_time = Next_laser_fire_time = GameTime; // added by RH, solved demo playback bug
	Fusion_next_sound_time = GameTime;
```

### C0394. Overlay texture number from the level file indexes TmapInfo out of bounds

`main/gameseq.c` set_sound_sources, line 704 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b86072941](https://github.com/dxx-rebirth/dxx-rebirth/commit/b860729412886c9997264208f9f5cb8534db2ea5)

gamemine.c:250 and :382 read tmap_num2 from the level without a range check. set_sound_sources uses tm&0x3fff (0..16383) as index into TmapInfo[MAX_TEXTURES=800], then the eclip_num found there as index into Effects[]. A damaged level reads outside both arrays and can start a garbage sound number; the renderer uses the same unchecked number. Entries between NumTextures and 800 are zero, so their eclip_num is 0, not -1, and they play the sound of Effects[0].

Ours:
```c
if ((tm=seg->sides[sidenum].tmap_num2) != 0)
	if ((ec=TmapInfo[tm&0x3fff].eclip_num)!=-1)
		if ((sn=Effects[ec].sound_num)!=-1) {
```

Proposed repair:
```c
/* gamemine.c, after reading tmap_num2 (both loaders) */
if ((Segments[segnum].sides[sidenum].tmap_num2 & 0x3fff) >= NumTextures)
	Segments[segnum].sides[sidenum].tmap_num2 = 0;
```

### C0396. Anarchy player dying in the mine on the last level enters the high score list

`main/gameseq.c` DoPlayerDead, line 1310 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 7c083d083](https://github.com/dxx-rebirth/dxx-rebirth/commit/7c083d0834140c75d766a1dc0d99b50301335597)

PlayerFinishedLevel guards the high score call with was_multi, but DoPlayerDead does not: in an anarchy game on the last level with the reactor destroyed, a player who dies in the mine gets rval = AdvanceLevel(0) = 1 and scores_maybe_add_player(0) puts his anarchy score into the single player table of the built-in mission. scores_maybe_add_player has no multiplayer check. Multiplayer only.

Ours:
```c
if (rval) {
	if (Current_mission_num == 0)
		scores_maybe_add_player(0);
	longjmp( LeaveGame, 0 );		// Exit out of game loop
}
```

Proposed repair:
```c
/* scores.c, start of scores_maybe_add_player() */
if ((Game_mode & GM_MULTI) && !(Game_mode & GM_MULTI_COOP))
	return;
```

### C0691. Anarchy game ending after death in the mine enters the high score table

`main/gameseq.c` DoPlayerDead, line 1310 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth, since its first commit](https://github.com/dxx-rebirth/dxx-rebirth/blob/5bdea2b5a41e71a9e5315ed559f1b2021e1c0a98/main/scores.c)

Code as claimed. DoPlayerDead, after the reactor blew and the player died in the mine, calls scores_maybe_add_player when AdvanceLevel reports the end of the game, without the !was_multi test that the normal end-of-level path in PlayerFinishedLevel has (line 1140). scores_maybe_add_player itself has no GM_MULTI check, so a multiplayer score is put into the single-player table and the blocking high score menus run.

Ours:
```c
		if (rval) {
			if (Current_mission_num == 0)
				scores_maybe_add_player(0);
			longjmp( LeaveGame, 0 );		// Exit out of game loop
		}
```

Proposed repair:
```c
scores_maybe_add_player, at the top:
	if ((Game_mode & GM_MULTI) && !(Game_mode & GM_MULTI_COOP))
		return;
```

### C0397. Wall explosion still running when the level changes continues on the new level

`main/gameseq.c` StartNewLevelSub, line 1417 · memory or data corruption · normal play, 1.5 data · source: [DXX-Redux dd2c67b60](https://github.com/dxx-redux/dxx-redux/commit/dd2c67b60614b91c1b365568d330c2d322618969)

expl_wall_list is cleared only by init_game at program start (game.c:520). An exploding wall lasts EXPL_WALL_TIME = 1 s of game time; blowing up a blastable wall and within that second aborting the game and starting a new one, or loading a savegame (Alt+F3), leaves the slot active. do_exploding_wall_frame then uses the old segnum/sidenum in the new level: Walls[seg->sides[sidenum].wall_num] with wall_num possibly -1, Segments[seg->children[sidenum]] with child possibly -1, and wall_set_tmap_num writes texture numbers into that side and into csegp->sides[cside] (cside -1 if not connected), plus damaging explosions at that side.

Ours:
```c
reset_special_effects();

#ifdef NETWORK
if (Network_rejoined == 1)
```

Proposed repair:
```c
	reset_special_effects();
	init_exploding_walls();
```

### C0392. Deathmatch respawn divides by zero on a level without player starts

`main/gameseq.c` InitPlayerPosition, line 1481 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth fe360b18e](https://github.com/dxx-rebirth/dxx-rebirth/commit/fe360b18e3bc797b1ad16d69d436487377def431)

In an anarchy game a random respawn picks rand() % NumNetPlayerPositions; NumNetPlayerPositions is the count of player objects found in gameseq_init_network_players and is 0 for a level without them. With fewer starts than players, players beyond the count keep the objnum of the previous level. Multiplayer only.

Ours:
```c
NewPlayer = rand() % NumNetPlayerPositions;
```

Proposed repair:
```c
	else if (random == 1 && NumNetPlayerPositions > 0)
	{
```

### C0395. Multiplayer respawn deletes all shots and explosions and disables matcens locally

`main/gameseq.c` StartLevel, line 1571 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth a9c07f81e](https://github.com/dxx-rebirth/dxx-rebirth/commit/a9c07f81e72ad50bf626558d797dfae689230ecc)

StartLevel runs at level start and at every respawn (DoPlayerDead -> StartLevel(1)). It calls disable_matcens and clear_transient_objects(0) also in multiplayer, so on the respawning player's machine only, all weapons in flight (except proximity bombs), fireballs, debris and exploding objects of other players and robots vanish and matcens stop, while the other machines keep them. Multiplayer only.

Ours:
```c
disable_matcens();

clear_transient_objects(0);		//0 means leave proximity bombs
```

Proposed repair:
```c
if (!(Game_mode & GM_MULTI)) {
	disable_matcens();
	clear_transient_objects(0);		//0 means leave proximity bombs
}
```

### C0408. Homing warning beeps twice in demo playback

`main/gauges.c` play_homing_warning, line 813 · wrong sound · demo file · source: [DXX-Redux 1de4e759a](https://github.com/dxx-redux/dxx-redux/commit/1de4e759a288dd3491c48f0543c0bcc557bb99a1)

While recording, digi_play_sample records each warning beep as a sound event (arch/sdl/digi.c:518) and gauges.c:2144 records the homing distance. In playback the sound event is replayed and ND_EVENT_HOMING_DISTANCE sets homing_object_dist (newdemo.c:2469), so play_homing_warning, called from game_render_frame, starts its own beeps on top. digi_play_sample does not stop a running instance, so the beeps overlap.

Ours:
```c
if (Endlevel_sequence || Player_is_dead)
	return;
```

Proposed repair:
```c
if (Endlevel_sequence || Player_is_dead || Newdemo_state == ND_STATE_PLAYBACK)
	return;
```

### C0406. Homing missile warning beep stays silent after loading a game

`main/gauges.c` play_homing_warning, line 823 · wrong sound · savegame · source: [DXX-Rebirth 21c844b37](https://github.com/dxx-rebirth/dxx-rebirth/commit/21c844b377a676fafb49d218a7296c418aa475a8), [DXX-Rebirth 9d1a37444](https://github.com/dxx-rebirth/dxx-rebirth/commit/9d1a374447d2f84c4642a4c4da49609abd0d1183)

Last_warning_beep_time[] is never reset. Loading a savegame sets GameTime to the saved value (state.c:873), demo playback to the demo's (newdemo.c:1956). If a homing missile beeped after the save was made, GameTime - Last_warning_beep_time is negative after loading and the beep stays silent until GameTime passes the old stamp, which is as long as the time played since that save.

Ours:
```c
if (GameTime - Last_warning_beep_time[VR_current_page] > beep_delay/2) {
	digi_play_sample( SOUND_HOMING_WARNING, F1_0 );
	Last_warning_beep_time[VR_current_page] = GameTime;
```

Proposed repair:
```c
if (GameTime - Last_warning_beep_time[VR_current_page] > beep_delay/2 ||
    Last_warning_beep_time[VR_current_page] > GameTime) {
```

### C0405. Bad primary weapon number from a savegame prints an uninitialised string

`main/gauges.c` hud_show_weapons, line 948 · minor · damaged or hostile file · source: DXX-Rebirth, current code

state.c:911 reads Primary_weapon as one byte from the savegame without a range check. The switch in hud_show_weapons has no default, so for a value above 4 weapon_str[32] stays uninitialised and gr_get_string_size/gr_printf read it until a zero byte. The same value has already been passed to select_weapon (state.c:914), which indexes weapon tables with it, so the range check belongs in state.c.

Ours:
```c
switch (Primary_weapon) {
	case 0:
	...
	case 4:
		strcpy(weapon_str, TXT_W_FUSION_S);
		break;
	#endif
}
gr_get_string_size(weapon_str, &w, &h, &aw );
```

Proposed repair:
```c
/* state.c after fread of Primary_weapon / Secondary_weapon */
if (Primary_weapon < 0 || Primary_weapon >= MAX_PRIMARY_WEAPONS)
	Primary_weapon = 0;
/* gauges.c switch */
	default:
		weapon_str[0] = 0;
		break;
```

### C0404. Demo playback shows the lives left from the last game played

`main/gauges.c` hud_show_lives, line 1080 · wrong drawing · demo file · source: [DXX-Rebirth 4504f3602](https://github.com/dxx-rebirth/dxx-rebirth/commit/4504f3602a4df16836736a87ebfb15fc19500f90)

Demos do not record the number of lives (newdemo.c has no lives handling) and playback never sets Players[Player_num].lives. hud_show_lives and sb_show_lives draw that value, so a single player demo shows the lives of the last game played (none after program start, since the value is 0).

Ours:
```c
else if (Players[Player_num].lives > 1)  {
	...
	gr_printf(22, 3, "x %d", Players[Player_num].lives-1);
```

Proposed repair:
```c
/* start of hud_show_lives() and sb_show_lives() */
if (Newdemo_state == ND_STATE_PLAYBACK)
	return;
```

### C0398. Lives counter wraps from 255 to 0

`main/gauges.c` add_points_to_score, line 1214 · wrong game behaviour · third-party levels or missions · source: [DXX-Redux 9fd90f035](https://github.com/dxx-redux/dxx-redux/commit/9fd90f03513663ce1372c8cfa723b7a73c4219fa)

player.lives is a ubyte. add_points_to_score, add_bonus_points_to_score (line 1243) and the extra life powerup (powerup.c:351) add lives without a limit. At 256 lives the count becomes 0: the HUD shows no ships, the end level ship bonus and the 'finished the game' checks that test lives are skipped, and the next death makes lives-- = 255 again. Needs 252 extra lives in one game (12.6 million points or many extra life powerups), so a user mission, not the stock one.

Ours:
```c
Players[Player_num].lives += Players[Player_num].score/EXTRA_SHIP_SCORE - prev_score/EXTRA_SHIP_SCORE;
(powerup.c)
Players[Player_num].lives++;
```

Proposed repair:
```c
{
	int lives = Players[Player_num].lives + Players[Player_num].score/EXTRA_SHIP_SCORE - prev_score/EXTRA_SHIP_SCORE;
	Players[Player_num].lives = (lives > 255) ? 255 : lives;
}
(powerup.c)
if (Players[Player_num].lives < 255)
	Players[Player_num].lives++;
```

### C0403. Unterminated callsign from a damaged demo overflows the kill list name buffer

`main/gauges.c` hud_show_kill_list, line 2045 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 44d1924e9](https://github.com/dxx-rebirth/dxx-rebirth/commit/44d1924e96464f7f624c06467fbccaedbbf6304b)

hud_show_kill_list copies Netgame.team_name[i] or Players[].callsign (9 bytes each) with strcpy into char name[9]. In demo playback of a multiplayer demo these come from nd_read_string (newdemo.c:1026), which reads a length byte and that many bytes without adding a terminator or checking the 9 byte size. A demo with length 9 and no NUL leaves the name unterminated and strcpy copies the following player fields into the stack buffer; a length above 9 already overflows Players[] in nd_read_string. Network packets are a second source (multiplayer).

Ours:
```c
char name[9];
...
if (Show_kill_list == 2)
	strcpy(name, Netgame.team_name[i]);
else
	strcpy(name,Players[player_num].callsign);	// Note link to above if!!
```

Proposed repair:
```c
if (Show_kill_list == 2)
	strncpy(name, Netgame.team_name[i], sizeof(name)-1);
else
	strncpy(name, Players[player_num].callsign, sizeof(name)-1);
name[sizeof(name)-1] = 0;
```

### C0412. HUD message text containing '%' is re-used as printf format: garbage or crash

`main/hud.c` HUD_render_message_frame, line 261 · crash or hang · demo file · source: [DXX-Rebirth 402744ea4](https://github.com/dxx-rebirth/dxx-rebirth/commit/402744ea48014b5b436c78df1fb9df1c89487a90), [DXX-Rebirth 66668712b](https://github.com/dxx-rebirth/dxx-rebirth/commit/66668712bf1669d16e0797a5f95e54f85a39ee71)

HUD_init_message formats into HUD_messages, and HUD_render_message_frame then passes the stored text as the format string of gr_printf (vsprintf into a 1000 byte buffer), in both the full-screen and the status bar branch. Demo playback (newdemo.c ND_EVENT_HUD_MESSAGE) also calls HUD_init_message(hud_msg) with the recorded text as format, a third interpretation. Chat input (multi_message_input_sub) accepts '%'; multi_do_message and the local 'Sending' echo put the typed text into the HUD, and recording stores every HUD message, so a demo recorded in a netgame (also by DOS 1.5) where someone typed e.g. '%s' crashes on playback; a damaged demo does the same. In a netgame every receiver and the sender crash at once (mp, IPX stub now). No stock single player message contains '%'.

Ours:
```c
gr_printf((grd_curcanv->cv_bitmap.bm_w-w)/2, ycrd, message );
...
gr_printf((grd_curcanv->cv_bitmap.bm_w-w)/2,y, &HUD_messages[n][0] );
/* newdemo.c ND_EVENT_HUD_MESSAGE */
nd_read_string(&(hud_msg[0]));
if (nd_bad_read) { done = -1; break; }
HUD_init_message( hud_msg );
```

Proposed repair:
```c
/* hud.c, both places */
gr_string((grd_curcanv->cv_bitmap.bm_w-w)/2, ycrd, message );
gr_string((grd_curcanv->cv_bitmap.bm_w-w)/2,y, &HUD_messages[n][0] );
/* newdemo.c */
HUD_init_message( "%s", hud_msg );
/* multi.c:1003 likewise: HUD_init_message("%s", feedback_result); */
```

### C0414. Repeated HUD message deletes the oldest of three shown messages

`main/hud.c` HUD_init_message, line 297 · minor · normal play, 1.5 data · source: [DXX-Rebirth 9933bb81c](https://github.com/dxx-rebirth/dxx-rebirth/commit/9933bb81ce1845c42a022ac379cddc189960126f)

The ring has 4 slots and holds at most 3 messages. With 3 messages shown (temp==hud_first), the code drops the oldest one (hud_first++, HUD_nmessages--) before it compares the new text with the last message. If the new text is a duplicate it returns without adding it, so the ring now holds 2 messages and the oldest one vanished early. Happens when e.g. two other messages are up and the same pickup or 'already have' message repeats.

Ours:
```c
temp = (hud_last+1) % HUD_MAX_NUM;
if ( temp==hud_first )	{
	hud_first = (hud_first+1) % HUD_MAX_NUM;
	HUD_nmessages--;
}
if (last_message && (!strcmp(last_message, message))) {
	HUD_message_timer = F1_0*3;
	return;
}
```

Proposed repair:
```c
if (last_message && (!strcmp(last_message, message))) {
	HUD_message_timer = F1_0*3;
	return;
}
temp = (hud_last+1) % HUD_MAX_NUM;
if ( temp==hud_first )	{
	hud_first = (hud_first+1) % HUD_MAX_NUM;
	HUD_nmessages--;
}
```

### C0417. '-socket' as last command line argument crashes at start-up

`main/inferno.c` main, line 914 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

FindArg returns the index of '-socket'; when it is the last argument Args[t+1] is Args[Num_args], a NULL entry of the static char *Args[100], and atoi(NULL) segfaults in glibc. Reached unless -nonetwork is given. Trigger is a malformed command line, not a file. Same pattern: config.c '-volume' (atoi), piggy.c '-piggy' and text.c '-text' (NULL file name passed on).

Ours:
```c
if ((t=FindArg("-socket")))
	socket = atoi( Args[t+1] );
```

Proposed repair:
```c
if ((t=FindArg("-socket")) && t+1 < Num_args)
	socket = atoi( Args[t+1] );
```

### C0426. Controls screen reads past label tables for bad pilot file bindings, may crash

`main/kconfig.c` kc_drawitem, line 942 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 819f6b0bd](https://github.com/dxx-rebirth/dxx-rebirth/commit/819f6b0bdd0a156d9e0abd55fceeeb15bc439754)

Binding values come raw from the pilot file (kc_set_controls only normalises BT_INVERT, so invert_text is safe). kc_drawitem uses them as index into mousebutton_text[3], mouseaxis_text[2], joyaxis_text[4] and joybutton_text[28], then uses the int found there as index into Text_string[]; a value like 200 reads a random int and Text_string[random] gives a wild pointer for strncpy. Reached when the player opens the mouse or joystick controls screen. The kc_set_controls range check given for C0421/C0422 fixes this too.

Ours:
```c
strncpy( btext, Text_string[mousebutton_text[item->value]], sizeof(btext)-1 ); break;
strncpy( btext, Text_string[mouseaxis_text[item->value]], sizeof(btext)-1 ); break;
if ( joybutton_text[item->value] !=-1 )
strncpy( btext, Text_string[joyaxis_text[item->value]], sizeof(btext)-1 ); break;
```

Proposed repair:
```c
/* range check in kc_set_controls as for C0421/C0422, or here: */
case BT_MOUSE_BUTTON:
	if (item->value < 3)
		strncpy( btext, Text_string[mousebutton_text[item->value]], sizeof(btext)-1 );
	else
		sprintf( btext, "BTN%d", item->value );
	break;
```

### C0425. After 9.1 h uptime joystick input is applied although keyboard or mouse is selected

`main/kconfig.c` controls_read_all, line 1423 · minor · long session · source: [DXX-Rebirth e6b7867b2](https://github.com/dxx-rebirth/dxx-rebirth/commit/e6b7867b27de0d7ee65dea3a55fa8b725618db10)

The 10 Hz throttle branch sets use_joystick=1 without checking Config_control_type; only the reading branch checks 1..4. With keyboard (0) or mouse (5) selected, LastReadTime keeps its last value (0 if no joystick was read). timer_get_fixed_seconds() goes negative after 32768 s since start; with LastReadTime 0 the condition stays true for the next 9.1 h, so joystick buttons and the stale joy_axis[] values are used with the kc_joystick bindings left from an earlier joystick type. With LastReadTime > 0 the window is only 0.1 s after the wrap (and 0.1 s after a type switch, which a menu visit already covers).

Ours:
```c
if ( (LastReadTime + JOYSTICK_READ_TIME > ctime) && (Config_control_type!=CONTROL_THRUSTMASTER_FCS) ) {
	if ((ctime < 0) && (LastReadTime > 0))
		LastReadTime = ctime;
	use_joystick=1;
} else if ((Config_control_type>0) && (Config_control_type<5) ) {
```

Proposed repair:
```c
if ( (Config_control_type>0) && (Config_control_type<5) &&
     (LastReadTime + JOYSTICK_READ_TIME > ctime) && (Config_control_type!=CONTROL_THRUSTMASTER_FCS) ) {
```

### C0418. Mouse turning gets slower the higher the frame rate

`main/kconfig.c` controls_read_all, line 1465 · wrong game behaviour · high frame rate · source: [DXX-Rebirth 2badf8fcd](https://github.com/dxx-rebirth/dxx-rebirth/commit/2badf8fcde5173e545cdc74e39577a8e8fb94753)

dx/dy are the mouse counts since the last frame, so their sum over a second depends only on the hand movement. Each frame's count is multiplied by FrameTime, so the turn per second for the same movement is proportional to FrameTime: at 150 fps a fifth of the turn at 30 fps; on a slow m68k much more. Keyboard and joystick give a rate independent of fps.

Ours:
```c
mouse_get_delta( &dx, &dy );
mouse_axis[0] = (dx*FrameTime)/35;
mouse_axis[1] = (dy*FrameTime)/25;
```

Proposed repair:
```c
/* same sensitivity as the original at about 31 fps */
mouse_axis[0] = dx*60;
mouse_axis[1] = dy*85;
```

### C0424. Keyboard turn and pitch ramp takes 8 frames, so its duration depends on fps

`main/kconfig.c` controls_read_all, line 1508 · minor · high frame rate · source: [DXX-Rebirth 731fb5204](https://github.com/dxx-rebirth/dxx-rebirth/commit/731fb5204ee0ae7a502d9a00cb349c00e60fda49)

pitch_time and heading_time are kept across frames; a held key adds about FrameTime/16 (pitch) or FrameTime/8 (heading) per frame until the clamp at FrameTime/2 or FrameTime. Full rate is reached after 8 frames: about 0.27 s at 30 fps, 0.05 s at 150 fps, over 0.5 s at m68k frame rates. The ramp itself is Parallax's design; only its length in frames instead of seconds makes the feel fps dependent.

Ours:
```c
k0 = speed_factor*key_down_time( kc_keyboard[0].value )/2;
if ( kc_keyboard[0].value < 255 ) kp += k0/PH_SCALE;
Controls.pitch_time += kp;
...
if ( kc_keyboard[4].value < 255 ) kh -= k4/PH_SCALE;
Controls.heading_time += kh;
```

Proposed repair:
```c
/* guess, untested: step scaled so the ramp lasts 8/30 s at any fps */
if ( kc_keyboard[0].value < 255 ) kp += fixmul(k0, FrameTime*30/PH_SCALE);
/* same for k1..k3 and k4..k7 */
```

### C0421. Damaged pilot file control bindings index mouse and axis arrays out of range

`main/kconfig.c` controls_read_all, line 1535 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 810ccd037](https://github.com/dxx-rebirth/dxx-rebirth/commit/810ccd037dd2791653be5fddb4e6140929d3787b)

read_player_file freads kconfig_settings raw and kc_set_controls copies them into kc_joystick/kc_mouse, only forcing BT_INVERT items to 0/1. controls_read_all checks only value < 255. A mouse button value 3..254 makes mouse_button_down_count/_down_time (arch/sdl/mouse.c) read and WRITE Mouse.num_downs[]/time_went_down[] past the 11 entries of the static struct; 1<<value for value >= 32 is undefined. Axis values >= 4 read past the global joy_axis[4], values >= 2 past the local mouse_axis[2] on the stack, giving random pitch/turn/thrust every frame. The config screen only produces valid values; joystick buttons are bounded in arch/sdl/joy.c.

Ours:
```c
Controls.pitch_time -= (mouse_axis[kc_mouse[13].value]*Config_joystick_sensitivity)/8;
Controls.pitch_time -= (joy_axis[kc_joystick[13].value]*Config_joystick_sensitivity)/8;
if ((use_mouse)&&(kc_mouse[5].value<255)) slide_on |= mouse_buttons & (1<<kc_mouse[5].value);
if ((use_mouse)&&(kc_mouse[0].value < 255 )) Controls.fire_primary_down_count += mouse_button_down_count(kc_mouse[0].value);
```

Proposed repair:
```c
/* kc_set_controls, after copying each value */
if ((kc_mouse[i].type == BT_MOUSE_BUTTON && kc_mouse[i].value >= 3) ||
    (kc_mouse[i].type == BT_MOUSE_AXIS && kc_mouse[i].value >= 2))
	kc_mouse[i].value = 255;
/* joystick loop */
if ((kc_joystick[i].type == BT_JOY_AXIS && kc_joystick[i].value >= 4) ||
    (kc_joystick[i].type == BT_JOY_BUTTON && kc_joystick[i].value >= 28))
	kc_joystick[i].value = 255;
```

### C0423. Cruise control speed ramps per frame: much faster at high frame rate

`main/kconfig.c` controls_read_all, line 1862 · wrong game behaviour · high frame rate · source: [DXX-Rebirth 03e026756](https://github.com/dxx-rebirth/dxx-rebirth/commit/03e026756ee700702d17dc314847a9f0c62223ff)

key_down_time of a held key is about the frame's length, so fixdiv(key_down_time*5, FrameTime) adds about 5.0 per frame: 0 to 100% in 20 frames, 0.13 s at 150 fps, 0.7 s at 30 fps, several seconds on a slow m68k. The division by FrameTime is also a risk: fixdiv is an idiv (arch/x86/inline.asm) and our div0_init does nothing, so FrameTime 0 would kill the program; in the game calc_frame_time runs first and keeps FrameTime >= 1/150 s, only the paused automap sets FrameTime=t2-t1 unclamped (0 needs an automap frame shorter than one timer tick, not seen).

Ours:
```c
if ( kc_keyboard[38].value < 255 ) Cruise_speed += fixdiv(speed_factor*key_down_time(kc_keyboard[38].value)*5,FrameTime);
if ( kc_keyboard[39].value < 255 ) Cruise_speed += fixdiv(speed_factor*key_down_time(kc_keyboard[39].value)*5,FrameTime);
if ( kc_keyboard[40].value < 255 ) Cruise_speed -= fixdiv(speed_factor*key_down_time(kc_keyboard[40].value)*5,FrameTime);
if ( kc_keyboard[41].value < 255 ) Cruise_speed -= fixdiv(speed_factor*key_down_time(kc_keyboard[41].value)*5,FrameTime);
```

Proposed repair:
```c
/* 80% per second while held (rebirth's rate), no division */
if ( kc_keyboard[38].value < 255 ) Cruise_speed += speed_factor*key_down_time(kc_keyboard[38].value)*80;
if ( kc_keyboard[39].value < 255 ) Cruise_speed += speed_factor*key_down_time(kc_keyboard[39].value)*80;
if ( kc_keyboard[40].value < 255 ) Cruise_speed -= speed_factor*key_down_time(kc_keyboard[40].value)*80;
if ( kc_keyboard[41].value < 255 ) Cruise_speed -= speed_factor*key_down_time(kc_keyboard[41].value)*80;
```

### C0442. Game hangs when a smart blob reuses the dead boss's object slot

`main/laser.c` Laser_create_new, line 316 · crash or hang · normal play, 1.5 data · source: [Chocolate Descent 07db37980](https://github.com/InsanityBringer/ChocolateDescent/commit/07db37980092ca81941b1307c54ed874e4f1704f), [Chocolate Descent 5ee4e2059](https://github.com/InsanityBringer/ChocolateDescent/commit/5ee4e2059c0da202c110720cda9817d048362554), [DXX-Rebirth ec015d881](https://github.com/dxx-rebirth/dxx-rebirth/commit/ec015d8814ba492a0b4d5b06996a4827a88c7bac)

Smart children are created with the smart missile as parent, and the loop follows parent_num while the object there is a weapon, without checking the stored signature. Only the level 7 boss (robot 17) fires SMART_ID in stock data, and it keeps its AI during its 6 s death roll; a smart missile (life 3 s) fired in the last 3 s can still fly when the boss explodes and its slot is freed. Free slots are reused last-in first-out (obj_free/obj_allocate). When the missile explodes, object_create_badass_explosion first allocates the fireball, then create_smart_children allocates up to 6 children; if one of them gets the boss's old slot, the first pass stores parent_num = its own objnum, and Objects[objnum] is the new weapon itself, so the loop never ends. Chocolate Descent hit exactly this on level 7.

Ours:
```c
while (Objects[highest_parent].type == OBJ_WEAPON) {
	highest_parent							= Objects[highest_parent].ctype.laser_info.parent_num;
	obj->ctype.laser_info.parent_num			= highest_parent;
	obj->ctype.laser_info.parent_type		= Objects[highest_parent].type;
	obj->ctype.laser_info.parent_signature = Objects[highest_parent].signature;
}
```

Proposed repair:
```c
/* a weapon's laser_info already names the original creator */
if (Objects[parent].type == OBJ_WEAPON) {
	obj->ctype.laser_info.parent_num			= Objects[parent].ctype.laser_info.parent_num;
	obj->ctype.laser_info.parent_type		= Objects[parent].ctype.laser_info.parent_type;
	obj->ctype.laser_info.parent_signature = Objects[parent].ctype.laser_info.parent_signature;
}
```

### C0449. Robot homing missiles target object 0 and search for its type

`main/laser.c` Laser_create_new, line 326 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth bf662e0bc](https://github.com/dxx-rebirth/dxx-rebirth/commit/bf662e0bcc3302ccaf7b07db55958bbaeaec2582)

Laser_create_new_easy (robots, ai.c:1371) never sets track_goal, so obj_create's memset leaves it 0. Laser_do_weapon_sequence tracks object 0 when it is in the cone, and track_track_goal's robot branch then searches for objects of Objects[0].type. In all 30 stock levels object 0 is the player (type 4, id 0), so stock single player is right. In a user level whose object 0 is a robot or powerup, missiles of robot 16 (weapon 21) and robot 23 (weapon 28) home on that object or on objects of its type. In coop, object 0 is player 0's ship and may be a ghost.

Ours:
```c
obj->ctype.laser_info.parent_type		= Objects[parent].type;
obj->ctype.laser_info.parent_signature = Objects[parent].signature;
obj->ctype.laser_info.parent_num			= parent;
...
if ((obj->render_type == RT_POLYOBJ) || (Weapon_info[obj->id].homing_flag))
	vm_vector_2_matrix( &obj->orient,direction, &Objects[parent].orient.uvec ,NULL);
```

Proposed repair:
```c
if ((obj->render_type == RT_POLYOBJ) || (Weapon_info[obj->id].homing_flag))
	vm_vector_2_matrix( &obj->orient,direction, &Objects[parent].orient.uvec ,NULL);

if (Weapon_info[obj->id].homing_flag) {
	if (Objects[parent].type == OBJ_ROBOT)
		obj->ctype.laser_info.track_goal = find_homing_object(&obj->pos, obj);
	else
		obj->ctype.laser_info.track_goal = -1;
}
```

### C0451. Weapon flash_vclip above 69 in descent.pig indexes past Vclip

`main/laser.c` Laser_create_new, line 331 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b78dde7dd](https://github.com/dxx-rebirth/dxx-rebirth/commit/b78dde7dd0ee4a19472a68c553edda2c166402fd)

flash_vclip is a signed byte from the weapon table in descent.pig (bm_read_all reads it unchecked) and is only compared with -1. A value of 70-127 passes to object_create_muzzle_flash, whose object_create_explosion_sub reads Vclip[vclip_type].play_time from beyond the 70 entry array, and the fireball keeps that id for drawing. Stock values are 11, 12, 14 and 15. What the drawing does with the garbage frame data was not traced (guess: wrong bitmap index, possible crash).

Ours:
```c
if (Weapon_info[obj->id].flash_vclip > -1 )
	object_create_muzzle_flash( obj->segnum, &obj->pos, Weapon_info[obj->id].flash_size, Weapon_info[obj->id].flash_vclip );
```

Proposed repair:
```c
if ((Weapon_info[obj->id].flash_vclip > -1) && (Weapon_info[obj->id].flash_vclip < Num_vclips))
	object_create_muzzle_flash( obj->segnum, &obj->pos, Weapon_info[obj->id].flash_size, Weapon_info[obj->id].flash_vclip );
```

### C0462. Homing tracking in multiplayer: coop drops every lock, remote cloak and ghosts ignored

`main/laser.c` object_is_trackable, line 502 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 84182f2b6](https://github.com/dxx-rebirth/dxx-rebirth/commit/84182f2b69e35cb7186b69b582f830bf4c1beb97)

In coop object_is_trackable returns 0 for every homing weapon, also robot-fired ones, so those steer only on the 1 in 4 frames where track_track_goal searches again. The cloak test only looks at the local player, so on other machines a missile keeps tracking a cloaked remote player while his own machine drops it, and missiles keep tracking OBJ_GHOST objects (dead or departed players), since there is no type check.

Ours:
```c
if (Game_mode & GM_MULTI_COOP)
	return 0;
...
if ((track_goal == Players[Player_num].objnum) && (Players[Player_num].flags & PLAYER_FLAGS_CLOAKED))
	return 0;
```

Proposed repair:
```c
if ((Game_mode & GM_MULTI_COOP) && (tracker->ctype.laser_info.parent_type == OBJ_PLAYER))
	return 0;

objp = &Objects[track_goal];
if (objp->type == OBJ_GHOST)
	return 0;
if ((objp->type == OBJ_PLAYER) && (Players[objp->id].flags & PLAYER_FLAGS_CLOAKED))
	return 0;
```

### C0467. Re-search of a missile follows the current occupant of reused parent and goal slots

`main/laser.c` track_track_goal, line 691 · minor · multiplayer (not reachable now) · source: DXX-Rebirth, current code

The player/robot branch is chosen by the current type of the parent slot, not laser_info.parent_type, and the robot branch searches for the current type of the stored goal slot. In single player this is not reached with stock data: the player object is never freed and robot-fired goals are the player (object 0, see C0449). In multiplayer a dead shooter's object is OBJ_GHOST, so his missiles take the robot branch and search players (in coop: his team mates), and a goal that is a dead player makes robot missiles search for ghosts. Seen while checking (not a candidate claim): object_is_trackable has no type check either, so a stored goal whose robot died keeps being tracked at the stale position, or whatever object reuses the slot.

Ours:
```c
if (Objects[tracker->ctype.laser_info.parent_num].type == OBJ_PLAYER) {
...
else {
	int	goal_type;

	if (track_goal == -1)
		rval = find_homing_object_complete(&tracker->pos, tracker, OBJ_PLAYER, -1);
	else {
		goal_type = Objects[tracker->ctype.laser_info.track_goal].type;
		rval = find_homing_object_complete(&tracker->pos, tracker, goal_type, -1);
```

Proposed repair:
```c
if (tracker->ctype.laser_info.parent_type == OBJ_PLAYER) {
...
	else {
		goal_type = Objects[tracker->ctype.laser_info.track_goal].type;
		if ((goal_type == OBJ_PLAYER) || (goal_type == OBJ_ROBOT))
			rval = find_homing_object_complete(&tracker->pos, tracker, goal_type, -1);
		else
			rval = find_homing_object_complete(&tracker->pos, tracker, OBJ_PLAYER, -1);
```

### C0434. Several primary shots in one frame charge energy for 1+2+...+N shots

`main/laser.c` do_laser_firing_player, line 1094 · wrong game behaviour · normal play, 1.5 data · source: DXX-Rebirth, current code

rval adds 1 per pass of the loop, and each pass subtracts energy_used*rval, so N shots in one frame cost N*(N+1)/2 shots of energy. The loop makes more than one pass only when FrameTime is longer than fire_wait: stock data has 0.25 s for laser levels 1-2, 0.2 s for levels 3-4 and spreadfire, 0.15 s for plasma, so below about 4 to 7 frames per second (a slow machine such as the planned m68k build). Vulcan (energy 0) and fusion (energy 0, charged separately) are not affected. B02's burst on entering an energy centre also fires several shots in one frame and is charged the same way, until energy runs out.

Ours:
```c
rval += do_laser_firing(Players[Player_num].objnum, Primary_weapon, laser_level, flags, nfires);

plp->energy -= (energy_used * rval) / Weapon_info[weapon_index].fire_count;
```

Proposed repair:
```c
rval += do_laser_firing(Players[Player_num].objnum, Primary_weapon, laser_level, flags, nfires);

plp->energy -= (energy_used * nfires) / Weapon_info[weapon_index].fire_count;
```

### C0429. Smart missile children are aimed at cloaked players

`main/laser.c` create_smart_children, line 1293 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 8dfb4cde5](https://github.com/dxx-rebirth/dxx-rebirth/commit/8dfb4cde57fc91f6d7f85ad66a695a68e0c0fc6e)

The target list skips cloaked robots but not cloaked players; only coop and team mates are skipped. In multiplayer a cloaked player gets smart blobs aimed and homed at him (other machines' object_is_trackable only checks the local player's cloak). In single player the boss of level 7 (robot 17, the only robot firing SMART_ID) also aims its blobs at a cloaked player, but object_is_trackable and find_homing_object_complete then refuse him, so they only fly in his initial direction.

Ours:
```c
if ((((curobjp->type == OBJ_ROBOT) && (!curobjp->ctype.ai_info.CLOAKED)) || (curobjp->type == OBJ_PLAYER)) && (objnum != objp->ctype.laser_info.parent_num)) {
...
	if (curobjp->type == OBJ_PLAYER) 
	{
		if ((parent_type == OBJ_PLAYER) && (Game_mode & GM_MULTI_COOP))
			continue;
```

Proposed repair:
```c
	if (curobjp->type == OBJ_PLAYER) 
	{
		if (Players[curobjp->id].flags & PLAYER_FLAGS_CLOAKED)
			continue;
		if ((parent_type == OBJ_PLAYER) && (Game_mode & GM_MULTI_COOP))
			continue;
```

### C0461. Stale robot muzzle flash lights up the next level after a load

`main/lighting.c` cast_muzzle_flash_light, line 216 · wrong drawing · savegame · source: [DXX-Rebirth ead00cf5d](https://github.com/dxx-rebirth/dxx-rebirth/commit/ead00cf5d397f00e01b93703e2c617fa0c333cf6)

Muzzle_data is never cleared, and an entry is only switched off by a frame drawn 1/3 to 1/2 s after the robot shot. The age is stored in a short, so a longer gap (a level change, loading a game, a menu or the automap) wraps it, and about 5 gaps in 6 give a value below F1_0/3. The old flash is then applied again with up to about 7.5 times F1_0 intensity at its old position and segment number. After loading a game of another level the segment number belongs to the old level; it is below MAX_SEGMENTS, so only wrong vertices get lit. The entry lasts until a frame sees an age between 1/3 and 1/2 s. Below 6 frames per second, flashes also come back in normal play.

Ours:
```c
short	time_since_flash;
...
if (Muzzle_data[i].create_time) {
	time_since_flash = current_time - Muzzle_data[i].create_time;
	if (time_since_flash < FLASH_LEN_FIXED_SECONDS)
		apply_light((FLASH_LEN_FIXED_SECONDS - time_since_flash) * FLASH_SCALE, Muzzle_data[i].segnum, &Muzzle_data[i].pos, n_render_vertices, render_vertices);
	else
		Muzzle_data[i].create_time = 0;		// turn off this muzzle flash
```

Proposed repair:
```c
fix	time_since_flash;
/* and where a level is loaded: */
memset(Muzzle_data, 0, sizeof(Muzzle_data));
```

### C0468. Muzzle flash lights up again, up to 2.5x brighter, after a pause or long frame

`main/lighting.c` cast_muzzle_flash_light, line 222 · wrong drawing · normal play, 1.5 data

time_since_flash is a short, but current_time - create_time is a fix from the real-time timer (arch/sdl/timer.c). The flash is only switched off by a rendered frame that sees 0x5555 <= diff <= 0x7FFF (0.33 to 0.5 s). If no frame is rendered in that window (pause or menu right after a shot, level change right after a shot, frames slower than 0.17 s), the diff truncated to 16 bits is negative (0x8000..0xFFFF) or small again (wraps every second), passes the < FLASH_LEN test, and apply_light gets (0x5555 - t)*9 = up to 491517 (7.5) instead of at most 196605 (3.0). The flash stays lit until a later frame happens to land in the 0.17 s window. Muzzle_data is also never cleared at level start, so a stale entry lights a segment number of the previous level.

Ours:
```c
short	time_since_flash;
...
time_since_flash = current_time - Muzzle_data[i].create_time;
if (time_since_flash < FLASH_LEN_FIXED_SECONDS)
	apply_light((FLASH_LEN_FIXED_SECONDS - time_since_flash) * FLASH_SCALE, Muzzle_data[i].segnum, &Muzzle_data[i].pos, n_render_vertices, render_vertices);
else
	Muzzle_data[i].create_time = 0;
```

Proposed repair:
```c
fix	time_since_flash;
...
time_since_flash = current_time - Muzzle_data[i].create_time;
if (time_since_flash >= 0 && time_since_flash < FLASH_LEN_FIXED_SECONDS)
```

### C0470. Fireball object with a bad id reads light values past the Vclip table

`main/lighting.c` set_dynamic_light, line 300 · minor · damaged or hostile file · source: [DXX-Rebirth c0d45ab0d](https://github.com/dxx-rebirth/dxx-rebirth/commit/c0d45ab0d41cfddaab7e6490a60d752e11305cf1)

Vclip has VCLIP_MAXNUM (70) entries; only id 0xff is excluded. verify_object in gamesave.c checks the id of robots, powerups, weapons and hostages, not of OBJ_FIREBALL, and savegames and demos restore object ids unchecked. A level, savegame or demo with a fireball object of id 70..254 in a rendered segment reads play_time and light_value past the array. Loaded level objects get lifeleft IMMORTAL_TIME and take the plain light_value branch; with lifeleft < 4 s (savegame, demo) fixdiv divides by the garbage play_time, and fixdiv is an idiv, so 0 or an overflowing quotient raises SIGFPE (guess: depends on what lies behind Vclip).

Ours:
```c
case OBJ_FIREBALL:
	if (obj->id != 0xff) {
		if (obj->lifeleft < F1_0*4)
			obj_intensity = fixmul(fixdiv(obj->lifeleft, Vclip[obj->id].play_time), Vclip[obj->id].light_value);
		else
			obj_intensity = Vclip[obj->id].light_value;
	} else
		obj_intensity = 0;
```

Proposed repair:
```c
if (obj->id < Num_vclips && Vclip[obj->id].play_time) {
	...
} else
	obj_intensity = 0;
```

### C0477. Out-of-range detail values in descent.cfg index the detail tables out of bounds

`main/menu.c` set_custom_detail_vars, line 500 · wrong drawing · damaged or hostile file

config.c stores DetailLevel with strtol and the six custom values with sscanf straight into signed byte globals and calls set_custom_detail_vars. Values outside 0..4 (e.g. 'DetailLevel=5,9,2,2,2,2,2' or a negative one) index the 5-entry byte tables Render_depths, Max_linear_depths, Smts_list etc. out of bounds, so Render_depth, Max_linear_depth, Simple_model_threshhold_scale get whatever bytes lie there. A negative DetailLevel passes the < NUM_DETAIL_LEVELS-1 test of set_detail_level_parameters (called from inferno.c) and reads before the tables; a value above 5 sets nothing, leaving Max_debris_objects and Max_objects_onscreen_detailed at 0. Sound channels are clamped in digi_set_max_channels, the menu clamps citem, so the effect is wrong render depth and detail, not a crash as far as read.

Ours:
```c
Detail_level = strtol(value, NULL, 10);
if (Detail_level == NUM_DETAIL_LEVELS-1) {
	...
	Object_complexity = oc;
	...
	set_custom_detail_vars();

menu.c:
Render_depth = Render_depths[Wall_render_depth];
```

Proposed repair:
```c
config.c, after parsing:
if (Detail_level < 0 || Detail_level >= NUM_DETAIL_LEVELS)
	Detail_level = NUM_DETAIL_LEVELS-2;
and before set_custom_detail_vars clamp each of oc,od,wd,wrd,da,sc to 0..NUM_DETAIL_LEVELS-2.
```

### C0474. Typing 10 digits for start level or level warp writes past a stack buffer

`main/menu.c` do_new_game_menu, line 608 · memory or data corruption · normal play, 1.5 data · source: [Chocolate Descent adab76d9d](https://github.com/InsanityBringer/ChocolateDescent/commit/adab76d9d9b212324735b0e81ce851a10ec3f9a3)

newmenu accepts a key while value < text_len and then stores text[value++]=ascii; text[value]=0. With text_len 10 and a 10 byte buffer, the 10th character puts the terminator at text[10], one byte past the array on the stack. Reached in the start level prompt of a new game (pilot with highest level > 1) and in the warp cheat of game.c (FINAL_CHEATS is #defined, char text[10] with text_len 10). The KEY_ALTED+KEY_6 copy (#ifndef FINAL_CHEATS), MENU_LOAD_LEVEL (only offered without RELEASE) and game.c num[16] (#ifndef NDEBUG) are compiled out or unreachable. What the zero byte overwrites depends on the stack layout.

Ours:
```c
char num_text[10];
...
m[1].type=NM_TYPE_INPUT; m[1].text_len = 10; m[1].text = num_text;

game.c:
char text[10]="";
...
m.type=NM_TYPE_INPUT; m.text_len = 10; m.text = text;
```

Proposed repair:
```c
menu.c:  char num_text[11];
game.c (warp cheat):  char text[11]="";
```

### C0605. Typing 10 digits for start level or level warp cheat writes past a stack buffer

`main/menu.c` do_new_game_menu, line 615 · memory or data corruption · normal play, 1.5 data · source: [DXX-Rebirth e335cdacb](https://github.com/dxx-rebirth/dxx-rebirth/commit/e335cdacb3f5551fc0adb20b6de35fbc7739aaf3)

newmenu_do accepts characters while value < text_len and then writes the terminator at text[value], so an input field needs text_len+1 bytes. do_new_game_menu (shown when player_highest_level > 1) gives num_text[10] with text_len 10, and the level warp cheat in ReadControls (game.c:2526, compiled because game.c defines FINAL_CHEATS) gives text[10] with text_len 10. Typing 10 characters writes the 0 terminator one byte past the array on the stack. The other fields (score_text[21]/10, state.c DESC_LENGTH-1, team names CALLSIGN_LEN+1, modem base[10]/9) are sized correctly; MENU_LOAD_LEVEL (menu.c:322) and game.c:2825 are compiled out by RELEASE/FINAL_CHEATS. Same finding as verified vg-17 C0474/C0475 and vg-10 C0311.

Ours:
```c
/* newmenu.c newmenu_do3 */
if ((ascii < 255 ) && (item[choice].value < item[choice].text_len ))
...
	item[choice].text[item[choice].value++] = ascii;
	item[choice].text[item[choice].value] = 0;
/* menu.c do_new_game_menu */
char num_text[10];
m[1].type=NM_TYPE_INPUT; m[1].text_len = 10; m[1].text = num_text;
/* game.c ReadControls, cheat warp */
char text[10]="";
m.type=NM_TYPE_INPUT; m.text_len = 10; m.text = text;
```

Proposed repair:
```c
/* menu.c do_new_game_menu */
char num_text[11];
/* game.c ReadControls, cheat warp */
char text[11]="";
```

### C0478. DOS line ends of mission files stay in mission name and hog file name

`main/mission.c` mfgets, line 139 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth 8d8008441](https://github.com/dxx-rebirth/dxx-rebirth/commit/8d8008441e6b2e21c1cd7a5f94b28f37360c7d09), [Chocolate Descent ca954189f](https://github.com/InsanityBringer/ChocolateDescent/commit/ca954189f7e880fc346381e250c8ee2896fea285)

Third-party .MSN files are DOS text with CRLF; fopen(...,"rt") on Linux does not translate and mfgets strips only '\n', so every line keeps a trailing '\r'. build_mission_list then trims the name with a loop that moves t back over white space but never writes a terminator, so the '\r' and trailing blanks stay in Mission_list[].mission_name (the font draws it as a space; it also takes part in the qsort compare). briefing, ending and level names go through add_term and are cut correctly, but the hog= value is passed on untrimmed, so the override file name ends in '\r' and cannot be opened: the mission's levels are then not found. The claimed read before the buffer in the trim loop does not happen: p always follows the '=' in buf, and the loop stops at that '=' at the latest.

Ours:
```c
r = fgets(s,n,f);
if (r && s[strlen(s)-1] == '\n')
	s[strlen(s)-1] = 0;

build_mission_list:
t = p + strlen(p)-1;
while (isspace(*t)) t--;
strncpy(Mission_list[count].mission_name,p,MISSION_NAME_LEN);
```

Proposed repair:
```c
mfgets:
r = fgets(s,n,f);
if (r) {
	int l = strlen(s);
	while (l > 0 && (s[l-1] == '\n' || s[l-1] == '\r'))
		s[--l] = 0;
}
build_mission_list:
while (t > p && isspace(*t)) t--;
t[1] = 0;
```

### C0499. Mission file line starting with a NUL byte reads one byte before the buffer

`main/mission.c` mfgets, line 139 · minor · damaged or hostile file

fgets copies a NUL byte like any other, so for a line beginning with 0 strlen(s) is 0 and s[strlen(s)-1] is s[-1]: the byte before the static buf of get_parm_value or before the stack buf of load_mission. If that byte happens to be '\n' it is overwritten with 0. Needs a damaged or binary .MSN; the effect is a one-byte read and possibly a one-byte write outside the buffer.

Ours:
```c
r = fgets(s,n,f);
if (r && s[strlen(s)-1] == '\n')
	s[strlen(s)-1] = 0;
```

Proposed repair:
```c
r = fgets(s,n,f);
if (r && s[0] && s[strlen(s)-1] == '\n')
	s[strlen(s)-1] = 0;
```

### C0481. Mission file line without '=' crashes the mission list

`main/mission.c` get_value, line 166 · crash or hang · third-party levels or missions · source: [Chocolate Descent ab4a675a2](https://github.com/InsanityBringer/ChocolateDescent/commit/ab4a675a2911735cda2fdb4dc12a18cd86830c0b), [DXX-Rebirth e19d43f92](https://github.com/dxx-rebirth/dxx-rebirth/commit/e19d43f92f01353d653037d1fd6de027239a3891), [DXX-Rebirth 731576aa0](https://github.com/dxx-rebirth/dxx-rebirth/commit/731576aa0c08255fc1777a2ac5ab7c0e04c49582)

strchr returns NULL when the line has no '=', and NULL+1 is not NULL, so the if (t) test always passes and *t reads address 1. get_parm_value calls get_value for the first line of every *.MSN when it starts with 'name' (and for the next line with 'type'), so a single .MSN in the directory whose first line is e.g. 'name Foo' kills build_mission_list, which runs on New Game, on loading a savegame and on demo playback. load_mission hits the same path for briefing, ending, num_levels and num_secrets lines without '='.

Ours:
```c
t = strchr(buf,'=')+1;

if (t) {
	while (*t && isspace(*t)) t++;

	if (*t)
		return t;
}
```

Proposed repair:
```c
t = strchr(buf,'=');

if (t) {
	t++;
	while (*t && isspace(*t)) t++;
```

### C0479. Failed in-game restore switches the running custom mission to the built-in one

`main/mission.c` build_mission_list, line 273 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth d9e23370f](https://github.com/dxx-rebirth/dxx-rebirth/commit/d9e23370f9046ce14be9bcc11f27a7434a804262)

load_mission_by_name always calls build_mission_list, which ends with load_mission(0): Level_names, Last_level, secret table and briefing names of the built-in mission, and cfile_use_alternate_hogfile(NULL). state_restore_all_sub calls it during an in-game restore; if the savegame's mission is not on disk (renamed or deleted .MSN), it shows 'Unable to load mission' and returns 0, and the game goes on in the current level of the custom mission with the mission HOG closed and the built-in level list active. The next level change loads LEVELnn.RDL of the built-in mission (or fails to find files of the custom HOG). Demo and network joins call it from the menu, where nothing is running.

Ours:
```c
	load_mission(0);			//set built-in mission as default

	return count;
...
n = build_mission_list(1);
for (i=0;i<n;i++)
	if (!stricmp(mission_name,Mission_list[i].filename))
		return load_mission(i);
return 0;
```

Proposed repair:
```c
In load_mission_by_name remember Current_mission_num before build_mission_list and, when the name is not found, call load_mission(old_num) again (Mission_list indices may move, so look the old filename up first) before returning 0.
```

### C0497. hog line without '=' or with a long name overruns stack and AltHogFilename

`main/mission.c` load_mission, line 346 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 9eb82f312](https://github.com/dxx-rebirth/dxx-rebirth/commit/9eb82f312b853c4bb1ecb499ef8b10da2984ce37)

istok matches any line that starts with 'hog' (case-insensitive prefix). Without '=' the scan runs past the terminator of the 80-byte stack buf, through leftovers of earlier lines and further up the stack until some byte is '='. Whatever string starts there is passed to cfile_use_alternate_hogfile, which does strcpy into char AltHogFilename[64]: a long run before the next zero byte, or simply a legal 'hog=' value longer than 63 characters (the line may hold up to 79), overflows that global. The value is also not cut at trailing blanks or '\r', so such a name fails to open.

Ours:
```c
else if (istok(buf,"hog")) {
	char	*bufp = buf;

	while (*(bufp++) != '=')
		;

	if (*bufp == ' ')
		while (*(++bufp) == ' ')
			;

	cfile_use_alternate_hogfile(bufp);
```

Proposed repair:
```c
else if (istok(buf,"hog")) {
	if ((v = get_value(buf)) != NULL) {
		add_term(v);
		if (strlen(v) < 13)
			cfile_use_alternate_hogfile(v);
	}
}
```

### C0485. Mission with more than 30 levels or 5 secret levels overwrites global arrays

`main/mission.c` load_mission, line 376 · memory or data corruption · third-party levels or missions · source: [Chocolate Descent 905262f74](https://github.com/InsanityBringer/ChocolateDescent/commit/905262f74c0cf6ced651b1e77fcdddb301127697), [DXX-Rebirth f6702eee8](https://github.com/dxx-rebirth/dxx-rebirth/commit/f6702eee8e0741f59b75a330460c6b63cb2cf054), [DXX-Rebirth 5402e8c54](https://github.com/dxx-rebirth/dxx-rebirth/commit/5402e8c546e2785c6d321796cb46e49967db07d5), [DXX-Rebirth 1c4c33513](https://github.com/dxx-rebirth/dxx-rebirth/commit/1c4c33513b1a3bef461bcfb4350bcfe600e56ab9), [DXX-Rebirth a230d2422](https://github.com/dxx-rebirth/dxx-rebirth/commit/a230d24226a2ea40826eda56104accf5961dadd4), [DXX-Rebirth e6ff0390c](https://github.com/dxx-rebirth/dxx-rebirth/commit/e6ff0390c98fca0c3406a26017b2152cd35168e3)

num_levels and num_secrets are taken with atoi and used only as loop bounds; the loops stop at end of file, a name longer than 12 characters or (secrets) a bad level number, never at the array size. A .MSN with num_levels=40 and 40 short names writes Level_names[30..39] (13 bytes each) past the 30-entry array into the following globals; with 6 or more valid secret lines Secret_level_names[5..] and the int Secret_level_table[5..] (gameseq.c) are written before the range check of the level number. Last_level/Last_secret_level then exceed the arrays as well, so later reads go out of bounds too.

Ours:
```c
n_levels = atoi(v);

for (i=0;i<n_levels && mfgets(buf,80,mfile);i++) {
	add_term(buf);
	if (strlen(buf) <= 12) {
		strcpy(Level_names[i],buf);
		Last_level++;
...
for (i=0;i<n_secret_levels && mfgets(buf,80,mfile);i++) {
...
		strcpy(Secret_level_names[i],buf);
		Secret_level_table[i] = atoi(t);
```

Proposed repair:
```c
n_levels = atoi(v);
if (n_levels > MAX_LEVELS_PER_MISSION)
	n_levels = MAX_LEVELS_PER_MISSION;
...
n_secret_levels = atoi(v);
if (n_secret_levels > MAX_SECRET_LEVELS_PER_MISSION)
	n_secret_levels = MAX_SECRET_LEVELS_PER_MISSION;
```

### C0496. Two num_levels or num_secrets blocks push the level count past the name arrays

`main/mission.c` load_mission, line 381 · crash or hang · third-party levels or missions · source: [DXX-Rebirth e6ff0390c](https://github.com/dxx-rebirth/dxx-rebirth/commit/e6ff0390c98fca0c3406a26017b2152cd35168e3)

Each num_levels block writes names from index 0 again, but Last_level is incremented across all blocks (Last_secret_level decremented likewise). A .MSN with two blocks of 20 names leaves 20 names in Level_names and Last_level = 40. Playing on to level 31 reads Level_names[30..] past the 30-entry array (Assert is compiled out) and opens a garbage file name; two num_secrets blocks make the loops over -Last_secret_level read Secret_level_table and Secret_level_names past 5 entries. The clamp of the overflow cluster does not cover this, because the counter is not the loop index.

Ours:
```c
for (i=0;i<n_levels && mfgets(buf,80,mfile);i++) {
	add_term(buf);
	if (strlen(buf) <= 12) {
		strcpy(Level_names[i],buf);
		Last_level++;
...
		Last_secret_level--;
```

Proposed repair:
```c
Before each block reset the counter so the last block wins:
Last_level = 0;
for (i=0;i<n_levels && mfgets(buf,80,mfile);i++) {
and Last_secret_level = 0; before the num_secrets loop.
```

### C0500. Demo playback draws a stale extra copy of a materialising robot

`main/morph.c` find_morph_data, line 157 · wrong drawing · demo file · source: [DXX-Rebirth bcf06623a](https://github.com/dxx-rebirth/dxx-rebirth/commit/bcf06623a5ae16e31bb00736b522b783f66c50f0)

While recording, a morphing robot is written twice per frame: by draw_morph_object as ND_EVENT_MORPH_FRAME (played back as RT_POLYOBJ) and by render_object as ND_EVENT_RENDER_OBJECT with render_type RT_MORPH, which nd_read_object keeps. On playback the RT_MORPH copy goes to draw_morph_object, and find_morph_data returns morph_objects[0] whose morph_vecs, submodel_active and submodel_startpoints are whatever the last real morph in slot 0 left (the demo copy of that data is #if 0). draw_model always draws submodel 0 from those vectors: all points at the origin if slot 0 was never used, the finished shape of an earlier robot model otherwise, which with a different model gives garbage polygons over the correct copy.

Ours:
```c
#ifdef NEWDEMO
if (Newdemo_state == ND_STATE_PLAYBACK) {
	morph_objects[0].obj = obj;
	return &morph_objects[0];
}
#endif
```

Proposed repair:
```c
draw_morph_object:
#ifdef NEWDEMO
if (Newdemo_state == ND_STATE_PLAYBACK)
	return;		//the MORPH_FRAME copy is drawn as RT_POLYOBJ
#endif
```

### C0501. Level object with render type RT_MORPH crashes the renderer

`main/morph.c` draw_morph_object, line 553 · crash or hang · damaged or hostile file · source: [DXX-Rebirth cac5f1da5](https://github.com/dxx-rebirth/dxx-rebirth/commit/cac5f1da56c5b64bfda5fa082dae147e6933de9a)

read_object in gamesave.c accepts render_type RT_MORPH and verify_object does not change it. Such an object has no morph slot, so find_morph_data returns NULL outside demo playback; Assert is compiled out and draw_model reads md->submodel_active through the null pointer as soon as the object is drawn. Only CT_MORPH objects are removed by do_morph_frame, so an RT_MORPH object with CT_AI or CT_NONE from a damaged or hand-made level crashes the game. Savegames are safe: state_save_all finishes or kills morphing objects before writing.

Ours:
```c
md = find_morph_data(obj);
Assert(md != NULL);
...
draw_model(po,0,obj->rtype.pobj_info.anim_angles,light,md);
```

Proposed repair:
```c
md = find_morph_data(obj);
if (md == NULL) {		//not morphing: draw it whole
	obj->render_type = RT_POLYOBJ;
	draw_polygon_object(obj);
	return;
}
```

### C0506. Remote object number from a packet writes outside remote_to_local

`main/multi.c` map_objnum_local_to_remote, line 326 · memory or data corruption · multiplayer (not reachable now)

map_objnum_local_to_remote checks its arguments only with Assert, which NDEBUG removes. multi_do_create_powerup passes the short objnum from the packet without any check (line 1712), multi_do_player_explode only checks > 0 (line 1337). A value >= MAX_OBJECTS (or negative in create_powerup) writes remote_to_local[owner][remote_objnum] outside the row and the array. Needs a damaged or hostile packet; the IPX layer is a stub, so only the code was checked.

Ours:
```c
Assert(remote_objnum < MAX_OBJECTS);

object_owner[local_objnum] = owner;

remote_to_local[owner][remote_objnum] = local_objnum;
local_to_remote[local_objnum] = remote_objnum;
```

Proposed repair:
```c
if ((remote_objnum < 0) || (remote_objnum >= MAX_OBJECTS) ||
    (owner < 0) || (owner >= MAX_NUM_NET_PLAYERS)) {
	Int3();
	return;
}
object_owner[local_objnum] = owner;
```

### C0545. Demo with more than 8 players makes the kill list sort write past sorted_kills

`main/multi.c` multi_sort_kill_list, line 583 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

Demo playback calls multi_sort_kill_list (newdemo.c:2000, 2610, 2681) with N_players read from the demo or incremented by MULTI_CONNECT events without a limit (cause confirmed as C0583, newdemo_read_demo_start). With N_players > 8 the bubble sort reads and swaps sorted_kills[8..] past the 8 entries and uses those values as indexes into kills[8]; multi_get_kill_list also writes plist[8..] past gauges.c's player_list[MAX_NUM_NET_PLAYERS] on the stack. C0583's check of N_players at demo start and in MULTI_CONNECT repairs this; a bound here guards other callers.

Ours:
```c
for (i = 0; i < N_players-1; i++)
{
	if (kills[sorted_kills[i]] < kills[sorted_kills[i+1]])
	{
		changed = sorted_kills[i];
		sorted_kills[i] = sorted_kills[i+1];
		sorted_kills[i+1] = changed;
```

Proposed repair:
```c
/* multi_sort_kill_list and multi_get_kill_list: */
if (N_players > MAX_NUM_NET_PLAYERS)
	return;		/* multi_get_kill_list: return 0 */
```

### C0528. Message feedback line with '%' in a name is used as printf format

`main/multi.c` multi_message_feedback, line 1003 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth 63dc72ba4](https://github.com/dxx-rebirth/dxx-rebirth/commit/63dc72ba4a20824cee937645433ade28d2fb5c2d)

feedback_result is assembled from Netgame.team_name and the callsigns of other players, both received from the network, and is then passed as the format argument of HUD_init_message. A '%s' or '%n' in a remote callsign or team name makes vsprintf read missing arguments (garbage text or a crash). C0412 (hud.c) is the same kind of fault in HUD_render_message_frame.

Ours:
```c
sprintf(feedback_result+strlen(feedback_result), "%.*s", CALLSIGN_LEN, Players[i].callsign);
...
Assert(strlen(feedback_result) < 200);

HUD_init_message(feedback_result);
```

Proposed repair:
```c
HUD_init_message("%s", feedback_result);
```

### C0543. Taunt macro without terminator from the pilot file overflows Network_message

`main/multi.c` multi_send_macro, line 1033 · memory or data corruption · multiplayer (not reachable now) · source: [DXX-Rebirth fc30cdcc9](https://github.com/dxx-rebirth/dxx-rebirth/commit/fc30cdcc9b656b6d7b4c93aecd3f953fc692fd8b)

read_player_file reads each macro as a raw block of MAX_MESSAGE_LEN = 35 bytes (playsave.c:454) and never terminates it. multi_send_macro copies it with strcpy into Network_message[35] and prints it with '%s'; a damaged pilot file whose macro has no NUL makes strcpy run on into the next macro (or past the array for the 4th) and write past Network_message. Only reachable when the macro is sent in a multiplayer game.

Ours:
```c
strcpy(Network_message, Network_message_macro[key]);
Network_message_reciever = 100;

HUD_init_message("%s '%s'", TXT_SENDING, Network_message);
```

Proposed repair:
```c
/* playsave.c, after reading the macros: */
for (i = 0; i < 4; i++)
	Network_message_macro[i][MAX_MESSAGE_LEN-1] = 0;
```

### C0530. Splitting an over-long chat line copies between overlapping parts with strcpy

`main/multi.c` multi_message_input_sub, line 1121 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth cb53ce8c0](https://github.com/dxx-rebirth/dxx-rebirth/commit/cb53ce8c0e08b122cc5538fcea4a501738ee28fe)

When a typed message reaches MAX_MESSAGE_LEN-2 characters, the text after the last space (ptext, inside Network_message) is moved to pcolon+1 or to the start of Network_message with strcpy; source and destination overlap, which strcpy does not allow (glibc's optimised copies may garble it). Also pcolon+1 drops the space after 'name:', so the continuation is sent as 'name:text'. Only reachable while typing in a multiplayer game.

Ours:
```c
pcolon = strchr( Network_message, ':' );
if ( pcolon )
	strcpy( pcolon+1, ptext );
else
	strcpy( Network_message, ptext );
```

Proposed repair:
```c
pcolon = strchr( Network_message, ':' );
if ( pcolon )
	memmove( pcolon+1, ptext, strlen(ptext)+1 );
else
	memmove( Network_message, ptext, strlen(ptext)+1 );
```

### C0518. Received chat text without terminator is read past its 35 byte field

`main/multi.c` multi_do_message, line 1220 · minor · multiplayer (not reachable now)

multi_send_message terminates the field (multibuf[loc-1] = 0), but the receiver relies on it: strrchr and HUD_init_message('%s') run on buf+2 without a bound. A packet from another client or a damaged one without a NUL in the 35 bytes makes them read into the following messages of the frame and beyond. Needs a damaged or hostile packet.

Ours:
```c
if (((colon = strrchr(buf+loc, ':')) == NULL) || (colon-(buf+loc) < 1) || (colon-(buf+loc) > CALLSIGN_LEN))
{
	digi_play_sample(SOUND_HUD_MESSAGE, F1_0);
	HUD_init_message("%s %s '%s'", Players[(ubyte)buf[1]].callsign, TXT_SAYS, buf+loc);
```

Proposed repair:
```c
char msg[MAX_MESSAGE_LEN];

memcpy(msg, buf+loc, MAX_MESSAGE_LEN);
msg[MAX_MESSAGE_LEN-1] = 0;
/* use msg instead of buf+loc below */
```

### C0520. Position message: segment number used unchecked, also accepted in network games

`main/multi.c` multi_do_position, line 1248 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth e25b476de](https://github.com/dxx-rebirth/dxx-rebirth/commit/e25b476de7f1e95156889d8555fb927a13c4e5fc)

multi_process_data handles type 0 (MULTI_POSITION) in network games too; multi_process_bigdata accepts it. multi_do_position only Asserts that it is not a network game and calls extract_shortpos, which only Asserts the segment (gameseq.c:1262) before reading Segments[segnum].verts[0] and calling obj_relink. A damaged or hostile message moves the player (Player_num+1)%2 and indexes Segments[] with any short.

Ours:
```c
int pnum = (Player_num+1)%2;
...
Assert(!(Game_mode & GM_NETWORK));

extract_shortpos(&Objects[Players[pnum].objnum], (shortpos *)(buf+1));
```

Proposed repair:
```c
shortpos *spp = (shortpos *)(buf+1);

if ((Game_mode & GM_NETWORK) ||
    (spp->segment < 0) || (spp->segment > Highest_segment_index))
	return;
extract_shortpos(&Objects[Players[pnum].objnum], spp);
```

### C0521. Reappear packet: object number and object type not checked

`main/multi.c` multi_do_reappear, line 1266 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth 779738fa8](https://github.com/dxx-rebirth/dxx-rebirth/commit/779738fa8064d2886ee53c928555c78de4f76853)

objnum comes from the packet and is only Asserted >= 0. Objects[objnum] is read outside the array for a bad value, and for any in-range object its id is taken as a player number: for a robot or powerup with id < 8 multi_make_ghost_player turns that player's ship back into OBJ_PLAYER, although it is not the sender's ship. A late REAPPEAR from a previous level does the same. Needs a damaged, late or hostile packet.

Ours:
```c
objnum = *(short *)(buf+1);

Assert(objnum >= 0);
...
multi_make_ghost_player(Objects[objnum].id);

create_player_appearance_effect(&Objects[objnum]);
```

Proposed repair:
```c
if ((objnum < 0) || (objnum > Highest_object_index) ||
    ((Objects[objnum].type != OBJ_PLAYER) && (Objects[objnum].type != OBJ_GHOST)))
	return;

multi_make_ghost_player(Objects[objnum].id);
```

### C0510. Reactor-destroyed packet: unchecked object number and negative player index

`main/multi.c` multi_do_controlcen_destroy, line 1421 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth e859833f6](https://github.com/dxx-rebirth/dxx-rebirth/commit/e859833f62adcae1680888a2cb613846c4777ff6)

who is a signed byte (types.h: typedef signed char byte), so buf[3] >= 128 is negative, passes who < N_players and reads Players[who] before the array. objnum from the packet is only compared with -1 and then passed as Objects+objnum to net_destroy_controlcen. Needs a damaged or hostile packet.

Ours:
```c
byte who;
...
objnum = *(short *)(buf+1);
who = buf[3];
...
if ((who < N_players) && (who != Player_num)) {
...
if (objnum != -1)
	net_destroy_controlcen(Objects+objnum);
```

Proposed repair:
```c
ubyte who;
...
if ((objnum < -1) || (objnum > Highest_object_index))
	return;
...
if ((who < N_players) && (who != Player_num)) {
```

### C0523. Remove-object packet with owner -1 indexes Objects[] with any number

`main/multi.c` multi_do_remobj, line 1495 · memory or data corruption · multiplayer (not reachable now) · source: [DXX-Rebirth b32298df5](https://github.com/dxx-rebirth/dxx-rebirth/commit/b32298df5afd035313ee4ae84b0ed22db22867bb)

objnum_remote_to_local returns the remote number unchanged when the owner byte is -1 or out of range (line 247-253). multi_do_remobj only rejects objnum < 1, so 1..32767 reaches Objects[local_objnum].type, read outside the array; if the bytes there happen to equal OBJ_POWERUP or OBJ_HOSTAGE it ORs OF_SHOULD_BE_DEAD into memory after Objects[]. Needs a damaged or hostile packet.

Ours:
```c
local_objnum = objnum_remote_to_local(objnum, obj_owner); // translate to local objnum
...
if (local_objnum < 0)
...
if ((Objects[local_objnum].type != OBJ_POWERUP) && (Objects[local_objnum].type != OBJ_HOSTAGE))
...
Objects[local_objnum].flags |= OF_SHOULD_BE_DEAD; // quick and painless
```

Proposed repair:
```c
if ((local_objnum < 0) || (local_objnum > Highest_object_index))
{
	mprintf((0, "multi_do_remobj: Could not remove referenced object.\n"));
	return;
}
```

### C0516. Player number byte of many messages used unchecked as Players[] index

`main/multi.c` multi_do_cloak, line 1559 · memory or data corruption · multiplayer (not reachable now) · source: [DXX-Rebirth c4ae4e537](https://github.com/dxx-rebirth/dxx-rebirth/commit/c4ae4e537906cbe61c1ae8292207d0730ae367a3)

network_read_pdata_packet validates only the frame's sender (pd->playernum), not buf[1] of each message. multi_do_fire, multi_do_message, multi_do_escape, multi_do_quit, multi_do_cloak, multi_do_create_explosion, multi_do_create_powerup and multi_do_play_sound take buf[1] (0..255) as player number with at most an Assert. multi_do_cloak writes Players[pnum].flags and cloak_time outside the 8 entries, multi_do_create_powerup writes remote_to_local[pnum][..], the others read Players[] and Objects[Players[pnum].objnum] outside. multi_do_play_sound also passes sound_num 250..255 to digi_xlat_sound, which reads Sounds[MAX_SOUNDS=250] past its end. Needs a damaged or hostile packet.

Ours:
```c
pnum = buf[1];

Assert(pnum < N_players);
...
Players[pnum].flags |= PLAYER_FLAGS_CLOAKED;
...
int pnum = buf[1];
int sound_num = buf[2];
...
if (!Players[pnum].connected)
```

Proposed repair:
```c
/* in multi_process_data, before the switch, for every type whose
   buf[1] is a player number: */
if (((ubyte)buf[1] >= N_players) && (type != MULTI_POSITION) && ...)
	return;
/* multi_do_play_sound: */
if (sound_num >= MAX_SOUNDS)
	return;
```

### C0511. Reactor-fire packet: gun number and parent object used unchecked

`main/multi.c` multi_do_controlcen_fire, line 1659 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth c46a0ce27](https://github.com/dxx-rebirth/dxx-rebirth/commit/c46a0ce27cd1470475565c7beefaaa5b09d8e2c0)

gun_num (0..255) indexes Gun_pos[MAX_CONTROLCEN_GUNS] and objnum (any short) becomes the parent of the new weapon in Laser_create_new_easy, which reads Objects[parent]. Neither is checked. Needs a damaged or hostile packet.

Ours:
```c
gun_num = buf[count];					count += 1;
objnum = *(short *)(buf+count);		count += 2;

 	Laser_create_new_easy(&to_target, &Gun_pos[(ubyte)gun_num], objnum, CONTROLCEN_WEAPON_NUM, 1);
```

Proposed repair:
```c
if (((ubyte)gun_num >= N_controlcen_guns) || (objnum < 0) || (objnum > Highest_object_index))
	return;

Laser_create_new_easy(&to_target, &Gun_pos[(ubyte)gun_num], objnum, CONTROLCEN_WEAPON_NUM, 1);
```

### C0513. Create-powerup packet: powerup type used unchecked as table index

`main/multi.c` multi_do_create_powerup, line 1693 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth 228959c15](https://github.com/dxx-rebirth/dxx-rebirth/commit/228959c150553165552e00a85d967ad25a24ba81)

powerup_type is a char (unsigned with -funsigned-char, 0..255) taken from the packet and passed to call_object_create_egg, which creates the object with Powerup_info[id].size and later uses Powerup_info[id].vclip_num as a Vclip index; Powerup_info has MAX_POWERUP_TYPES = 29 entries. pnum is not checked either (see C0516). Needs a damaged or hostile packet.

Ours:
```c
pnum = buf[count++];
powerup_type = buf[count++];
...
my_objnum = call_object_create_egg(&Objects[Players[(ubyte)pnum].objnum], 1, OBJ_POWERUP, powerup_type);
```

Proposed repair:
```c
if (((ubyte)powerup_type >= N_powerup_types) || ((ubyte)pnum >= N_players))
	return;

Net_create_loc = 0;
```

### C0517. Hostage door packet accepts wall number equal to Num_walls

`main/multi.c` multi_do_hostage_door_status, line 1789 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 553b31309](https://github.com/dxx-rebirth/dxx-rebirth/commit/553b31309946a6c2d201e17ddac53c4652baf243)

The bound test is wallnum > Num_walls, so wallnum == Num_walls passes and Walls[Num_walls] (an unused entry, possibly left from an earlier level) is checked for WALL_BLASTABLE and damaged through wall_damage with its stale segnum/sidenum. Needs a damaged or hostile packet; the sender only sends valid wall numbers.

Ours:
```c
if ((wallnum < 0) || (wallnum > Num_walls) || (hps < 0) || (Walls[wallnum].type != WALL_BLASTABLE))
```

Proposed repair:
```c
if ((wallnum < 0) || (wallnum >= Num_walls) || (hps < 0) || (Walls[wallnum].type != WALL_BLASTABLE))
```

### C0524. Save-game packet description not terminated before it is printed

`main/multi.c` multi_do_save_game, line 1811 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth 635ae0b59](https://github.com/dxx-rebirth/dxx-rebirth/commit/635ae0b5952e56c0f5671099271237d17d45adaf)

memcpy copies 20 bytes into the uninitialised desc[25]; multi_save_game prints it with HUD_init_message("... '%s'"). A normal sender includes the NUL (the description is at most 19 characters), but a packet without one makes the HUD read the uninitialised bytes 20..24 and further up the stack. The file write itself takes exactly DESC_LENGTH = 20 bytes.

Ours:
```c
char desc[25];
...
memcpy( desc, &buf[count], 20 );	count += 20;

multi_save_game( slot, id, desc );
```

Proposed repair:
```c
memcpy( desc, &buf[count], 20 );	count += 20;
desc[20] = 0;
```

### C0541. Reactor kill by player 0 shows the generic message instead of his name

`main/multi.c` multi_send_destroy_controlcen, line 2091 · wrong drawing · multiplayer (not reachable now) · source: [DXX-Redux 9b59f1236](https://github.com/dxx-redux/dxx-redux/commit/9b59f1236d5f2272b83b692bc19f9a9beee96c80)

collide.c:1129 calls it on the machine where the reactor dies with Objects[who].id, which can be another player. The test player > 0 excludes player 0 (the game's creator), so when he is the killer the other machine shows TXT_CONTROL_DESTROYED instead of '<name> has destroyed the control center'. The receiving side (multi_do_controlcen_destroy) has no such exclusion.

Ours:
```c
if (player == Player_num)
	HUD_init_message(TXT_YOU_DEST_CONTROL);
else if ((player > 0) && (player < N_players))
	HUD_init_message("%s %s", Players[player].callsign, TXT_HAS_DEST_CONTROL);
```

Proposed repair:
```c
else if ((player >= 0) && (player < N_players))
```

### C0537. Level with more than 8 player starts makes multi_prep_level write past Players[]

`main/multi.c` multi_prep_level, line 2571 · memory or data corruption · multiplayer (not reachable now) · source: DXX-Rebirth, current code

NumNetPlayerPositions is the uncapped count of player objects from gameseq_init_network_players (gameseq.c:428), already confirmed as C0383 (custom level with 9+ player starts writes past Player_init and Players). multi_prep_level loops to that count over Players[MAX_PLAYERS] and LastPacketTime[MAX_PLAYERS], so it reads Players[8..].objnum and writes LastPacketTime[8..] and objects at those numbers. Only with a custom level; capping the count in gameseq_init_network_players repairs both places.

Ours:
```c
for (i = 0; i < NumNetPlayerPositions; i++)
{
	if (i != Player_num)
		Objects[Players[i].objnum].control_type = CT_REMOTE;
	Objects[Players[i].objnum].movement_type = MT_PHYSICS;
	multi_reset_player_object(&Objects[Players[i].objnum]);
	LastPacketTime[i] = 0;
}
```

Proposed repair:
```c
/* gameseq_init_network_players: treat player objects beyond the
   first MAX_PLAYERS like unused ones */
if (k >= MAX_PLAYERS) { obj_delete(i); continue; }
```

### C0536. Powerups changed into shield orbs keep the old type's size

`main/multi.c` multi_prep_level, line 2637 · wrong drawing · multiplayer (not reachable now) · source: [DXX-Rebirth ddd9d7163](https://github.com/dxx-rebirth/dxx-rebirth/commit/ddd9d71633d8819b09d28714c20ed8b51c8be446)

verify_object sets obj->size = Powerup_info[id].size when the level is loaded (gamesave.c:491). multi_prep_level then changes extra lives to invulnerability, and keys, the 4th+ invulnerability and the 4th+ cloak to shield boosts, changing only id and vclip. In the 1.5 descent.pig the sizes are: extra life 2.5, shield boost 2.5, keys 3.0, cloak 2.0, invulnerability 2.6 (read from the Powerup_info table in the pig). So an anarchy shield orb made from a key is drawn and picked up 20% larger, one made from a cloak 20% smaller.

Ours:
```c
if ((Objects[i].id >= POW_KEY_BLUE) && (Objects[i].id <= POW_KEY_GOLD))
{
	Objects[i].id = POW_SHIELD_BOOST;
	Objects[i].rtype.vclip_info.vclip_num = Powerup_info[Objects[i].id].vclip_num;
	Objects[i].rtype.vclip_info.frametime = Vclip[Objects[i].rtype.vclip_info.vclip_num].frame_time;
}
```

Proposed repair:
```c
/* in each of the four bash blocks, after setting the new id: */
Objects[i].size = Powerup_info[Objects[i].id].size;
```

### C0558. Forced robot position never marks the packet urgent (bitwise & instead of &&)

`main/multibot.c` multi_send_robot_position, line 457 · minor · multiplayer (not reachable now)

GM_NETWORK is 4; callers pass force 1 (multi_check_robot_timeout, multi_add_controlled_robot twice) or -1 (multi_robot_request_change). 1 & 4 is 0, so PacketUrgent is only set for force -1. Effect is small: every caller follows this call with multi_send_release_robot, whose multi_delete_controlled_robot sets robot_send_pending[i] = 0, so the last position queued here is dropped before it is sent anyway (force -1 already sets robot_send_pending to 1+force = 0).

Ours:
```c
robot_send_pending[Objects[objnum].ctype.ai_info.REMOTE_SLOT_NUM] = 1+force;

if (force & (Game_mode & GM_NETWORK))
	PacketUrgent = 1;
```

Proposed repair:
```c
if (force && (Game_mode & GM_NETWORK))
	PacketUrgent = 1;
```

### C0553. Robot position packet with bad segment number corrupts segment links

`main/multibot.c` multi_do_robot_position, line 724 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth e25b476de](https://github.com/dxx-rebirth/dxx-rebirth/commit/e25b476de7f1e95156889d8555fb927a13c4e5fc)

extract_shortpos takes segnum from the packet's shortpos, Asserts it only (no-op in our build), reads Vertices[Segments[segnum].verts[0]] and calls obj_relink(objnum, segnum), which links the object into Segments[segnum].objects out of bounds. A legal sender creates the shortpos from a valid object, so only a malformed or hostile packet triggers it.

Ours:
```c
set_thrust_from_velocity(&Objects[botnum]); // Try to smooth out movement
...
extract_shortpos(&Objects[botnum], (shortpos *)(buf+loc));
```

Proposed repair:
```c
segnum = ((shortpos *)(buf+loc))->segment;
if ((segnum < 0) || (segnum > Highest_segment_index))
	return;
set_thrust_from_velocity(&Objects[botnum]);
extract_shortpos(&Objects[botnum], (shortpos *)(buf+loc));
```

### C0552. Robot fire packet with negative gun number reads gun tables out of bounds

`main/multibot.c` multi_do_robot_fire, line 758 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth c64a584bf](https://github.com/dxx-rebirth/dxx-rebirth/commit/c64a584bfdc15246e128edfd0d8cdd479c96b737)

gun_num = (byte)buf[loc] gives -128..127 (byte is signed char). Only -1 is handled specially; calc_gun_point clamps only gun_num >= n_guns, so a value -128..-2 reads r->gun_points[gun_num] and r->gun_submodels[gun_num] before the array, and the garbage submodel (ubyte 0..255) indexes anim_angles[], submodel_offsets[] and submodel_parents[] (MAX_SUBMODELS 10); whether the parent walk terminates depends on the memory read. The legal sender multi_send_robot_fire passes 0..n_guns-1 or -1, so only a malformed or hostile packet triggers it.

Ours:
```c
gun_num = (byte)buf[loc];											loc += 1;
...
if (gun_num == -1)
{
...
else 
{
	calc_gun_point(&gun_point, &Objects[botnum], gun_num);
}
```

Proposed repair:
```c
if ((gun_num != -1) && ((gun_num < 0) || (gun_num >= Robot_info[Objects[botnum].id].n_guns)))
	return;
```

### C0554. Robots nobody controls drop none of their contained powerups when killed

`main/multibot.c` multi_explode_robot_sub, line 807 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth ea3cea4ce](https://github.com/dxx-rebirth/dxx-rebirth/commit/ea3cea4ce2c8d325c3302c9a05422ee9ff3f4df7)

Except for coop keys, powerups are dropped only on the machine whose Player_num equals REMOTE_OWNER. A robot with REMOTE_OWNER == -1 (not yet claimed, or released after a hit or timeout) that is killed explodes on every machine via multi_explode_robot_sub, but none of them drops: the level-placed contents (contains_count > 0) are lost. Rebirth ea3cea4ce adds the drop on the master and says the D2 source has this Parallax fix.

Ours:
```c
else if (robot->ctype.ai_info.REMOTE_OWNER == Player_num) 
{
	multi_drop_robot_powerups(robot-Objects);
	multi_delete_controlled_robot(robot-Objects);
}
```

Proposed repair:
```c
else if (robot->ctype.ai_info.REMOTE_OWNER == Player_num) 
{
	multi_drop_robot_powerups(robot-Objects);
	multi_delete_controlled_robot(robot-Objects);
}
else if ((robot->ctype.ai_info.REMOTE_OWNER == -1) && network_i_am_master())
	multi_drop_robot_powerups(robot-Objects);
```

### C0551. Multiplayer robot games: master's matcens stop for the level after about 15 robots

`main/multibot.c` multi_do_robot_explode, line 849 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth eec2fb39d](https://github.com/dxx-rebirth/dxx-rebirth/commit/eec2fb39d655335ac9a59ee3fc3eb9d867e29e13), [DXX-Redux 9360de25c](https://github.com/dxx-redux/dxx-redux/commit/9360de25cf65a5f5dc0565ffe1a76fb8c71ff0b1)

robotmaker_proc (run only on the master in GM_MULTI_ROBOTS) stops when num_robots_level - num_kills_level >= Gamesave_num_org_robots + Num_extry_robots (15). num_robots_level grows for every matcen robot (create_morph_robot, also for remote ones) and every gated robot (create_gated_robot). num_kills_level is incremented only in collide.c apply_damage_to_robot after the GM_MULTI branch has already returned, and multi_do_robot_explode does not count either, so in multiplayer no kill is ever counted, own kills included. After about 15 robots made by matcens or the boss, the master's matcens stay silent for the rest of the level. Redux 9360de2 fixes both places.

Ours:
```c
rval = multi_explode_robot_sub(botnum, killer);

if (rval && (killer == Players[Player_num].objnum))
	add_points_to_score(Robot_info[Objects[botnum].id].score_value);
```

Proposed repair:
```c
/* multibot.c multi_do_robot_explode */
if (!rval)
	return;
Players[Player_num].num_kills_level++;
Players[Player_num].num_kills_total++;
if (killer == Players[Player_num].objnum)
	add_points_to_score(Robot_info[Objects[botnum].id].score_value);
/* collide.c apply_damage_to_robot: move the two num_kills_* increments above the GM_MULTI branch */
```

### C0548. Create-robot packet: robot type and object number unchecked, Robot_info out of bounds

`main/multibot.c` multi_do_create_robot, line 894 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth 7a183c18d](https://github.com/dxx-rebirth/dxx-rebirth/commit/7a183c18d909e6af5a39b95955afd856f2c2a02c)

type = buf[5] is 0..255 and goes into create_morph_robot, which reads Robot_info[object_id] (30 entries) and Polygon_models[Robot_info[..].model_num] and creates an object with that id. objnum is only checked for < 0; map_objnum_local_to_remote(obj-Objects, objnum, pnum) then writes remote_to_local[pnum][objnum] with objnum up to 32767 (Asserts only). The legal sender multi_send_create_robot sends a valid type, so only a malformed or hostile packet triggers it.

Ours:
```c
short objnum = *(short *)(buf+3);
int type = buf[5];
...
if ((pnum < 0) || (objnum < 0) || (fuelcen_num < 0) || (fuelcen_num >= Num_fuelcenters) || (pnum >= N_players))
...
obj = create_morph_robot(&Segments[robotcen->segnum], &cur_object_loc, type);
```

Proposed repair:
```c
if ((pnum < 0) || (objnum < 0) || (objnum >= MAX_OBJECTS) || (type >= N_robot_types) || (fuelcen_num < 0) || (fuelcen_num >= Num_fuelcenters) || (pnum >= N_players))
```

### C0547. Boss teleport index check off by one: boss can teleport to a stale segment

`main/multibot.c` multi_do_boss_actions, line 952 · wrong game behaviour · multiplayer (not reachable now) · source: [DXX-Rebirth babac8144](https://github.com/dxx-rebirth/dxx-rebirth/commit/babac8144a68b4b238584629e85413eeb2f0f4e6)

The test accepts secondary == Num_boss_teleport_segs, so Boss_teleport_segs[Num_boss_teleport_segs] is read: a stale entry from an earlier level, or with 100 entries the element past the array (Boss_gate_segs follows in ai.c, layout not guaranteed). The following segnum range check prevents a crash but the boss is moved to a wrong segment. The legal sender teleport_boss sends rand_seg = (rand()*Num)>>15 < Num, and both machines build the same list, so only a malformed or hostile packet hits it.

Ours:
```c
if ((secondary < 0) || (secondary > Num_boss_teleport_segs))
{
	Int3(); // Bad segnum for boss teleport, ROB!!
	return;
}
teleport_segnum = Boss_teleport_segs[secondary];
```

Proposed repair:
```c
if ((secondary < 0) || (secondary >= Num_boss_teleport_segs))
```

### C0546. Boss gate/teleport packet: robot type and player number used unchecked, out of bounds

`main/multibot.c` multi_do_boss_actions, line 1003 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth 7a183c18d](https://github.com/dxx-rebirth/dxx-rebirth/commit/7a183c18d909e6af5a39b95955afd856f2c2a02c)

pnum = buf[1] and secondary = buf[5] are 0..255 (-funsigned-char); the dispatcher multi_process_data checks neither. Gate (action 3): gate_in_robot(secondary,...) -> create_gated_robot reads Robot_info[secondary] and Polygon_models[robptr->model_num] with MAX_ROBOT_TYPES 30, then obj_create with that id; map_objnum_local_to_remote(..., pnum) writes remote_to_local[pnum][...] (Asserts only). Teleport (action 1): Players[pnum].objnum with pnum >= MAX_PLAYERS reads past Players and then Objects[garbage].pos. A legal sender sends randtype from Super_boss_gate_list and its own Player_num, so only a malformed or hostile packet triggers it.

Ours:
```c
pnum = buf[loc]; 							loc += 1;
...
secondary = buf[loc];					loc += 1;
...
vm_vec_sub(&boss_dir, &Objects[Players[pnum].objnum].pos, &boss_obj->pos);
...
if (gate_in_robot(secondary, segnum))
	map_objnum_local_to_remote(Net_create_objnums[0], remote_objnum, pnum);
```

Proposed repair:
```c
if ((pnum < 0) || (pnum >= N_players) || (pnum == Player_num))
	return;
...
case 3:
	if (... || (secondary >= N_robot_types))
	{
		Int3();
		return;
	}
```

### C0550. Robot powerup packet: unchecked type/id/segment/count, game exit or out of bounds writes

`main/multibot.c` multi_do_create_robot_powerups, line 1041 · crash or hang · multiplayer (not reachable now) · source: [DXX-Rebirth 639c6b928](https://github.com/dxx-rebirth/dxx-rebirth/commit/639c6b92868d5f410a986ae85b80635f9f13def7)

contains_count/type/id come from bytes 0..255 and segnum from a short, none checked; pnum is only Asserted. In object_create_egg a type other than OBJ_POWERUP/OBJ_ROBOT reaches Error() and ends the program; contains_id indexes Powerup_info or is used as robot id unchecked; segnum goes to obj_create unchecked. The OBJ_ROBOT branch has no Net_create_loc >= MAX_NET_CREATE_OBJECTS test (the powerup branch has), so a count above 19/20 writes past Net_create_objnums. That last point is also reachable on the sending side via multi_drop_robot_powerups for a custom level robot containing more than 20 robots (not checked whether any such level exists). Stock packets from a legal sender are in range.

Ours:
```c
pnum = buf[loc];								loc += 1;
del_obj.contains_count = buf[loc];		loc += 1;	
del_obj.contains_type = buf[loc];		loc += 1;
del_obj.contains_id = buf[loc]; 			loc += 1;
del_obj.segnum = *(short *)(buf+loc);	loc += 2;
...
egg_objnum = object_create_egg(&del_obj);
```

Proposed repair:
```c
if ((pnum < 0) || (pnum >= N_players) || (del_obj.segnum < 0) || (del_obj.segnum > Highest_segment_index))
	return;
if (del_obj.contains_type == OBJ_POWERUP) {
	if (del_obj.contains_id >= N_powerup_types) return;
} else if (del_obj.contains_type == OBJ_ROBOT) {
	if (del_obj.contains_id >= N_robot_types) return;
} else
	return;
if (del_obj.contains_count > MAX_ROBOT_POWERUPS)
	del_obj.contains_count = MAX_ROBOT_POWERUPS;
/* fireball.c OBJ_ROBOT branch: same Net_create_loc test as the powerup branch */
```

### C0557. Robot owned by us without a control slot gets hands-off slot 5: writes past 3-entry arrays

`main/multibot.c` multi_robot_request_change, line 1162 · memory or data corruption · multiplayer (not reachable now) · source: [DXX-Rebirth bb9930bf5](https://github.com/dxx-rebirth/dxx-rebirth/commit/bb9930bf5b187aaf9aab0831f0c981f617adf3ea)

multi_do_claim_robot (and multi_do_robot_position for an unowned robot with REMOTE_SLOT_NUM > 3) sets REMOTE_OWNER = pnum from the packet without rejecting our own Player_num, leaving a robot with REMOTE_OWNER == Player_num and REMOTE_SLOT_NUM 0 that is not in robot_controlled[]. When the player hits it, multi_robot_request_change releases robot_controlled[0] (another robot or -1) and sets this robot's REMOTE_SLOT_NUM = 5 while REMOTE_OWNER stays Player_num. multi_can_move_robot then reads robot_fired[5] and writes robot_agitation[5] and robot_last_message_time[5] (MAX_ROBOTS_CONTROLLED is 3), and multi_send_robot_fire/position write robot_fire_buf/robot_send_pending/robot_last_send_time[5]; the slot checks are Asserts. Triggered by a packet carrying our player number; a path from legal packets alone was not found.

Ours:
```c
if (robot_send_pending[slot])
	multi_send_robot_position(robot_controlled[slot], -1);
multi_send_release_robot(robot_controlled[slot]);
robot->ctype.ai_info.REMOTE_SLOT_NUM = 5;  // Hands-off period
...
int slot_num = Objects[objnum].ctype.ai_info.REMOTE_SLOT_NUM;
Assert((slot_num > -1) && (slot_num < MAX_ROBOTS_CONTROLLED));
```

Proposed repair:
```c
/* multi_robot_request_change, after the slot range test */
if (robot_controlled[slot] != robot-Objects)
	return;
/* multi_can_move_robot */
if ((slot_num < 0) || (slot_num >= MAX_ROBOTS_CONTROLLED))
	return 0;
/* multi_do_claim_robot / multi_do_robot_position */
if ((pnum < 0) || (pnum >= N_players) || (pnum == Player_num))
	return;
```

### C0559. Game list request and quit-joining packets send 3 uninitialised stack bytes

`main/network.c` network_send_game_list_request, line 1086 · minor · multiplayer (not reachable now) · source: [DXX-Rebirth aa93a2ca4](https://github.com/dxx-rebirth/dxx-rebirth/commit/aa93a2ca45d0bdaadc39683322a13b88d2c948c8)

sequence_packet me is filled except player.socket and player.connected (3 bytes), in network_send_game_list_request and in the 'Aborting join' block of network_wait_for_sync (line 2422). The receivers (PID_GAME_LIST -> network_send_game_info, PID_QUIT_JOINING -> network_remove_player/network_stop_resync) use only type, callsign, node and server, so only stack bytes leak onto the wire. Same kind as H05 (MAP.md), which covers only the end-of-level and refusal packets.

Ours:
```c
sequence_packet me;

mprintf((0, "Sending game_list request.\n"));
memcpy( me.player.callsign, Players[Player_num].callsign, CALLSIGN_LEN+1 );
memcpy( me.player.node, ipx_get_my_local_address(), 6 );
memcpy( me.player.server, ipx_get_my_server_address(), 4 );
me.type = PID_GAME_LIST;
```

Proposed repair:
```c
sequence_packet me;

memset(&me, 0, sizeof(sequence_packet));
/* same in network_wait_for_sync before me.type = PID_QUIT_JOINING */
```

### C0575. Demo playback percentage wrong for demo files above about 43 MB

`main/newdemo.c` newdemo_get_percent_done, line 857 · minor · long session · source: [DXX-Rebirth, since its first commit](https://github.com/dxx-rebirth/dxx-rebirth/blob/5bdea2b5a41e71a9e5315ed559f1b2021e1c0a98/main/newdemo.c)

ftell() returns a 32 bit long; ftell*100 wraps (-fwrapv) above 2^31, but the division by the unsigned int Newdemo_size converts it to unsigned, so the value stays correct up to a product of 2^32, i.e. a file position of 42,949,672 bytes (not 21 MB as claimed). Beyond that the 'DEMO PLAYBACK (x% DONE)' text in game.c shows a wrong percentage. Display only.

Ours:
```c
return (ftell(infile)*100)/Newdemo_size;
```

Proposed repair:
```c
return ftell(infile) / (Newdemo_size / 100 + 1);
```

### C0564. Damaged demo: segment and side numbers index Segments/Walls without any check

`main/newdemo.c` my_extract_shortpos, line 888 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

Every segment number in a demo is a short or int taken straight from the file. my_extract_shortpos reads Segments[segnum].verts[0] and then Vertices[...] before the caller's 'segnum > Highest_segment_index' test, which also lets negative values through. WALL_HIT_PROCESS, TRIGGER, WALL_TOGGLE (int segnum, side), EFFECT_BLOWUP, DOOR_OPENING (short segnum, byte side) and WALL_SET_TMAP_NUM1/2 (seg, cseg, side, cside) index Segments[] and sides[] unchecked and the last two write tmap_num there; MORPH_FRAME calls obj_link with the read segment without even the Highest_segment_index test. A damaged or hostile .dem therefore reads and writes outside Segments (MAX_SEGMENTS 900) and Vertices. Guess, not traced: rewinding across a level change in a multi-level demo can feed segment numbers of the other level to the paths without the Highest_segment_index test.

Ours:
```c
segnum = spp->segment;
objp->segnum = segnum;
objp->pos.x = (spp->xo << RELPOS_PRECISION) + Vertices[Segments[segnum].verts[0]].x;
...
wall_hit_process(&Segments[segnum], side, damage, player, &(Objects[0]) );
...
Segments[seg].sides[side].tmap_num = Segments[cseg].sides[cside].tmap_num = tmap;
...
check_effect_blowup(&(Segments[segnum]), side, &pnt);
```

Proposed repair:
```c
/* in my_extract_shortpos */
if (segnum < 0 || segnum > Highest_segment_index) {
	nd_bad_read = -1;
	segnum = 0;
}
/* before each event's Segments[] use */
if (segnum < 0 || segnum > Highest_segment_index || side < 0 || side >= MAX_SIDES_PER_SEGMENT)
	break;
```

### C0602. Write error while recording a demo recurses until the stack overflows

`main/newdemo.c` newdemo_write, line 925 · crash or hang · demo file · source: [DXX-Rebirth 06968db4b](https://github.com/dxx-rebirth/dxx-rebirth/commit/06968db4bc2b462a5a152ae1f3e46114bace71ea)

When fwrite returns fewer elements (disk filled by something else, quota, I/O error), newdemo_write sets Newdemo_no_space=2 and calls newdemo_stop_recording. Its first action is nd_write_byte(ND_EVENT_EOF), which calls newdemo_write again; the stream is still in error with a full buffer, so fwrite fails again and newdemo_stop_recording is entered again, without end, until the stack overflows. Nothing checks Newdemo_no_space at entry. The Newdemo_size limit (B19 path) normally comes first, so this needs the disk to fill from outside the demo or a write error.

Ours:
```c
	num_written = fwrite( buffer, elsize, nelem, outfile );
...
	if (num_written == nelem)
		return num_written;

	Newdemo_no_space=2;
	newdemo_stop_recording();
	return -1;
```

Proposed repair:
```c
int newdemo_write( void *buffer, int elsize, int nelem )
{
	int num_written, total_size;

	if (Newdemo_no_space == 2)
		return -1;
```

### C0572. Demo string length unchecked: HUD message or name overflows a stack buffer

`main/newdemo.c` nd_read_string, line 1026 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 844e5f92b](https://github.com/dxx-rebirth/dxx-rebirth/commit/844e5f92b2df26a6301844eeaab301dd90a74212), [DXX-Rebirth 6de5587a0](https://github.com/dxx-rebirth/dxx-rebirth/commit/6de5587a067951b194a1fc9e189d6a4431ce496a)

nd_read_string takes a signed length byte from the file and freads that many bytes into the caller's buffer: hud_msg[60], current_mission[9], Netgame.team_name[], Players[].callsign and old/new_callsign[CALLSIGN_LEN+1]. The recorder writes strlen+1 of any HUD message up to 149 characters (HUD_MESSAGE_LENGTH 150), so a length of 60..127 overflows hud_msg, and 128 and more become negative, which newdemo_read passes to fread as a huge element size, reading the rest of the file over the stack. Single-player messages of the 1.5 text are all under 60 characters; a network-game demo can hold a longer 'Message sent to ...' feedback line (16 characters plus five or more matching callsigns), and any damaged demo can. The message is then passed to HUD_init_message as the format string, so a recorded '%' from a player's chat text is interpreted by vsprintf.

Ours:
```c
static void nd_read_string(char *str)
{
	byte len;

	nd_read_byte(&len);
	newdemo_read(str, len, 1);
}
...
char hud_msg[60];
nd_read_string(&(hud_msg[0]));
if (nd_bad_read) { done = -1; break; }
HUD_init_message( hud_msg );
```

Proposed repair:
```c
static void nd_read_string(char *str, int size)
{
	ubyte len;

	nd_read_byte(&len);
	if (len > size) { nd_bad_read = -1; return; }
	newdemo_read(str, len, 1);
	str[size-1] = 0;
}
/* callers pass sizeof(buffer); hud_msg becomes char hud_msg[HUD_MESSAGE_LENGTH+1]
   and is shown with HUD_init_message("%s", hud_msg); */
```

### C0567. Damaged demo: object id and model number index game tables unchecked

`main/newdemo.c` nd_read_object, line 1117 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

obj->id is a byte from the file and indexes Robot_info[30], Powerup_info[29] and Polygon_models[85] (clutter) without a check. For polygon objects that are not robots, players or clutter, model_num is an int from the file; Polygon_models[model_num].n_models then bounds a loop that writes vms_angvec entries into anim_angles[MAX_SUBMODELS=10], so a bad model number reads outside Polygon_models and can write past the object into the next Objects entries. render_type, type and the player id used for multi_player_textures[obj->id-1] are not validated either.

Ours:
```c
obj->size = Polygon_models[Robot_info[obj->id].model_num].rad;
...
obj->size = Powerup_info[obj->id].size;
...
obj->size = Polygon_models[obj->id].rad;
...
nd_read_int(&(obj->rtype.pobj_info.model_num));
...
for (i = 0; i < Polygon_models[obj->rtype.pobj_info.model_num].n_models; i++)
	nd_read_angvec(&obj->rtype.pobj_info.anim_angles[i]);
```

Proposed repair:
```c
/* after reading type and id */
if ((obj->type == OBJ_ROBOT && obj->id >= N_robot_types) ||
    (obj->type == OBJ_POWERUP && obj->id >= N_powerup_types) ||
    (obj->type == OBJ_CLUTTER && obj->id >= N_polygon_models)) {
	nd_bad_read = -1;
	return;
}
/* after reading model_num */
if ((unsigned)obj->rtype.pobj_info.model_num >= N_polygon_models ||
    Polygon_models[obj->rtype.pobj_info.model_num].n_models > MAX_SUBMODELS) {
	nd_bad_read = -1;
	return;
}
```

### C0597. Demo recorded mid-level shows already opened or blasted walls as intact

`main/newdemo.c` newdemo_record_start_demo, line 1503 · wrong drawing · demo file · source: [DXX-Rebirth 27b9a8c2a](https://github.com/dxx-rebirth/dxx-rebirth/commit/27b9a8c2a2d7243397dbfb3c5023fa869c3eb8c2)

Playback reloads the level from the level file (LoadLevel in the NEW_LEVEL event), and wall textures change in a demo only through the WALL_SET_TMAP events recorded while a door animates or a wall is blown up. newdemo_record_start_demo records header, ammo, energy, flags and the level number, but not the current wall textures, so doors opened and walls blasted before F5 appear in their level-file state while the recorded ship flies through them. A rear view that is active when recording starts is not recorded either, so playback looks forward until the next rear view event. The claim that a new level does not record the rear view end is wrong: StartLevel calls reset_rear_view, which records RESTORE_REARVIEW. Whether the renderer then also treats the opened door as passable depends on Walls[].flags, which no event carries (not checked).

Ours:
```c
	nd_write_byte((byte)Primary_weapon);
	nd_write_byte((byte)Secondary_weapon);
	Newdemo_start_frame = FrameCount;
	newdemo_set_new_level(Current_level_num);
	start_time();
}
```

Proposed repair:
```c
	newdemo_set_new_level(Current_level_num);
	for (i = 0; i < Num_walls; i++) {
		segment *seg = &Segments[Walls[i].segnum];
		int side = Walls[i].sidenum;
		short cseg = seg->children[side];
		int cside = (cseg >= 0) ? find_connect_side(seg, &Segments[cseg]) : side;

		if (cseg < 0) cseg = Walls[i].segnum;
		newdemo_record_wall_set_tmap_num1(Walls[i].segnum, side, cseg, cside, seg->sides[side].tmap_num);
		newdemo_record_wall_set_tmap_num2(Walls[i].segnum, side, cseg, cside, seg->sides[side].tmap_num2);
	}
	if (Rear_view)
		newdemo_record_rearview();
```

### C0583. Multiplayer demo with bad player count or player number writes outside Players[]

`main/newdemo.c` newdemo_read_demo_start, line 1985 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 9ee9e176c](https://github.com/dxx-rebirth/dxx-rebirth/commit/9ee9e176c80442ed5e8e904a27424f2d3cd96cf1)

Multiplayer demos play back without the network layer: GM_MULTI comes from the demo header. The count byte goes into the low byte of int N_players (0..255, upper bytes 0 since N_players never exceeds 8). Values 9..127 make the loop write callsign, connected and scores into Players[8..126], past the 8 entries. 255 never ends the loop because the counter is a signed byte that wraps from 127 to -128, so it writes Players[-128..127] until it crashes. The same unchecked count is in newdemo_goto_end (line 2964). In newdemo_read_frame_information the MULTI_CLOAK/DECLOAK/DEATH/KILL/CONNECT/RECONNECT/DISCONNECT/SCORE events use the signed pnum byte (-128..127) as the Players[] index and as the shift in 1 << pnum, and MULTI_CONNECT increments N_players without a limit.

Ours:
```c
byte i, version, game_type, laser_level;
...
	nd_read_byte((byte *)&N_players);
	for (i = 0 ; i < N_players; i++) {
		Players[i].cloak_time = 0;
		Players[i].invulnerable_time = 0;
		nd_read_string(Players[i].callsign);
...
	nd_read_byte(&pnum);
	...
	Players[pnum].flags |= PLAYER_FLAGS_CLOAKED;
	Newdemo_players_cloaked |= (1 << pnum);
```

Proposed repair:
```c
	nd_read_byte((byte *)&N_players);
	if ((N_players < 0) || (N_players > MAX_PLAYERS))
		return 1;		// same check in newdemo_goto_end
...
// after each nd_read_byte(&pnum) in newdemo_read_frame_information:
	if ((pnum < 0) || (pnum >= MAX_PLAYERS)) { done = -1; break; }
// in ND_EVENT_MULTI_CONNECT:
	if (new_player && (N_players < MAX_PLAYERS))
		N_players++;
```

### C0596. Weapon numbers from a demo index ammo arrays and weapon tables unchecked

`main/newdemo.c` newdemo_read_demo_start, line 2045 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

Primary_weapon and Secondary_weapon are signed bytes read straight from the demo header (also in newdemo_goto_end line 2951 and in the PLAYER_WEAPON event, including old_weapon). The PRIMARY_AMMO/SECONDARY_AMMO events then write Players[Player_num].primary_ammo[Primary_weapon] / secondary_ammo[Secondary_weapon] with an index of -128..127, up to 254 bytes outside the 5-entry ushort arrays, into other fields or other Players[] entries. The gauges read primary_ammo[Primary_weapon] and the weapon name tables with the same index, which can read an invalid string pointer. Stock demos record valid numbers.

Ours:
```c
	nd_read_byte((byte *)&Primary_weapon);
	nd_read_byte((byte *)&Secondary_weapon);
...
				Players[Player_num].primary_ammo[Primary_weapon] = new_ammo;
...
				Players[Player_num].secondary_ammo[Secondary_weapon] = new_ammo;
```

Proposed repair:
```c
// after both reads in newdemo_read_demo_start and newdemo_goto_end:
	if ((Primary_weapon < 0) || (Primary_weapon >= MAX_PRIMARY_WEAPONS))
		Primary_weapon = 0;
	if ((Secondary_weapon < 0) || (Secondary_weapon >= MAX_SECONDARY_WEAPONS))
		Secondary_weapon = 0;
// in ND_EVENT_PLAYER_WEAPON after the three reads:
			if ((weapon_num < 0) || (old_weapon < 0) || (weapon_num >= MAX_PRIMARY_WEAPONS) || (old_weapon >= MAX_PRIMARY_WEAPONS))
				break;		// both maxima are 5
```

### C0580. Reactor trigger on a side without wall or child corrupts memory in demo playback

`main/newdemo.c` newdemo_pop_ctrlcen_triggers, line 2086 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 8ae4ef9eb](https://github.com/dxx-rebirth/dxx-rebirth/commit/8ae4ef9eb54ad9adae183486dd666ec2e2ea91cf)

Normal play tolerates a reactor trigger on a side without a wall (wall_toggle returns on wall_num == -1), so such levels play fine; Rebirth found them in released levels (Counterstrike 9 and 11, D2). When the reactor is destroyed in demo playback, or a rewind crosses a level change, newdemo_pop_ctrlcen_triggers indexes Segments[-1] for a side without child and Walls[-1].clip_num for a side without wall, then WallAnims[garbage].frames[n-1], and writes the result into tmap_num/tmap_num2 of the side and of csegp->sides[cside], which for Segments[-1] lies before the Segments array.

Ours:
```c
seg = &Segments[ControlCenterTriggers.seg[i]];
side = ControlCenterTriggers.side[i];
csegp = &Segments[seg->children[side]];
cside = find_connect_side(seg, csegp);
anim_num = Walls[seg->sides[side].wall_num].clip_num;
n = WallAnims[anim_num].num_frames;
```

Proposed repair:
```c
side = ControlCenterTriggers.side[i];
if (seg->children[side] < 0 || seg->sides[side].wall_num == -1)
	continue;
csegp = &Segments[seg->children[side]];
```

### C0624. Damaged demo with two viewer records in a frame makes a segment list loop forever

`main/newdemo.c` newdemo_read_frame_information, line 2154 · crash or hang · damaged or hostile file · source: [DXX-Redux d84f358ff](https://github.com/dxx-redux/dxx-redux/commit/d84f358ff75ef6542b5e9c0bf4473ea0b92dc7a0)

At the start of each demo frame all Segments[].objects are set to -1. ND_EVENT_VIEWER_OBJECT reads into Viewer, sets Viewer->next/prev/segnum to -1 and calls obj_link without unlinking. A normal demo has one viewer record per frame (render.c:1495 after each start-frame record), but a damaged demo with a second viewer record in the same frame links Viewer again: if it is the head of that segment, obj_link sets Viewer->next to Viewer itself (if it is deeper in the list, the list becomes a cycle). Every walk of that segment's object list (rendering, collision) then never ends. Redux's guard in obj_link covers only the head case.

Ours:
```c
case ND_EVENT_VIEWER_OBJECT:				// Followed by an object structure
	nd_read_object(Viewer);
	if (Newdemo_vcr_state != ND_STATE_PAUSED) {
		if (nd_bad_read) { done = -1; break; }
		segnum = Viewer->segnum;
		Viewer->next = Viewer->prev = Viewer->segnum = -1;
		...
		obj_link(Viewer-Objects,segnum);
```

Proposed repair:
```c
static int nd_viewer_linked;	/* = 0 where Segments[].objects are reset */
...
case ND_EVENT_VIEWER_OBJECT:
	if (nd_viewer_linked) {
		obj_unlink(Viewer-Objects);
		nd_viewer_linked = 0;
	}
	nd_read_object(Viewer);
	...
		obj_link(Viewer-Objects,segnum);
		nd_viewer_linked = 1;
```

### C0586. Demo HUD message text overflows a 60 byte stack buffer and is used as printf format

`main/newdemo.c` newdemo_read_frame_information, line 2312 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 63dc72ba4](https://github.com/dxx-rebirth/dxx-rebirth/commit/63dc72ba4a20824cee937645433ade28d2fb5c2d)

nd_read_string reads a signed length byte and then that many bytes, with no bound and no terminator. In the HUD message event the target is char hud_msg[60]: a length of 61..127 overflows the stack frame of newdemo_read_frame_information, and a negative length becomes a huge size_t in fread, which copies the rest of the file onto the stack. The text is then passed as the format string to HUD_init_message, which vsprintf's it into HUD_messages[][155]: %s or %n in a demo read or write through garbage varargs, and %-conversions can expand past 155 bytes. Stock single player messages are all under 60 characters (checked in descent.txb); a multiplayer chat message containing '%' recorded by a legitimate game would also be misformatted on playback (guess, not traced).

Ours:
```c
static void nd_read_string(char *str)
{
	byte len;

	nd_read_byte(&len);
	newdemo_read(str, len, 1);
}
...
			char hud_msg[60];
			nd_read_string(&(hud_msg[0]));
			if (nd_bad_read) { done = -1; break; }
			HUD_init_message( hud_msg );
```

Proposed repair:
```c
static void nd_read_string(char *str, int size)
{
	ubyte len;

	nd_read_byte(&len);
	if (len > size) { nd_bad_read = -1; return; }
	newdemo_read(str, len, 1);
	str[size - 1] = 0;
}
// callers pass sizeof of the target; here:
			char hud_msg[155];
			nd_read_string(hud_msg, sizeof(hud_msg));
			HUD_init_message("%s", hud_msg);
```

### C0585. Demo HUD messages shown a frame early and re-posted on every interpolated frame

`main/newdemo.c` newdemo_read_frame_information, line 2314 · minor · demo file · source: [DXX-Rebirth 2196bdae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2196bdae0d0f9cd7fe93dad97efadda63eb5747b)

Interpolated playback is on by default (Newdemo_do_interpolate = 1) and is chosen when playback runs faster than the recording. interpolate_frame then sets Newdemo_vcr_state = ND_STATE_PAUSED, reads the next recorded frame, goes back two frames and reads the current one again, all in PAUSED state. Every other event checks for PAUSED, but ND_EVENT_HUD_MESSAGE always calls HUD_init_message, so the next frame's message appears before its frame and the current frame's message is posted again on every rendered frame. An identical last message only restarts its 3 s timer; when two neighbouring recorded frames both carry messages, they are added alternately and fill the 4-line HUD with repeats.

Ours:
```c
		case ND_EVENT_HUD_MESSAGE: {
			char hud_msg[60];

			nd_read_string(&(hud_msg[0]));
			if (nd_bad_read) { done = -1; break; }
			HUD_init_message( hud_msg );
			break;
			}
```

Proposed repair:
```c
			if (nd_bad_read) { done = -1; break; }
			if (Newdemo_vcr_state != ND_STATE_PAUSED)
				HUD_init_message("%s", hud_msg);
			break;
```

### C0591. Homing warning in demo playback always beeps at the fastest rate

`main/newdemo.c` newdemo_read_frame_information, line 2469 · wrong sound · demo file · source: [DXX-Redux 613003637](https://github.com/dxx-redux/dxx-redux/commit/61300363783574f5b91ecde024f31ea55a3b6098)

newdemo_record_homing_distance stores the distance in whole units (distance>>16 as a short). Playback shifts it left by 16 and i2f shifts by 16 again, 32 bits in total, so homing_object_dist is always 0 whenever the event is present. play_homing_warning computes beep_delay = 0/128, clamps it to F1_0/8 and beeps every 1/16 s regardless of the recorded distance, which in the game ranges from 1/16 s to 1/2 s. The lock indicator only checks >= 0 and is not affected.

Ours:
```c
		case ND_EVENT_HOMING_DISTANCE: {
			short distance;

			nd_read_short(&distance);
			Players[Player_num].homing_object_dist = i2f((int)(distance << 16));
			break;
		}
```

Proposed repair:
```c
			nd_read_short(&distance);
			Players[Player_num].homing_object_dist = i2f((int)distance);
```

### C0595. Demo stays in letterbox view after jumping to the start while dead

`main/newdemo.c` newdemo_read_frame_information, line 2475 · wrong drawing · demo file · source: [DXX-Rebirth 2cb3bac25](https://github.com/dxx-rebirth/dxx-rebirth/commit/2cb3bac259992b62e78366a44a24c9a2705f6c88)

The LETTERBOX event saves Cockpit_mode in a static before switching to CM_LETTERBOX, without checking whether the cockpit is already letterbox. newdemo_goto_beginning (Ctrl+Left, or rewinding within the first 10 frames) does not restore the cockpit. If the user does that while the recorded player is dead, Cockpit_mode stays CM_LETTERBOX; at the next recorded death saved_letter_cockpit becomes CM_LETTERBOX, and the following RESTORE_COCKPIT selects letterbox again, so the rest of the demo plays without cockpit. The rewind branch of RESTORE_COCKPIT has the same unchecked save.

Ours:
```c
		case ND_EVENT_LETTERBOX:
			if ((Newdemo_vcr_state == ND_STATE_PLAYBACK) || (Newdemo_vcr_state == ND_STATE_FASTFORWARD) || (Newdemo_vcr_state == ND_STATE_ONEFRAMEFORWARD)) {
				saved_letter_cockpit = Cockpit_mode;
				select_cockpit(CM_LETTERBOX);
			} else if ((Newdemo_vcr_state == ND_STATE_REWINDING) || (Newdemo_vcr_state == ND_STATE_ONEFRAMEBACKWARD))
				select_cockpit(saved_letter_cockpit);
```

Proposed repair:
```c
// in ND_EVENT_LETTERBOX (forward) and ND_EVENT_RESTORE_COCKPIT (rewind):
				if (Cockpit_mode != CM_LETTERBOX)
					saved_letter_cockpit = Cockpit_mode;
				select_cockpit(CM_LETTERBOX);
```

### C0576. Go-to-end on a truncated demo uses unset locals and ignores read errors

`main/newdemo.c` newdemo_goto_end, line 2904 · minor · damaged or hostile file · source: [DXX-Rebirth 03e026756](https://github.com/dxx-rebirth/dxx-rebirth/commit/03e026756ee700702d17dc314847a9f0c62223ff)

newdemo_goto_end trusts the trailer and never tests nd_bad_read. On a demo without a valid trailer (recording cut off, damaged file) the last bytes give a random level byte; if it passes the range test, byte_count is random and the fseek can go past the end of the file, after which every fread fails and energy, shield, laser_level, frame_length and loc keep stack garbage: the HUD shows garbage energy/shields/laser level and the final fseek(-frame_length) lands at a random place. newdemo_read_frame_information then fails, shows the error box, and goto_end still sets PAUSED.

Ours:
```c
short frame_length, byte_count, bshort;
byte level, bbyte, laser_level;
ubyte energy, shield;
int i, loc, bint;
...
nd_read_byte(&energy);
nd_read_byte(&shield);
Players[Player_num].energy = i2f(energy);
Players[Player_num].shields = i2f(shield);
```

Proposed repair:
```c
short frame_length = 0, byte_count = 0, bshort;
byte level = 0, bbyte, laser_level = 0;
ubyte energy = 0, shield = 0;
...
nd_read_short(&byte_count);
if (nd_bad_read || byte_count <= 0) {
	newdemo_stop_playback();
	return;
}
```

### C0577. After go-to-end in a network demo cloaked opponents are drawn uncloaked

`main/newdemo.c` newdemo_goto_end, line 2932 · wrong drawing · demo file · source: [DXX-Rebirth d57c2981c](https://github.com/dxx-rebirth/dxx-rebirth/commit/d57c2981c251f640d5b87d4e08b6019fa63105f1)

The registered newdemo_goto_end reads the cloak mask from the trailer into Newdemo_players_cloaked but does not set PLAYER_FLAGS_CLOAKED in Players[i].flags (the SHAREWARE variant above it does). newdemo_playback_one_frame only refreshes cloak_time from the mask, and object.c draws a player cloaked only when Players[obj->id].flags has PLAYER_FLAGS_CLOAKED, so an opponent whose MULTI_CLOAK event was skipped by the jump is drawn uncloaked until the next cloak event. Needs a demo recorded in a network game (e.g. with DOS 1.5).

Ours:
```c
if (Newdemo_game_mode & GM_MULTI)
	nd_read_byte(&Newdemo_players_cloaked);
else
	nd_read_byte(&bbyte);
```

Proposed repair:
```c
if (Newdemo_game_mode & GM_MULTI) {
	nd_read_byte(&Newdemo_players_cloaked);
	for (i = 0; i < MAX_PLAYERS; i++)
		if (Newdemo_players_cloaked & (1 << i))
			Players[i].flags |= PLAYER_FLAGS_CLOAKED;
		else
			Players[i].flags &= ~PLAYER_FLAGS_CLOAKED;
} else
	nd_read_byte(&bbyte);
```

### C0578. Demo playback style chosen from a wrapped fix multiply after 0.42 s

`main/newdemo.c` newdemo_playback_one_frame, line 3267 · minor · demo file · source: [DXX-Rebirth 5eaf164d7](https://github.com/dxx-rebirth/dxx-rebirth/commit/5eaf164d724276bc45ea553098194fa7c2693d8a)

nd_playback_total * INTERPOL_FACTOR multiplies two fix values as plain ints (INTERPOL_FACTOR = 78643); the product passes 2^31 once nd_playback_total exceeds 27307 (0.417 s) and wraps (-fwrapv). The check runs from frame 11 on while the style is NORMAL; from 0.417 to 0.833 s the product is negative and always below nd_recorded_total, so INTERPOLATE_PLAYBACK is chosen whenever SKIP was not chosen first, also when playback runs at the recorded rate or slower within the frame jitter, instead of only when it is 20% faster. INTERPOLATE then stays for the whole demo (extra frame reads and seeks every frame). The intended fixmul has no overflow.

Ours:
```c
if ((playback_style == NORMAL_PLAYBACK) && (NewdemoFrameCount > 10))
	if ((nd_playback_total * INTERPOL_FACTOR) < nd_recorded_total) {
```

Proposed repair:
```c
if ((playback_style == NORMAL_PLAYBACK) && (NewdemoFrameCount > 10))
	if (fixmul(nd_playback_total, INTERPOL_FACTOR) < nd_recorded_total) {
```

### C0599. Starting demo recording in an unwritable directory crashes

`main/newdemo.c` newdemo_start_recording, line 3373 · crash or hang · demo file · source: [DXX-Rebirth db2c91597](https://github.com/dxx-rebirth/dxx-rebirth/commit/db2c91597e59a151087378b9951de86b7ea61608)

fopen("tmpdemo.dem", "wb") in the current directory is not checked. When it fails (directory not writable for the user, while statvfs still reports enough free space so the 500000 byte check passes), Newdemo_state is already RECORDING and newdemo_record_start_demo calls fwrite with a NULL FILE pointer, which faults in glibc.

Ours:
```c
	Newdemo_state = ND_STATE_RECORDING;
	outfile = fopen( DEMO_FILENAME, "wb" );
	newdemo_record_start_demo();
```

Proposed repair:
```c
	outfile = fopen( DEMO_FILENAME, "wb" );
	if (outfile == NULL) {
		nm_messagebox(NULL, 1, TXT_OK, "Cannot create demo file.");
		return;
	}
	Newdemo_state = ND_STATE_RECORDING;
	newdemo_record_start_demo();
```

### C0584. Demo plays in rear view when the game was quit or the last demo ended in rear view

`main/newdemo.c` newdemo_start_playback, line 3583 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth eba88d78b](https://github.com/dxx-rebirth/dxx-rebirth/commit/eba88d78b87725f9c52334313dcd327106797dbd)

Rear_view is cleared only by reset_rear_view (StartLevel, death, exit sequence, multi) and by the rear view events of a demo. Tapping the rear view key sets Rear_view=1 until the next press; quitting the game with ESC then leaves it set, and so does a demo that ends between a REARVIEW and a RESTORE_REARVIEW event (newdemo_stop_playback does not touch it). The next demo started from the menu or by autodemo sets Viewer = ConsoleObject = &Objects[0], so render_frame's `Rear_view && (Viewer==ConsoleObject)` draws the view backwards and draw_hud hides the HUD until the demo itself records a rear view event. A new game is not affected because StartLevel calls reset_rear_view.

Ours:
```c
	Game_mode = GM_NORMAL;
	Newdemo_state = ND_STATE_PLAYBACK;
	Newdemo_vcr_state = ND_STATE_PLAYBACK;
	Newdemo_old_cockpit = Cockpit_mode;
...
void newdemo_stop_playback()
{
	fclose( infile );
	Newdemo_state = ND_STATE_NORMAL;
```

Proposed repair:
```c
	Game_mode = GM_NORMAL;
	Rear_view = 0;
	Newdemo_state = ND_STATE_PLAYBACK;
...
void newdemo_stop_playback()
{
	fclose( infile );
	Rear_view = 0;
	Newdemo_state = ND_STATE_NORMAL;
```

### C0601. Demo that fails in its first two frames longjmps to a dead or unset jump buffer

`main/newdemo.c` newdemo_start_playback, line 3591 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 2ecc4c4a0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2ecc4c4a07ca99cc301d0815e31f86ce1f307452)

newdemo_start_playback is called from the main menu, the idle autodemo and the -autodemo start, outside game(). It runs two newdemo_playback_one_frame calls; if newdemo_read_frame_information returns -1 there (truncated file, ND_EVENT_EOF in the first frame of a one-frame demo, level number outside the mission), newdemo_stop_playback does longjmp(LeaveGame). LeaveGame is only set by game() (and the modem/network join code): before the first game it is all zeros, afterwards it points into the stack frame of a game() call that has returned. Either way the jump crashes or resumes in a dead frame.

Ours:
```c
	Function_mode = FMODE_GAME;
	newdemo_playback_one_frame();		// this one loads new level
	newdemo_playback_one_frame();		// get all of the objects to renderb game
}
...
	Game_mode = GM_GAME_OVER;
	Function_mode = FMODE_MENU;
	longjmp(LeaveGame,0);			// Exit game loop
```

Proposed repair:
```c
static int nd_starting = 0;
...
	nd_starting = 1;
	newdemo_playback_one_frame();		// this one loads new level
	if (Newdemo_state == ND_STATE_PLAYBACK)
		newdemo_playback_one_frame();
	nd_starting = 0;
...
	Function_mode = FMODE_MENU;
	if (nd_starting)
		return;
	longjmp(LeaveGame,0);
```

### C0820. A 0x0 bitmap in the pig makes drawing an object blob divide by zero

`main/object.c` draw_object_blob · crash or hang · damaged or hostile file

draw_object_blob scales the blob by the bitmap's proportions with fixmuldiv(size, bm_w or bm_h, the other one). A bitmap of 0x0 in a damaged pig gives fixmuldiv(size,0,0), a division by zero. Found while repairing the scaler; not reproduced in game.

### C0613. Texture override number from a level, demo or savegame indexes Textures[] unchecked

`main/object.c` draw_polygon_object, line 644 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b86072941](https://github.com/dxx-rebirth/dxx-rebirth/commit/b860729412886c9997264208f9f5cb8534db2ea5), [DXX-Rebirth 40c567f55](https://github.com/dxx-rebirth/dxx-rebirth/commit/40c567f559ac9a29bc4bbe888948d985674407a0)

read_object (gamesave.c:781) and nd_read_object (newdemo.c:1259) store tmap_override as a raw int, and state.c freads whole objects. draw_polygon_object only tests != -1 and then uses Textures[tmap_override] (800 entries) for every texture of the model, and draw_polygon_model pages in and draws GameBitmaps[that index]. A damaged or hostile file with tmap_override = -2 or >= 800 reads outside Textures[] and uses a garbage bitmap index, which can crash. Same root as verified vg-13 C0360 (loader side).

Ours:
```c
if (obj->rtype.pobj_info.tmap_override != -1) {
	polymodel *pm = &Polygon_models[obj->rtype.pobj_info.model_num];
	bitmap_index bm_ptrs[10];
	...
	for (i=0;i<pm->n_textures;i++)
		bm_ptrs[i] = Textures[obj->rtype.pobj_info.tmap_override];
/* gamesave.c read_object */
tmo = read_int(f);
obj->rtype.pobj_info.tmap_override	= tmo;
```

Proposed repair:
```c
/* gamesave.c read_object and newdemo.c nd_read_object */
if (tmo < -1 || tmo >= NumTextures)
	tmo = -1;
obj->rtype.pobj_info.tmap_override	= tmo;
/* state.c, after reading the objects */
if (Objects[i].rtype.pobj_info.tmap_override < -1 || Objects[i].rtype.pobj_info.tmap_override >= NumTextures)
	Objects[i].rtype.pobj_info.tmap_override = -1;
```

### C0615. Weapon object id from a demo or savegame indexes Weapon_info and a model unchecked

`main/object.c` draw_polygon_object, line 665 · crash or hang · damaged or hostile file · source: [DXX-Rebirth ae4804251](https://github.com/dxx-rebirth/dxx-rebirth/commit/ae4804251f19581c5cde290863ea361bdf9a42fc)

obj->id is a ubyte read from the demo (nd_read_object, newdemo.c:1099) or freaded with the object from a savegame, without a range check. For a polygon weapon object draw_polygon_object reads Weapon_info[obj->id] (30 entries) and, if model_num_inner (signed byte) is > -1, passes it as the model number to draw_polygon_model, which indexes Polygon_models without a check. An id of 30..255 reads past Weapon_info into other globals and a garbage model number up to 127 reads past Polygon_models and its model_data pointer. Same class as verified vg-20 C0567.

Ours:
```c
if (obj->type == OBJ_WEAPON && (Weapon_info[obj->id].model_num_inner > -1 )) {
	fix dist_to_eye = vm_vec_dist_quick(&Viewer->pos, &obj->pos);
	if (dist_to_eye < Simple_model_threshhold_scale * F1_0*2)
		draw_polygon_model(&obj->pos,&obj->orient,obj->rtype.pobj_info.anim_angles,Weapon_info[obj->id].model_num_inner,obj->rtype.pobj_info.subobj_flags,light,&engine_glow_value,alt_textures);
```

Proposed repair:
```c
if (obj->type == OBJ_WEAPON && obj->id < N_weapon_types && (Weapon_info[obj->id].model_num_inner > -1 )) {
```

### C0610. Small explosions on the dying boss make no sound

`main/object.c` create_small_fireball_on_object, line 786 · wrong sound · normal play, 1.5 data · source: [DXX-Rebirth d09569b56](https://github.com/dxx-rebirth/dxx-rebirth/commit/d09569b56c5885ae39bdbf8a5536700f9942995e)

The sound call is in the else branch of the robot test, so for robots the volume is doubled and then never used, and no sound is linked. The only robot caller is do_boss_dying_frame (ai.c:2411), which passes sound_flag 1 during the first part of the boss death; those small explosions are silent. The dead vol *= 2 shows that robots were meant to get the sound louder. Reactor (cntrlcen.c:203) and player (object.c:1695, multi.c:1644) calls are not robots and are not affected. The same else is in the original D2 code (choco main_d2); Rebirth and Redux changed it to a plain if.

Ours:
```c
if (rand() < 8192) {
	fix	vol = F1_0/2;
	if (objp->type == OBJ_ROBOT)
		vol *= 2;
	else if (sound_flag)
		digi_link_sound_to_object(SOUND_EXPLODING_WALL, objp-Objects, 0, vol);
}
```

Proposed repair:
```c
if (objp->type == OBJ_ROBOT)
	vol *= 2;
if (sound_flag)
	digi_link_sound_to_object(SOUND_EXPLODING_WALL, objp-Objects, 0, vol);
```

### C0618. Object table near full: fewer debris, fireballs and shots freed than needed

`main/object.c` free_object_slots, line 1334 · minor · normal play, 1.5 data · source: [DXX-Rebirth 722164b32](https://github.com/dxx-rebirth/dxx-rebirth/commit/722164b3229880eb85ddd9db835fcf1835a72344)

free_object_slots runs every frame while Highest_object_index > 330. Each of the four passes decrements num_to_free inside a loop bounded by i < num_to_free, and also scans only the first num_to_free entries of obj_list instead of all olind entries. Example: num_to_free 4, obj_list = debris, debris, weapon, debris: after two debris num_to_free is 2 and the loop stops at i == 2, the third debris is skipped, and the later passes look only at the first two entries (already marked). Fewer slots are freed, so obj_create keeps failing (missing shots, explosions, debris) for more frames in very busy scenes; the next frames free more, so it recovers.

Ours:
```c
for (i=0; i<num_to_free; i++)
	if (Objects[obj_list[i]].type == OBJ_DEBRIS) {
		num_to_free--;
		mprintf((0, "Freeing   DEBRIS object %3i\n", obj_list[i]));
		Objects[obj_list[i]].flags |= OF_SHOULD_BE_DEAD;
	}
```

Proposed repair:
```c
/* in all four passes */
for (i=0; i<olind && num_to_free>0; i++)
	if (Objects[obj_list[i]].type == OBJ_DEBRIS) {
```

### C0633. Level texture number above 799 read past Textures[] already while paging

`main/paging.c` paging_touch_side, line 325 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

load_mine_data_compiled stores tmap_num as temp_ushort & 0x7fff (gamemine.c:376), so a level can hold 0..32767, and tmap_num2 likewise. paging_touch_side, run for every segment at level start, uses Textures[tmap1] and texmerge_get_cached_bitmap(tmap1, tmap2) without a range check, so a damaged or hostile level reads far past Textures[800] before the first frame. WallAnims frames and vclip frame counts come from the pig and are valid with stock data. The repair belongs in the loader, as in verified vg-11 C0320/C0323.

Ours:
```c
tmap1 = segp->sides[sidenum].tmap_num;
paging_touch_wall_effects(tmap1);
tmap2 = segp->sides[sidenum].tmap_num2;
if (tmap2 != 0)	{
	texmerge_get_cached_bitmap( tmap1, tmap2 );
	paging_touch_wall_effects( tmap2 & 0x3FFF );
} else	{
	PIGGY_PAGE_IN( Textures[tmap1] );
}
```

Proposed repair:
```c
/* gamemine.c load_mine_data_compiled, after reading tmap_num / tmap_num2 */
if (Segments[segnum].sides[sidenum].tmap_num >= NumTextures)
	Segments[segnum].sides[sidenum].tmap_num = 0;
if ((Segments[segnum].sides[sidenum].tmap_num2 & 0x3fff) >= NumTextures)
	Segments[segnum].sides[sidenum].tmap_num2 = 0;
```

### C0654. Missing DESCENT.PIG is not reported; the game runs on empty tables and crashes later

`main/piggy.c` piggy_init, line 616 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 6d8cc7ff3](https://github.com/dxx-rebirth/dxx-rebirth/commit/6d8cc7ff302c4a1e570acc18d1318ba46f37b69e)

When cfopen fails piggy_init returns 0 and bm_init ignores the result. bm_read_all never runs, so Textures, TmapInfo, Vclip, Robot_info and Polygon_models stay zero, BitmapBits and Piggy_bitmap_cache_data stay NULL and Num_bitmap_files is 1, so piggy_bitmap_page_in returns early for every bitmap. The game goes on with NULL bitmap data and model pointers instead of stopping with a message. Where exactly it then crashes was not traced. Same with a wrong -piggy file name.

Ours:
```c
Piggy_fp = cfopen( filename, "rb" );
if (Piggy_fp==NULL) return 0;
```

Proposed repair:
```c
Piggy_fp = cfopen( filename, "rb" );
if (Piggy_fp==NULL)
	Error( "Cannot open %s\n", filename );
```

### C0653. Bitmap and sound counts from DESCENT.PIG overflow the bitmap and sound tables

`main/piggy.c` piggy_init, line 630 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 24b9411b4](https://github.com/dxx-rebirth/dxx-rebirth/commit/24b9411b4595edb139fe85fe464ab0067d08fe9b), [DXX-Rebirth a398091b6](https://github.com/dxx-rebirth/dxx-rebirth/commit/a398091b61cae729b3269cb0a3bf81ef833fa713)

N_bitmaps and N_sounds are read from the pig and used as loop bounds; the only limits are Asserts in piggy_register_bitmap/sound, compiled out under NDEBUG. N_bitmaps >= MAX_BITMAP_FILES (1800) writes past GameBitmapFlags, GameBitmapOffset, GameBitmaps and AllBitmaps; N_sounds > MAX_SOUND_FILES (250) past SoundOffset, GameSounds and AllSounds. A negative or huge sndh.length also corrupts sbytes and the SoundBits allocation. Guess, not traced: a shareware pig, whose first int is not Pigdata_start, would make the code seek to a wrong offset and read garbage counts (bm_read_all would read garbage tables before that).

Ours:
```c
cfread( &N_bitmaps, sizeof(int), 1, Piggy_fp );
...
cfread( &N_sounds, sizeof(int), 1, Piggy_fp );
...
for (i=0; i<N_bitmaps; i++ )	{
...
	GameBitmapFlags[i+1] = 0;
...
for (i=0; i<N_sounds; i++ )	{
```

Proposed repair:
```c
cfread( &N_sounds, sizeof(int), 1, Piggy_fp );
if ( N_bitmaps < 0 || N_bitmaps >= MAX_BITMAP_FILES ||
     N_sounds < 0 || N_sounds > MAX_SOUND_FILES )
	Error( "Invalid %s: %d bitmaps, %d sounds\n", filename, N_bitmaps, N_sounds );
```

### C0658. AltSounds values 250 to 254 read past Sounds[] with -lowmem

`main/piggy.c` piggy_is_needed, line 724 · minor · damaged or hostile file · source: [DXX-Rebirth 514c63efa](https://github.com/dxx-rebirth/dxx-rebirth/commit/514c63efadd589a542723c04a35db6fb9259a61d)

AltSounds[] comes from bitmaps.bin in the pig. The test < 255 lets 250..254 through, but Sounds has MAX_SOUNDS (250) entries, so Sounds[AltSounds[i]] reads up to 5 bytes past it (the next global). Only when digi_lomem is set (-lowmem); the result only decides whether a sound is loaded.

Ours:
```c
if ( !digi_lomem ) return 1;

for (i=0; i<MAX_SOUNDS; i++ )	{
	if ( (AltSounds[i] < 255) && (Sounds[AltSounds[i]] == soundnum) )
		return 1;
}
```

Proposed repair:
```c
if ( (AltSounds[i] < MAX_SOUNDS) && (Sounds[AltSounds[i]] == soundnum) )
```

### C0652. With -lowmem a bad GameBitmapXlat entry in the pig writes outside GameBitmaps

`main/piggy.c` piggy_bitmap_page_in, line 781 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 472907e73](https://github.com/dxx-rebirth/dxx-rebirth/commit/472907e73f85846bdd17bbbe3fed1ef384b2f9ce)

GameBitmapXlat[MAX_BITMAP_FILES] is read raw from the pig (piggy_init line 621) and with -lowmem replaces the bitmap index without a range check. A value >= MAX_BITMAP_FILES (up to 65535) makes bmp point past GameBitmaps[1800]; bm_data and bm_flags are then written there, and GameBitmapOffset/GameBitmapFlags are read past their arrays. Only with -lowmem; the stock table is valid. The raw ushort read is also a big-endian point for the m68k port.

Ours:
```c
org_i = i;
if ( piggy_low_memory )
	i = GameBitmapXlat[i];		// Xlat for low-memory settings!
bmp = &GameBitmaps[i];
```

Proposed repair:
```c
if ( piggy_low_memory ) {
	i = GameBitmapXlat[i];
	if ( i < 1 || i >= Num_bitmap_files )
		i = org_i;
}
```

### C0650. Bad RLE size in DESCENT.PIG hangs the loader or overruns the bitmap cache

`main/piggy.c` piggy_bitmap_page_in, line 799 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

zsize is read from the pig without a check. If Piggy_bitmap_cache_next+zsize >= Piggy_bitmap_cache_size even with an empty cache (zsize >= 2 MB), page_out_all resets the cache and goto ReDoIt reads the same zsize again: endless loop. If zsize < 4, zsize-4 becomes a huge size_t; cfread's bound test raw_position+elsize*nelem wraps and passes, so fread copies the rest of the file (descent.pig is 4.9 MB) into the 2 MB cache, and Piggy_bitmap_cache_next is moved backwards.

Ours:
```c
cfread( &zsize, 1, sizeof(int), Piggy_fp );
...
if ( Piggy_bitmap_cache_next+zsize >= Piggy_bitmap_cache_size )	{
	piggy_bitmap_page_out_all();
	goto ReDoIt;
}
memcpy( &Piggy_bitmap_cache_data[Piggy_bitmap_cache_next], &zsize, sizeof(int) );
Piggy_bitmap_cache_next += sizeof(int);
cfread( &Piggy_bitmap_cache_data[Piggy_bitmap_cache_next], 1, zsize-4, Piggy_fp );
```

Proposed repair:
```c
cfread( &zsize, 1, sizeof(int), Piggy_fp );
if ( zsize < 4 || zsize >= Piggy_bitmap_cache_size )
	Error( "Bad bitmap size %d in pig file\n", zsize );
```

### C0660. Highest-level count in a pilot file overflows highest_levels[]

`main/playsave.c` read_player_file, line 428 · memory or data corruption · damaged or hostile file · source: DXX-Rebirth, current code

For saved_game_version > 5 the int n_highest_levels from the .plr file is used as the fread count into the global highest_levels[MAX_MISSIONS] (100 entries of 10 bytes). A value above 100 lets fread write the rest of the file (taunt macros, kconfig and whatever a hostile file appends) past the array; a negative value becomes a huge size_t and reads everything that is left. Afterwards find_hli_entry and write_player_file loop to the bad count as well (the i==MAX_MISSIONS guard is skipped).

Ours:
```c
n_highest_levels = info.n_highest_levels;

if (fread(highest_levels,sizeof(hli),n_highest_levels,file) != n_highest_levels) {
```

Proposed repair:
```c
n_highest_levels = info.n_highest_levels;
if (n_highest_levels < 0 || n_highest_levels > MAX_MISSIONS) {
	nm_messagebox(TXT_ERROR, 1, TXT_OK, "Invalid player file");
	fclose(file);
	return -1;
}
```

### C0663. Level object with a negative or too large model number crashes the renderer

`main/polyobj.c` draw_polygon_model, line 539 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 4b44e08b6](https://github.com/dxx-rebirth/dxx-rebirth/commit/4b44e08b6c9cd2f881458060e4115219f0dd7d02)

For objects that are not robots, model_num is read from the level file (gamesave.c read_int) and verify_object only remaps it when Save_pof_names[model_num] matches a known model name; Save_pof_names itself is indexed with the raw value first. A value of -1 or >= N_polygon_models stays, and draw_polygon_model indexes Polygon_models with it; the Assert is compiled out. Rebirth met -1 with third-party missions on shareware data, whose loader marks missing models -1; our build loads only 1.5 data, so here it needs a broken level file.

Ours:
```c
Assert(model_num < N_polygon_models);

po=&Polygon_models[model_num];
```

Proposed repair:
```c
if (model_num < 0 || model_num >= N_polygon_models)
	return;

po=&Polygon_models[model_num];
```

### C0674. Powerup with a bad vclip from the level file hangs the game or reads past its frames

`main/powerup.c` do_powerup_frame, line 196 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 0edf08cfb](https://github.com/dxx-rebirth/dxx-rebirth/commit/0edf08cfbc7b8d81c9d0730c5cdbba23fc44a719)

vclip_num, frametime and framenum of a powerup are read from the level file (gamesave.c 795-797) and verify_object does not reset them. If the vclip's frame_time is 0 (an unused Vclip[] entry is all zero) the while loop adds 0 forever: the game hangs. vclip_num >= VCLIP_MAXNUM indexes past Vclip[], and a framenum >= num_frames with a positive frametime is not corrected before draw_powerup uses frames[framenum] (frames has VCLIP_MAX_FRAMES entries, framenum is up to 255). Stock levels use valid vclips.

Ours:
```c
vci->frametime -= FrameTime;

while (vci->frametime < 0 ) {

	vci->frametime += vc->frame_time;

	vci->framenum++;
	if (vci->framenum >= vc->num_frames)
		vci->framenum=0;
}
```

Proposed repair:
```c
if (vc->frame_time > 0) {
	vci->frametime -= FrameTime;
	while (vci->frametime < 0 ) {
		... as before ...
	}
}
if (vci->framenum >= vc->num_frames)
	vci->framenum=0;
/* and in verify_object for OBJ_POWERUP: vclip_num = Powerup_info[obj->id].vclip_num */
```

### C0683. Level side with texture number past the table draws with out of range Textures index

`main/render.c` render_face, line 472 · crash or hang · third-party levels or missions · source: [DXX-Rebirth d085175cb](https://github.com/dxx-rebirth/dxx-rebirth/commit/d085175cbd2e3a5248d9654bb6af2f0a3e08855a), [DXX-Rebirth d767f7cd5](https://github.com/dxx-rebirth/dxx-rebirth/commit/d767f7cd5ee99c5a4ce50c995045f0b7e422983a), [DXX-Rebirth b86072941](https://github.com/dxx-rebirth/dxx-rebirth/commit/b860729412886c9997264208f9f5cb8534db2ea5)

load_mine_data_compiled stores tmap_num as temp_ushort & 0x7fff (0..32767) and tmap_num2 raw, with no check against NumTextures. render_face notices tmap1 >= NumTextures, resets the side's stored tmap_num to 0, but keeps drawing with the local tmap1: Textures[tmap1] (MAX_TEXTURES 800 entries) is read up to 64 KB past its end, the garbage bitmap_index goes to GameBitmaps[] and PIGGY_PAGE_IN, and texmerge_get_cached_bitmap does the same. tmap2 (Textures[tmap_top&0x3FFF]) is never checked. Trigger: a level whose side texture number is >= NumTextures (>= 800 for an actual overrun), e.g. made for other data. Severity is a guess: depends on what lies after Textures and on piggy paging in a garbage index. Only the first frame is affected for tmap1; a bad tmap2 stays.

Ours:
```c
if (tmap1 >= NumTextures) {
	mprintf((0,"Invalid tmap number %d, NumTextures=%d, changing to 0\n",tmap1,NumTextures));
	Int3();
	Segments[segnum].sides[sidenum].tmap_num = 0;
}

// New code for overlapping textures...
if (tmap2 != 0)
	bm = texmerge_get_cached_bitmap( tmap1, tmap2 );
else	{
	bm = &GameBitmaps[Textures[tmap1].index];
```

Proposed repair:
```c
if (tmap1 >= NumTextures) {
	mprintf((0,"Invalid tmap number %d, NumTextures=%d, changing to 0\n",tmap1,NumTextures));
	Int3();
	Segments[segnum].sides[sidenum].tmap_num = tmap1 = 0;
}
if ((tmap2&0x3fff) >= NumTextures)
	Segments[segnum].sides[sidenum].tmap_num2 = tmap2 = 0;
(better: validate both at level load in gamemine.c)
```

### C0688. After 32767 rendered frames the vertex rotation cache never hits again

`main/render.c` rotate_list, line 726 · minor · long session · source: [DXX-Rebirth c102a507d](https://github.com/dxx-rebirth/dxx-rebirth/commit/c102a507df0358b0f28b9e101161663ff9f134ab)

RL_framecount is an int, incremented once per render_start_frame (game frame and automap frame), and is only reset when it wraps to 0 after 2^32 frames. Rotated_last[] is short, so from RL_framecount 32768 on the stored truncated value can never equal it and every rotate_list call rotates all 8 vertices again; render_mine calls it several times per segment per frame. Results stay the same, only the work grows, for the rest of the session (about 18 minutes at 30 fps, counted across levels and menus with the automap). Matters for the slow m68k target.

Ours:
```c
int RL_framecount=-1;
short Rotated_last[MAX_VERTICES];
...
	RL_framecount++;

	if (RL_framecount==0) {		//wrap!
...
		if (Rotated_last[pnum] != RL_framecount) {
```

Proposed repair:
```c
	RL_framecount++;

	if (RL_framecount<=0 || RL_framecount>0x7fff) {		//wrap!
		memset(Rotated_last,0,sizeof(Rotated_last));
		RL_framecount=1;
	}
```

### C0690. Gun position walk trusts submodel numbers from the pig: overrun or endless loop

`main/robot.c` calc_gun_point, line 196 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 0faa33d3d](https://github.com/dxx-rebirth/dxx-rebirth/commit/0faa33d3df9a5abe31260ea7936abfe3b56c7d9d)

mn starts as Robot_info[].gun_submodels[gun] and follows Polygon_models[].submodel_parents[], both read raw from descent.pig without range checks. A value >= MAX_SUBMODELS (10) indexes anim_angles[] and submodel_offsets[] out of bounds, and a parent chain that never reaches 0 loops forever. robot_set_angles (line 287) walks the same chain. Stock 1.5 data is consistent; only a damaged or hostile descent.pig triggers it. Their fix is in bm_read_player_ship, which we do not have; the same pattern is ours.

Ours:
```c
	mn = r->gun_submodels[gun_num];

	//instance up the tree for this gun
	while (mn != 0) {
		vms_vector tpnt;

		vm_angles_2_matrix(&m,&obj->rtype.pobj_info.anim_angles[mn]);
...
		vm_vec_add(&pnt,&tpnt,&pm->submodel_offsets[mn]);

		mn = pm->submodel_parents[mn];
	}
```

Proposed repair:
```c
	int depth=0;
	...
	while (mn != 0 && mn < MAX_SUBMODELS && depth++ < MAX_SUBMODELS) {
(or validate gun_submodels and submodel_parents once after bm_read_all)
```

### C0692. High score file without string terminators is printed past the end of Scores

`main/scores.c` scores_read, line 354 · minor · damaged or hostile file · source: [DXX-Rebirth 1624e0a12](https://github.com/dxx-rebirth/dxx-rebirth/commit/1624e0a12e13ed3267c3709e4e129da8908ba324)

scores_read accepts DESCENT.HI after the size (294) and 'DHS'/version check and never terminates cool_saying[50] or the names[9]. scores_view prints them with gr_printf("%c%s%c  - %s") into a 1000 byte stack buffer and scores_draw_item prints each name with %s. A file with no zero byte reads through the whole Scores struct and on into the statics after it; garbage text on screen, and a stack overflow in gr_printf only if more than about 230 non-zero bytes follow Scores (both %s run to the same end) in memory (not settled). The diff_level part of the claim is wrong: diff_level is a signed byte, so MENU_DIFFICULTY_TEXT reads Text_string[184..439], always inside the 621 entries; a bad value only shows a wrong text.

Ours:
```c
	fread( &Scores, sizeof(all_scores),1, fp );
	fclose(fp);
...
	gr_printf( 0x8000, 31, "%c%s%c  - %s", 34, Scores.cool_saying, 34, Scores.stats[0].name );
```

Proposed repair:
```c
	fread( &Scores, sizeof(all_scores),1, fp );
	fclose(fp);
	Scores.cool_saying[COOL_MESSAGE_LEN-1] = 0;
	for (i=0; i<MAX_HIGH_SCORES; i++)
		Scores.stats[i].name[CALLSIGN_LEN] = 0;
```

### C0695. descent.sng with more than 27 entries writes past Songs[]

`main/songs.c` songs_init, line 75 · memory or data corruption · third-party levels or missions · source: [Chocolate Descent 91a5d2f57](https://github.com/InsanityBringer/ChocolateDescent/commit/91a5d2f571528e23b649799642c68a778a4c492d), [DXX-Rebirth 8ca0637f9](https://github.com/dxx-rebirth/dxx-rebirth/commit/8ca0637f99290e45e5f679035461614ee6142939), [DXX-Rebirth f0edc5447](https://github.com/dxx-rebirth/dxx-rebirth/commit/f0edc54479049bbf5d9b916b3731c7752ab74d7c), [DXX-Rebirth c355e207f](https://github.com/dxx-rebirth/dxx-rebirth/commit/c355e207fe3c3c633516c5dc5f30ac27f6914e7f), [DXX-Rebirth 74531d1f7](https://github.com/dxx-rebirth/dxx-rebirth/commit/74531d1f750d0bd7d982091fc21286f239e35618)

Every non-empty line of descent.sng is stored in Songs[MAX_SONGS=27] (48 bytes each); the only bound is Assert, an empty function. The stock 1.5 file has exactly 27 lines plus a lone 0x1A without newline, which cfgets drops at end of file, so it fills the table exactly. A replacement descent.sng in the game directory (cfopen tries the plain file before the hog) with a 28th line, a line over 79 characters (cfgets splits it into two entries), or a 0x1A followed by a newline writes 48 bytes per extra entry into the statics after Songs. songs_play_level_song stays inside the table because n_level_songs is capped at 22.

Ours:
```c
	while (cfgets(inputline, 80, fp )) {
		char *p = strchr(inputline,'\n');
		if (p) *p = '\0';
		if ( strlen( inputline ) )	{
			Assert( i < MAX_SONGS );
			sscanf( inputline, "%15s %15s %15s", Songs[i].filename, Songs[i].melodic_bank_file, Songs[i].drum_bank_file );
			i++;
		}
	}
```

Proposed repair:
```c
	while (i < MAX_SONGS && cfgets(inputline, 80, fp )) {
```

### C0707. Savegame description without terminator overruns the stack when that slot is saved over

`main/state.c` state_get_save_file, line 358 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 635ae0b59](https://github.com/dxx-rebirth/dxx-rebirth/commit/635ae0b5952e56c0f5671099271237d17d45adaf)

desc[i] is an uninitialised char[36] on the stack and fread copies exactly 20 bytes from the file without adding a NUL. If those 20 bytes contain no 0, the string runs into the 16 uninitialised bytes and on into desc[i+1] (or past the array for slot 9). newmenu_do3 then does strcpy(item[i].saved_text, item[i].text) into a 51 byte buffer, and choosing the slot copies it with strcpy(dsc, desc[choice]) into the 21 byte desc of state_save_all: stack overflow. Enter on an INPUT_MENU item only strips trailing blanks, it does not cut the text to text_len. state_get_restore_file reads the same way and draws the unterminated text. Our own saves always hold a NUL (input limited to 19 chars); state_save_old_game copies the old pilot-file name with strncpy(desc, sg_name, 20) from a 26 byte name, so a converted old save with a 20-25 char name would also lack it (guess: depends on how long old versions let the name be).

Ours:
```c
char desc[NUM_SAVES][DESC_LENGTH+16];
...
fread( desc[i], sizeof(char)*DESC_LENGTH, 1, fp );
...
strcpy( dsc, desc[choice] );
```

Proposed repair:
```c
fread( desc[i], sizeof(char)*DESC_LENGTH, 1, fp );
desc[i][DESC_LENGTH-1] = 0;
(the same line after the fread in state_get_restore_file;
 in state_save_old_game: desc[DESC_LENGTH-1] = 0; after the strncpy)
```

### C0120. Loading a game saved with the lunacy cheat on turns the difficulty into Insane

`main/state.c` state_save_all_sub, line 679 · wrong game behaviour · normal play, 1.5 data

do_lunacy_on sets Difficulty_level = NDL-1 and keeps the real value in Diff_save; state_save_all_sub writes Difficulty_level, so a save made with lunacy stores Insane. state_restore_all reads that value and, if the Lunacy flag is set, calls do_lunacy_on, which takes Diff_save = NDL-1. Loaded from the main menu, game() then calls do_lunacy_on/do_lunacy_off and the game continues without lunacy on Insane; loaded in game, switching lunacy off later also leaves Insane. Restoring in game while lunacy is on never switches it off, so a later do_lunacy_off puts back the difficulty of the game played before the restore. Needs the lunacy cheat.

Ours:
```c
// Save the difficulty level
	fwrite( &Difficulty_level, sizeof(int), 1, fp );
...
// Restore the difficulty level
	fread( &Difficulty_level, sizeof(int), 1, fp );
...
		if ( tmp_Lunacy )
			do_lunacy_on();
```

Proposed repair:
```c
extern int Diff_save;
...
// Save the difficulty level
	{
		int diff = Lunacy ? Diff_save : Difficulty_level;
		fwrite( &diff, sizeof(int), 1, fp );
	}
...
// Restore the difficulty level
	do_lunacy_off();
	fread( &Difficulty_level, sizeof(int), 1, fp );
```

### C0722. Mission name from a savegame read without terminator

`main/state.c` state_restore_all_sub, line 860 · minor · damaged or hostile file · source: [DXX-Rebirth 1a2cfa35b](https://github.com/dxx-rebirth/dxx-rebirth/commit/1a2cfa35baeb71b3d6f6f140516a221cec51f74f)

mission is an uninitialised char[16] and fread copies 9 bytes. Our own saves write Mission_list[].filename, a char[9] that holds its NUL, so stock files are fine. If byte 8 of a damaged file is not 0, stricmp in load_mission_by_name and the '%s' of the error message box read on into the uninitialised bytes 9..15 and beyond. The comparison then fails, so the effect is a garbled error message.

Ours:
```c
char mission[16];
...
fread( mission, sizeof(char)*9, 1, fp );

if (!load_mission_by_name( mission ))	{
```

Proposed repair:
```c
fread( mission, sizeof(char)*9, 1, fp );
mission[8] = 0;
```

### C0712. Level number from a savegame indexes the level name tables out of bounds

`main/state.c` state_restore_all_sub, line 869 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 7df6125eb](https://github.com/dxx-rebirth/dxx-rebirth/commit/7df6125ebe56e09946297b13fa07d464f509e32c)

current_level and next_level are read from the file and passed to StartNewLevelSub (and next_level to do_briefing_screens). LoadLevel only Asserts level_num <= Last_level && level_num >= Last_secret_level && level_num != 0, which NDEBUG removes, then takes Level_names[level_num-1] or Secret_level_names[-level_num-1]. 0, a value above Last_level or below Last_secret_level reads a name outside the loaded mission (or outside the arrays), and load_level is called with it. A savegame of a mission whose .msn later lost levels hits the same path with a stale name.

Ours:
```c
fread( &current_level, sizeof(int), 1, fp );
fread( &next_level, sizeof(int), 1, fp );
...
StartNewLevelSub(current_level, 0);
```

Proposed repair:
```c
fread( &current_level, sizeof(int), 1, fp );
fread( &next_level, sizeof(int), 1, fp );
if ( current_level == 0 || current_level > Last_level || current_level < Last_secret_level ||
     next_level == 0 || next_level > Last_level || next_level < Last_secret_level ) {
	nm_messagebox( NULL, 1, "Ok", "Error!\nBad level number in saved game" );
	fclose(fp);
	return 0;
}
```

### C0715. Difficulty and selected weapons from a savegame index tables out of bounds

`main/state.c` state_restore_all_sub, line 918 · wrong game behaviour · damaged or hostile file · source: [DXX-Rebirth 6ab28cb8c](https://github.com/dxx-rebirth/dxx-rebirth/commit/6ab28cb8cb5132dbecb95b461c26c3274679dffa)

Difficulty_level is read raw and later indexes the NDL=5 sized per-difficulty robot arrays (Robot_info[].firing_wait[Difficulty_level], rapidfire_count) and other tables; a value outside 0..4 reads neighbouring data. Primary_weapon and Secondary_weapon bytes go to select_weapon() unchecked and index the weapon tables there. Only a damaged or hand-made savegame triggers it. playsave.c reads saved_games[].difficulty_level of old pilot files the same way (not checked here).

Ours:
```c
fread( &Primary_weapon, sizeof(byte), 1, fp );
fread( &Secondary_weapon, sizeof(byte), 1, fp );

select_weapon(Primary_weapon, 0, 0, 0);
select_weapon(Secondary_weapon, 1, 0, 0);
...
fread( &Difficulty_level, sizeof(int), 1, fp );
```

Proposed repair:
```c
if ( Primary_weapon < 0 || Primary_weapon >= MAX_PRIMARY_WEAPONS ) Primary_weapon = 0;
if ( Secondary_weapon < 0 || Secondary_weapon >= MAX_SECONDARY_WEAPONS ) Secondary_weapon = 0;
...
if ( Difficulty_level < 0 || Difficulty_level >= NDL ) Difficulty_level = 1;
```

### C0710. Object count from a savegame is not checked, overflows Objects[350]

`main/state.c` state_restore_all_sub, line 936 · crash or hang · damaged or hostile file · source: [Chocolate Descent 29f95cedd](https://github.com/InsanityBringer/ChocolateDescent/commit/29f95ceddc1c61d9f8828e75d703cdcb3e8afea8)

i is read from the file and fread copies sizeof(object)*i bytes into Objects[MAX_OBJECTS=350] without a bound; i > 350 overwrites the globals after Objects with file data. In the Saturn path the loop writes Objects[i] up to the same count. The following loop then walks Highest_object_index = i-1 entries. i <= 0 leaves no player object (Players[].objnum then points to an OBJ_NONE slot). Only a damaged or hand-made savegame triggers it.

Ours:
```c
fread( &i, sizeof(int), 1, fp );
Highest_object_index = i-1;
if ( !BogusSaturnShit )	
	fread( Objects, sizeof(object)*i, 1, fp );
```

Proposed repair:
```c
fread( &i, sizeof(int), 1, fp );
if ( i < 1 || i > MAX_OBJECTS )	{
	fclose(fp);
	Error( "Bad object count in saved game" );
}
Highest_object_index = i-1;
```

### C0708. Damaged savegame object fields index AI, model and vclip tables out of bounds

`main/state.c` state_restore_all_sub, line 938 · crash or hang · damaged or hostile file · source: [DXX-Rebirth b4ffb8147](https://github.com/dxx-rebirth/dxx-rebirth/commit/b4ffb8147f1168f63e5b342392ad6a40b0d3477d)

The object array is read raw with fread and only segnum is looked at (as the Saturn heuristic). type, render_type, model_num, vclip_num, the ai_info states and the other indices are used later without checks. Example: CURRENT_STATE or GOAL_STATE above AI_MAX_STATE makes ai.c read Ai_transition_table[awareness-1][CURRENT_STATE][GOAL_STATE] outside the table and store the result as the new goal state; a model_num above the model count makes the renderer and fireball.c read Polygon_models[] out of bounds. Only a damaged or hand-made savegame triggers it.

Ours:
```c
if ( !BogusSaturnShit )	
	fread( Objects, sizeof(object)*i, 1, fp );
...
new_goal_state = Ai_transition_table[ailp->player_awareness_type-1][aip->CURRENT_STATE][aip->GOAL_STATE];
```

Proposed repair:
```c
after the object loop, for each object != OBJ_NONE:
 if (obj->render_type==RT_POLYOBJ && obj->rtype.pobj_info.model_num >= N_polygon_models) obj->flags |= OF_SHOULD_BE_DEAD;
 if (obj->control_type==CT_AI && (obj->ctype.ai_info.CURRENT_STATE >= AI_MAX_STATE || obj->ctype.ai_info.GOAL_STATE >= AI_MAX_STATE))
  obj->ctype.ai_info.CURRENT_STATE = obj->ctype.ai_info.GOAL_STATE = AIS_REST;
(same pattern for vclip_num, type)
```

### C0719. Savegame object segments, wall count and wall records are used unchecked

`main/state.c` state_restore_all_sub, line 986 · crash or hang · damaged or hostile file · source: [Chocolate Descent 29f95cedd](https://github.com/InsanityBringer/ChocolateDescent/commit/29f95ceddc1c61d9f8828e75d703cdcb3e8afea8)

The only validation of the object segnums, Num_walls and the wall records is the Saturn heuristic; once BogusSaturnShit is set it is skipped. Then obj_link(i,segnum) runs with any segnum (writes Segments[segnum].objects out of bounds) and fread copies sizeof(wall)*Num_walls bytes into Walls[MAX_WALLS=175] for any count. A damaged file that trips the heuristic once (one bad segnum) reaches both. (The reread in the Destination Saturn layout that this finding first described is gone from the tree; the three checks are now plain rejections.)

Ours:
```c
if (!BogusSaturnShit )	{
	if ( (Num_walls<0) || (Num_walls>MAX_WALLS) ) {
		BogusSaturnShit = 1;
...
fread( Walls, sizeof(wall)*Num_walls, 1, fp );
```

Proposed repair:
```c
if ( (Num_walls<0) || (Num_walls>MAX_WALLS) ) {
	if ( !BogusSaturnShit ) { BogusSaturnShit = 1; fseek( fp, ObjectStartLocation, SEEK_SET ); goto RetryObjectLoading; }
	Error( "Bad wall count in saved game" );
}
(and for objects: if ( segnum<0 || segnum>Highest_segment_index ) in the Saturn pass -> obj->type = OBJ_NONE; continue)
```

### C0711. Door and trigger counts from a savegame overflow ActiveDoors and Triggers

`main/state.c` state_restore_all_sub, line 1002 · crash or hang · damaged or hostile file · source: [Chocolate Descent 29f95cedd](https://github.com/InsanityBringer/ChocolateDescent/commit/29f95ceddc1c61d9f8828e75d703cdcb3e8afea8)

Num_open_doors and Num_triggers are taken from the file and used as fread lengths into ActiveDoors[MAX_DOORS] and Triggers[MAX_TRIGGERS=100] with no check; a larger value overwrites the following globals, and the bad counts stay in use for the rest of the level (wall_frame_process, triggers_frame_process loop over them). A negative count gives a huge size_t length to fread. Only a damaged or hand-made savegame triggers it.

Ours:
```c
fread( &i, sizeof(int), 1, fp );
Num_open_doors = i;
fread( ActiveDoors, sizeof(active_door)*Num_open_doors, 1, fp );
...
fread( &Num_triggers, sizeof(int), 1, fp );
fread( Triggers, sizeof(trigger)*Num_triggers, 1, fp );
```

Proposed repair:
```c
if ( i < 0 || i > MAX_DOORS ) Error( "Bad door count in saved game" );
...
if ( Num_triggers < 0 || Num_triggers > MAX_TRIGGERS ) Error( "Bad trigger count in saved game" );
```

### C0718. Matcen and fuel centre counts from a savegame overflow their arrays

`main/state.c` state_restore_all_sub, line 1021 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 5c14cf870](https://github.com/dxx-rebirth/dxx-rebirth/commit/5c14cf870f4625d9eb588da170fe4fbbe73fbc85)

Num_robot_centers and Num_fuelcenters are read from the file and used as fread lengths into RobotCenters[MAX_ROBOT_CENTERS=20] and Station[MAX_NUM_FUELCENS=50] without a bound; larger values overwrite the following globals and stay as loop limits in fuelcen_update_all and the matcen code. Only a damaged or hand-made savegame triggers it.

Ours:
```c
fread( &Num_robot_centers, sizeof(int), 1, fp );
fread( RobotCenters, sizeof(matcen_info)*Num_robot_centers, 1, fp );
...
fread( &Num_fuelcenters, sizeof(int), 1, fp );
fread( Station, sizeof(FuelCenter)*Num_fuelcenters, 1, fp );
```

Proposed repair:
```c
if ( Num_robot_centers < 0 || Num_robot_centers > MAX_ROBOT_CENTERS ) Error( "Bad matcen count in saved game" );
...
if ( Num_fuelcenters < 0 || Num_fuelcenters > MAX_NUM_FUELCENS ) Error( "Bad fuel centre count in saved game" );
```

### C0713. Restoring a game keeps Lunacy on, later sets the old game's difficulty

`main/state.c` state_restore_all_sub, line 1057 · wrong game behaviour · normal play, 1.5 data · source: [DXX-Rebirth f4dfae832](https://github.com/dxx-rebirth/dxx-rebirth/commit/f4dfae832f731e46862962d5fbdbb7609f773ee7)

The restore overwrites Cheats_enabled and Game_turbo_mode, and for version 7 saves also Laser_rapid_fire, Ugly_robot_cheat, Ugly_robot_texture and Physics_cheat_flag, but Lunacy is only switched on, never off, and game_disable_cheats() is not called. With Lunacy active, Alt-F3 restore of a save made without it leaves Lunacy=1 with the old Diff_save; the next save stores Lunacy=1, and switching Lunacy off with the cheat sets Difficulty_level to the previous game's level. Version 6 saves (STATE_COMPATIBLE_VERSION) keep all the in-session cheat flags. Reverse effect seen in the code: after a restore from the main menu, game() runs do_lunacy_on(); do_lunacy_off(); and drops a Lunacy that the save switched on.

Ours:
```c
fread( &Cheats_enabled, sizeof(int), 1, fp );
fread( &Game_turbo_mode, sizeof(int), 1, fp );
...
fread( &tmp_Lunacy, sizeof(int), 1, fp );
if ( tmp_Lunacy )
	do_lunacy_on();
```

Proposed repair:
```c
// before the 'Restore the difficulty level' fread:
game_disable_cheats();
(declare extern void game_disable_cheats(); as gameseq.c does)
```

### C0732. Trigger links with bad segment or side numbers index out of bounds

`main/switch.c` do_link, line 204 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth fbe3bbd0f](https://github.com/dxx-rebirth/dxx-rebirth/commit/fbe3bbd0fa79a520d33c8ba2ec68cc3ca30286b2), [DXX-Rebirth e25b476de](https://github.com/dxx-rebirth/dxx-rebirth/commit/e25b476de7f1e95156889d8555fb927a13c4e5fc)

load_game_data copies num_links, seg[] and side[] from the level file without checks. do_link, do_il_on and do_il_off pass &Segments[seg[i]] and side[i] on; wall_toggle only Asserts the range (removed by NDEBUG) and reads seg->sides[side].wall_num, then opens or destroys that wall, which writes Walls[] and ActiveDoors[] for a wall number read from outside the segment array. num_links above MAX_WALLS_PER_LINK (10) reads past seg[] into side[] and the next trigger. do_matcen passes the same seg[i] to trigger_matcen (Segments[segnum]).

Ours:
```c
for (i=0;i<Triggers[trigger_num].num_links;i++) {
	wall_toggle(&Segments[Triggers[trigger_num].seg[i]], Triggers[trigger_num].side[i]);
```

Proposed repair:
```c
in load_game_data after reading a trigger:
if (Triggers[i].num_links < 0 || Triggers[i].num_links > MAX_WALLS_PER_LINK)
	Triggers[i].num_links = 0;
for (j=0; j<Triggers[i].num_links; j++)
	if (Triggers[i].seg[j] < 0 || Triggers[i].seg[j] > Highest_segment_index ||
	    Triggers[i].side[j] < 0 || Triggers[i].side[j] >= MAX_SIDES_PER_SEGMENT)
		Triggers[i].num_links = j;
```

### C0730. Energy drain trigger makes player energy negative

`main/switch.c` check_trigger_sub, line 291 · minor · third-party levels or missions · source: [DXX-Rebirth 2bf6761e6](https://github.com/dxx-rebirth/dxx-rebirth/commit/2bf6761e665b501c68b7d29cbf26fc360fed238d)

TRIGGER_ENERGY_DRAIN subtracts value from the energy with no lower limit, so repeated passes give negative energy. The HUD and status bar then print a negative number; the gauge drawing clamps its coordinates, so nothing is drawn out of bounds. Pickups and energy centres start from the negative value. No level of the 1.5 hog has an energy drain trigger (checked by parsing the RDL files).

Ours:
```c
if (Triggers[trigger_num].flags & TRIGGER_ENERGY_DRAIN) {
	Players[Player_num].energy -= Triggers[trigger_num].value;
```

Proposed repair:
```c
if (Players[Player_num].energy > Triggers[trigger_num].value)
	Players[Player_num].energy -= Triggers[trigger_num].value;
else
	Players[Player_num].energy = 0;
```

### C0728. One-shot trigger clears a bit in memory before Triggers[] in custom levels

`main/switch.c` check_trigger, line 360 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth a20551191](https://github.com/dxx-rebirth/dxx-rebirth/commit/a20551191afc87b4fc7e2afdeb97c254458f0984)

For a trigger with TRIGGER_ONE_SHOT the code looks at the wall on the other side of the side. When that wall exists but has no trigger (the usual case for a door that carries a trigger on one side only), Walls[wall_num].trigger is -1 and Triggers[-1].flags &= ~TRIGGER_ON clears bit 4 of a short 53 bytes before Triggers, in whatever global the linker put there. A cside of -1 (one-way connection in a broken level) indexes sides[-1]. TRIGGER_ON is never read anywhere in our code, so the whole block has no effect beyond these writes. None of the 30 levels of the 1.5 hog has a one-shot trigger (checked by parsing the RDL files), so only levels by others reach it.

Ours:
```c
if (Triggers[trigger_num].flags & TRIGGER_ONE_SHOT) {
	Triggers[trigger_num].flags &= ~TRIGGER_ON;
	csegp = &Segments[seg->children[side]];
	cside = find_connect_side(seg, csegp);
	Assert(cside != -1);
	wall_num = csegp->sides[cside].wall_num;
	if ( wall_num == -1 ) return;
	ctrigger_num = Walls[wall_num].trigger;
	Triggers[ctrigger_num].flags &= ~TRIGGER_ON;
}
```

Proposed repair:
```c
delete the whole  if (Triggers[trigger_num].flags & TRIGGER_ONE_SHOT) { ... }  block
(TRIGGER_ON is written only here and never read)
```

### C0737. Terrain height map larger than 64 overflows save_row[]

`main/terrain.c` load_terrain, line 410 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth d451f7b7c](https://github.com/dxx-rebirth/dxx-rebirth/commit/d451f7b7cfc4c82edaa7ffa68bc0405ac5ae748c)

The size of the height bitmap is checked only by Assert, which NDEBUG removes. render_terrain writes save_row[j] for j up to high_j = grid_h-1 and save_row[j+1] in the inner loops, and save_row is a global g3s_point[64]; a height map taller than 64 rows writes past it. Stock data uses a 16x16 map; custom endlevel data can name any IFF.

Ours:
```c
Assert(grid_w <= GRID_MAX_SIZE);
Assert(grid_h <= GRID_MAX_SIZE);

height_array = height_bitmap.bm_data;
```

Proposed repair:
```c
if (grid_w > GRID_MAX_SIZE || grid_h > GRID_MAX_SIZE)
	Error("Terrain height map %s larger than %d",filename,GRID_MAX_SIZE);
```

### C0736. Non-square terrain height map wider than tall corrupts the heap

`main/terrain.c` load_terrain, line 430 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth d451f7b7c](https://github.com/dxx-rebirth/dxx-rebirth/commit/d451f7b7cfc4c82edaa7ffa68bc0405ac5ae748c)

HEIGHT(i,j) is height_array[i*grid_w+j], so i is the row and must stay below grid_h, but load_terrain, build_light_table, get_pnt and render_terrain all bound i by grid_w and j by grid_h. With grid_w > grid_h the largest index (grid_w-1)*grid_w+grid_h-1 is past the grid_w*grid_h bitmap: load_terrain writes HEIGHT(i,j) -= min_h there, and the light table and renderer read there. With grid_w < grid_h the map is only read with the wrong shape. All stock levels use the 16x16 lev01ter.bbm, so only custom endlevel data with a non-square map reaches it.

Ours:
```c
for (i=0;i<grid_w;i++)
	for (j=0;j<grid_h;j++)
		HEIGHT(i,j) -= min_h;
...
if (i >= grid_w)
	i = grid_w-1;
if (i == grid_w-1 && j >= grid_h)
	j = grid_h-1;
```

Proposed repair:
```c
grid_w = height_bitmap.bm_w;
grid_h = height_bitmap.bm_h;
if (grid_w != grid_h)
	Error("Terrain height map %s is not square",filename);
```

### C0735. Terrain vertex light averages two wrong triangles

`main/terrain.c` get_avg_light, line 481 · minor · normal play, 1.5 data

The six neighbours p[0..5] go round the vertex in order, so face f should be (pp, p[f], p[(f+1)%6]). With %5, face 4 uses (p[4], p[0]) instead of (p[4], p[5]) and face 5 uses (p[5], p[1]) instead of (p[5], p[0]). Both substitutes still wind the same way (angles of 90 and 135 degrees), so the shading stays plausible but the average is not the one intended. The DOS game has the same values, so repairing it changes the look of the exit sequence compared with the original.

Ours:
```c
for (f=0,sum=0;f<6;f++)
	sum += get_face_light(&pp,&p[f],&p[(f+1)%5]);
```

Proposed repair:
```c
for (f=0,sum=0;f<6;f++)
	sum += get_face_light(&pp,&p[f],&p[(f+1)%6]);
```

### C0733. Exit sequence terrain edges drawn with random brightness

`main/terrain.c` build_light_table, line 505 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth fc92651eb](https://github.com/dxx-rebirth/dxx-rebirth/commit/fc92651eb28c2548399205513e5cf7c7bc80ac22)

light_array is malloc'ed and both loops start at 1, so LIGHT(0,j) and LIGHT(i,0) are never written. render_terrain starts at low_i = low_j = 0 and draw_cell reads LIGHTVAL(i,j), LIGHTVAL(i,j+1) and LIGHTVAL(i+1,j) for cells with i==0 or j==0, so one row and one column of the terrain get whatever the heap block held. build_light_table runs for every level that loads endlevel data (all 30 stock levels use lev01ter.bbm, 16x16), and the block is freed and reallocated each time. H10 (reads past the height map) is a different fault in the same file.

Ours:
```c
light_array = (ubyte *)malloc(grid_w*grid_h+(sizeof(ubyte))); //my hack -KRB
for (i=1;i<grid_w;i++)
	for (j=1;j<grid_h;j++) {
```

Proposed repair:
```c
light_array = (ubyte *)malloc(grid_w*grid_h+(sizeof(ubyte))); //my hack -KRB
memset(light_array, 0, grid_w*grid_h);
```

### C0757. Briefing $R robot number of 30 or more reads past Robot_info

`main/titles.c` show_spinning_robot_frame, line 522 · crash or hang · third-party levels or missions · source: DXX-Rebirth, current code

$R<n> stores n unchecked in robot_num, and show_spinning_robot_frame() uses Robot_info[robot_num].model_num as the model for draw_model_picture(); both checks are Asserts. Robot_info has MAX_ROBOT_TYPES (30) entries: numbers 24..29 hit zeroed entries (model 0 is drawn, harmless), 30 and above read whatever follows the array and pass it as a model number into Polygon_models[], which can fault. Stock briefings use robot numbers up to 22 (checked). Rebirth has no real runtime check either.

Ours:
```c
robot_num = get_message_num(&message);
...
Assert(Robot_info[robot_num].model_num != -1);
draw_model_picture(Robot_info[robot_num].model_num, &Robot_angles);
```

Proposed repair:
```c
robot_num = get_message_num(&message);
if (robot_num >= N_robot_types || Robot_info[robot_num].model_num == -1)
	robot_num = -1;
```

### C0742. Briefing parser loops skip to newline without an end test and run off the text

`main/titles.c` get_message_num, line 631 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 03e026756](https://github.com/dxx-rebirth/dxx-rebirth/commit/03e026756ee700702d17dc314847a9f0c62223ff), [DXX-Rebirth 6dc900f51](https://github.com/dxx-rebirth/dxx-rebirth/commit/6dc900f51d90cb33e95f99d0b880091b5ad4ec0f), [DXX-Rebirth 1335af4b5](https://github.com/dxx-rebirth/dxx-rebirth/commit/1335af4b5127688e1d8654a1e42f066ce452d8b3)

get_message_num() and get_message_name() drop the rest of the line with while (*(*message)++ != 10), and show_briefing_message() does the same for $F, for ';' comment lines and for $P. None of them stops at the end of the buffer (which has no terminator either, see the get_briefing_message entry). A briefing/ending text whose last line is a command or comment without a final newline (truncated or hand-edited file) makes the loop read past the heap block until some byte 10 appears, and parsing continues there. Stock texts end in newlines (checked).

Ours:
```c
while (*(*message)++ != 10)		//	Get and drop eoln
	;
...
if (**message != 10)
	while (*(*message)++ != 10)		//	Get and drop eoln
...
while (*message++ != 10)
	;
```

Proposed repair:
```c
With the buffer 0-terminated (see get_briefing_message entry):
get_message_num/get_message_name: while (**message && *(*message)++ != 10) ;
get_message_name copy loop: while (**message && (**message != ' ') && (**message != 10)) {
$F and ';': while (*message && *message++ != 10) ;
$P: while (*message && *message != 10) message++; if (*message) message++;
```

### C0759. Each Alt-F2 save from a briefing leaks a full-screen canvas

`main/titles.c` title_save_game, line 649 · minor · normal play, 1.5 data

title_save_game() (reached through Alt-F2 in local_key_inkey() and in show_briefing_message()) copies the screen into a canvas from gr_create_canvas(), which mallocs the canvas struct and w*h bytes, restores the screen from it and returns without gr_free_canvas(). Every save from a briefing screen loses about 64 KB at 320x200.

Ours:
```c
save_canv_data = gr_create_canvas( grd_curcanv->cv_bitmap.bm_w, grd_curcanv->cv_bitmap.bm_h );
...
gr_set_current_canvas(save_canv);
gr_ubitmap(0,0,&save_canv_data->cv_bitmap);
gr_palette_load( palette );
gr_set_curfont(save_font);
```

Proposed repair:
```c
gr_ubitmap(0,0,&save_canv_data->cv_bitmap);
gr_free_canvas(save_canv_data);
gr_palette_load( palette );
```

### C0743. Long $N/$O/$B name in a briefing overflows the 32 byte name buffers

`main/titles.c` get_message_name, line 672 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth f837cc967](https://github.com/dxx-rebirth/dxx-rebirth/commit/f837cc9675400bb662efaa37f9740879aa521d1e)

get_message_name() copies the name until a space or newline with no length limit. $N and $O copy into the global Bitmap_name[32] and append "#0"; $B copies into the stack array bitmap_name[32] and appends ".bbm". A name of 30 characters or more overflows Bitmap_name into the following globals (Door_dir, Door_div_count, Animating_bitmap_type, ...), one of 28 or more overflows the stack frame of show_briefing_message(). show_bitmap_frame() then also writes up to pound_signp+3. Stock briefings use only door13 and endguy.

Ours:
```c
while ((**message != ' ') && (**message != 10)) {
	if (**message != 13)
		*result++ = **message;
	(*message)++;
}
...
get_message_name(&message, Bitmap_name);
strcat(Bitmap_name, "#0");
```

Proposed repair:
```c
void get_message_name(char **message, char *result)
{
	char *end = result + 32 - 5;	/* room for ".bbm" and the 0; all callers pass 32 bytes */
...
		if ((**message != 13) && (result < end))
			*result++ = **message;
```

### C0754. Briefing $B picture that cannot be loaded is drawn from a NULL bitmap

`main/titles.c` show_briefing_message, line 776 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 96eb8b824](https://github.com/dxx-rebirth/dxx-rebirth/commit/96eb8b824af2d56028f63a03fae47696ab41d7e6)

Only guy_bitmap.bm_data is set to NULL before iff_read_bitmap(). When the .bbm is missing, open_fake_file() returns IFF_NO_FILE before anything touches the bitmap, so bm_w, bm_h, bm_type and bm_rowsize stay uninitialised stack values. The error check is an Assert (compiled out), and show_briefing_bitmap() calls gr_bitmapm() with these garbage sizes and data NULL, which reads through a NULL pointer. Stock briefings use $B only for endguy, which is in descent.hog; an add-on briefing naming a .bbm it does not ship triggers it.

Ours:
```c
guy_bitmap.bm_data = NULL;
iff_error = iff_read_bitmap(bitmap_name, &guy_bitmap, BM_LINEAR, temp_palette);
Assert(iff_error == IFF_NO_ERROR);

show_briefing_bitmap(&guy_bitmap);
free(guy_bitmap.bm_data);
```

Proposed repair:
```c
iff_error = iff_read_bitmap(bitmap_name, &guy_bitmap, BM_LINEAR, temp_palette);
if (iff_error == IFF_NO_ERROR) {
	show_briefing_bitmap(&guy_bitmap);
	free(guy_bitmap.bm_data);
}
```

### C0741. Briefing without the requested $S screen is read past the end of its heap block

`main/titles.c` get_briefing_message, line 931 · crash or hang · third-party levels or missions · source: [DXX-Rebirth 03e026756](https://github.com/dxx-rebirth/dxx-rebirth/commit/03e026756ee700702d17dc314847a9f0c62223ff), [DXX-Rebirth 9eb82f312](https://github.com/dxx-rebirth/dxx-rebirth/commit/9eb82f312b853c4bb1ecb499ef8b10da2984ce37)

load_screen_text() allocates exactly the file length and stores no terminating 0. get_briefing_message() stops only at a 0 byte or at the requested $S number, and show_briefing_message() stops only at $S (never at 0). do_briefing_screens() always uses the built-in Briefing_screens table (messages 1-40) for the current level number, so an add-on briefing that has fewer $S sections (e.g. only $S1-$S5, then level 2 asks for 6) makes the search run off the end of the block into heap memory and the text loop then prints heap bytes until it meets a '$S' or faults. Stock briefing.txb has $S1-$S43 and endreg.txb $S1-$S4 (checked), so stock data does not trigger it; the add-on briefings in ~/descent1/missions are copies of the stock one and do not either.

Ours:
```c
*buf=(char *)malloc(len*sizeof(char));//My hack -KRB
cfread(*buf, 1, len, ifile);
...
while ( (*tptr != 0 ) && (screen_num != cur_screen)) {
	ch = *tptr++;
...
return tptr;
```

Proposed repair:
```c
load_screen_text: *buf=(char *)malloc(len+1); ... after the decode loop: (*buf)[len] = 0;
get_briefing_message: if (screen_num != cur_screen) return NULL; before return tptr;
show_briefing_text: if (message_ptr == NULL) return 0;
show_briefing_message, after ch = *message++;: if (ch == 0) break;
```

### C0760. Weapon vclip with play_time 0 in damaged data hangs the renderer

`main/vclip.c` draw_weapon_vclip, line 113 · crash or hang · damaged or hostile file · source: [DXX-Rebirth 7d36df315](https://github.com/dxx-rebirth/dxx-rebirth/commit/7d36df315e5a9d1691ab316aaba54afcf59966fd), [DXX-Rebirth 1f333868e](https://github.com/dxx-rebirth/dxx-rebirth/commit/1f333868eb16a5d4e30842926ac21adc0dfb461c)

draw_weapon_vclip() reduces lifeleft by repeated subtraction of the vclip's play_time. play_time comes from the pig's bitmaps data unchecked; if it is 0 (or negative) for a weapon drawn as RT_WEAPON_VCLIP, any positive lifeleft makes the loop endless. With sane data the loop is short (lifeleft of a few seconds, play_time around a second), so the frame-rate or speed aspect does not matter. Rebirth's modulo version would divide by zero instead, and draw_vclip_object() divides by play_time too, so the guard has to test play_time.

Ours:
```c
modtime = obj->lifeleft;
while (modtime > Vclip[vclip_num].play_time)
	modtime -= Vclip[vclip_num].play_time;
```

Proposed repair:
```c
modtime = obj->lifeleft;
if (Vclip[vclip_num].play_time <= 0)
	return;
while (modtime > Vclip[vclip_num].play_time)
	modtime -= Vclip[vclip_num].play_time;
```

### C0764. Level side texture number of 800 or more read out of Textures[]

`main/wall.c` check_transparency, line 165 · crash or hang · damaged or hostile file · source: DXX-Rebirth, current code

tmap_num and tmap_num2&0x3FFF come from the level file unchecked and index Textures[MAX_TEXTURES=800]; the result indexes GameBitmaps[]. Numbers between NumTextures and 799 hit zeroed entries (bitmap 0, harmless); 800 and above read past the array and can fault in GameBitmaps[]. check_transparency() is reached for illusion, blastable and door walls. The renderer (render.c:482) indexes Textures[] the same way, so a level with such a value on a visible side also faults there; a check at level load would cover both. Several add-on levels in ~/descent1/missions store tmap 1056 on open walls (type WALL_OPEN, which returns before check_transparency and is not drawn), so out-of-range values do occur in real files.

Ours:
```c
if (GameBitmaps[Textures[seg->sides[side].tmap_num].index].bm_flags & BM_FLAG_TRANSPARENT )
...
if (GameBitmaps[Textures[seg->sides[side].tmap_num2 & 0x3FFF ].index].bm_flags & BM_FLAG_SUPER_TRANSPARENT )
```

Proposed repair:
```c
if (seg->sides[side].tmap_num >= MAX_TEXTURES || (seg->sides[side].tmap_num2 & 0x3FFF) >= MAX_TEXTURES)
	return 0;
```

### C0248. Shooting a one-sided blastable wall writes Walls[-1] or through Segments[-1]

`main/wall.c` wall_damage, line 339 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 4425f07e9](https://github.com/dxx-rebirth/dxx-rebirth/commit/4425f07e9d89acfedb2e2f0c85a9259bce53b648)

wall_damage and blast_blastable_wall assume the wall has a partner wall on a connected side. With a blastable wall whose opposite side has no wall, find_connect_side succeeds but csegp->sides[Connectside].wall_num is -1: wall_damage writes Walls[-1].hps, blast_blastable_wall writes Walls[-1].flags and kill_stuck_objects(-1) matches every free Stuck_objects slot and sets lifeleft of whatever weapon object its stale objnum points to. With the wall on a side without child (children -1), csegp = &Segments[-1] and find_connect_side/wall_set_tmap_num read and write through it; do_exploding_wall_frame (fireball.c:1208-1211) repeats that for exploding clips. Stock levels pair their walls; this needs a level made with another editor. Rebirth's own commit fixed its rewrite, the fault in our code is the original one.

Ours:
```c
csegp = &Segments[seg->children[side]];
Connectside = find_connect_side(seg, csegp);
Assert(Connectside != -1);

Walls[seg->sides[side].wall_num].hps -= damage;
Walls[csegp->sides[Connectside].wall_num].hps -= damage;
```

Proposed repair:
```c
if (!IS_CHILD(seg->children[side]))
	return;
csegp = &Segments[seg->children[side]];
Connectside = find_connect_side(seg, csegp);
if (Connectside == -1)
	return;
Walls[seg->sides[side].wall_num].hps -= damage;
if (csegp->sides[Connectside].wall_num != -1)
	Walls[csegp->sides[Connectside].wall_num].hps -= damage;
(same tests in blast_blastable_wall and do_exploding_wall_frame)
```

### C0763. Blastable wall without a wall on its back side writes Walls[-1]

`main/wall.c` wall_damage, line 339 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth d5a7679c6](https://github.com/dxx-rebirth/dxx-rebirth/commit/d5a7679c60ecda634d1a5b3d4a6dbba0c5baef66), [DXX-Rebirth c1578e693](https://github.com/dxx-rebirth/dxx-rebirth/commit/c1578e693733f31f7a6b6ca36bc2f05ebe68a72d)

wall_damage() and blast_blastable_wall() use csegp->sides[Connectside].wall_num without checking it (and Connectside only by Assert). In a level where a blastable wall exists on one side only, every hit does Walls[-1].hps -= damage, and blasting does Walls[-1].flags |= WALL_BLASTED: both write into whatever global precedes Walls. kill_stuck_objects(-1) additionally matches every free Stuck_objects entry and sets lifeleft = F1_0/4 on any weapon sitting in a stale objnum slot. No stock level and none of the 20 add-on missions in ~/descent1/missions has such a wall (checked); editors other than Parallax's can make them.

Ours:
```c
Walls[seg->sides[side].wall_num].hps -= damage;
Walls[csegp->sides[Connectside].wall_num].hps -= damage;
...
kill_stuck_objects(csegp->sides[Connectside].wall_num);
...
Walls[csegp->sides[Connectside].wall_num].flags |= WALL_BLASTED;
```

Proposed repair:
```c
cwall_num = (Connectside == -1) ? -1 : csegp->sides[Connectside].wall_num;
wall_damage: if (cwall_num > -1) Walls[cwall_num].hps -= damage;
blast_blastable_wall: if (cwall_num > -1) {
	kill_stuck_objects(cwall_num);
	Walls[cwall_num].flags |= WALL_BLASTED;
}
```

### C0774. Door without a wall on its back side writes Walls[-1] when opened and closed

`main/wall.c` wall_open_door, line 418 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 6dc900f51](https://github.com/dxx-rebirth/dxx-rebirth/commit/6dc900f51d90cb33e95f99d0b880091b5ad4ec0f), [DXX-Rebirth 03e026756](https://github.com/dxx-rebirth/dxx-rebirth/commit/03e026756ee700702d17dc314847a9f0c62223ff)

wall_open_door() sets Walls[csegp->sides[Connectside].wall_num].state and stores that number in d->back_wallnum[0] without checking for -1 (Connectside only by Assert). For a one-sided door, Walls[-1].state is written on opening, do_door_open() then sets Walls[-1].flags and calls kill_stuck_objects(-1) every frame (which matches all free Stuck_objects entries and can cut short weapons in stale slots), and wall_close_door()/do_door_close() write Walls[-1] again. The linked-wall part repeats the pattern. Not present in stock levels or the add-ons in ~/descent1/missions (checked); the same unchecked back side in wall_damage, blast_blastable_wall and wall_illusion_* has its own entries.

Ours:
```c
Connectside = find_connect_side(seg, csegp);
Assert(Connectside != -1);

Walls[csegp->sides[Connectside].wall_num].state = WALL_DOOR_OPENING;
...
d->back_wallnum[0] = csegp->sides[Connectside].wall_num;
```

Proposed repair:
```c
cwall_num = (Connectside == -1) ? -1 : csegp->sides[Connectside].wall_num;
if (cwall_num > -1)
	Walls[cwall_num].state = WALL_DOOR_OPENING;
d->back_wallnum[0] = cwall_num;
(and in do_door_open, wall_close_door, do_door_close: write Walls[back] only when it is > -1)
```

### C0772. Trigger switching a one-sided illusion wall writes Walls[-1].flags

`main/wall.c` wall_illusion_off, line 722 · memory or data corruption · third-party levels or missions · source: [DXX-Rebirth 4770d3a35](https://github.com/dxx-rebirth/dxx-rebirth/commit/4770d3a35e6c22307a8250dc2437e127d5844b2f)

wall_illusion_off()/wall_illusion_on() (called from switch.c triggers) check only the front wall_num; the back side's wall_num and cside are not checked (cside only by Assert). For an illusion wall without a wall on the connected side, Walls[-1].flags is changed. The connecting segment is looked up before the wall_num test, but that is only a read of Segments[-1] when the side has no child, followed by the return. Not in stock levels or the add-ons in ~/descent1/missions (checked).

Ours:
```c
csegp = &Segments[seg->children[side]];
cside = find_connect_side(seg, csegp);
Assert(cside != -1);

if (seg->sides[side].wall_num == -1) {
...
Walls[seg->sides[side].wall_num].flags |= WALL_ILLUSION_OFF;
Walls[csegp->sides[cside].wall_num].flags |= WALL_ILLUSION_OFF;
```

Proposed repair:
```c
if (seg->sides[side].wall_num == -1) return;
Walls[seg->sides[side].wall_num].flags |= WALL_ILLUSION_OFF;
if (seg->children[side] < 0) return;
csegp = &Segments[seg->children[side]];
cside = find_connect_side(seg, csegp);
if (cside != -1 && csegp->sides[cside].wall_num != -1)
	Walls[csegp->sides[cside].wall_num].flags |= WALL_ILLUSION_OFF;
(same in wall_illusion_on)
```

### C0780. Trigger or demo with a bad segment/side number toggles memory outside the level

`main/wall.c` wall_toggle, line 849 · memory or data corruption · damaged or hostile file · source: [DXX-Rebirth 0df714622](https://github.com/dxx-rebirth/dxx-rebirth/commit/0df71462268aa888ec0b5e18341c943cf12fb9d5), [DXX-Rebirth 065662118](https://github.com/dxx-rebirth/dxx-rebirth/commit/0656621186bfbdade65e6458101ee5eec67033c2)

wall_toggle() is called with &Segments[Triggers[n].seg[i]] (switch.c), &Segments[ControlCenterTriggers.seg[i]] (cntrlcen.c) and &Segments[segnum] from a demo's ND_EVENT_WALL_TOGGLE (newdemo.c), all values read from files. Its range checks for segment and side are Asserts. A segment number past Highest_segment_index reads a leftover or zero segment (wall_num 0 there toggles Walls[0]) or memory past Segments[]; side >= 6 reads the next segment's data; the wall number found may then open a door or blast a wall that has nothing to do with the trigger.

Ours:
```c
Assert( seg-Segments <= Highest_segment_index);
Assert( side < MAX_SIDES_PER_SEGMENT );

wall_num = seg->sides[side].wall_num;
```

Proposed repair:
```c
if (seg < Segments || seg-Segments > Highest_segment_index || side < 0 || side >= MAX_SIDES_PER_SEGMENT) {
	mprintf((0, "Illegal wall_toggle\n"));
	return;
}
```

### C0762. Flare stuck in door wall 0 stays hanging in the doorway after it opens

`main/wall.c` remove_obsolete_stuck_objects, line 961 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth aae5279bf](https://github.com/dxx-rebirth/dxx-rebirth/commit/aae5279bfd88d0896e0c0d033236d1938e821df9), [DXX-Rebirth b1bdf4aa5](https://github.com/dxx-rebirth/dxx-rebirth/commit/b1bdf4aa53ed0b01b0bffbc917c2169018e3ee32)

Stuck_objects[] is never initialised or cleared (no other file touches it), so all entries start with wallnum 0. remove_obsolete_stuck_objects() works around that by treating wallnum 0 as obsolete, which also drops real entries for wall 0; Num_stuck_objects goes to -32 at start (harmless, kill_stuck_objects() recounts). Wall 0 is a door in 20 of the 30 stock levels (checked). A flare stuck in that door is removed from the table within 32 frames, so kill_stuck_objects(0) does not find it when the door opens and the flare floats in the open doorway until it burns out. Entries from the previous level or from before a savegame load also stay (their slot keeps its old signature because reset_objects() does not clear it), see the kill_stuck_objects entry.

Ours:
```c
stuckobj	Stuck_objects[MAX_STUCK_OBJECTS];
...
if (Stuck_objects[objnum].wallnum != -1)
	if ((Stuck_objects[objnum].wallnum == 0) || (Objects[Stuck_objects[objnum].objnum].signature != Stuck_objects[objnum].signature)) {
		Num_stuck_objects--;
		Stuck_objects[objnum].wallnum = -1;
```

Proposed repair:
```c
wall.c:
void init_stuck_objects(void)
{
	int i;
	for (i=0; i<MAX_STUCK_OBJECTS; i++)
		Stuck_objects[i].wallnum = -1;
	Num_stuck_objects = 0;
}
gamesave.c load_game_data, after Num_open_doors = ...: init_stuck_objects();
remove_obsolete_stuck_objects: drop the (wallnum == 0) || test.
```

### C0767. Opening door can cut short an unrelated shot that reused a dead flare's slot

`main/wall.c` kill_stuck_objects, line 982 · minor · normal play, 1.5 data · source: [DXX-Rebirth 57334255a](https://github.com/dxx-rebirth/dxx-rebirth/commit/57334255acf6decd5d4ea84c8ee509327f13fd04)

kill_stuck_objects() compares only the wall number, not the stored signature. An entry stays in the table after its flare died until remove_obsolete_stuck_objects() reaches it (one slot per frame, up to 32 frames), and entries from the previous level or before a savegame load stay until their object slot is reused. obj_allocate() reuses freed slots last-in first-out, so the next object created often takes the flare's slot. If that is a weapon and the door with that wall number opens in that window, the weapon gets lifeleft = F1_0/4 and vanishes after a quarter second. Rare in practice.

Ours:
```c
if (Stuck_objects[i].wallnum == wallnum) {
	if (Objects[Stuck_objects[i].objnum].type == OBJ_WEAPON) {
		Objects[Stuck_objects[i].objnum].lifeleft = F1_0/4;
```

Proposed repair:
```c
if (Stuck_objects[i].wallnum == wallnum) {
	if ((Objects[Stuck_objects[i].objnum].type == OBJ_WEAPON) &&
	    (Objects[Stuck_objects[i].objnum].signature == Stuck_objects[i].signature)) {
```

### C0791. Other players hear the primary selection sound when someone changes missiles

`main/weapon.c` select_weapon, line 339 · wrong sound · multiplayer (not reachable now) · source: [DXX-Rebirth 64b78e006](https://github.com/dxx-rebirth/dxx-rebirth/commit/64b78e00619e52ba2259db8abc5f23abcf3ac842)

In the secondary branch of select_weapon the local sound is SOUND_GOOD_SELECTION_SECONDARY, but multi_send_play_sound sends SOUND_GOOD_SELECTION_PRIMARY, a copy of the primary branch. Code is as claimed; multiplayer only.

Ours:
```c
if (Secondary_weapon != weapon_num) {
	if (wait_for_rearm) digi_play_sample_once( SOUND_GOOD_SELECTION_SECONDARY, F1_0 );
	#ifdef NETWORK
	if (Game_mode & GM_MULTI)	{
		if (wait_for_rearm) multi_send_play_sound(SOUND_GOOD_SELECTION_PRIMARY, F1_0);
```

Proposed repair:
```c
if (wait_for_rearm) multi_send_play_sound(SOUND_GOOD_SELECTION_SECONDARY, F1_0);
```

### C0787. Taking one missile from a 4-pack shows "1 ...Missiles" with the bigger flash

`main/weapon.c` pick_up_secondary, line 527 · minor · normal play, 1.5 data · source: [DXX-Rebirth e1572135a](https://github.com/dxx-rebirth/dxx-rebirth/commit/e1572135a243bc66c941ba2532bdaa331c1c35d7)

pick_up_secondary computes num_picked_up (count reduced by what exceeds Secondary_ammo_max) but chooses the message and flash by the requested count. powerup.c passes count 4 for concussion, homing and proximity packs; with e.g. 19 of 20 concussions the player gets 1 and sees "1 Concussion Missiles" with the 15,15,15 flash instead of "Concussion Missile!". Text and flash only.

Ours:
```c
if (count>1) {
	PALETTE_FLASH_ADD(15,15,15);
	HUD_init_message("%d %s%s",num_picked_up,SECONDARY_WEAPON_NAMES(weapon_index), TXT_SX);
}
```

Proposed repair:
```c
if (num_picked_up>1) {
```

### C0021. Model polygon of 21-25 vertices clipped at screen edges overruns Tmap1 and stack arrays

`texmap/ntmap.c` draw_tmap, line 1042 · memory or data corruption · damaged or hostile file · source: [Chocolate Descent 0fd4a88a6](https://github.com/InsanityBringer/ChocolateDescent/commit/0fd4a88a6dd71458608e62f1832948b7d783cf96)

interp.asm passes polygons of up to 25 vertices; the 3D clipper (MAX_POINTS_IN_POLY 100) adds up to one vertex per plane (left, right, top, bottom, behind). draw_tmap fills the global Tmap1.verts[25], draw_tmap_flat the stack array points[25], gr_upoly_tmap_ylr (from g3_draw_poly for flat polygons) the stack g3ds_tmap my_tmap.verts[25], all guarded only by Assert. A 25-vertex polygon crossing one screen edge already gives 26. Stock models have at most 10 textured and 7 flat vertices and walls 4, so at most 15 after clipping; only a damaged pig triggers it.

Ours:
```c
Assert(nverts <= MAX_TMAP_VERTS);
...
Tmap1.nv = nverts;
for (i=0; i<nverts; i++) {
	g3ds_vertex	*tvp = &Tmap1.verts[i];
(tmapflat.c gr_upoly_tmap_ylr:)
my_tmap.nv = nverts;
for (i=0; i<nverts; i++) {
	my_tmap.verts[i].x2d = *vert++;
```

Proposed repair:
```c
In draw_tmap, draw_tmap_flat and gr_upoly_tmap_ylr:
	if (nverts > MAX_TMAP_VERTS)
		return;
and limit model polygons to 20 vertices when the models are loaded (see the model validation).
```

### C0028. Unlit linear texture spans starting at x = -1 are one pixel too wide

`texmap/tmap_lin.asm` asm_tmap_scanline_lin, line 135 · wrong drawing · normal play, 1.5 data · source: [Chocolate Descent 612c439c7](https://github.com/InsanityBringer/ChocolateDescent/commit/612c439c7fde0556d799c069b3deae9eadd090d2)

f2i floors, so a left edge just left of 0 (clip points rounded down, edge walk error) gives fx_xleft = -1. tmap_lin.asm clamps the start address to x = 0 but computes loop_count from the raw fx_xleft, and the opaque path draws loop_count+1 pixels: the span covers 0..xright+1. If xright is the right window edge, window_width+1 pixels are written, one byte past the row (into the next row, or past the canvas on the last row). tmap_ll.asm and tmap_per.asm use the clamped value. Reached by unlit opaque textures drawn linearly (segment deeper than Max_perspective_depth): stock DESCENT.PIG has the flare bitmaps (eclip 34, object texture 153) with BM_FLAG_NO_LIGHTING; the transparent unlit wall texture 328 takes the transparent path, where the count comes out right by accident. MAP.md P34 states the assembly corrects x = -1 itself; that holds for tmap_per/tmap_ll, not here.

Ours:
```asm
	mov	eax,_fx_xleft
	test	eax, eax
	jns	eax_ok
	sub	eax,eax
eax_ok:
	add	edi,eax
...
	mov	ebx,_fx_xleft
	sub	eax,ebx
	js	_none_to_do
```

Proposed repair:
```asm
In ntmap_scanline_lighted_linear, before the switch:
	if (fx_xleft < 0)
		fx_xleft = 0;
```

### C0031. Unlit transparent textures drawn linearly lose the rightmost pixel of each span

`texmap/tmap_lin.asm` asm_tmap_scanline_lin, line 240 · wrong drawing · normal play, 1.5 data · source: DXX-Rebirth, current code, Chocolate Descent, current code

loop_count = xright - xleft; the opaque path draws loop_count+1 pixels, the transparent path tests for 0 and runs dec/jne, so it draws loop_count pixels and nothing for a one-pixel span. Stock wall texture 328 (misc17, eclip 2) is transparent and BM_FLAG_NO_LIGHTING and is used as base texture on 384 sides of the stock levels; drawn linearly (segment deeper than Max_perspective_depth) it misses its right column. With fx_xleft = -1 the raw-left fault (tmap_lin finding) adds one pixel and the count is right by accident.

Ours:
```asm
transparent_texture:
	test	_loop_count,-1
	je	_t_none_to_do
loop_transparent:
...
transp:	inc	edi

	dec	_loop_count
	jne	loop_transparent
```

Proposed repair:
```asm
transparent_texture:
	inc	_loop_count
loop_transparent:
	...
	dec	_loop_count
	jne	loop_transparent
(after the fx_xleft clamp in ntmap_scanline_lighted_linear, so loop_count+1 is the span width)
```

### C0812. Linear lit spans lose one light step per pixel when the light slope is an exact negative multiple of 256

`texmap/tmap_ll.asm` asm_tmap_scanline_lin_lighted_, line 162 · minor · normal play, 1.5 data · source: [DXX-Rebirth aaa720914](https://github.com/dxx-rebirth/dxx-rebirth/commit/aaa7209146ef0fabcda681605df2ed222cb8b64c)

The light step is converted from 16.16 to 8.8 with 'sar _fx_dl_dx,8' and, for negative values, 'inc' to round towards zero. sar already gives floor, so floor+1 is the truncation only when low 8 bits are not all zero; for an exact multiple of 256 the result is one 8.8 unit too large (towards zero). Example: fx_dl_dx = -256 becomes 0, so a span that should fall from light 10.0 to 9.0 over 256 pixels stays at 10; -512 falls at half the rate. The error is at most loop_count/256 light levels at the span end, so the effect is a small light mismatch on roughly 1 in 256 falling spans.

Ours:
```asm
	sar	dword ptr _fx_dl_dx,8
	jns	dl_dx_ok
	inc	_fx_dl_dx	; round towards 0 for negative deltas
dl_dx_ok:
```

Proposed repair:
```asm
	mov	eax,_fx_dl_dx
	mov	ebx,eax
	sar	ebx,31
	and	ebx,255
	add	eax,ebx	; +255 for negative deltas
	sar	eax,8	; round towards 0
	mov	_fx_dl_dx,eax	; (edx holds du/dv here, ebx is reloaded below)
```

### C0813. Lit transparent textures drawn linearly: light gradient stalls on every transparent pixel

`texmap/tmap_ll.asm` asm_tmap_scanline_lin_lighted_, line 435 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth cde0244a0](https://github.com/dxx-rebirth/dxx-rebirth/commit/cde0244a09d5e419bce91f21248c5d807170e8cc), [Chocolate Descent 2720981a0](https://github.com/InsanityBringer/ChocolateDescent/commit/2720981a0776293615e6b294b684f200bc129080)

In do_transparency_ll, 'je skip1a' / 'je skip2a' jump over 'add ebx,esi', so the light value advances only on opaque texels, while the opaque path (loop1) and the C scanline mappers advance it for every pixel. Each transparent texel shifts the light of the rest of the span back by one step: a span from light 2.0 to 30.0 over 100 pixels with 50 transparent texels ends near 16. This mapper is used for lit transparent bitmaps (see-through grates, transparent robot parts) whenever the linear path is taken: faces beyond Max_perspective_depth and polygon objects with Linear_tmap_polygon_objects. The error is largest on long spans with a steep light gradient.

Ours:
```asm
	mov	al,es:[eax]	; get pixel from source bitmap
	cmp	al,255
	je	skip1a
	mov	ah,bh	; get lighting table
	add	ebx,esi	; _fx_dl_dx	; update lighting value
	mov	al,fs:[eax]	; xlat pixel through lighting tables
	mov	[edi],al	; write pixel...
skip1a:	inc	edi	; ...and advance
```

Proposed repair:
```asm
	mov	al,es:[eax]	; get pixel from source bitmap
	mov	ah,bh	; get lighting table
	add	ebx,esi	; update lighting value for every pixel
	cmp	al,255
	je	skip1a
	mov	al,fs:[eax]	; xlat pixel through lighting tables
	mov	[edi],al	; write pixel...
skip1a:	inc	edi
(same for the second pixel at skip2a)
```

### C0815. Lit transparent textures in perspective: light gradient stalls on every transparent pixel

`texmap/tmap_per.asm` asm_tmap_scanline_per_, line 585 · wrong drawing · normal play, 1.5 data · source: [Chocolate Descent 561e0be6c](https://github.com/InsanityBringer/ChocolateDescent/commit/561e0be6c56185b7845e020a544c8d4c6b26a8d1)

In the 16-pixel blocks of the lit perspective mapper (TopOfLoop4 with _transparency_on), 'je skipa1' / 'je skipa2' jump over 'add ebx,ebp', so the light value advances only on opaque texels; at cont1 the lagging value is stored back to _fx_l and the following blocks and DoEndPixels continue from it. Every other path (NotDwordAligned1, tmap_loop, the opaque no_trans1 block, the end pixels) and the C scanline mappers of the other ports advance the light for every pixel. A lit transparent texture drawn in perspective (see-through grates, transparent robot parts, near the viewer) therefore ends its span at lleft + opaque_count*dl instead of lright, and the gradient restarts at the next scanline: a visible light mismatch in proportion to the share of transparent texels and the light slope.

Ours:
```asm
	mov 	al, es:[eax]	; get pixel from source bitmap
	cmp	al,255
	je	skipa1
	mov	ah, bh	; form lighting table lookup value
	add	ebx, ebp	; update lighting value
	mov	al, _gr_fade_table[eax]	; xlat thru lighting table into dest buffer
	mov	[edi],al
skipa1:
	inc	edi
```

Proposed repair:
```asm
	mov 	al, es:[eax]	; get pixel from source bitmap
	mov	ah, bh	; form lighting table lookup value
	add	ebx, ebp	; update lighting value for every pixel
	cmp	al,255
	je	skipa1
	mov	al, _gr_fade_table[eax]
	mov	[edi],al
skipa1:
	inc	edi
(same at skipa2)
```

### C0032. Unlit perspective textures get garbage pixels at span ends when extrapolated z goes negative

`texmap/tmap_per.asm` DoEndPixels_nolight, line 1264 · wrong drawing · normal play, 1.5 data · source: [Chocolate Descent 561e0be6c](https://github.com/InsanityBringer/ChocolateDescent/commit/561e0be6c56185b7845e020a544c8d4c6b26a8d1)

For the 1-15 pixels after the last 16-pixel block, z is extrapolated by a full block (DZ1) beyond the span end. On a wall seen at a grazing angle z falls steeply and z+DZ1 goes negative; the lit path (DoEndPixels) backs off the step and clamps z to at least 32, the unlit path only tests for exactly 0. The two PDIV divisions then produce wrong u,v deltas and the leftover pixels show wrong texels (reads stay inside the 64x64 texture). A z within about +-16 of 0 makes idiv overflow, a fatal #DE. Reached by unlit textures drawn in perspective: stock wall texture 328 and the flare object texture.

Ours:
```asm
DoEndPixels_nolight:
	add	ebx, DU1
	add	ebp, DV1
	add	ecx, DZ1
	je	_div_0_abort
	push	edi	; use edi as a temporary variable
; Find fixed U1
	mov	eax, ebx
	mov	edx,eax
	shl	eax,ZSHIFT
	sar	edx,32-ZSHIFT
	idiv	ecx
```

Proposed repair:
```asm
Use the lit path's correction before the divisions:
	add	ecx, DZ1
	je	_div_0_abort
	jns	depn_cont
	(back off DU1/DV1/DZ1 by halves as dep_loop does in DoEndPixels)
depn_cont:	cmp	ecx,1 shl (ZSHIFT+1)
	jg	depn_ok
	mov	ecx,1 shl (ZSHIFT+1)
depn_ok:
```

### C0033. Cloaked object darkening skips the bottom row of the view window

`texmap/tmapfade.asm` asm_tmap_scanline_shaded, line 86 · wrong drawing · normal play, 1.5 data · source: DXX-Rebirth, current code

window_bottom is bm_h-1 (init_interface_vars_to_assembler). tmapfade uses jae, so a span with fx_y == window_bottom is not drawn; tmap_flt, tmap_lin and tmap_ll use ja. texture_map_flat does not clamp boty, so polygons reaching the bottom edge do call it for that row. A cloaked robot or the cloaking boss touching the bottom of the 3D view leaves its last row undarkened.

Ours:
```asm
	mov	edi,_fx_y
 cmp edi,_window_bottom
 jae _none_to_do
```

Proposed repair:
```asm
	mov	edi,_fx_y
	cmp	edi,_window_bottom
	ja	_none_to_do
```

### C0029. Flat and cloaked polygon spans starting at x = -1 are one pixel too wide

`texmap/tmapflat.c` tmap_scanline_flat, line 106 · wrong drawing · normal play, 1.5 data · source: [DXX-Rebirth c5d74a31a](https://github.com/dxx-rebirth/dxx-rebirth/commit/c5d74a31ae0d6468a13f821e72c439e4f24c43c8), [DXX-Rebirth fe2dd897f](https://github.com/dxx-rebirth/dxx-rebirth/commit/fe2dd897f7f2b60bff55865740c49a3929f68593), [DXX-Rebirth 85e415153](https://github.com/dxx-rebirth/dxx-rebirth/commit/85e41515347686e6a5765c4097318b3add7fba80)

tmap_scanline_flat converts xleft with f2i, which gives -1 for xleft in (-1,0) (left clip rounding, edge walk error). tmap_flt.asm and tmapfade.asm clamp the start address to x = 0 but subtract the raw fx_xleft for the count, then draw count+1 pixels: the span covers 0..xright+1, and when xright is the right window edge window_width+1 bytes are written, one past the row (past the canvas on the last row). Reached by flat polygons (g3_draw_poly, models' flat faces), walls beyond Max_linear_depth drawn by draw_tmap_flat, and the darkening of cloaked objects. C0036/C0037/C0038 ask whether the clipper can pass a negative xleft: it can, the clip points lie on the x = -z plane and round either way.

Ours:
```c
	fx_y = y;
	fx_xleft = f2i(xleft);
	fx_xright = f2i(xright);
(tmap_flt.asm:)
	mov	eax,_fx_xleft
	test	eax, eax
	jns	eax_ok
	sub	eax,eax
...
	mov	ebx,_fx_xleft
	sub	eax,ebx
```

Proposed repair:
```c
	fx_xleft = f2i(xleft);
	if (fx_xleft < 0)
		fx_xleft = 0;
```

### C0041. Average of two coordinates beyond 16384 units wraps; boss teleport test uses wrong spot

`vecmat/vecmat.asm` vm_vec_avg, line 305 · wrong game behaviour · third-party levels or missions · source: [DXX-Rebirth f2994a314](https://github.com/dxx-rebirth/dxx-rebirth/commit/f2994a314f9add217fb342c1e9050782364753a2)

vm_vec_avg adds the coordinates in 32 bits before sar, so two values whose sum exceeds +-32768.0 wrap to the opposite sign. boss_fits_in_seg (ai.c:2240) tests the boss at the average of a vertex and the segment centre, so in a custom level with the boss area beyond 16384 units on one axis those positions land far outside and segments the boss fits in are dropped from the teleport list; the collision point of a powerup pickup (game.c:3350) is also wrong there. Stock levels stay within 2338 units of the origin.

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
	for	ofs,<x,y,z>	;ecx saved by push/pop around the loop
	 mov	ebx,[esi].ofs
	 mov	ecx,[edi].ofs
	 sar	ebx,1
	 sar	ecx,1
	 add	ebx,ecx
	 mov	ecx,[esi].ofs
	 and	ecx,[edi].ofs
	 and	ecx,1	;both odd: +1 keeps floor((a+b)/2)
	 add	ebx,ecx
	 mov	[eax].ofs,ebx
	endm
```

## Fixed

### A09. Projection overflow test negates only the upper half of the product, so it is inexact

`3d/3d.inc` divcheck, line 274

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A09 (3d/points.asm, overflow test): the test negates only the upper half of the product, so it is inexact. The test is the macro divcheck in 3d/3d.inc, used by points.asm (g3_project_point) and draw.asm (g3_draw_sphere); the fix negates all of edx:eax.

### A07. Line clipping can call itself without limit, crash

`3d/draw.asm` g3_draw_line, line 252

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A07 (3d/draw.asm:250, clipper.asm): line clipping can call itself without limit, and the game crashes. Seen in random tests; nobody has checked how often it happens in the real game. must_clip_line clipped the line and called g3_draw_line again, which could clip again; the fix sets clipping_line while the clipped line is drawn and draws nothing when a line needs clipping a second time.

### A04. Flat polygon that overflows after clipping: clips old lists again, frees points twice

`3d/draw.asm` g3_draw_poly, line 455

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A04 (3d/draw.asm:449): a flat polygon whose points overflow after clipping clips the old lists again and frees points twice: memory corruption. The fix draws nothing for such a polygon (jmp face_off_screen at must_clip_face2).

### A02. Flat polygon clipped away completely: walks 4 billion entries, crash

`3d/draw.asm` g3_draw_poly, line 464

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A02 (3d/draw.asm:474, free_loop): a flat polygon that is clipped away completely makes the loop that frees the temporary points walk 4 billion entries, and the game crashes. Seen in random tests; nobody has checked how often it happens in the real game. The fix jumps to face_off_screen when clipping leaves no point.

### A03. Textured polygon clipped away completely: reads before the list, can free a wrong point

`3d/draw.asm` g3_draw_tmap, line 602

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A03 (3d/draw.asm:615, t_free_loop): a textured polygon that is clipped away completely makes the free loop read before the point list, and it can free a wrong point. Seen in random tests; nobody has checked how often it happens in the real game. The fix jumps to t_face_off_screen when clipping leaves no point.

### A10. Rod drawing: light value is whatever is left in ecx

`3d/interp.asm` op_rodbm, line 472

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A10 (3d/interp.asm, rod drawing): the light value passed to the rod drawer is whatever is left in ecx. No Descent 1 model has rods. The fix loads f1_0 into ecx before calling g3_draw_rod_tmap.

### A01. Materialising robots: triangles use a memory address as light value, also written into the model

`3d/interp.asm` morph_tmappoly, line 867

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A01 (3d/interp.asm:844, tmap_got3): when a materialising robot is drawn, triangles use a memory address as light value, and it is also written into the model. Seen in random tests; nobody has checked how often it happens in the real game. The fix removed the tmap_got3 path, so polygons with 3 points also go through the triangle loop.

### A06. Projection overflow clears the "temporary point" flag: points leak until the next frame

`3d/points.asm` g3_project_point, line 185

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A06 (3d/points.asm, g3_project_point): an overflow clears the "temporary point" flag, so points leak until the next frame. Seen in random tests; nobody has checked how often it happens in the real game. The overflow handler (div_overflow_handler) stored PF_OVERFLOW with mov over all flags; the fix ORs it in.

### A12. Strip under 4 pixels wide to an unaligned address: the count goes negative, huge copy

`arch/x86/inline.asm` gr_linear_movsd, line 42 · source: D1X bugfix

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A12 (2d/bitblt.c:127 gr_linear_movsd, now in arch/x86/inline.asm) is the same bug as MAP.md B23 "Copying a strip under 4 pixels wide to an unaligned address overruns memory" (original 2d/bitblt.c:128, D1X 2d/bitblt.c:169, confidence medium, checked); BUGS.md: "B23 is A12". MAP.md B23: the inline assembly block copy first copies 1-3 bytes to align the destination and subtracts them from the count without checking that the count is that large. With 1 or 2 pixels left the count goes negative and REP MOVSD runs over about 4 GB, so the game crashes. It needs an opaque bitmap clipped to a 1-3 pixel strip, which is rare. D1X only avoids it in its C build and in the cockpit copy (both use memcpy); its assembly version in 2d/linear.h still has the fault. The fix copies counts below 4 byte by byte without aligning.

### W13. Size unset for a picture that is neither PBM nor ILBM

`iff/iff.c` parse_body, line 429

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): iff/iff.c:410: size unset for a picture that is neither PBM nor ILBM. The fix returns IFF_CORRUPT for other types.

### H22. IFF reader passes an uninitialised width and height to the parser

`iff/iff.c` iff_parse_bitmap, line 897 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H22: "Width and height passed on unset". MAP.md H22 "IFF reader passes an uninitialised width and height to the parser" (Engine, original iff/iff.c:879, D1X iff/iff.c:874, confidence high): Width and height are only set when a bitmap buffer is supplied, but are always copied later. The copies are only compared when a buffer exists, so the result is correct; it only upsets memory checkers. The fix sets them to 0 when no buffer is supplied.

### H11. Automap view turns too slowly at very high frame rates

`main/automap.c` do_automap, line 711 · source: D1X bugfix

Fixed by the commit "Add SDL video".

BUGS.md section 2 (faults of the original that DOS hid) row H11: "Turning nearly stops at very high frame rates; needs the retrace wait in video.c". MAP.md H11 "Automap view turns too slowly at very high frame rates" (Main loop, HUD, original main/automap.c:712, D1X main/automap.c:644, confidence medium): Turning on the map is computed from the time of one frame in small integers; with extremely short frames the rounding removes most of the movement. D1X waits until at least 1/100 s has passed per map frame and adds an option to release the processor meanwhile. Not reachable on the original hardware. The repair is in arch/sdl/video.c, not in automap.c: the commit "Add SDL video" emulates the 70 Hz vertical retrace (gr_sync_display waits for it) and passes the automap's page flip on in the linear 320x200 mode too, so the automap waits for the retrace instead of running at thousands of frames per second.

### H01. Null pointers used while reading bitmaps.tbl (blank lines, unlit weapon models)

`main/bmread.c` bm_init_use_tbl · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H01: "Null pointers on blank lines and unlit weapon models". MAP.md H01 "Null pointers used while reading bitmaps.tbl" (Gameplay, original main/bmread.c:497, D1X main/bmread.c:524, confidence high): A blank line, or an unlit animated texture on a weapon model, makes the parser use a null pointer. DOS lets this pass because address 0 is accessible; elsewhere it crashes. Only in builds that parse bitmaps.tbl (editor, shareware). Fixed in bm_init_use_tbl and bm_read_weapon. The file no longer exists: main/bmread.c was removed later with the level editor (commit "Remove the rest of the level editor").

### W15. entry_side unset on the first segment of the exit flythrough

`main/endlevel.c` do_endlevel_flythrough, line 1319

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/endlevel.c:1322: entry_side unset on the first segment of the exit flythrough. The fix takes the side opposite the exit side on the first segment.

### W09. exit_side unset when the level has no exit side

`main/endlevel.c` load_endlevel_data, line 1683

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/endlevel.c:1696: exit_side unset when the level has no exit side. The fix leaves load_endlevel_data (no exit sequence) when no exit segment is found, where the original only had Assert(exit_segnum!=-1).

### W01. Explosion spin force: y and z of the player's own blasts halved once too often

`main/fireball.c` object_create_explosion_sub, line 233

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/fireball.c:235: spin force of an explosion: y and z of the player's own blasts halved once too often (only x was under the condition). The fix puts the three divisions in braces.

### S01. Reads Walls[-1] when a side has no wall

`main/fireball.c` door_is_openable_by_player, line 395

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid), row without a D1X number: main/fireball.c reads Walls[-1] when a side has no wall. The wall type was read before the test for wall_num == -1; the fix reads it after the test. BUGS.md has no ID for this row; S01 is made up.

### W02. object_create_egg returns an unset object number when nothing is contained

`main/fireball.c` object_create_egg, line 691

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/fireball.c:691: object_create_egg returns an unset object number when nothing is contained. The fix initialises objnum to -1.

### B22. Shift+F1 to F4 and Shift+F8 show stereo headset messages in a normal game

`main/game.c` ReadControls · source: D1X bugfix

Fixed by the commit "Remove VR headset and 3D glasses support".

BUGS.md section 3 lists it under "From the comparison with D1X" (open unless marked, to be picked one by one later): "Shift+F1 to F4 and Shift+F8 show stereo headset messages in a normal game (main/game.c:3651): done". MAP.md B22 (Main loop, HUD, original main/game.c:3651, D1X main/game.c:3749, confidence high): These keys change the stereo separation, balance and head tracking settings without checking that a headset mode is active (Shift+F5 to F7 do check), so an ordinary player only sees a meaningless message. Cosmetic. D1X removed the whole stereo block rather than fixing the check. Our tree: the stereo key block is gone from game.c, removed with the headset support.

### W10. new_mode unset for an unknown cockpit mode

`main/game.c` toggle_cockpit, line 730

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/game.c:758: new_mode unset for an unknown cockpit mode. The fix returns in a default case.

### H07. Game runs too fast above 150 frames per second

`main/game.c` calc_frame_time, line 1075 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H07: "Game runs too fast above 150 frames per second". MAP.md H07 "Game runs too fast above 150 frames per second" (Main loop, HUD, original main/game.c:1288, D1X main/game.c:1558, confidence high, checked): The original raises any frame time below 1/150 s to 1/150 s but does not wait, so on a machine drawing faster than that the game clock runs ahead of real time. Out of reach for most 1995 hardware at normal settings, certain on a modern one. D1X removes the lower limit and waits until 1/maxfps has passed. The Mac release has the same construction with a limit of 1/60 s. Our fix keeps the limit and waits (delay(1)) until at least 1/150 s has passed, so our tree has a 150 fps limit (see G13).

### W03. "CRUISE 0%" is drawn also when not cruising

`main/game.c` game_draw_hud_stuff, line 1339

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/game.c:1532: "CRUISE 0%" is drawn also when not cruising (only the position code was under "if (Cruise_speed > 0)"). The fix puts the gr_printf under the condition too.

### P01. Stray ';' after two for loops: reactor triggers of non-42-byte records read wrongly

`main/gamesave.c` load_game_data, line 1070

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found while porting: main/gamesave.c:1451, 1453: stray ";" after two for loops: reactor triggers of level files whose record is not 42 bytes long are read wrongly and one value is written past the array. The fix removes the two semicolons.

### W14. strncpy leaves a text unterminated when it fills the buffer

`main/gameseq.c`, line 801

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): gameseq, mission, newdemo: strncpy leaves a text unterminated when it fills the buffer (also scores.c, kconfig.c). Fixed in main/gameseq.c (callsign copies at lines 801, 830 and in RegisterPlayer), main/mission.c (build_mission_list, names that do not fit are skipped), main/newdemo.c (newdemo_stop_playback), main/scores.c (scores_maybe_add_player) and main/kconfig.c (kc_drawitem).

### P03. Pointer to history[-1] in the i-glasses head tracking filter

`main/iglasses.c` initHistory

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found while porting: main/iglasses.c:350: pointer to history[-1]. The fix points hRestart at history[0] and makes filterFIR wrap from the first entry to the last instead of stepping to history[-1]. The file no longer exists: it was removed later (commit "Remove VR headset and 3D glasses support").

### W06. Reads Iport->status while Iport is null

`main/iglasses.c` iglasses_init_tracking

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/iglasses.c:124: reads Iport->status while Iport is null (in the error message for a failed port open). The fix drops the argument. The file no longer exists (removed later by commit "Remove VR headset and 3D glasses support").

### W05. DOS version text printed with "%d.d" instead of "%d.%d"

`main/inferno.c` check_dos_version

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/inferno.c:895: the DOS version text is printed with "%d.d" instead of "%d.%d". Fixed; the function check_dos_version no longer exists in inferno.c (removed later by commit "Remove the DOS start-up checks").

### H04. Score table between levels can close at once because of an unset variable

`main/kmatrix.c` kmatrix_view, line 275 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H04: "Unset variable can close the score table at once". MAP.md H04 "Score table between levels can close at once because of an unset variable" (Network, original main/kmatrix.c:275 (unset), 319 (test), D1X main/kmatrix.c:308, confidence high): kmatrix_view passes the address of 'key' to the polling function, which writes it only when everyone is ready, and then tests key < -1. With a negative leftover value on the stack the score table closes after the first pass. Whether it happened with the Watcom build depends on stack contents and was not tested. The fix initialises key to 0.

### W17. Loops over the players to search the two team names, reads past team_name

`main/multi.c` multi_message_feedback, line 976

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/multi.c:982: loops over the players to search the two team names, reads past team_name. The fix loops over the 2 teams.

### W18. Player names copied into the 200 byte feedback_result without a bound

`main/multi.c` multi_message_feedback, line 998

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/multi.c:1004: player names are copied into the 200 byte feedback_result without a bound. The fix limits each name to CALLSIGN_LEN.

### H05. Uninitialised stack bytes are sent in end-of-level and refusal packets

`main/network.c` network_send_endlevel_sub, line 1135 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H05: "Sends uninitialised bytes in two packets". MAP.md H05 "Uninitialised stack bytes are sent in end-of-level and refusal packets" (Network, original main/network.c:1132 and 1074, D1X main/network.c:1285, confidence high): Only the sender's own row of the 8x8 kill table is filled, the remaining time is left unset for players no longer in the mine, and the refusal packet has no sender address. Receivers do not use these fields. D1X clears or fills them. The fix clears both packets with memset (network_send_endlevel_sub, network_dump_player at network.c:1074).

### S02. Slider text: sprintf from and into the same buffer, 4 times

`main/newmenu.c` draw_item, line 814

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid), row without a D1X number: main/newmenu.c builds the slider text with sprintf from and into the same buffer, 4 times (draw_item and newmenu_do3). The fix uses strcat. BUGS.md has no ID for this row; S02 is made up.

### W08. HMSendString returns nothing, modem.c uses the result

`main/nocomlib.c` HMSendString, line 97

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/nocomlib.c:112: HMSendString returns nothing, modem.c uses the result. The fix returns 1 (no modem).

### W12. best_side unset with broken level data

`main/physics.c` do_physics_align_object, line 319

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/physics.c:321: best_side unset with broken level data. The fix initialises it to -1 and returns when no side normal is usable.

### W19. strncpy leaves the name of a sound unterminated when it fills 12 bytes

`main/piggy.c` piggy_register_sound, line 480

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/piggy.c:531: strncpy leaves the name of a sound unterminated when it fills 12 bytes. The fix terminates it.

### H12. Pilot file opened with a name padded by spaces

`main/playsave.c` read_player_file, line 374 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H12: "Pilot file name padded with spaces". MAP.md H12 "Pilot file opened with a name padded by spaces" (Menus, controls, original main/playsave.c:374, D1X main/playsave.c:1235, confidence high, checked): read_player_file() builds the name with "%8s.plr", so a pilot called BOB is opened as "     BOB.plr" although it was written as "BOB.plr". The released DOS game loads its pilots, so DOS evidently drops the leading spaces (not tested here); on other systems every callsign shorter than 8 letters fails to load. The fix uses "%s.plr".

### H18. Builds without network support skip the wrong length in pilot files

`main/playsave.c` read_player_file, line 458 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H18: "Builds without NETWORK skip the wrong length". MAP.md H18 "Builds without network support skip the wrong length in pilot files" (Menus, controls, original main/playsave.c:458, D1X main/playsave.c:1325, confidence high): Without NETWORK the four taunt messages are skipped with 48*len instead of 4*len, so the control settings are read from past the end of the file. The released game was built with network support, so players never saw this. The fix skips 4*len.

### H09. Object sorting uses an inconsistent compare function

`main/render.c` build_object_lists, line 1439 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H09: "Object sorting with a compare function qsort cannot work with". MAP.md H09 "Object sorting uses an inconsistent compare function" (Main loop, HUD, original main/render.c:1514, D1X main/render.c:1590, confidence high, checked): The comparison puts shots and explosions in front of any object they overlap and otherwise sorts by distance, which can give contradictory results for three objects; Watcom's qsort tolerates that, others can read outside the list. D1X simply disabled the overlap rule, so in D1X a shot or explosion overlapping a robot can be drawn behind it, unlike in the original. For a port, keep the rule but use a sort that tolerates it, such as an insertion sort. The Mac release still has the original function. Our fix keeps the rule and replaces qsort with an insertion sort.

### H16. Unlimited string reads when parsing the song list

`main/songs.c` songs_init, line 76 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H16: "Unlimited string reads from the song list". MAP.md H16 "Unlimited string reads when parsing the song list" (Menus, controls, original main/songs.c:75, D1X main/songs.c:95, confidence high, checked): songs_init() reads three names per line with %s into 16-byte fields. A hand-edited descent.sng with a longer name overwrites the next fields or entries. Stock names fit. D1X limits each field to 15 characters. Our fix does the same (%15s).

### H17. Level music assumes the song list always holds 22 level songs

`main/songs.c` songs_play_level_song, line 100 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H17: "Always expects 22 level songs". MAP.md H17 "Level music assumes the song list always holds 22 level songs" (Menus, controls, original main/songs.c:99, D1X main/songs.c:101, confidence low): The song number is taken modulo a fixed 22. With a shorter descent.sng the original asks for an empty file name and later levels have no music; D1X cycles through the songs actually listed. I could not check whether any registered data set ships a short list, so it may never occur with stock data. D1X divides by zero instead if the list has only the five non-level songs. Our fix cycles through the listed level songs and keeps 22 when the list has no level song, so it does not divide by zero.

### H10. Exit sequence terrain lighting reads past the end of the height map

`main/terrain.c` get_pnt, line 445 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H10: "Reads past the end of the height map in the exit sequence". MAP.md H10 "Exit sequence terrain lighting reads past the end of the height map" (Main loop, HUD, original main/terrain.c:440, D1X main/terrain.c:447, confidence high, partly): The light table looks at neighbouring cells, so for the last row it reads up to one row beyond the allocated height data. Under DOS this only gives random heights at the edge, which can also shift the overall terrain brightness because minimum and maximum are taken from the same values; elsewhere it can crash. D1X clamps the row, and the column on the last row. Our fix clamps the same way in get_pnt.

### H15. Text file buffer has no terminator and can be overrun by one byte

`main/text.c` load_text, line 126 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H15: "Text buffer one byte short, no terminator". MAP.md H15 "Text file buffer has no terminator and can be overrun by one byte" (Menus, controls, original main/text.c:140, D1X main/text.c:139, confidence high, checked): load_text() allocates exactly the file length. For a plain descent.tex it also stores the end-of-file marker, one byte past the buffer when the file has no CR characters, and the search for the next line runs off the end if the last newline is missing. The shareware descent.txb files I checked end in a newline, so stock data does not trigger it. D1X allocates one more byte and terminates the text. Our fix does the same.

### S03. Overlapping strcpy when expanding escape sequences

`main/text.c` load_text, line 188

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid), row without a D1X number: main/text.c expands escape sequences with an overlapping strcpy(p+1,p+2). The fix uses memmove. BUGS.md has no ID for this row; S03 is made up.

### W16. bitmap_canv unset for an unknown Animating_bitmap_type

`main/titles.c` show_bitmap_frame, line 425

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): main/titles.c:441: bitmap_canv unset for an unknown Animating_bitmap_type. The fix returns in the default case.

### H14. Missing briefing picture calls printf with a null format string

`main/titles.c` load_briefing_screen, line 608 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H14: "printf with a null format string". MAP.md H14 "Missing briefing picture calls printf with a null format string" (Menus, controls, original main/titles.c:623, D1X main/titles.c:665, confidence high, checked): A debug line written as printf(0, ...) instead of mprintf((0, ...)) runs when a briefing PCX cannot be loaded. DOS prints whatever is at address 0; elsewhere it crashes. Only reachable with missing or broken data files. D1X commented it out. The fix turns it into mprintf((0, ...)).

### H13. Briefing file name without an extension writes through a null pointer

`main/titles.c` load_screen_text, line 958 · source: D1X bugfix

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 2 (faults of the original that DOS hid) row H13: "Briefing name without extension writes through a null pointer". MAP.md H13 "Briefing file name without an extension writes through a null pointer" (Menus, controls, original main/titles.c:971, D1X main/titles.c:1047, confidence high, checked): load_screen_text() cuts the name at strrchr(name,'.') without checking the result. A third-party .msn file may name its briefing without an extension; the original then stores a zero byte at address 0, which DOS lets pass and protected systems turn into a crash. The fix checks the pointer.

### W07. Memory statistic reads before the allocated block, so it is garbage

`mem/mem.c` mem_malloc, line 457

Fixed by the commit "Fix faults of the original which DOS hid".

BUGS.md section 3, found through compiler warnings (line numbers of the original files may be off by a few lines): mem/mem.c:462: reads before the allocated block, the statistic is garbage. The fix counts blocks instead of reading a size from in front of the block.

### A14. Textures drawn without light: the same 320 pixel span limit as A13

`texmap/tmap_lin.asm` asm_tmap_scanline_lin, line 64

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A14 (texmap/tmap_lin.asm:173): the same limit as A13 (a span wider than 320 pixels: DOS draws only its first 320 pixels, on Linux the int 3 there kills the program), for textures drawn without light. The fix sets num_iters to 640.

### A13. Cloaked object span wider than 320 pixels (640 modes): DOS darkens only the first 320

`texmap/tmapfade.asm` asm_tmap_scanline_shaded, line 47

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A13 (texmap/tmapfade.asm:127): a span of a cloaked object wider than 320 pixels (640 wide modes): DOS darkens only its first 320 pixels; on Linux the int 3 there kills the program. The fix sets num_iters to 640 so that spans as wide as the 640x480 mode are drawn.

### A05. vm_vec_scale2 with divisor 0 returns to a garbage address

`vecmat/vecmat.asm` vm_vec_scale2, line 393 · source: D1X bugfix

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A05 (vecmat/vecmat.asm:382) is the same bug as MAP.md B24 "Scaling a vector by a fraction with a zero divisor returns to a garbage address" (original vecmat/vecmat.asm:385, D1X maths/vecmata.asm:543, confidence medium, checked); BUGS.md: "B24 is A05". MAP.md B24: vm_vec_scale2 has a guard against a zero divisor, but the guard jumps past the two register pops, so the return address is wrong and the game crashes. The only in-game callers are object bumping (needs two objects of zero mass) and the wall hit test, so a player is unlikely to see it. D1X's assembly jumps to the right place. The Mac C version has no guard at all and divides by zero. The fix moves the label vmvs_out in front of the pops.

### A08. vm_vec_perp and vm_vec_normal never return for a difference of 0x80000000

`vecmat/vecmat.asm` check_vec, line 814

Fixed by the commit "Fix bugs of the PC assembly".

BUGS.md A08 (vecmat/vecmat.asm, vm_vec_perp): vm_vec_perp and vm_vec_normal never return for a difference of 0x80000000. The scaling loop in check_vec shifted the value with sar, which never clears the sign bit; the fix uses shr.

## Also found in the other ports

### C0400. Cloak 'about to end' redraw test is not wrap safe

`main/gauges.c` draw_gauges, line 2260 · wrong drawing · long session · source: [DXX-Rebirth 9d1a37444](https://github.com/dxx-rebirth/dxx-rebirth/commit/9d1a374447d2f84c4642a4c4da49609abd0d1183)

Already listed as: BUGS.md section 3, row main/game.c, GameTime.

Absolute comparison of GameTime with cloak_time+CLOAK_TIME_MAX-3 s; it misbehaves only at the 9.1 hour GameTime wrap. cloak_time is saved and restored together with GameTime, so loading a game does not add another cause.

### C0431. After the GameTime wrap the first held trigger press does not fire

`main/laser.c` do_laser_firing_player, line 1064 · minor · long session · source: [DXX-Rebirth 9d1a37444](https://github.com/dxx-rebirth/dxx-rebirth/commit/9d1a374447d2f84c4642a4c4da49609abd0d1183)

Already listed as: BUGS.md section 3: main/game.c, GameTime (9.1 hour overflow).

Part of the GameTime overflow (BUGS.md section 3, 'main/game.c, GameTime'). At the wrap Last_laser_fired_time and Next_laser_fire_time are large positive and GameTime negative, so the reset test fails and the loop does not run; while fire is held Last_laser_fired_time follows GameTime and the test keeps failing. Releasing fire for more than two frames and pressing again fires normally. GameTime going back on savegame load is handled: state.c:1042-1044 resets both times.

### C0569. Demo objects without recorded matrix get their orientation from stack garbage

`main/newdemo.c` nd_read_shortpos, line 1060 · wrong drawing · demo file · source: [DXX-Rebirth 2196bdae0](https://github.com/dxx-rebirth/dxx-rebirth/commit/2196bdae0d0f9cd7fe93dad97efadda63eb5747b)

Already listed as: BUGS.md section 3, 'Found while comparing demos': nd_read_shortpos does not read the orientation of the rod of a materialising robot.

shortpos sp is not cleared and bytemat is read only for polyobj/hostage/morph/camera objects, yet my_extract_shortpos builds orient from it for every object. Only VF_ROD vclips use orient when drawn (draw_object_tmap_rod), i.e. the materialising-robot glow, which is the known row. Addition: the fixup meant for that object (extract_orient_from_segment for VCLIP_MORPHING_ROBOT) can never run because it tests control_type before nd_read_object has read it (still 0 from the memset, CT_EXPLOSION is 2). A memset of sp alone would give a zero matrix and a rod of zero length; the fix is to move the test after the control_type switch in nd_read_object.

### C0608. Message box text formatted into a 300 byte stack buffer without a bound

`main/newmenu.c` nm_messagebox, line 1495 · crash or hang · not reachable · source: [DXX-Rebirth 2cd7748e9](https://github.com/dxx-rebirth/dxx-rebirth/commit/2cd7748e938ea566c6e7f955da849917d341c1de)

Already listed as: MAP.md D11.

MAP.md D11 already notes the unchecked vsprintf into nm_text[300] in nm_messagebox and nm_messagebox1 (lines 1495 and 1522 in our file) and that no original message comes near 300 characters. The candidates add nothing new; vsnprintf(nm_text, sizeof(nm_text), ...) is the repair if wanted.

### C0752. Briefing $C colour outside 1..2 reads past the two-entry colour tables

`main/titles.c` show_briefing_message, line 729 · wrong drawing · third-party levels or missions · source: [DXX-Rebirth 10c8ace1a](https://github.com/dxx-rebirth/dxx-rebirth/commit/10c8ace1a2ebc36055c7ea0848dfb5279d652491), [DXX-Rebirth 6f086dbf9](https://github.com/dxx-rebirth/dxx-rebirth/commit/6f086dbf90bf5aa26fba5ad7a65055302a7a4aa8), [Chocolate Descent d4b364e67](https://github.com/InsanityBringer/ChocolateDescent/commit/d4b364e6744d2cede2cac2e661855ff1f7931619)

Already listed as: MAP.md F81.

Known as F81 ("An add-on that uses the extra colours reads past the two-entry colour table"). Additions: $C0 also gives Current_color = -1 and reads Briefing_*_colors[-1]; the Assert is compiled out. The reads happen in show_char_delay() and flash_cursor(); with our layout they fetch neighbouring ints as palette indexes (wrong colours, no crash). Stock 1.5 briefing.txb, endreg.txb and ending.txb use only $C1 and $C2 (checked); choco says some other original briefings use higher numbers and emulates the DOS memory layout behind the arrays.

## 5. Not tested yet

- Real sound card, real mouse, real joystick
- Shareware data, network, m68k

## 6. Facts worth keeping

- Watcom packed all structures (no padding); the data files and the assembly depend on it.
- Watcom's rand() is 15 bits: x = x * 1103515245 + 12345, result (x >> 16) & 0x7fff.
- Patch v1.0 to 1.4a and then to 1.5. The direct 1.0 to 1.5 patch disables music from level 8 on.
  Correct sizes: descent.hog 6856701, descent.pig 4920305.
- Songs (.hmp) run at 120 ticks per second and loop from controller 110 to controller 111.
- The assembly in this repository is byte-exact to descentr.exe 1.5 (tools/verify-asm.sh). Not compared and removed:
  3d/horizon.asm, which is not in the exe, and texmap/tmap_fl1.asm, which is in the exe but only reached by the
  level editor's lighting mode.


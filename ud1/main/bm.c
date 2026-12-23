/*
THE COMPUTER CODE CONTAINED HEREIN IS THE SOLE PROPERTY OF PARALLAX
SOFTWARE CORPORATION ("PARALLAX").  PARALLAX, IN DISTRIBUTING THE CODE TO
END-USERS, AND SUBJECT TO ALL OF THE TERMS AND CONDITIONS HEREIN, GRANTS A
ROYALTY-FREE, PERPETUAL LICENSE TO SUCH END-USERS FOR USE BY SUCH END-USERS
IN USING, DISPLAYING,  AND CREATING DERIVATIVE WORKS THEREOF, SO LONG AS
SUCH USE, DISPLAY OR CREATION IS FOR NON-COMMERCIAL, ROYALTY OR REVENUE
FREE PURPOSES.  IN NO EVENT SHALL THE END-USER USE THE COMPUTER CODE
CONTAINED HEREIN FOR REVENUE-BEARING PURPOSES.  THE END-USER UNDERSTANDS
AND AGREES TO THE TERMS HEREIN AND ACCEPTS THE SAME BY USE OF THIS FILE.  
COPYRIGHT 1993-1998 PARALLAX SOFTWARE CORPORATION.  ALL RIGHTS RESERVED.
*/
/*
 * $Source: f:/miner/source/main/rcs/bm.c $
 * $Revision: 2.3 $
 * $Author: john $
 * $Date: 1995/03/14 16:22:04 $
 *
 * Bitmap and palette loading functions.
 *
 * $Log: bm.c $
 * Revision 2.3  1995/03/14  16:22:04  john
 * Added cdrom alternate directory stuff.
 * 
 * Revision 2.2  1995/03/07  16:51:48  john
 * Fixed robots not moving without edtiro bug.
 * 
 * Revision 2.1  1995/03/06  15:23:06  john
 * New screen techniques.
 * 
 * Revision 2.0  1995/02/27  11:27:05  john
 * New version 2.0, which has no anonymous unions, builds with
 * Watcom 10.0, and doesn't require parsing BITMAPS.TBL.
 * 
 * 
 */

#pragma off (unreferenced)
static char rcsid[] = "$Id: bm.c 2.3 1995/03/14 16:22:04 john Exp $";
#pragma on (unreferenced)

#include <stdio.h>
#include <stdlib.h>

#include "types.h"
#include "inferno.h"
#include "gr.h"
#include "bm.h"
#include "mem.h"
#include "cflib.h"
#include "mono.h"
#include "error.h"
#include "object.h"
#include "vclip.h"
#include "effects.h"
#include "polyobj.h"
#include "wall.h"
#include "textures.h"
#include "game.h"
#include "multi.h"
#include "iff.h"
#include "cfile.h"
#include "hostage.h"
#include "powerup.h"
#include "sounds.h"
#include "piggy.h"
#include "aistruct.h"
#include "robot.h"
#include "weapon.h"
#include "gauges.h"
#include "player.h"
#include "fuelcen.h"
#include "endlevel.h"
#include "cntrlcen.h"
#include "byteswap.h"

ubyte Sounds[MAX_SOUNDS];
ubyte AltSounds[MAX_SOUNDS];

int Num_total_object_types;

byte	ObjType[MAX_OBJTYPE];
byte	ObjId[MAX_OBJTYPE];
fix	ObjStrength[MAX_OBJTYPE];

//for each model, a model number for dying & dead variants, or -1 if none
int Dying_modelnums[MAX_POLYGON_MODELS];
int Dead_modelnums[MAX_POLYGON_MODELS];

//right now there's only one player ship, but we can have another by 
//adding an array and setting the pointer to the active ship.
player_ship only_player_ship,*Player_ship=&only_player_ship;

//----------------- Miscellaneous bitmap pointers ---------------
int					Num_cockpits = 0;
bitmap_index		cockpit_bitmap[N_COCKPIT_BITMAPS];

//---------------- Variables for wall textures ------------------
int 					Num_tmaps;
tmap_info 			TmapInfo[MAX_TEXTURES];

//---------------- Variables for object textures ----------------

int					First_multi_bitmap_num=-1;

bitmap_index		ObjBitmaps[MAX_OBJ_BITMAPS];
ushort				ObjBitmapPtrs[MAX_OBJ_BITMAPS];		// These point back into ObjBitmaps, since some are used twice.

//-----------------------------------------------------------------
// Initializes all bitmaps from BITMAPS.TBL file.
int bm_init()
{
	init_polygon_models();
	piggy_init();				// This calls bm_read_all
	piggy_read_sounds();
	digi_load_sounds();
	return 0;
}

static void swap_tmap_info(tmap_info *t)
{
	t->lighting = INTEL_INT(t->lighting);
	t->damage = INTEL_INT(t->damage);
	t->eclip_num = INTEL_INT(t->eclip_num);
}

static void swap_vclip(vclip *vc)
{
	vc->play_time = INTEL_INT(vc->play_time);
	vc->num_frames = INTEL_INT(vc->num_frames);
	vc->frame_time = INTEL_INT(vc->frame_time);
	vc->flags = INTEL_INT(vc->flags);
	vc->sound_num = INTEL_SHORT(vc->sound_num);
	swap_shorts(vc->frames,VCLIP_MAX_FRAMES);
	vc->light_value = INTEL_INT(vc->light_value);
}

static void swap_eclip(eclip *ec)
{
	swap_vclip(&ec->vc);
	ec->time_left = INTEL_INT(ec->time_left);
	ec->frame_count = INTEL_INT(ec->frame_count);
	ec->changing_wall_texture = INTEL_SHORT(ec->changing_wall_texture);
	ec->changing_object_texture = INTEL_SHORT(ec->changing_object_texture);
	ec->flags = INTEL_INT(ec->flags);
	ec->crit_clip = INTEL_INT(ec->crit_clip);
	ec->dest_bm_num = INTEL_INT(ec->dest_bm_num);
	ec->dest_vclip = INTEL_INT(ec->dest_vclip);
	ec->dest_eclip = INTEL_INT(ec->dest_eclip);
	ec->dest_size = INTEL_INT(ec->dest_size);
	ec->sound_num = INTEL_INT(ec->sound_num);
	ec->segnum = INTEL_INT(ec->segnum);
	ec->sidenum = INTEL_INT(ec->sidenum);
}

static void swap_wclip(wclip *wc)
{
	wc->play_time = INTEL_INT(wc->play_time);
	wc->num_frames = INTEL_SHORT(wc->num_frames);
	swap_shorts(wc->frames,MAX_CLIP_FRAMES);
	wc->open_sound = INTEL_SHORT(wc->open_sound);
	wc->close_sound = INTEL_SHORT(wc->close_sound);
	wc->flags = INTEL_SHORT(wc->flags);
}

static void swap_robot_info(robot_info *r)
{
	r->model_num = INTEL_INT(r->model_num);
	r->n_guns = INTEL_INT(r->n_guns);
	swap_vectors(r->gun_points,MAX_GUNS);
	r->exp1_vclip_num = INTEL_SHORT(r->exp1_vclip_num);
	r->exp1_sound_num = INTEL_SHORT(r->exp1_sound_num);
	r->exp2_vclip_num = INTEL_SHORT(r->exp2_vclip_num);
	r->exp2_sound_num = INTEL_SHORT(r->exp2_sound_num);
	r->weapon_type = INTEL_SHORT(r->weapon_type);
	r->score_value = INTEL_INT(r->score_value);
	r->lighting = INTEL_INT(r->lighting);
	r->strength = INTEL_INT(r->strength);
	r->mass = INTEL_INT(r->mass);
	r->drag = INTEL_INT(r->drag);
	swap_ints(r->field_of_view,NDL);
	swap_ints(r->firing_wait,NDL);
	swap_ints(r->turn_time,NDL);
	swap_ints(r->fire_power,NDL);
	swap_ints(r->shield,NDL);
	swap_ints(r->max_speed,NDL);
	swap_ints(r->circle_distance,NDL);
	swap_shorts(r->anim_states,sizeof(r->anim_states)/sizeof(short));
	r->always_0xabcd = INTEL_INT(r->always_0xabcd);
}

static void swap_weapon_info(weapon_info *w)
{
	w->flash_sound = INTEL_SHORT(w->flash_sound);
	w->robot_hit_sound = INTEL_SHORT(w->robot_hit_sound);
	w->wall_hit_sound = INTEL_SHORT(w->wall_hit_sound);
	w->energy_usage = INTEL_INT(w->energy_usage);
	w->fire_wait = INTEL_INT(w->fire_wait);
	w->bitmap.index = INTEL_SHORT(w->bitmap.index);
	w->blob_size = INTEL_INT(w->blob_size);
	w->flash_size = INTEL_INT(w->flash_size);
	w->impact_size = INTEL_INT(w->impact_size);
	swap_ints(w->strength,NDL);
	swap_ints(w->speed,NDL);
	w->mass = INTEL_INT(w->mass);
	w->drag = INTEL_INT(w->drag);
	w->thrust = INTEL_INT(w->thrust);
	w->po_len_to_width_ratio = INTEL_INT(w->po_len_to_width_ratio);
	w->light = INTEL_INT(w->light);
	w->lifetime = INTEL_INT(w->lifetime);
	w->damage_radius = INTEL_INT(w->damage_radius);
	w->picture.index = INTEL_SHORT(w->picture.index);
}

static void swap_powerup_type_info(powerup_type_info *p)
{
	p->vclip_num = INTEL_INT(p->vclip_num);
	p->hit_sound = INTEL_INT(p->hit_sound);
	p->size = INTEL_INT(p->size);
	p->light = INTEL_INT(p->light);
}

static void swap_polymodel(polymodel *pm)
{
	pm->n_models = INTEL_INT(pm->n_models);
	pm->model_data_size = INTEL_INT(pm->model_data_size);
	swap_ints(pm->submodel_ptrs,MAX_SUBMODELS);
	swap_vectors(pm->submodel_offsets,MAX_SUBMODELS);
	swap_vectors(pm->submodel_norms,MAX_SUBMODELS);
	swap_vectors(pm->submodel_pnts,MAX_SUBMODELS);
	swap_ints(pm->submodel_rads,MAX_SUBMODELS);
	swap_vectors(pm->submodel_mins,MAX_SUBMODELS);
	swap_vectors(pm->submodel_maxs,MAX_SUBMODELS);
	swap_vectors(&pm->mins,1);
	swap_vectors(&pm->maxs,1);
	pm->rad = INTEL_INT(pm->rad);
	pm->first_texture = INTEL_SHORT(pm->first_texture);
}

static void swap_player_ship(player_ship *ps)
{
	ps->model_num = INTEL_INT(ps->model_num);
	ps->expl_vclip_num = INTEL_INT(ps->expl_vclip_num);
	ps->mass = INTEL_INT(ps->mass);
	ps->drag = INTEL_INT(ps->drag);
	ps->max_thrust = INTEL_INT(ps->max_thrust);
	ps->reverse_thrust = INTEL_INT(ps->reverse_thrust);
	ps->brakes = INTEL_INT(ps->brakes);
	ps->wiggle = INTEL_INT(ps->wiggle);
	ps->max_rotthrust = INTEL_INT(ps->max_rotthrust);
	swap_vectors(ps->gun_points,N_PLAYER_GUNS);
}

void bm_read_all(CFILE * fp)
{
	int i;

	cfread( &NumTextures, sizeof(int), 1, fp );
	NumTextures = INTEL_INT(NumTextures);
	cfread( Textures, sizeof(bitmap_index), MAX_TEXTURES, fp );
	swap_shorts(Textures,MAX_TEXTURES);
	cfread( TmapInfo, sizeof(tmap_info), MAX_TEXTURES, fp );
	for (i=0; i<MAX_TEXTURES; i++ )
		swap_tmap_info(&TmapInfo[i]);
	
	cfread( Sounds, sizeof(ubyte), MAX_SOUNDS, fp );
	cfread( AltSounds, sizeof(ubyte), MAX_SOUNDS, fp );

	cfread( &Num_vclips, sizeof(int), 1, fp );
	Num_vclips = INTEL_INT(Num_vclips);
	cfread( Vclip, sizeof(vclip), VCLIP_MAXNUM, fp );
	for (i=0; i<VCLIP_MAXNUM; i++ )
		swap_vclip(&Vclip[i]);

	cfread( &Num_effects, sizeof(int), 1, fp );
	Num_effects = INTEL_INT(Num_effects);
	cfread( Effects, sizeof(eclip), MAX_EFFECTS, fp );
	for (i=0; i<MAX_EFFECTS; i++ )
		swap_eclip(&Effects[i]);

	for (i=0; i<MAX_TEXTURES; i++)
		if (TmapInfo[i].eclip_num < -1 || TmapInfo[i].eclip_num >= MAX_EFFECTS)
			TmapInfo[i].eclip_num = -1;
	for (i=0; i<MAX_EFFECTS; i++)
		if (Effects[i].dest_eclip < -1 || Effects[i].dest_eclip >= MAX_EFFECTS)
			Effects[i].dest_eclip = -1;

	cfread( &Num_wall_anims, sizeof(int), 1, fp );
	Num_wall_anims = INTEL_INT(Num_wall_anims);
	cfread( WallAnims, sizeof(wclip), MAX_WALL_ANIMS, fp );
	for (i=0; i<MAX_WALL_ANIMS; i++ )
		swap_wclip(&WallAnims[i]);

	cfread( &N_robot_types, sizeof(int), 1, fp );
	N_robot_types = INTEL_INT(N_robot_types);
	cfread( Robot_info, sizeof(robot_info), MAX_ROBOT_TYPES, fp );
	for (i=0; i<MAX_ROBOT_TYPES; i++ )
		swap_robot_info(&Robot_info[i]);

	cfread( &N_robot_joints, sizeof(int), 1, fp );
	N_robot_joints = INTEL_INT(N_robot_joints);
	cfread( Robot_joints, sizeof(jointpos), MAX_ROBOT_JOINTS, fp );
	swap_shorts(Robot_joints,MAX_ROBOT_JOINTS*sizeof(jointpos)/sizeof(short));

	cfread( &N_weapon_types, sizeof(int), 1, fp );
	N_weapon_types = INTEL_INT(N_weapon_types);
	cfread( Weapon_info, sizeof(weapon_info), MAX_WEAPON_TYPES, fp );
	for (i=0; i<MAX_WEAPON_TYPES; i++ )
		swap_weapon_info(&Weapon_info[i]);

	cfread( &N_powerup_types, sizeof(int), 1, fp );
	N_powerup_types = INTEL_INT(N_powerup_types);
	cfread( Powerup_info, sizeof(powerup_type_info), MAX_POWERUP_TYPES, fp );
	for (i=0; i<MAX_POWERUP_TYPES; i++ )
		swap_powerup_type_info(&Powerup_info[i]);
	
	cfread( &N_polygon_models, sizeof(int), 1, fp );
	N_polygon_models = INTEL_INT(N_polygon_models);
	if (N_polygon_models < 0 || N_polygon_models > MAX_POLYGON_MODELS)
		Error("Too many polygon models in piggy file: %d\n", N_polygon_models);
	cfread( Polygon_models, sizeof(polymodel), N_polygon_models, fp );
	for (i=0; i<N_polygon_models; i++ )
		swap_polymodel(&Polygon_models[i]);

	for (i=0; i<N_polygon_models; i++ )	{
		Polygon_models[i].model_data = malloc(Polygon_models[i].model_data_size);
		if (Polygon_models[i].model_data == NULL)
			Error("Not enough memory for polygon model %d\n", i);
		cfread( Polygon_models[i].model_data, sizeof(ubyte), Polygon_models[i].model_data_size, fp );
		swap_polygon_model_data(Polygon_models[i].model_data,Polygon_models[i].model_data_size);
		if (!polygon_model_ok(&Polygon_models[i]))
			Error("Polygon model %d in piggy file is damaged\n", i);
	}

	cfread( Gauges, sizeof(bitmap_index), MAX_GAUGE_BMS, fp );
	swap_shorts(Gauges,MAX_GAUGE_BMS);

	cfread( Dying_modelnums, sizeof(int), MAX_POLYGON_MODELS, fp );
	swap_ints(Dying_modelnums,MAX_POLYGON_MODELS);
	cfread( Dead_modelnums, sizeof(int), MAX_POLYGON_MODELS, fp );
	swap_ints(Dead_modelnums,MAX_POLYGON_MODELS);

	cfread( ObjBitmaps, sizeof(bitmap_index), MAX_OBJ_BITMAPS, fp );
	swap_shorts(ObjBitmaps,MAX_OBJ_BITMAPS);
	cfread( ObjBitmapPtrs, sizeof(ushort), MAX_OBJ_BITMAPS, fp );
	swap_shorts(ObjBitmapPtrs,MAX_OBJ_BITMAPS);

	cfread( &only_player_ship, sizeof(player_ship), 1, fp );
	swap_player_ship(&only_player_ship);

	cfread( &Num_cockpits, sizeof(int), 1, fp );
	Num_cockpits = INTEL_INT(Num_cockpits);
	cfread( cockpit_bitmap, sizeof(bitmap_index), N_COCKPIT_BITMAPS, fp );
	swap_shorts(cockpit_bitmap,N_COCKPIT_BITMAPS);

	cfread( Sounds, sizeof(ubyte), MAX_SOUNDS, fp );
	cfread( AltSounds, sizeof(ubyte), MAX_SOUNDS, fp );

	cfread( &Num_total_object_types, sizeof(int), 1, fp );
	Num_total_object_types = INTEL_INT(Num_total_object_types);
	cfread( ObjType, sizeof(byte), MAX_OBJTYPE, fp );
	cfread( ObjId, sizeof(byte), MAX_OBJTYPE, fp );
	cfread( ObjStrength, sizeof(fix), MAX_OBJTYPE, fp );
	swap_ints(ObjStrength,MAX_OBJTYPE);

	cfread( &First_multi_bitmap_num, sizeof(int), 1, fp );
	First_multi_bitmap_num = INTEL_INT(First_multi_bitmap_num);

	cfread( &N_controlcen_guns, sizeof(int), 1, fp );
	N_controlcen_guns = INTEL_INT(N_controlcen_guns);
	if (N_controlcen_guns < 0 || N_controlcen_guns > MAX_CONTROLCEN_GUNS)
		Error("Too many control center guns in piggy file: %d\n", N_controlcen_guns);
	cfread( controlcen_gun_points, sizeof(vms_vector), MAX_CONTROLCEN_GUNS, fp );
	swap_vectors(controlcen_gun_points,MAX_CONTROLCEN_GUNS);
	cfread( controlcen_gun_dirs, sizeof(vms_vector), MAX_CONTROLCEN_GUNS, fp );
	swap_vectors(controlcen_gun_dirs,MAX_CONTROLCEN_GUNS);
	cfread( &exit_modelnum, sizeof(int), 1, fp );
	exit_modelnum = INTEL_INT(exit_modelnum);
	cfread( &destroyed_exit_modelnum, sizeof(int), 1, fp );
	destroyed_exit_modelnum = INTEL_INT(destroyed_exit_modelnum);
}



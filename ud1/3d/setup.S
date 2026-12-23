| Source for setup,close,start & end frame routines
| Translated from 3d/setup.asm.

#include "3d_m68k.inc"

	.text

	.globl	g3_init,g3_start_frame,g3_end_frame

|I don't what these are supposed to do, but here they are.

|Nothing to set up: the divisions are checked for overflow before they are done.
g3_init:
	rts


|start rendering a frame. sets up window vars
g3_start_frame:
	move.l	%d3,-(%sp)

	move.l	grd_curcanv,%a0

	moveq	#15,%d2
	moveq	#0,%d0
	move.w	cv_bitmap+bm_w(%a0),%d0
	move.l	%d0,Canvas_width	|store width
	lsl.l	%d2,%d0			|get fixed-point width/2
	move.l	%d0,Canv_w2

	moveq	#0,%d1
	move.w	cv_bitmap+bm_h(%a0),%d1
	move.l	%d1,Canvas_height	|store height
	lsl.l	%d2,%d1			|get fixed-point height/2
	move.l	%d1,Canv_h2

|compute aspect ratio for this canvas
	move.l	grd_curscreen,%a0
	move.l	sc_aspect(%a0),%d0	|get pixel ratio
	move.l	Canvas_height,%d1	|figure in window size
	move.l	Canvas_width,%d2
	fixmuldiv %d0,%d1,%d2,%d3

	lea	Window_scale,%a0
	move.l	#f1_0,%d1
	cmp.l	%d1,%d0		| > 1?
	bgt.s	scale_y
	move.l	%d0,v_x(%a0)
	move.l	%d1,v_y(%a0)
	bra.s	got_win_scale
scale_y:
	move.l	%d1,v_x(%a0)
	move.l	%d1,%d2
	fixdiv	%d2,%d0,%d3
	move.l	%d2,v_y(%a0)
got_win_scale:
	move.l	%d1,v_z(%a0)	|always 1

	move.l	(%sp)+,%d3
	jmp	init_interface_vars_to_assembler

|this doesn't do anything, but is here for completeness
g3_end_frame:
	rts

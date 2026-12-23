| Source for drawing routines
| Translated from 3d/draw.asm.

#include "3d_m68k.inc"

	.bss
	.balign	4

tempv:	.skip	sizeof_vms_vector

	.data
	.balign	4

tmap_drawer_ptr:	.long	draw_tmap
flat_drawer_ptr:	.long	gr_upoly_tmap
line_drawer_ptr:	.long	gr_line

clipping_line:	.byte	0	|set while drawing a clipped line


	.text

	.globl	g3_set_special_render,g3_draw_line,g3_check_normal_facing
	.globl	g3_check_and_draw_poly,g3_check_and_draw_tmap
	.globl	g3_draw_poly,g3_draw_tmap,g3_draw_sphere

	.balign	4

|specifies new routines to call to draw polygons
|takes a0=ptr to tmap routine, a1=ptr to flat routine, 4(sp)=line rtn
g3_set_special_render:
	move.l	%a0,%d0
	bne.s	got_tmap_ptr
	lea	draw_tmap,%a0
got_tmap_ptr:
	move.l	%a0,tmap_drawer_ptr

	move.l	%a1,%d0
	bne.s	got_flat_ptr
	lea	gr_upoly_tmap,%a1
got_flat_ptr:
	move.l	%a1,flat_drawer_ptr

	move.l	4(%sp),%d0
	bne.s	got_line_ptr
	move.l	#gr_line,%d0
got_line_ptr:
	move.l	%d0,line_drawer_ptr

	rts


|takes pointers to points. a0,a1 = point pointers
|returns d0=0 if not drawn, 1 if both points are on screen, else the value from the line drawer
g3_draw_line:
	move.b	p3_codes(%a0),%d0
	move.b	p3_codes(%a1),%d1

|check codes for reject, clip, or no clip

	move.b	%d0,%d2
	and.b	%d1,%d2		|check codes_and
	bne.s	no_draw_line	|both off same side

	or.b	%d1,%d0		|d0=codes_or
	bmi	must_clip_line	|neg z means must clip

	movem.l	%d3/%a2-%a3,-(%sp)
	move.l	%a0,%a2
	move.l	%a1,%a3
	move.b	%d0,%d3

	btst	#0,p3_flags(%a2)	|PF_PROJECTED
	bne.s	p0_projected
	jsr	g3_project_point
p0_projected:
	btst	#1,p3_flags(%a2)	|PF_OVERFLOW
	bne.s	line_overflow

	btst	#0,p3_flags(%a3)	|PF_PROJECTED
	bne.s	p1_projected
	move.l	%a3,%a0
	jsr	g3_project_point
p1_projected:
	btst	#1,p3_flags(%a3)	|PF_OVERFLOW
	bne.s	line_overflow

	move.l	p3_sx(%a2),%d0
	move.l	p3_sy(%a2),%d1
	move.l	p3_sx(%a3),%d2
	move.l	p3_sy(%a3),-(%sp)

|call line drawer
	move.l	line_drawer_ptr,%a0
	jsr	(%a0)
	addq.l	#4,%sp

	tst.b	%d3		|check codes or
	bne.s	1f		|return value from gr_line
	moveq	#1,%d0		|definitely drew
1:	movem.l	(%sp)+,%d3/%a2-%a3
	rts

|both points off same side, no do draw
no_draw_line:
	moveq	#0,%d0		|not drawn
	rts

line_overflow:
	move.b	%d3,%d0
	move.l	%a2,%a0
	move.l	%a3,%a1
	movem.l	(%sp)+,%d3/%a2-%a3

|jumped here from out of g3_draw_line. a0,a1=points, d0=codes_or
must_clip_line:
	tst.b	clipping_line	|line already clipped?
	bne.s	no_draw_line
	jsr	clip_line	|do the 3d clip
	movem.l	%d3/%a2-%a3,-(%sp)
	move.l	%a0,%a2
	move.l	%a1,%a3
	addq.b	#1,clipping_line
	bsr	g3_draw_line	|try draw again
	subq.b	#1,clipping_line
	move.l	%d0,%d3

|free up temp points
	btst	#2,p3_flags(%a2)	|PF_TEMP_POINT
	beq.s	not_temp_p0
	move.l	%a2,%a0
	jsr	free_temp_point
not_temp_p0:
	btst	#2,p3_flags(%a3)
	beq.s	not_temp_p1
	move.l	%a3,%a0
	jsr	free_temp_point
not_temp_p1:
	move.l	%d3,%d0		|ret code set from g3_draw_line
	movem.l	(%sp)+,%d3/%a2-%a3
	rts


|returns true if a plane is facing the viewer. takes the unrotated surface
|normal of the plane, and a point on it.  The normal need not be normalized
|takes a0=vector (unrotated point), a1=normal.
|returns d0=true if facing
|
|The dot product is a sum of three products, and the plane faces if it is at least 1.0 in 32.32.
|As a single it is compared like an integer; from 2^63 on the sum of the original wraps.
g3_check_normal_facing:
	lea	-16(%sp),%sp
	move.l	View_position+v_x,%d0
	sub.l	(%a0)+,%d0
	move.l	%d0,v_x(%sp)
	fmove.l	v_x(%sp),%fp0
	move.l	View_position+v_y,%d1
	sub.l	(%a0)+,%d1
	fmul.l	(%a1),%fp0
	move.l	%d1,v_y(%sp)
	fmove.l	v_y(%sp),%fp1
	move.l	View_position+v_z,%d0
	sub.l	(%a0),%d0
	fmul.l	v_y(%a1),%fp1
	move.l	%d0,v_z(%sp)
	fadd.x	%fp1,%fp0
	fmove.l	v_z(%sp),%fp1
	fmul.l	v_z(%a1),%fp1
	fadd.x	%fp1,%fp0
	fmove.s	%fp0,12(%sp)
	move.l	12(%sp),%d1
	moveq	#1,%d0
	move.l	%d1,%d2
	sub.l	#0x47800000,%d2		|65536.0
	cmp.l	#0x5f000000-0x47800000,%d2
	bcs.s	1f
	moveq	#0,%d0
	add.l	%d1,%d1			|without the sign
	cmp.l	#0x5f000000<<1,%d1	|2^63
	bcc.s	facing_big
1:	lea	16(%sp),%sp
	rts

facing_big:
	move.l	%sp,%a0
	jsr	vm_vec_dotprod
	tst.l	%d0		|check sign
	sgt	%d0		|true if positive
	neg.b	%d0
	lea	16(%sp),%sp
	rts

|see if face is visible and draw if it is.
|takes d0=nv, a0=point list, a1=normal, 4(sp)=point.
|normal can be NULL, which will for compution here (which will be slow).
|returns d0=-1 if not facing, else 0
g3_check_and_draw_poly:
	movem.l	%d0/%a0,-(%sp)
	move.l	%a1,%d1		|normal passed?
	beq.s	1f		|..nope
	move.l	12(%sp),%a0
	bsr	g3_check_normal_facing
	bra.s	2f
1:	bsr.s	compute_normal
2:	tst.b	%d0
	movem.l	(%sp)+,%d0/%a0
	bne	g3_draw_poly
	moveq	#-1,%d0
	rts

|takes d0=nv, a0=point list, a1=uvl list, 4(sp)=bitmap, 8(sp)=normal, 12(sp)=point
|returns d0=-1 if not facing, else as g3_draw_tmap
g3_check_and_draw_tmap:
	movem.l	%d0/%a0-%a1,-(%sp)
	move.l	20(%sp),%d1	|normal passed?
	beq.s	1f		|..nope
	move.l	%d1,%a1
	move.l	24(%sp),%a0
	bsr	g3_check_normal_facing
	bra.s	2f
1:	bsr.s	compute_normal
2:	tst.b	%d0
	movem.l	(%sp)+,%d0/%a0-%a1
	bne	g3_draw_tmap
	moveq	#-1,%d0
	rts


|normal not specified, so must compute
|takes a0=list of points. returns d0=true if facing
compute_normal:

|get three points (rotated) and compute normal

	move.l	%a2,-(%sp)
	move.l	(%a0)+,%a1	|get point
	move.l	(%a0)+,%a2	|get point
	move.l	(%a0),-(%sp)	|get point
	move.l	%a2,-(%sp)
	lea	tempv,%a0
	jsr	vm_vec_perp	|get normal
	addq.l	#8,%sp
	lea	tempv,%a0
	move.l	%a2,%a1
	jsr	vm_vec_dotprod
	move.l	(%sp)+,%a2

	tst.l	%d0		|check result
	smi	%d0		|true if facing
	rts


|draw a flat-shaded face.  returns true if drew
|takes d0=nv, a0=list of pointers to points
|returns d0=0 if called 2d, 1 if all points off screen
g3_draw_poly:
	movem.l	%d3-%d4/%a2-%a4,-(%sp)

	lea	Vbuf0,%a2	|list of ptrs
	move.l	%d0,%d3
	moveq	#0,%d1		|init codes
	moveq	#-1,%d2

codes_loop:
	move.l	(%a0)+,%a1	|get point number
	move.l	%a1,(%a2)+	|store in ptr array

	and.b	p3_codes(%a1),%d2	|update codes_and
	or.b	p3_codes(%a1),%d1	|update codes_or

	subq.l	#1,%d0		|done?
	bne.s	codes_loop	|..nope

	tst.b	%d2		|check codes_and
	bne.s	face_off_screen	|not visible at all

	lea	Vbuf0,%a2
	tst.b	%d1		|how about codes_or
	bne.s	must_clip_face	|non-zero means must clip

	bsr.s	draw_poly_2d
	movem.l	(%sp)+,%d3-%d4/%a2-%a4
	rts

|all the way off screen. return
face_off_screen:
	moveq	#1,%d0		|no draw
	movem.l	(%sp)+,%d3-%d4/%a2-%a4
	rts

|we require a 3d clip
must_clip_face:
	move.l	%a2,%a0		|src
	lea	Vbuf1,%a1	|dest
	move.l	%d3,%d0
	jsr	clip_polygon	|count in d0

	move.l	%d0,%d3		|clipped away?
	beq.s	face_off_screen
	move.l	%a0,%a2		|new list in a2
	moveq	#1,%d0
	tst.b	%d2		|check codes_and
	bne.s	clipped_away
	tst.b	%d1		|check codes or
	bmi.s	clipped_away	|some points still behind eye

	bsr.s	draw_poly_2d
clipped_away:
	bsr	free_temp_points
	movem.l	(%sp)+,%d3-%d4/%a2-%a4
	rts

|draws the face with d3 points in the list a2
|returns d0=0, or 1 if a point can't be projected. changes d1 d2 d4 a0 a1 a3 a4
draw_poly_2d:

|now make list of 2d coords (& check for overflow)

	move.l	%a2,%a3
	move.l	%d3,%d4
	lea	Vertex_list,%a4

coords_loop:
	move.l	(%a3)+,%a0	|a0 = point
	btst	#0,p3_flags(%a0)	|PF_PROJECTED
	bne.s	pnt_projected
	jsr	g3_project_point
pnt_projected:
	btst	#1,p3_flags(%a0)	|PF_OVERFLOW
	bne.s	poly_overflow
	move.l	p3_sx(%a0),(%a4)+
	move.l	p3_sy(%a0),(%a4)+

	subq.l	#1,%d4
	bne.s	coords_loop

	move.l	%d3,%d0		|d0=nverts
	lea	Vertex_list,%a0	|a0=vertslist
	move.l	flat_drawer_ptr,%a1
	jsr	(%a1)

	moveq	#0,%d0		|say it drew
	rts

poly_overflow:
	moveq	#1,%d0		|can't project, so draw nothing
	rts


|frees the temp points in the list a2 with d3 points. keeps d0
free_temp_points:
	move.l	%d0,-(%sp)
free_loop:
	move.l	(%a2)+,%a0	|get point
	btst	#2,p3_flags(%a0)	|PF_TEMP_POINT
	beq.s	not_temp
	jsr	free_temp_point
not_temp:
	subq.l	#1,%d3
	bne.s	free_loop

	move.l	(%sp)+,%d0	|get ret codes back
	rts


|draw a texture-mapped face.  returns true if drew
|takes d0=nv, a0=point list, a1=uvl_list, 4(sp)=bitmap
|returns d0=0 if called 2d, 1 if all points off screen
g3_draw_tmap:
	movem.l	%d3-%d6/%a2-%a4,-(%sp)

	lea	Vbuf0,%a2	|list of ptrs
	move.l	%d0,%d3
	moveq	#0,%d1		|init codes
	moveq	#-1,%d2

|loop to check codes, make list of point ptrs, and copy uvl's into points
t_codes_loop:
	move.l	(%a0)+,%a3	|get point number
	move.l	(%a1)+,%d4	|get u
	move.l	(%a1)+,%d5	|get v
	move.l	%a3,(%a2)+	|store in ptr array

	and.b	p3_codes(%a3),%d2	|update codes_and
	or.b	p3_codes(%a3),%d1	|update codes_or

	move.l	(%a1)+,%d6	|get l
	move.l	%d4,p3_u(%a3)
	move.l	%d5,p3_v(%a3)
	move.l	%d6,p3_l(%a3)
	or.b	#PF_UVS+PF_LVS,p3_flags(%a3)	|this point's got em

	subq.l	#1,%d0
	bne.s	t_codes_loop	|..nope

	tst.b	%d2		|check codes_and
	bne.s	t_face_off_screen	|not visible at all

	lea	Vbuf0,%a2
	move.l	32(%sp),%a4	|bitmap ptr
	tst.b	%d1		|how about codes_or
	bne.s	t_must_clip_face	|non-zero means must clip

	bsr.s	draw_tmap_2d
	movem.l	(%sp)+,%d3-%d6/%a2-%a4
	rts

|all the way off screen. return
t_face_off_screen:
	moveq	#1,%d0		|no draw
	movem.l	(%sp)+,%d3-%d6/%a2-%a4
	rts

|we require a 3d clip
t_must_clip_face:
	move.l	%a2,%a0		|src
	lea	Vbuf1,%a1	|dest
	move.l	%d3,%d0
	jsr	clip_polygon	|count in d0

	move.l	%d0,%d3		|clipped away?
	beq.s	t_face_off_screen
	move.l	%a0,%a2		|new list in a2
	moveq	#1,%d0
	tst.b	%d2		|check codes_and
	bne.s	t_clipped_away
	tst.b	%d1		|check codes or
	bmi.s	t_clipped_away	|some points still behind eye

	bsr.s	draw_tmap_2d
t_clipped_away:
	bsr	free_temp_points
	movem.l	(%sp)+,%d3-%d6/%a2-%a4
	rts

|draws the face with d3 points in the list a2, bitmap a4
|returns d0=0, or 1 if a point can't be projected. changes d1 d2 d4 a0 a1 a3
draw_tmap_2d:

|make sure all points projected
	move.l	%a2,%a3
	move.l	%d3,%d4

t_proj_loop:
	move.l	(%a3)+,%a0	|a0 = point
	btst	#0,p3_flags(%a0)	|PF_PROJECTED
	bne.s	t_pnt_projected
	jsr	g3_project_point
t_pnt_projected:
	btst	#1,p3_flags(%a0)	|PF_OVERFLOW
	bne.s	tmap_overflow

	subq.l	#1,%d4
	bne.s	t_proj_loop

|now call the texture mapper
	move.l	%a4,%a0		|a0=bitmap ptr
	move.l	%d3,%d0		|d0=count
	move.l	%a2,%a1		|a1=points
	move.l	tmap_drawer_ptr,%a3
	jsr	(%a3)
	moveq	#0,%d0		|say it drew
	rts

tmap_overflow:
	moveq	#1,%d0		|no draw
	rts


|draw a sortof-sphere. takes a0=point, d0=radius
|returns the value of gr_disk, 0 if not drawn
g3_draw_sphere:
	tst.b	p3_codes(%a0)	|CC_BEHIND
	bmi.s	reject_sphere

	movem.l	%d3-%d4/%a2,-(%sp)
	subq.l	#4,%sp
	move.l	%a0,%a2
	move.l	%d0,%d3

	btst	#0,p3_flags(%a0)	|PF_PROJECTED
	bne.s	sphere_p_projected
	jsr	g3_project_point
sphere_p_projected:
	btst	#1,p3_flags(%a2)	|PF_OVERFLOW
	bne.s	sphere_overflow

|calc radius.  since disk doesn't take width & height, let's just
|say the the radius is the width

	moveq	#16,%d4
	move.l	Matrix_scale+v_x,%d0
	fixmul	%d3,%d0,%d1,%d2,%d4
	move.l	%sp,%a0
	move.l	%d3,%d0
	move.l	Canv_w2,%d1
	move.l	p3_z(%a2),%d2
	jsr	checkmuldiv
	tst.l	%d0
	beq.s	sphere_overflow

	move.l	p3_sx(%a2),%d0
	move.l	p3_sy(%a2),%d1
	move.l	(%sp),%d2
	jsr	gr_disk
	bra.s	1f

sphere_overflow:
	moveq	#0,%d0
1:	addq.l	#4,%sp
	movem.l	(%sp)+,%d3-%d4/%a2
	rts

reject_sphere:
	moveq	#0,%d0
	rts

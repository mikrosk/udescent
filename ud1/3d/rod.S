| Code to draw rods (facing bitmaps).
| Translated from 3d/rod.asm.

#include "3d_m68k.inc"

	.globl	blob_vertices

	.bss
	.balign	4

rod_points:	.skip	4*sizeof_g3s_point

blob_vertices:	.skip	4*8

delta_vec:	.skip	sizeof_vms_vector
rod_norm:	.skip	sizeof_vms_vector
temp_vec:	.skip	sizeof_vms_vector

	.data
	.balign	4

rod_point_list:	.long	rod_points
	.long	rod_points+sizeof_g3s_point
	.long	rod_points+sizeof_g3s_point*2
	.long	rod_points+sizeof_g3s_point*3

|values here are set to be half a pixel in from the edges so the texture
|mapper doesn't read past the bitmap
uvl_list:	.long	0x200,0x200,0
	.long	0xfe00,0x200,0
	.long	0xfe00,0xfe00,0
	.long	0x200,0xfe00,0


	.text

	.globl	g3_draw_rod_tmap,g3_draw_bitmap

|draws bitmap that's always facing the viewer
|takes a1,4(sp)=bottom & top points (g3s_point *), d0,d1=3d width at bottom,top
|a0 = bitmap, d2 = light
|points must be rotated
g3_draw_rod_tmap:
	movem.l	%d3-%d7/%a2-%a6,-(%sp)

	move.l	%a0,-(%sp)

	|save lighting values
	lea	uvl_list,%a0
	move.l	%d2,8(%a0)
	move.l	%d2,20(%a0)
	move.l	%d2,32(%a0)
	move.l	%d2,44(%a0)

	move.l	48(%sp),%a0
	bsr	calc_rod_corners
	tst.b	%d0		|check codes
	bne.s	no_draw

	moveq	#4,%d0
	lea	rod_point_list,%a0
	lea	uvl_list,%a1
	jsr	g3_draw_tmap	|bitmap is on the stack

no_draw:
	addq.l	#4,%sp
	movem.l	(%sp)+,%d3-%d7/%a2-%a6
	rts


|draws a bitmap with the specified 3d width & height
|takes a0=position, d0=width, d1=height, a1=bitmap
g3_draw_bitmap:
	movem.l	%d3-%d5/%a2-%a3,-(%sp)
	subq.l	#4,%sp

	move.l	%d0,%d3		|save width
	move.l	%d1,%d4		|save height
	move.l	%a1,%a3		|save bitmap

	move.l	%a0,%a1
	lea	rod_points,%a2	|get dest point
	move.l	%a2,%a0
	jsr	g3_rotate_point
	tst.b	%d0		|off screen?
	bmi	blob_off_screen

|we should check if off screen based on rad

	jsr	g3_project_point
	btst	#1,p3_flags(%a2)	|PF_OVERFLOW
	bne	blob_off_screen

|get 2d width & height

	moveq	#16,%d5

	move.l	%sp,%a0
	move.l	%d3,%d0		|get width
	move.l	Canv_w2,%d1
	move.l	p3_z(%a2),%d2
	jsr	checkmuldiv	|width3d*canv_w/z
	tst.l	%d0
	beq	blob_off_screen
	move.l	(%sp),%d3
	move.l	Matrix_scale+v_x,%d0
	fixmul	%d3,%d0,%d1,%d2,%d5	|*scale
	cmp.l	#0x3fffffff,%d3	|2*width must fit in 32 bits
	ble.s	blob_w_ok
	move.l	#0x3fffffff,%d3
blob_w_ok:

	move.l	%sp,%a0
	move.l	%d4,%d0		|get height
	move.l	Canv_h2,%d1
	move.l	p3_z(%a2),%d2
	jsr	checkmuldiv	|height3d*canv_h/z
	tst.l	%d0
	beq.s	blob_off_screen
	move.l	(%sp),%d4
	move.l	Matrix_scale+v_y,%d0
	fixmul	%d4,%d0,%d1,%d2,%d5	|*scale
	cmp.l	#0x3fffffff,%d4	|2*height must fit in 32 bits
	ble.s	blob_h_ok
	move.l	#0x3fffffff,%d4
blob_h_ok:

|copy 2d points into buffer

	lea	blob_vertices,%a1

	move.l	p3_sx(%a2),%d0
	move.l	%d0,%d1
	sub.l	%d3,%d0		|- width
	move.l	%d0,(%a1)	|p0.x
	add.l	%d3,%d1		|+ width
	move.l	%d1,8(%a1)	|p1.x
	move.l	%d1,16(%a1)	|p2.x

	move.l	p3_sy(%a2),%d0
	move.l	%d0,%d1
	sub.l	%d4,%d0		|- height
	move.l	%d0,4(%a1)	|p0.y
	move.l	%d0,12(%a1)	|p1.y
	add.l	%d4,%d1		|+ height
	move.l	%d1,20(%a1)	|p2.y

|now draw
	move.l	%a3,%a0		|get bitmap ptr
	jsr	scale_bitmap	|vertbuf in a1

blob_off_screen:
	addq.l	#4,%sp
	movem.l	(%sp)+,%d3-%d5/%a2-%a3
	rts


|compute the corners of a rod.  fills in rod_points. ret codes in d0.
|points in a1,a0, widths in d0,d1 (bottom, top)
|trashes piles of registers
calc_rod_corners:

	move.l	%d0,%d6		|bot width
	move.l	%d1,%d7		|top width

	move.l	%a1,%a5		|bot point
	move.l	%a0,%a6		|top point

|compute vector from one point to other, do cross product with vector
|from eye to get perpendiclar

	lea	delta_vec,%a2
	lea	Matrix_scale,%a3
	lea	rod_norm,%a4

|unscale for aspect
	move.l	p3_x(%a5),%d0
	sub.l	p3_x(%a6),%d0
	move.l	v_x(%a3),%d1
	fixdiv	%d0,%d1,%d2
	move.l	%d0,v_x(%a2)
	move.l	p3_y(%a5),%d0
	sub.l	p3_y(%a6),%d0
	move.l	v_y(%a3),%d1
	fixdiv	%d0,%d1,%d2
	move.l	%d0,v_y(%a2)
	move.l	p3_z(%a5),%d0
	sub.l	p3_z(%a6),%d0
	move.l	%d0,v_z(%a2)

|calc perp vector

|do lots of normalizing to prevent overflowing.  When this code works,
|it should be optimized

	move.l	%a2,%a0
	jsr	vm_vec_normalize

	lea	temp_vec,%a0
	vm_copy	%a0,%a6,%d0
	jsr	vm_vec_normalize

	pea	temp_vec
	move.l	%a2,%a1
	move.l	%a4,%a0
	jsr	vm_vec_crossprod
	addq.l	#4,%sp

	move.l	%a4,%a0
	jsr	vm_vec_normalize

|scale for aspect

	moveq	#16,%d5
	move.l	v_x(%a4),%d0
	move.l	v_x(%a3),%d1
	fixmul	%d0,%d1,%d2,%d3,%d5
	move.l	%d0,v_x(%a4)
	move.l	v_y(%a4),%d0
	move.l	v_y(%a3),%d1
	fixmul	%d0,%d1,%d2,%d3,%d5
	move.l	%d0,v_y(%a4)

|now we have the usable edge.  generate four points

	lea	rod_points,%a2

|top points
	fixsplit %d7,%d4,%d5
	move.l	v_x(%a4),%d0
	fixmuls	%d0,%d7,%d4,%d2,%d3,%d5
	move.l	v_y(%a4),%d1
	fixmuls	%d1,%d7,%d4,%d2,%d3,%d5

	move.l	p3_x(%a6),%d2
	move.l	p3_y(%a6),%d3
	add.l	%d0,%d2
	add.l	%d1,%d3
	move.l	%d2,p3_x(%a2)
	move.l	%d3,p3_y(%a2)
	move.l	p3_z(%a6),p3_z(%a2)

	lea	sizeof_g3s_point(%a2),%a2
	move.l	p3_x(%a6),%d2
	move.l	p3_y(%a6),%d3
	sub.l	%d0,%d2
	sub.l	%d1,%d3
	move.l	%d2,p3_x(%a2)
	move.l	%d3,p3_y(%a2)
	move.l	p3_z(%a6),p3_z(%a2)

|bot points
	fixsplit %d6,%d4,%d5
	move.l	v_x(%a4),%d0
	fixmuls	%d0,%d6,%d4,%d2,%d3,%d5
	move.l	v_y(%a4),%d1
	fixmuls	%d1,%d6,%d4,%d2,%d3,%d5

	lea	sizeof_g3s_point(%a2),%a2
	move.l	p3_x(%a5),%d2
	move.l	p3_y(%a5),%d3
	sub.l	%d0,%d2
	sub.l	%d1,%d3
	move.l	%d2,p3_x(%a2)
	move.l	%d3,p3_y(%a2)
	move.l	p3_z(%a5),p3_z(%a2)

	lea	sizeof_g3s_point(%a2),%a2
	move.l	p3_x(%a5),%d2
	move.l	p3_y(%a5),%d3
	add.l	%d0,%d2
	add.l	%d1,%d3
	move.l	%d2,p3_x(%a2)
	move.l	%d3,p3_y(%a2)
	move.l	p3_z(%a5),p3_z(%a2)

|now code the four points

	moveq	#-1,%d3		|codes and
	moveq	#4,%d4
	lea	rod_points,%a0
1:	jsr	g3_code_point
	and.b	%d0,%d3
	lea	sizeof_g3s_point(%a0),%a0
	subq.l	#1,%d4
	bne.s	1b

	move.b	%d3,%d0
	bne.s	new_new_off_screen

|clear flags for new points (not projected)

	lea	rod_points,%a0
	clr.b	p3_flags(%a0)
	clr.b	sizeof_g3s_point+p3_flags(%a0)
	clr.b	sizeof_g3s_point*2+p3_flags(%a0)
	clr.b	sizeof_g3s_point*3+p3_flags(%a0)

new_new_off_screen:
	rts

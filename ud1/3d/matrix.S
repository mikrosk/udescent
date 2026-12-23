| Source for matrix setup & manipulation routines
| Translated from 3d/matrix.asm.

#include "3d_m68k.inc"

	.text

	.globl	g3_set_view_matrix

|set view from x,y,z, matrix, & zoom.
|takes a0=pos vec, a1=orientation matrix, d0=zoom. returns nothing
g3_set_view_matrix:
	movem.l	%d3-%d6/%a2-%a3,-(%sp)

	lea	View_zoom,%a2
	move.l	%d0,(%a2)

	lea	View_position,%a2
	vm_copy	%a2,%a0,%d1

|save before scaling
	lea	View_matrix,%a2
	lea	Unscaled_matrix,%a0
	moveq	#9,%d1
1:	move.l	(%a1)+,%d2
	move.l	%d2,(%a2)+
	move.l	%d2,(%a0)+
	subq.l	#1,%d1
	bne.s	1b

|scale for aspect ratio, zoom, etc.
	lea	Matrix_scale,%a2
	lea	Window_scale,%a0
	vm_copy	%a2,%a0,%d1	|get aspect ratio scale
|set scale for zoom
	moveq	#16,%d6
	move.l	%d0,%d3
	cmp.l	#f1_0,%d3	|> 1?
	bgt.s	zoom_out	|..yep

	move.l	v_z(%a2),%d0
	fixmul	%d0,%d3,%d1,%d2,%d6	|zoom in by scaling z
	move.l	%d0,v_z(%a2)
	bra.s	done_zoom

zoom_out:
	move.l	#f1_0,%d4
	fixdiv	%d4,%d3,%d0		|get 1/zoom
	fixsplit %d4,%d5,%d6
	move.l	v_x(%a2),%d0
	fixmuls	%d0,%d4,%d5,%d1,%d2,%d6
	move.l	%d0,v_x(%a2)
	move.l	v_y(%a2),%d0
	fixmuls	%d0,%d4,%d5,%d1,%d2,%d6	|zoom out by scaling x&y
	move.l	%d0,v_y(%a2)
done_zoom:

|now scale matrix elements: right vector by x, up by y, forward by z
	lea	View_matrix,%a3
	moveq	#3,%d3
2:	move.l	%a3,%a0
	move.l	(%a2)+,%d0
	jsr	vm_vec_scale
	lea	sizeof_vms_vector(%a3),%a3
	subq.l	#1,%d3
	bne.s	2b

	movem.l	(%sp)+,%d3-%d6/%a2-%a3
	rts

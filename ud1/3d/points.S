| Source for point definition, rotation, etc.
| Translated from 3d/points.asm.

#include "3d_m68k.inc"

	.text

	.globl	g3_code_point,g3_rotate_point,g3_project_point,checkmuldiv
	.globl	g3_rotate_delta_vec,g3_add_delta_vec,g3_calc_point_depth

	.balign	4
bias63:	.long	BIAS63
bias31:	bias31_const

|finds clipping codes for a point. takes a0=point. fills in p3_codes,
|and returns codes in d0. a0 is kept.
g3_code_point:
	move.l	p3_z(%a0),%d1	|get z
	code_z
	code_axis p3_x(%a0),CC_OFF_RIGHT,CC_OFF_LEFT
	code_axis p3_y(%a0),CC_OFF_TOP,CC_OFF_BOT
	move.b	%d0,p3_codes(%a0)
	rts


|rotate a point. don't look at rotated flags
|takes a0=dest point, a1=src vector
|returns d0=codes. a0 is kept.
g3_rotate_point:
	lea	-ROT_SIZE(%sp),%sp

	movem.l	(%a1),%d0-%d2
	lea	View_position,%a1
	sub.l	(%a1)+,%d0
	sub.l	(%a1)+,%d1
	move.l	%d0,ROT_VEC+v_x(%sp)
	sub.l	(%a1),%d2
	move.l	%d1,ROT_VEC+v_y(%sp)
	lea	View_matrix,%a1
	move.l	%d2,ROT_VEC+v_z(%sp)

	rotate_and_code l,1,0,%a1,%a1,rotate_big
	lea	ROT_SIZE(%sp),%sp
	rts

rotate_big:
	move.l	%a0,-(%sp)
	lea	4+ROT_VEC(%sp),%a1
	pea	View_matrix
	jsr	vm_vec_rotate
	addq.l	#4,%sp
	move.l	(%sp)+,%a0
	lea	ROT_SIZE(%sp),%sp
	bra	g3_code_point


|projects a point. takes a0=point, which is kept
|Both quotients come from one reciprocal of z, see bias31 in 3d_m68k.inc.
g3_project_point:
	move.w	p3_codes(%a0),%d0	|codes and flags
	and.w	#(CC_BEHIND<<8)+PF_PROJECTED,%d0
	bne	no_project

	tst.l	p3_z(%a0)
	ble	project_exact

	fmove.s	#0x3f800000,%fp0	|1.0
	fmove.x	bias31(%pc),%fp2
	lea	-12(%sp),%sp
	fdiv.l	p3_z(%a0),%fp0

	move.l	p3_x(%a0),%d0
	add.l	%d0,%d0
	subx.l	%d0,%d0		|sign of x, 0 or -1
	move.l	p3_y(%a0),%d1
	add.l	%d1,%d1
	subx.l	%d1,%d1		|sign of y

	fabs.l	p3_x(%a0),%fp1
	fmul.l	Canv_w2,%fp1
	fmul.x	%fp0,%fp1
	fadd.x	%fp2,%fp1
	fmove.x	%fp1,(%sp)

	fabs.l	p3_y(%a0),%fp1
	cmp.w	#BIAS31_EXP,(%sp)
	bne.s	project_big
	move.l	4(%sp),%d2
	add.l	#0x40000000,%d2		|take off the constant
	eor.l	%d0,%d2
	sub.l	%d0,%d2
	add.l	Canv_w2,%d2
	fmul.l	Canv_h2,%fp1
	move.l	%d2,p3_sx(%a0)
	fmul.x	%fp0,%fp1
	fadd.x	%fp2,%fp1
	fmove.x	%fp1,(%sp)

	cmp.w	#BIAS31_EXP,(%sp)
	bne.s	project_big
	move.l	4(%sp),%d2
	add.l	#0x40000000,%d2
	eor.l	%d1,%d2
	sub.l	%d1,%d2
	move.l	Canv_h2,%d0
	sub.l	%d2,%d0
	move.l	%d0,p3_sy(%a0)

	or.b	#PF_PROJECTED,p3_flags(%a0)	|projected
	lea	12(%sp),%sp
no_project:
	rts

|quotient of 2^30 or more, or z which is not positive
project_big:
	lea	12(%sp),%sp
project_exact:
	move.l	%a2,-(%sp)
	move.l	%a0,%a2
	subq.l	#4,%sp

	move.l	%sp,%a0
	move.l	p3_x(%a2),%d0
	move.l	Canv_w2,%d1
	move.l	p3_z(%a2),%d2
	bsr.s	checkmuldiv
	tst.l	%d0
	beq.s	div_overflow
	move.l	(%sp),%d0
	add.l	Canv_w2,%d0
	move.l	%d0,p3_sx(%a2)

	move.l	%sp,%a0
	move.l	p3_y(%a2),%d0
	move.l	Canv_h2,%d1
	move.l	p3_z(%a2),%d2
	bsr.s	checkmuldiv
	tst.l	%d0
	beq.s	div_overflow
	move.l	Canv_h2,%d0
	sub.l	(%sp),%d0
	move.l	%d0,p3_sy(%a2)

	or.b	#PF_PROJECTED,p3_flags(%a2)
	bra.s	1f
div_overflow:
	or.b	#PF_OVERFLOW,p3_flags(%a2)
1:	addq.l	#4,%sp
	move.l	%a2,%a0
	move.l	(%sp)+,%a2
	rts


|check for overflow before doing divide.
|int checkmuldiv(fix *r,fix a,fix b,fix c): *r = a*b/c, rounded towards zero.
|returns 0 and does not touch r if abs(a*b/c) >= 2^31 or c is 0
checkmuldiv:
	fmove.l	%d0,%fp0
	fmul.l	%d1,%fp0
	eor.l	%d1,%d0
	eor.l	%d2,%d0
	add.l	%d0,%d0
	fdiv.l	%d2,%fp0
	subx.l	%d0,%d0			|sign of the quotient
	fabs.x	%fp0,%fp1
	fcmp.s	#0x4f000000,%fp1	|2^31
	fbuge	1f
	fadd.d	fix_trunc(%d0.l*8),%fp0
	fmove.l	%fp0,(%a0)
	moveq	#1,%d0
	rts
1:	moveq	#0,%d0
	rts


|rotate a delta vector. takes a0=dest vec, a1=src vec. returns a0=dest vec
g3_rotate_delta_vec:
	pea	View_matrix
	jsr	vm_vec_rotate
	addq.l	#4,%sp
	rts

|adds a delta vector to a point. takes a0=dest point, a1=src pnt, 4(sp)=delta vec
|returns d0=codes.
g3_add_delta_vec:
	movem.l	(%a1),%d0-%d2
	move.l	4(%sp),%a1
	clr.b	p3_flags(%a0)	|not projected
	add.l	(%a1)+,%d0
	move.l	%d0,p3_x(%a0)
	add.l	(%a1)+,%d1
	move.l	%d1,p3_y(%a0)
	move.l	%d2,%d1
	add.l	(%a1),%d1
	move.l	%d1,p3_z(%a0)
	code_z
	code_axis p3_x(%a0),CC_OFF_RIGHT,CC_OFF_LEFT
	code_axis p3_y(%a0),CC_OFF_TOP,CC_OFF_BOT
	move.b	%d0,p3_codes(%a0)
	rts

|calculate the depth of a point - returns the z coord of the rotated point
|takes a0=vec, returns d0=depth
g3_calc_point_depth:
	movem.l	(%a0),%d0-%d2
	lea	-24(%sp),%sp
	lea	View_position,%a0
	sub.l	(%a0)+,%d0
	sub.l	(%a0)+,%d1
	move.l	%d0,12+v_x(%sp)
	sub.l	(%a0),%d2
	move.l	%d1,12+v_y(%sp)
	lea	View_matrix+fvec,%a0
	move.l	%d2,12+v_z(%sp)

	fmove.l	12+v_x(%sp),%fp0
	fmul.l	(%a0)+,%fp0
	fmove.l	12+v_y(%sp),%fp1
	fmul.l	(%a0)+,%fp1
	fadd.x	%fp1,%fp0
	fmove.l	12+v_z(%sp),%fp1
	fmul.l	(%a0),%fp1
	fadd.x	%fp1,%fp0
	fadd.s	bias63(%pc),%fp0
	fmove.x	%fp0,(%sp)
	cmp.w	#BIAS63_EXP,(%sp)
	bne.s	depth_big
	move.l	SUM_OFS(%sp),%d0
	lea	24(%sp),%sp
	rts

depth_big:
	move.l	%sp,%a0
	lea	12(%sp),%a1
	pea	View_matrix
	jsr	vm_vec_rotate
	move.l	4+v_z(%sp),%d0
	lea	28(%sp),%sp
	rts

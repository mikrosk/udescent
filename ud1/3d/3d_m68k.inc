| Header file for 3d library, m68k. See 3d.inc, vecmat.inc and gr.inc for x86.
|
| Functions with a prototype in 3d.h are called like C functions (-mfastcall).
| Registers of the other ones are described where they are.

#ifndef _3D_M68K_INC
#define _3D_M68K_INC

#include "fix_m68k.inc"

	.equ	MAX_POINTS_IN_POLY,100

|Structures

|vms_vector
	.equ	v_x,0
	.equ	v_y,4
	.equ	v_z,8
	.equ	sizeof_vms_vector,12

	.equ	sizeof_vms_angvec,6

|vms_matrix
	.equ	m1,0
	.equ	m4,4
	.equ	m7,8
	.equ	m2,12
	.equ	m5,16
	.equ	m8,20
	.equ	m3,24
	.equ	m6,28
	.equ	m9,32
	.equ	rvec,0
	.equ	uvec,12
	.equ	fvec,24
	.equ	sizeof_vms_matrix,36

|g3s_codes: codes_or is the byte at the lower address, as in 3d.h
	.equ	cc_or,0
	.equ	cc_and,1

|Used to store rotated points for mines.  Has frame count to indictate
|if rotated, and flag to indicate if projected.
|g3s_point
	.equ	p3_x,0
	.equ	p3_y,4
	.equ	p3_z,8
	.equ	p3_u,12		|u & v for this point
	.equ	p3_v,16
	.equ	p3_l,20
	.equ	p3_sx,24	|screen x & y
	.equ	p3_sy,28
	.equ	p3_codes,32	|clipping codes
	.equ	p3_flags,33	|projected?
	.equ	sizeof_g3s_point,36

|grs_canvas and grs_screen
	.equ	cv_bitmap,0
	.equ	bm_w,4
	.equ	bm_h,6
	.equ	sc_aspect,38

|Flags

|for g3_flags field of g3s_point
	.equ	PF_PROJECTED,1	|has been projected
	.equ	PF_OVERFLOW,2	|can't project
	.equ	PF_TEMP_POINT,4	|created during clip
	.equ	PF_UVS,8	|has uv values set
	.equ	PF_LVS,16	|has lighting values set

|for clipping codes
	.equ	CC_OFF_LEFT,1
	.equ	CC_OFF_RIGHT,2
	.equ	CC_OFF_BOT,4
	.equ	CC_OFF_TOP,8
	.equ	CC_BEHIND,0x80

|Macros

|Clipping codes of a point, from its z in d1. \x, \y: memory operands
|out: d0=codes d2=-z
.macro	code_z
	moveq	#0,%d0
	move.l	%d1,%d2
	neg.l	%d2
	bmi.s	1f		|-0x80000000 is negative
	move.w	#CC_BEHIND,%d0
1:
	.endm

.macro	code_axis	val,pos,neg
	cmp.l	\val,%d1
	bge.s	1f
	or.b	#\pos,%d0
1:	cmp.l	\val,%d2
	ble.s	2f
	or.b	#\neg,%d0
2:
	.endm

|Exact fixed-point numbers from the FPU: a constant is added which moves the bits wanted to a
|fixed place of the mantissa, and the sum is stored as extended. The first word is
|the exponent; if it is not that of the constant, the number does not fit.
|
|1.5*2^63: a sum of products (32.32) is an integer, so nothing is rounded. The long at SUM_OFS is the
|sum >> 16, rounded down, high bits lost like on the PC. For abs(sum) < 2^62
	.equ	BIAS63_EXP,0x403e
	.equ	BIAS63,0x5f400000	|single
	.equ	SUM_OFS,6
|
|1.5*2^31 + 2^-32: for a quotient q >= 0 the upper half is 0xc0000000 + q rounded down, for q < 2^30.
|q may be a product with a quotient, two roundings in total, if the divisor has no more than
|31 bits: the error is then below 2^-33, and a q which is not an integer is at least 2^-31 away from the next one.
	.equ	BIAS31_EXP,0x401e
.macro	bias31_const		|extended
	.long	0x401e0000,0xc0000000,0x00000001
	.endm

|Rotates the vector (a1)+ minus \px,\py,\pz by a matrix, fills in a point (a0) and its codes,
|clears its flags. The difference is kept at ROT_VEC(sp).
|\sz, \scale: l,1 for a vms_matrix, d,2 for one of doubles, at \ofs(\reg).
|Goes to \slow if a result does not fit, then the point is not complete.
|\mat: address for \reg if that is a1
|out: d0=codes	changed: d1 d2 \t fp0 fp1. \reg and \t may be the same
	.equ	ROT_TMP,0
	.equ	ROT_DX,16	|vector as doubles
	.equ	ROT_DY,24
	.equ	ROT_DZ,32
	.equ	ROT_VEC,40
	.equ	ROT_SIZE,52

.macro	rotate_and_code	sz,scale,ofs,reg,t,slow,px,py,pz,mat
	move.l	(%a1)+,%d0
	sub.l	\px,%d0
	move.l	%d0,ROT_VEC+v_x(%sp)
	fmove.l	ROT_VEC+v_x(%sp),%fp0
	move.l	(%a1)+,%d1
	sub.l	\py,%d1
	move.l	(%a1)+,%d2
	.ifnb	\mat
	lea	\mat,\reg
	.endif
	fmove.d	%fp0,ROT_DX(%sp)
	fmul.\sz \ofs+m3*\scale(\reg),%fp0
	move.l	%d1,ROT_VEC+v_y(%sp)
	clr.b	p3_flags(%a0)		|not projected
	fmove.l	ROT_VEC+v_y(%sp),%fp1
	sub.l	\pz,%d2
	move.l	%d2,ROT_VEC+v_z(%sp)
	fmove.d	%fp1,ROT_DY(%sp)
	fmul.\sz \ofs+m6*\scale(\reg),%fp1
	fadd.x	%fp1,%fp0
	fmove.l	ROT_VEC+v_z(%sp),%fp1
	fmove.d	%fp1,ROT_DZ(%sp)
	fmul.\sz \ofs+m9*\scale(\reg),%fp1
	fadd.x	%fp1,%fp0
	fadd.s	bias63(%pc),%fp0
	fmove.x	%fp0,ROT_TMP(%sp)

	fmove.\sz \ofs+m1*\scale(\reg),%fp0
	cmp.w	#BIAS63_EXP,ROT_TMP(%sp)
	bne	\slow
	move.l	ROT_TMP+SUM_OFS(%sp),%d1
	fmul.d	ROT_DX(%sp),%fp0
	move.l	%d1,p3_z(%a0)
	fmove.\sz \ofs+m4*\scale(\reg),%fp1
	code_z
	fmul.d	ROT_DY(%sp),%fp1
	fadd.x	%fp1,%fp0
	fmove.\sz \ofs+m7*\scale(\reg),%fp1
	fmul.d	ROT_DZ(%sp),%fp1
	fadd.x	%fp1,%fp0
	fadd.s	bias63(%pc),%fp0
	fmove.x	%fp0,ROT_TMP(%sp)

	fmove.\sz \ofs+m2*\scale(\reg),%fp0
	cmp.w	#BIAS63_EXP,ROT_TMP(%sp)
	bne	\slow
	move.l	ROT_TMP+SUM_OFS(%sp),p3_x(%a0)
	fmul.d	ROT_DX(%sp),%fp0
	fmove.\sz \ofs+m5*\scale(\reg),%fp1
	code_axis p3_x(%a0),CC_OFF_RIGHT,CC_OFF_LEFT
	fmul.d	ROT_DY(%sp),%fp1
	fadd.x	%fp1,%fp0
	fmove.\sz \ofs+m8*\scale(\reg),%fp1
	fmul.d	ROT_DZ(%sp),%fp1
	fadd.x	%fp1,%fp0
	fadd.s	bias63(%pc),%fp0
	fmove.x	%fp0,ROT_TMP(%sp)
	cmp.w	#BIAS63_EXP,ROT_TMP(%sp)
	bne	\slow
	move.l	ROT_TMP+SUM_OFS(%sp),\t
	move.l	\t,p3_y(%a0)
	code_axis \t,CC_OFF_TOP,CC_OFF_BOT
	move.b	%d0,p3_codes(%a0)
	.endm

#endif

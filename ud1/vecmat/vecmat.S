| Source for vector/matrix library
| Translated from vecmat/vecmat.asm.

#include "fix_m68k.inc"

|offsets into vms_matrix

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

|offsets into vms_angvec

	.equ	pitch,0
	.equ	bank,2
	.equ	head,4

	.globl	vm_vec_add,vm_vec_sub,vm_vec_add2,vm_vec_sub2,vm_vec_avg
	.globl	vm_vec_scale,vm_vec_copy_scale,vm_vec_scale_add,vm_vec_scale_add2,vm_vec_scale2
	.globl	vm_vec_dist,vm_vec_mag_quick,vm_vec_dist_quick,vm_vec_mag
	.globl	vm_vec_normalized_dir,vm_vec_normalized_dir_quick,vm_vec_normalize,vm_vec_copy_normalize
	.globl	vm_vec_normalize_quick,vm_vec_dotprod,vm_vec_dot,vm_vec_crossprod,vm_vec_cross
	.globl	vm_vec_normal,vm_vec_perp,vm_angles_2_matrix,vm_vector_2_matrix,vm_vec_rotate
	.globl	vm_transpose_matrix,vm_copy_transpose_matrix,vm_matrix_x_matrix,vm_vec_delta_ang
	.globl	vm_vec_delta_ang_norm,vm_dist_to_plane,vm_extract_angles_matrix,vm_extract_angles_vector
	.globl	vm_extract_angles_vector_normalized
	.globl	vmd_zero_vector,vmd_identity_matrix

	.section .rodata

|like fix_trunc, for products with a reciprocal, which are a little less exact: 3 * 2^-33 less
|than 0.5. right for x * (65536 / b) with all longs x and b, as long as the result fits in a long
	.balign	8
	.long	0x3fdfffff,0xffa00000
recip_trunc:
	.long	0xbfdfffff,0xffa00000

	.data

|These should never be changed!
	.balign	4
vmd_zero_vector:
	.long	0,0,0

vmd_identity_matrix:
	.long	f1_0,0,0
	.long	0,f1_0,0
	.long	0,0,f1_0

	.text

	.balign	4
|add two vectors, filling in dest
|takes dest, two sources, returns dest
vm_vec_add:
	move.l	(%a1)+,%d0
	move.l	(%a1)+,%d1
	move.l	(%a1),%d2
	move.l	4(%sp),%a1
	add.l	(%a1)+,%d0
	add.l	(%a1)+,%d1
	add.l	(%a1),%d2
	move.l	%d0,(%a0)
	move.l	%d1,4(%a0)
	move.l	%d2,8(%a0)
	rts

	.balign	4
|subtracts two vectors, filling in dest
|takes dest, two sources, returns dest
vm_vec_sub:
	move.l	(%a1)+,%d0
	move.l	(%a1)+,%d1
	move.l	(%a1),%d2
	move.l	4(%sp),%a1
	sub.l	(%a1)+,%d0
	sub.l	(%a1)+,%d1
	sub.l	(%a1),%d2
	move.l	%d0,(%a0)
	move.l	%d1,4(%a0)
	move.l	%d2,8(%a0)
	rts

	.balign	4
|adds one vector to antother
|takes dest, source, returns dest
vm_vec_add2:
	move.l	(%a1)+,%d0
	move.l	(%a1)+,%d1
	move.l	(%a1),%d2
	add.l	%d0,(%a0)
	add.l	%d1,4(%a0)
	add.l	%d2,8(%a0)
	rts

	.balign	4
|subtract one vector from another
|takes dest, source, returns dest
vm_vec_sub2:
	move.l	(%a1)+,%d0
	move.l	(%a1)+,%d1
	move.l	(%a1),%d2
	sub.l	%d0,(%a0)
	sub.l	%d1,4(%a0)
	sub.l	%d2,8(%a0)
	rts

	.balign	4
|averages two vectors. takes dest, two sources, returns dest
vm_vec_avg:
	move.l	%a2,-(%sp)
	move.l	8(%sp),%a2
	.irp	ofs,0,4,8	|(a and b) + (a xor b)/2, which cannot overflow
	move.l	(%a1)+,%d0
	move.l	%d0,%d1
	move.l	(%a2)+,%d2
	eor.l	%d2,%d0
	and.l	%d2,%d1
	asr.l	#1,%d0
	add.l	%d1,%d0
	move.l	%d0,\ofs(%a0)
	.endr
	move.l	(%sp)+,%a2
	rts

|one element of the scale routines: d3 + d5 = (\src) * scale >> 16
|in: d0=low word of the scale, d1=high word, d2=16	changed: d4
.macro	scale_elem	src,srcinc
	move.w	\src,%d3
	move.l	%d1,%d4
	ext.l	%d3
	move.w	2\src,%d5
	muls.l	\srcinc,%d4
	muls.l	%d0,%d3
	mulu.w	%d0,%d5
	add.l	%d4,%d3
	lsr.l	%d2,%d5
	.endm

	.balign	4
|scales a vector in place.  takes vector, scale. returns vector
vm_vec_scale:
	move.l	%a0,%a1

|scales and copies a vector.  takes dest, src, scale. returns dest
vm_vec_copy_scale:
	movem.l	%d3-%d5,-(%sp)
	moveq	#16,%d2
	fixsplit %d0,%d1,%d2
	scale_elem (%a1),(%a1)+
	add.l	%d5,%d3
	move.l	%d3,(%a0)
	scale_elem (%a1),(%a1)+
	add.l	%d5,%d3
	move.l	%d3,4(%a0)
	scale_elem (%a1),(%a1)
	add.l	%d5,%d3
	move.l	%d3,8(%a0)
	movem.l	(%sp)+,%d3-%d5
	rts

	.balign	4
|scales a vector, adds it to another, and stores in a 3rd
|takes dest, src1, src2, scale. returns dest
vm_vec_scale_add:
	movem.l	%d3-%d5/%a2,-(%sp)
	moveq	#16,%d2
	move.l	20(%sp),%a2
	fixsplit %d0,%d1,%d2
	scale_elem (%a2),(%a2)+
	add.l	(%a1)+,%d5
	add.l	%d5,%d3
	move.l	%d3,(%a0)
	scale_elem (%a2),(%a2)+
	add.l	(%a1)+,%d5
	add.l	%d5,%d3
	move.l	%d3,4(%a0)
	scale_elem (%a2),(%a2)
	add.l	(%a1),%d5
	add.l	%d5,%d3
	move.l	%d3,8(%a0)
	movem.l	(%sp)+,%d3-%d5/%a2
	rts

	.balign	4
|scales a vector and adds it to another.  takes dest, src, scale. returns dest
vm_vec_scale_add2:
	movem.l	%d3-%d5,-(%sp)
	moveq	#16,%d2
	fixsplit %d0,%d1,%d2
	scale_elem (%a1),(%a1)+
	add.l	%d5,%d3
	add.l	%d3,(%a0)
	scale_elem (%a1),(%a1)+
	add.l	%d5,%d3
	add.l	%d3,4(%a0)
	scale_elem (%a1),(%a1)
	add.l	%d5,%d3
	add.l	%d3,8(%a0)
	movem.l	(%sp)+,%d3-%d5
	rts

	.balign	4
|scales a vector in place, taking n/d for scale.  takes vector, n, d. returns vector
vm_vec_scale2:
	tst.l	%d1	| @mk, 01/04/94, prevent divide overflow
	jeq	vmvs_out
	fmove.l	%d0,%fp1
	fmove.l	%d1,%fp2
	eor.l	%d1,%d0
	.irp	ofs,0,4,8
	fmove.l	\ofs(%a0),%fp0
	fmul.x	%fp1,%fp0
	move.l	\ofs(%a0),%d2
	fdiv.x	%fp2,%fp0
	eor.l	%d0,%d2
	add.l	%d2,%d2
	subx.l	%d2,%d2
	fadd.d	fix_trunc(%d2.l*8),%fp0
	fmove.l	%fp0,\ofs(%a0)
	.endr
vmvs_out:
	rts

|fp0 = x*x + y*y + z*z, exact. changes fp1
.macro	sum_squares	x,y,z
	fmove.l	\x,%fp0
	fmul.x	%fp0,%fp0
	fmove.l	\y,%fp1
	fmul.x	%fp1,%fp1
	fadd.x	%fp1,%fp0
	fmove.l	\z,%fp1
	fmul.x	%fp1,%fp1
	fadd.x	%fp1,%fp0
	.endm

	.balign	4
|compute the distance between two points. (does sub and mag)
|takes two points, returns dist
vm_vec_dist:
	move.l	(%a0)+,%d0
	sub.l	(%a1)+,%d0
	move.l	%d0,-(%sp)
	fmove.l	(%sp),%fp0
	move.l	(%a0)+,%d1
	sub.l	(%a1)+,%d1
	move.l	%d1,(%sp)
	fmul.x	%fp0,%fp0
	move.l	(%a0),%d2
	fmove.l	(%sp),%fp1
	sub.l	(%a1),%d2
	move.l	%d2,(%sp)
	fmul.x	%fp1,%fp1
	fadd.x	%fp1,%fp0
	fmove.l	(%sp)+,%fp1
	fmul.x	%fp1,%fp1
	fadd.x	%fp1,%fp0
	sqrt_fp0
	rts

	.balign	4
|computes an approximation of the magnitude of a vector
|uses dist = largest + next_largest*3/8 + smallest*3/16
|takes vector, returns dist
vm_vec_mag_quick:
	move.l	(%a0)+,%d0
	move.l	(%a0)+,%d1
	move.l	(%a0),%d2

|entry point with x,y,z in d0,d1,d2. keeps a0,a1
mag_quick_d0_d1_d2:
	tst.l	%d0
	jpl	d0_ok
	neg.l	%d0
d0_ok:	tst.l	%d1
	jpl	d1_ok
	neg.l	%d1
d1_ok:	tst.l	%d2
	jpl	d2_ok
	neg.l	%d2
d2_ok:
	cmp.l	%d1,%d0
	jgt	no_swap_ab
	exg	%d0,%d1
no_swap_ab:
	cmp.l	%d2,%d1
	jgt	do_add
	exg	%d1,%d2
	cmp.l	%d1,%d0
	jgt	do_add
	exg	%d0,%d1

do_add:	asr.l	#2,%d1	|    b*1/4
	asr.l	#3,%d2	|            c*1/8
	add.l	%d2,%d1	|    b*1/4 + c*1/8
	add.l	%d1,%d0	|a + b*1/4 + c*1/8
	asr.l	#1,%d1	|    b*1/8 + c*1/16
	add.l	%d1,%d0	|a + b*3/4 + c*3/16
	rts

	.balign	4
|computes an approximation of the distance between two points.
|uses dist = largest + next_largest*3/8 + smallest*3/16
|takes two points, returns dist
vm_vec_dist_quick:
	move.l	(%a0)+,%d1
	move.l	(%a0)+,%d2
	move.l	(%a0),%d0
	sub.l	(%a1)+,%d1
	sub.l	(%a1)+,%d2
	sub.l	(%a1),%d0
	jra	mag_quick_d0_d1_d2

	.balign	4
|compute magnitude of vector. takes vector, returns mag
vm_vec_mag:
	sum_squares (%a0)+,(%a0)+,(%a0)
	sqrt_fp0
	rts

|divides a vector by its magnitude: (a0) = (a1) * 65536 / d0, rounded towards zero
|in: a0=dest, a1=src, d0=mag, fp1=mag	changed: a0 a1 d1 d2 fp0 fp2
|the sign of each quotient selects the entry of recip_trunc
.macro	div_by_mag
	fmove.s	#0x47800000,%fp2	|65536.0
	move.l	(%a1),%d1
	fdiv.x	%fp1,%fp2
	eor.l	%d0,%d1
	move.l	4(%a1),%d2
	add.l	%d1,%d1
	subx.l	%d1,%d1
	eor.l	%d0,%d2
	add.l	%d2,%d2
	subx.l	%d2,%d2
	fmove.l	(%a1)+,%fp0
	fmul.x	%fp2,%fp0
	fadd.d	recip_trunc(%d1.l*8),%fp0
	move.l	4(%a1),%d1
	eor.l	%d0,%d1
	add.l	%d1,%d1
	subx.l	%d1,%d1
	fmove.l	%fp0,(%a0)+
	fmove.l	(%a1)+,%fp0
	fmul.x	%fp2,%fp0
	fadd.d	recip_trunc(%d2.l*8),%fp0
	fmove.l	%fp0,(%a0)+
	fmove.l	(%a1),%fp0
	fmul.x	%fp2,%fp0
	fadd.d	recip_trunc(%d1.l*8),%fp0
	fmove.l	%fp0,(%a0)
	.endm

	.balign	4
|return the normalized direction vector between two points
|dest = normalized(end - start).
|takes dest, endpoint, startpoint.  Returns mag of dir vec
|NOTE: the order of the parameters matches the vector subtraction
vm_vec_normalized_dir:
	move.l	4(%sp),-(%sp)
	jbsr	vm_vec_sub
	addq.l	#4,%sp
	jra	vm_vec_normalize

	.balign	4
|save as vm_vec_normalized_dir, but with quick sqrt
|takes dest, endpoint, startpoint.  Returns mag of dir vec
vm_vec_normalized_dir_quick:
	move.l	4(%sp),-(%sp)
	jbsr	vm_vec_sub
	addq.l	#4,%sp
	jra	vm_vec_normalize_quick

	.balign	4
|normalize a vector in place.  takes vector
|returns mag of source vec
vm_vec_normalize:
	move.l	%a0,%a1

|normalize a vector.  takes dest, vector
|returns mag of source vec
vm_vec_copy_normalize:
	sum_squares (%a1),4(%a1),8(%a1)
	sqrt_fp0	|mag
	jeq	no_div
	div_by_mag
no_div:	rts

	.balign	4
|normalize a vector in place.  takes vector
|returns mag of source vec
|uses approx. dist
vm_vec_normalize_quick:
	move.l	(%a0),%d0
	move.l	4(%a0),%d1
	move.l	8(%a0),%d2
	jbsr	mag_quick_d0_d1_d2	|mag, Z set if it is 0
	move.l	%a0,%a1
	jeq	no_div_q
	fmove.l	%d0,%fp1
	div_by_mag
no_div_q:
	rts

|d0 = fp0 >> 16, rounded down and saturated. fp0 is a sum of three products
|adding 1.5 * 2^79 leaves the bits from 2^16 up in the 64-bit mantissa
|\skip: bytes to take off the stack as well	changed: d1 d2 fp0
.macro	dot_result	skip=0
	fsub.s	#0x46ffff00,%fp0	|32767.5, to round down
	fadd.s	#0x67400000,%fp0
	fmove.x	%fp0,-(%sp)
	move.l	4(%sp),%d1
	move.l	8(%sp),%d0
	add.l	#0x40000000,%d1
	move.l	%d0,%d2
	add.l	%d2,%d2
	subx.l	%d2,%d2
	lea	12+\skip(%sp),%sp
	cmp.l	%d1,%d2	|same sign?
	jne	dot_oflow
	.endm

	.balign	4
|compute dot product of two vectors. takes two vectors, returns dotprod
vm_vec_dotprod:
vm_vec_dot:
	fmove.l	(%a0)+,%fp0
	fmul.l	(%a1)+,%fp0
	fmove.l	(%a0)+,%fp1
	fmul.l	(%a1)+,%fp1
	fadd.x	%fp1,%fp0
	fmove.l	(%a0),%fp1
	fmul.l	(%a1),%fp1
	fadd.x	%fp1,%fp0
	dot_result
	rts

|always do overflow check, and return saturated value
dot_oflow:
	move.l	#0x7fffffff,%d0
	tst.w	%d1	|check desired sign, bit 63 of the sum
	jpl	no_oflow
	neg.l	%d0
no_oflow:
	rts

|hi = m(ma) * n(na) - o(ma) * p(na), all 64 bits, shifted down by 16
|in: ma na	out: h1	changed: l1 h2 l2 t
.macro	cross_elem	ma,m,o,na,n,p,h1,l1,h2,l2,t
	move.w	\m(\ma),\h1
	moveq	#0,\l1
	move.w	\n(\na),\t
	ext.l	\h1
	move.w	\m+2(\ma),\l1
	ext.l	\t
	muls.l	\n(\na),\h1
	muls.l	\l1,\t
	mulu.w	\n+2(\na),\l1
	add.l	\t,\h1
	move.w	\o(\ma),\h2
	moveq	#0,\l2
	move.w	\p(\na),\t
	ext.l	\h2
	move.w	\o+2(\ma),\l2
	ext.l	\t
	muls.l	\p(\na),\h2
	muls.l	\l2,\t
	mulu.w	\p+2(\na),\l2
	sub.l	\h2,\h1
	sub.l	\l2,\l1
	subx.l	\h2,\h2
	sub.l	\t,\h1
	move.w	\h2,\l1
	swap	\l1
	add.l	\l1,\h1
	.endm

	.balign	4
|computes cross product of two vectors. takes dest, two src vectors
|returns dest.  Note: this magnitude of the resultant vector is the
|product of the magnitudes of the two source vectors.  This means it is
|quite easy for this routine to overflow and underflow.  Be careful that
|your inputs are ok.
vm_vec_crossprod:
vm_vec_cross:
	movem.l	%d3-%d4/%a2,-(%sp)
	move.l	16(%sp),%a2
	cross_elem %a1,4,8,%a2,8,4,%d0,%d1,%d2,%d3,%d4
	move.l	%d0,(%a0)
	cross_elem %a1,8,0,%a2,0,8,%d0,%d1,%d2,%d3,%d4
	move.l	%d0,4(%a0)
	cross_elem %a1,0,4,%a2,4,0,%d0,%d1,%d2,%d3,%d4
	move.l	%d0,8(%a0)
	movem.l	(%sp)+,%d3-%d4/%a2
	rts

	.balign	4
|computes surface normal from three points. takes dest, three vecs
|returns dest. Result vector is normalized.
vm_vec_normal:
	move.l	8(%sp),-(%sp)
	move.l	8(%sp),-(%sp)
	jbsr	vm_vec_perp	|get unnormalized
	addq.l	#8,%sp
	move.l	%a0,-(%sp)
	jbsr	vm_vec_normalize
	move.l	(%sp)+,%a0
	rts

|make sure a vector is reasonably sized to go into a cross product
|takes a1=vector, x,y,z in d0,d1,d2 as well. stores it. trashes d0-d4
check_vec:
	move.l	%d0,%d3
	jpl	1f
	neg.l	%d3
1:	move.l	%d1,%d4
	jpl	2f
	neg.l	%d4
2:	or.l	%d4,%d3
	move.l	%d2,%d4
	jpl	3f
	neg.l	%d4
3:	or.l	%d4,%d3
	jeq	not_too_small	|null vector

	moveq	#0,%d4	|init shift count

	cmp.l	#0x3ffff,%d3	|too big
	jls	not_too_big
check_4_down:
	move.l	%d3,%a0
	and.l	#0x00f00000,%d3
	jeq	1f
	move.l	%a0,%d3
	addq.l	#4,%d4
	lsr.l	#4,%d3
	jra	check_4_down
1:	move.l	%a0,%d3
check_2_down:
	cmp.l	#0x3ffff,%d3
	jls	not_2_down
	addq.l	#2,%d4
	lsr.l	#2,%d3
	jra	check_2_down
not_2_down:
	asr.l	%d4,%d0
	asr.l	%d4,%d1
	asr.l	%d4,%d2
	jra	not_too_small

|maybe too small...
not_too_big:
	cmp.l	#0x7fff,%d3
	jhi	not_too_small
check_4_up:
	cmp.l	#0xfff,%d3
	jhi	check_2_up
	addq.l	#4,%d4
	lsl.l	#4,%d3
	jra	check_4_up
check_2_up:
	cmp.l	#0x7fff,%d3
	jhi	not_2_up
	addq.l	#2,%d4
	lsl.l	#2,%d3
	jra	check_2_up
not_2_up:
	lsl.l	%d4,%d0
	lsl.l	%d4,%d1
	lsl.l	%d4,%d2

not_too_small:
	move.l	%d0,(%a1)
	move.l	%d1,4(%a1)
	move.l	%d2,8(%a1)
	rts

	.balign	4
|computes surface normal from three points. takes dest, three vecs
|returns dest. Result vector is NOT normalized, but this routine does
|make an effort that cross product does not overflow or underflow
vm_vec_perp:
	movem.l	%d3-%d4/%a2-%a4,-(%sp)
	lea	-24(%sp),%sp
	move.l	%a0,%a4	|save dest
	move.l	%a1,%a3	|src0
	movem.l	48(%sp),%a0/%a2	|src1, src2

	move.l	(%a0),%d0
	move.l	4(%a0),%d1
	move.l	8(%a0),%d2
	sub.l	(%a3)+,%d0
	sub.l	(%a3)+,%d1
	sub.l	(%a3),%d2	|src1 - src0
	move.l	%a0,%a3
	move.l	%sp,%a1
	jbsr	check_vec	|make sure reasonable value

	move.l	(%a2)+,%d0
	move.l	(%a2)+,%d1
	move.l	(%a2),%d2
	sub.l	(%a3)+,%d0
	sub.l	(%a3)+,%d1
	sub.l	(%a3),%d2	|src2 - src1
	lea	12(%sp),%a1
	jbsr	check_vec	|make sure reasonable value

	move.l	%a1,%a2
	move.l	%sp,%a1
	move.l	%a4,%a0	|get dest
	move.l	%a2,-(%sp)
	jbsr	vm_vec_crossprod
	lea	28(%sp),%sp
	movem.l	(%sp)+,%d3-%d4/%a2-%a4
	rts

|sine and cosine of the angle at \ang, a fourth of the fix values, which fit in 16 bits
|in: a2=sin_table	out: s c	changed: d6 d7 a3
.macro	sincos_w	ang,s,c
	moveq	#0,%d6
	move.b	\ang,%d6	|get high byte
	moveq	#0,%d7
	lea	(%a2,%d6.l*2),%a3
	move.b	1+\ang,%d7	|save low byte
	move.w	(%a3),%d6
	move.w	2(%a3),\s
	sub.w	%d6,\s
	muls.w	%d7,\s	|mul by fraction
	asr.l	#8,\s
	add.w	%d6,\s	|add in frac part
	move.w	128(%a3),%d6
	move.w	130(%a3),\c
	sub.w	%d6,\c
	muls.w	%d7,\c	|mul by fraction
	asr.l	#8,\c
	add.w	%d6,\c	|add in frac part
	.endm

	.balign	4
|compute a rotation matrix from three angles. takes dest matrix,
|angles vector.  returns dest matrix.
|
|the sines and cosines are multiples of 4, so without the lowest two bits the products are
|fixmul(4*a,4*b) = a*b >> 12, and fixmul(4*a,b) = a*b >> 14 with b up to 1.0, both below 2^31
vm_angles_2_matrix:
	movem.l	%d3-%d7/%a2-%a3,-(%sp)
	lea	sin_table,%a2

|get sines & cosines
	sincos_w pitch(%a1),%d0,%d1
	sincos_w bank(%a1),%d2,%d3
	sincos_w head(%a1),%d4,%d5
	ext.l	%d0	|sinp
	moveq	#12,%d6

|now calculate the 9 elements

	move.l	%d0,%d7
	neg.l	%d7
	lsl.l	#2,%d7
	move.l	%d7,m6(%a0)	|m6=-sp

	move.w	%d1,%d7
	muls.w	%d4,%d7
	asr.l	%d6,%d7
	move.l	%d7,m3(%a0)	|m3=shcp

	move.w	%d1,%d7
	muls.w	%d2,%d7
	asr.l	%d6,%d7
	move.l	%d7,m4(%a0)	|m4=sbcp

	move.w	%d1,%d7
	muls.w	%d3,%d7
	asr.l	%d6,%d7
	move.l	%d7,m5(%a0)	|m5=cbcp

	muls.w	%d5,%d1
	asr.l	%d6,%d1
	move.l	%d1,m9(%a0)	|m9=chcp

	move.w	%d2,%d1
	muls.w	%d4,%d1
	muls.w	%d3,%d4
	asr.l	%d6,%d1	|save sbsh
	muls.w	%d5,%d2
	asr.l	%d6,%d4	|save cbsh
	muls.w	%d5,%d3
	asr.l	%d6,%d2	|save sbch
	asr.l	%d6,%d3	|save cbch
	moveq	#14,%d6

	move.l	%d1,%d5
	muls.l	%d0,%d5
	move.l	%d3,%d7
	asr.l	%d6,%d5
	muls.l	%d0,%d7
	add.l	%d3,%d5
	asr.l	%d6,%d7
	move.l	%d5,m1(%a0)	|m1=cbch+sbspsh
	add.l	%d1,%d7
	move.l	%d4,%d5
	move.l	%d7,m8(%a0)	|m8=sbsh+cbchsp

	muls.l	%d0,%d5
	muls.l	%d2,%d0
	asr.l	%d6,%d5
	asr.l	%d6,%d0
	sub.l	%d2,%d5
	sub.l	%d4,%d0
	move.l	%d5,m2(%a0)	|m2=cbshsp-sbch
	move.l	%d0,m7(%a0)	|m7=sbchsp-cbsh

	movem.l	(%sp)+,%d3-%d7/%a2-%a3
	rts

	.equ	V2M_X,0
	.equ	V2M_Y,12
	.equ	V2M_Z,24
	.equ	V2M_FRAME,36

	.balign	4
|create a rotation matrix from one or two vectors.
|requires forward vec, and assumes zero bank if up & right vecs==NULL
|up/right vector need not be exactly perpendicular to forward vec
|takes matrix, forward vec, up vec, right vec.
|returns matrix.
|Note: this routine loses precision as the forward vector approaches
|straigt up or down (I think)
vm_vector_2_matrix:
	movem.l	%a2-%a3,-(%sp)
	lea	-V2M_FRAME(%sp),%sp
	move.l	%a0,%a2	|save matrix

	lea	V2M_Z(%sp),%a0
	vm_copy	%a0,%a1,%d0

	move.l	V2M_FRAME+12(%sp),%d0	|up vector present?
	jne	use_up_vec	|..yep

	move.l	V2M_FRAME+16(%sp),%d0	|right vector present?
	jeq	just_forward_vec	|..nope
|use_right_vec
	move.l	%d0,%a3	|save right vec

	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	bad_vector2

	lea	V2M_X(%sp),%a0
	vm_copy	%a0,%a3,%d0
	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	bad_vector2

	pea	V2M_X(%sp)
	lea	4+V2M_Y(%sp),%a0
	lea	4+V2M_Z(%sp),%a1
	jbsr	vm_vec_crossprod	|get y = z cross x
	addq.l	#4,%sp

|normalize new perpendicular vector
	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	bad_vector2

|now recompute right vector, in case it wasn't entirely perpendiclar

	pea	V2M_Z(%sp)
	lea	4+V2M_X(%sp),%a0
	lea	4+V2M_Y(%sp),%a1
	jbsr	vm_vec_crossprod	|x = y cross z
	addq.l	#4,%sp

	jra	copy_into_matrix

|use forward and up vectors
use_up_vec:
	move.l	%d0,%a3	|save up vec

	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	bad_vector2

	lea	V2M_Y(%sp),%a0
	vm_copy	%a0,%a3,%d0
	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	bad_vector2

	pea	V2M_Z(%sp)
	lea	4+V2M_X(%sp),%a0
	lea	4+V2M_Y(%sp),%a1
	jbsr	vm_vec_crossprod	|get x vector
	addq.l	#4,%sp

|normalize new perpendicular vector
	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	bad_vector2

|now recompute up vector, in case it wasn't entirely perpendiclar

	pea	V2M_X(%sp)
	lea	4+V2M_Y(%sp),%a0
	lea	4+V2M_Z(%sp),%a1
	jbsr	vm_vec_crossprod
	addq.l	#4,%sp

copy_into_matrix:
	.equ	ofs,0
	.rept	9
	move.l	ofs(%sp),ofs(%a2)
	.equ	ofs,ofs+4
	.endr

done_v2m:
	move.l	%a2,%a0
	lea	V2M_FRAME(%sp),%sp
	movem.l	(%sp)+,%a2-%a3
	rts

|one of the non-forward vectors caused a problem, so ignore them and
|use just the forward vector
bad_vector2:

|only the forward vector is present
just_forward_vec:
	lea	V2M_Z(%sp),%a0
	jbsr	vm_vec_normalize
	tst.l	%d0
	jeq	done_v2m	|0-len vec

	lea	fvec(%a2),%a0
	lea	V2M_Z(%sp),%a1
	vm_copy	%a0,%a1,%d0

	move.l	V2M_Z(%sp),%d0
	or.l	V2M_Z+8(%sp),%d0	|check both x & z == 0
	jne	not_up

|forward vector is straight up (or down)

	move.l	#f1_0,m1(%a2)
	move.l	#-f1_0,%d0
	tst.l	V2M_Z+4(%sp)	|get y sign
	jpl	1f
	neg.l	%d0	|make sign correct
1:	move.l	%d0,m8(%a2)
	moveq	#0,%d0
	move.l	%d0,m4(%a2)
	move.l	%d0,m7(%a2)
	move.l	%d0,m2(%a2)
	move.l	%d0,m5(%a2)
	jra	done_v2m

not_up:
	move.l	V2M_Z+8(%sp),V2M_X(%sp)
	clr.l	V2M_X+4(%sp)
	move.l	V2M_Z(%sp),%d0
	neg.l	%d0
	move.l	%d0,V2M_X+8(%sp)
	lea	V2M_X(%sp),%a0
	jbsr	vm_vec_normalize

	lea	rvec(%a2),%a0
	lea	V2M_X(%sp),%a1
	vm_copy	%a0,%a1,%d0

	move.l	%a1,-(%sp)	|scr1 = x
	lea	4+V2M_Y(%sp),%a0	|dest = y
	lea	4+V2M_Z(%sp),%a1	|src0 = z
	jbsr	vm_vec_crossprod
	addq.l	#4,%sp

	move.l	%a0,%a1
	lea	uvec(%a2),%a0
	vm_copy	%a0,%a1,%d0
	jra	done_v2m

	.balign	4
|rotate a vector by a rotation matrix
|takes dest vector, src vector, matrix. returns dest vector
vm_vec_rotate:
	movem.l	%d3-%d6/%a2,-(%sp)
	move.l	24(%sp),%a2
	fixsum3	%a1,0,4,8,%a2,m1,m4,m7,%d0,%d1,%d2,%d3,%d4,%d5,%d6
	move.l	%d0,(%a0)
	fixsum3	%a1,0,4,8,%a2,m2,m5,m8,%d0,%d1,%d2,%d3,%d4,%d5,%d6
	move.l	%d0,4(%a0)
	fixsum3	%a1,0,4,8,%a2,m3,m6,m9,%d0,%d1,%d2,%d3,%d4,%d5,%d6
	move.l	%d0,8(%a0)
	movem.l	(%sp)+,%d3-%d6/%a2
	rts

	.balign	4
|transpose a matrix in place.  Takes matrix. returns matrix
vm_transpose_matrix:
	move.l	m2(%a0),%d0
	move.l	m4(%a0),%d1
	move.l	%d0,m4(%a0)
	move.l	%d1,m2(%a0)

	move.l	m3(%a0),%d0
	move.l	m7(%a0),%d1
	move.l	%d0,m7(%a0)
	move.l	%d1,m3(%a0)

	move.l	m6(%a0),%d0
	move.l	m8(%a0),%d1
	move.l	%d0,m8(%a0)
	move.l	%d1,m6(%a0)
	rts

	.balign	4
|copy and transpose a matrix.  Takes dest, src. returns dest
vm_copy_transpose_matrix:
	move.l	m1(%a1),m1(%a0)
	move.l	m2(%a1),m4(%a0)
	move.l	m3(%a1),m7(%a0)
	move.l	m4(%a1),m2(%a0)
	move.l	m5(%a1),m5(%a0)
	move.l	m6(%a1),m8(%a0)
	move.l	m7(%a1),m3(%a0)
	move.l	m8(%a1),m6(%a0)
	move.l	m9(%a1),m9(%a0)
	rts

	.balign	4
|mulitply 2 matrices, fill in dest.  returns ptr to dest
|takes dest, src0, scr1
vm_matrix_x_matrix:
	movem.l	%d3-%d7/%a2,-(%sp)
	move.l	28(%sp),%a2
	moveq	#3-1,%d7
|m1,m2,m3, then m4,m5,m6, then m7,m8,m9
1:	fixsum3	%a1,m1,m2,m3,%a2,m1,m4,m7,%d0,%d1,%d2,%d3,%d4,%d5,%d6
	move.l	%d0,m1(%a0)
	fixsum3	%a1,m1,m2,m3,%a2,m2,m5,m8,%d0,%d1,%d2,%d3,%d4,%d5,%d6
	move.l	%d0,m2(%a0)
	fixsum3	%a1,m1,m2,m3,%a2,m3,m6,m9,%d0,%d1,%d2,%d3,%d4,%d5,%d6
	addq.l	#4,%a1
	move.l	%d0,m3(%a0)
	addq.l	#4,%a0
	dbra	%d7,1b
	movem.l	(%sp)+,%d3-%d7/%a2
	lea	-12(%a0),%a0
	rts

	.balign	4
|computes the delta angle between two vectors
|two entry points: normalized and non-normalized vectors
|takes two vectors, optional forward vector
|the unnormalized version normalizes both vectors in place
|returns delta angle
|if the forward vector is NULL, the absolute values of the delta angle
|is returned.  If it is specified, the rotation around that vector from
|the first to the second vector is returned.
vm_vec_delta_ang:
	movem.l	%a0-%a1,-(%sp)
	jbsr	vm_vec_normalize
	move.l	4(%sp),%a0
	jbsr	vm_vec_normalize
	movem.l	(%sp)+,%a0-%a1

vm_vec_delta_ang_norm:
	movem.l	%a0-%a1,-(%sp)
	jbsr	vm_vec_dotprod
	jbsr	fix_acos	|now angle in d0
	movem.l	(%sp)+,%a0-%a1
	tst.l	4(%sp)	|get forward vec
	jeq	done_vda	|null
|do cross product to find sign of angle
	move.l	%d0,-(%sp)	|save angle
	lea	-12(%sp),%sp
	move.l	%a1,-(%sp)
	move.l	%a0,%a1
	lea	4(%sp),%a0	|new vec
	jbsr	vm_vec_crossprod
	addq.l	#4,%sp
	move.l	20(%sp),%a1	|forward vec
	jbsr	vm_vec_dotprod
	lea	12(%sp),%sp
	move.l	%d0,%d1	|get sign
	move.l	(%sp)+,%d0	|get angle
	tst.l	%d1
	jpl	done_vda
	neg.w	%d0	|make sign correct
done_vda:
	rts

	.balign	4
|compute the distance from a point to a plane.  takes the point to check,
|the normalized normal of the plane, and a point on the plane.
|returns distance
|distance is signed, so negative dist is on the back of the plane
vm_dist_to_plane:
	move.l	(%a0)+,%d0
	move.l	(%a0)+,%d1
	move.l	(%a0),%d2
	move.l	4(%sp),%a0
	subq.l	#4,%sp
	sub.l	(%a0)+,%d0	|vector plane -> point
	move.l	%d0,(%sp)
	fmove.l	(%sp),%fp0
	sub.l	(%a0)+,%d1
	move.l	%d1,(%sp)
	fmul.l	(%a1)+,%fp0
	sub.l	(%a0),%d2
	fmove.l	(%sp),%fp1
	move.l	%d2,(%sp)
	fmul.l	(%a1)+,%fp1
	fadd.x	%fp1,%fp0
	fmove.l	(%sp),%fp1
	fmul.l	(%a1),%fp1
	fadd.x	%fp1,%fp0
	dot_result 4
	rts

	.balign	4
|extract the angles from a matrix.  takes angvec, matrix, fills in angvec
vm_extract_angles_matrix:
	movem.l	%d3/%a2-%a3,-(%sp)
	subq.l	#8,%sp
	move.l	%a0,%a2
	move.l	%a1,%a3

|extract heading & pitch from forward vector

	move.l	m9(%a3),%d0	|ch
	move.l	m3(%a3),%d1	|sh

	move.l	%d1,%d2	|check for z==x==0
	or.l	%d0,%d2
	jeq	zero_head	|zero, use head=0
	jbsr	fix_atan2
zero_head:
	move.w	%d0,head(%a2)	|save heading

	move.l	%sp,%a0
	lea	4(%sp),%a1
	jbsr	fix_sincos	|get back sh

	move.l	(%sp),%d1	|sine
	move.l	%d1,%d2
	jpl	1f
	neg.l	%d2	|abs(sine)
1:	move.l	4(%sp),%d3	|cos
	move.l	%d3,%d0
	jpl	2f
	neg.l	%d0	|abs(cos)
2:	cmp.l	%d2,%d0	|which is larger?
	jgt	use_cos

|sine is larger, so use it
	move.l	m3(%a3),%d0	|cp = shcp / sh
	jra	get_cosp

|cosine is larger, so use it
use_cos:
	move.l	%d3,%d1
	move.l	m9(%a3),%d0	|get chcp
get_cosp:
	fixdiv	%d0,%d1,%d2	|cp = chcp / ch

	move.l	%d0,%d3	|save cp

|d0 = x (cos p)
	move.l	m6(%a3),%d1	|fvec.y = -sp
	neg.l	%d1	|d1 = y (sin)
	move.l	%d1,%d2	|check for z==x==0
	or.l	%d0,%d2
	jeq	zero_pitch	|bogus vec, set p=0
	jbsr	fix_atan2
zero_pitch:
	move.w	%d0,pitch(%a2)

	tst.l	%d3	|get cp
	jeq	cp_zero

	move.l	m4(%a3),%d1	|m4 = sbcp
	fixdiv	%d1,%d3,%d2	|get sb

	move.l	m5(%a3),%d0	|get cbcp
	fixdiv	%d0,%d3,%d2	|get cb
	move.l	%d1,%d2	|check for z==x==0
	or.l	%d0,%d2
	jeq	zero_bank	|bogus vec, set n=0
	jbsr	fix_atan2
zero_bank:
	move.w	%d0,bank(%a2)

m_extract_done:
	move.l	%a2,%a0
	addq.l	#8,%sp
	movem.l	(%sp)+,%d3/%a2-%a3
	rts

|the cosine of pitch is zero.  we're pitched straight up. say no bank
cp_zero:
	clr.w	bank(%a2)	|no bank
	jra	m_extract_done

	.balign	4
|extract the angles from a vector, assuming zero bank.
|takes angvec, vec, returns angvec
|note versions for normalized and not normalized vector
vm_extract_angles_vector:
	lea	-12(%sp),%sp
	move.l	%a0,-(%sp)
	lea	4(%sp),%a0
	jbsr	vm_vec_copy_normalize
	move.l	(%sp)+,%a0
	move.l	%sp,%a1
	tst.l	%d0	|mag
	jeq	extract_done
	jbsr	vm_extract_angles_vector_normalized
extract_done:
	lea	12(%sp),%sp
	rts

	.balign	4
vm_extract_angles_vector_normalized:
	movem.l	%a2-%a3,-(%sp)
	move.l	%a0,%a2
	move.l	%a1,%a3

	clr.w	bank(%a2)	|always zero bank

	move.l	4(%a3),%d0
	neg.l	%d0
	jbsr	fix_asin
	move.w	%d0,pitch(%a2)	|p = asin(-y)

	move.l	8(%a3),%d0
	move.l	(%a3),%d1
	move.l	%d1,%d2
	or.l	%d0,%d2
	jeq	zero_head2	|check for up vector

	jbsr	fix_atan2
zero_head2:
	move.w	%d0,head(%a2)	|h = atan2(x,z) (or zero)

	move.l	%a2,%a0
	movem.l	(%sp)+,%a2-%a3
	rts

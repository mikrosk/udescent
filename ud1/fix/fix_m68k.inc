| Fixed-point macros for the m68k assembly, see fix.inc for the x86 ones.
| None of them uses an instruction which the 68060 lacks.
|
| Arguments are registers: d.. data, a.. address, fp.. floating-point. \k holds the constant 16.
| The fpcr must be 0 (extended precision, round to nearest), as the C startup leaves it.

#ifndef FIX_M68K_INC
#define FIX_M68K_INC

|Some handy constants

	.equ	f0_0,0
	.equ	f1_0,0x10000
	.equ	f2_0,0x20000
	.equ	f3_0,0x30000
	.equ	f10_0,0xa0000
	.equ	f0_5,0x8000
	.equ	f0_1,0x199a

|Macros

|fixed-point multiply: a = a*b >> 16, rounded down, high bits lost, like imul + shrd.
|in: a b k=16	out: a	changed: b t1 t2
.macro	fixmul	a,b,t1,t2,k
	move.l	\b,\t2
	move.l	\a,\t1
	mulu.w	\b,\t1
	asr.l	\k,\t2
	lsr.l	\k,\t1
	muls.l	\a,\t2
	asr.l	\k,\a
	and.l	#0xffff,\b
	muls.l	\b,\a
	add.l	\t2,\a
	add.l	\t1,\a
	.endm

|prepare b as a factor for fixmuls
|in: b k=16	out: bh=high word, sign-extended; b=low word, zero-extended
.macro	fixsplit	b,bh,k
	move.l	\b,\bh
	and.l	#0xffff,\b
	asr.l	\k,\bh
	.endm

|fixed-point multiply by a factor from fixsplit: a = a*b >> 16, rounded down
|in: a bl bh k=16	out: a	changed: t1 t2
.macro	fixmuls	a,bl,bh,t1,t2,k
	move.l	\a,\t1
	move.l	\a,\t2
	mulu.w	\bl,\t1
	asr.l	\k,\a
	lsr.l	\k,\t1
	muls.l	\bh,\t2
	muls.l	\bl,\a
	add.l	\t2,\a
	add.l	\t1,\a
	.endm

|sum of three products, a 64-bit sum rounded down at the end like imul/add/adc + shrd:
|sum = (m0(ma)*n0(na) + m1(ma)*n1(na) + m2(ma)*n2(na)) >> 16, high bits lost.
|m0-n2 are offsets of longs in memory.
|in: ma na	out: sum	changed: lo c z t1 t2 t3
.macro	fixsum3	ma,m0,m1,m2,na,n0,n1,n2,sum,lo,c,z,t1,t2,t3
	move.w	\m0(\ma),\sum
	moveq	#0,\lo
	move.w	\n0(\na),\t3
	ext.l	\sum
	move.w	\m0+2(\ma),\lo
	ext.l	\t3
	muls.l	\n0(\na),\sum
	muls.l	\lo,\t3
	mulu.w	\n0+2(\na),\lo
	add.l	\t3,\sum
	moveq	#0,\c

	move.w	\m1(\ma),\t1
	moveq	#0,\t2
	move.w	\n1(\na),\t3
	ext.l	\t1
	move.w	\m1+2(\ma),\t2
	ext.l	\t3
	muls.l	\n1(\na),\t1
	muls.l	\t2,\t3
	mulu.w	\n1+2(\na),\t2
	add.l	\t1,\sum
	add.l	\t2,\lo
	addx.l	\c,\c
	add.l	\t3,\sum
	move.w	\m2(\ma),\t1

	moveq	#0,\t2
	move.w	\n2(\na),\t3
	ext.l	\t1
	move.w	\m2+2(\ma),\t2
	ext.l	\t3
	moveq	#0,\z
	muls.l	\n2(\na),\t1
	muls.l	\t2,\t3
	mulu.w	\n2+2(\na),\t2
	add.l	\t1,\sum
	add.l	\t2,\lo
	addx.l	\z,\c
	add.l	\t3,\sum
	move.w	\c,\lo
	swap	\lo
	add.l	\lo,\sum
	.endm

|fixed-point divide: a = a*65536 / b, rounded towards zero, like shl + idiv.
|A quotient of more than 32 bits gives 0x7fffffff or 0x80000000.
|b: data register, or a memory operand if a second one is no problem
|in: a b	out: a	changed: t fp0
.macro	fixdiv	a,b,t
	fmove.l	\a,%fp0
	move.l	\b,\t
	fdiv.l	\b,%fp0
	eor.l	\a,\t
	add.l	\t,\t
	subx.l	\t,\t
	fmul.s	#0x47800000,%fp0	|65536.0
	fadd.d	fix_trunc(\t\().l*8),%fp0
	fmove.l	%fp0,\a
	.endm

|fixed-point multiply and divide: a = a*b / c, rounded towards zero, like imul + idiv.
|Overflow as in fixdiv. b, c: data registers or memory operands
|in: a b c	out: a	changed: t fp0
.macro	fixmuldiv	a,b,c,t
	fmove.l	\a,%fp0
	fmul.l	\b,%fp0
	move.l	\b,\t
	fdiv.l	\c,%fp0
	eor.l	\a,\t
	move.l	\c,\a
	eor.l	\a,\t
	add.l	\t,\t
	subx.l	\t,\t
	fadd.d	fix_trunc(\t\().l*8),%fp0
	fmove.l	%fp0,\a
	.endm

|rounds the square root of a sum of squares, as the integer iteration of the PC version does.
|in: fp0=the sum, an integer >= 0	out: d0=root, Z set if it is 0, fp1=d0 as a signed number	changed: fp2
|a sum of 2^63 or more gives 0
.macro	sqrt_fp0
	fsqrt.x	%fp0,%fp1
	fadd.s	#0x5f000000,%fp1	|2^63 leaves the integer in the low longword
	fmove.x	%fp1,-(%sp)
	fsub.s	#0x5f000000,%fp1
	move.l	8(%sp),%d0
	lea	12(%sp),%sp
	jmi	9f
8:	.subsection 1
9:	jbsr	fix_sqrt_big
	jra	8b
	.previous
	.endm

|copies one vector to another
|in: dest src address registers	changed: t
.macro	vm_copy	dest,src,t
	move.l	(\src),\t
	move.l	\t,(\dest)
	move.l	4(\src),\t
	move.l	\t,4(\dest)
	move.l	8(\src),\t
	move.l	\t,8(\dest)
	.endm

#endif

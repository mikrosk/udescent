| Source for clipper
| Translated from 3d/clipper.asm.

#include "3d_m68k.inc"

	.bss
	.balign	4

|buffer of temp points for when clipping creates a new point
temp_points:	.skip	MAX_POINTS_IN_POLY*sizeof_g3s_point

	.data
	.balign	4

	.globl	free_point_num

free_points:
	.set	p,0
	.rept	MAX_POINTS_IN_POLY
	 .long	temp_points+p
	 .set	p,p+sizeof_g3s_point
	.endr

free_point_num:	.long	0


	.text

	.globl	free_temp_point,clip_line,clip_polygon

	.balign	4
bias31:	bias31_const

|get a temporary point. returns \p=point. changes \t
.macro	get_temp_point p,t
	move.l	free_point_num,\t
	addq.l	#1,free_point_num
	move.l	free_points(\t\().l*4),\p
	move.b	#PF_TEMP_POINT,p3_flags(\p)	|clear proj,set temp
	.endm

|free a temporary point. takes a0=point. changes d0
free_temp_point:
	move.l	free_point_num,%d0
	subq.l	#1,%d0
	move.l	%a0,free_points(%d0.l*4)
	move.l	%d0,free_point_num
	rts

|the fraction kn/kd of clip_edge and a temporary on the stack
	.equ	CLIP_TMP,0
	.equ	CLIP_DIFF,12
	.equ	CLIP_KN,16
	.equ	CLIP_KD,20
	.equ	CLIP_SIZE,24

|clip a particular value (eg. x, y, u).
|assumes a0,a1=start,end points, a2=dest point, fp0=fraction, fp2=bias31
|stores new value and returns it in d0. changes d1 d2
.macro	clip_value ofs
	move.l	\ofs(%a1),%d0		|end
	sub.l	\ofs(%a0),%d0		|-start
	move.l	%d0,CLIP_DIFF(%sp)
	fabs.l	CLIP_DIFF(%sp),%fp1
	add.l	%d0,%d0
	subx.l	%d1,%d1			|sign of the difference
	fmul.x	%fp0,%fp1
	move.l	#0x40000000,%d2		|takes off the constant
	eor.l	%d1,%d2
	sub.l	%d1,%d2			|once for the constant, once for the quotient
	sub.l	%d1,%d2
	add.l	\ofs(%a0),%d2		|+start
	fadd.x	%fp2,%fp1
	fmove.x	%fp1,CLIP_TMP(%sp)
	cmp.w	#BIAS31_EXP,CLIP_TMP(%sp)
	beq.s	8f
	bsr	clip_exact
	add.l	\ofs(%a0),%d0
	bra.s	9f
8:	move.l	CLIP_TMP+4(%sp),%d0
	eor.l	%d1,%d0
	add.l	%d2,%d0
9:	move.l	%d0,\ofs(%a2)
	.endm

|clips an edge against one plane.
|takes a0 (on),a1 (off)=points, d3=plane flag (1,2,4,8 = left,right,bot,top)
|returns a0=clipped point (new), d0=codes
|changes d1 d2 a1 a2 fp0-fp2
clip_edge:
	lea	-CLIP_SIZE(%sp),%sp

|compute clipping value k = (xs-zs) / (xs-xe-zs+ze)
|use x or y as appropriate, and negate x/y value as appropriate

	move.l	p3_x(%a0),%d1	|d1 = xs
	move.l	p3_x(%a1),%d2	|d2 = xe

	moveq	#CC_OFF_TOP+CC_OFF_BOT,%d0	|top or bot (y)?
	and.l	%d3,%d0
	beq.s	not_y
	move.l	p3_y(%a0),%d1	|d1 = ys
	move.l	p3_y(%a1),%d2	|d2 = ye
not_y:
	moveq	#CC_OFF_LEFT+CC_OFF_BOT,%d0	|right or top (neg)?
	and.l	%d3,%d0
	beq.s	not_neg
	neg.l	%d1
	neg.l	%d2
not_neg:
	sub.l	p3_z(%a0),%d1	|d1 = xs-zs
	move.l	%d1,CLIP_KN(%sp)
	fmove.l	CLIP_KN(%sp),%fp0
	sub.l	%d1,%d2		|d2 = xe-xs+zs
	neg.l	%d2
	add.l	p3_z(%a1),%d2	|d2 = xs-xe-zs+ze
	move.l	%d2,CLIP_KD(%sp)
	fmove.x	bias31(%pc),%fp2
	fdiv.l	CLIP_KD(%sp),%fp0

|now frac=d1/d2. An on point and an off point give d1 <= 0 and d2 < 0.
	tst.l	%d1
	bgt	frac_neg
	tst.l	%d2
	bge	frac_neg
frac_ok:
	get_temp_point %a2,%d0		|ret a2=point

	clip_value p3_x
	move.l	%d0,p3_z(%a2)	|assume z=x

	clip_value p3_y

	moveq	#CC_OFF_TOP+CC_OFF_BOT,%d1	|top or bot (y)?
	and.l	%d3,%d1
	beq.s	not_y2
	move.l	%d0,p3_z(%a2)	|z=y
not_y2:

|check if uv values present, and clip if so
	btst	#3,p3_flags(%a0)	|uv values here (PF_UVS)?
	beq	no_clip_uv	|..nope

	clip_value p3_u
	clip_value p3_v
	or.b	#PF_UVS,p3_flags(%a2)	|new point has uv set
no_clip_uv:

|check if lv values present, and clip if so
	btst	#4,p3_flags(%a0)	|lv values here (PF_LVS)?
	beq.s	no_clip_lv	|..nope

	clip_value p3_l
	or.b	#PF_LVS,p3_flags(%a2)	|new point has lv set
no_clip_lv:

|negate z if clipping against left or bot
	moveq	#CC_OFF_LEFT+CC_OFF_BOT,%d1	|right or top (neg)?
	and.l	%d3,%d1
	beq.s	not_neg2
	neg.l	p3_z(%a2)	|z=-x (or -y)
not_neg2:

	lea	CLIP_SIZE(%sp),%sp
	move.l	%a2,%a0		|return correct point
	jmp	g3_code_point	|returns d0=codes, keeps a0

|coordinates so large that a difference wrapped: every value takes clip_exact
frac_neg:
	fmove.s	#0x7f800000,%fp0	|infinity
	bra	frac_ok

|CLIP_DIFF*kn/kd, called by clip_value if its result does not fit
|returns d0, the largest number of its sign if the quotient does not fit. changes d1 fp1
clip_exact:
	fmove.l	4+CLIP_DIFF(%sp),%fp1
	fmul.l	4+CLIP_KN(%sp),%fp1
	move.l	4+CLIP_DIFF(%sp),%d1
	move.l	4+CLIP_KN(%sp),%d0
	eor.l	%d0,%d1
	move.l	4+CLIP_KD(%sp),%d0
	eor.l	%d0,%d1
	add.l	%d1,%d1
	fdiv.l	4+CLIP_KD(%sp),%fp1
	subx.l	%d1,%d1			|sign of the quotient
|a 68040 raises an exception at a fmove.l to a register if the number does not fit
	fcmp.s	#0x4f000000,%fp1	|2^31
	fbuge	1f
	fcmp.s	#0xcf000000,%fp1	|-2^31
	fbule	1f
	fadd.d	fix_trunc(%d1.l*8),%fp1
	fmove.l	%fp1,%d0
	rts
1:	move.l	#0x7fffffff,%d0
	sub.l	%d1,%d0			|0x80000000 if negative
	rts


|clips a line to the viewing pyramid.
|takes a0,a1=points (pointers), d0=codes_or
|return a0,a1=clipped points, one or both new
|changes d0-d2 fp0-fp2
clip_line:
	movem.l	%d3-%d4/%a2-%a4,-(%sp)

	move.l	%a0,%a3
	move.l	%a1,%a4
	moveq	#1,%d3		|plane flag
	move.l	%d0,%d4

l_plane_loop:
	move.l	%d3,%d0		|off this plane?
	and.b	%d4,%d0
	beq.s	l_not_this_plane

	and.b	p3_codes(%a3),%d0	|this one on?
	beq.s	order_ok	|..yep
	exg	%a3,%a4		|..nope
order_ok:
	move.l	%a3,%a0
	move.l	%a4,%a1
	bsr	clip_edge	|a0=on, a1=off
	move.l	%a0,%d1
	move.l	%a4,%a0		|get discarded point
	move.l	%d1,%a4
	move.b	%d0,%d4		|new codes

|see if must free rejected point
	btst	#2,p3_flags(%a0)	|PF_TEMP_POINT
	beq.s	not_temp_line
	bsr	free_temp_point
not_temp_line:

	move.b	p3_codes(%a3),%d0
	move.b	%d0,%d1
	and.b	%d4,%d1		|clipped away?
	bne.s	l_clipped_away	|..yep
	or.b	%d0,%d4		|get new codes_or
l_not_this_plane:
	add.l	%d3,%d3		|next plane
	cmp.l	#16,%d3		|done?
	bne.s	l_plane_loop	|..nope

l_clipped_away:
	move.l	%a3,%a0
	move.l	%a4,%a1
	movem.l	(%sp)+,%d3-%d4/%a2-%a4
	rts


|clips the list a3 against plane d3 into the list a4, d6=number of verts
|returns a4=end of new list, d4=codes_or, d5=codes_and
|changes d0-d2 d7 a0-a3 a5 fp0-fp2
clip_plane:

|copy first two verts to end
	move.l	(%a3),(%a3,%d6.l*4)
	move.l	4(%a3),4(%a3,%d6.l*4)

	move.l	%d6,%d7		|loop variable

	addq.l	#4,%a3		|point at second

	moveq	#0,%d4		|initialize codes
	moveq	#-1,%d5

point_loop:
	move.l	(%a3)+,%a5	|get current point

|go though list of points.

	move.b	p3_codes(%a5),%d0	|cur point off?
	move.b	%d0,%d1
	and.b	%d3,%d1
	beq.s	cur_not_off	|..nope

|cur point is off. check prev and next

	move.l	-8(%a3),%a0	|get prev
	move.b	p3_codes(%a0),%d1	|prev off?
	and.b	%d3,%d1
	bne.s	prev_off	|..yup, so nothing to clip

|must clip cur (off screen) to prev (on screen)

	move.l	%a5,%a1		|a0=on screen, a1=off screen
	bsr	clip_edge

	move.l	%a0,(%a4)+	|store in dest list
	or.b	%d0,%d4		|update codes_or
	and.b	%d0,%d5		|update codes_and

prev_off:
	move.l	(%a3),%a0	|get next
	move.b	p3_codes(%a0),%d1	|next off?
	and.b	%d3,%d1
	bne.s	next_off	|..yes

|must clip cur (off screen) to next (on screen)

	move.l	%a5,%a1		|a0=on screen, a1=off screen
	bsr	clip_edge

	move.l	%a0,(%a4)+	|store in dest list
	or.b	%d0,%d4		|update codes_or
	and.b	%d0,%d5		|update codes_and

next_off:

|see if must free discarded point
	btst	#2,p3_flags(%a5)	|PF_TEMP_POINT
	beq.s	do_next_point
	cmp.l	%d6,%d7		|first point? the last point looks at it
	beq.s	do_next_point	|as its next, so it is freed after the loop
	move.l	%a5,%a0
	bsr	free_temp_point
	bra.s	do_next_point

cur_not_off:
	move.l	%a5,(%a4)+	|store cur in dest buffer
	or.b	%d0,%d4		|update codes_or
	and.b	%d0,%d5		|update codes_and

do_next_point:
	subq.l	#1,%d7
	bne.s	point_loop

|free the first point now if it was discarded
	move.l	(%a3),%a0	|first point, copied to the end
	move.b	p3_codes(%a0),%d0	|off?
	and.b	%d3,%d0
	beq.s	first_kept
	btst	#2,p3_flags(%a0)	|PF_TEMP_POINT
	bne	free_temp_point
first_kept:
	rts


|3d clip a polygon.
|takes a0=src list, a1=dest list, d0=nverts, d1=codes_or
|returns a0=list of clipped points, some of them new, d0=new nverts, d1=codes_or, d2=codes_and
|a0 at exit will be either of a0,a1 at entry
|changes a1 fp0-fp2
clip_polygon:
	movem.l	%d3-%d7/%a2-%a6,-(%sp)

	move.l	%d0,%d6
	move.l	%a0,%a6		|src
	move.l	%a1,%a4		|dest
	move.b	%d1,%d4		|codes_or
	moveq	#0,%d5

|now loop through each plane, a-clipping as we go

	moveq	#1,%d3		|plane flag

|clipping from (a6) -> (a4)
p_plane_loop:
	move.l	%d3,%d0		|off this plane?
	and.b	%d4,%d0
	beq.s	p_not_this_plane

	move.l	%a6,%a3
	move.l	%a4,-(%sp)	|save dest ptr

|clip against this plane
	bsr	clip_plane

|done clip for this plane
	move.l	%a4,%d6		|end of dest loop
	move.l	%a6,%a4		|new dest = old src
	move.l	(%sp)+,%a6	|get start of dest buffer
	sub.l	%a6,%d6		|get delta
	lsr.l	#2,%d6		|get new vert count

	tst.b	%d5		|check new codes_and
	bne.s	p_clipped_away	|polygon all off screen

p_not_this_plane:
	add.l	%d3,%d3		|next plane
	cmp.l	#16,%d3		|done?
	bne.s	p_plane_loop	|..nope

p_clipped_away:
	move.l	%d6,%d0		|new value
	move.l	%a6,%a0
	move.b	%d4,%d1
	move.b	%d5,%d2
	movem.l	(%sp)+,%d3-%d7/%a2-%a6
	rts


|should I write a combined clipper/projector?

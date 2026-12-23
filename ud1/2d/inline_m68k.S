| The instructions of the #pragma aux lines in the C files of 2d and in main/fvi.c, for the m68k.

	.text

| Byte loops for up to 3 pixels, long words to aligned destinations otherwise:
| the destination can be video memory.

| 2d/bitblt.c

| void gr_linear_movsd(ubyte * src, ubyte * dest, int num_pixels )
	.balign	4
	.globl	gr_linear_movsd
gr_linear_movsd:
	subq.l	#4,%d0
	jlt	6f			| too short to align
	move.l	%a1,%d1
	btst	#0,%d1
	jeq	1f
	move.b	(%a0)+,(%a1)+
	subq.l	#1,%d0
1:	move.l	%a1,%d1
	btst	#1,%d1
	jeq	2f
	move.w	(%a0)+,(%a1)+
	subq.l	#2,%d0
2:	tst.l	%d0
	jlt	4f
3:	move.l	(%a0)+,(%a1)+
	subq.l	#4,%d0
	jge	3b
4:	btst	#1,%d0
	jeq	5f
	move.w	(%a0)+,(%a1)+
5:	btst	#0,%d0
	jeq	8f
	move.b	(%a0)+,(%a1)+
	rts
6:	addq.l	#3,%d0
	jlt	8f
7:	move.b	(%a0)+,(%a1)+
	subq.l	#1,%d0
	jge	7b
8:	rts

| copies the pixels of %d0 which are not 255 to (%a1)
	.macro	STORE4_MASKED
	.irp	pixel,0,1,2,3
	rol.l	#8,%d0
	cmp.b	#255,%d0
	jeq	.Lskip\@_\pixel
	move.b	%d0,\pixel(%a1)
.Lskip\@_\pixel:
	.endr
	.endm

| jumps to \mixed if one of the bytes of %d0 is 255. \c holds 0xfefefefe.
	.macro	TEST4_MASKED	t,c,mixed
	move.l	\c,\t
	sub.l	%d0,\t
	and.l	%d0,\t
	and.l	#0x80808080,\t
	jne	\mixed
	.endm

| void gr_linear_rep_movsdm(ubyte * src, ubyte * dest, int num_pixels )

| d0	pixels
| d1	scratch, pixels of the byte loop
| d2	pixels left
	.balign	4
	.globl	gr_linear_rep_movsdm
gr_linear_rep_movsdm:
	move.l	%d0,%d1
	jle	9f
	moveq	#0,%d2
	cmp.l	#16,%d1
	jlt	1f
	move.l	%a1,%d1			| bytes until the destination is aligned
	move.l	%d0,%d2
	neg.l	%d1
	and.l	#3,%d1
	jeq	3f
	sub.l	%d1,%d2
1:	move.b	(%a0)+,%d0
	addq.l	#1,%a1
	cmp.b	#255,%d0
	jeq	2f
	move.b	%d0,-1(%a1)
2:	subq.l	#1,%d1
	jne	1b
	tst.l	%d2
	jeq	9f

3:	move.l	%d3,-(%sp)
	subq.l	#4,%d2
	move.l	#0xfefefefe,%d3
4:	move.l	(%a0)+,%d0
	TEST4_MASKED	%d1,%d3,mixed_pixels
	move.l	%d0,(%a1)+
	subq.l	#4,%d2
	jge	4b
5:	move.l	(%sp)+,%d3
	move.l	%d2,%d1
	moveq	#0,%d2
	addq.l	#4,%d1			| the last 0 to 3 pixels
	jne	1b
9:	rts

mixed_pixels:
	cmp.l	#-1,%d0
	jeq	1f
	STORE4_MASKED
1:	addq.l	#4,%a1
	subq.l	#4,%d2
	jge	4b
	jra	5b

| void gr_linear_rep_movsdm_faded(ubyte * src, ubyte * dest, int num_pixels, ubyte fade_value )
	.balign	4
	.globl	gr_linear_rep_movsdm_faded
gr_linear_rep_movsdm_faded:
	tst.l	%d0
	jle	3f
	move.l	%a2,-(%sp)
	and.l	#255,%d1
	lea	gr_fade_table,%a2
	lsl.l	#8,%d1
	add.l	%d1,%a2
	moveq	#0,%d1
1:	move.b	(%a0)+,%d1
	cmp.b	#255,%d1
	jeq	2f
	move.b	(%a2,%d1.l),(%a1)
2:	addq.l	#1,%a1
	subq.l	#1,%d0
	jne	1b
	move.l	(%sp)+,%a2
3:	rts

| 2d/bitmap.c

| void decode_data_asm(ubyte *data, int num_pixels, ubyte * colormap, int * count )
	.balign	4
	.globl	decode_data_asm
decode_data_asm:
	tst.l	%d0
	jle	2f
	move.l	%a2,-(%sp)
	moveq	#0,%d1
	move.l	8(%sp),%a2
1:	move.b	(%a0),%d1
	addq.l	#1,(%a2,%d1.l*4)
	move.b	(%a1,%d1.l),(%a0)+
	subq.l	#1,%d0
	jne	1b
	move.l	(%sp)+,%a2
2:	rts

| 2d/rle.c

| int gr_rle_decode_asm( ubyte * src, ubyte * dest, ubyte * dest_end )

| d0	color
| d1	length of a run
| d2	space left in the destination
	.balign	4
	.globl	gr_rle_decode_asm
gr_rle_decode_asm:
	move.l	4(%sp),%d2
	sub.l	%a1,%d2
	jhi	2f
	jra	5f
1:	move.b	%d0,(%a1)+		| Unique
	subq.l	#1,%d2
	jeq	5f			| destination full
2:	move.b	(%a0)+,%d0		| NextByte
	cmp.b	#0xe0,%d0
	jcs	1b
	moveq	#31,%d1
	and.l	%d0,%d1
	jeq	5f
	moveq	#0,%d0
	move.b	(%a0)+,%d0
	sub.l	%d1,%d2
	jcs	8f
9:	subq.l	#4,%d1
	jlt	4f
	mulu.l	#0x01010101,%d0
	move.l	%d0,(%a1,%d1.l)		| the last 4 bytes, may overlap the others
3:	move.l	%d0,(%a1)+
	subq.l	#4,%d1
	jgt	3b
	lea	4(%a1,%d1.l),%a1
	tst.l	%d2
	jne	2b
5:	move.l	%a1,%d0
	rts
4:	move.b	%d0,(%a1)+		| 1 to 3 pixels
	addq.l	#2,%d1
	jlt	7f
	jeq	6f
	move.b	%d0,(%a1)+
6:	move.b	%d0,(%a1)+
7:	tst.l	%d2
	jne	2b
	jra	5b
8:	add.l	%d2,%d1			| no longer than the space left
	moveq	#0,%d2
	jra	9b

| void rle_stosb(char *dest, int len, int color)
| void rep_stosb(char *ScreenPtr, int RunLength, int Color)
	.balign	4
	.globl	rle_stosb
	.globl	rep_stosb
rle_stosb:
rep_stosb:
	subq.l	#4,%d0
	jlt	6f
	and.l	#0xff,%d1
	move.l	%a0,%d2
	mulu.l	#0x01010101,%d1
	btst	#0,%d2
	jeq	1f
	move.b	%d1,(%a0)+
	subq.l	#1,%d0
1:	move.l	%a0,%d2
	btst	#1,%d2
	jeq	2f
	move.w	%d1,(%a0)+
	subq.l	#2,%d0
2:	tst.l	%d0
	jlt	4f
3:	move.l	%d1,(%a0)+
	subq.l	#4,%d0
	jge	3b
4:	btst	#1,%d0
	jeq	5f
	move.w	%d1,(%a0)+
5:	btst	#0,%d0
	jeq	8f
	move.b	%d1,(%a0)+
	rts
6:	addq.l	#3,%d0
	jlt	8f
7:	move.b	%d1,(%a0)+
	subq.l	#1,%d0
	jge	7b
8:	rts

| 2d/scale.c

| void scale_row_asm_transparent( ubyte * sbits, ubyte * dbits, int width, fix u, fix du )

| d0	pixels
| d1	u
| d2	16
| d3-d6	source index of the next four pixels
| a0	source
| a1	destination
| a2	du
| a3	end of the destination
| a4	last address for four pixels

| draws pixels up to \end, d3 is the source index of the first one
	.macro	SCALE_PIXELS	end
.Lpixel\@:
	move.b	(%a0,%d3.l),%d0
	move.l	%d1,%d3
	add.l	%a2,%d1
	lsr.l	%d2,%d3
	addq.l	#1,%a1
	cmp.b	#255,%d0
	jeq	.Lskip\@
	move.b	%d0,-1(%a1)
.Lskip\@:
	cmp.l	\end,%a1
	jne	.Lpixel\@
	.endm

	.balign	4
	.globl	scale_row_asm_transparent
scale_row_asm_transparent:
	tst.l	%d0
	jle	9f
	movem.l	%d3-%d6/%a2-%a4,-(%sp)
	move.l	%d2,%a2
	lea	(%a1,%d0.l),%a3
	moveq	#16,%d2
	move.l	%d1,%d3
	add.l	%a2,%d1
	lsr.l	%d2,%d3
	cmp.l	%d2,%d0
	jlt	7f

	move.l	%a1,%d4			| align the destination
	addq.l	#3,%d4
	and.l	#-4,%d4
	move.l	%d4,%a4
	cmp.l	%a4,%a1
	jeq	2f
	SCALE_PIXELS	%a4
2:	lea	-4(%a3),%a4
	move.l	%d1,%d4
	add.l	%a2,%d1
	move.l	%d1,%d5
	lsr.l	%d2,%d4
	add.l	%a2,%d1
	lsr.l	%d2,%d5
	move.l	%d1,%d6
	add.l	%a2,%d1
	lsr.l	%d2,%d6

3:	move.b	(%a0,%d3.l),%d0
	lsl.l	#8,%d0
	move.b	(%a0,%d5.l),%d3
	move.b	(%a0,%d4.l),%d0
	lsl.l	#8,%d3
	lsl.l	%d2,%d0
	move.b	(%a0,%d6.l),%d3
	move.l	%d1,%d4
	move.w	%d3,%d0
	add.l	%a2,%d1
	move.l	#0xfefefefe,%d6
	move.l	%d1,%d5
	sub.l	%d0,%d6
	add.l	%a2,%d1
	and.l	%d0,%d6
	move.l	%d4,%d3
	and.l	#0x80808080,%d6
	jne	mixed_row
	move.l	%d0,(%a1)+
4:	move.l	%d5,%d4
	lsr.l	%d2,%d3
	move.l	%d1,%d5
	add.l	%a2,%d1
	lsr.l	%d2,%d4
	move.l	%d1,%d6
	lsr.l	%d2,%d5
	add.l	%a2,%d1
	lsr.l	%d2,%d6
	cmp.l	%a4,%a1
	jls	3b
	sub.l	%a2,%d1			| back to the second pixel not drawn
	sub.l	%a2,%d1
	sub.l	%a2,%d1

	cmp.l	%a3,%a1
	jeq	8f
7:	SCALE_PIXELS	%a3
8:	movem.l	(%sp)+,%d3-%d6/%a2-%a4
9:	rts

mixed_row:
	cmp.l	#-1,%d0
	jeq	1f
	STORE4_MASKED
1:	addq.l	#4,%a1
	jra	4b

| 2d/scanline.c

| void gr_linear_darken( ubyte * dest, int darkening_level, int count, ubyte * fade_table )

| d0	pixels
| d1	pixels left
| d2-d5	pixels
| a0	destination
| a1	fade table of the level
	.balign	4
	.globl	gr_linear_darken
gr_linear_darken:
	tst.l	%d1
	jle	7f
	and.l	#0xff,%d0
	movem.l	%d3-%d5,-(%sp)
	lsl.l	#8,%d0
	moveq	#0,%d2
	add.l	%d0,%a1
	moveq	#0,%d3
	moveq	#0,%d4

1:	move.l	%a0,%d5			| align the destination
	and.l	#3,%d5
	jeq	2f
	move.b	(%a0),%d2
	move.b	(%a1,%d2.l),(%a0)+
	subq.l	#1,%d1
	jne	1b
	jra	6f

2:	subq.l	#4,%d1
	jlt	4f
3:	move.l	(%a0),%d0
	move.b	%d0,%d2
	lsr.l	#8,%d0
	move.b	%d0,%d3
	lsr.l	#8,%d0
	move.b	%d0,%d4
	lsr.l	#8,%d0
	move.b	(%a1,%d3.l),%d5
	move.b	(%a1,%d0.l),%d0
	lsl.l	#8,%d5
	lsl.l	#8,%d0
	move.b	(%a1,%d2.l),%d5
	move.b	(%a1,%d4.l),%d0
	swap	%d0
	move.w	%d5,%d0
	move.l	%d0,(%a0)+
	subq.l	#4,%d1
	jge	3b
4:	addq.l	#4,%d1
	jeq	6f
5:	move.b	(%a0),%d2
	move.b	(%a1,%d2.l),(%a0)+
	subq.l	#1,%d1
	jne	5b
6:	movem.l	(%sp)+,%d3-%d5
7:	rts

| main/fvi.c

| int oflow_check(fix a,fix b)

| Is abs(a)*abs(b) >= 1<<47? With 0x80000000, which has no absolute value,
| the answer is yes for every other factor but 0, as in the PC version.
	.balign	4
	.globl	oflow_check
oflow_check:
	tst.l	%d0
	jpl	1f
	neg.l	%d0
	jmi	5f
1:	tst.l	%d1
	jpl	2f
	neg.l	%d1
	jmi	4f
2:	cmp.l	#0x10000,%d1		| 0x7fffffff*0x10000 < 1<<47
	jls	3f
	cmp.l	#0x10000,%d0
	jls	3f
	fmove.l	%d0,%fp0
	moveq	#0,%d0
	fmul.l	%d1,%fp0
	fcmp.d	two_47,%fp0
	fjlt	3f
	moveq	#1,%d0
	rts
3:	moveq	#0,%d0
	rts
4:	move.l	%d0,%d1
5:	tst.l	%d1
	jeq	3b
	moveq	#1,%d0
	rts

	.balign	8
two_47:	.double	0r140737488355328

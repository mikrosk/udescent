| Bitblt from linear to linear
| Translated from 2d/lbitblt.asm.

	.text

| void gr_merge_textures( ubyte * lower, ubyte * upper, ubyte * dest )

| case 1:
|    |
|    for (y=0; y<64; y++ )
|       for (x=0; x<64; x++ )   {
|          c = top_data[ 64*x+(63-y) ];
|          if (c==255)
|             c = bottom_data[ 64*y+x ];
|          *dest_data++ = c;
|       }
|    break;
| case 2:
|    | Normal
|    for (y=0; y<64; y++ )
|       for (x=0; x<64; x++ )   {
|          c = top_data[ 64*(63-y)+(63-x) ];
|          if (c==255)
|             c = bottom_data[ 64*y+x ];
|          *dest_data++ = c;
|       }
|    break;
| case 3:
|    | Normal
|    for (y=0; y<64; y++ )
|       for (x=0; x<64; x++ )   {
|          c = top_data[ 64*(63-x)+y  ];
|          if (c==255)
|             c = bottom_data[ 64*y+x ];
|          *dest_data++ = c;
|       }
|    break;

| Eight pixels are merged at a time, four in each of two registers:
|	t = ((upper & 0x7f7f7f7f) + 0x01010101) & upper & 0x80808080	0x80 where upper is 255
|	t = t*2 - t/128							0xff there
|	dest = (upper ^ t) | (lower & t)

| d0/d3	upper pixels
| d1/d4	t
| d2/d5	scratch
| d6	0x7f7f7f7f
| d7	0x01010101
| a0	lower
| a1	upper
| a2	dest
| a3	end of dest
| a4	end of the row

	.macro	MERGE_ENTRY
	movem.l	%d3-%d7/%a2-%a4,-(%sp)
	move.l	8*4+4(%sp),%a2
	move.l	#0x7f7f7f7f,%d6
	move.l	#0x01010101,%d7
	lea	64*64(%a2),%a3
	.endm

	.macro	MERGE_EXIT
	movem.l	(%sp)+,%d3-%d7/%a2-%a4
	rts
	.endm

| merges the upper pixels in d0 and d3 with the lower ones, d1 = d0 & 0x7f7f7f7f
	.macro	MERGE8
	move.l	%d6,%d4
	add.l	%d7,%d1
	and.l	%d3,%d4
	and.l	%d0,%d1
	add.l	%d7,%d4
	and.l	#0x80808080,%d1
	and.l	%d3,%d4
	move.l	%d1,%d2
	and.l	#0x80808080,%d4
	lsr.l	#7,%d2
	move.l	%d4,%d5
	add.l	%d1,%d1
	lsr.l	#7,%d5
	sub.l	%d2,%d1
	add.l	%d4,%d4
	eor.l	%d1,%d0
	sub.l	%d5,%d4
	and.l	(%a0)+,%d1
	eor.l	%d4,%d3
	or.l	%d1,%d0
	and.l	(%a0)+,%d4
	move.l	%d0,(%a2)+
	or.l	%d4,%d3
	move.l	%d3,(%a2)+
	.endm

	.balign	4
	.globl	gr_merge_textures
gr_merge_textures:

	MERGE_ENTRY
gmt1:	move.l	(%a1)+,%d0
	move.l	%d6,%d1
	move.l	(%a1)+,%d3
	and.l	%d0,%d1
	MERGE8
	cmp.l	%a3,%a2
	jne	gmt1
	MERGE_EXIT

| reads eight upper pixels which lie \step bytes apart
	.macro	COLUMN8	step
	move.b	(%a1),%d0
	move.b	2*\step(%a1),%d1
	lsl.l	#8,%d0
	move.b	4*\step(%a1),%d3
	lsl.l	#8,%d1
	move.b	\step(%a1),%d0
	lsl.l	#8,%d3
	move.b	3*\step(%a1),%d1
	swap	%d0
	move.b	6*\step(%a1),%d4
	move.w	%d1,%d0
	move.b	5*\step(%a1),%d3
	lsl.l	#8,%d4
	swap	%d3
	move.b	7*\step(%a1),%d4
	move.l	%d6,%d1
	move.w	%d4,%d3
	and.l	%d0,%d1
	lea	8*\step(%a1),%a1
	.endm

| -----------------------------------------------------------------------------------------
| case 1, normal in x, flip in y
	.balign	4
	.globl	gr_merge_textures_1
gr_merge_textures_1:

	MERGE_ENTRY
	lea	63(%a1),%a1		| the current pixel
gmt1_1:	lea	64(%a2),%a4		| do for 64 pixels
1:	COLUMN8	64
	MERGE8
	cmp.l	%a4,%a2			| see if done a whole row
	jne	1b			| no, so do next pixels

	lea	-64*64-1(%a1),%a1	| advance to next row
	cmp.l	%a3,%a2
	jne	gmt1_1
	MERGE_EXIT

| -----------------------------------------------------------------------------------------
| case 2, flip in x, flip in y
	.balign	4
	.globl	gr_merge_textures_2
gr_merge_textures_2:

	MERGE_ENTRY
	lea	64*64(%a1),%a1
gmt1_2:	move.l	-(%a1),%d0
	move.l	-(%a1),%d3
	ror.w	#8,%d0
	ror.w	#8,%d3
	swap	%d0
	swap	%d3
	ror.w	#8,%d0
	ror.w	#8,%d3
	move.l	%d6,%d1
	and.l	%d0,%d1
	MERGE8
	cmp.l	%a3,%a2
	jne	gmt1_2
	MERGE_EXIT

| -----------------------------------------------------------------------------------------
| case 3, flip in x, normal in y
	.balign	4
	.globl	gr_merge_textures_3
gr_merge_textures_3:

	MERGE_ENTRY
	lea	64*63(%a1),%a1		| the current pixel
gmt1_3:	lea	64(%a2),%a4		| do for 64 pixels
1:	COLUMN8	-64
	MERGE8
	cmp.l	%a4,%a2			| see if done a whole row
	jne	1b			| no, so do next pixels

	lea	64*64+1(%a1),%a1	| doing next row
	cmp.l	%a3,%a2
	jne	gmt1_3
	MERGE_EXIT

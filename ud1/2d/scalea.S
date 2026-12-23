| Asm inner loop for scaler.
| Translated from 2d/scalea.asm.

	.equ	MAX_SLICES,320		| columns between the first and the last one
	.equ	MAX_WIDTH,2048

	.bss
	.balign	4

	.globl	scale_trans_color
	.globl	scale_error_term
	.globl	scale_initial_pixel_count
	.globl	scale_adj_up
	.globl	scale_adj_down
	.globl	scale_final_pixel_count
	.globl	scale_ydelta_minus_1
	.globl	scale_whole_step
	.globl	scale_source_ptr
	.globl	scale_dest_ptr

scale_error_term:		.skip	4
scale_initial_pixel_count:	.skip	4
scale_adj_up:			.skip	4
scale_adj_down:			.skip	4
scale_final_pixel_count:	.skip	4
scale_ydelta_minus_1:		.skip	4
scale_whole_step:		.skip	4
scale_source_ptr:		.skip	4
scale_dest_ptr:			.skip	4

scale_columns:			.skip	4	| 0: scale_offsets is not valid
scale_slice_longs:		.skip	4	| long words of the longest run - 1
scale_offsets:			.skip	(MAX_SLICES+3)*4	| first pixel of each column, then the width
scale_line:			.skip	2*MAX_WIDTH+8

scale_trans_color:		.skip	1

	.text

| void scale_do_cc_scanline()

| Each stretch of columns without transparent ones is expanded into scale_line
| first, one or more unaligned long words per column, where the next column
| overwrites what is too much. From there it goes to the destination in aligned
| long words. The first and the last pixel count are used by rls_do_cc_setup_asm.

| d0	color of the column
| d1	columns left
| d2	transparent color in all four bytes
| d3	first pixel of the stretch
| d4	pixel after the last column
| d5	scratch
| d6	scale_slice_longs
| d7	0x01010101
| a0	source
| a1	destination
| a2	scale_offsets
| a5	scale_line, aligned as the destination

	.balign	4
	.globl	scale_do_cc_scanline
scale_do_cc_scanline:
	move.l	scale_columns,%d1
	jeq	stretch_scanline

	movem.l	%d3-%d7/%a2-%a5,-(%sp)
	move.l	scale_dest_ptr,%a1
	moveq	#3,%d0
	move.l	%a1,%d2
	lea	scale_line,%a5
	and.l	%d2,%d0
	moveq	#0,%d2
	add.l	%d0,%a5
	move.b	scale_trans_color,%d2
	move.l	#0x01010101,%d7
	move.l	scale_source_ptr,%a0
	mulu.l	%d7,%d2
	move.l	scale_slice_longs,%d6
	lea	scale_offsets,%a2

| skip the transparent columns
skip_columns:
	subq.l	#4,%d1
	jlt	skip_single
skip_four:
	move.l	(%a0)+,%d0
	cmp.l	%d2,%d0
	jne	skip_mixed
	lea	4*4(%a2),%a2
	subq.l	#4,%d1
	jge	skip_four
skip_single:
	addq.l	#4,%d1
	jeq	scanline_done
skip_next:
	move.b	(%a0)+,%d0
	cmp.b	%d2,%d0
	jne	opaque_column
	addq.l	#4,%a2
	subq.l	#1,%d1
	jne	skip_next
scanline_done:
	movem.l	(%sp)+,%d3-%d7/%a2-%a5
	rts

skip_mixed:
	subq.l	#4,%a0
	addq.l	#4,%d1
	jra	skip_next

opaque_column:
	and.l	#0xff,%d0
	move.l	(%a2)+,%d3
	move.l	%d3,%d4
expand_column:
	mulu.l	%d7,%d0
	move.l	%d6,%d5
	move.l	%d0,(%a5,%d4.l)
	tst.l	%d5
	jne	expand_long
expand_next:
	move.l	(%a2)+,%d4
	subq.l	#1,%d1
	jeq	draw_stretch
	moveq	#0,%d0
	move.b	(%a0)+,%d0
	cmp.b	%d2,%d0
	jne	expand_column
	subq.l	#1,%a0			| back to the transparent column
	subq.l	#4,%a2

draw_stretch:
	lea	(%a5,%d3.l),%a3
	lea	(%a1,%d3.l),%a4
	sub.l	%d3,%d4
	subq.l	#4,%d4
	jlt	draw_short
	move.l	%a4,%d5
	btst	#0,%d5
	jeq	1f
	move.b	(%a3)+,(%a4)+
	subq.l	#1,%d4
1:	move.l	%a4,%d5
	btst	#1,%d5
	jeq	2f
	move.w	(%a3)+,(%a4)+
	subq.l	#2,%d4
2:	tst.l	%d4
	jlt	4f
3:	move.l	(%a3)+,(%a4)+
	subq.l	#4,%d4
	jge	3b
4:	btst	#1,%d4
	jeq	5f
	move.w	(%a3)+,(%a4)+
5:	btst	#0,%d4
	jeq	stretch_done
	move.b	(%a3)+,(%a4)+
stretch_done:
	tst.l	%d1
	jne	skip_columns
	movem.l	(%sp)+,%d3-%d7/%a2-%a5
	rts

draw_short:
	addq.l	#3,%d4
	jlt	stretch_done
1:	move.b	(%a3)+,(%a4)+
	subq.l	#1,%d4
	jge	1b
	jra	stretch_done

expand_long:
	lea	4(%a5,%d4.l),%a3
1:	move.l	%d0,(%a3)+
	subq.l	#1,%d5
	jne	1b
	jra	expand_next

| The same without tables, for a source or destination wider than these.

| d0	color of the column
| d1	columns left
| d2	pixels of the column
| d3	error term
| d4	transparent color
| a0	source
| a1	destination

stretch_scanline:
	movem.l	%d3-%d4,-(%sp)
	move.l	scale_source_ptr,%a0
	move.l	scale_dest_ptr,%a1
	move.l	scale_ydelta_minus_1,%d1
	move.l	scale_error_term,%d3
	move.b	scale_trans_color,%d4

	move.l	scale_initial_pixel_count,%d2
	jra	stretch_pixel

next_pixel:
	move.l	scale_whole_step,%d2
	add.l	scale_adj_up,%d3
	jle	stretch_pixel
	addq.l	#1,%d2
	sub.l	scale_adj_down,%d3
stretch_pixel:
	move.b	(%a0)+,%d0		| get next source pixel
	cmp.b	%d4,%d0
	jeq	skip_this_pixel
	tst.l	%d2
	jeq	2f
1:	move.b	%d0,(%a1)+		| write source pixel to n locations
	subq.l	#1,%d2
	jne	1b
2:	subq.l	#1,%d1
	jge	next_pixel
	jra	last_pixel
skip_this_pixel:
	add.l	%d2,%a1
	subq.l	#1,%d1
	jge	next_pixel

last_pixel:
	move.b	(%a0)+,%d0
	cmp.b	%d4,%d0
	jeq	exit_sub
	move.l	scale_final_pixel_count,%d2
	jeq	exit_sub
1:	move.b	%d0,(%a1)+
	subq.l	#1,%d2
	jne	1b
exit_sub:
	movem.l	(%sp)+,%d3-%d4
	rts

| void rls_do_cc_setup_asm()

| d0	position in the row
| d1	scale_whole_step
| d2	scale_whole_step + 1
| d3	error term
| d4	scale_adj_up
| d5	scale_adj_down
| d6	columns left
| d7	scale_final_pixel_count
| a0	scale_offsets

	.balign	4
	.globl	rls_do_cc_setup_asm
rls_do_cc_setup_asm:
	movem.l	%d3-%d7,-(%sp)
	clr.l	scale_columns
	move.l	scale_ydelta_minus_1,%d6
	cmp.l	#MAX_SLICES,%d6
	jhi	setup_done
	move.l	scale_initial_pixel_count,%d0
	move.l	scale_whole_step,%d1
	move.l	scale_final_pixel_count,%d7
	move.l	%d0,%d2
	or.l	%d1,%d2
	or.l	%d7,%d2
	cmp.l	#MAX_WIDTH,%d2
	jcc	setup_done

	move.l	%d1,%d2
	move.l	scale_error_term,%d3
	addq.l	#1,%d2
	move.l	scale_adj_up,%d4
	lea	scale_offsets,%a0
	move.l	scale_adj_down,%d5
	clr.l	(%a0)+
	move.l	%d0,(%a0)+
	tst.l	%d6
	jeq	slices_done

next_pixel1:
	add.l	%d4,%d3
	jle	no_inc_error_term1
	add.l	%d2,%d0
	sub.l	%d5,%d3
	move.l	%d0,(%a0)+
	subq.l	#1,%d6
	jne	next_pixel1
	jra	slices_done
no_inc_error_term1:
	add.l	%d1,%d0
	move.l	%d0,(%a0)+
	subq.l	#1,%d6
	jne	next_pixel1

slices_done:
	add.l	%d7,%d0
	move.l	%d0,(%a0)+
	cmp.l	#MAX_WIDTH,%d0
	jhi	setup_done

	cmp.l	%d2,%d7			| the longest run
	jcs	1f
	move.l	%d7,%d2
1:	move.l	scale_initial_pixel_count,%d0
	cmp.l	%d2,%d0
	jcs	2f
	move.l	%d0,%d2
2:	subq.l	#1,%d2
	lsr.l	#2,%d2
	move.l	%d2,scale_slice_longs
	move.l	scale_ydelta_minus_1,%d6
	addq.l	#2,%d6
	move.l	%d6,scale_columns
setup_done:
	movem.l	(%sp)+,%d3-%d7
	rts

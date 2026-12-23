| Linear, lighted texture mapper inner loop
| Translated from texmap/tmap_ll.asm.

#include "tmap_m68k.inc"

	.text

| --------------------------------------------------------------------------------------------------
| Enter:
|	fx_xleft	left x coordinate
|	fx_xright	right x coordinate
|	fx_y	y coordinate
|	pixptr	address of source pixel map
|	fx_u	fixed point initial u coordinate
|	fx_v	fixed point initial v coordinate
|	fx_l	fixed point initial light
|	fx_du_dx	fixed point du/dx
|	fx_dv_dx	fixed point dv/dx
|	fx_dl_dx	fixed point dl/dx

|   for (x = (int) xleft; x <= (int) xright; x++) {
|      _setcolor(read_pixel_from_tmap(srcb,((int) (u/z)) & 63,((int) (v/z)) & 63));
|      _setpixel(x,y);
|
|      u += du_dx;
|      v += dv_dx;
|      z += dz_dx;
|   }

	.globl	asm_tmap_scanline_lin_lighted

	.balign	16
asm_tmap_scanline_lin_lighted:
| Setup for loop:	d2  iterations = (int) xright - (int) xleft
|   a0	source pixel pointer = pixptr
|   a1	initial row pointer = y*bytes_per_row+x

| set a1 = address of first pixel to modify
	move.l	fx_y,%d0		| this is actually an int
	cmp.l	window_bottom,%d0
	bhi.s	return

	muls.l	bytes_per_row,%d0
	move.l	write_buffer,%a1
	move.l	fx_xleft,%d1
	bpl.s	xleft_ok
	moveq	#0,%d1
xleft_ok:
	add.l	%d0,%a1
	add.l	%d1,%a1

| set d2 = # of iterations
	move.l	fx_xright,%d2
	move.l	window_right,%d0
	cmp.l	%d0,%d2
	blt.s	xright_ok1
	move.l	%d0,%d2
xright_ok1:
	move.l	window_left,%d0
	cmp.l	%d0,%d2
	bgt.s	xright_ok2
	move.l	%d0,%d2
xright_ok2:
	sub.l	%d1,%d2
	bpl.s	to_do
return:	rts

to_do:	move.l	window_width,%d0
	cmp.l	%d0,%d2
	bls.s	ok_to_do
	move.l	%d0,%d2
ok_to_do:
	movem.l	%d3-%d7/%a2-%a5,-(%sp)

	move.l	%a1,%a2
	lea	(%a1,%d2.l),%a5		| the last pixel
	moveq	#10,%d6
	moveq	#16,%d2

	move.l	fx_u,%d4		| get 32 bit u coordinate
	move.l	fx_v,%d0		| get 32 bit v coordinate
	lsr.l	#6,%d4			| get 6:10 int:frac u coordinate into low word
	move.l	fx_du_dx,%d5		| get 32 bit delta u
	lsl.l	%d6,%d0			| put 6:10 int:frac into high word
	move.l	fx_dv_dx,%d3		| get 32 bit delta v
	lsr.l	#6,%d5			| get 6:10 int:frac delta u into low word
	move.w	%d4,%d0			| put u coordinate in low word
	lsl.l	%d6,%d3			| put 6:10 int:frac into high word
	move.l	fx_dl_dx,%d4
	move.w	%d5,%d3			| put delta u in low word
	asr.l	#8,%d4
	bpl.s	dl_dx_ok
	addq.l	#1,%d4			| round towards 0 for negative deltas
dl_dx_ok:

| lighting values are passed in fixed point, but need to be in 8 bit integer, 8 bit fraction so we can easily
| get the integer by using bits 8-15 in the index
	move.l	fx_l,%d1
	move.l	%d3,%a4
	asr.l	#8,%d1
	move.l	%d4,%a3

| set a0 = pointer to start of texture map data
	move.l	pixptr,%a0
	lea	gr_fade_table,%a1

	tst.l	Transparency_on
	bne	do_transparency_ll

	INDEX2
	PIXELS	lit
	movem.l	(%sp)+,%d3-%d7/%a2-%a5
	rts

do_transparency_ll:
	INDEX2
	PIXELS	hold
	movem.l	(%sp)+,%d3-%d7/%a2-%a5
	rts

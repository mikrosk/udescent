| Inner loop which darkens the pixels of a scanline
| Translated from texmap/tmapfade.asm.

	.equ	num_iters,640		| spans as wide as the 640x480 mode

	.text

| --------------------------------------------------------------------------------------------------
| Enter:
|	fx_xleft	left x coordinate
|	fx_xright	right x coordinate
|	fx_y	y coordinate

|   for (x = (int) xleft; x <= (int) xright; x++) {
|      _setcolor(read_pixel_from_tmap(srcb,((int) (u/z)) & 63,((int) (v/z)) & 63));
|      _setpixel(x,y);
|
|      z += dz_dx;
|   }

	.globl	asm_tmap_scanline_shaded

	.balign	16
asm_tmap_scanline_shaded:
| Setup for loop:	d1  iterations = (int) xright - (int) xleft
|	a0	initial row pointer = y*bytes_per_row+x

| set a0 = address of first pixel to modify
	move.l	fx_y,%d0
	cmp.l	window_bottom,%d0
	bhi	none_to_do

	muls.l	bytes_per_row,%d0
	move.l	write_buffer,%a0
	add.l	%d0,%a0
	move.l	fx_xleft,%d2
	ble.s	xleft_ok
	add.l	%d2,%a0
xleft_ok:

| set d1 = # of iterations
	move.l	fx_xright,%d1
	move.l	window_right,%d0
	cmp.l	%d0,%d1
	blt.s	xright_ok1
	move.l	%d0,%d1
xright_ok1:
	move.l	window_left,%d0
	cmp.l	%d0,%d1
	bgt.s	xright_ok2
	move.l	%d0,%d1
xright_ok2:
	sub.l	%d2,%d1
	bmi.s	none_to_do
	move.l	window_width,%d0
	cmp.l	%d0,%d1
	bls.s	ok_to_do
	move.l	%d0,%d1
ok_to_do:
	addq.l	#1,%d1
	move.l	#num_iters,%d2
	cmp.l	%d2,%d1
	ble.s	iters_ok
	move.l	%d2,%d1
iters_ok:

	moveq	#31,%d0
	lea	gr_fade_table,%a1
	and.b	tmap_flat_shade_value,%d0
	lsl.l	#8,%d0
	add.l	%d0,%a1

	moveq	#0,%d0
	moveq	#0,%d2
	subq.l	#4,%d1
	bmi.s	pixels
	move.l	%d3,-(%sp)
	move.l	%d4,-(%sp)
	moveq	#0,%d3
	moveq	#0,%d4
four_pixels:
	move.b	(%a0),%d0		| get pixel
	move.b	1(%a0),%d2
	move.b	2(%a0),%d3
	move.b	(%a1,%d0.l),%d0		| darken pixel
	move.b	3(%a0),%d4
	move.b	(%a1,%d2.l),%d2
	move.b	%d0,(%a0)+		| write pixel
	move.b	(%a1,%d3.l),%d3
	move.b	%d2,(%a0)+
	move.b	(%a1,%d4.l),%d4
	move.b	%d3,(%a0)+
	move.b	%d4,(%a0)+
	subq.l	#4,%d1
	bpl.s	four_pixels
	move.l	(%sp)+,%d4
	move.l	(%sp)+,%d3
pixels:	addq.l	#4,%d1
	beq.s	none_to_do
pixel:	move.b	(%a0),%d0		| get pixel
	move.b	(%a1,%d0.l),(%a0)+	| darken pixel and write it
	subq.l	#1,%d1
	bne.s	pixel
none_to_do:
	rts

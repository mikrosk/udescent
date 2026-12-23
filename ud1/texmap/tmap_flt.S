| Flat shader inner loop
| Translated from texmap/tmap_flt.asm.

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

	.globl	asm_tmap_scanline_flat

	.balign	16
asm_tmap_scanline_flat:
| Setup for loop:	d1  iterations = (int) xright - (int) xleft
|	a0	initial row pointer = y*bytes_per_row+x

| set a0 = address of first pixel to modify
	move.l	fx_y,%d0
	cmp.l	window_bottom,%d0
	bhi.s	none_to_do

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
	subq.l	#1,%d1
ok_to_do:
	move.b	tmap_flat_color,%d0
	addq.l	#1,%d1
	moveq	#12,%d2
	cmp.l	%d2,%d1
	bge.s	long_align
	tst.l	%d1
	ble.s	none_to_do
bytes:	move.b	%d0,(%a0)+
	subq.l	#1,%d1
	bne.s	bytes
none_to_do:
	rts

align_loop:
	move.b	%d0,(%a0)+
	subq.l	#1,%d1
long_align:
	move.l	%a0,%d2
	and.l	#3,%d2
	bne.s	align_loop

	move.b	%d0,%d2
	lsl.l	#8,%d0
	move.b	%d2,%d0
	move.w	%d0,%d2
	swap	%d0
	move.w	%d2,%d0

	subq.l	#8,%d1			| at least 9 pixels are left
longs:	move.l	%d0,(%a0)+
	move.l	%d0,(%a0)+
	subq.l	#8,%d1
	bcc.s	longs
	and.l	#7,%d1
	bne.s	bytes
	rts

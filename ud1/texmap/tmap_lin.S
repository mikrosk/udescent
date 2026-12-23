| Linearly interpolating texture mapper inner loop
| Translated from texmap/tmap_lin.asm.

	.equ	num_iters,640		| spans as wide as the 640x480 mode

	.text

| --------------------------------------------------------------------------------------------------
| Enter:
|	fx_xleft	left x coordinate
|	fx_xright	right x coordinate
|	fx_y	y coordinate
|	pixptr	address of source pixel map
|	fx_u	fixed point initial u coordinate
|	fx_v	fixed point initial v coordinate
|	fx_du_dx	fixed point du/dx
|	fx_dv_dx	fixed point dv/dx

|   for (x = (int) xleft; x <= (int) xright; x++) {
|      _setcolor(read_pixel_from_tmap(srcb,((int) (u/z)) & 63,((int) (v/z)) & 63));
|      _setpixel(x,y);
|
|      u += du_dx;
|      v += dv_dx;
|      z += dz_dx;
|   }

	.globl	asm_tmap_scanline_lin

	.balign	16
asm_tmap_scanline_lin:
| Setup for loop:	d2  iterations = (int) xright - (int) xleft
|	a0	source pixel pointer = pixptr
|	a1	initial row pointer = y*bytes_per_row+x

| set a1 = address of first pixel to modify
	move.l	fx_y,%d0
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
	bcs.s	xright_ok1
	move.l	%d0,%d2
xright_ok1:
	move.l	window_left,%d0
	cmp.l	%d0,%d2
	bhi.s	xright_ok2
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
	movem.l	%d3-%d7/%a2,-(%sp)

| set a0 = pointer to start of texture map data
	move.l	pixptr,%a0

	move.l	fx_u,%d0
	moveq	#10,%d6
	move.l	fx_v,%d1
	lsl.l	%d6,%d0
	move.l	fx_du_dx,%d3
	lsl.l	%d6,%d1
	move.l	fx_dv_dx,%d7
	lsl.l	%d6,%d3
	lsl.l	%d6,%d7
	move.l	%d3,%a2
	moveq	#26,%d6

| d0	u
| a2	du_dx
| d7	dv_dx
| d1	v
| d3	v*64
| d4	v*64+u
| a0	read address
| a1	write address

	addq.l	#1,%d2			| the last pixel is drawn as well
	tst.l	Transparency_on
	bne.s	loop2

	cmp.l	#num_iters,%d2
	ble.s	loop1
	move.l	#num_iters,%d2
loop1:	move.l	%d1,%d3			| get v coordinate
	move.l	%d0,%d4			| get u coordinate
	lsr.l	%d6,%d3
	add.l	%a2,%d0			| update u coordinate
	lsr.l	%d6,%d4
	add.l	%d7,%d1			| update v coordinate
	lsl.l	#6,%d3
	or.l	%d3,%d4
	move.b	(%a0,%d4.l),(%a1)+	| get pixel from source bitmap
	subq.l	#1,%d2
	bne.s	loop1
	bra.s	none_to_do

| if texture map has transparency, use this code.
loop2:	move.l	%d1,%d3			| get v coordinate
	move.l	%d0,%d4			| get u coordinate
	lsr.l	%d6,%d3
	add.l	%a2,%d0			| update u coordinate
	lsr.l	%d6,%d4
	add.l	%d7,%d1			| update v coordinate
	lsl.l	#6,%d3
	addq.l	#1,%a1
	or.l	%d3,%d4
	move.b	(%a0,%d4.l),%d5		| get pixel from source bitmap
	cmp.b	#255,%d5		| transparency check
	beq.s	skip2
	move.b	%d5,-1(%a1)
skip2:	subq.l	#1,%d2
	bne.s	loop2

none_to_do:
	movem.l	(%sp)+,%d3-%d7/%a2
	rts

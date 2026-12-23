| Perspective texture mapper inner loop
| Translated from texmap/tmap_per.asm.

#include "tmap.inc"

	.equ	NBITS,4			| 2^NBITS pixels plotted per divide
	.equ	ZSHIFT,4		| precision of u/z and v/z of the chunks
	.equ	ZMIN,33			| no quotient can overflow from here on

| Local variables
	.equ	U,0			| u, v, z of a pixel
	.equ	V,4
	.equ	Z,8
	.equ	PU,12			| u/z and v/z of a pixel
	.equ	PV,16
	.equ	U1,20			| u, v, z of the end of a chunk
	.equ	V1,24
	.equ	Z1,28
	.equ	QU0,32			| u/z and v/z of the start of a chunk
	.equ	QV0,36
	.equ	QU,40			| and of its end
	.equ	QV,44
	.equ	DU1,48			| deltas for 2^NBITS pixels
	.equ	DV1,52
	.equ	DZ1,56
	.equ	DL1,60
	.equ	DL15,64			| light, from the first to the last pixel of a chunk
	.equ	num_chunks,68
	.equ	num_left_over,72
	.equ	save_fpcr,76
	.equ	products,80		| alignment, 1, 1 and up to 18 products
	.equ	LOCALS,products+4+20*8

	.text

| Quotients are rounded towards zero, as in the PC version. The reciprocals of z are too
| large by a factor of 1+2^-40: rounding never brings the product with u or v below
| an exact integer, and the excess is too small to reach the next one.
	.balign	8
recip1:	.long	0x3ff00000,0x00001000	| 1+2^-40
recip16: .long	0x40300000,0x00001000	| the same * 2^ZSHIFT
one:	.long	0x3ff00000,0
c1_16:	.single	0r0.0625

| There is one division for several pixels. Their z are multiplied and then taken out
| of the reciprocal again, from the last to the first:
|	r = 1/(z0*z1*z2);  1/z2 = r*(z0*z1);  r *= z2;  1/z1 = r*z0;  r *= z1;  1/z0 = r
|
| fp0 = product of d2+1 z. Enter with fp0 = Z and the flags of d2. Z moves from the first
| pixel to the last. d6 = dz_dx.
	.macro	PRODUCT
	beq.s	.Ldone\@
.Lloop\@:
	add.l	%d6,Z(%sp)
	fmove.d	%fp0,(%a4)+
	fmul.l	Z(%sp),%fp0
	subq.l	#1,%d2
	bne.s	.Lloop\@
.Ldone\@:
	.endm

| z must also be large enough at the end of the last chunk, even if that is a full one.
| Leaves d2 = # of pixels. This runs beside the division.
	.macro	CHECK_LAST_Z
	move.l	%d4,%d2
	moveq	#1<<NBITS,%d0
	add.l	%d5,%d2
	add.l	%d2,%d0
	muls.l	fx_dz_dx,%d0
	bvs	small_z
	moveq	#ZMIN,%d1
	add.l	fx_z,%d0
	cmp.l	%d1,%d0
	blt	small_z
	.endm

| Move U or V by \count pixels, d0 = U or V.
	.macro	ADVANCE uv,delta,count
	move.l	\delta,%d0
	muls.l	\count,%d0
	add.l	\uv(%sp),%d0
	move.l	%d0,\uv(%sp)
	.endm

| fp0 = u/z, fp2 = v/z. fp1 = r, a4 is behind the product of all z before this one.
	.macro	QUOTIENTS u,v,z
	fmove.x	%fp1,%fp0
	fmul.d	-(%a4),%fp0
	fmul.l	\z(%sp),%fp1
	fmove.x	%fp0,%fp2
	fmul.l	\u(%sp),%fp0
	fmul.l	\v(%sp),%fp2
	.endm

| lighting values are passed in fixed point, but need to be in 8 bit integer, 8 bit fraction so we can easily
| get the integer by using bits 8-15 in the index
	.macro	GET_DL_DX
	move.l	fx_dl_dx,%d5
	bpl.s	.Ldl_dx_ok\@
	add.l	#255,%d5		| round towards 0 for negative deltas
.Ldl_dx_ok\@:
	asr.l	#8,%d5
	move.l	%d5,%a3
	.endm

| Draw d2 pixels, each with u/z and v/z of its own, from right to left.
| QUOTIENTS comes first.
|
| a5	address after the last pixel	d1	light of the last pixel
| d3/d7/d6	du_dx, dv_dx, dz_dx	U, V, Z	of the last pixel
|
| kind	colour 255
| texel	skipped if the texture has it
| shaded	skipped if the fade table returns it
| nolight	skipped, no light
	.macro	DIV_PIXELS kind
.Lloop\@:
	sub.l	%d3,U(%sp)
	sub.l	%d7,V(%sp)
	sub.l	%d6,Z(%sp)
	fmove.l	%fp0,PU(%sp)
	fmove.l	%fp2,PV(%sp)
	fmove.x	%fp1,%fp0
	moveq	#63,%d4
	fmul.d	-(%a4),%fp0
	move.l	PV(%sp),%d0
	and.l	%d4,%d0			| mask with height-1
	and.l	PU(%sp),%d4
	fmul.l	Z(%sp),%fp1
	lsl.l	#6,%d0
	.ifnc	\kind,nolight
	move.l	%d1,%d5			| get temp copy of lighting value
	sub.l	%a3,%d1			| update lighting value
	.endif
	or.l	%d4,%d0			| v*64+u
	subq.l	#1,%a5
	move.b	(%a0,%d0.l),%d5		| get pixel from source bitmap
	fmove.x	%fp0,%fp2
	fmul.l	U(%sp),%fp0
	.ifc	\kind,shaded
	move.b	(%a1,%d5.w),%d5		| xlat pixel thru lighting tables
	.endif
| transparency check
	cmp.b	#255,%d5
	beq.s	.Lskip\@
	.ifc	\kind,texel
	move.b	(%a1,%d5.w),(%a5)	| xlat pixel thru lighting tables
	.else
	move.b	%d5,(%a5)
	.endif
.Lskip\@:
	fmul.l	V(%sp),%fp2
	subq.l	#1,%d2
	bne.s	.Lloop\@
	.endm

| Texture coordinates of a chunk. a5/a6 = u/z, v/z at its start, QU and QV at its end.
| Leaves the end in a5/a6.
	.macro	CHUNK_UV
	move.l	%a5,%d4
	move.l	%a6,%d0
	move.l	QU(%sp),%a5
	move.l	QV(%sp),%a6
	move.l	%a5,%d3
	move.l	%a6,%d7
	sub.l	%d4,%d3
	sub.l	%d0,%d7
| Make d0 = V0:U0 in 6:10,6:10 format
	lsl.l	#6,%d0
	lsl.w	#6,%d4
	lsl.l	%d2,%d0
| Make a4 = DV:DU in 6:10,6:10 format
	lsl.w	#2,%d3
	lsl.l	#2,%d7
	move.w	%d4,%d0
	lsl.l	%d2,%d7
	move.w	%d3,%d7
	move.l	%d7,%a4
	.endm

| Move U1, V1, Z1 to the end of the next chunk. For the first chunk the setup does this.
	.macro	NEXT_UVZ
	move.l	DU1(%sp),%d3
	add.l	%d3,U1(%sp)
	move.l	DV1(%sp),%d3
	add.l	%d3,V1(%sp)
	move.l	DZ1(%sp),%d3
	add.l	%d3,Z1(%sp)
	.endm

| The last pair of a chunk, then CHUNK_UV, NEXT_UVZ and INDEX2 for the next one.
|
| end, lit and level contain them in the order which takes the fewest cycles on a 68060.
| lit and level also set d5 to the bits which differ between the light of the first and
| the last pixel of the next chunk.
	.macro	LAST_plain
	PAIR_plain
	CHUNK_UV
	NEXT_UVZ
	INDEX2
	.endm

	.macro	LAST_trans
	PAIR_trans
	CHUNK_UV
	NEXT_UVZ
	INDEX2
	.endm

	.macro	LAST_end
	move.l	%d1,%d5
	move.l	%a6,%d0
	add.l	%a3,%d1
	move.l	%d1,%d3
	move.b	(%a0,%d4.w),%d5
	move.l	QV(%sp),%a6
	move.l	%a5,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%a6,%d7
	sub.l	%d0,%d7
	lsl.l	#6,%d0
	lsl.l	#2,%d7
	move.l	QU(%sp),%a5
	lsl.l	%d2,%d0
	cmp.b	#255,%d3
	beq.s	.Lskip1\@
	move.b	(%a1,%d3.w),%d3
	move.b	%d3,1(%a2)
.Lskip1\@:
	move.l	%a5,%d3
	lsl.l	%d2,%d7
	sub.l	%d4,%d3
	lsl.w	#2,%d3
	lsl.w	#6,%d4
	move.w	%d3,%d7
	move.w	%d4,%d0
	move.l	%d0,%d4
	move.l	DU1(%sp),%d3
	move.l	%d7,%a4
	rol.l	%d2,%d4
	add.l	%d3,U1(%sp)
	add.l	%a4,%d0
	add.l	%a3,%d1
	cmp.b	#255,%d5
	beq.s	.Lskip2\@
	move.b	(%a1,%d5.w),%d5
	move.b	%d5,(%a2)
.Lskip2\@:
	addq.l	#2,%a2
	lsr.w	%d6,%d4
	move.l	%d0,%d7
	rol.l	#6,%d4
	rol.l	%d2,%d7
	move.l	DV1(%sp),%d3
	add.l	%a4,%d0
	add.l	%d3,V1(%sp)
	lsr.w	%d6,%d7
	move.l	DZ1(%sp),%d3
	add.l	%d3,Z1(%sp)
	rol.l	#6,%d7
	.endm

	.macro	LAST_lit
	move.l	%d1,%d5
	move.b	(%a0,%d4.w),%d5
	move.l	%a6,%d0
	move.l	QV(%sp),%a6
	add.l	%a3,%d1
	move.l	%d1,%d3
	move.l	%a5,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%a6,%d7
	sub.l	%d0,%d7
	move.b	(%a1,%d5.w),%d5
	move.b	%d5,(%a2)+
	lsl.l	#6,%d0
	move.l	DL15(%sp),%d5
	lsl.l	#2,%d7
	add.l	%a3,%d1
	move.b	(%a1,%d3.w),%d3
	move.l	QU(%sp),%a5
	lsl.l	%d2,%d7
	move.b	%d3,(%a2)+
	move.l	%a5,%d3
	sub.l	%d4,%d3
	lsl.l	%d2,%d0
	lsl.w	#6,%d4
	lsl.w	#2,%d3
	add.l	%d1,%d5
	move.w	%d4,%d0
	move.l	%d0,%d4
	move.w	%d3,%d7
	move.l	%d7,%a4
	move.l	DU1(%sp),%d3
	add.l	%d3,U1(%sp)
	add.l	%a4,%d0
	move.l	DV1(%sp),%d3
	move.l	%d0,%d7
	add.l	%a4,%d0
	rol.l	%d2,%d4
	rol.l	%d2,%d7
	add.l	%d3,V1(%sp)
	lsr.w	%d6,%d7
	eor.l	%d1,%d5
	move.l	DZ1(%sp),%d3
	add.l	%d3,Z1(%sp)
	lsr.w	%d6,%d4
	rol.l	#6,%d4
	rol.l	#6,%d7
	.endm

	.macro	LAST_level
	move.b	(%a0,%d4.w),%d5
	move.l	%a6,%d0
	move.l	QV(%sp),%a6
	move.l	%a5,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%a6,%d7
	sub.l	%d0,%d7
	move.l	QU(%sp),%a5
	lsl.l	#6,%d0
	move.b	(%a1,%d5.w),%d5
	move.b	%d5,(%a2)+
	lsl.l	#2,%d7
	lsl.l	%d2,%d7
	move.b	(%a1,%d3.w),%d3
	move.b	%d3,(%a2)+
	move.l	%a5,%d3
	sub.l	%d4,%d3
	lsl.l	%d2,%d0
	lsl.w	#6,%d4
	lsl.w	#2,%d3
	move.w	%d4,%d0
	move.w	%d3,%d7
	move.l	%d7,%a4
	move.l	%d0,%d4
	add.l	%a4,%d0
	rol.l	%d2,%d4
	move.l	DL15(%sp),%d5
	move.l	%d0,%d7
	move.l	DU1(%sp),%d3
	add.l	%a4,%d0
	rol.l	%d2,%d7
	add.l	%d3,U1(%sp)
	move.l	DV1(%sp),%d3
	lsr.w	%d6,%d4
	lsr.w	%d6,%d7
	add.l	%d1,%d5
	rol.l	#6,%d4
	add.l	%d3,V1(%sp)
	rol.l	#6,%d7
	move.l	DZ1(%sp),%d3
	eor.l	%d1,%d5
	add.l	%d3,Z1(%sp)
	.endm

| The same for the first chunk, which begins at QU0 and QV0.
	.macro	FIRST_CHUNK
	moveq	#1<<NBITS,%d2
	move.l	QV(%sp),%a6
	move.l	%a6,%d7
	move.l	QV0(%sp),%d0
	sub.l	%d0,%d7
	lsl.l	#6,%d0
	move.l	QU(%sp),%a5
	move.l	%a5,%d3
	lsl.l	#2,%d7
	lsl.l	%d2,%d0
	move.l	QU0(%sp),%d4
	sub.l	%d4,%d3
	lsl.l	%d2,%d7
	lsl.w	#6,%d4
	lsl.w	#2,%d3
	move.l	DL15(%sp),%d5
	moveq	#10,%d6
	move.w	%d4,%d0
	move.w	%d3,%d7
	add.l	%d1,%d5
	move.l	%d7,%a4
	move.l	%d0,%d4
	rol.l	%d2,%d4
	add.l	%a4,%d0
	lsr.w	%d6,%d4
	move.l	%d0,%d7
	rol.l	#6,%d4
	rol.l	%d2,%d7
	add.l	%a4,%d0
	lsr.w	%d6,%d7
	eor.l	%d1,%d5
	rol.l	#6,%d7
	.endm

| Draw 2^NBITS pixels. Meanwhile the FPU works on u/z and v/z for the end of the next
| chunk. Goes to \done after the last chunk.
	.macro	CHUNK kind,done
	fmove.d	recip16(%pc),%fp0
	.ifc	\kind,level
	move.l	%d1,%d3
	.endif
	fdiv.l	Z1(%sp),%fp0
	.ifc	\kind,level
	move.l	%d1,%d5
	add.l	DL1(%sp),%d1
	.endif
	PAIR_\kind
	PAIR_\kind
	PAIR_\kind
	PAIR_\kind
	PAIR_\kind
	fmove.x	%fp0,%fp1
	fmul.l	U1(%sp),%fp0
	PAIR_\kind
	fmul.l	V1(%sp),%fp1
	PAIR_\kind
	fmove.l	%fp0,QU(%sp)
	fmove.l	%fp1,QV(%sp)
	LAST_\kind
	subq.l	#1,num_chunks(%sp)
	beq	\done
	.endm

| --------------------------------------------------------------------------------------------------
| Enter:
|	fx_xleft	left x coordinate
|	fx_xright	right x coordinate
|	fx_y	y coordinate
|	pixptr	address of source pixel map
|	fx_u	fixed point initial u coordinate
|	fx_v	fixed point initial v coordinate
|	fx_z	fixed point initial z coordinate
|	fx_du_dx	fixed point du/dx
|	fx_dv_dx	fixed point dv/dx
|	fx_dz_dx	fixed point dz/dx

|   for (x = (int) xleft; x <= (int) xright; x++) {
|      _setcolor(read_pixel_from_tmap(srcb,((int) (u/z)) & 63,((int) (v/z)) & 63));
|      _setpixel(x,y);
|
|      u += du_dx;
|      v += dv_dx;
|      z += dz_dx;
|   }
|
| Which pixels get a divide of their own depends on the destination address modulo 4.

	.globl	asm_tmap_scanline_per

	.balign	16
asm_tmap_scanline_per:
| NOTE: fx_xright and fx_xleft changed from fix to int by mk on 12/01/94.
	move.l	fx_xleft,%d0
	bpl.s	xleft_ok
	moveq	#0,%d0
xleft_ok:
	move.l	fx_xright,%d2
	sub.l	%d0,%d2
	bmi.s	return
	move.l	fx_z,%d1
	bne.s	z_ok
return:	rts

z_ok:	movem.l	%d3-%d7/%a2-%a6,-(%sp)
	lea	-LOCALS(%sp),%sp
	fmove.l	%fpcr,save_fpcr(%sp)
	move.l	fx_y,%d5
	lea	y_pointers,%a2
	fmove.l	#0x10,%fpcr		| round towards zero

| set a2 = address of first pixel to modify
	move.l	(%a2,%d5.l*4),%a2
	addq.l	#1,%d2			| # of iterations
	add.l	write_buffer,%a2
	lea	products+4(%sp),%a4
	add.l	%d0,%a2

	move.l	%d1,Z(%sp)
	fmove.d	one(%pc),%fp1
	move.l	%a4,%d7
	moveq	#ZMIN,%d5
	move.l	fx_dz_dx,%d6
	fmove.l	Z(%sp),%fp0
	and.l	#-8,%d7
	move.l	%d7,%a4

| z must be large enough at both ends
	cmp.l	%d5,%d1
	blt	small_z

|-------------------------- PER/4 TMAPPER ----------------
|
|	x = x1
|	U0 = u/w; V0 = v/w;
|	while ( 1 )
|		u += du_dx*4; v+= dv_dx*4
|		U1 = u/w; V1 = v/w;
|		DUDX = (U1-U0)/4; DVDX = (V1-V0)/4;
|
|	; Pixel 0
|		pixels = texmap[V0*64+U0];
|		U0 += DUDX; V0 += DVDX
|	; Pixel 1
|		pixels = (pixels<<8)+texmap[V0*64+U0];
|		U0 += DUDX; V0 += DVDX
|	; Pixel 2
|		pixels = (pixels<<8)+texmap[V0*64+U0];
|		U0 += DUDX; V0 += DVDX
|	; Pixel 3
|		pixels = (pixels<<8)+texmap[V0*64+U0];
|
|		screen[x] = pixel
|		x += 4;
|		U0 = U1; V0 = V1

| set d4 = # of pixels up to a dword address
	move.l	%a2,%d4
	neg.l	%d4
	move.l	%d2,%d5
	fmove.d	%fp1,(%a4)+
	and.l	#3,%d4
	fmove.d	%fp1,(%a4)+
	sub.l	%d4,%d5
	moveq	#1<<NBITS,%d0
	cmp.l	%d0,%d5
	blt	no_chunks

	move.l	%d4,%d2
	PRODUCT

| Set deltas to NPIXS pixel increments
	lsl.l	#NBITS,%d6
	move.l	%d6,DZ1(%sp)
	add.l	Z(%sp),%d6
	fmove.d	%fp0,(%a4)+
	move.l	%d6,Z1(%sp)
	fmul.l	Z1(%sp),%fp0
	fmove.d	recip16(%pc),%fp1
	fdiv.x	%fp0,%fp1
	CHECK_LAST_Z

	move.l	fx_du_dx,%d3
	add.l	%d4,%a2
	move.l	%d3,%d1
	muls.l	%d4,%d1
	move.l	fx_dv_dx,%d7
	move.l	%d7,%d0
	muls.l	%d4,%d0
	add.l	fx_u,%d1
	add.l	fx_v,%d0
	move.l	%d1,U(%sp)
	move.l	%d3,%d2
	move.l	%d0,V(%sp)
	lsl.l	#NBITS,%d2
	move.l	%d2,DU1(%sp)
	add.l	%d2,%d1
	move.l	%d7,%d2
	move.l	%d1,U1(%sp)
	lsl.l	#NBITS,%d2
	move.l	%d2,DV1(%sp)
	add.l	%d2,%d0
	move.l	%d0,V1(%sp)

	move.l	%d5,%d2
	lsr.l	#NBITS,%d5
	and.l	#(1<<NBITS)-1,%d2
	move.l	%d5,num_chunks(%sp)
	move.l	%d2,num_left_over(%sp)
	move.l	pixptr,%a0

	GET_DL_DX
	move.l	%d4,%d2
	muls.l	%d5,%d4
	move.l	fx_l,%d1
	asr.l	#8,%d1
	add.l	%d4,%d1
	lsl.l	#NBITS,%d5
	move.l	%d5,DL1(%sp)
	sub.l	%a3,%d5
	move.l	%d5,DL15(%sp)
	lea	gr_fade_table,%a1

	QUOTIENTS U1,V1,Z1
	fmove.l	%fp0,QU(%sp)
	fmove.l	%fp2,QV(%sp)
	fmove.x	%fp1,%fp0
	fmul.d	-(%a4),%fp0
	fmove.x	%fp0,%fp2
	fmul.l	U(%sp),%fp0
	move.l	DU1(%sp),%d0
	add.l	%d0,U1(%sp)
	move.l	DV1(%sp),%d0
	add.l	%d0,V1(%sp)
	fmul.l	V(%sp),%fp2
	move.l	DZ1(%sp),%d0
	add.l	%d0,Z1(%sp)
	fmove.l	%fp0,QU0(%sp)
	fmove.l	%fp2,QV0(%sp)

| -------------------------------------- Start of Getting Dword Aligned ----------------------------------------------
	tst.l	%d2
	beq	DwordAligned1
	fmul.l	Z(%sp),%fp1
	move.l	fx_dz_dx,%d6
	sub.l	%d3,U(%sp)
	fmul.s	c1_16(%pc),%fp1
	sub.l	%d7,V(%sp)
	sub.l	%d6,Z(%sp)
	move.l	%a2,%a5
	QUOTIENTS U,V,Z
	tst.l	Lighting_on
	beq	align_nolight
	move.l	%d1,%a6
	sub.l	%a3,%d1
	DIV_PIXELS texel
	move.l	%a6,%d1
	bra.s	DwordAligned1
align_nolight:
	DIV_PIXELS nolight

| -------------------------------------- End of Getting Dword Aligned ----------------------------------------------

DwordAligned1:
	FIRST_CHUNK
	tst.l	Lighting_on
	beq	tmap_loop_fast_nolight
	tst.l	Transparency_on
	bne	do_trans1

| LIGHTING CODE
| The light level is the same for all pixels of most chunks.
no_trans1:
	lsr.l	#8,%d5
	bne	lit_chunk
level_chunk:
	CHUNK	level,EndOfLoop4
	lsr.l	#8,%d5
	beq	level_chunk
lit_chunk:
	CHUNK	lit,EndOfLoop4
	lsr.l	#8,%d5
	bne	lit_chunk
	bra	level_chunk

do_trans1:
	CHUNK	end,EndOfLoop4
	bra	do_trans1

EndOfLoop4:
	move.l	num_left_over(%sp),%d5
	beq	none_to_do

| ----------------------------------------- Start of LeftOver Pixels ------------------------------------------
| U1, V1, Z1 are one chunk ahead.
	move.l	Z1(%sp),%d3
	move.l	DZ1(%sp),%a5
	sub.l	%a5,%d3
	move.l	%d3,%a6
	sub.l	%a5,%a6
	move.l	%a6,%a5
	add.l	%a6,%a5
	add.l	%a6,%a5
	lsl.l	#2,%d3
	cmp.l	%d3,%a5
	bge.s	NewDoEndPixels
draw_left_over:
	lea	-1(%a2,%d5.l),%a5
	PIXELS	end
	bra	none_to_do

| ----------------------------------------- End of LeftOver Pixels ------------------------------------------

| z gets too small for the interpolation
NewDoEndPixels:
	move.l	%a6,Z(%sp)
	fmove.l	Z(%sp),%fp0
	move.l	U1(%sp),%d3
	move.l	V1(%sp),%d7
	sub.l	DU1(%sp),%d3
	sub.l	DV1(%sp),%d7
	sub.l	DU1(%sp),%d3
	sub.l	DV1(%sp),%d7
	move.l	%d3,U(%sp)
	move.l	%d7,V(%sp)
	move.l	fx_dz_dx,%d6
	lea	products+4+16(%sp),%a4
	move.l	%a4,%d4
	and.l	#-8,%d4
	lea	(%a2,%d5.l),%a5
	move.l	%d4,%a4
	move.l	%d5,%d4
	subq.l	#1,%d5
	move.l	%d5,%d2
	PRODUCT
	fmove.d	recip1(%pc),%fp1
	fdiv.x	%fp0,%fp1
	bra.s	do_end_pixels

| There are no 2^NBITS chunks, do divide/pixel for whole scanline. d2 = # of pixels, the
| first d4 of them are the ones up to a dword address.
no_chunks:
	lea	(%a2,%d2.l),%a5
	subq.l	#1,%d2
	PRODUCT
	fmove.d	recip1(%pc),%fp1
	fdiv.x	%fp0,%fp1
	CHECK_LAST_Z
	move.l	fx_u,%d3
	move.l	fx_v,%d7
	move.l	%d3,U(%sp)
	move.l	%d7,V(%sp)
	move.l	fx_l,%d1
	asr.l	#8,%d1
do_end_pixels:
	sub.l	%a5,%a2
	move.l	%a2,%d2
	not.l	%d2			| # of pixels - 1
	move.l	fx_du_dx,%d3
	move.l	fx_dv_dx,%d7
	ADVANCE	U,%d3,%d2
	ADVANCE	V,%d7,%d2
	GET_DL_DX
	move.l	pixptr,%a0
	muls.l	%d2,%d5
	lea	gr_fade_table,%a1
	add.l	%d5,%d1			| light of the last pixel
	addq.l	#1,%d2
	move.l	%d4,%a6
	QUOTIENTS U,V,Z
	tst.l	Lighting_on
	beq	no_chunks_nolight
	sub.l	%a6,%d2
	ble.s	only_aligned
	DIV_PIXELS shaded
	move.l	%a6,%d2
	bne.s	aligned
	bra	none_to_do
only_aligned:
	add.l	%a6,%d2
aligned:
	DIV_PIXELS texel
	bra	none_to_do

no_chunks_nolight:
	DIV_PIXELS nolight
none_to_do:
	fmove.l	save_fpcr(%sp),%fpcr
	lea	LOCALS(%sp),%sp
	movem.l	(%sp)+,%d3-%d7/%a2-%a6
	rts

| ==================================================== No Lighting Code ======================================================
tmap_loop_fast_nolight:
	tst.l	Transparency_on
	bne	do_trans2
no_trans2:
	CHUNK	plain,EndOfLoop4_nolight
	bra	no_trans2
do_trans2:
	CHUNK	trans,EndOfLoop4_nolight
	bra	do_trans2

EndOfLoop4_nolight:
	move.l	num_left_over(%sp),%d5
	beq	none_to_do
draw_left_over_nolight:
	lea	-1(%a2,%d5.l),%a5
	PIXELS	trans
	bra	none_to_do

| ================================================= z close to 0 or negative =================================================
| The same without any overlap: z is checked before each division.
| Enter with d2 = # of pixels, a2 = address of the first one.
small_z:
	move.l	fx_z,%d1
	move.l	fx_dz_dx,%d6
	move.l	%d1,Z(%sp)
	move.l	fx_u,%d3
	move.l	fx_v,%d7
	move.l	%d3,U(%sp)
	move.l	%d7,V(%sp)
	move.l	fx_du_dx,%d3
	move.l	fx_dv_dx,%d7
	move.l	pixptr,%a0
	GET_DL_DX
	move.l	fx_l,%d1
	lea	gr_fade_table,%a1
	asr.l	#8,%d1

	move.l	%a2,%d4
	neg.l	%d4
	and.l	#3,%d4
	beq.s	small_z_aligned
	sub.l	%d4,%d2
	bpl.s	1f
	add.l	%d2,%d4
	moveq	#0,%d2
1:	move.l	%d2,num_left_over(%sp)
	move.l	%d4,%d2
	moveq	#0,%d4
	bsr	small_z_pixels
	move.l	num_left_over(%sp),%d2
	beq	none_to_do

small_z_aligned:
	moveq	#1<<NBITS,%d4
	cmp.l	%d4,%d2
	bge.s	small_z_chunks
	moveq	#1,%d4
	bsr	small_z_pixels
	bra	none_to_do

small_z_chunks:
	move.l	%d2,%d5
	and.l	#(1<<NBITS)-1,%d2
	lsr.l	#NBITS,%d5
	move.l	%d2,num_left_over(%sp)
	move.l	%d5,num_chunks(%sp)
	lsl.l	#NBITS,%d3
	lsl.l	#NBITS,%d7
	lsl.l	#NBITS,%d6
	move.l	%d3,DU1(%sp)
	move.l	%d7,DV1(%sp)
	move.l	%d6,DZ1(%sp)
	moveq	#10,%d6
	moveq	#1<<NBITS,%d2
	bsr	small_z_quotients

small_z_loop:
	move.l	QU(%sp),%a5
	move.l	QV(%sp),%a6
	bsr	small_z_next
	beq	none_to_do		| would be dividing by 0, so abort
	bsr	small_z_quotients
	CHUNK_UV
	INDEX2
	lea	(1<<NBITS)-1(%a2),%a5
	bsr	small_z_draw
	subq.l	#1,num_chunks(%sp)
	bne	small_z_loop

	move.l	num_left_over(%sp),%d5
	beq	none_to_do
	move.l	QU(%sp),%a5
	move.l	QV(%sp),%a6
	tst.l	Lighting_on
	beq.s	small_z_left_over
	move.l	Z(%sp),%d3
	move.l	%d3,%d4
	add.l	DZ1(%sp),%d4
	bmi.s	bah_bah
	move.l	%d3,%d7
	add.l	%d3,%d3
	lsl.l	#2,%d4
	add.l	%d7,%d3
	cmp.l	%d4,%d3
	blt.s	small_z_left_over
bah_bah:
	move.l	%d5,%d2
	move.l	fx_du_dx,%d3
	move.l	fx_dv_dx,%d7
	move.l	fx_dz_dx,%d6
	moveq	#0,%d4
	bsr	small_z_pixels
	bra	none_to_do

small_z_left_over:
	bsr	small_z_next
	beq	none_to_do		| would be dividing by 0, so abort
	bpl.s	small_z_positive

| z went negative: step back by half, a quarter and an eighth of the chunk until it is positive again
	move.l	DU1(%sp),%d3
	move.l	DV1(%sp),%d7
	move.l	DZ1(%sp),%d4
	moveq	#NBITS-1,%d0
1:	asr.l	#1,%d3
	asr.l	#1,%d7
	asr.l	#1,%d4
	sub.l	%d3,U(%sp)
	sub.l	%d7,V(%sp)
	sub.l	%d4,%d5
	bpl.s	small_z_positive
	subq.l	#1,%d0
	bne.s	1b

small_z_positive:
	moveq	#1<<(ZSHIFT+1),%d4
	cmp.l	%d4,%d5
	bge.s	1f
	move.l	%d4,%d5
1:	move.l	%d5,Z(%sp)
	bsr	small_z_quotients
	CHUNK_UV
	INDEX2
	move.l	num_left_over(%sp),%d5
	tst.l	Lighting_on
	bne	draw_left_over
	bra	draw_left_over_nolight

| Draw from a2 to a5.
small_z_draw:
	tst.l	Lighting_on
	beq	small_z_draw_nolight
	tst.l	Transparency_on
	bne.s	1f
	PIXELS	lit
	rts
1:	PIXELS	end
	rts
small_z_draw_nolight:
	tst.l	Transparency_on
	bne.s	1f
	PIXELS	plain
	rts
1:	PIXELS	trans
	rts

	.equ	RET,4			| return address on the stack

| Draw d2 pixels. d4 = 0: colour 255 is checked before the fade table, 1: after it
small_z_pixels:
	fmove.d	recip1(%pc),%fp0
	fdiv.l	RET+Z(%sp),%fp0
	fmove.x	%fp0,%fp1
	fmul.l	RET+U(%sp),%fp0
	fmul.l	RET+V(%sp),%fp1
	fmove.l	%fp0,RET+PU(%sp)
	fmove.l	%fp1,RET+PV(%sp)
	moveq	#63,%d0
	and.l	RET+PV(%sp),%d0
	moveq	#63,%d5
	lsl.l	#6,%d0
	and.l	RET+PU(%sp),%d5
	or.l	%d5,%d0
	move.l	%d1,%d5
	add.l	%a3,%d1
	move.b	(%a0,%d0.l),%d5
	tst.l	Lighting_on
	beq.s	3f
	tst.l	%d4
	bne.s	2f
	cmp.b	#255,%d5
	beq.s	4f
	move.b	(%a1,%d5.w),%d5
	bra.s	5f
2:	move.b	(%a1,%d5.w),%d5
3:	cmp.b	#255,%d5
	beq.s	4f
5:	move.b	%d5,(%a2)
4:	addq.l	#1,%a2
	add.l	%d3,RET+U(%sp)
	add.l	%d7,RET+V(%sp)
	add.l	%d6,RET+Z(%sp)
	beq.s	1f			| would be dividing by 0, so abort
	subq.l	#1,%d2
	bne.s	small_z_pixels
	rts
1:	addq.l	#RET,%sp
	bra	none_to_do

| U, V, Z of the next chunk, d5 = z
small_z_next:
	move.l	DU1+RET(%sp),%d3
	add.l	%d3,U+RET(%sp)
	move.l	DV1+RET(%sp),%d4
	add.l	%d4,V+RET(%sp)
	move.l	DZ1+RET(%sp),%d5
	add.l	Z+RET(%sp),%d5
	move.l	%d5,Z+RET(%sp)
	rts

| QU, QV = u/z, v/z. A quotient which does not fit into 32 bits becomes 0.
| The PC version stops with a divide error there.
small_z_quotients:
	move.l	RET+Z(%sp),%d5
	bpl.s	1f
	neg.l	%d5
1:	move.l	RET+U(%sp),%d3
	bpl.s	1f
	neg.l	%d3
1:	move.l	RET+V(%sp),%d4
	bpl.s	1f
	neg.l	%d4
1:	rol.l	#5,%d3			| |u| >> 27
	rol.l	#5,%d4
	and.l	#31,%d3
	and.l	#31,%d4
	clr.l	RET+QU(%sp)
	clr.l	RET+QV(%sp)
	fmove.d	recip16(%pc),%fp0
	fdiv.l	RET+Z(%sp),%fp0
	fmove.x	%fp0,%fp1
	cmp.l	%d5,%d3
	bcc.s	1f
	fmul.l	RET+U(%sp),%fp0
	fmove.l	%fp0,RET+QU(%sp)
1:	cmp.l	%d5,%d4
	bcc.s	1f
	fmul.l	RET+V(%sp),%fp1
	fmove.l	%fp1,RET+QV(%sp)
1:	rts

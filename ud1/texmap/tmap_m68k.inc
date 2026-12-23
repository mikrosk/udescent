| Pixel loops shared by the scanline renderers

#ifndef TMAP_M68K_INC
#define TMAP_M68K_INC

| d0	v:u, both as 6:10	a0	texture, 64x64
| d1	light, level in 8-15	a1	fade table, 256 bytes per level
| d2	16			a2	destination
| d4/d7	texture indices of a pair	a3	light step
| d5/d3	colours of a pair	a4	v:u step
| d6	10
|
| The pixels are drawn in pairs. While one pair is fetched, lit and stored, the
| texture indices of the next one are computed. This order lets the 68060
| execute two instructions per cycle without waiting for an index register.
| The words of the index are swapped by a rotation, because swap does not pair.
|
| kind	colour 255	light
| lit	drawn		steps on every pixel
| level	drawn		d3 and d5 contain the level, which is the same for all pixels
| hold	skipped		steps on drawn pixels only
| end	skipped		steps on every pixel
| plain	drawn		none
| trans	skipped		none

| Texture indices of the first pair, v*64+u
	.macro	INDEX2
	move.l	%d0,%d4
	add.l	%a4,%d0
	move.l	%d0,%d7
	rol.l	%d2,%d4
	add.l	%a4,%d0
	rol.l	%d2,%d7
	lsr.w	%d6,%d4
	lsr.w	%d6,%d7
	rol.l	#6,%d4
	rol.l	#6,%d7
	.endm

| Draw a pair and compute the texture indices of the next one.
	.macro	PAIR_lit
	move.l	%d1,%d5
	move.b	(%a0,%d4.w),%d5
	add.l	%a3,%d1
	move.l	%d0,%d4
	move.l	%d1,%d3
	add.l	%a3,%d1
	move.b	(%a0,%d7.w),%d3
	rol.l	%d2,%d4
	add.l	%a4,%d0
	move.b	(%a1,%d5.w),%d5
	move.l	%d0,%d7
	rol.l	%d2,%d7
	lsr.w	%d6,%d4
	add.l	%a4,%d0
	rol.l	#6,%d4
	move.b	(%a1,%d3.w),%d3
	lsr.w	%d6,%d7
	rol.l	#6,%d7
	move.b	%d5,(%a2)+
	move.b	%d3,(%a2)+
	.endm

	.macro	PAIR_level
	move.b	(%a0,%d4.w),%d5
	move.l	%d0,%d4
	add.l	%a4,%d0
	rol.l	%d2,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%d0,%d7
	lsr.w	%d6,%d4
	rol.l	%d2,%d7
	move.b	(%a1,%d5.w),%d5
	rol.l	#6,%d4
	lsr.w	%d6,%d7
	move.b	%d5,(%a2)+
	rol.l	#6,%d7
	move.b	(%a1,%d3.w),%d3
	add.l	%a4,%d0
	move.b	%d3,(%a2)+
	.endm

	.macro	PAIR_plain
	move.b	(%a0,%d4.w),%d5
	move.l	%d0,%d4
	rol.l	%d2,%d4
	move.b	%d5,(%a2)+
	lsr.w	%d6,%d4
	add.l	%a4,%d0
	rol.l	#6,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%d0,%d7
	rol.l	%d2,%d7
	move.b	%d3,(%a2)+
	lsr.w	%d6,%d7
	rol.l	#6,%d7
	add.l	%a4,%d0
	.endm

	.macro	PAIR_hold
	move.l	%d1,%d5
	move.b	(%a0,%d4.w),%d5
	move.l	%d0,%d4
	add.l	%a4,%d0
	rol.l	%d2,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%d0,%d7
	lsr.w	%d6,%d4
	rol.l	%d2,%d7
	cmp.b	#255,%d5
	beq.s	.Lskip1\@
	move.b	(%a1,%d5.w),%d5
	add.l	%a3,%d1
	move.b	%d5,(%a2)
.Lskip1\@:
	move.l	%d1,%d5
	rol.l	#6,%d4
	move.b	%d3,%d5
	lsr.w	%d6,%d7
	cmp.b	#255,%d3
	beq.s	.Lskip2\@
	move.b	(%a1,%d5.w),%d5
	add.l	%a3,%d1
	move.b	%d5,1(%a2)
.Lskip2\@:
	add.l	%a4,%d0
	rol.l	#6,%d7
	addq.l	#2,%a2
	.endm

	.macro	PAIR_end
	move.l	%d1,%d5
	move.b	(%a0,%d4.w),%d5
	add.l	%a3,%d1
	move.l	%d0,%d4
	move.l	%d1,%d3
	add.l	%a4,%d0
	move.b	(%a0,%d7.w),%d3
	rol.l	%d2,%d4
	move.l	%d0,%d7
	add.l	%a3,%d1
	lsr.w	%d6,%d4
	add.l	%a4,%d0
	rol.l	%d2,%d7
	cmp.b	#255,%d5
	beq.s	.Lskip1\@
	move.b	(%a1,%d5.w),%d5
	move.b	%d5,(%a2)
.Lskip1\@:
	rol.l	#6,%d4
	addq.l	#2,%a2
	lsr.w	%d6,%d7
	cmp.b	#255,%d3
	beq.s	.Lskip2\@
	move.b	(%a1,%d3.w),%d3
	move.b	%d3,-1(%a2)
.Lskip2\@:
	rol.l	#6,%d7
	.endm

	.macro	PAIR_trans
	move.b	(%a0,%d4.w),%d5
	move.l	%d0,%d4
	add.l	%a4,%d0
	rol.l	%d2,%d4
	move.b	(%a0,%d7.w),%d3
	move.l	%d0,%d7
	lsr.w	%d6,%d4
	rol.l	%d2,%d7
	cmp.b	#255,%d5
	beq.s	.Lskip1\@
	move.b	%d5,(%a2)
.Lskip1\@:
	rol.l	#6,%d4
	lsr.w	%d6,%d7
	cmp.b	#255,%d3
	beq.s	.Lskip2\@
	move.b	%d3,1(%a2)
.Lskip2\@:
	add.l	%a4,%d0
	rol.l	#6,%d7
	addq.l	#2,%a2
	.endm

| Draw the pixel with index d4.
	.macro	PIXEL kind
	.ifnc	\kind,plain
	.ifnc	\kind,trans
	move.l	%d1,%d5
	.endif
	.endif
	move.b	(%a0,%d4.w),%d5
	.ifnc	\kind,lit
	.ifnc	\kind,plain
	cmp.b	#255,%d5
	beq.s	.Lskip\@
	.endif
	.endif
	.ifc	\kind,plain
	move.b	%d5,(%a2)
	.else
	.ifc	\kind,trans
	move.b	%d5,(%a2)
	.else
	move.b	(%a1,%d5.w),(%a2)
	.endif
	.endif
.Lskip\@:
	.endm

| Draws from a2 to a5, the address of the last pixel. INDEX2 comes first.
	.macro	PIXELS kind
	cmp.l	%a5,%a2
	bcc.s	.Lodd\@
	.balignw	4,0x51fc
.Lpair\@:
	PAIR_\kind
	cmp.l	%a5,%a2
	bcs.s	.Lpair\@
.Lodd\@:
	bne.s	.Ldone\@
	PIXEL	\kind
.Ldone\@:
	.endm

#endif

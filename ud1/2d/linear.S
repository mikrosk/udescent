| Routines to access linear VGA memory
| Translated from 2d/linear.asm.

	.bss
	.balign	4

		| Put data here

	.globl	gr_var_color
	.globl	gr_var_bitmap
	.globl	gr_var_bwidth
gr_var_color:	.skip	4
gr_var_bitmap:	.skip	4
gr_var_bwidth:	.skip	4

	.text

| void gr_linear_line( int x0, int y0, int x1, int y1 )

| Fast run length slice line drawing implementation for mode 0x13, the VGA's
| 320x200 256-color mode.
| Draws a line between the specified endpoints in color Color.

| d0	x0, WholeStep: minimum run length
| d1	y0, AdjUp: error term adjust up on each advance
| d2	x1, XDelta, error term
| d3	y1, YDelta, runs left
| d4	pixels left in the run
| d5	distance from one pixel of a run to the next
| d6	color
| d7	distance from one run to the next
| a0	destination
| a1	length of the final run
| a2	AdjDown: error term adjust down when error term turns over

	.balign	4
	.globl	gr_linear_line
gr_linear_line:

	movem.l	%d3-%d7/%a2,-(%sp)
	move.l	28(%sp),%d3

| We'll draw top to bottom, to reduce the number of cases we have to handle,
| and to make lines between the same endpoints always draw the same pixels.

	cmp.l	%d3,%d1
	jle	LineIsTopToBottom
	exg	%d1,%d3			|swap endpoints
	exg	%d0,%d2

LineIsTopToBottom:

| Point a0 to the first pixel to draw.
	move.l	gr_var_bwidth,%d7
	sub.l	%d1,%d3			|YDelta (guaranteed to be positive)
	mulu.l	%d7,%d1			|YStart * bwidth
	move.l	gr_var_bitmap,%a0
	add.l	%d0,%d1
	move.b	gr_var_color+3,%d6
	add.l	%d1,%a0			|a0 = YStart * bwidth + XStart
					| = offset of initial pixel

| Figure out whether we're going left or right, and how far we're going
| horizontally. In the process, special-case vertical lines, for speed and
| to avoid nasty boundary conditions and division by 0.

	sub.l	%d0,%d2			|XDelta
	jne	NotVerticalLine		|XDelta == 0 means vertical line
					|it is a vertical line
					|yes, special case vertical line

VLoop:
	move.b	%d6,(%a0)
	lea	(%a0,%d7.l),%a0
	subq.l	#1,%d3
	jpl	VLoop
	movem.l	(%sp)+,%d3-%d7/%a2
	rts

| Special-case code for horizontal lines.

IsHorizontalLine:
	tst.l	%d5			|left to right?
	jpl	DirSet			|yes
	sub.l	%d2,%a0			|currently right to left, point to left end
DirSet:
	move.l	%d2,%d0
	move.l	%d6,%d1
	addq.l	#1,%d0			|# of pixels to draw
	movem.l	(%sp)+,%d3-%d7/%a2
	jra	rle_stosb

| Special-case code for diagonal lines.

IsDiagonalLine:
	add.l	%d7,%d5			|advance distance from one pixel to next

DLoop:
	move.b	%d6,(%a0)
	lea	(%a0,%d5.l),%a0
	subq.l	#1,%d3
	jpl	DLoop
	movem.l	(%sp)+,%d3-%d7/%a2
	rts

NotVerticalLine:
	jpl	LeftToRight		|left to right, all set
	moveq	#-1,%d5			|right to left, so XAdvance = -1
	neg.l	%d2			|abs(XDelta)
	jra	XAdvanceSet
LeftToRight:
	moveq	#1,%d5
XAdvanceSet:

| Special-case horizontal lines.

	tst.l	%d3			|YDelta == 0?
	jeq	IsHorizontalLine	|yes

| Special-case diagonal lines.
	cmp.l	%d2,%d3			|YDelta == XDelta?
	jeq	IsDiagonalLine		|yes

| Determine whether the line is X or Y major, and handle accordingly.
| The pixels of a run lie side by side in an X-major (more horizontal than
| vertical) line and below each other in a Y-major one. The rest is the same;
| X and Y of the comments below are those of an X-major line.
	jcs	XMajor
	exg	%d2,%d3
	exg	%d5,%d7

XMajor:
	move.l	%d2,%d0			|XDelta
	divul.l	%d3,%d1:%d0		|d0 = XDelta/YDelta
					| (minimum # of pixels in a run in this line)
					|d1 = XDelta % YDelta
	move.l	%d3,%d4
	move.l	%d1,%d2
	add.l	%d4,%d4			|error term adjust when the error term turns
					| over, used to factor out the X step made at
					| that time
	add.l	%d1,%d1			|error term adjust each time Y steps by 1;
					| used to tell when one extra pixel should be
					| drawn as part of a run, to account for
					| fractional steps along the X axis per
					| 1-pixel steps along Y

| Initial error term; reflects an initial step of 0.5 along the Y axis.
	sub.l	%d4,%d2			|(XDelta % YDelta) - (YDelta * 2)
					| = initial error term
	move.l	%d4,%a2

| The initial and last runs are partial, because Y advances only 0.5 for
| these runs, rather than 1. Divide one full run, plus the initial pixel,
| between the initial and last runs.
	move.l	%d0,%d4			|whole step (minimum run length)
	lsr.l	#1,%d4
	addq.l	#1,%d4			|initial pixel count = (whole step / 2) + 1;
					| (may be adjusted later). This is also the
					| final run pixel count
	move.l	%d4,%a1			|remember final run pixel count for later
| If the basic run length is even and there's no fractional advance, we have
| one pixel that could go to either the initial or last partial run, which
| we'll arbitrarily allocate to the last run.
| If there is an odd number of pixels per run, we have one pixel that can't
| be allocated to either the initial or last partial run, so we'll add 0.5 to
| the error term so this pixel will be handled by the normal full-run loop.
	btst	#0,%d0			|is run length even?
	jeq	EvenLength
	add.l	%d3,%d2			|odd length, add YDelta to error term
					| (add 0.5 of a pixel to the error term)
	jra	XMajorAdjustDone
EvenLength:
	tst.l	%d1			|is the adjust up equal to 0?
	jne	XMajorAdjustDone	|no
	subq.l	#1,%d4			|both conditions met; make initial run 1
					| shorter

XMajorAdjustDone:

| Draw the first, partial run of pixels.
XMajorFirstLoop:
	move.b	%d6,(%a0)
	lea	(%a0,%d5.l),%a0
	subq.l	#1,%d4
	jne	XMajorFirstLoop
	add.l	%d7,%a0			|advance along the minor axis (Y)
| Draw all full runs.
	subq.l	#1,%d3			|are there more than 2 scans, so there are
					| some full runs? (d3 = # scans - 2)
	jeq	XMajorDrawLast		|no, no full runs
	subq.l	#1,%d2			|adjust error term by -1 so we can use
					| carry test
XMajorFullRunsLoop:
	move.l	%d0,%d4			|run is at least this long
	add.l	%d1,%d2			|advance the error term and add an extra
	jcc	XMajorRunLoop		| pixel if the error term so indicates
	addq.l	#1,%d4			|one extra pixel in run
	sub.l	%a2,%d2			|reset the error term
XMajorRunLoop:
	move.b	%d6,(%a0)		|draw this scan line's run
	lea	(%a0,%d5.l),%a0
	subq.l	#1,%d4
	jne	XMajorRunLoop
	add.l	%d7,%a0			|advance along the minor axis (Y)

	subq.l	#1,%d3
	jne	XMajorFullRunsLoop
| Draw the final run of pixels.
XMajorDrawLast:
	move.l	%a1,%d4			|get back the final run pixel length
XMajorLastLoop:
	move.b	%d6,(%a0)
	lea	(%a0,%d5.l),%a0
	subq.l	#1,%d4
	jne	XMajorLastLoop

	movem.l	(%sp)+,%d3-%d7/%a2
	rts

| void gr_linear_stosd( void * source, unsigned char color, unsigned short nbytes )

	.balign	4
	.globl	gr_linear_stosd
gr_linear_stosd:

			| a0 -> Destination buffer
			| d0 -> Byte to store
			| d1 -> Number of bytes to move

	moveq	#0,%d2
	move.w	%d1,%d2
	move.l	%d0,%d1
	move.l	%d2,%d0
	jra	rle_stosb

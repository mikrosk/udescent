| Polygon object interpreter
| Translated from 3d/interp.asm.

#include "3d_m68k.inc"

	.data
	.balign	4

|table with address for each opcode
opcode_table:	.long	op_eof	|0 = eof
	.long	op_defpoints	|1 = defpoints
	.long	op_flatpoly	|2 = flat-shaded polygon
	.long	op_tmappoly	|3 = texture-mapped polygon
	.long	op_sortnorm	|4 = sort by normal
	.long	op_rodbm	|5 = rod bitmap
	.long	op_subcall	|6 = call a subobject
	.long	op_defp_start	|7 = defpoints with start
	.long	op_glow		|8 = glow value for next poly

	.equ	n_opcodes,(.-opcode_table)/4

|the same for morphing objects
morph_opcode_table:	.long	op_eof
	.long	morph_defpoints
	.long	morph_flatpoly
	.long	morph_tmappoly
	.long	op_sortnorm
	.long	op_rodbm
	.long	op_subcall
	.long	morph_defp_start
	.long	op_glow

|light value for the next tmap
glow_num:	.long	-1	|-1 means off

	.globl	highest_texture_num
highest_texture_num:	.word	0

	.bss
	.balign	4

bitmap_ptr:	.skip	4
anim_angles:	.skip	4	|pointer to angle data

morph_points:	.skip	4	|alternate points for morph

glow_values:	.skip	4	|ptr to array of values

rod_top_p:	.skip	sizeof_g3s_point
rod_bot_p:	.skip	sizeof_g3s_point

morph_pointlist:	.skip	3*4

morph_uvls:	.skip	3*12

|the light for the current model
model_light:	.skip	4

|ptr to array of points
Interp_point_list:	.skip	4

	.equ	MAX_POINTS_PER_POLY,25

|length of the list given to g3_set_interp_points (MAX_POLYGON_VECS)
	.equ	MAX_INTERP_POINTS,1000

point_list:	.skip	MAX_POINTS_PER_POLY*4

zero_angles:	.skip	sizeof_vms_angvec	|for if no angles specified


	.text

	.globl	g3_set_interp_points,g3_draw_polygon_model,g3_init_polygon_model
	.globl	g3_draw_morphing_model

	.balign	4
bias63:	.long	BIAS63

|Registers of the interpreter: a2=interp ptr, a3=opcode table. The handlers use all other ones.

|get and jump to next opcode
.macro	next
	moveq	#0,%d0
	move.w	(%a2),%d0
	cmp.w	#n_opcodes,%d0	|unknown opcode ends the list
	bcc	op_eof
	move.l	(%a3,%d0.l*4),%a0
	jmp	(%a0)
	.endm

|get and call the next opcode
.macro	call_next
	moveq	#0,%d0
	move.w	(%a2),%d0
	cmp.w	#n_opcodes,%d0	|unknown opcode: empty list
	bcc.s	.Lbad_opcode\@
	move.l	(%a3,%d0.l*4),%a0
	jsr	(%a0)
.Lbad_opcode\@:
	.endm

|address of the point with the number at \num. \list=Interp_point_list
.macro	get_point num,list,t,p
	moveq	#0,\t
	move.w	\num,\t
	mulu.w	#sizeof_g3s_point,\t
	add.l	\list,\t
	move.l	\t,\p
	.endm

|give the interpreter an array of points to use
g3_set_interp_points:
	move.l	%a0,Interp_point_list
	rts

|interpreter to draw polygon model
|takes a0=ptr to object, a1=ptr to array of bitmap pointers,
|4(sp)=ptr to anim angles, d0=light value, 8(sp)=ptr to array of glow values
g3_draw_polygon_model:
	movem.l	%d3-%d7/%a2-%a6,-(%sp)

	move.l	%a0,%a2		|a2 = interp ptr
	lea	opcode_table,%a3

	move.l	%a1,bitmap_ptr	|save ptr to bitmap array
	move.l	44(%sp),anim_angles
	move.l	%d0,model_light
	move.l	48(%sp),glow_values

	moveq	#-1,%d1
	move.l	%d1,glow_num

	call_next

	moveq	#1,%d0
	movem.l	(%sp)+,%d3-%d7/%a2-%a6
	rts

|handlers for opcodes

|end of a model or sub-rountine
op_eof:	rts

|define a list of points
op_defpoints:
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num points
	moveq	#0,%d1		|starting point num
	move.l	Interp_point_list,%a0
	addq.l	#4,%a2
check_points:
	add.l	%d3,%d1		|points must fit in the list
	move.l	%a2,%a1
	cmp.l	#MAX_INTERP_POINTS,%d1
	bhi.s	bad_point_list
	bsr	rotate_points
	move.l	%a1,%a2
	next

|bad point list: step past it
bad_point_list:
	lea	(%a2,%d3.l*8),%a2
	lea	(%a2,%d3.l*4),%a2
	next

|define a list of points, with starting point num specified
op_defp_start:
	get_point 4(%a2),Interp_point_list,%d0,%a0	|starting point num
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num points
	moveq	#0,%d1
	move.w	4(%a2),%d1	|starting point num
	addq.l	#8,%a2
	bra.s	check_points

|rotates d3 vectors from a1 to the points at a0, like g3_rotate_point.
|a copy of the matrix as doubles is made for the loop. The stack is aligned to 8 bytes for the doubles.
|returns a1=end of the vectors. changes d0-d4 a0 a4-a6 fp0 fp1
	.equ	RL_MATRIX,56
	.equ	RL_POS,RL_MATRIX+9*8
	.equ	RL_SIZE,RL_POS+sizeof_vms_vector
rotate_points:
	tst.l	%d3
	beq	rotate_none
	move.l	%sp,%a6
	lea	-RL_SIZE(%sp),%a5
	move.l	%a5,%d0
	and.w	#-8,%d0
	move.l	%d0,%sp
	lea	View_matrix,%a4
	lea	RL_MATRIX(%sp),%a5
	moveq	#9,%d0
1:	fmove.l	(%a4)+,%fp0
	fmove.d	%fp0,(%a5)+
	subq.l	#1,%d0
	bne.s	1b
	lea	View_position,%a4
	move.l	(%a4)+,(%a5)+
	move.l	(%a4)+,(%a5)+
	move.l	(%a4),(%a5)

rotate_loop:
	rotate_and_code d,2,RL_MATRIX,%sp,%d4,rotate_loop_big,RL_POS+v_x(%sp),RL_POS+v_y(%sp),RL_POS+v_z(%sp)
rotate_next:
	lea	sizeof_g3s_point(%a0),%a0
	subq.l	#1,%d3
	bne	rotate_loop

	move.l	%a6,%sp
rotate_none:
	rts

rotate_loop_big:
	movem.l	%a0-%a1,-(%sp)
	lea	-sizeof_vms_vector(%a1),%a1
	jsr	g3_rotate_point
	movem.l	(%sp)+,%a0-%a1
	bra	rotate_next


|draw a flat-shaded polygon
op_flatpoly:
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num verts
	moveq	#-3,%d0
	add.l	%d3,%d0
	cmp.l	#MAX_POINTS_PER_POLY-3,%d0	|too few or too many?
	bhi.s	flat_not_facing
	lea	4(%a2),%a0	|point
	lea	16(%a2),%a1	|vector
	jsr	g3_check_normal_facing
	tst.b	%d0
	beq.s	flat_not_facing

|polygon is facing, so draw it

	moveq	#0,%d0
	move.w	28(%a2),%d0	|get color
	jsr	gr_setcolor	|set it

	lea	30(%a2),%a4	|point number list

	|make list of point pointers

	bsr	make_point_list
	move.l	%d3,%d0
	lea	point_list,%a0
	jsr	g3_draw_poly

|polygon is not facing (or we've plotted it). jump to next opcode
flat_not_facing:
	moveq	#-2,%d0
	and.l	%d3,%d0
	lea	32(%a2,%d0.l*2),%a2	|adjust for pad
	next

|makes point_list from the d3 point numbers at a4
|changes d0 d1 a0 a1 a4
make_point_list:
	move.l	%d3,%d1
	move.l	Interp_point_list,%a1
	lea	point_list,%a0
1:	moveq	#0,%d0
	move.w	(%a4)+,%d0	|get point number
	mulu.w	#sizeof_g3s_point,%d0
	add.l	%a1,%d0
	move.l	%d0,(%a0)+
	subq.l	#1,%d1
	bne.s	1b
	rts

|set the glow value for the next tmap
op_glow:
	tst.l	glow_values
	beq.s	skip_glow
	moveq	#0,%d0
	move.w	2(%a2),%d0	|callers pass a single glow value
	bne.s	skip_glow
	move.l	%d0,glow_num
skip_glow:
	addq.l	#4,%a2
	next


|draw a texture map
op_tmappoly:
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num verts
	lea	4(%a2),%a0	|point
	lea	16(%a2),%a1	|normal
	moveq	#-3,%d0
	moveq	#-2,%d4
	add.l	%d3,%d0
	and.l	%d3,%d4
	cmp.l	#MAX_POINTS_PER_POLY-3,%d0	|too few or too many?
	bhi	bad_tmappoly
	jsr	g3_check_normal_facing
	lea	32(%a2,%d4.l*2),%a5	|get uvl list
	tst.b	%d0
	beq	tmap_not_facing

|polygon is facing, so draw it

|calculate light from surface normal

	move.l	glow_num,%d0	|glow override?
	bmi.s	no_glow
|special glow lighting, which doesn't care about surface normal
	move.l	glow_values,%a0
	move.l	(%a0,%d0.l*4),%d0
	moveq	#-1,%d1
	move.l	%d1,glow_num
	bra.s	got_light_value
no_glow:
	bsr	surface_light

|now poke light into l values
got_light_value:
	move.l	%a5,%a0
	move.l	%d3,%d1
l_loop:	move.l	%d0,8(%a0)
	lea	12(%a0),%a0
	subq.l	#1,%d1
	bne.s	l_loop

|now draw it
	|make list of point pointers

	lea	30(%a2),%a4	|point number list
	bsr	make_point_list

	moveq	#0,%d1
	move.w	28(%a2),%d1	|get bitmap number
	move.l	bitmap_ptr,%a0
	move.l	(%a0,%d1.l*4),-(%sp)
	lea	point_list,%a0
	move.l	%a5,%a1
	move.l	%d3,%d0
	jsr	g3_draw_tmap
	addq.l	#4,%sp

|polygon is not facing (or we've plotted it). jump to next opcode
tmap_not_facing:
	lea	(%a5,%d3.l*8),%a2
	lea	(%a2,%d3.l*4),%a2	|point past uvls
	next

bad_tmappoly:
	lea	32(%a2,%d4.l*2),%a5	|get uvl list
	bra.s	tmap_not_facing

|light of the polygon at a2 from its surface normal and the light of the model
|returns d0. changes d1 d2 d5-d7 a0 a1 fp0-fp2
surface_light:
	lea	View_matrix+fvec,%a0
	lea	16(%a2),%a1	|normal
	jsr	vm_vec_dotprod
	neg.l	%d0
|scale light by model light
	move.l	%d0,%d1
	add.l	%d0,%d0
	add.l	%d1,%d0		|d0 *= 3
	asr.l	#2,%d0		|d0 *= 3/4
	add.l	#f1_0/4,%d0	|d0 = 1/4 + d0 * 3/4
	move.l	model_light,%d1
	moveq	#16,%d7
	fixmul	%d0,%d1,%d5,%d6,%d7
	rts

|sort based on surface normal
op_sortnorm:
	lea	16(%a2),%a0	|point
	lea	4(%a2),%a1	|vector
	jsr	g3_check_normal_facing

	moveq	#0,%d3
	moveq	#0,%d4
	move.w	28(%a2),%d3	|get front offset
	move.w	30(%a2),%d4	|get back offset
	tst.b	%d0
	beq.s	sortnorm_not_facing

|is facing.  draw back then front

	exg	%d3,%d4

|is not facing.  draw front then back

sortnorm_not_facing:
	move.l	%a2,-(%sp)
	move.l	%d4,-(%sp)
	add.l	%d3,%a2
	call_next
	move.l	(%sp)+,%d4
	move.l	(%sp),%a2
	add.l	%d4,%a2
	call_next
	move.l	(%sp)+,%a2

	lea	32(%a2),%a2
	next

|draw a rod bitmap
op_rodbm:
	lea	20(%a2),%a1	|bot point
	lea	rod_bot_p,%a0
	jsr	g3_rotate_point

	lea	4(%a2),%a1	|top point
	lea	rod_top_p,%a0
	jsr	g3_rotate_point

	moveq	#0,%d2
	move.w	2(%a2),%d2	|get bitmap number
	move.l	bitmap_ptr,%a0
	move.l	(%a0,%d2.l*4),%a0
	pea	rod_top_p
	lea	rod_bot_p,%a1
	move.l	16(%a2),%d0	|bot width
	move.l	32(%a2),%d1	|top width
	move.l	#f1_0,%d2	|light value

	jsr	g3_draw_rod_tmap
	addq.l	#4,%sp

	lea	36(%a2),%a2
	next


|draw a subobject
op_subcall:
	moveq	#0,%d0
	move.w	2(%a2),%d0	|get object number

|get ptr to angles
	move.l	anim_angles,%d1
	bne.s	angles_not_null
|angles not specified.  Use zero angles
	lea	zero_angles,%a1
	bra.s	got_angles
angles_not_null:
	mulu.w	#sizeof_vms_angvec,%d0
	add.l	%d1,%d0
	move.l	%d0,%a1
got_angles:
	|angles in a1

	lea	4(%a2),%a0	|get position
	jsr	g3_start_instance_angles

	move.l	%a2,-(%sp)
	moveq	#0,%d0
	move.w	16(%a2),%d0
	add.l	%d0,%a2		|offset of subobject
	call_next		|draw the subobject
	move.l	(%sp)+,%a2

	jsr	g3_done_instance

	lea	20(%a2),%a2
	next


|initialize a polygon object
|translate colors, scale UV values
|takes a0=ptr to model
g3_init_polygon_model:
	move.w	#-1,highest_texture_num

	move.l	%a2,-(%sp)
	move.l	%a0,%a2
	bsr	init_loop
	move.l	(%sp)+,%a2
	rts


|takes a2=ptr to model. changes d0-d2 a0 a1 a2
init_loop:
	moveq	#0,%d1
	move.w	2(%a2),%d1	|count of points
	move.w	(%a2),%d0	|get opcode
	bne.s	not_eof
	rts
not_eof:

|defpoints
	subq.w	#1,%d0		|defpoints
	bne.s	not_defpoints
	addq.l	#4,%a2
	bra	skip_points
not_defpoints:

|flat polygon
	subq.w	#2-1,%d0
	bne.s	not_flatpoly
	moveq	#0,%d0
	move.w	28(%a2),%d0	|get color
	jsr	gr_find_closest_color_15bpp

	move.w	%d0,28(%a2)	|store new color

	moveq	#0,%d1
	move.w	2(%a2),%d1	|get nverts
	and.w	#0xfffe,%d1
	lea	32(%a2,%d1.l*2),%a2	|adjust for pad
	bra	init_loop
not_flatpoly:

|tmap polygon
	subq.w	#3-2,%d0
	bne.s	not_tmappoly
	move.w	28(%a2),%d0	|get bitmap number
	cmp.w	highest_texture_num,%d0
	ble.s	not_new
	move.w	%d0,highest_texture_num
not_new:
	moveq	#-2,%d0
	and.l	%d1,%d0
	lea	32(%a2,%d0.l*2),%a2	|point at uvls
	bra	skip_points		|size of uvls is that of vectors
not_tmappoly:

|sort
	subq.w	#4-3,%d0	|sortnorm
	bne.s	not_sortnorm

	move.l	%a2,-(%sp)
	moveq	#0,%d0
	move.w	28(%a2),%d0	|get front offset
	add.l	%d0,%a2
	bsr	init_loop
	move.l	(%sp),%a2
	moveq	#0,%d0
	move.w	30(%a2),%d0	|get back offset
	add.l	%d0,%a2
	bsr	init_loop
	move.l	(%sp)+,%a2
	lea	32(%a2),%a2

	bra	init_loop
not_sortnorm:
	subq.w	#5-4,%d0
	bne.s	not_rodbm

	lea	36(%a2),%a2
	bra	init_loop

not_rodbm:
	subq.w	#6-5,%d0
	bne.s	not_subcall

	move.l	%a2,-(%sp)
	moveq	#0,%d0
	move.w	16(%a2),%d0	|get subobj offset
	add.l	%d0,%a2
	bsr	init_loop
	move.l	(%sp)+,%a2

	lea	20(%a2),%a2
	bra	init_loop
not_subcall:
	subq.w	#7-6,%d0	|defpoints
	bne.s	not_defpoints_st
	addq.l	#8,%a2
skip_points:
	move.l	%d1,%d0		|*3
	add.l	%d0,%d0
	add.l	%d1,%d0
	lea	(%a2,%d0.l*4),%a2
	bra	init_loop
not_defpoints_st:
	subq.w	#8-7,%d0
	bne.s	not_glow
	addq.l	#4,%a2
	bra	init_loop
not_glow:
	rts			|unknown opcode ends the list


|;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

|Special code to draw morphing objects

|define a list of points
morph_defpoints:
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num points
	moveq	#0,%d1		|starting point num
	move.l	Interp_point_list,%a0
	addq.l	#4,%a2
morph_check_points:
	move.l	%d3,%d0
	add.l	%d0,%d0
	add.l	%d3,%d1		|points must fit in the list
	add.l	%d3,%d0		|d0=npoint * 3
	lea	(%a2,%d0.l*4),%a2	|point past points
	cmp.l	#MAX_INTERP_POINTS,%d1
	bhi.s	1f
	move.l	morph_points,%a1	|get alternate points
	bsr	rotate_points
1:	next

|define a list of points, with starting point num specified
morph_defp_start:
	get_point 4(%a2),Interp_point_list,%d0,%a0	|starting point num
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num points
	moveq	#0,%d1
	move.w	4(%a2),%d1	|starting point num
	addq.l	#8,%a2
	bra.s	morph_check_points

|draw a flat-shaded polygon
morph_flatpoly:
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num verts

|set color
	moveq	#0,%d0
	move.w	28(%a2),%d0	|get color
	jsr	gr_setcolor	|set it

|check and draw
	lea	30(%a2),%a4	|point number list
	bsr	morph_first_points

	move.l	%d3,%d4
	subq.l	#2,%d4		|tri count
	ble.s	flat_done_draw

flat_tri_loop:
	get_point (%a4)+,Interp_point_list,%d0,morph_pointlist+8
	clr.l	-(%sp)
	sub.l	%a1,%a1		|no normal, must compute
	moveq	#3,%d0		|always draw triangle
	lea	morph_pointlist,%a0
	jsr	g3_check_and_draw_poly
	addq.l	#4,%sp

	move.l	morph_pointlist+8,morph_pointlist+4

	subq.l	#1,%d4
	bne.s	flat_tri_loop

flat_done_draw:
	moveq	#-2,%d0
	and.l	%d3,%d0
	lea	32(%a2,%d0.l*2),%a2	|adjust for pad
	next

|puts the first two of the point numbers at a4 into morph_pointlist
|changes d0 a4
morph_first_points:
	get_point (%a4)+,Interp_point_list,%d0,morph_pointlist
	get_point (%a4)+,Interp_point_list,%d0,morph_pointlist+4
	rts

|draw a texture map
morph_tmappoly:
	moveq	#0,%d3
	move.w	2(%a2),%d3	|num verts
	moveq	#-2,%d0
	and.l	%d3,%d0
	lea	32(%a2,%d0.l*2),%a5	|get uvl list

|calculate light from surface normal
	bsr	surface_light
	tst.l	%d0
	bge.s	not_zero
	moveq	#0,%d0
not_zero:

|now d0=plane light value

	lea	morph_uvls,%a6
	move.l	%d0,8(%a6)
	move.l	%d0,20(%a6)
	move.l	%d0,32(%a6)

	lea	30(%a2),%a4	|point number list
	bsr	morph_first_points

	move.l	%d3,%d4
	subq.l	#2,%d4		|tri count
	ble.s	tmap_done_draw	|something is bad, abort

	move.l	%a5,%a0
	move.l	(%a0)+,(%a6)
	move.l	(%a0),4(%a6)

	move.l	12(%a5),12(%a6)
	move.l	16(%a5),16(%a6)

	lea	2*12(%a5),%a0

|get bitmap
	moveq	#0,%d0
	move.w	28(%a2),%d0	|get bitmap number
	move.l	bitmap_ptr,%a1
	move.l	(%a1,%d0.l*4),%d5

tmap_tri_loop:
	get_point (%a4)+,Interp_point_list,%d0,morph_pointlist+8
	move.l	(%a0)+,24(%a6)
	move.l	(%a0)+,28(%a6)
	addq.l	#4,%a0
	move.l	%a0,-(%sp)

	clr.l	-(%sp)
	clr.l	-(%sp)		|no normal, must compute
	move.l	%d5,-(%sp)
	moveq	#3,%d0		|always draw triangle
	lea	morph_pointlist,%a0
	move.l	%a6,%a1
	jsr	g3_check_and_draw_tmap
	lea	12(%sp),%sp
	move.l	(%sp)+,%a0

	move.l	morph_pointlist+8,morph_pointlist+4
	move.l	24(%a6),12(%a6)
	move.l	28(%a6),16(%a6)

	subq.l	#1,%d4
	bne.s	tmap_tri_loop

tmap_done_draw:
	bra	tmap_not_facing		|jump to next opcode


|interpreter to draw polygon model
|takes a0=ptr to object, a1=ptr to array of bitmap pointers,
|4(sp)=ptr to anim angles, d0=light value, 8(sp)=alternate points

g3_draw_morphing_model:
	movem.l	%d3-%d7/%a2-%a6,-(%sp)

	move.l	%a1,bitmap_ptr	|save ptr to bitmap array
	move.l	44(%sp),anim_angles
	move.l	48(%sp),morph_points
	move.l	%d0,model_light

	move.l	%a0,%a2		|a2 = interp ptr
	lea	morph_opcode_table,%a3

	call_next

	moveq	#1,%d0
	movem.l	(%sp)+,%d3-%d7/%a2-%a6
	rts

| Code for handling instanced 3d objects
| Translated from 3d/instance.asm.

#include "3d_m68k.inc"

	.equ	MAX_INSTANCE_DEPTH,5

	.equ	inst_context_size,sizeof_vms_matrix+sizeof_vms_vector

	.bss
	.balign	4

instance_stack:	.skip	MAX_INSTANCE_DEPTH*inst_context_size

instance_depth:	.skip	4

tempv:	.skip	sizeof_vms_vector
tempm:	.skip	sizeof_vms_matrix
tempm2:	.skip	sizeof_vms_matrix

instmat: .skip	sizeof_vms_matrix


	.text

	.globl	g3_start_instance_angles,g3_start_instance_matrix,g3_done_instance

|start instancing, using angles (called vm_angles_2_matrix)
|takes a0=position, a1=angvec.
|if angles==NULL, don't modify matrix.  This will be like doing an offset
g3_start_instance_angles:
	move.l	%a1,%d0
	beq.s	g3_start_instance_matrix	|no new matrix

	move.l	%a0,-(%sp)
	lea	instmat,%a0
	jsr	vm_angles_2_matrix
	move.l	(%sp)+,%a0
	lea	instmat,%a1

|	fall	g3_start_instance_matrix

|start instancing, using a matrix
|takes a0=position, a1=matrix.
|if matrix==NULL, don't modify matrix.  This will be like doing an offset
g3_start_instance_matrix:
	move.l	instance_depth,%d0
	addq.l	#1,instance_depth
	moveq	#MAX_INSTANCE_DEPTH,%d1
	cmp.l	%d1,%d0		|no room to save the context?
	bcc	inst_too_deep	|then keep the current one

	movem.l	%a2-%a4,-(%sp)

	move.l	%a1,%a2		|save matrix

|save current context
	mulu.w	#inst_context_size,%d0
	lea	instance_stack,%a4
	add.l	%d0,%a4

	lea	View_position,%a3
	move.l	(%a3)+,(%a4)+
	move.l	(%a3)+,(%a4)+
	move.l	(%a3),(%a4)+
	lea	View_matrix,%a3
	moveq	#9,%d0
1:	move.l	(%a3)+,(%a4)+
	subq.l	#1,%d0
	bne.s	1b

|step 1: subtract object position from view position
	lea	View_position,%a3
	move.l	(%a0)+,%d0
	sub.l	%d0,(%a3)
	move.l	(%a0)+,%d0
	sub.l	%d0,v_y(%a3)
	move.l	(%a0),%d0
	sub.l	%d0,v_z(%a3)

|step 2: rotate view vector through object matrix

	move.l	%a2,-(%sp)	|null matrix?
	beq.s	no_inst_matrix
	lea	tempv,%a0
	move.l	%a3,%a1
	jsr	vm_vec_rotate
	lea	tempv,%a0
	vm_copy	%a3,%a0,%d0

|step 3: rotate object matrix through view_matrix (vm = ob * vm)

	lea	tempm2,%a0
	move.l	%a2,%a1		|object matrix
	jsr	vm_copy_transpose_matrix
	lea	View_matrix,%a3
	lea	tempm,%a0
	lea	tempm2,%a1
	move.l	%a3,(%sp)
	jsr	vm_matrix_x_matrix
	lea	tempm,%a0
	moveq	#9,%d0
2:	move.l	(%a0)+,(%a3)+
	subq.l	#1,%d0
	bne.s	2b

no_inst_matrix:
	addq.l	#4,%sp

|now we are done!
	movem.l	(%sp)+,%a2-%a4
inst_too_deep:
	rts

|we are done instancing
g3_done_instance:
	subq.l	#1,instance_depth
	move.l	instance_depth,%d0
	moveq	#MAX_INSTANCE_DEPTH,%d1
	cmp.l	%d1,%d0		|context was not saved?
	bcc.s	done_too_deep
	mulu.w	#inst_context_size,%d0
	lea	instance_stack,%a0
	add.l	%d0,%a0
	lea	View_position,%a1
	move.l	(%a0)+,(%a1)+
	move.l	(%a0)+,(%a1)+
	move.l	(%a0)+,(%a1)
	lea	View_matrix,%a1
	moveq	#9,%d0
1:	move.l	(%a0)+,(%a1)+
	subq.l	#1,%d0
	bne.s	1b
done_too_deep:
	rts

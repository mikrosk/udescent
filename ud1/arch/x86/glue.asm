; Calls between gcc code (cdecl) and the assembly modules (Watcom registers).
;
; C calls a function by the name in the C headers and lands here; the assembly routine
; itself is named with a trailing underscore (arch/x86/asmnames renames the "*" ones).
; The assembly calls C through the Watcom names (draw_tmap_, gr_line_, ...) defined here.

	.386
	.model	flat
	option	casemap:none

; cdecl function NAME: loads its stack arguments into REGS (in C order), calls NAME_ and
; runs RESULT, one instruction that leaves the C return value in eax.
; ebx, esi, edi and ebp are kept for gcc whatever the routine changes.
c2asm	macro	name:req, result, regs:vararg
	local	off
	externdef name&_:near
	public	name
name	proc
	push	ebp
	push	ebx
	push	esi
	push	edi
off	= 20
	for	r, <regs>
	ifnb	<r>
	mov	r, [esp+off]
off	= off + 4
	endif
	endm
	call	name&_
	result
	cld
	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret
name	endp
	endm

; Same for the texture mapper scanline routines (no arguments), which load es and fs
; with the selectors of the texture and the fade table.
tmap2asm	macro	name:req
	externdef name&_:near
	public	name
name	proc
	push	ebp
	push	ebx
	push	esi
	push	edi
	push	es
	push	fs
	call	name&_
	pop	fs
	pop	es
	cld
	pop	edi
	pop	esi
	pop	ebx
	pop	ebp
	ret
name	endp
	endm

; Watcom-register entry NAME for the cdecl function TARGET, passing REGS (in C order) on a
; 16-byte aligned stack. Every register is kept except eax when RESULT is eax.
asm2c	macro	name:req, target:req, result:req, regs:vararg
	local	n, off
	public	name
name	proc
	ifidni	<result>, <void>
	push	eax
	endif
	push	ebx
	push	ecx
	push	edx
	push	esi
	push	edi
	push	ebp
	mov	ebp, esp
	and	esp, -16
n	= 0
	for	r, <regs>
	ifnb	<r>
n	= n + 1
	endif
	endm
	if	n
	sub	esp, (n * 4 + 15) and not 15
	endif
off	= 0
	for	r, <regs>
	ifnb	<r>
	mov	[esp+off], r
off	= off + 4
	endif
	endm
	cld
	call	target
	mov	esp, ebp
	pop	ebp
	pop	edi
	pop	esi
	pop	edx
	pop	ecx
	pop	ebx
	ifidni	<result>, <void>
	pop	eax
	endif
	ret
name	endp
	endm

	.data

; C functions given to g3_set_special_render
special_tmap	dd	0
special_flat	dd	0
special_line	dd	0

	.code

;	C name				result			registers, from the #pragma aux lines

; 3d.h
c2asm	g3_init
c2asm	g3_start_frame
c2asm	g3_end_frame
c2asm	g3_set_view_matrix,		,			edi, esi, eax
c2asm	g3_rotate_point,		<movzx eax,bl>,		edi, esi
c2asm	g3_project_point,		,			esi
c2asm	g3_calc_point_depth,		,			esi
c2asm	g3_draw_line,			<movzx eax,al>,		esi, edi
c2asm	g3_draw_tmap,			<movzx eax,al>,		ecx, esi, ebx, edx
c2asm	g3_check_and_draw_tmap,		<movzx eax,al>,		ecx, esi, ebx, edx, edi, eax
c2asm	g3_check_normal_facing,		<movzx eax,al>,		esi, edi
c2asm	g3_start_instance_matrix,	,			esi, edi
c2asm	g3_done_instance
c2asm	g3_draw_rod_tmap,		,			ebx, esi, eax, edi, edx, ecx
c2asm	g3_draw_bitmap,			,			esi, ebx, ecx, eax
c2asm	g3_draw_sphere,			,			esi, ecx
c2asm	g3_code_point,			<movzx eax,bl>,		eax
c2asm	g3_rotate_delta_vec,		<mov eax,edi>,		edi, esi
c2asm	g3_add_delta_vec,		<movzx eax,bl>,		eax, esi, edi
c2asm	g3_set_interp_points,		,			eax
c2asm	g3_draw_polygon_model,		<movzx eax,al>,		esi, edi, eax, edx, ebx
c2asm	g3_init_polygon_model,		,			esi
c2asm	g3_draw_morphing_model,		<movzx eax,al>,		esi, edi, eax, edx, ebx

; The drawers are C functions; the assembly calls them through the entries below.
	externdef g3_set_special_render_:near
	public	g3_set_special_render
g3_set_special_render proc
	push	ebx
	mov	eax, [esp+8]
	mov	edx, [esp+12]
	mov	ebx, [esp+16]
	mov	special_tmap, eax
	mov	special_flat, edx
	mov	special_line, ebx
	test	eax, eax
	jz	@F
	mov	eax, offset special_tmap_
@@:	test	edx, edx
	jz	@F
	mov	edx, offset special_flat_
@@:	test	ebx, ebx
	jz	@F
	mov	ebx, offset special_line_
@@:	call	g3_set_special_render_
	pop	ebx
	ret
g3_set_special_render endp

asm2c	special_tmap_,	<dword ptr special_tmap>,	void,	eax, edx, ebx
asm2c	special_flat_,	<dword ptr special_flat>,	void,	eax, edx
asm2c	special_line_,	<dword ptr special_line>,	eax,	eax, edx, ebx, ecx

; vecmat.h
c2asm	vm_vec_add,			,			eax, esi, edi
c2asm	vm_vec_sub,			,			eax, esi, edi
c2asm	vm_vec_add2,			<mov eax,edi>,		edi, esi
c2asm	vm_vec_sub2,			<mov eax,edi>,		edi, esi
c2asm	vm_vec_avg,			,			eax, esi, edi
c2asm	vm_vec_scale,			<mov eax,ebx>,		ebx, ecx
c2asm	vm_vec_copy_scale,		<mov eax,edi>,		edi, ebx, ecx
c2asm	vm_vec_scale2,			<mov eax,edi>,		edi, ebx, ecx
c2asm	vm_vec_mag,			,			esi
c2asm	vm_vec_dist,			,			esi, edi
c2asm	vm_vec_mag_quick,		,			esi
c2asm	vm_vec_dist_quick,		,			esi, edi
c2asm	vm_vec_normalize,		<mov eax,ecx>,		esi
c2asm	vm_vec_normalize_quick,		<mov eax,ecx>,		esi
c2asm	vm_vec_copy_normalize,		<mov eax,ecx>,		edi, esi
	public	vm_vec_dot
vm_vec_dot:
c2asm	vm_vec_dotprod,			,			esi, edi
	public	vm_vec_cross
vm_vec_cross:
c2asm	vm_vec_crossprod,		,			eax, esi, edi
c2asm	vm_vec_normal,			,			ebx, eax, esi, edi
c2asm	vm_angles_2_matrix,		<mov eax,edi>,		edi, esi
c2asm	vm_vector_2_matrix,		<mov eax,edi>,		edi, esi, eax, ebx
c2asm	vm_vec_rotate,			,			eax, esi, edi
c2asm	vm_transpose_matrix,		<mov eax,edi>,		edi
c2asm	vm_copy_transpose_matrix,	<mov eax,edi>,		edi, esi
c2asm	vm_matrix_x_matrix,		,			eax, esi, edi
c2asm	vm_vec_delta_ang,		<movsx eax,ax>,		esi, edi, eax
c2asm	vm_vec_delta_ang_norm,		<movsx eax,ax>,		esi, edi, eax
c2asm	vm_dist_to_plane,		,			esi, ebx, edi
c2asm	vm_extract_angles_matrix,	<mov eax,edi>,		edi, esi
c2asm	vm_vec_scale_add,		<mov eax,edi>,		edi, ebx, esi, ecx
c2asm	vm_vec_scale_add2,		<mov eax,edi>,		edi, esi, ecx
c2asm	vm_vec_normalized_dir,		<mov eax,ecx>,		edi, esi, ebx
c2asm	vm_vec_normalized_dir_quick,	<mov eax,ecx>,		edi, esi, ebx
c2asm	vm_extract_angles_vector,	<mov eax,edi>,		edi, esi

; fix.h
c2asm	fix_fastsincos,			,			eax, esi, edi
c2asm	fix_sincos,			,			eax, esi, edi
c2asm	fix_sqrt,			,			eax

; 2d (Watcom default registers)
c2asm	gr_linear_stosd,		,			eax, edx, ebx
c2asm	gr_linear_line,			,			eax, edx, ebx, ecx
c2asm	gr_merge_textures,		,			eax, edx, ebx
c2asm	gr_merge_textures_1,		,			eax, edx, ebx
c2asm	gr_merge_textures_2,		,			eax, edx, ebx
c2asm	gr_merge_textures_3,		,			eax, edx, ebx
c2asm	rls_do_cc_setup_asm
c2asm	scale_do_cc_scanline

; texmap
tmap2asm	asm_tmap_scanline_per
tmap2asm	asm_tmap_scanline_lin
tmap2asm	asm_tmap_scanline_lin_lighted
tmap2asm	asm_tmap_scanline_flat
tmap2asm	asm_tmap_scanline_shaded

	externdef draw_tmap:near, gr_upoly_tmap:near, gr_line:near, scale_bitmap:near, gr_disk:near
	externdef gr_setcolor:near, gr_find_closest_color_15bpp:near, init_interface_vars_to_assembler:near
	externdef div0_init:near, atexit:near

;	Watcom name			C function		result	registers
asm2c	draw_tmap_,			draw_tmap,		void,	eax, edx, ebx
asm2c	gr_upoly_tmap_,			gr_upoly_tmap,		void,	eax, edx
asm2c	gr_line_,			gr_line,		eax,	eax, edx, ebx, ecx
asm2c	scale_bitmap_,			scale_bitmap,		void,	eax, edx
asm2c	gr_disk_,			gr_disk,		eax,	eax, edx, ebx
asm2c	gr_setcolor_,			gr_setcolor,		void,	eax
asm2c	gr_find_closest_color_15bpp_,	gr_find_closest_color_15bpp, eax, eax
asm2c	init_interface_vars_to_assembler_, init_interface_vars_to_assembler, void
asm2c	div0_init_,			div0_init,		eax,	eax
asm2c	atexit_,			atexit,			eax,	eax

	end

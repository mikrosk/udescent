; The instructions of the #pragma aux lines in the C files and headers, as cdecl functions.

	.386
	.model	flat
	option	casemap:none

; Loads the arguments of NAME into REGS (in C order)
inl	macro	name:req, regs:vararg
	local	off
	public	name
name:
	push	ebx
	push	esi
	push	edi
off	= 16
	for	r, <regs>
	mov	r, [esp+off]
off	= off + 4
	endm
	endm

inlret	macro	value
	ifnb	<value>
	mov	eax, value
	endif
	cld
	pop	edi
	pop	esi
	pop	ebx
	ret
	endm

	externdef gr_fade_table:byte

	.code
; 2d/bitblt.c

; void gr_linear_movsd(ubyte * src, ubyte * dest, int num_pixels )
	inl	gr_linear_movsd, esi, edi, ecx
	cld
	mov	ebx, ecx
	cmp	ecx, 4
	jb	@gr_linear_movsd_rest	; too short to align
	mov	eax, edi
	and	eax, 011b
	jz	@gr_linear_movsd_d_aligned
	mov	ecx, 4
	sub	ecx, eax
	sub	ebx, ecx
	rep	movsb
@gr_linear_movsd_d_aligned:
	mov	ecx, ebx
	shr	ecx, 2
	rep	movsd
@gr_linear_movsd_rest:
	mov	ecx, ebx
	and	ecx, 11b
	rep	movsb
	inlret

; void gr_linear_rep_movsdm(ubyte * src, ubyte * dest, int num_pixels )
	inl	gr_linear_rep_movsdm, esi, edi, ecx
@gr_linear_rep_movsdm_nextpixel:
	mov	al, [esi]
	inc	esi
	cmp	al, 255
	je	@gr_linear_rep_movsdm_skip_it
	mov	[edi], al
@gr_linear_rep_movsdm_skip_it:
	inc	edi
	dec	ecx
	jne	@gr_linear_rep_movsdm_nextpixel
	inlret

; void gr_linear_rep_movsdm_faded(ubyte * src, ubyte * dest, int num_pixels, ubyte fade_value )
	inl	gr_linear_rep_movsdm_faded, esi, edi, ecx, ebx
	xor	eax, eax
	mov	ah, bl
@gr_linear_rep_movsdm_faded_nextpixel:
	mov	al, [esi]
	inc	esi
	cmp	al, 255
	je	@gr_linear_rep_movsdm_faded_skip_it
	mov	al, gr_fade_table[eax]
	mov	[edi], al
@gr_linear_rep_movsdm_faded_skip_it:
	inc	edi
	dec	ecx
	jne	@gr_linear_rep_movsdm_faded_nextpixel
	inlret

; void gr_linear_rep_movsd_2x(ubyte * src, ubyte * dest, int num_dest_pixels )
	inl	gr_linear_rep_movsd_2x, esi, edi, ecx
	shr	ecx, 1
	jnc	@gr_linear_rep_movsd_2x_nextpixel
	mov	al, [esi]
	mov	[edi], al
	inc	esi
	inc	edi
	cmp	ecx, 0
	je	@gr_linear_rep_movsd_2x_done
@gr_linear_rep_movsd_2x_nextpixel:
	mov	al, [esi]
	mov	ah, al
	mov	[edi], ax
	inc	esi
	inc	edi
	inc	edi
	dec	ecx
	jne	@gr_linear_rep_movsd_2x_nextpixel
@gr_linear_rep_movsd_2x_done:
	inlret

; void modex_copy_column_m(ubyte * src, ubyte * dest, int num_pixels, int src_rowsize, int dest_rowsize )
	inl	modex_copy_column_m, esi, edi, ecx, ebx, edx
@modex_copy_column_m_nextpixel:
	mov	al, [esi]
	add	esi, ebx
	cmp	al, 255
	je	@modex_copy_column_m_skip_itx
	mov	[edi], al
@modex_copy_column_m_skip_itx:
	add	edi, edx
	dec	ecx
	jne	@modex_copy_column_m_nextpixel
	inlret

; void modex_copy_scanline( ubyte * src, ubyte * dest, int npixels )
	inl	modex_copy_scanline, esi, edi, ecx
	mov	ebx, ecx
	and	ebx, 11b
	shr	ecx, 2
	cmp	ecx, 0
	je	@modex_copy_scanline_no2group
@modex_copy_scanline_next4pixels:
	mov	al, [esi+8]
	mov	ah, [esi+12]
	shl	eax, 16
	mov	al, [esi]
	mov	ah, [esi+4]
	mov	[edi], eax
	add	esi, 16
	add	edi, 4
	dec	ecx
	jne	@modex_copy_scanline_next4pixels
@modex_copy_scanline_no2group:
	cmp	ebx, 0
	je	@modex_copy_scanline_done2
@modex_copy_scanline_finishend:
	mov	al, [esi]
	add	esi, 4
	mov	[edi], al
	inc	edi
	dec	ebx
	jne	@modex_copy_scanline_finishend
@modex_copy_scanline_done2:
	inlret

; void modex_copy_scanline_2x( ubyte * src, ubyte * dest, int npixels )
	inl	modex_copy_scanline_2x, esi, edi, ecx
	mov	ebx, ecx
	and	ebx, 11b
	shr	ecx, 2
	cmp	ecx, 0
	je	@modex_copy_scanline_2x_no2group
@modex_copy_scanline_2x_next4pixels:
	mov	al, [esi+4]
	mov	ah, [esi+6]
	shl	eax, 16
	mov	al, [esi]
	mov	ah, [esi+2]
	mov	[edi], eax
	add	esi, 8
	add	edi, 4
	dec	ecx
	jne	@modex_copy_scanline_2x_next4pixels
@modex_copy_scanline_2x_no2group:
	cmp	ebx, 0
	je	@modex_copy_scanline_2x_done2
@modex_copy_scanline_2x_finishend:
	mov	al, [esi]
	add	esi, 2
	mov	[edi], al
	inc	edi
	dec	ebx
	jne	@modex_copy_scanline_2x_finishend
@modex_copy_scanline_2x_done2:
	inlret

; 2d/bitmap.c

; void decode_data_asm(ubyte *data, int num_pixels, ubyte * colormap, int * count )
	inl	decode_data_asm, esi, ecx, edi, ebx
@decode_data_asm_again_ddn:
	xor	eax, eax
	mov	al, [esi]
	inc	dword ptr [ebx+eax*4]
	mov	al, [edi+eax]
	mov	[esi], al
	inc	esi
	dec	ecx
	jne	@decode_data_asm_again_ddn
	inlret

; 2d/ibitblt.c

; void gr_ibitblt_do_asm(char *start_si, char *start_di, ubyte * code)
	inl	gr_ibitblt_do_asm, esi, edi, eax
	pushaw
	cld
	call	eax
	popaw
	inlret

; 2d/rle.c

; int gr_rle_decode_asm( ubyte * src, ubyte * dest )
	inl	gr_rle_decode_asm, esi, edi
	cld
	xor	ecx, ecx
	cld
	jmp	@gr_rle_decode_asm_NextByte
@gr_rle_decode_asm_Unique:
	mov	[edi], al
	inc	edi
@gr_rle_decode_asm_NextByte:
	mov	al, [esi]
	inc	esi
	mov	ah, al
	and	ah, 0E0h
	cmp	ah, 0E0h
	jne	@gr_rle_decode_asm_Unique
	mov	cl, al
	and	cl, 31
	je	@gr_rle_decode_asm_done
	mov	al, [esi]
	inc	esi
	mov	ah, al
	shr	ecx, 1
	rep	stosw
	jnc	@gr_rle_decode_asm_NextByte
	mov	[edi], al
	inc	edi
	jmp	@gr_rle_decode_asm_NextByte
@gr_rle_decode_asm_done:
	inlret	edi

; void rle_stosb(char *dest, int len, int color)
	inl	rle_stosb, edi, ecx, eax
	cld
	rep	stosb
	inlret

; 2d/scale.c

; void scale_row_asm_transparent( ubyte * sbits, ubyte * dbits, int width, fix u, fix du )
	inl	scale_row_asm_transparent, esi, edi, ecx, ebx, edx
@scale_row_asm_transparent_newpixel:
	mov	eax, ebx
	shr	eax, 16
	mov	al, [esi+eax]
	cmp	al, 255
	je	@scale_row_asm_transparent_skip_it
	mov	[edi], al
@scale_row_asm_transparent_skip_it:
	add	ebx, edx
	inc	edi
	dec	ecx
	jne	@scale_row_asm_transparent_newpixel
	inlret

; void rep_stosb(char *ScreenPtr, int RunLength, int Color)
	inl	rep_stosb, edi, ecx, eax
	rep	stosb
	inlret

; 2d/scanline.c

; void gr_linear_darken( ubyte * dest, int darkening_level, int count, ubyte * fade_table )
	inl	gr_linear_darken, edi, eax, ecx, edx
	xor	ebx, ebx
	mov	bh, al
@gr_linear_darken_gld_loop:
	mov	bl, [edi]
	mov	al, [ebx+edx]
	mov	[edi], al
	inc	edi
	dec	ecx
	jnz	@gr_linear_darken_gld_loop
	inlret

; main/fvi.c

; int oflow_check(fix a,fix b)
	inl	oflow_check, eax, ebx
	cdq
	xor	eax, edx
	sub	eax, edx
	xchg	eax, ebx
	cdq
	xor	eax, edx
	sub	eax, edx
	imul	ebx
	sar	edx, 15
	or	dx, dx
	setnz	al
	movzx	eax, al
	inlret

; fix/fix.h

; fix fixmul(fix a,fix b)
	inl	fixmul, eax, edx
	imul	edx
	shrd	eax, edx, 16
	inlret

; fix fixdiv(fix a,fix b)
	inl	fixdiv, eax, ebx
	mov	edx, eax
	sar	edx, 16
	shl	eax, 16
	idiv	ebx
	inlret

; fix fixmuldiv(fix a,fix b,fix c)
	inl	fixmuldiv, eax, edx, ebx
	imul	edx
	idiv	ebx
	inlret

; vecmat/vecmat.h

; vms_vector *vm_vec_make(vms_vector *v,fix x,fix y,fix z)
	inl	vm_vec_make, eax, edx, ebx, ecx
	mov	0[eax], edx
	mov	4[eax], ebx
	mov	8[eax], ecx
	inlret

	end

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
	test	ecx, ecx
	jle	@gr_linear_rep_movsdm_done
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
@gr_linear_rep_movsdm_done:
	inlret

; void gr_linear_rep_movsdm_faded(ubyte * src, ubyte * dest, int num_pixels, ubyte fade_value )
	inl	gr_linear_rep_movsdm_faded, esi, edi, ecx, ebx
	test	ecx, ecx
	jle	@gr_linear_rep_movsdm_faded_done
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
@gr_linear_rep_movsdm_faded_done:
	inlret

; 2d/bitmap.c

; void decode_data_asm(ubyte *data, int num_pixels, ubyte * colormap, int * count )
	inl	decode_data_asm, esi, ecx, edi, ebx
	test	ecx, ecx
	jle	@decode_data_asm_done
@decode_data_asm_again_ddn:
	xor	eax, eax
	mov	al, [esi]
	inc	dword ptr [ebx+eax*4]
	mov	al, [edi+eax]
	mov	[esi], al
	inc	esi
	dec	ecx
	jne	@decode_data_asm_again_ddn
@decode_data_asm_done:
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

; int gr_rle_decode_asm( ubyte * src, ubyte * dest, ubyte * dest_end )
	inl	gr_rle_decode_asm, esi, edi, edx
	cld
	xor	ecx, ecx
	cld
	jmp	@gr_rle_decode_asm_NextByte
@gr_rle_decode_asm_Unique:
	mov	[edi], al
	inc	edi
@gr_rle_decode_asm_NextByte:
	cmp	edi, edx		; destination full?
	jae	@gr_rle_decode_asm_done
	mov	al, [esi]
	inc	esi
	mov	ah, al
	and	ah, 0E0h
	cmp	ah, 0E0h
	jne	@gr_rle_decode_asm_Unique
	mov	cl, al
	and	cl, 31
	je	@gr_rle_decode_asm_done
	mov	ebx, edx		; no longer than the space left
	sub	ebx, edi
	cmp	ecx, ebx
	jbe	@gr_rle_decode_asm_fits
	mov	ecx, ebx
@gr_rle_decode_asm_fits:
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
	test	ecx, ecx
	jle	@gr_linear_darken_gld_done
	xor	ebx, ebx
	mov	bh, al
@gr_linear_darken_gld_loop:
	mov	bl, [edi]
	mov	al, [ebx+edx]
	mov	[edi], al
	inc	edi
	dec	ecx
	jnz	@gr_linear_darken_gld_loop
@gr_linear_darken_gld_done:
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

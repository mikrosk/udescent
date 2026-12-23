| Global variables for 3d system
| Translated from 3d/globvars.asm.

#include "3d_m68k.inc"

	.bss
	.balign	4

	.globl	View_position,View_zoom,Unscaled_matrix,View_matrix,Window_scale,Matrix_scale
	.globl	Canvas_width,Canvas_height,Canv_w2,Canv_h2,Vbuf0,Vbuf1,Vertex_list

View_position:	.skip	sizeof_vms_vector
View_zoom:	.skip	4

Unscaled_matrix: .skip	sizeof_vms_matrix	|before scaling
View_matrix:	.skip	sizeof_vms_matrix

Window_scale:	.skip	sizeof_vms_vector	|scaling for window aspect
Matrix_scale:	.skip	sizeof_vms_vector	|how the matrix is scaled
			|window_scale * zoom
Canvas_width:	.skip	4	|the actual width
Canvas_height:	.skip	4	|the actual height

Canv_w2:	.skip	4	|fixed-point width/2
Canv_h2:	.skip	4	|fixed-point height/2

|vertex buffers for polygon drawing and clipping
Vbuf0:	.skip	MAX_POINTS_IN_POLY*4
Vbuf1:	.skip	MAX_POINTS_IN_POLY*4

|list of 2d coords
Vertex_list:	.skip	MAX_POINTS_IN_POLY*2*4

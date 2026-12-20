/*
THE COMPUTER CODE CONTAINED HEREIN IS THE SOLE PROPERTY OF PARALLAX
SOFTWARE CORPORATION ("PARALLAX").  PARALLAX, IN DISTRIBUTING THE CODE TO
END-USERS, AND SUBJECT TO ALL OF THE TERMS AND CONDITIONS HEREIN, GRANTS A
ROYALTY-FREE, PERPETUAL LICENSE TO SUCH END-USERS FOR USE BY SUCH END-USERS
IN USING, DISPLAYING,  AND CREATING DERIVATIVE WORKS THEREOF, SO LONG AS
SUCH USE, DISPLAY OR CREATION IS FOR NON-COMMERCIAL, ROYALTY OR REVENUE
FREE PURPOSES.  IN NO EVENT SHALL THE END-USER USE THE COMPUTER CODE
CONTAINED HEREIN FOR REVENUE-BEARING PURPOSES.  THE END-USER UNDERSTANDS
AND AGREES TO THE TERMS HEREIN AND ACCEPTS THE SAME BY USE OF THIS FILE.  
COPYRIGHT 1993-1998 PARALLAX SOFTWARE CORPORATION.  ALL RIGHTS RESERVED.
*/
/*
 * $Source: f:/miner/source/2d/rcs/ibitblt.c $
 * $Revision: 1.6 $
 * $Author: john $
 * $Date: 1994/11/28 17:07:29 $
 * 
 * Rountines to copy a bitmap on top of another bitmap, but
 * only copying to pixels that are transparent.
 * 
 * $Log: ibitblt.c $
 * Revision 1.6  1994/11/28  17:07:29  john
 * Took out some unused functions in linear.asm, moved
 * gr_linear_movsd from linear.asm to bitblt.c, made sure that
 * the code in ibiblt.c sets the direction flags before rep movsing.
 * 
 * Revision 1.5  1994/11/18  22:50:22  john
 * Changed shorts to ints in parameters.
 * 
 * Revision 1.4  1994/11/09  16:35:16  john
 * First version with working RLE bitmaps.
 * 
 * Revision 1.3  1994/10/03  17:18:05  john
 * Fixed bug with edi not getting intialized to zero
 * in create_mask.
 * 
 * Revision 1.2  1994/05/31  11:10:55  john
 * *** empty log message ***
 * 
 * Revision 1.1  1994/05/30  16:08:27  john
 * Initial revision
 * 
 * 
 */


#pragma off (unreferenced)
static char rcsid[] = "$Id: ibitblt.c 1.6 1994/11/28 17:07:29 john Exp $";
#pragma on (unreferenced)

#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#include "types.h"
#include "gr.h"
#include "mem.h"
#include "error.h"
#include "ibitblt.h"

ibitblt_mask *gr_ibitblt_create_mask( grs_bitmap * mask_bmp, int sx, int sy, int sw, int sh )
{
	ibitblt_mask *mask;
	ubyte *row, *pix;
	int x, y, start, nruns = 0, npixels = 0;

	Assert( (!(mask_bmp->bm_flags&BM_FLAG_RLE)) );

	for ( y=sy; y<sy+sh; y++ )	{
		row = mask_bmp->bm_data + y*mask_bmp->bm_rowsize;
		for ( x=sx; x<sx+sw; x++ )
			if ( row[x]!=255 )	{
				npixels++;
				if ( x==sx || row[x-1]==255 )
					nruns++;
			}
	}

	mask = malloc( sizeof(*mask) );
	if ( mask == NULL )
		return NULL;
	mask->runs = malloc( (nruns ? nruns : 1) * sizeof(*mask->runs) );
	mask->pixels = malloc( npixels ? npixels : 1 );
	if ( mask->runs == NULL || mask->pixels == NULL )	{
		gr_ibitblt_free_mask( mask );
		return NULL;
	}
	mask->x = sx;
	mask->y = sy;
	mask->w = sw;
	mask->h = sh;
	mask->nruns = nruns;

	nruns = 0;
	pix = mask->pixels;
	for ( y=sy; y<sy+sh; y++ )	{
		row = mask_bmp->bm_data + y*mask_bmp->bm_rowsize;
		for ( x=sx; x<sx+sw; )	{
			if ( row[x]==255 )	{
				x++;
				continue;
			}
			start = x;
			while ( x<sx+sw && row[x]!=255 )
				*pix++ = row[x++];
			mask->runs[nruns].y = y;
			mask->runs[nruns].x = start;
			mask->runs[nruns].w = x - start;
			nruns++;
		}
	}
	return mask;
}

void gr_ibitblt_free_mask( ibitblt_mask * mask )
{
	if ( mask == NULL )
		return;
	free( mask->runs );
	free( mask->pixels );
	free( mask );
}

void gr_ibitblt( ibitblt_mask * mask, grs_bitmap * dest_bmp )
{
	ibitblt_run *run = mask->runs;
	ubyte *pix = mask->pixels;
	int i;

	for ( i=0; i<mask->nruns; i++, run++ )	{
		memcpy( dest_bmp->bm_data + run->y*dest_bmp->bm_rowsize + run->x, pix, run->w );
		pix += run->w;
	}
}

void gr_ibitblt_keep( ibitblt_mask * mask, grs_bitmap * src_bmp, int left, int top, int right, int bot )
{
	ibitblt_run *run = mask->runs;
	ubyte *pix = mask->pixels;
	int i, x1, x2;

	for ( i=0; i<mask->nruns; pix += run->w, i++, run++ )	{
		if ( run->y < top || run->y > bot )
			continue;
		x1 = max( run->x, left );
		x2 = min( run->x + run->w - 1, right );
		if ( x1 <= x2 )
			memcpy( pix + x1 - run->x, src_bmp->bm_data + run->y*src_bmp->bm_rowsize + x1, x2 - x1 + 1 );
	}
}

void	gr_ibitblt_find_hole_size( grs_bitmap * mask_bmp, int *minx, int *miny, int *maxx, int *maxy )
{
	ubyte c;
	int x, y, count=0;

	Assert( (!(mask_bmp->bm_flags&BM_FLAG_RLE)) );

	*minx = mask_bmp->bm_w-1;
 	*maxx = 0;
	*miny = mask_bmp->bm_h-1;
	*maxy = 0;

	for ( y=0; y<mask_bmp->bm_h; y++ )
		for ( x=0; x<mask_bmp->bm_w; x++ )	{
			c = mask_bmp->bm_data[mask_bmp->bm_rowsize*y+x];
			if (c == 255 )	{
				if ( x < *minx ) *minx = x;
				if ( y < *miny ) *miny = y;
				if ( x > *maxx ) *maxx = x;
				if ( y > *maxy ) *maxy = y;
				count++;
			}
		}

	if ( count == 0 )	{
		Error( "Bitmap for ibitblt doesn't have transparency!\n" );
	}
}

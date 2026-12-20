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
 * $Source: f:/miner/source/2d/rcs/ibitblt.h $
 * $Revision: 1.2 $
 * $Author: john $
 * $Date: 1994/05/31 11:10:56 $
 * 
 * Prototypes for the ibitblt functions.
 * 
 * $Log: ibitblt.h $
 * Revision 1.2  1994/05/31  11:10:56  john
 * *** empty log message ***
 * 
 * Revision 1.1  1994/05/30  16:08:46  john
 * Initial revision
 * 
 * 
 */



#ifndef _IBITBLT_H
#define _IBITBLT_H

// The opaque pixels of a mask bitmap inside a box, as runs (row, start,
// length) together with a kept copy of their colours. Drawing into the box
// and then putting the runs back leaves only the transparent pixels changed.
typedef struct ibitblt_run {
	short	y, x, w;
} ibitblt_run;

typedef struct ibitblt_mask {
	short	x, y, w, h;		// the box
	int		nruns;
	ibitblt_run	*runs;
	ubyte		*pixels;	// colours of the runs, one run after the other
} ibitblt_mask;

// Finds location/size of the largest "hole" in bitmap mask_bmp
void		gr_ibitblt_find_hole_size ( grs_bitmap * mask_bmp, int *minx, int *miny, int *maxx, int *maxy );

// Makes the runs of the pixels of mask_bmp that are not transparent in the
// box sw by sh at sx, sy; their colours are taken from mask_bmp.
ibitblt_mask	*gr_ibitblt_create_mask ( grs_bitmap * mask_bmp, int sx, int sy, int sw, int sh );
void		gr_ibitblt_free_mask ( ibitblt_mask * mask );

// Puts the kept colours of the runs onto dest_bmp
void 		gr_ibitblt ( ibitblt_mask * mask, grs_bitmap * dest_bmp );

// Takes the colours of the runs within left, top, right, bot from src_bmp
void		gr_ibitblt_keep ( ibitblt_mask * mask, grs_bitmap * src_bmp, int left, int top, int right, int bot );

#endif

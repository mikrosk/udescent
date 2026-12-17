#ifndef _DOS_H
#define _DOS_H

#include <i86.h>

#define _A_NORMAL	0x00

#define _HARDERR_FAIL	3

struct find_t {
	char dir[260];			/* search state */
	char pattern[64];
	int index;
	char attrib;
	unsigned short wr_time;
	unsigned short wr_date;
	unsigned long size;
	char name[13];
};

struct diskfree_t {
	unsigned total_clusters;
	unsigned avail_clusters;
	unsigned sectors_per_cluster;
	unsigned bytes_per_sector;
};

unsigned _dos_findfirst(const char *path, unsigned attr, struct find_t *buf);
unsigned _dos_findnext(struct find_t *buf);
void _dos_getdrive(unsigned *drive);
void _dos_setdrive(unsigned drive, unsigned *total);
unsigned _dos_getdiskfree(unsigned drive, struct diskfree_t *df);
void _harderr(void *handler);

#endif

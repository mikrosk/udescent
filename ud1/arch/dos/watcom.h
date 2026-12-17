/* Watcom C keywords and library functions the game expects; included before every source file */
#ifndef _WATCOM_H
#define _WATCOM_H

#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>
#include <unistd.h>
#include <fcntl.h>
#include <sys/types.h>
#include <sys/stat.h>
#include <stdarg.h>
#include <ctype.h>
#include <errno.h>
#include <limits.h>
#include <math.h>
#include <malloc.h>
#include <setjmp.h>
#include <time.h>

#define far
#define near
#define _far
#define __far
#define huge
#define interrupt

#define stricmp		strcasecmp
#define strnicmp	strncasecmp
#define strcmpi		strcasecmp

#ifndef max
#define max(a,b)	(((a) > (b)) ? (a) : (b))
#endif
#ifndef min
#define min(a,b)	(((a) < (b)) ? (a) : (b))
#endif

#define EZERO		0

#define _MAX_PATH	260
#define _MAX_DRIVE	3
#define _MAX_DIR	256
#define _MAX_FNAME	256
#define _MAX_EXT	256

char *strlwr(char *s);
char *strrev(char *s);
char *itoa(int value, char *buf, int radix);
void _splitpath(const char *path, char *drive, char *dir, char *fname, char *ext);
long filelength(int fd);
size_t stackavail(void);

/* Watcom's generator: callers depend on its 15-bit range */
int dos_rand(void);
void dos_srand(unsigned seed);
#define rand()		dos_rand()
#define srand(s)	dos_srand(s)
#undef RAND_MAX
#define RAND_MAX	32767

/* DOS file names: '\' separators, drive letters, any case, device "nul" */
FILE *dos_fopen(const char *name, const char *mode);
int dos_remove(const char *name);
int dos_rename(const char *from, const char *to);
int dos_chdir(const char *name);

#define fopen(n,m)	dos_fopen(n,m)
#define remove(n)	dos_remove(n)
#define unlink(n)	dos_remove(n)
#define rename(a,b)	dos_rename(a,b)
#define chdir(n)	dos_chdir(n)

/* Watcom packed every structure (-zp1); data files and the assembly depend on it.
   System headers must be included before this point or with the default packing restored. */
#pragma pack(1)

#endif

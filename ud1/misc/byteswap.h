#ifndef _BYTESWAP_H
#define _BYTESWAP_H

//The data files have the byte order of the PC (Intel, little-endian)
#if __BYTE_ORDER__ == __ORDER_BIG_ENDIAN__
#define INTEL_INT(x)		((int)__builtin_bswap32(x))
#define INTEL_SHORT(x)	((short)__builtin_bswap16(x))
#else
#define INTEL_INT(x)		((int)(x))
#define INTEL_SHORT(x)	((short)(x))
#endif

//the same for n ints, fixes, shorts, vectors or angle vectors in memory
static __inline__ void swap_ints(void *data,int n)
{
	int *p;

	for (p=data;n>0;n--,p++)
		*p = INTEL_INT(*p);
}

static __inline__ void swap_shorts(void *data,int n)
{
	short *p;

	for (p=data;n>0;n--,p++)
		*p = INTEL_SHORT(*p);
}

#define swap_vectors(v,n)	swap_ints(v,(n)*3)
#define swap_angvecs(v,n)	swap_shorts(v,(n)*3)

#endif

#ifndef _I86_H
#define _I86_H

struct DWORDREGS {
	unsigned int eax, ebx, ecx, edx, esi, edi, cflag;
};

struct WORDREGS {
	unsigned short ax, _1, bx, _2, cx, _3, dx, _4, si, _5, di, _6, cflag;
};

struct BYTEREGS {
	unsigned char al, ah; unsigned short _1;
	unsigned char bl, bh; unsigned short _2;
	unsigned char cl, ch; unsigned short _3;
	unsigned char dl, dh; unsigned short _4;
};

union REGS {
	struct DWORDREGS x;
	struct WORDREGS w;
	struct BYTEREGS h;
};

int int386(int intno, union REGS *in, union REGS *out);
void delay(unsigned ms);
void _disable(void);
void _enable(void);

#endif

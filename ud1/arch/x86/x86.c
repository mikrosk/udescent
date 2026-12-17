/*
 * Linux services for the x86 assembly modules: LDT selectors for the texture mappers,
 * which read the texture through es: and the fade table through fs:, and memory that is
 * both writable and executable for the bitmap scaler, which patches its own unrolled loop,
 * and for the cockpit copy, which runs code that 2d/ibitblt.c generates.
 */

#pragma pack(push)
#pragma pack()
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <unistd.h>
#include <sys/mman.h>
#include <sys/syscall.h>
#include <asm/ldt.h>
#pragma pack(pop)

#include "types.h"
#include "dpmi.h"

static int next_entry;
static unsigned int entry_base[LDT_ENTRIES];
static unsigned int entry_limit[LDT_ENTRIES];

static int write_entry(int entry)
{
	struct user_desc d = {0};
	unsigned int limit = entry_limit[entry];

	d.entry_number = entry;
	d.base_addr = entry_base[entry];
	d.seg_32bit = 1;
	d.useable = 1;
	if (limit > 0xfffff) {			/* as DPMI: over 1 MB the limit counts pages */
		d.limit_in_pages = 1;
		limit >>= 12;
	}
	d.limit = limit;
	return syscall(SYS_modify_ldt, 1, &d, sizeof(d)) == 0;
}

static int selector_entry(ushort selector)
{
	int entry = selector >> 3;

	return (selector & 7) == 7 && entry < next_entry ? entry : -1;
}

int dpmi_modify_selector_base(ushort selector, void *address)
{
	int entry = selector_entry(selector);

	if (entry < 0)
		return 0;
	entry_base[entry] = (unsigned int)(uintptr_t)address;
	return write_entry(entry);
}

/* The limit is set to size, not size-1, as in the DOS version */
int dpmi_allocate_selector(void *address, int size, ushort *selector)
{
	int entry = next_entry;

	if (entry >= LDT_ENTRIES)
		return 0;
	entry_base[entry] = (unsigned int)(uintptr_t)address;
	entry_limit[entry] = size;
	if (!write_entry(entry))
		return 0;
	next_entry++;
	*selector = (entry << 3) | 7;		/* LDT, ring 3 */
	return 1;
}

void make_executable(void *address, int size)
{
	uintptr_t page = sysconf(_SC_PAGESIZE);
	uintptr_t start = (uintptr_t)address & ~(page - 1);

	if (mprotect((void *)start, (uintptr_t)address + size - start, PROT_READ | PROT_WRITE | PROT_EXEC)) {
		perror("mprotect");
		exit(1);
	}
}

extern char scale_do_cc_scanline_[], rls_do_cc_setup_asm_[];

static void __attribute__((constructor)) scaler_code_writable(void)
{
	make_executable(scale_do_cc_scanline_, rls_do_cc_setup_asm_ - scale_do_cc_scanline_);
}

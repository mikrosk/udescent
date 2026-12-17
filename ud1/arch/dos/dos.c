/* DOS, Watcom C library and DPMI services used by the game */

#pragma pack(push)
#pragma pack()
#include <dirent.h>
#include <fnmatch.h>
#include <sys/statvfs.h>
#pragma pack(pop)

#include <dos.h>
#include <conio.h>
#include "types.h"
#include "dpmi.h"
#include "div0.h"

#undef rand
#undef srand
#undef fopen
#undef remove
#undef unlink
#undef rename
#undef chdir

char *strlwr(char *s)
{
	char *p;

	for (p = s; *p; p++)
		*p = tolower((unsigned char)*p);
	return s;
}

char *strrev(char *s)
{
	int i, j;
	char c;

	for (i = 0, j = strlen(s) - 1; i < j; i++, j--) {
		c = s[i];
		s[i] = s[j];
		s[j] = c;
	}
	return s;
}

char *itoa(int value, char *buf, int radix)
{
	char tmp[33];
	unsigned v;
	int i = 0, neg = 0;
	char *p = buf;

	if (radix == 10 && value < 0) {
		neg = 1;
		v = -value;
	} else
		v = value;
	do {
		tmp[i++] = "0123456789abcdefghijklmnopqrstuvwxyz"[v % radix];
		v /= radix;
	} while (v);
	if (neg)
		*p++ = '-';
	while (i)
		*p++ = tmp[--i];
	*p = 0;
	return buf;
}

static void copy_part(char *dst, const char *src, int len, int max)
{
	if (!dst)
		return;
	if (len > max - 1)
		len = max - 1;
	memcpy(dst, src, len);
	dst[len] = 0;
}

void _splitpath(const char *path, char *drive, char *dir, char *fname, char *ext)
{
	const char *p, *slash = NULL, *dot = NULL;

	if (path[0] && path[1] == ':') {
		copy_part(drive, path, 2, _MAX_DRIVE);
		path += 2;
	} else
		copy_part(drive, path, 0, _MAX_DRIVE);
	for (p = path; *p; p++)
		if (*p == '\\' || *p == '/')
			slash = p;
	p = slash ? slash + 1 : path;
	copy_part(dir, path, p - path, _MAX_DIR);
	path = p;
	for (; *p; p++)
		if (*p == '.')
			dot = p;
	if (!dot)
		dot = p;
	copy_part(fname, path, dot - path, _MAX_FNAME);
	copy_part(ext, dot, strlen(dot), _MAX_EXT);
}

long filelength(int fd)
{
	struct stat st;

	if (fstat(fd, &st))
		return -1;
	return st.st_size;
}

size_t stackavail(void)
{
	return 64 * 1024;
}

static unsigned long rand_next = 1;

int dos_rand(void)
{
	rand_next = rand_next * 1103515245 + 12345;
	return (rand_next >> 16) & 0x7fff;
}

void dos_srand(unsigned seed)
{
	rand_next = seed;
}

/* Finds the entry of directory 'dir' that matches 'name' ignoring case */
static int match_entry(const char *dir, const char *name, char *out, int size)
{
	DIR *d;
	struct dirent *e;
	int found = 0;

	d = opendir(*dir ? dir : ".");
	if (!d)
		return 0;
	while ((e = readdir(d)) != NULL)
		if (!strcasecmp(e->d_name, name) && (int)strlen(e->d_name) < size) {
			strcpy(out, e->d_name);
			found = 1;
			break;
		}
	closedir(d);
	return found;
}

static char *dos_path(const char *name, char *buf, int size)
{
	char tmp[_MAX_PATH], part[_MAX_PATH];
	char *p, *start, *end;
	int n;

	if (name[0] && name[1] == ':')
		name += 2;
	n = strlen(name);
	if (n >= (int)sizeof(tmp))
		n = sizeof(tmp) - 1;
	memcpy(tmp, name, n);
	tmp[n] = 0;
	for (p = tmp; *p; p++)
		if (*p == '\\')
			*p = '/';

	if (!strcasecmp(tmp, "nul")) {
		strncpy(buf, "/dev/null", size);
		buf[size - 1] = 0;
		return buf;
	}

	buf[0] = 0;
	start = tmp;
	if (*start == '/') {
		strcpy(buf, "/");
		start++;
	}
	while (*start) {
		end = strchr(start, '/');
		if (end)
			*end = 0;
		n = strlen(buf);
		if (n && buf[n - 1] != '/' && n < size - 1) {
			buf[n++] = '/';
			buf[n] = 0;
		}
		if (n) {
			memcpy(part, buf, n);
			part[n] = 0;
		} else
			part[0] = 0;
		if (!match_entry(part, start, buf + n, size - n)) {
			strncpy(buf + n, start, size - n);
			buf[size - 1] = 0;
		}
		if (!end)
			break;
		start = end + 1;
	}
	return buf;
}

FILE *dos_fopen(const char *name, const char *mode)
{
	char path[_MAX_PATH];
	char m[8];
	int i, j;

	/* Watcom's "t" text mode is the default */
	for (i = j = 0; mode[i] && j < (int)sizeof(m) - 1; i++)
		if (mode[i] != 't')
			m[j++] = mode[i];
	m[j] = 0;
	return fopen(dos_path(name, path, sizeof(path)), m);
}

int dos_remove(const char *name)
{
	char path[_MAX_PATH];

	return remove(dos_path(name, path, sizeof(path)));
}

int dos_rename(const char *from, const char *to)
{
	char p1[_MAX_PATH], p2[_MAX_PATH];

	return rename(dos_path(from, p1, sizeof(p1)), dos_path(to, p2, sizeof(p2)));
}

int dos_chdir(const char *name)
{
	char path[_MAX_PATH];

	return chdir(dos_path(name, path, sizeof(path)));
}

static int find_cmp(const void *a, const void *b)
{
	return strcasecmp(*(const char **)a, *(const char **)b);
}

/* DOS returns 8.3 names only; longer ones are skipped */
static unsigned find_entry(struct find_t *f)
{
	DIR *d;
	struct dirent *e;
	struct stat st;
	char path[_MAX_PATH + 16];
	char lname[13];
	char **names = NULL;
	int n = 0, cap = 0, i;
	unsigned ret = 0x12;

	d = opendir(*f->dir ? f->dir : ".");
	if (!d)
		return ret;
	while ((e = readdir(d)) != NULL) {
		if (strlen(e->d_name) > 12)
			continue;
		strcpy(lname, e->d_name);
		strlwr(lname);
		if (fnmatch(f->pattern, lname, 0))
			continue;
		snprintf(path, sizeof(path), "%s%s", f->dir, e->d_name);
		if (stat(path, &st) || !S_ISREG(st.st_mode))
			continue;
		if (n == cap) {
			cap = cap ? cap * 2 : 32;
			names = realloc(names, cap * sizeof(*names));
		}
		names[n++] = strdup(e->d_name);
	}
	closedir(d);
	if (n)
		qsort(names, n, sizeof(*names), find_cmp);
	if (f->index < n) {
		strcpy(f->name, names[f->index]);
		snprintf(path, sizeof(path), "%s%s", f->dir, f->name);
		stat(path, &st);
		f->attrib = _A_NORMAL;
		f->size = st.st_size;
		f->wr_time = 0;
		f->wr_date = 0;
		f->index++;
		ret = 0;
	}
	for (i = 0; i < n; i++)
		free(names[i]);
	free(names);
	return ret;
}

unsigned _dos_findfirst(const char *path, unsigned attr, struct find_t *f)
{
	char tmp[_MAX_PATH];
	char *p;
	int n;

	(void)attr;
	dos_path(path, tmp, sizeof(tmp));
	p = strrchr(tmp, '/');
	if (p) {
		n = p + 1 - tmp;
		if (n >= (int)sizeof(f->dir))
			return 0x12;
		memcpy(f->dir, tmp, n);
		f->dir[n] = 0;
		p++;
	} else {
		f->dir[0] = 0;
		p = tmp;
	}
	strncpy(f->pattern, p, sizeof(f->pattern));
	f->pattern[sizeof(f->pattern) - 1] = 0;
	strlwr(f->pattern);
	f->index = 0;
	return find_entry(f);
}

unsigned _dos_findnext(struct find_t *f)
{
	return find_entry(f);
}

void _dos_getdrive(unsigned *drive)
{
	*drive = 3;
}

void _dos_setdrive(unsigned drive, unsigned *total)
{
	(void)drive;
	*total = 26;
}

unsigned _dos_getdiskfree(unsigned drive, struct diskfree_t *df)
{
	struct statvfs sv;
	unsigned long long avail;

	(void)drive;
	if (statvfs(".", &sv))
		return 1;
	avail = (unsigned long long)sv.f_bavail * sv.f_frsize / 32768;
	df->bytes_per_sector = 512;
	df->sectors_per_cluster = 64;
	df->avail_clusters = avail > 65535 ? 65535 : (unsigned)avail;
	df->total_clusters = 65535;
	return 0;
}

void _harderr(void *handler)
{
	(void)handler;
}

/* Only "get DOS version" answers; other calls leave the registers unchanged */
int int386(int intno, union REGS *in, union REGS *out)
{
	if (out != in)
		*out = *in;
	if (intno == 0x21 && in->h.ah == 0x30) {
		out->h.al = 5;
		out->h.ah = 0;
	}
	out->x.cflag = 0;
	return out->x.eax;
}

int int386x(int intno, union REGS *in, union REGS *out, struct SREGS *seg)
{
	(void)seg;
	return int386(intno, in, out);
}

void delay(unsigned ms)
{
	usleep(ms * 1000);
}

void _disable(void)
{
}

void _enable(void)
{
}

int getch(void)
{
	return getchar();
}

unsigned int dpmi_virtual_memory = 0;
unsigned int dpmi_available_memory = 16 * 1024 * 1024;
unsigned int dpmi_physical_memory = 16 * 1024 * 1024;
unsigned int dpmi_dos_memory = 640 * 1024;

int dpmi_init(int verbose)
{
	(void)verbose;
	return 1;
}

void dpmi_real_int386x(ubyte intno, dpmi_real_regs *rregs)
{
	(void)intno;
	(void)rregs;
}

int dpmi_lock_region(void *address, unsigned length)
{
	(void)address;
	(void)length;
	return 1;
}

int div0_init(int mode)
{
	(void)mode;
	return 1;
}

#!/usr/bin/env python3
"""Compares assembled modules with the shipped DESCENTR.EXE v1.5 and the ELF objects with the OMF ones.

usage: asmcmp.py <descentr.exe> <dir> <module>...
<dir> holds <module>.obj (OMF) and optionally <module>.o (ELF). Bytes covered by a fixup or relocation
are not compared. Exit status 1 if any compared byte differs.
"""
import struct
import sys

OMF_FIXSIZE = {0: 1, 4: 1, 1: 2, 2: 2, 5: 2, 3: 4, 9: 4, 13: 4, 11: 6}
ELF_RELSIZE = {1: 4, 2: 4, 4: 4, 20: 2, 21: 2, 22: 1, 23: 1}
ELF_SECTION = {'.text': '_TEXT', '.data': '_DATA'}


class Segment:
    def __init__(self, name, cls, size):
        self.name, self.cls = name, cls
        self.data, self.defined, self.reloc = bytearray(size), bytearray(size), bytearray(size)
        self.fixups = []    # (offset, location type, self relative, target, target displacement)


def omf_index(r, p):
    if r[p] & 0x80:
        return ((r[p] & 0x7f) << 8) | r[p + 1], p + 2
    return r[p], p + 1


def omf_iterated(r, p, big):
    rep = struct.unpack_from('<I' if big else '<H', r, p)[0]
    p += 4 if big else 2
    blocks = struct.unpack_from('<H', r, p)[0]
    p += 2
    if blocks == 0:
        return bytes(r[p + 1:p + 1 + r[p]]) * rep, p + 1 + r[p]
    body = b''
    for _ in range(blocks):
        sub, p = omf_iterated(r, p, big)
        body += sub
    return body * rep, p


def read_omf(path):
    d = open(path, 'rb').read()
    names, segs, grps, exts = [None], [None], [None], [None]
    last, threads, p = None, {}, 0
    while p < len(d):
        typ, ln = d[p], struct.unpack_from('<H', d, p + 1)[0]
        r, big, p = d[p + 3:p + 2 + ln], d[p] & 1, p + 3 + ln
        if typ == 0x96:                         # LNAMES
            q = 0
            while q < len(r):
                names.append(r[q + 1:q + 1 + r[q]].decode('latin1'))
                q += 1 + r[q]
        elif typ in (0x98, 0x99):               # SEGDEF
            size = struct.unpack_from('<I' if big else '<H', r, 1)[0]
            n, q = omf_index(r, 5 if big else 3)
            c, q = omf_index(r, q)
            segs.append(Segment(names[n], names[c], size))
        elif typ == 0x9a:                       # GRPDEF
            grps.append(names[omf_index(r, 0)[0]])
        elif typ in (0x8c, 0xb4):               # EXTDEF, LEXTDEF
            q = 0
            while q < len(r):
                exts.append(r[q + 1:q + 1 + r[q]].decode('latin1'))
                q = omf_index(r, q + 1 + r[q])[1]
        elif typ in (0xa0, 0xa1, 0xa2, 0xa3):   # LEDATA, LIDATA
            si, q = omf_index(r, 0)
            off = struct.unpack_from('<I' if big else '<H', r, q)[0]
            q += 4 if big else 2
            if typ < 0xa2:
                body = r[q:]
            else:
                body = b''
                while q < len(r):
                    sub, q = omf_iterated(r, q, big)
                    body += sub
            s = segs[si]
            s.data[off:off + len(body)] = body
            s.defined[off:off + len(body)] = b'\1' * len(body)
            last = (s, off)
        elif typ in (0x9c, 0x9d):               # FIXUPP
            q = 0
            while q < len(r):
                b = r[q]
                if not b & 0x80:                # THREAD
                    method = (b >> 2) & 7
                    if b & 0x40:
                        q = omf_index(r, q + 1)[1] if method < 3 else q + 1
                    else:
                        idx, q = omf_index(r, q + 1)
                        threads[b & 3] = (method & 3, idx)
                    continue
                locat, fd = (b << 8) | r[q + 1], r[q + 2]
                q += 3
                if not fd & 0x80 and ((fd >> 4) & 7) < 3:
                    q = omf_index(r, q)[1]
                if fd & 0x08:
                    method, idx = threads[fd & 3]
                else:
                    method, (idx, q) = fd & 3, omf_index(r, q)
                disp = 0
                if not fd & 0x04:
                    disp = struct.unpack_from('<I' if big else '<H', r, q)[0]
                    q += 4 if big else 2
                target = {0: lambda: 'seg:' + segs[idx].name, 1: lambda: 'grp:' + grps[idx],
                          2: lambda: 'ext:' + exts[idx]}.get(method, lambda: '?')()
                s, base = last
                o, loc = base + (locat & 0x3ff), (locat >> 10) & 15
                s.reloc[o:o + OMF_FIXSIZE.get(loc, 4)] = b'\1' * OMF_FIXSIZE.get(loc, 4)
                s.fixups.append((o, loc, not (locat >> 14) & 1, target, disp))
    return segs[1:]


def read_le(path):
    """Object images of the LE program inside a bound DOS/4GW executable, no fixups applied."""
    d = open(path, 'rb').read()
    stub = -1
    while True:
        stub = d.index(b'MZ', stub + 1)
        lfa = struct.unpack_from('<I', d, stub + 0x3c)[0] if stub + 0x40 <= len(d) else len(d)
        if stub + lfa + 4 <= len(d) and d[stub + lfa:stub + lfa + 4] == b'LE\0\0':
            break
    le = stub + lfa
    f = lambda o: struct.unpack_from('<I', d, le + o)[0]
    pages, pgsize, last, datapages = f(0x14), f(0x28), f(0x2c), stub + f(0x80)
    objs = []
    for i in range(f(0x44)):
        _, base, _, first, count, _ = struct.unpack_from('<6I', d, le + f(0x40) + 24 * i)
        img = b''
        for k in range(first, first + count):
            e = d[le + f(0x48) + 4 * (k - 1):]
            pg = (e[0] << 16) | (e[1] << 8) | e[2]
            off = datapages + (pg - 1) * pgsize
            img += d[off:off + (last if pg == pages else pgsize)]
        objs.append((base, img))
    return objs


def read_elf(path):
    d = open(path, 'rb').read()
    shoff = struct.unpack_from('<I', d, 0x20)[0]
    shnum, shstrndx = struct.unpack_from('<HH', d, 0x30)
    sh = [struct.unpack_from('<10I', d, shoff + 40 * i) for i in range(shnum)]
    name = lambda o: d[sh[shstrndx][4] + o:d.index(b'\0', sh[shstrndx][4] + o)].decode()
    secs = {i: (name(s[0]), d[s[4]:s[4] + s[5]] if s[1] == 1 else bytes(s[5]), set())
            for i, s in enumerate(sh) if s[1] in (1, 8)}
    for s in sh:
        if s[1] == 9 and s[7] in secs:
            for k in range(s[5] // 8):
                off, info = struct.unpack_from('<II', d, s[4] + 8 * k)
                secs[s[7]][2].update(range(off, off + ELF_RELSIZE.get(info & 0xff, 4)))
    return {ELF_SECTION.get(n, n): (data, rel) for n, data, rel in secs.values()}


def compare(seg, img, start):
    """(matched, masked, differing) for seg placed at img[start]."""
    m = k = x = 0
    for i in range(len(seg.data)):
        if not seg.defined[i]:
            continue
        if seg.reloc[i]:
            k += 1
        elif 0 <= start + i < len(img) and img[start + i] == seg.data[i]:
            m += 1
        else:
            x += 1
    return m, k, x


def locate_code(seg, img):
    """Find seg in img by its longest unrelocated byte runs; best scoring start or None."""
    runs, i, n = [], 0, len(seg.data)
    while i < n:
        j = i
        while j < n and seg.defined[j] and not seg.reloc[j]:
            j += 1
        if j - i >= 8:
            runs.append((j - i, i))
        i = j + 1
    starts = set()
    for ln, off in sorted(runs, reverse=True)[:16]:
        pat, p = bytes(seg.data[off:off + min(ln, 64)]), -1
        while len(starts) < 256:
            p = img.find(pat, p + 1)
            if p < 0:
                break
            starts.add(p - off)
    return max(starts, key=lambda s: compare(seg, img, s)[0], default=None)


def locate_data(seg, code_placed, code_img):
    """Data segment offset from the code's absolute references into it (LE pages hold object offsets)."""
    votes = {}
    for cs, start in code_placed:
        for o, loc, selfrel, target, disp in cs.fixups:
            if loc in (9, 13) and not selfrel and target == 'seg:' + seg.name:
                v = struct.unpack_from('<I', code_img, start + o)[0] - disp - struct.unpack_from('<I', cs.data, o)[0]
                votes[v] = votes.get(v, 0) + 1
    return max(votes, key=votes.get, default=None)


def main():
    exe, outdir, modules = sys.argv[1], sys.argv[2], sys.argv[3:]
    (cbase, code), (dbase, data) = read_le(exe)[:2]
    bad = False
    print('%-9s %-6s %6s %7s %6s %9s  %-8s %s' % ('module', 'seg', 'bytes', 'matched', 'masked', 'differing', 'exe', 'ELF'))
    for mod in modules:
        try:
            segs = read_omf('%s/%s.obj' % (outdir, mod))
        except OSError:
            print('%-9s not assembled' % mod)
            bad = True
            continue
        try:
            elf = read_elf('%s/%s.o' % (outdir, mod))
        except OSError:
            elf = None
        placed = []
        for seg in sorted(segs, key=lambda s: s.cls.upper() != 'CODE'):
            if not any(seg.defined):
                continue
            iscode = seg.cls.upper() == 'CODE'
            start = locate_code(seg, code) if iscode else locate_data(seg, placed, code)
            if start is None and not iscode:
                start = locate_code(seg, data)
            if start is None:
                where, (m, k, x) = 'not in exe', compare(seg, b'', 0)
                x = 0
            else:
                where, (m, k, x) = '%08x' % ((cbase if iscode else dbase) + start), compare(seg, code if iscode else data, start)
                if iscode:
                    placed.append((seg, start))
            e = '-'
            if elf is not None:
                ed, erel = elf.get(seg.name, (b'', set()))
                ediff = sum(1 for i in range(max(len(ed), len(seg.data)))
                            if i >= len(ed) or i >= len(seg.data) or
                            (not seg.reloc[i] and i not in erel and ed[i] != seg.data[i]))
                e = 'same' if ediff == 0 else '%d differ' % ediff
                bad |= ediff != 0
            bad |= x != 0
            print('%-9s %-6s %6d %7d %6d %9d  %-8s %s' % (mod, seg.name, len(seg.data), m, k, x, where, e))
    sys.exit(1 if bad else 0)


if __name__ == '__main__':
    main()

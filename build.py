#!/usr/bin/env python3
"""Rebuild Operation: Overkill II 1.20 (DOS) from src/ and compare with the released files.

    ./build.py              build all four programs and verify them
    ./build.py OOINFO ...   build only the named programs

Every run extracts the reference files again from oo120.zip (opened read-only), compiles in new empty
directories, and compares whole files. Nothing is patched after linking. The built files are left in build/.
Exit status 0 means that every file built is byte-identical to the released one.
"""
import hashlib, os, pathlib, shutil, subprocess, sys, tempfile, zipfile
HERE = pathlib.Path(__file__).resolve().parent
ROOT = HERE.parents[2]
ZIP = ROOT/'research/door-trials/oo120.zip'
EMU = ROOT/'tools/emu2/emu2'
TOOLS = {  # name in the build directory: (pinned tool, SHA-256)
    'TPC.EXE':   (ROOT/'toolchains/tp700/TPC.EXE',   '970fa7aca0b85e773a9cabaca521b3790170297e797117d1312c00a30f2dd3e8'),
    'TURBO.TPL': (ROOT/'toolchains/tp700/TURBO.TPL', '656ba42e0220e911277089e1f239d89f84abb8a06bdcf94a8a2c55340b53678d'),
    'TASM.EXE':  (ROOT/'toolchains/bc30/BIN/TASM.EXE', 'c338721a4280f0302a4ba5505a94da2057fa155a83fa512379eecc83738013df'),
}
TARGETS = {  # program: released files it produces
    'OOII': ['OOII.EXE', 'OOII.OVR'], 'MAINTOO': ['MAINTOO.EXE'], 'OOSETUP': ['OOSETUP.EXE'], 'OOINFO': ['OOINFO.EXE'],
}
KNOWN = {
    'OOII.EXE':    (235376, '58c1c93cf710813bf7ca084442fda44e3b55df3bee7d5b3f3e30a99319be0350'),
    'OOII.OVR':    (402053, 'f08a5926eb7a36e3d306f4e99924e5629d8204a2db523e925ce0db24b42a0f85'),
    'MAINTOO.EXE': (164512, 'c42ce93474f980f98d6507ccf97b5708f2ae480c9d3aaad3b685e9a5fcdc0005'),
    'OOSETUP.EXE': (130304, 'b4ae80cb121dca87c4e6d2ac14999bef225cff826b2559c02f88adba63e21454'),
    'OOINFO.EXE':  (26096,  '558f51afab028dbec0ad7b71624175acdb6b1ec98b0f31c3080ee93160fa2f3e'),
}
sha = lambda p: hashlib.sha256(pathlib.Path(p).read_bytes()).hexdigest()

def dos(d, *args):
    """run a DOS program under emu2 in directory d"""
    r = subprocess.run([str(EMU), *args], cwd=d, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, timeout=300)
    return r.stdout.decode('cp437', 'replace').replace('\r', '\n')

def compile_(prog, d):
    """assemble the .ASM modules and compile one program in the empty directory d"""
    for n, (p, h) in TOOLS.items():
        if sha(p) != h: sys.exit(f'{p}: not the pinned version')
        shutil.copyfile(p, d/n)
    for f in (HERE/'src').iterdir(): shutil.copyfile(f, d/f.name)
    for f in sorted(d.glob('*.ASM')):
        out = dos(d, 'TASM.EXE', f.name)
        if not (d/(f.stem.lower()+'.obj')).exists() or '**Error' in out: sys.exit(f'{f.name}:\n{out}')
    out = dos(d, 'TPC.EXE', '/B', '/GD', '/L', prog+'.PAS')      # build all, detailed map, link through disk
    if not (d/(prog.lower()+'.exe')).exists() or 'Error' in out: sys.exit(f'{prog}:\n{out[-600:]}')

def main():
    progs = [a.upper() for a in sys.argv[1:]] or list(TARGETS)
    if bad := [p for p in progs if p not in TARGETS]: sys.exit(f'unknown program {bad}; known: {list(TARGETS)}')
    out = HERE/'build'; out.mkdir(exist_ok=True); ok = True
    with tempfile.TemporaryDirectory(dir=out, prefix='tmp') as t:
        t = pathlib.Path(t); ref = t/'ref'; ref.mkdir()
        with zipfile.ZipFile(ZIP) as z:
            for p in progs:
                for f in TARGETS[p]: (ref/f).write_bytes(z.read(f))
        for p in progs:
            d = t/p; d.mkdir(); compile_(p, d)
            for f in TARGETS[p]:
                size, h = KNOWN[f]
                if (ref/f).stat().st_size != size or sha(ref/f) != h: sys.exit(f'{f}: the archive does not hold the expected release')
                b = d/f.lower(); same = subprocess.run(['cmp', '-s', b, ref/f]).returncode; good = same == 0 and sha(b) == h; ok &= good
                print(f'{f:12} {b.stat().st_size:7} of {size:7} bytes  cmp -s: {same}  sha256 {sha(b)}  {"IDENTICAL" if good else "DIFFERENT"}')
                shutil.copyfile(b, out/f)
            shutil.copyfile(d/(p.lower()+'.map'), out/(p+'.MAP'))
    return 0 if ok else 1

if __name__ == '__main__': sys.exit(main())

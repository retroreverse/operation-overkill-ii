# Operation: Overkill II

<!-- RECONSTRUCTION_STATUS -->
## Reconstruction Status

- **Version:** v1.20
- **Platform & Compiler:** DOS 16-bit; Turbo Pascal 7.0 (`TPC /B /GD /L`) + Borland TASM
- **Byte-Exact Status:** Byte-exact (`cmp -s` exit 0 on all 5 files: `OOII.EXE`, `OOII.OVR`, `MAINTOO.EXE`, `OOSETUP.EXE`, `OOINFO.EXE`; see [HANDOFF.md](HANDOFF.md)).
- **Humanization Status:** Complete — all 47 game/utility Pascal sources have humanized unit names, 1990s Turbo Pascal 7.0 headers, procedure/function docblocks, aligned global comments, `{ (sic) }` quirk tags, and zero remaining `Pxxxx_xxxx`, `g_xxxx`, `lNN`, or `aN` auto-generated placeholders (all 638 procedures, 243 globals, 466+ parameters, and 1,361+ locals renamed; 5/5 byte-identical).
<!-- /RECONSTRUCTION_STATUS -->

## Prerequisites

The build script expects the following pinned workspace paths relative to the repository root:

- **Turbo Pascal 7.0:** `toolchains/tp700/TPC.EXE` and `toolchains/tp700/TURBO.TPL`
- **Borland Turbo Assembler:** `toolchains/bc30/BIN/TASM.EXE`
- **DOS Emulator:** `tools/emu2/emu2`
- **Reference Archive (read-only):** `research/door-trials/oo120.zip`

`build.py` verifies the SHA-256 hashes of `TPC.EXE`, `TURBO.TPL`, and `TASM.EXE` before compiling, and extracts the reference binaries fresh from `oo120.zip` on every run.

## Build & Verify

Build and byte-verify all four programs and the overlay (`OOII.EXE`, `OOII.OVR`, `MAINTOO.EXE`, `OOSETUP.EXE`, `OOINFO.EXE`):

```sh
python3 build.py
```

Build and verify a single target:

```sh
python3 build.py OOII
python3 build.py MAINTOO
python3 build.py OOSETUP
python3 build.py OOINFO
```

### Build Notes

- Each `.ASM` module (`ASYNC.ASM`, `OOCRT.ASM`, `VOX.ASM`, `FASTTTT5.ASM`, `WINTTT5.ASM`) is assembled with `TASM.EXE <NAME>.ASM` under `emu2`.
- Each program is compiled with `TPC.EXE /B /GD /L <PROG>.PAS` in a fresh empty temporary directory (important because `emu2` does not truncate overwritten files).
- Built executables, overlay, and `.MAP` files are copied to `build/`. Exit status `0` confirms all requested files are byte-identical (`cmp -s: 0`) to the released `oo120.zip` binaries.
- Turbo Pascal 7.0 unit interface declaration order and `uses` order determine overlay entry tables and segment placement — never reorder interface declarations or global variable layout.

See also: [HANDOFF.md](HANDOFF.md).

### Plain DOS Build

On MS-DOS / FreeDOS / DOSBox with the period toolchain on `PATH`, run [`BUILD.BAT`](BUILD.BAT).

## Preservation & Rights Disclaimer

I claim **no ownership, copyright, or rights of any kind** over this software or this reconstructed source code. All rights remain with the original author(s) and rights holder(s).

This full decompilation is shared solely for historical preservation, education, bug fixing, and keeping decades-old software running on modern systems where the original source code is no longer publicly available. With modern LLMs, anyone can already decompile legacy binaries like this on their own—by sharing the finished reconstruction, I hope to save others from repeating the exact same compute-heavy experiments, wasting time, money, and electricity, and driving up power and GPU prices for everyone else.

- **If you are the original rights holder and lost your source code:** You are completely free to take this reconstruction and make it your own.
- **If you are the original rights holder and do not want this code hosted here:** Please contact me and I will gladly remove the reconstructed source code right away. If removed, I will replace it with a deterministic decompiler and script pipeline so that anyone who already owns an original binary can regenerate the code locally without needing an LLM—avoiding the wasted power, money, time, and hardware/energy cost of repeating the work.

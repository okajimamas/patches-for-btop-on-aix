# btop for AIX 7.3 with a core map

An unofficial variant of [btop](https://github.com/aristocratos/btop), the resource monitor for the terminal, for
IBM AIX. It is not made, endorsed or supported by the btop authors, by Martin Lonkwitz or by IBM.

This is part of a personal project to port modern software to AIX, using AI. The full list is at [porting-to-aix-with-ai](https://github.com/okajimamas/porting-to-aix-with-ai).

It builds on [mawelo/aix-btop](https://github.com/mawelo/aix-btop) by Martin Lonkwitz, who ported btop to AIX. Use that
project if you want a ready-made package, older AIX levels, or the Lua and MCP features. This repository adds a
core map for machines with many threads per core, and a fix for a crash when the window is resized.

## Why this exists

I like AIX, and it made me sad that there is not a single supported web browser for it. So I decided to see modern software
running on AIX, using AI.

This is an experimental project, not a polished or production-ready port, and it has only been tested lightly. If you use
AIX, I hope it saves you some time.

## Credits

- **btop** is the work of [Aristocratos](https://github.com/aristocratos) and the btop contributors.
- **The AIX port** is the work of Martin Lonkwitz ([mawelo](https://github.com/mawelo)): patches 0001 and 0002, unchanged.

Thank you. The credit for the software belongs to them. This repository only adds patches 0003 (core map) and 0004
(signal handlers). Mistakes in them are ours: please report problems with this variant here, not to the original projects.

## How this was made

- **Patches 0001 and 0002** are by Martin Lonkwitz, who marks them as AI generated. Claude Code had no part in them here.
- **Patches 0003 and 0004**, `build-aix.sh` and this text were written by [Claude Code](https://claude.com/claude-code), the AI
  coding tool of Anthropic. okajimamas directed the work.

Only source is published here: patches and build recipes. There are no built packages. There is no warranty of any kind.

## What patch 0003 adds

- **Core map:** one colored cell per logical CPU, grouped by physical core. The option `cpu_core_view` is `Auto`, `List`
  or `Map`; `Auto` uses the map with more than 64 logical CPUs, or when the list does not fit.
- **Usage of physical cores:** taken from the PURR counters. The tick counters treat every thread as a full CPU, so one
  busy thread on an SMT8 core counts as 12.5 %. PURR says how much of the core it really used. The total CPU usage
  is the share of the capacity of all physical cores.
- **Idle threads:** a logical CPU without PURR progress is shown as idle.

It also removes what patches 0001 and 0002 need from the Lua/MCP patch of that series, and builds as C++23.

## What patch 0004 fixes

Without it, btop ended when the window was resized, and sometimes right after the start. On AIX, `signal()` resets a
handler after its first call, and btop sends itself `SIGUSR1` more than once. The patch uses `sigaction()` on AIX. It was
added on 2026-12-28; if you built btop from this repository before, apply it and build again.

## Contents

| File | Origin |
|---|---|
| `patches/0001-*.patch`, `patches/0002-*.patch` | unchanged from [mawelo/aix-btop](https://github.com/mawelo/aix-btop), Copyright 2026 Martin Lonkwitz |
| `patches/0003-*.patch`, `patches/0004-*.patch` | this project |
| `build-aix.sh` | this project |

Patches 0003 to 0005 of mawelo/aix-btop (older AIX levels, RPM, Lua/MCP) are not used; 0003 and 0004 here are different patches.

## Get the source

The base is btop v1.4.8, commit `cf1da5900b1e9eaa1c20fd7148dd812b43340b8a`.

```sh
git clone https://github.com/aristocratos/btop
cd btop
git checkout cf1da5900b1e9eaa1c20fd7148dd812b43340b8a
git am --keep-non-patch /path/to/this/repository/patches/*.patch
```

`git am` makes commits, so git needs a name and an address: set `user.name` and `user.email` with `git config` first.

This can be done on another machine. To copy the result to AIX, make an archive and unpack it there in an empty folder:

```sh
git archive -o btop.tar HEAD
```

## Build on AIX

You need AIX 7.3, CMake 3.25 or newer and Ninja (AIX Toolbox), clang 22, and a libc++ of LLVM 22 for AIX in a folder of
its own (`include/c++/v1`, `lib/libc++.a`, `lib/libc++abi.a`, `lib/libunwind.a`).

```sh
LLVM=/path/to/llvm-22 LIBCXX=/path/to/libcxx-22 PREFIX=/opt/btop-coremap JOBS=2 sh build-aix.sh /path/to/btop
/opt/btop-coremap/bin/btop
```

The script copies the three libraries into `PREFIX/lib`. IBM Open XL C/C++ should work with the presets of patch 0002,
but was not tried with patches 0003 and 0004.

The terminal must use UTF-8. The start script passes `--force-utf`, because many AIX machines have no UTF-8 locale.

## Tested

These patches were built with `build-aix.sh` on AIX 7.3 TL4 on POWER11 with SMT8. Checked there: start without a
configuration file, exit, the map that `Auto` shows with 80 logical CPUs, and that only the core under load goes up.
A POWER11 build of the same code, without the notices of changes, was also started on POWER10.

These checks were made before patch 0004. With it, built the same way on the same POWER11 machine, btop kept running through
five resizes in a row and `q` ended it normally; the build without it ended at the first resize. The same fix was also tried
on POWER10.

There are no temperature, battery or GPU values.

## License

Each patch keeps the license of the files it changes. The origin and license of every part are listed below. Corrections
are welcome: please open an issue.

| Part | Origin | Author | License |
|---|---|---|---|
| btop (not included, see above) | [aristocratos/btop](https://github.com/aristocratos/btop) | Copyright 2021 Aristocratos | Apache-2.0 |
| `patches/0001-*`, `patches/0002-*` | [mawelo/aix-btop](https://github.com/mawelo/aix-btop), unchanged | Copyright 2026 Martin Lonkwitz | Apache-2.0 |
| `patches/0003-*`, `patches/0004-*` | this project | Copyright 2026 okajimamas, written with Claude Code | Apache-2.0 |
| `build-aix.sh` | this project | Copyright 2026 okajimamas, written with Claude Code | Apache-2.0 |

The files that patches 0003 and 0004 change carry a notice of the change. The license text is in `LICENSE`. There is no warranty of
any kind.

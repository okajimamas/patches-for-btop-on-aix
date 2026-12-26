#!/bin/sh
# Copyright 2026 okajimamas. SPDX-License-Identifier: Apache-2.0
# Builds btop on AIX 7.3 with clang 22 and a private libc++.
# Usage: LLVM=<llvm dir> LIBCXX=<libc++ dir> [PREFIX=/opt/btop-coremap] [JOBS=2] sh build-aix.sh <source dir>
set -eu
SRC=${1:?source dir}
: "${LLVM:?folder of clang 22}" "${LIBCXX:?folder of libc++ 22}"
PREFIX=${PREFIX:-/opt/btop-coremap}
JOBS=${JOBS:-2}
WORK=${WORK:-$SRC/build-aix}
PATH=/opt/freeware/bin:/usr/bin:/usr/sbin:/sbin; export PATH
OBJECT_MODE=64; export OBJECT_MODE
mkdir -p "$PREFIX/lib" "$PREFIX/bin" "$PREFIX/share/btop"
for l in libc++.a libc++abi.a libunwind.a; do cp "$LIBCXX/lib/$l" "$PREFIX/lib/"; done
cmake -S "$SRC" -B "$WORK" -G Ninja \
  -DCMAKE_BUILD_TYPE=Release -DBTOP_GPU=OFF -DBTOP_LTO=OFF -DBUILD_TESTING=OFF \
  -DCMAKE_C_COMPILER="$LLVM/bin/clang" -DCMAKE_CXX_COMPILER="$LLVM/bin/clang++" \
  -DCMAKE_C_FLAGS=-m64 \
  -DCMAKE_CXX_FLAGS="-m64 -D__LIBC_NO_CPP_MATH_OVERLOADS__ -nostdinc++ -isystem $LIBCXX/include/c++/v1" \
  -DCMAKE_EXE_LINKER_FLAGS="-m64 -L$LIBCXX/lib -Wl,-bbigtoc" \
  -DCMAKE_CXX_STANDARD_LIBRARIES="-lc++ -lc++abi -lunwind -lpthread -Wl,-blibpath:$PREFIX/lib:/usr/lib:/lib" \
  -DCMAKE_INSTALL_PREFIX="$PREFIX"
nice -n 20 ninja -C "$WORK" -j "$JOBS"
cp "$WORK/btop" "$PREFIX/bin/btop.bin"
cp -R "$SRC/themes" "$PREFIX/share/btop/"
cp "$SRC/LICENSE" "$PREFIX/share/btop/"
cat > "$PREFIX/bin/btop" <<W
#!/bin/sh
# Many AIX machines have no UTF-8 locale; btop only needs a UTF-8 terminal.
exec "$PREFIX/bin/btop.bin" --force-utf "\$@"
W
chmod 755 "$PREFIX/bin/btop"

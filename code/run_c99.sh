#!/usr/bin/env bash
set -euo pipefail

HERE="$(cd "$(dirname "$0")" && pwd)"
WORK="$HERE/.c99_build"
mkdir -p "$WORK"
trap 'rm -rf "$WORK"' EXIT

SRC="$HERE/verify_waveguide.c"
CFLAGS_COMMON="-std=c99 -pedantic -Wall -Wextra -Werror -ffp-contract=off -mno-fma -fno-builtin"

gcc $CFLAGS_COMMON -O0 "$SRC" -o "$WORK/gcc_o0"
gcc $CFLAGS_COMMON -O1 "$SRC" -o "$WORK/gcc_o1"
gcc $CFLAGS_COMMON -O2 "$SRC" -o "$WORK/gcc_o2"
gcc $CFLAGS_COMMON -O3 "$SRC" -o "$WORK/gcc_o3"
gcc $CFLAGS_COMMON -O1 -g -fsanitize=undefined "$SRC" -o "$WORK/gcc_san"

verify_fma_zero() {
    local bin="$1"
    local asm_file="$WORK/$(basename "$bin").s"
    local out_var_file="$WORK/$(basename "$bin").fma"
    objdump -d "$bin" > "$asm_file"
    if [ ! -s "$asm_file" ]; then
        echo "FAIL: empty disassembly from objdump for $bin" >&2
        return 1
    fi
    set +e
    grep -cE '\bv?fn?m(add|sub)' "$asm_file" > "$out_var_file"
    local gstat=$?
    set -e
    if [ "$gstat" -gt 1 ]; then
        echo "FAIL: grep error ($gstat) scanning disassembly for $bin" >&2
        return 1
    fi
    local cnt
    cnt=$(cat "$out_var_file")
    if [ "$cnt" -ne 0 ]; then
        echo "FAIL: FMA instructions detected in $bin ($cnt lines)" >&2
        return 1
    fi
}

verify_fma_zero "$WORK/gcc_o0"
verify_fma_zero "$WORK/gcc_o1"
verify_fma_zero "$WORK/gcc_o2"
verify_fma_zero "$WORK/gcc_o3"
verify_fma_zero "$WORK/gcc_san"

"$WORK/gcc_o0" > "$WORK/out_o0.txt"
"$WORK/gcc_o1" > "$WORK/out_o1.txt"
"$WORK/gcc_o2" > "$WORK/out_o2.txt"
"$WORK/gcc_o3" > "$WORK/out_o3.txt"
"$WORK/gcc_san" > "$WORK/out_san.txt"

"$WORK/gcc_o0" --sabotage > "$WORK/sab_o0.txt"
"$WORK/gcc_o1" --sabotage > "$WORK/sab_o1.txt"
"$WORK/gcc_o2" --sabotage > "$WORK/sab_o2.txt"
"$WORK/gcc_o3" --sabotage > "$WORK/sab_o3.txt"
"$WORK/gcc_san" --sabotage > "$WORK/sab_san.txt"

SHA_O0=$(sha256sum "$WORK/out_o0.txt" | awk '{print $1}')
SHA_O1=$(sha256sum "$WORK/out_o1.txt" | awk '{print $1}')
SHA_O2=$(sha256sum "$WORK/out_o2.txt" | awk '{print $1}')
SHA_O3=$(sha256sum "$WORK/out_o3.txt" | awk '{print $1}')
SHA_SAN=$(sha256sum "$WORK/out_san.txt" | awk '{print $1}')

SHA_SAB_O0=$(sha256sum "$WORK/sab_o0.txt" | awk '{print $1}')
SHA_SAB_O1=$(sha256sum "$WORK/sab_o1.txt" | awk '{print $1}')
SHA_SAB_O2=$(sha256sum "$WORK/sab_o2.txt" | awk '{print $1}')
SHA_SAB_O3=$(sha256sum "$WORK/sab_o3.txt" | awk '{print $1}')
SHA_SAB_SAN=$(sha256sum "$WORK/sab_san.txt" | awk '{print $1}')

if [ "$SHA_O0" != "$SHA_O1" ] || [ "$SHA_O0" != "$SHA_O2" ] || [ "$SHA_O0" != "$SHA_O3" ] || [ "$SHA_O0" != "$SHA_SAN" ]; then
    echo "FAIL: output digest mismatch across -O0 / -O1 / -O2 / -O3 / GCC-O1-UBSan" >&2
    exit 1
fi
if [ "$SHA_SAB_O0" != "$SHA_SAB_O1" ] || [ "$SHA_SAB_O0" != "$SHA_SAB_O2" ] || [ "$SHA_SAB_O0" != "$SHA_SAB_O3" ] || [ "$SHA_SAB_O0" != "$SHA_SAB_SAN" ]; then
    echo "FAIL: sabotage digest mismatch across -O0 / -O1 / -O2 / -O3 / GCC-O1-UBSan" >&2
    exit 1
fi

cat "$WORK/out_o2.txt"
echo ""
cat "$WORK/sab_o2.txt"
echo ""
echo "C99 Compiler Hygiene:"
echo "  GCC: $(gcc --version | head -n 1)"
echo "  FMA=0 (objdump -d FMA lines: O0=0 O1=0 O2=0 O3=0 san=0)"
echo "  -O0 == -O2 (SHA-256: $SHA_O0)"
echo "  -O0 == -O1 == -O2 == -O3 == GCC-O1-UBSan byte-identical (sabotage SHA-256: $SHA_SAB_O0)"
echo "  libm=none (compiled without -lm)"

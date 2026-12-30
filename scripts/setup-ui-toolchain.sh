#!/bin/sh
# Stages Clang's resource headers and wgpu-native include/lib inside the vendored pkg/ui
# package. Blood's native-link confinement only permits C dependencies under the package root,
# so the compiler wrapper (`scripts/ui-clang`) points Clang at these staged copies.
set -eu
root=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
dst="$root/vendor/ui/.toolchain"

clang_bin="${BLOOD_CLANG:-$HOME/.local/clang/usr/bin/clang}"
res=""
if [ -d "$HOME/.local/clang/usr/lib/clang/23/include" ]; then
    res="$HOME/.local/clang/usr/lib/clang/23/include"
elif [ -d "/usr/lib/clang/23/include" ] && [ -f "/usr/lib/clang/23/include/stddef.h" ]; then
    res="/usr/lib/clang/23/include"
else
    LD_LIBRARY_PATH="$HOME/.local/clang/usr/lib:${LD_LIBRARY_PATH:-}" "$clang_bin" --print-resource-dir >/dev/null 2>&1 || true
    res=$(LD_LIBRARY_PATH="$HOME/.local/clang/usr/lib:${LD_LIBRARY_PATH:-}" "$clang_bin" --print-resource-dir 2>/dev/null || true)
    [ -n "$res" ] && res="$res/include"
fi
if [ -z "$res" ] || [ ! -f "$res/stddef.h" ]; then
    echo "setup-ui-toolchain: Clang resource include directory (with stddef.h) not found" >&2
    echo "Set BLOOD_CLANG to an LLVM Clang installation and retry." >&2
    exit 1
fi

wgpu="${WGPU_NATIVE_PREFIX:-$HOME/.local/wgpu-native}"
if [ ! -f "$wgpu/include/webgpu/webgpu.h" ] || [ ! -f "$wgpu/lib/libwgpu_native.so" ]; then
    echo "setup-ui-toolchain: wgpu-native not found under $wgpu" >&2
    echo "Set WGPU_NATIVE_PREFIX to an unpacked wgpu-native v29 prefix and retry." >&2
    exit 1
fi

rm -rf "$dst"
mkdir -p "$dst/clang-resource/include" "$dst/wgpu/include" "$dst/wgpu/lib"
cp -a "$res/." "$dst/clang-resource/include/"
cp -a "$wgpu/include/." "$dst/wgpu/include/"
cp -a "$wgpu/lib/libwgpu_native.so" "$dst/wgpu/lib/"
echo "setup-ui-toolchain: staged Clang resource headers and wgpu-native in $dst"

#!/bin/sh
# Windows build, x64 and ARM64, in MSYS2 (UCRT64 and CLANGARM64, with
# clang++): against MSYS2's own ncurses, linked statically, which draws in
# the Windows console through its win32con driver and has the menu library
# clani's menus need (PDCurses has none). Leaves stage-win/, laid out as
# the other archives with clani.exe at the top; the release workflow zips it.
set -eu
cd "$(dirname "$0")/.."
CXX="${CXX:-clang++}"
nc="$MINGW_PREFIX"
rm -rf stage-win && mkdir -p stage-win
# the sources CMakeLists.txt builds clani from: main, model, view (less
# their test mains), the controller and utilz; src/old is not built.
# <cstdlib> first: noiseattribute.cpp calls rand(), which glibc's headers
# bring in on their own and MinGW's do not
src="src/main.cpp src/widdershins.cpp $(find src/model src/view src/utilz -name '*.cpp' \
  ! -path src/model/main.cpp ! -path src/view/main.cpp | sort)"
$CXX -std=gnu++14 -O2 -Wall -include cstdlib -DNCURSES_STATIC \
  -I"$nc/include/ncursesw" -Iinclude -Iinclude/model -Iinclude/view -Iinclude/utilz \
  $src -static "$nc/lib/libmenuw.a" "$nc/lib/libncursesw.a" -lpthread \
  -o stage-win/clani.exe
strip stage-win/clani.exe
cp PATCHES.md LICENSE README.md stage-win/

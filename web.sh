#!/usr/bin/env bash
set -eu
mkdir -p build/web build/sys game/bin
(cd build && godot --headless --dump-gdextension-interface)
printf '#include <stddef.h>\n' > build/sys/cstddef
printf '#include <stdint.h>\n' > build/sys/cstdint
clang-19 --target=wasm32-unknown-emscripten -ffreestanding -nostdlib -fPIC -O2 -std=c++17 -Ibuild/sys -Ibuild -c native/bootstrap.cpp -o build/core.o
wasm-ld-19 --shared --experimental-pic --no-entry --export=skjald_init build/core.o -o game/bin/skjald.wasm
g++ -std=c++17 -shared -fPIC -O2 -Ibuild native/bootstrap.cpp -o game/bin/skjald.so
godot --headless --path game --import
godot --headless --path game --export-release Web
cp notices/*.txt build/web/
python3 tools/loader.py

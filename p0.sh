#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build/windows game/bin
(cd build && godot --headless --dump-gdextension-interface)
g++ -std=c++17 -Wall -Wextra -Werror -Ibuild native/bootstrap.cpp tests/bootstrap.cpp -o build/test_bootstrap
build/test_bootstrap
echo "PASS native bootstrap"
flags=(-std=c++17 -O2 -Wall -Wextra -Werror -shared -Ibuild native/bootstrap.cpp)
g++ -fPIC "${flags[@]}" -o game/bin/skjald.so
if [[ ${1:-} == windows ]]; then
    x86_64-w64-mingw32-g++-posix -static "${flags[@]}" -o game/bin/skjald.dll
fi
godot --headless --path game --import
for lang in --pt --en; do
    timeout 30 godot --headless --path game -- --smoke "$lang" | tee "build/$lang.log"
    grep -q '^PASS P0' "build/$lang.log"
done
case ${1:-test} in
    windows)
        godot --headless --path game --export-release Windows
        cp notices/*.txt build/windows/
        (cd build/windows && zip -q ../Skjaldborg-Duel.zip Skjaldborg.exe skjald.dll LICENSE.txt COPYRIGHT.txt Cinzel-OFL.txt)
        ;;
    run) godot --path game ;;
    capture) godot --path game --audio-driver Dummy -- --smoke --capture ;;
    test) ;;
    *) exit 64 ;;
esac

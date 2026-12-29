#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
for suite in duel mobility arsenal rivals terrain defense replay equal soak; do
    g++ -std=c++17 -O2 -Wall -Wextra -Werror tests/"$suite".cpp -o build/"$suite"
    build/"$suite"
done
godot --headless --path game --script ../tests/framing.gd
timeout 10 godot --headless --path game --script ../tests/close.gd 2>&1 | tee build/close.log
if grep -Eq 'ERROR|leaked' build/close.log; then exit 1; fi
echo 'PASS exit during active audio'
timeout 20 godot --headless --path game --script ../tests/touch.gd 2>&1 | tee build/touch.log
grep -q '^PASS simultaneous' build/touch.log
if grep -Eq 'ERROR|leaked' build/touch.log; then exit 1; fi

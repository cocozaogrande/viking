#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p build
for suite in duel mobility defense replay equal soak; do
    g++ -std=c++17 -O2 -Wall -Wextra -Werror tests/"$suite".cpp -o build/"$suite"
    build/"$suite"
done
godot --headless --path game --script ../tests/framing.gd

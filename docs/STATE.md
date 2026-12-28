# Resume here

First playable preview at 423d974. Owner removed phase approvals and requested a stop at the first playable Vercel deployment. Stop here for their playtest. P1 remains open.

Godot 4.7.2 and the C++17 duel core run in Chromium via WebGL 2 and WebAssembly. The temporary Vercel deployment expires after one hour. All 13 public files matched local bytes. Never commit a deployment claim URL.

Run ./web.sh with clang-19, wasm-ld-19, G++, Godot and matching web_dlink_nothreads templates, then copy notices/*.txt into build/web and serve with python3 -m http.server 8080 -d build/web. Temporary Cloud setup used source /tmp/env. Native tests run with g++ tests/duel.cpp -o build/duel && build/duel.

Verified first light damage, single hit, parry, charge cancel, and one fixed-input loss at tick 394 (0/60 HP at 30/60/240 render schedules). The native bootstrap and two locale smoke checks passed. Chromium screenshots in evidence show a light hit, pause and resumed axe damage. No physical gamepad or phone test. The Windows P0 ZIP predates gameplay.

Next after feedback, address performance, weapon collision, AI, animation, control mapping and camera limits. P1 lacks a 30-minute soak, latency, framing and GPU proof. No P2 work started.

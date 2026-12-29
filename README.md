# SKJALDBORG

Playable 3D preview with four opponents, four arenas and Hrafnvík exploration. Read [session state](docs/STATE.md) before contributing. The project is in P1.

## Play

[Play in a WebGL 2 browser](https://cocozaogrande.github.io/viking/). The site is published from the root of gh-pages. Build with web.sh and Python 3 before updating this branch. Keep the .nojekyll marker with the static export.

Press C to cycle opponents and V to change difficulty. On a controller use LB and RB. Click the left or right side of either selector to step backward or forward. Veteran is the default.

Use O or controller Y to enter Hrafnvík. Move with WASD, sprint with Shift, jump with Space, turn with arrows or a right mouse drag, talk with E, leave a conversation with Q and challenge with F. On a controller use the sticks, RB, A, X, B and R3. On touch, drag the left stick to its edge to sprint. Drag empty space on the right to turn. Talk to Sigrun, win four distinct fights and return for the prize. Progress is local to the browser or device.

Select an arena by clicking or tapping its card, using arrows or A/D, or pressing the gamepad D-pad. Click Start, press Enter or use the gamepad A button. Pause and select Change arena, press M from pause or results, or use B from these screens to return to the gallery. Switching arenas starts a new duel. Touch checkpoints retain the arena ID.

Extract the Windows ZIP with the DLL and notices together. In PowerShell run `.\Skjaldborg.exe`. Use Enter to start or rematch. Tab changes between Brazilian Portuguese and US English. P pauses. F2 cycles High → Medium → Performance → Ultra → High.

Use WASD relative to the rival. Space jumps in the chosen direction, Q evades, Shift rushes, J cuts, K strikes heavily and L guards or parries. F kicks, G grabs and throws at close range, and R throws one of three spears. Hold Space for height and press it again for a second directional jump. Q redirects once in the air. Chain up to five strikes by buffering light attacks on contact. K can end the string. Both fighters start at 180 HP. Executions were removed. A descending strike gets bonus damage. Feint with Q during the first 14 heavy frames.

On touchscreens start a floating stick on the left. Drag empty space on the right to rotate the camera. Tap the top edge to pause. In the menu or pause screen, tap the bottom left for quality, the center for control layout and opacity, or the right for a 30/60 FPS cap. In Controls, tap any two buttons to swap them.

F3 toggles diagnostics. Comma freezes, period steps once, F6 toggles slow motion, F7 toggles immortality, and F8 resets the duel. The circles show reach, not blade geometry.

## Linux x86-64 development

Use Godot 4.7.2 stable on PATH as godot, Bash, GNU coreutils and G++ with C++17. Run from the repository root.

- `./p0.sh run` builds the native extension, imports the game, checks the bootstrap and starts the duel.
- `./p0.sh windows` also requires zip, MinGW-w64 POSIX G++ and the editor's Windows x86-64 export templates. Output is build/Skjaldborg-Duel.zip.
- `./web.sh && python3 -m http.server 8080 -d build/web` requires clang-19, wasm-ld-19 and Godot's matching web_dlink_nothreads templates. Open http://localhost:8080 with WebGL 2 enabled.
- `./verify.sh` runs the native simulation, camera and shutdown checks after building.
- `godot --path game --audio-driver Dummy --script ../tests/profile.gd` measures frame intervals. Append `-- --low` for Performance.
- `godot --path game --fixed-fps 60 --write-movie /tmp/duel.avi --script ../tests/capture.gd` records a scripted duel. This is offline rendering.

The native C++ duel is in native/duel.h. GDScript handles the Godot scene, inputs, UI, posing, camera, audio and tests. See [credits](docs/CREDITS.md) for provenance.

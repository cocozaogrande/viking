# Issues

No crash or softlock observed during P0 startup checks.

- ENV-01 resolved by delegated selection of Godot 4.7.2. The first export failed before templates were available. After verifying and extracting the matching official templates, the build succeeded. The initial Wine setup lacked zlib1.dll. Supplying the Debian dependency in the test prefix resolved startup.
- ENV-02 open. No physical GPU or native Windows host. Xvfb rejected V-Sync on Linux and Wine could not query the SDR white level. Both captures were readable. Retest on Windows hardware before performance acceptance.

Record revision, device, seed, reproduction, expected and observed behavior, severity, fix and regression test for each runtime issue.

## First playable limitations

- PLACEHOLDER meshes, poses, synthesized impacts and finishers. Held weapons can intersect bodies or leave the frame. Distance checks replace blade sweeps temporarily. Camera collision, 8% framing and cinematic checks remain outstanding.
- Software WebGL was slow during capture. No gameplay FPS claim. Full P1 debug controls, move tuning, assist options, audio and controller mapping remain incomplete.
- A development crash during extension registration was fixed by supplying the return property hint storage. Startup smoke tests exercise registration.

## Second preview

- The first shutdown fix stopped channels but still leaked active AudioStreamPlaybackWAV instances during capture. A test reproduced it by playing all eight channels and requesting window close. The new shutdown waits 240 ms after stopping playback. tests/close.gd and verify.sh check for exit diagnostics.
- Dynamic framing during corner movement, occluder clearance, foot slip, weapon sweeps and off-hand grip remain unverified or incomplete. The shield currently disappears when broken. The four raised decks use circular step boundaries. Thin ledge transitions and fast exchanges can clip.
- The simplified diagnostic overlay reports ranges. Timing and reach checks do not yet implement substep socket tracing, zone wounds or full armor behavior. The provisional finishers share motion. No gamepad hardware or touch device was available for testing.

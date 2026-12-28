# Issues

No crash or softlock observed during P0 startup checks. Gameplay remains untested.

- ENV-01 resolved by delegated selection of Godot 4.7.2. The first export failed before templates were available. After verifying and extracting the matching official templates, the build succeeded. The initial Wine setup lacked zlib1.dll. Supplying the Debian dependency in the test prefix resolved startup.
- ENV-02 open. No physical GPU or native Windows host. Xvfb rejected V-Sync on Linux and Wine could not query the SDR white level. Both captures were readable. Retest on Windows hardware before performance acceptance.

Record revision, device, seed, reproduction, expected and observed behavior, severity, fix and regression test for each runtime issue.

## First playable limitations

- PLACEHOLDER meshes, poses, synthesized impacts and finishers. Held weapons can intersect bodies or leave the frame. Distance checks replace blade sweeps temporarily. Camera collision, 8% framing and cinematic checks remain outstanding.
- Software WebGL was slow during capture. No gameplay FPS claim. Full P1 debug controls, move tuning, assist options, audio and controller mapping remain incomplete.
- A development crash during extension registration was fixed by supplying the return property hint storage. Startup smoke tests exercise registration.

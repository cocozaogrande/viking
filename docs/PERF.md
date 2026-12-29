# Performance evidence

## P0 host inventory

Debian 13.7 x86-64. AMD EPYC 9V74, three visible logical CPUs, cgroup quota 200000/100000 (two CPU equivalents). Memory limit 8589934592 bytes (8 GiB), no swap. Workspace volume 7.9 GiB, 7.5 GiB available at inspection. No /dev/dri, NVIDIA devices or DRM sysfs. VRAM unknown.

Godot 4.7.2.stable.official.ed1daf0bf, G++ 14.2.0, Python 3.12.14, Git and GitHub CLI available. UnrealEditor, clang++, CMake, Ninja, dotnet, Wine and x86_64-w64-mingw32-g++ absent from PATH. No Windows export templates found under /opt/godot or the default user data directory.

## Measurement protocol

Record revision, OS, GPU, driver, preset, resolution, sample count and warmup. At 1920×1080 target 60 FPS with 16.6 ms frame budget, game ≤6 ms, render ≤8 ms and GPU ≤14 ms. Measure overlapping stages independently. Report p50, p95 and p99 frame times and FPS separately. Trace input timestamp through the first displayed animation change.

Profile the duel, 100-fighter battle, village storm and particle-heavy execution separately. Monitor memory over one hour per mode. No runtime samples collected.

## P0 startup scene, revision 1858d48

Fresh git archive, ./p0.sh capture, 1920×1080, Xvfb with Mesa 25.0.7 llvmpipe. The driver rejected the V-Sync request. Timing uses successive frame_post_draw callbacks after 30 warmup frames. The following 180 intervals include CPU scheduling. FPS percentiles rank reciprocal intervals separately, so p95 FPS represents fast frames. This static startup measurement does not establish gameplay throughput or GPU timings.

| Metric | p50 | p95 | p99 |
| --- | ---: | ---: | ---: |
| Frame interval (ms) | 18.644 | 47.249 | 67.220 |
| Instantaneous FPS | 53.60 | 69.72 | 72.83 |

See [log excerpt](evidence/linux.log.txt) and [captured frame](evidence/linux.png). Inspected framing, title and localized status and exit text. No animation or input latency measured in this phase.

## Windows release via Wine, revision 1858d48

Verified official export template archive SHA-256 f298490b8d44d934be425a5a65a51bf15f422428b229a06a6e11d9ffea248011. Ran ./p0.sh windows and extracted the ZIP (SHA-256 88c233d578d216bb9e55d31eae49cfc9e25d39032e701564696920afe6fd377f) to a separate folder. Both executable and DLL are x86-64 PE32+. Ran both locales headlessly under Wine 10, then ran Skjaldborg.exe --audio-driver Dummy -- --smoke --capture under Wine with the same software renderer and sampling method as Linux.

| Metric | p50 | p95 | p99 |
| --- | ---: | ---: | ---: |
| Frame interval (ms) | 18.717 | 46.709 | 51.475 |
| Instantaneous FPS | 53.31 | 66.55 | 67.82 |

[Wine output](evidence/windows-wine.log.txt) and [reviewed frame](evidence/windows-wine.png). The virtual monitor reported no SDR white level. Title and localized text were legible. Native Windows and target GPU testing remain open.

## Duel preview 2

Godot 4.7.2, 1280×720 under Xvfb, Mesa llvmpipe. Scripted 30 warmup + 180 measured frame_post_draw intervals. The High run used feb50d2 and the Performance run used the new preset before packaging 376ca3b. CPU-only samples include scheduling variance. A Windows validation overlapped the end of the High profiling session. Repeat on an isolated target GPU before drawing hardware conclusions. V-Sync was unavailable. Percentiles for FPS are ranked separately from frame times.

| Mode | ms p50 / p95 / p99 | FPS p50 / p95 / p99 |
| --- | --- | --- |
| High | 69.091 / 107.429 / 150.860 | 14.43 / 20.36 / 23.04 |
| Performance | 35.328 / 48.490 / 61.113 | 28.23 / 35.76 / 37.28 |

See [test results](evidence/duel2/tests.txt), [High](evidence/duel2/high.txt), [Performance](evidence/duel2/performance.txt) and [Windows under Wine](evidence/duel2/wine.png). The recorded movie is fixed-step offline footage. It cannot validate 60 FPS or input latency. The replay covers 30 simulated minutes per schedule, with no 30-minute real-time acceptance claim.

## Nordic duel d4798cb

Same Debian software renderer, 800×450, seven views and 84 frame intervals per run in tests/bookmarks.gd. See docs/evidence/norse for raw data. FPS percentiles use sample-wise reciprocal frame time. To assess slow frames read p95 ms, not p95 FPS. Memory is peak process RSS from the separate 45-frame tests/meter.gd workload, not VRAM. First draw includes engine startup on an already imported project, not a cold browser download. These are short wall-clock samples including CPU and software rasterization.

| Pass | p50 ms | p95 ms | p99 ms | p50 FPS | p95 FPS | Peak MiB | First draw ms |
|---|---:|---:|---:|---:|---:|---:|---:|
| NorseBase | 97.74 | 123.10 | 148.08 | 10.23 | 20.40 | 531.26 | 2137.00 |
| Wool2 | 78.17 | 99.53 | 103.33 | 12.79 | 23.30 | 510.99 | 1620.00 |
| Batch4 | 82.98 | 102.50 | 108.48 | 12.05 | 18.85 | 505.99 | 1530.00 |
| Solo4 | 93.07 | 107.89 | 117.09 | 10.74 | 19.56 | 530.96 | 2230.00 |
| SoloLow4 | 34.78 | 45.96 | 57.86 | 28.75 | 46.22 | — | — |

- Wool2 saved 19.6 ms median against the previous costume. The main change was the removal of armor, fur geometry and mantle strips. The resulting silhouette change was requested. Sampled idle primitives fell from 300,360 to 228,912.
- Batch4 grouped deck boards, bands, columns and torches. Keep for 202 instead of 517 sampled draws and 90 ms earlier first draw in this trial. Median time rose 4.8 ms against Wool2. Instance groups cull less precisely. This trial included a fringe and collar revision. No isolated GPU speedup established.
- Solo4 includes new mechanics, animation, cloth spring, touch support and landing effects. Final median improved by 4.67 ms relative to baseline. The baseline and final RSS and startup are close. No reliable cold-load improvement. Desktop high and performance runs were repeated apart from export and browser tests.
- SoloLow4 keeps material maps and restores grading. At 56% internal resolution without sun shadows or parallax, the loss of shadows, fine edges and surface depth is visible. Medium uses 75% and shadows. High enables near relief and full resolution. Ultra adds MSAA and close fire lights. These are manual alternatives. Only High and Performance were profiled again. No isolated on-device GPU measurements.
- ZIP Windows 66,413,618 → 66,424,324 bytes. Web 39,856,005 → 39,866,196 bytes. Uncompressed web export includes 44,078,870 bytes of engine side module, 1,508,095 bytes of main WebAssembly, 14,089 bytes of native gameplay, 28,516,516 bytes of packed resources and 2,859,484 bytes of JS loader. A Chromium screenshot of the public menu was obtained after 32.4 seconds including a deliberate 20 second delay and concurrent jobs. This is not a boot benchmark.
- WebGL and Wine ran through software rendering. No temperature trend, on-device input latency, sustained mobile frame floor or 1080p hardware claim. See NORSE.md for gaps.


## Hrafnvík

Native OpenGL, Mesa llvmpipe CPU renderer, 1024×576. Use godot --path game --resolution 1024x576 --audio-driver Dummy --script ../tests/world.gd in a graphical session. Tests include simulated victory callbacks to check rewards independently of fighting ability.

| Scene | Before draws / primitives | After draws / primitives | Decision |
| --- | --- | --- | --- |
| Menu | 236 / 241966 | 54 / 656 | Hide underlying arena while covered |
| Town spawn | 409 / 326267 | 242 / 203953 | Share mesh resources, cull distant residents behind buildings, use contact shadows on residents. Final count includes name labels |
| Quay | 154 / 122975 | 123 / 96503 | Same changes. NPCs lose directional shadows during exploration |
| Town duel | 219 / 182342 | 219 / 182342 | Keep full fighter shadows |

Single 800×450 duel sample with tests/meter.gd, previous release to current. First draw 3456 to 2325 ms, 45 ticks including startup and teardown 9.89 to 8.88 s, peak RSS 506256 to 522220 KiB. Per-frame geometry increased from 235002 to 238726 primitives. Browser pack 29243552 to 29271132 bytes. These measurements cannot establish physical-device FPS or thermal behavior.

The 10000 mirrored controller trials yielded 5806 Eirik wins and 4194 Torvald wins. A different randomized input stress test heavily favored Torvald at 7924 wins with zero timeouts or invariant errors. Against repeating light attacks and rush, bots won 26, 268, 346 and 354 of 400 trials per tier. These policies do not model human players. Replay hashes matched at 30/60/240 Hz. Static framing passed 500/500 and terrain checks covered 723600 steps.

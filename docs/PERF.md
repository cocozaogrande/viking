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

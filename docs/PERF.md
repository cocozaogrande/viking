# Performance evidence

## P0 host inventory

Debian 13.7 x86-64. AMD EPYC 9V74, three visible logical CPUs, cgroup quota 200000/100000 (two CPU equivalents). Memory limit 8589934592 bytes (8 GiB), no swap. Workspace volume 7.9 GiB, 7.5 GiB available at inspection. No /dev/dri, NVIDIA devices or DRM sysfs. VRAM unknown.

Godot 4.7.2.stable.official.ed1daf0bf, G++ 14.2.0, Python 3.12.14, Git and GitHub CLI available. UnrealEditor, clang++, CMake, Ninja, dotnet, Wine and x86_64-w64-mingw32-g++ absent from PATH. No Windows export templates found under /opt/godot or the default user data directory.

## Measurement protocol

Record revision, OS, GPU, driver, preset, resolution, sample count and warmup. At 1920×1080 target 60 FPS with 16.6 ms frame budget, game ≤6 ms, render ≤8 ms and GPU ≤14 ms. Measure overlapping stages independently. Report p50, p95 and p99 frame times and FPS separately. Trace input timestamp through the first displayed animation change.

Profile the duel, 100-fighter battle, village storm and particle-heavy execution separately. Monitor memory over one hour per mode. No runtime samples collected.

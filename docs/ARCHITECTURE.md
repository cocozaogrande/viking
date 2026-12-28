# Runtime contracts (proposed)

Core owns the 60 Hz clock, stable entity IDs, seeded random streams and replay version. A replay records seed, tuning revision and tick-indexed commands. Compare canonical state hashes at 30, 60 and 240 render FPS. Keep presentation time outside simulation state.

1. Input samples remappable devices, tracks glyph changes and buffers eight ticks. Latch camera yaw on stick departure until neutral or a direction change above 30 degrees.
2. AI consumes delayed perception snapshots and emits the same command format. Never expose pending player inputs.
3. Motion proposes displacement. Combat validates state transitions, gathers substep blade contacts, deduplicates swing/target pairs and resolves trades from one snapshot before committing damage.
4. Battle manages formation slots, attack tokens and simulation tiers. World streams cells. Quest consumes durable events. Save writes versioned snapshots to a temporary file, verifies integrity and preserves the previous valid slot during atomic replacement.
5. Animation, Camera, Audio and UI consume snapshots and events through interfaces. Freeze actor clocks and shake phase during hit stop while input and UI advance. Debug observes the same data and records decisions.

No direct dependencies between feature modules. Validate tuning tables before swapping revisions at tick boundaries. Pin revisions during replay. Keep localization keys separate from device glyphs.

## Camera validation

Project fighter bounds after collision correction and before rendering. Record safe-rectangle violations per tick, minimum terrain clearance, mode, shoulder, target distance and seed. Exercise 500 placements including walls, slopes and corners. Track the 8% margin every tick and report all misses even if aggregate framing reaches 99%. Require zero terrain clips.

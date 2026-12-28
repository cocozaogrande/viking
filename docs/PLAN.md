# Dependency graph

Per D005, phase transitions no longer need approval. Stop at the first playable preview for review. Preserve raw logs, captures, hardware, build revision and reproducible commands for each review.

| Phase | Work in dependency order | Exit evidence |
| --- | --- | --- |
| P0 | Environment and documents → engine approval → empty project → tests and Windows export → launch | Test output, executable identity, startup capture and profile |
| P1 | Clock and inputs → movement and camera → combat and AI → duel arena, executions, sound and debug → playtest | Eirik vs Torvald, 30 min crash-free, 1080p60, latency, framing, replay and reviewed footage. Stop for approval |
| P2 | Weapon data → roster and difficulties → training, tutorial, effects and audio | Animation review per move, 9×9 matchups, bot results and fresh player tutorial |
| P3 | Allies and orders → shield wall and crowd tiers → researched Stamford Bridge | Orders, promotion continuity, 100 visible fighters and complete battle |
| P4 | Village, saves and streaming → region, travel and recruitment | Interrupted writes, storm profile, traversal and persistence |
| P5 | Research → remaining eight battles, bosses, quests and modes | Scenario, checkpoint, quest and mode tests |
| P6 | Performance, accessibility, balance, menus and installer | Clean Windows install, device and accessibility checks, one-hour soak per mode |

Online work requires separate approval after P6. No gate closes with a crash, softlock or major defect.

## Regression suite to build

- Unit checks for damage zones, armor, posture, stamina, cancels, illegal transitions, saves and quest flags.
- Script execution clearance, simultaneous death, interrupted grabs, target loss, pauses, focus changes, controller removal and terrain edges.
- Accelerate 10,000 seeded duels. Record stuck actors, bounds, crashes, softlocks, strings over five hits and equal-AI win rates outside 40–60%. Investigate outliers.
- Review contacts and intermediate poses. Measure planted foot drift below 3 cm on flat ground. Add a regression for every fix.

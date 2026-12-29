# Resume here

Source 6111bfd, GitHub Pages 9e8158c. Four 24 m arenas, four opponent kits, four difficulty levels and the Hrafnvík outdoor town slice. See README controls. The twelve residents reuse the four combat styles. Combat moves to the town square and returns to the previous position. The local hrafn.cfg stores awards, quest, position and camera yaw. Silver is a score for now. No interiors, trading economy or simultaneous crowd fights. Next verify WebGL on real phones, review AI by matchup and tune street collision and distant character transitions. No new Windows package in this update.

## Previous arenas release

Current source 8c91a51. Public site https://cocozaogrande.github.io/viking/ uses the gh-pages branch, deployment 220205a. Public hosting has no scheduled expiration. Publish future web exports there. The Vercel CLI had no signed-in session.

The gallery, loading, touch editor, HUD, pause and result screens share the new palette and crest. The existing fjord and three additional arenas share 8 m combat bounds with distinct 2 to 4 platform configurations read from native/duel.h. Velas Negras uses a wet deck and rain, Bosque do Sol has tree trunks, leaf litter and falling leaves, and Passo de Gelo has snow cover, basalt and snowfall. The horizon including the distant vessel is painted, not physical. Props beyond the playable boundary have no collision. Existing wind and water audio remains shared. tests/screens.gd requires a real render target and a writable absolute output directory after --. It switches all four arenas, checks spear damage, and captures the gallery, overlays and a loss. See docs/evidence/arenas. No hardware FPS claim.

## Earlier Nordic duel

Current playable duel d4798cb. See NORSE.md, PERF.md and evidence/norse. Use the revised README controls. Changes include new clothes and hair, air control, a second leap, five-hit routes, kicks, paired throws, spears, higher HP and removal of executions. WebGL 2 ran on a temporary Vercel deployment using Chromium touch emulation. Windows ran via Wine. The claim URL must remain private and outside Git. A Godot headless touch regression is included in verify.sh. A new session may need to reprovision Godot templates, compilers and virtual display.

P1 is open. Next priorities are a real phone and Windows GPU run, visual and collision review of the paired animations, motion capture acquisition with recorded licensing, matching UI art, better face and hair geometry, and combat balance against a novice. Further gaps are in NORSE.md. The owner wants a fresh Vercel preview at the end of each request and shorter iteration cycles.

## Previous rendering pass

Rendering study e6cba2f on main. Read RENDERING.md for the pipeline, image review, known gaps and measurements. Seven before and after shots, diagnostic sheets, software browser run, Wine screenshot and test output in docs/evidence/film. Full comparison clips and per-layer captures are in the Cloud workspace. Use ./web.sh and ./p0.sh windows with the matching Godot templates, then ./verify.sh. The public preview is temporary. Never commit its private claim URL.

This pass changed the appearance of the existing duel. It did not complete P1. Test 1080p on a real Windows GPU next, profile the material and shadow cost, improve face, hair and cloth motion, and review camera and input latency before the remaining gates.

## Earlier playable build

Second playable duel, revision 12f6c30. The owner requested faster movement, jumps, more convincing original fighters and varied audio. No further phase approvals are required. P1 remains open under the evidence gates.

Run instructions in README.md. Tested 376ca3b on Chromium against the public Vercel preview and Windows x86-64 via Wine. After that run, shortened the bilingual pause hint in 12f6c30. Verified both localized panels and reran the test suite. The deployment is temporary and the private claim URL must stay outside the repository. Cloud build tools were staged via /tmp/env and may need reprovisioning.

Implemented the fjord duel, raised decks, directional leaps, air strikes, faster sidesteps, rush, blocks, timed parry, perfect evasion, shield damage, three-hit routes, fury finishers, four rendering presets and diagnostics. See docs/evidence/duel2 for screenshots, tests and frame timings. Earlier P0 and first preview evidence is historical.

Still needed before claiming P1 are target GPU and Windows profiling, a real-time half-hour playtest, end-to-end input latency and clipping checks, full socket-based collisions, animation QA and refinement of the temporary rig, execution and audio mix. Read BUGS.md. The replay test simulates half an hour in accelerated time. Do not treat that as real-time stability validation.

P2–P6 including complete weapon and roster content, parties, historical battles, world, quests, remaining modes and installer are outstanding. Keep the owner's scope and priorities in DESIGN.md and PLAN.md.

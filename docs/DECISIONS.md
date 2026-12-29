# Decision log

- D001. The remote was empty on initial clone. Start on main with engine-independent planning documents. Keep generated exports outside source control.
- D002. UE5 setup exceeds available disk and no GPU device is exposed. Propose the preinstalled stable Godot 4.7.2 with C++ via GDExtension and Windows export. Await owner approval before adopting it. Engine-specific systems will need equivalent implementations.
- D003. Keep the strict safe margin and sub-100 ms response as design goals. Report exact measurements alongside Appendix F thresholds. Separate software-rendered smoke tests from hardware performance acceptance.
- D004. The owner delegated engine selection. Adopt Godot 4.7.2 with the native GDExtension C interface from C++17. Use GDScript for scene wiring and the smoke harness. Start with the Compatibility renderer for software smoke tests. Revisit renderer choice with actual 3D profiling.
- D005. Owner superseded per-phase approvals with a first-playable preview stop. Keep all evidence requirements. Use a temporary Vercel deployment for this review.
- D006. Keep combat in C++ compiled for native and web. The preview wires inputs, rendering, provisional camera and audio in GDScript. Migrate runtime systems to C++ as specified. Preview uses simplified gamepad mappings and a 1280×720 logical canvas.

- D007. The owner requested faster play, more human proportions and differentiated SFX after testing the first preview. Adopt an original cel-shaded Viking style. The supplied image guided contrast, posture and intensity only. No franchise art included.
- D008. Test 5.88 m/s free combat motion, a 19-frame charge, shorter recovery and a 1.296 m directional jump. Move dodge to Q and jump to Space. Keep Q for early heavy feints. Compare feel and latency with the previous version before final tuning.
- D009. The first asymmetric soak showed a large Torvald advantage. Mirroring the controller produced a result within the 60/40 band. Retain both tests. The asymmetric bot has poorer defense and different choices and does not represent an equal-AI comparison.
- D010. Performance mode reduces internal 3D resolution to 56% on each axis and disables sun shadows. Retain native canvas text. Keep High as default pending hardware profiling.

## Rendering study

Keep the Compatibility renderer to ship the same scene on WebGL 2 and Windows. Retain MSAA only on Ultra after the default trial more than doubled software-rendered median frame time. Preserve every C++ combat rule. Restrict displaced terrain to the shore outside playable positions. Use the existing painted panorama for the horizon and add an overcast command line variation for lighting review. Use an adapted CC0 face and licensed material measurements. Keep the procedural rig marked PLACEHOLDER until an animation and anatomy pass. See RENDERING.md for trials and limits.

## Nordic duel revision

Latest explicit movement and combat requests supersede earlier grounded-only and execution requirements for this preview. A held jump reaches 2.5 m and a second press redirects in the air. Retain an eight-frame action buffer. Increase both health pools to 180. Replace the execution command with a front kick and add grab and three spears. Match tuning after the health change used mirrored controllers. Increasing sword light/heavy damage from 10/22 to 13/26 brought Eirik from 2,217 wins in 10,000 to 4,770 in 10,000 after the impulse changes. The simple stress driver remains weak against the axe and does not use the new arsenal.

## Hrafnvík slice

Use a contiguous outdoor town with a central sparring circle. Reuse the deterministic duel simulation on challenge, keep the exploration position separate, and resume there from the result screen. Store first wins as a bit mask to prevent repeated payouts. New meshes, architecture and dialogue are authored in this repository using the existing licensed surface set. Veteran is the initial tier. Attack selection, timing, defense and style vary by tier and opponent. The newer request for exploration takes priority over the original phase sequence.

# Rendering study

## Inventory before editing (ff83d11)

Godot 4.7.2, Compatibility OpenGL 3 on Linux/Windows, WebGL 2 in the single-threaded browser export. Two scenes. boot.tscn uses canvas labels and fjord.svg for startup tests. duel.tscn generates all 3D assets in stage.gd and warrior.gd. The menu, controls and portraits are CanvasItems. The game uses metres. Arena radius 9.35 m, combat radius 8 m, four wooden decks radius 1.6 m at elevations 0.52–0.86 m. Characters are about 1.8 and 2 m tall. No explorable buildings, trees or doors. The village, distant cliffs and canopy are painted on the sky. No physics navigation mesh. Both agents use the same analytic C++ floor and perimeter.

One directional light at -42° with 1024 orthographic shadows, constant blue ambient and shader panorama. No local lights, probes, fog, grade, physical camera or post stack. Default linear tonemapper. 2× MSAA only at Ultra. The shader in warrior.gd draws every body surface unlit with a three-band ramp. Other materials are vertex-tinted transparent ribbons, flat unlit sparks and fire, transparent contact discs, default StandardMaterial3D rocks, post, bowl, deck support and grass colours, procedural wood.gdshader and ground.gdshader. Ground uses four samples of value noise and sets wetness as metallic.

## BASELINE defects ranked by impact

1. Face and mid. Eyeballs project from the face, flat wedges form hair and beard, and the nose is a cone. Cloth, fur, sword and skin have the same light response. The waterline is sharp behind the head.
2. Soil and motion. The uniform polygonal shadow disc follows the pelvis, sometimes missing the feet. Coplanar ground has no gravel relief and metallic puddles look like foil.
3. Shade. The large featureless dark cylinder consumes most of the shot. Braces end in the air, edge strips look painted on, every board is perfectly square.
4. Wide. Repeated angular stones form a perfect ring, grass is isolated pyramids, the distant painting is sharper than the geometry. Fire has opaque triangular edges.
5. Rim. Constant sky fill and independent character light direction flatten the backlight. The painted lake does not move. Motion also reveals stair-stepping on blade edges and abrupt changes at shading thresholds.

The first capture pass uses the unmodified game and an external SceneTree harness. See tests/bookmarks.gd for transforms. For web compatibility the upgrade path for deferred features is a separate desktop Forward+ configuration with GPU profiling before adoption. This study keeps Compatibility.

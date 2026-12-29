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

## Review after implementation

Camera and exposure were fixed within each run. The comparison movie uses consecutive engine frames sampled at 20 Hz of simulation, 24 frames per view. It is silent. Six views hold a stationary pose with animated air and water. The last runs a charge and chained sword attacks. This is offline playback, not evidence of sustained real-time performance.

The following photographic references establish material and light targets. Exposure, subject and lens do not exactly match these renders. See [Lakeside Sunrise](https://polyhaven.com/a/lakeside_sunrise), [Coastal Rocks](https://polyhaven.com/a/coastal_rocks), [Rocky Ridge](https://polyhaven.com/a/rocky_ridge), [Ingwe Beach Dusk](https://polyhaven.com/a/ingwe_beach_dusk), [Fouriesburg Mountain Cloudy](https://polyhaven.com/a/fouriesburg_mountain_cloudy) and a [studio portrait](https://images.unsplash.com/photo-1500648767791-00dcc994a43e?w=600).

| View | Reference and revision | Residual |
|---|---|---|
| Wide | Lakeside Sunrise. Added a wind-driven lake, damp shoreline and varying grass in place of evenly spaced boulders. | Distant buildings and forest still lack parallax. The lake meets painted water at a visible seam. |
| Mid | Rocky Ridge. Changed steel highlights, contact shading, ambient colour and collar silhouette. | Saturated team trim, joint seams and rigid garment shapes remain visible. |
| Face | Portrait. Replaced the cone nose and projecting eyes, varied cheek, orbit and lip roughness, narrowed brow gap and softened the distant panorama. | Fixed pupils, beard density, hairline, beard cards and skin scattering are still unconvincing. A rigged scan with expression and groom work is the highest priority. |
| Soil | Coastal Rocks. Changed soil relief, glints, wetness and single disc shadow. | Flat fighting plane and sparse stones, very dark footprint contact and occasional aliasing. |
| Rim | Ingwe Beach Dusk. Aligned sun with bright sky, reduced exposure after the first ACES run. | Some wet spots still clip. No physical bloom or shafts. |
| Shade | Fouriesburg. Used skylight, damp oak, stave posts and worn bands. | Deck edges still square, identical round layouts, overly dark hoops. |
| Motion | Rocky Ridge and Lakeside Sunrise. Checked charge, contact, recovery and trailing cloth. | Thin blade and hair edges crawl, translucent ribbon remains geometric. No clear multi-frame ghost or LOD transition in this short sequence. Longer pans and target GPU review needed. |

## Scope and limits

- Terrain is scaled to this existing island. tools/fields.py bakes seeded periodic fields and 42 water and talus iterations. The render displacement is masked through 8.07 m. The shared C++ navigation boundary is 8 m and remains analytic. tests/terrain.cpp samples movement and jump clearance on the analytic floor. It does not prove that every detail mesh clears all poses.
- Albedo samplers use source_color. Height, normal and mask samplers are data. PBR coverage and texel density vary. The ground uses near relief and a second rotated layer. Rock uses triplanar mapping. Cloth uses rim response. Character detail normals are approximate. Texture AO and soft projected contact masks cannot replace GTAO and geometry-aware contact shadows. No full SSS, anisotropic groom or per-surface displacement.
- Sky radiance supplies ambient and specular fill. The panorama has procedural haze, cloud cover and two lighting states. Clouds are static. The sky is not a spectral atmosphere. There is no bounced GI, probe volume, SSR or shadowing of the arena by clouds. The sun uses two cascades and a requested 0.53 degree angular size. Actual PCSS support is limited by this backend.
- Wind drives reeds, selected garment and hair vertices, torch shape, waves and ambience. The grass responds to smoothed actor positions. No cloth collision solver, live trees, water refraction, depth-based foam or fully advected dust. Foot impressions are pooled, translucent and restricted to soil. Original hit sparks, sword trail, inertia and idle breathing remain. No new impact dust or geometry-soft particle pass.
- Compatibility height fog adds perspective. Additive fire opts out to prevent lit billboard rectangles. No froxels, volumetric shadows, temporal reprojection, per-object motion blur, velocity buffer, TAA or physical exposure. ACES is requested in Environment. The canvas pass below the HUD adds restrained grading, grain and corner falloff. Close views soften only the panoramic background using mip levels. This does not simulate lens DOF. No HDR post chain, LUT stack or chromatic aberration.
- Run from the repository with Godot and the compiled native extension. Use `godot --path game -- --overcast` for the second setup. Use `godot --path game --resolution 800x450 --audio-driver Dummy --script ../tests/bookmarks.gd -- /tmp/views clips` and substitute inspect.gd for diagnostics. Inspection shows albedo, roughness, view normals, material AO and sky-only fill for the main surfaces. Water, flames and sky are outside the mask passes. Sky fill is not GI. The backend offers no velocity output to inspect.
- F2 cycles High (full, relief, grade), Medium (75%, shadows), Performance (56%, no sun shadows), Ultra (full, 2x MSAA, nearby shadowed torch lights). The two lower presets skip relief and the canvas grade. For feature parity evaluate Forward+ on a Vulkan or D3D12 Windows test machine, with a separate Compatibility build for browsers. Validate GPU timings, motion vectors on animated vertices and colour calibration there before migrating.

## Measurements

Each row uses 84 wall-clock intervals between post-draw callbacks at 800×450 on software Mesa llvmpipe, after four warmup frames per view. Rows are cumulative. Median differences are noisy estimates for the entire layer including interactions and CPU scheduling, not isolated GPU timer queries. The rejected MSAA run is compared to baseline, as is terrain. Presets and overcast compare to High. Use the dedicated HIGH2 timings instead of the FINAL movie capture, which overlapped exports. No claim of 1080p performance or 60 FPS.

| Run | Change | p50 ms | p95 ms | p99 ms | Median delta ms |
|---|---|---:|---:|---:|---:|
| BASELINE | Original | 30.2 | 39.8 | 43.8 | — |
| 01 | 2x MSAA trial (rejected as default) | 80.2 | 139.8 | 175.8 | +50.0 |
| 02b | Terrain and scatter | 35.7 | 47.2 | 52.3 | +5.5 |
| 03d | Materials and heads | 64.0 | 99.0 | 113.7 | +28.3 |
| 04b | Sky fill and sun | 69.2 | 95.7 | 105.3 | +5.1 |
| 05 | Shadows and contact | 84.4 | 101.0 | 111.8 | +15.3 |
| 06c | Wind, lake and fire | 87.2 | 101.4 | 106.7 | +2.7 |
| 07b | Fog | 87.1 | 108.5 | 120.4 | -0.0 |
| 08b | ACES and grade | 93.9 | 107.5 | 186.0 | +6.8 |
| 09 | Hair and footprint pool | 98.4 | 112.7 | 122.8 | +4.5 |
| HIGH2 | Final with portrait filtering | 93.7 | 130.7 | 144.5 | -4.7 |
| LOW | Performance preset | 35.4 | 43.4 | 49.1 | -58.3 |
| CLOUD2 | Overcast high | 88.7 | 112.5 | 120.0 | -5.0 |

Local browser export verified in Chromium with input, pause and resume. All 14 public preview files were downloaded and matched to the tested export byte for byte. The Windows executable ran via Wine with dummy audio. The first gameplay screenshot contained a black region while another window shared the virtual display. This was absent in the isolated retest. Wine warned that it could not query the monitor SDR white level. The debug material sheet was taken before final portrait refinement, with rows ordered albedo, roughness, normal, AO and sky fill.

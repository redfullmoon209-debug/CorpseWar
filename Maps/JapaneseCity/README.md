# Corpse War — Japanese City 500

Original procedural environment reconstructed from the supplied reference image using the verified source generator (seed 14729). A 500 × 500 unit Godot 4 map, with X/Z bounds -250 to +250. Contains 26 map chunks, 5 reusable prop prefabs, 68 texture files, 840,553 map triangles and 408 approximate static collision shapes.

## Scene resources
- `res://Maps/JapaneseCity/JapaneseCity500_Web.tscn`: Compatibility / web scene (recommended for the current Corpse War project).
- `res://Maps/JapaneseCity/JapaneseCity500.tscn`: cinematic desktop scene (Forward+ recommended).
- `Chunks/`, `Prefabs/`, `Textures/`: keep all glTF, BIN and texture files together.
- `manifest.json`: map statistics, landmarks and geometry bounds.

The origin is the central intersection; `Landmarks/Crossroads` is a neutral spawn reference. Instance one scene in an existing level; do not instance both. If the parent world provides a sun or WorldEnvironment, disable the duplicate Atmosphere nodes. Collision uses layer 1. Existing Corpse War movement is custom Node3D-based; it must use the level's collision/floor information before this is a playable map. No gameplay systems, UI, character, camera, NPC or monsters are included. No existing map is replaced.

The source generator is in `tools/japanese_city_source/build_city.py`. To regenerate, use Python, NumPy, SciPy, Pillow and Noto Sans CJK Bold installed at the path specified in the script. Run from an isolated copy because it overwrites generated files. Some generated texture and mesh bytes may differ between dependency versions; the manifest and scene files match the original package.

## Production limitations
This is real modular 3D geometry, not a static image or final certified AAA asset. Procedural models and textures still require visual polish. Interiors are mainly solid exterior cores, collision is approximate, and there is no navigation mesh or streaming/LOD system. Web performance and interactive movement require separate testing. The desktop scene enables effects not supported by Compatibility. This import does not change the default game scene or create a new map-entry menu.

## Reference-matching overcast pass
The overcast sky shader, height fog, cool low-energy lighting, rain-weathering shader and junction street dressing are applied to both scenes. The street module adds a stationary damaged bus, four traffic signals, barriers, guardrails, storefront bands and debris; new major props have collision proxies. Glass fracture shading supplements original broken-pane meshes, not traversable interiors. Reflections use sky radiance; full scene reflections and volumetric fog require a suitable desktop renderer. No character, NPC, combat, UI or camera changes. Visual parity with the reference and device FPS require interactive validation.

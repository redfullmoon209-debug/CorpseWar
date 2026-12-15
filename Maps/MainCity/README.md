# Main City ground — OWNER APPROVED AND LOCKED
- Approved source layout: commit b5fd63ef2e3653ae4adcdd1d481584e188f1dd22. No height, shape, extent, tile position, safe zone, or spawn changes without explicit owner authorization.
- 500 x 500 m playable area, plaza radius 20 m and random spawn radius 18 m, districts +3 m, extended west market, horizon 1,500 x 1,500 m. No NPCs, buildings, trees, or mobs added at this stage.
- Release CI runs tools/bake_main_city_ground.gd after asset import, saving compressed .res resources: a single walkable ArrayMesh (terrain + original stone surface), a single continuous terrain collision, and a separate single noncolliding horizon ArrayMesh. Runtime uses those prebaked resources. Source/editor fallback generates identical meshes if files are absent.
- Source geometry formulas and original uploaded models remain intact; previous independently editable nodes are preserved in the approval commit above. The stone surface retains its original texture. Neutral city_tint, forest_tint, horizon_tint shader parameters allow later recolor without changing geometry.
- Legacy GM combat field remains separate; shop travel remains paused until services are placed. Add future decoration in separate nodes without modifying locked ground.
- Static node/draw-call counts are reduced; triangle count remains unchanged. Browser frame rate and actual visual parity still require live testing.

## Safe city architecture — editable owner review
- Separate scene layer `SafeCityDressingReview`: north five preview portal frames; east weapon/armor/potion/crafting shop buildings; west enlarged market with storage, hall, trade warehouse and stalls; south guild hall, lounge and benches; perimeter wall openings, lanterns and uploaded stone accents.
- Building exteriors are newly generated procedural geometry, not imported commercial buildings. Portal inserts are visual placeholders only. No NPCs, mobs or functional portal/services added. Central spawn disk and four main spokes are kept open.
- Uploaded CommonTree, flowering bush and fern assets remain in IndependentVegetation, with original leaf materials available for later wind. Effects and portal inserts remain separately editable. Forest and distant horizon are unchanged.
- Structure geometry remains unmerged until user approval; physical shapes plus movement constraints protect building footprints. No permanent modification of locked terrain. Later merge static architecture by material, preserving independent vegetation/effects and source layout.

## Owner revision: fortification only
- Owner rejected the house/shop/hall/stall design. Removed those buildings, preview warp frames and benches from the active scene; prior revision is preserved at 752a2eac9f5819358db9f055f3c78e1c4d6e4683.
- Locked terrain unchanged. New 80 curved quarantine-wall spans plus four open gateway modules follow the irregular safe-city outline; layered battered concrete, armored panels, parapets, weathering shader, warning stripes and warm emissive fixtures. Passage remains open. Each span is editable; detail geometry batched only within its own module. No permanent perimeter merge before owner approval.
- Original separate vegetation remains; no changes outside the safe zone. This is procedural art, not externally sourced AAA assets; aesthetic and mobile FPS require visual review.

## Survivor architecture review — owner prompt, Godot implementation
- Source kit `survivor_structure_kit.gd` adds 8 watchtowers, 4 off-road quarantine checkpoints, four open salvage market shelters, reinforced storage, armory and medical bunkers, repair shelter, transit shelters, guild command and assembly shelter. No residential buildings, NPCs, monsters or functional warp/shop interiors. Four gates and the central plaza remain open.
- Accessible low east service catwalk uses an independent walking-height overlay and two ramps; existing terrain meshes, shape and collision unchanged. Watchtower ladders and sealed bunker doors are decorative, not enterable in this review.
- Four rusted unbranded vehicle models near the outside perimeter reuse original JapaneseCity vehicle kit without altering that map. 22 distant damaged skyline modules beyond the playable boundary have no collision and remain a separate layer, not merged with LockedForbiddenHorizon. Forest otherwise unchanged.
- Bunker vines are independent animated meshes; original vegetation remains separate. Material shader supports neutral seasonal_tint/wetness hooks; no seasonal scheduler. Static modules stay editable, batched by material within a module only. Compatibility/Web renderer retains existing fog/sky; true UE5 volumetric god rays are not implemented. Visual AAA quality and actual device performance require review.

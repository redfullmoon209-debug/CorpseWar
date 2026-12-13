Corpse War - FreeSet

Keep FreeSet_Male.glb and FreeSet_Female.glb beside Textures/. Both GLBs use external Striker textures by default.
All four class textures are shared by Male and Female (identical source atlas bytes).
Godot: use a per-character StandardMaterial3D override, set albedo_texture to the desired class BaseColor, use Shared_Normal as normal_texture, and the matching MetalRough texture for metallic (blue) and roughness (green). The source normal strength is 0.57. Do not apply the material to the body/head.
Male has an optional Mask mesh; hide it for no-mask starter fashion. Female has no mask in source.
Body/head mesh removed; skeleton retained for skin binding. Retarget or bind to the actual game skeleton only after checking rest transforms and bone names. Source skeletons differ in bone count.
All retained binary buffer views verified byte-identical. No Blender or Godot visual/animation test performed.


Four recolored mask GLBs added using the same source mesh, UV, rig, weights and bind data. For Ranger, orange/brown matches the existing outfit texture. Hide the existing optional male Mask mesh before displaying one of these masks. Female fit and game animation still require validation; this commit adds assets only.

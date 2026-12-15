extends Node3D
# Visual-only environment upgrade. No gameplay, collision, camera or NPCs.
const WEATHER = preload("res://Maps/JapaneseCity/city_weathered_surface.gdshader")
var material_cache: Dictionary = {}

func _ready() -> void:
	var geometry := get_node_or_null("Geometry")
	if geometry != null:
		_polish_geometry(geometry)
	_add_roadside_grass()

func _polish_geometry(node: Node) -> void:
	if node is MeshInstance3D:
		var instance := node as MeshInstance3D
		if instance.mesh != null:
			for index in range(instance.mesh.get_surface_count()):
				var original := instance.get_active_material(index) as StandardMaterial3D
				if original == null:
					continue
				var key := original.resource_name.to_lower()
				var kind := -1
				if key == "asphalt":
					kind = 0
				elif key in ["concrete","dark_concrete","sidewalk"]:
					kind = 1
				elif key == "glass":
					kind = 2
				if kind >= 0 and original.albedo_texture != null and original.normal_texture != null and original.roughness_texture != null:
					if not material_cache.has(key):
						var material := ShaderMaterial.new()
						material.shader = WEATHER
						material.set_shader_parameter("surface_kind",kind)
						material.set_shader_parameter("base_tex",original.albedo_texture)
						material.set_shader_parameter("normal_tex",original.normal_texture)
						material.set_shader_parameter("orm_tex",original.roughness_texture)
						material_cache[key] = material
					instance.set_surface_override_material(index,material_cache[key])
				elif key in ["puddle","water","warm_glass","lantern"]:
					if not material_cache.has(key):
						var polished := original.duplicate() as StandardMaterial3D
						if key in ["puddle","water"]:
							polished.metallic = 0.0
							polished.roughness = 0.11 if key == "puddle" else 0.20
							polished.metallic_specular = 0.62
						else:
							polished.emission_enabled = true
							polished.emission = Color(1.0,0.43,0.15)
							polished.emission_energy_multiplier = 0.65 if key == "warm_glass" else 1.15
						material_cache[key] = polished
					instance.set_surface_override_material(index,material_cache[key])
	for child in node.get_children():
		_polish_geometry(child)

func _grass_mesh() -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = 75043
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(9):
		var angle := rng.randf_range(0.0,TAU)
		var side := Vector3(cos(angle),0,sin(angle))
		var base := Vector3(rng.randf_range(-0.15,0.15),0,rng.randf_range(-0.15,0.15))
		var height := rng.randf_range(0.19,0.43)
		var width := rng.randf_range(0.018,0.036)
		var middle := base + Vector3.UP*height*0.60 + side*0.045
		var tip := base + Vector3.UP*height + side*rng.randf_range(0.08,0.19)
		var color := Color("#526238").lerp(Color("#a39859"),rng.randf_range(0.0,0.72))
		var points := [base-side*width,base+side*width,middle+side*width*0.55,base-side*width,middle+side*width*0.55,middle-side*width*0.55,middle-side*width*0.55,middle+side*width*0.55,tip]
		for point in points:
			st.set_color(color.darkened(0.22) if point.y < 0.03 else color)
			st.add_vertex(point)
	st.generate_normals()
	return st.commit()

func _add_roadside_grass() -> void:
	var grass := _grass_mesh()
	var material := StandardMaterial3D.new()
	material.vertex_color_use_as_albedo = true
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 0.95
	material.backlight_enabled = true
	material.backlight = Color(0.18,0.22,0.08)
	grass.surface_set_material(0,material)
	var rng := RandomNumberGenerator.new()
	rng.seed = 500921
	var xs := [-180.0,-90.0,0.0,90.0,185.0]
	var zs := [-175.0,-80.0,0.0,85.0,175.0]
	var buckets: Dictionary = {}
	# Grass only on known asphalt shoulders, not in canal or crosswalks.
	for i in range(4200):
		var vertical := i % 2 == 0
		var center: float = xs[rng.randi_range(0,4)] if vertical else zs[rng.randi_range(0,4)]
		var along := rng.randf_range(-240.0,240.0)
		var excluded := false
		for cross in (zs if vertical else xs):
			if absf(along-float(cross)) < 16.0:
				excluded = true
				break
		if excluded:
			continue
		var offset := rng.randf_range(9.2,10.6) * (-1.0 if rng.randf()<0.5 else 1.0)
		var x := center+offset if vertical else along
		var z := along if vertical else center+offset
		if x > 129.0 and x < 161.0:
			continue
		var tile := Vector2i(floori((x+250.0)/100.0),floori((z+250.0)/100.0))
		var transforms: Array = buckets.get(tile,[])
		var scale := rng.randf_range(0.55,1.30)
		var transform := Transform3D(Basis(Vector3.UP,rng.randf_range(0.0,TAU)).scaled(Vector3.ONE*scale),Vector3(x,0.035,z))
		transforms.append(transform)
		buckets[tile] = transforms
	for tile in buckets:
		var transforms: Array = buckets[tile]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = grass
		mm.instance_count = transforms.size()
		for i in range(transforms.size()):
			mm.set_instance_transform(i,transforms[i])
		var batch := MultiMeshInstance3D.new()
		batch.name = "RoadsideGrass_%d_%d" % [tile.x,tile.y]
		batch.multimesh = mm
		batch.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		batch.visibility_range_end = 115.0
		batch.visibility_range_end_margin = 15.0
		add_child(batch)

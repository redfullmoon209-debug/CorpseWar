extends Node3D
# GM exploration adapter for the imported environment. Uses its own collision boxes,
# not the hidden original field. Conservative ground-level walkability.
const CITY = preload("res://Maps/JapaneseCity/JapaneseCity500_Web.tscn")
var bounds: Array[AABB] = []
var city: Node3D
var city_environment: Environment
var field_sun: DirectionalLight3D
var original_sun_rotation: Vector3
var original_sun_color: Color
var original_sun_energy: float
func _ready() -> void:
	city = CITY.instantiate()
	var env := city.get_node("Atmosphere/WorldEnvironment") as WorldEnvironment
	city_environment = env.environment
	env.get_parent().remove_child(env)
	env.free()
	var sun := city.get_node_or_null("Atmosphere/LateAfternoonSun") as DirectionalLight3D
	if sun != null:
		for child in get_parent().get_parent().get_children():
			if child is DirectionalLight3D:
				field_sun = child as DirectionalLight3D
				original_sun_rotation = field_sun.rotation_degrees
				original_sun_color = field_sun.light_color
				original_sun_energy = field_sun.light_energy
				field_sun.rotation_degrees = sun.rotation_degrees
				field_sun.light_color = sun.light_color
				field_sun.light_energy = sun.light_energy
				break
		if is_instance_valid(field_sun):
			sun.get_parent().remove_child(sun)
			sun.free()
	add_child(city)
	for child in city.get_node("Collision").get_children():
		var collider := child as CollisionShape3D
		if collider == null or not collider.shape is BoxShape3D:
			continue
		var size: Vector3 = (collider.shape as BoxShape3D).size
		var local_box := AABB(-size * 0.5, size)
		bounds.append(collider.transform * local_box)

func make_environment() -> Environment:
	return city_environment

func set_quality(quality: int) -> void:
	if is_instance_valid(field_sun):
		field_sun.shadow_enabled = quality >= 1
		field_sun.directional_shadow_max_distance = 110.0 if quality == 1 else 165.0
	if is_instance_valid(city):
		for child in city.get_children():
			if child is MultiMeshInstance3D:
				child.visible = quality > 0

func _exit_tree() -> void:
	if is_instance_valid(field_sun):
		field_sun.rotation_degrees = original_sun_rotation
		field_sun.light_color = original_sun_color
		field_sun.light_energy = original_sun_energy
		field_sun.directional_shadow_max_distance = 80.0

func floor_y(x: float, z: float) -> float:
	var y := _floor_at(x,z,0.0)
	return y if y > -100.0 else 0.0

func _floor_at(x: float,z: float,reference: float) -> float:
	var best := -999.0
	for b in bounds:
		if x < b.position.x or x > b.end.x or z < b.position.z or z > b.end.z:
			continue
		if b.size.x < 2.0 or b.size.z < 2.0:
			continue
		var top := b.end.y
		if top <= reference + 0.42 and top >= reference - 0.65:
			best = maxf(best,top)
	return best

func _candidate(p: Vector3, reference: float) -> Variant:
	p.x = clampf(p.x,-249.0,249.0)
	p.z = clampf(p.z,-249.0,249.0)
	var y := _floor_at(p.x,p.z,reference)
	if y < -100.0:
		return null
	for b in bounds:
		if b.end.y <= y + 0.43 or b.position.y >= y + 1.65:
			continue
		if p.x > b.position.x - 0.30 and p.x < b.end.x + 0.30 and p.z > b.position.z - 0.30 and p.z < b.end.z + 0.30:
			return null
	p.y = y
	return p

var last_ground_y := 0.0
func walk_position(wanted: Vector3, previous: Vector3, jump_height: float = 0.0) -> Vector3:
	var pos := Vector3(previous.x,last_ground_y,previous.z)
	var target := Vector3(wanted.x,last_ground_y,wanted.z)
	var steps := clampi(ceili(pos.distance_to(target)/0.28),1,128)
	var step := (target-pos)/float(steps)
	for i in range(steps):
		var p: Variant = _candidate(pos+step,pos.y)
		if p == null:
			p = _candidate(pos+Vector3(step.x,0,0),pos.y)
		if p == null:
			p = _candidate(pos+Vector3(0,0,step.z),pos.y)
		if p != null:
			pos = p
	last_ground_y = pos.y
	pos.y += maxf(jump_height,0.0)
	return pos

func ground_ray(origin: Vector3, direction: Vector3) -> Variant:
	var best := INF
	var hit: Variant = null
	for b in bounds:
		var point: Variant = b.intersects_segment(origin,origin+direction*1800.0)
		if point == null:
			continue
		var distance: float = origin.distance_to(point)
		if distance < best:
			best = distance
			hit = point
	if hit == null:
		return null
	return _candidate(hit,last_ground_y)

func camera_end(origin: Vector3, desired: Vector3) -> Vector3:
	var best := origin.distance_to(desired)
	for b in bounds:
		if b.end.y < origin.y - 0.2:
			continue
		var point: Variant = b.intersects_segment(origin,desired)
		if point != null:
			best = minf(best,maxf(0.15,origin.distance_to(point)-0.20))
	return origin + (desired-origin).normalized()*best

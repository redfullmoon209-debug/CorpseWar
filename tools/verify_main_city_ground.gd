extends SceneTree
func _initialize():
	call_deferred("verify")
func verify():
	var scene = load("res://main.tscn").instantiate()
	root.add_child(scene)
	scene.gameplay()
	var city: Node3D = scene.main_city_ground
	if not is_instance_valid(city) or not scene.combat_mobs.is_empty() or not scene.support_allies.is_empty():
		push_error("Main city must be default and empty of mobs/NPCs")
		quit(1)
		return
	if Vector2(scene.player.position.x,scene.player.position.z).length()>18.01:
		push_error("Login spawn outside center plaza")
		quit(1)
		return
	var first: Vector3=scene.player.position
	var next: Vector3=city.spawn_point()
	if next.distance_to(first)<0.001 or Vector2(next.x,next.z).length()>18.01:
		push_error("Random plaza spawn invalid")
		quit(1)
		return
	if absf(city.floor_y(0,0))>0.01 or absf(city.floor_y(45,0)-3.0)>0.01 or city.city_radius(-70,0)<=city.city_radius(70,0):
		push_error("Plaza elevation or expanded market invalid")
		quit(1)
		return
	if city.walk_position(Vector3(500,0,0),Vector3.ZERO).x>249.01 or not scene.in_safe_zone(Vector3(-85,3,0)) or scene.in_safe_zone(Vector3(180,0,0)):
		push_error("Boundary or sanctuary footprint invalid")
		quit(1)
		return
	if city.get_node("EditableUploadedRockPaths").get_child_count()<150:
		push_error("Uploaded rock path tiles missing")
		quit(1)
		return
	print("PASS: main city default spawn, lowered plaza, west market, uploaded tiles, bounds, empty draft")
	scene.free()
	quit(0)

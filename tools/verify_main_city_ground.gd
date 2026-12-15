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
	var walk := city.get_node_or_null("LockedWalkableGround") as MeshInstance3D
	var horizon := city.get_node_or_null("LockedForbiddenHorizon") as MeshInstance3D
	if walk==null or horizon==null or walk.mesh==null or horizon.mesh==null or not bool(city.get_meta("prebaked_ground",false)):
		push_error("Locked prebaked meshes missing")
		quit(1)
		return
	if walk.mesh.get_surface_count()!=2 or horizon.mesh.get_surface_count()!=1 or city.get_child_count()!=2:
		push_error("Ground merge did not consolidate to two mesh nodes")
		quit(1)
		return
	if walk.mesh.surface_get_array_index_len(0)!=375000 or walk.mesh.surface_get_array_index_len(1)<900000 or absf(walk.mesh.get_aabb().size.x-500.0)>0.01 or absf(horizon.mesh.get_aabb().size.x-1500.0)>0.01:
		push_error("Locked geometry count or extent changed")
		quit(1)
		return
	var body := walk.get_node_or_null("WalkableCollision") as StaticBody3D
	if body==null or body.get_child_count()!=1 or not (body.get_child(0) as CollisionShape3D).shape is ConcavePolygonShape3D or horizon.get_child_count()!=0:
		push_error("Walkable collision or forbidden horizon invalid")
		quit(1)
		return
	var collision := (body.get_child(0) as CollisionShape3D).shape as ConcavePolygonShape3D
	if collision.get_faces().size()!=375000:
		push_error("Merged walking collision changed")
		quit(1)
		return
	var dressing: Node3D = scene.main_city_dressing
	if not is_instance_valid(dressing) or dressing.get_node("EditableStaticArchitecture").get_child_count()<60 or dressing.get_node("IndependentVegetation").get_child_count()<10:
		push_error("Safe city architecture or independent vegetation missing")
		quit(1)
		return
	var clear: Vector3=dressing.constrain_walk(Vector3(0,0,-15),Vector3.ZERO)
	var blocked: Vector3=dressing.constrain_walk(Vector3(50,3,-17),Vector3(50,3,-8))
	if clear.distance_to(Vector3(0,0,-15))>0.1 or blocked.distance_to(Vector3(50,3,-17))<1.0:
		push_error("City plaza clearance or building wall collision invalid")
		quit(1)
		return
	print("PASS: independent static city dressing, vegetation, open plaza, structure collision")
	print("PASS: main city default spawn, lowered plaza, west market, locked merged meshes, bounds, empty main city")
	scene.free()
	quit(0)

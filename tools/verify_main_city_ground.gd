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
	if not is_instance_valid(dressing) or dressing.get_node("EditableStaticArchitecture").get_child_count()<60 or dressing.get_node("IndependentVegetation").get_child_count()!=0:
		push_error("Safe city fortifications missing or vegetation still present")
		quit(1)
		return
	var fence: Node3D=dressing.get_node_or_null("MapEdgeFence")
	var shops: Node3D=dressing.get_node_or_null("SurvivorServiceStalls")
	if fence==null or dressing.has_node("NorthWarpDoor") or shops==null or shops.get_child_count()!=6 or fence.find_children("OpenIronFence_*","MeshInstance3D",true,false).size()!=4 or fence.find_children("BoundaryCollision_*","StaticBody3D",true,false).size()!=4:
		push_error("Map fence, removal of warp door, or six survivor stalls invalid")
		quit(1)
		return
	var clear: Vector3=dressing.constrain_walk(Vector3(0,0,-15),Vector3.ZERO)
	var edge: float=city.city_radius(1.0,1.0)-5.0
	var target:=Vector3(1,0,1).normalized()*edge
	var blocked: Vector3=dressing.constrain_walk(target, target*0.88)
	var open_gate: Vector3=dressing.constrain_walk(Vector3(90,3,0),Vector3(55,3,0))
	if clear.distance_to(Vector3(0,0,-15))>0.1 or blocked.distance_to(target)<1.0 or absf(open_gate.x-90.0)>0.1:
		push_error("City plaza clearance, wall collision or gate opening invalid")
		quit(1)
		return
	var arch: Node3D=dressing.get_node("EditableStaticArchitecture")
	if arch.get_child_count()!=96:
		push_error("Unexpected non-defensive architecture")
		quit(1)
		return
	var gate_count:=0
	var wall_count:=0
	var tower_count:=0
	var shelter_count:=0
	for child in arch.get_children():
		if str(child.name).begins_with("QuarantineGate_"):
			gate_count+=1
		if str(child.name).begins_with("FortificationSpan_"):
			wall_count+=1
		if str(child.name).begins_with("SurvivorWatchtower_"):
			tower_count+=1
		if str(child.name).begins_with("SalvageMarketShelter_"):
			shelter_count+=1
		if str(child.name).contains("Shop") or str(child.name).contains("Hall") or str(child.name).contains("Stall") or str(child.name).contains("PortalFrame"):
			push_error("Rejected building geometry still present")
			quit(1)
			return
	if gate_count!=4 or wall_count!=80 or tower_count!=8 or shelter_count!=0:
		push_error("Fortification perimeter incomplete")
		quit(1)
		return
	var deck: float=dressing.elevated_walk_offset(Vector3(46,3,-20))
	var ramp: float=dressing.elevated_walk_offset(Vector3(46,3,-12))
	var west: Vector3=dressing.constrain_walk(Vector3(-100,3,0),Vector3(-36,3,0))
	var distant: Node3D=dressing.get_node_or_null("IndependentForbiddenUrbanSilhouettes")
	if absf(deck)>0.01 or absf(ramp)>0.01 or absf(west.x+100.0)>0.1 or distant==null or distant.get_child_count()!=22:
		push_error("Removed catwalk offset, open road or forbidden skyline invalid")
		quit(1)
		return
	print("PASS: fortifications only, no vegetation, open west road and separate distant skyline")
	print("PASS: main city default spawn, lowered plaza, west market, locked merged meshes, bounds, empty main city")
	scene.free()
	quit(0)

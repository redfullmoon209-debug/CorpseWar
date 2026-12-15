extends SceneTree
const CITY = preload("res://Maps/MainCity/main_city_ground.gd")
func _initialize():
	call_deferred("bake")
func bake():
	var city = CITY.new()
	var assets: Dictionary = city.generate_locked_assets()
	var pairs: Array = [[assets["walk"],CITY.WALK_MESH_PATH],[assets["collision"],CITY.COLLISION_PATH],[assets["horizon"],CITY.HORIZON_PATH]]
	for pair in pairs:
		var err := ResourceSaver.save(pair[0],pair[1],ResourceSaver.FLAG_COMPRESS)
		if err!=OK:
			push_error("Failed to save locked main city resource: "+str(pair[1])+" error "+str(err))
			city.free()
			quit(1)
			return
	print("PASS: prebaked locked walkable terrain, stone surface, collision and forbidden horizon")
	city.free()
	quit(0)

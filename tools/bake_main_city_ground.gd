extends SceneTree
const CITY = preload("res://Maps/MainCity/main_city_ground.gd")
func _initialize():
	call_deferred("bake")
func bake():
	var city = CITY.new()
	DirAccess.make_dir_recursive_absolute(CITY.TILE_DIR)
	for z in range(10):
		for x in range(10):
			var id:=Vector2i(x,z)
			var data: Dictionary=city.generate_stream_tile(id)
			if ResourceSaver.save(data["mesh"],city.tile_path(id),ResourceSaver.FLAG_COMPRESS)!=OK or ResourceSaver.save(data["collision"],city.collision_path(id),ResourceSaver.FLAG_COMPRESS)!=OK:
				push_error("Failed to save stream tile "+str(id))
				city.free()
				quit(1)
				return
	if ResourceSaver.save(city.generate_horizon(),CITY.HORIZON_PATH,ResourceSaver.FLAG_COMPRESS)!=OK:
		push_error("Failed to save horizon")
		city.free()
		quit(1)
		return
	print("PASS: prebaked locked walkable terrain into 100 independent stream tiles, collisions and forbidden horizon")
	city.free()
	quit(0)

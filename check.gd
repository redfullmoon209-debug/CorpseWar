extends SceneTree
func _initialize():
	call_deferred("run")
func run():
	var game=load("res://main.gd").new()
	root.add_child(game)
	await create_timer(1.15).timeout
	game.prepare_gm_sandbox()
	game.gameplay()
	var prior=game.combat_mobs.duplicate()
	var env=game.world.get_child(0).environment
	var begin=Time.get_ticks_msec()
	assert(game.switch_training_map(true,false,true))
	var city=game.leveling_preview
	print("created in ms ",Time.get_ticks_msec()-begin," mobs ",game.combat_mobs.size()," blocks ",city.blockers.size())
	var bad=0
	for mob in game.combat_mobs:
		var p=mob.position
		for rect in city.blockers:
			if rect.has_point(Vector2(p.x,p.z)):
				bad+=1
				print("collision ",p," ",rect)
		assert(absf(p.y-city.floor_y(p.x,p.z))<.01)
	assert(game.combat_mobs.size()==111)
	print("bad spawns ",bad)
	assert(bad==0)
	game.player.position=Vector3(-149,city.floor_y(-149,-142),-142)
	var ref_height=game.player.position.y
	game.enter_player_death("QA","gm",9999)
	assert(game.player_dead and absf(game.player.position.y-ref_height)<.01)
	game.recover_player(game.player.position)
	assert(absf(game.player.position.y-ref_height)<.01)
	game.player.position=Vector3(0,.075,8)
	var end=city.walk_position(Vector3(13,0,9),Vector3(4,0,9))
	print("sweep ",end)
	assert(end.x<7)
	for i in range(481):
		var z=-125-i*.04
		for x in [-151,-149]:
			var v=Vector3(x,0,z)
			var p=city.walk_position(v,v)
			assert(absf(p.y-city.terrace(x,z))<.01)
	assert(city.camera_end(Vector3(0,1,0),Vector3(0,-4,6)).y>.33)
	for j in range(3):
		city.set_quality(j)
		await process_frame
	print("static ",OS.get_static_memory_usage()," high ",city.height_at(-150,-125)," low ",city.height_at(115,-95))
	assert(game.switch_training_map(false))
	assert(game.combat_mobs==prior and game.world.get_child(0).environment==env)
	await process_frame
	game.queue_free()
	await process_frame
	await process_frame
	print("PASS restore, sweep, spawn count, 962 ramp/stair heights, camera")
	quit()

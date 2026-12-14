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
	var grid=PackedByteArray()
	grid.resize(451*451)
	for rect in city.blockers:
		for i in range(ceili(rect.position.x),ceili(rect.end.x)):
			for j in range(ceili(rect.position.y),ceili(rect.end.y)):
				if absi(i)<=225 and absi(j)<=225:
					grid[(j+225)*451+i+225]=1
	var stack=[225*451+225]
	while stack.size()>0:
		var point:int=stack.pop_back()
		for d in [-1,1,-451,451]:
			var k:int=point+d
			if k<0 or k>=grid.size() or (abs(k%451-point%451)>1) or grid[k]!=0:
				continue
			grid[k]=2
			stack.push_back(k)
	for mob in game.combat_mobs:
		var pos=mob.position
		var key=(roundi(pos.z)+225)*451+roundi(pos.x)+225
		if grid[key]!=2:
			print("grid edge ",pos)
		assert(2 in [grid[key],grid[key-1],grid[key+1],grid[key+451],grid[key-451]])
	print("PASS reachable vicinity at 1m resolution ",grid.count(2)," samples")
	var heights=[]
	for row in range(-224,225,2):
		var here=Vector3(0,0,row)
		var sample=city.walk_position(here,here)
		heights.append(sample.y)
		var hit=city.ground_ray(Vector3(sample.x,sample.y+30,sample.z),Vector3.DOWN)
		assert(hit!=null and absf(hit.y-sample.y)<.001)
	print("PASS 225 ground rays")
	var walker=Vector3(-149,city.floor_y(-149,-124),-124)
	for j in range(220):
		var p=city.walk_position(walker+Vector3(0,0,-.1),walker)
		assert(absf(walker.y-p.y)<.22)
		walker=p
	print("walked to ",walker)
	var foe=game.combat_mobs[55]
	var original=foe.position
	game.player.position=original+Vector3(2,0,5)
	for i in range(30):
		game.mob_combat_tick(1.0/60)
		assert(absf(foe.position.y-city.floor_y(foe.position.x,foe.position.z))<.002)
	print("chase ",original," -> ",foe.position)
	assert(foe.position.distance_to(original)>.3)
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
	for i in range(3):
		var t=Time.get_ticks_msec()
		game.gm_panel.get_node("GMMetropolis").pressed.emit()
		assert(game.in_leveling_preview)
		await process_frame
		game.gm_panel.get_node("GMMetropolis").pressed.emit()
		await create_timer(.3).timeout
		assert(not game.in_leveling_preview and game.combat_mobs==prior)
		print("GM roundtrip ",i," retained bytes ",OS.get_static_memory_usage()," duration ",Time.get_ticks_msec()-t)
	game.game_music.stop()
	await create_timer(.35).timeout
	game.queue_free()
	await process_frame
	await process_frame
	print("PASS restore, sweep, spawn count, 962 ramp/stair heights, camera")
	quit()

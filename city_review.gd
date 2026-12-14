extends SceneTree
func _initialize():
	call_deferred("review")
func review():
	var game = load("res://main.gd").new()
	root.add_child(game)
	await create_timer(1.5).timeout
	game.prepare_gm_sandbox()
	game.gameplay()
	await process_frame
	if not game.switch_training_map(true,false,true):
		quit(1)
		return
	game.set_process(false)
	game.device_settings["quality"]=2
	game.apply_device_graphics()
	game.player.rotation.y=PI
	game.ui.hide()
	var city = game.leveling_preview
	var shots = [
		[0,3,0,0.09,6],[0,-25,0,-0.09,5],[-150,-143,-0.42,-0.05,4],
		[0,-223,0,-0.37,6],[42,67,0,0.05,7],[-146,-41,0,-0.08,7],
		[42,-52,0,0.04,6],[0,21,0.18,0.06,6],[73,152,3.14,-0.36,10],
		[-69,-88,0,-0.1,7],[0,-178,0,-0.12,7],[0,0,0,0.0,8]]
	for i in range(shots.size()):
		var s = shots[i]
		var p = Vector3(s[0],0,s[1])
		game.player.position = city.walk_position(p,p)
		game.yaw=s[2]
		game.pitch=s[3]
		game.distance=s[4]
		game.update_camera()
		if i==11:
			game.camera.global_position=Vector3(95,88,142)
			game.camera.look_at(Vector3(0,8,-40))
		for j in range(4):
			await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/review/%02d.png"%i)
		print("view ",i," fps ",Engine.get_frames_per_second()," static ",OS.get_static_memory_usage()," draw calls ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
	game.switch_training_map(false)
	game.game_music.stop()
	await create_timer(.4).timeout
	game.queue_free()
	await process_frame
	await process_frame
	quit()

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
	game.ui.hide()
	var city = game.leveling_preview
	var shots = [
		[0,8,0,0.14,6],[0,-16,0,-0.12,6],[-120,-120,0.65,0.07,9],
		[0,-210,0,-0.22,6],[60,60,-0.8,0.05,7],[-60,120,0,0.06,7],
		[120,-100,-0.4,0.04,6],[0,22,0.12,0.16,8],[180,120,2.5,0.05,8],
		[-180,0,1.57,0,7],[0,-166,0,0.12,9],[0,0,0,0.0,8]]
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
	quit()

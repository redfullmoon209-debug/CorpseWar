extends SceneTree
func _initialize():
	call_deferred("review")
func review():
	var g=load("res://main.gd").new()
	root.add_child(g)
	await create_timer(1.15).timeout
	g.prepare_gm_sandbox()
	g.gameplay()
	g.set_process(false)
	g.ui.hide()
	g.field_map.hide()
	g.player.position=Vector3(3,0,28)
	var env=Environment.new()
	env.background_mode=Environment.BG_COLOR
	env.background_color=Color("#30373c")
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color.WHITE
	env.ambient_light_energy=.65
	for node in g.world.get_children():
		if node is WorldEnvironment:node.environment=env
	var stage=MeshInstance3D.new()
	var base=CylinderMesh.new()
	base.top_radius=1.35
	base.bottom_radius=1.30
	base.height=.09
	var mat=StandardMaterial3D.new()
	mat.albedo_color=Color("#3e4651")
	base.material=mat
	stage.mesh=base
	g.world.add_child(stage)
	stage.position=g.player.position-Vector3.UP*.055
	g.player.rotation.y=0
	g.camera.global_position=g.player.global_position+Vector3(1.9,1.57,3.1)
	g.camera.fov=48
	g.camera.look_at(g.player.global_position+Vector3(0,1.05,0))
	var photo=DisplayServer.get_name()!="headless"
	for sex in range(2):
		g.gender=sex
		g.set_model_test_mode(1)
		for job in range(1,5):
			for branch in range(2):
				g.character_job=job
				g.character_branch=branch
				g.character_level=100
				var key=g.quest_weapon_key(job,branch)
				var count=0
				for r in g.city_stock(0):
					if g.weapon_data(r[0]).job==job and g.weapon_data(r[0]).branch==branch: count+=1
				assert(count==6)
				var last=0
				for level in g.WEAPON_TIER_LEVELS:
					var weapon=g.normal_weapon_name(key,level)
					var data=g.weapon_data(weapon)
					var power=data.get("CHEM_ATK" if job==3 else "ATK")
					assert(power>last)
					last=power
					if level>100: assert(not g.can_equip_weapon(weapon))
				g.equipped["Right weapon"]=g.normal_weapon_name(key,100)
				g.refresh_weapon_model()
				var sockets=g.avatar_skeleton.find_children("ImportedWeaponSocket*","BoneAttachment3D",false,false)
				assert(sockets.size()==(2 if branch==1 and job in [1,4] else 1))
				var names=g.avatar_bones.keys()
				assert("RightArm" in names and "LeftHand" in names)
				for variant in range(7):
					var id=3+(job-1)*28+branch*14+variant
					g.start_combat_performance(id,job,.48)
					g.attack_pose=.3
					g.avatar_action_job=job
					for step in range(6):
						g.avatar_update_animation(.029,0.0)
					assert(g.combat_performance.action==g.combat_performance.ACTIONS[variant])
					assert(g.avatar_skeleton.get_bone_global_pose(g.avatar_bones["RightHand"]).is_finite())
					if photo and variant==1:
						for settle in 3:
							await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_png("/tmp/review/%d-%d-%d.png"%[job,branch,sex])
				if photo and sex==0:
					g.avatar_action_job=job
					g.attack_pose=0.0
					g.uploaded_clip_key=""
					g.combat_performance.remaining=0.0
					g.avatar_update_animation(.05,0,true)
					var skill=3+(job-1)*28+branch*14+(4 if branch==0 else 6)
					for frame in range(36):
						if frame in [1,20]:
							g.start_combat_performance(skill if frame==1 else -1,job,.57)
							g.attack_pose=.3
						g.avatar_update_animation(1.0/24.0,0)
						g.attack_pose=maxf(0,g.attack_pose-1.0/24.0)
						await RenderingServer.frame_post_draw
						var img=root.get_texture().get_image()
						img.resize(320,280,Image.INTERPOLATE_LANCZOS)
						img.save_jpg("/tmp/moves/%d%d-%02d.jpg"%[job,branch,frame],.88)
				print("PASS rig ",sex," job ",job," branch ",branch)
	g.game_music.stop()
	await create_timer(.3).timeout
	g.queue_free()
	await process_frame
	quit()

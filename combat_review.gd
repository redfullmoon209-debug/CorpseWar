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
	g.player.position=Vector3(3,0,28)
	g.player.rotation.y=0
	g.camera.global_position=g.player.global_position+Vector3(2.5,1.65,2.75)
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
					g.resolve_combat_hit(g.combat_mobs[-1],1.0,.01,id) if g.is_live_mob(g.combat_mobs[-1]) else g.start_combat_performance(id,job,.48)
					g.start_combat_performance(id,job,.48)
					g.attack_pose=.3
					g.avatar_action_job=job
					for step in range(6):
						g.avatar_update_animation(.029,0.0)
					assert(g.combat_performance.action==g.combat_performance.ACTIONS[variant])
					assert(g.avatar_skeleton.get_bone_global_pose(g.avatar_bones["RightHand"]).is_finite())
					if photo and variant==1:
						await RenderingServer.frame_post_draw
						root.get_texture().get_image().save_png("/tmp/review/%d-%d-%d.png"%[job,branch,sex])
				print("PASS rig ",sex," job ",job," branch ",branch)
	g.game_music.stop()
	await create_timer(.3).timeout
	g.queue_free()
	await process_frame
	quit()

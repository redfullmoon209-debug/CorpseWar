extends Node3D
var player: Node3D
var avatar: Node3D
var camera: Camera3D
var hud: CanvasLayer
var ui: Control
var workspace: Control
var title_label: Label
var joy: Control
var knob: ColorRect
var joy_id := -1
var joy_origin := Vector2.ZERO
var stick := Vector2.ZERO
var fingers := {}
var yaw := 0.0
var pitch := 0.45
var distance := 12.0
var pinch := 0.0
var started := false
var gender := "Male"
var hp := 100
var gold := 0
var xp := 0
var mobs: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()
var attack_cd := 0.0
var ui_open := false
var item_icons := {}
var ui_font: Font
var attack_button: Button
var bag_button: Button
var visible_slots := 0
var language := 0
var tab := 0
var page := 0
var bank_page := 0
var selected := -1
var bank_selected := -1
var gear_selected := ""
var fashion := false
var skill_branch := 0
var inventory: Array[String] = []
var storage: Array[String] = []
var gear := {}
var active_skills: Array[String] = ["","",""]
var bank_gold := 0
var skill_preview := ""
var skill_points := 3
var unlocked := {}
var hud_stats: Label
var popup: Panel
var frame: Panel
var start_screen: Panel
var gear_keys := ["weapon","weapon_left","mask","cloak","loot_pet","hat","shirt","gloves","pants","shoes"]
var gear_th := ["อาวุธขวา","อาวุธซ้าย","หน้ากาก","ผ้าคลุม","หุ่นยนต์เก็บของ","หมวก","เสื้อ","ถุงมือ","กางเกง","รองเท้าหุ้มข้อ"]
var gear_cn := ["右手武器","左手武器","面罩","披风","拾取机器人","头盔","上衣","手套","裤子","靴子"]
const HOME := Vector3(-205,0,-205)
func tr3(th: String,en: String,cn: String) -> String:
	return [th,en,cn][language]
func material(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	return m
func mesh(parent: Node3D, shape: Mesh, p: Vector3, c: Color) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	m.mesh=shape
	m.position=p
	m.material_override=material(c)
	parent.add_child(m)
	return m
func box3(parent: Node3D,size3: Vector3,p: Vector3,c: Color) -> MeshInstance3D:
	var b := BoxMesh.new()
	b.size=size3
	return mesh(parent,b,p,c)
func person(parent: Node3D,c: Color,scale_factor: float=1.0) -> Node3D:
	var n := Node3D.new()
	parent.add_child(n)
	n.scale=Vector3.ONE*scale_factor
	var torso := CapsuleMesh.new()
	torso.radius=0.32
	torso.height=1.1
	mesh(n,torso,Vector3(0,1.12,0),c)
	var head := SphereMesh.new()
	head.radius=0.24
	head.height=0.48
	mesh(n,head,Vector3(0,1.95,0),Color("#b6a38e"))
	for side in [-1,1]:
		box3(n,Vector3(.20,.75,.23),Vector3(side*.18,.38,0),c.darkened(.35))
		box3(n,Vector3(.19,.72,.19),Vector3(side*.43,1.13,0),c)
	box3(n,Vector3(.25,.10,.11),Vector3(0,1.98,-.22),Color("#21262b"))
	return n
func _ready() -> void:
	rng.seed=20261203
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode=Environment.BG_COLOR
	e.background_color=Color("#a9b8c1")
	e.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color=Color.WHITE
	e.ambient_light_energy=.8
	env.environment=e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-55,-30,0)
	add_child(sun)
	box3(self,Vector3(450,.4,450),Vector3(0,-.2,0),Color("#637159"))
	box3(self,Vector3(30,.1,30),HOME+Vector3(0,.02,0),Color("#a8bda1"))
	for i in range(4):
		var sz := Vector3(30,.25,.4) if i<2 else Vector3(.4,.25,30)
		var p := Vector3(0,.15,15 if i==0 else -15) if i<2 else Vector3(15 if i==2 else -15,.15,0)
		box3(self,sz,HOME+p,Color("#55e8aa"))
	for x in range(-200,201,50):
		box3(self,Vector3(.15,.015,450),Vector3(x,.013,0),Color("#76856c"))
		box3(self,Vector3(450,.015,.15),Vector3(0,.013,x),Color("#76856c"))
	player=Node3D.new()
	add_child(player)
	player.position=HOME
	avatar=person(player,Color("#476e9c"))
	camera=Camera3D.new()
	camera.current=true
	camera.far=550
	add_child(camera)
	for k in range(10):
		for j in range(11):
			spawn(k,j==10,false)
	spawn(10,false,true)
	inventory=["weapon","hat","shirt","gloves","pants","shoes","potion"]
	build_hud()
	update_camera()
	if "--self-test" in OS.get_cmdline_user_args():
		assert(mobs.size()==111)
		assert(gear_keys.size()==10)
		started=true
		open_ui()
		assert(ui_font != null and ui_font.has_char(0x0E01) and ui_font.has_char(0x80CC))
		assert(workspace.find_child("InventorySlot0",true,false)!=null)
		page=3
		rebuild()
		assert(workspace.find_child("InventorySlot399",true,false)!=null)
		assert(workspace.find_child("InventorySlot399",true,false).size==Vector2(40,40))
		print("CORPSE WAR SELF TEST PASS")
		get_tree().quit()
func safe(p: Vector3) -> bool:
	return absf(p.x-HOME.x)<=15 and absf(p.z-HOME.z)<=15
func spawn(k: int,elite: bool,boss: bool) -> void:
	var p := Vector3(rng.randf_range(-195,215),0,rng.randf_range(-195,215))
	if boss: p=Vector3(185,0,185)
	if safe(p): p.x+=40
	var c := Color.from_hsv(float(k)/11.0,.56,.65)
	var n := person(self,c,4.5 if boss else (1.65 if elite else 1.0))
	n.position=p
	if boss:
		box3(n,Vector3(.9,.25,.7),Vector3(0,2.2,0),Color("#e0af44"))
	var h := 500 if boss else (70 if elite else 20)
	mobs.append({"node":n,"home":p,"hp":h,"max":h,"type":k,"elite":elite,"boss":boss})
func update_camera() -> void:
	var target := player.position+Vector3(0,1.4,0)
	camera.position=target+Vector3(sin(yaw)*cos(pitch),sin(pitch),cos(yaw)*cos(pitch))*distance
	camera.look_at(target)
func _process(dt: float) -> void:
	if not started: return
	attack_cd=maxf(0,attack_cd-dt)
	var v := stick
	if Input.is_physical_key_pressed(KEY_W): v.y-=1
	if Input.is_physical_key_pressed(KEY_S): v.y+=1
	if Input.is_physical_key_pressed(KEY_A): v.x-=1
	if Input.is_physical_key_pressed(KEY_D): v.x+=1
	if not ui_open and v.length()>.08:
		var dir := Vector3(v.x,0,v.y).rotated(Vector3.UP,yaw)
		player.position+=dir.normalized()*(9.0 if v.length()>.7 or Input.is_physical_key_pressed(KEY_SHIFT) else 4.0)*dt
		player.position.x=clampf(player.position.x,-224,224)
		player.position.z=clampf(player.position.z,-224,224)
		avatar.rotation.y=atan2(-dir.x,-dir.z)
	for m in mobs:
		var n: Node3D=m.node
		if not n.visible: continue
		var d := player.position-n.position
		if not safe(player.position) and d.length()<12 and d.length()>1.7:
			n.position+=d.normalized()*dt*2.2
		elif not safe(player.position) and d.length()<1.7 and not ui_open and rng.randf()<dt*.7:
			hp=maxi(0,hp-4)
		elif n.position.distance_to(m.home)>1:
			n.position=n.position.move_toward(m.home,dt*1.5)
	if hp<=0:
		player.position=HOME
		hp=100
	update_camera()
	hud_stats.text="HP %d/100   Lv.%d   EXP %d   Gold %d   %s"%[hp,1+xp/100,xp,gold,tr3("เขตปลอดภัย","Safe zone","安全区") if safe(player.position) else tr3("เขตซากผีดิบ","Corpse field","尸群区域")]
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.corpseWar="+JSON.stringify({"started":started,"gender":gender,"mobs":mobs.size(),"position":[player.position.x,player.position.z],"page":page+1,"slots":400,"visible_slots":visible_slots,"ui":ui_open,"tab":tab,"distance":distance}))
func attack() -> void:
	if ui_open or attack_cd>0 or safe(player.position): return
	attack_cd=.5
	var nearest: Dictionary={}
	var dist := 4.5
	for m in mobs:
		if m.node.visible and player.position.distance_to(m.node.position)<dist:
			nearest=m
			dist=player.position.distance_to(m.node.position)
	if not nearest.is_empty():
		nearest.hp-=10
		if nearest.hp<=0:
			nearest.node.hide()
			xp+=20
			gold+=10
			if inventory.size()<400: inventory.append("potion")
func _input(event: InputEvent) -> void:
	if not started or ui_open: return
	if event is InputEventScreenTouch:
		if event.pressed:
			if event.position.x<get_viewport().get_visible_rect().size.x*.42 and event.position.y>get_viewport().get_visible_rect().size.y*.45 and joy_id<0:
				joy_id=event.index
				joy_origin=event.position
			else:
				fingers[event.index]=event.position
				pinch=0
		else:
			if event.index==joy_id:
				joy_id=-1
				stick=Vector2.ZERO
				knob.position=Vector2(52,52)
			fingers.erase(event.index)
			pinch=0
	elif event is InputEventScreenDrag:
		if event.index==joy_id:
			stick=((event.position-joy_origin)/65.0).limit_length()
			knob.position=Vector2(52,52)+stick*48
		elif fingers.has(event.index):
			fingers[event.index]=event.position
			if fingers.size()>=2:
				var pts := fingers.values()
				var d: float=pts[0].distance_to(pts[1])
				if pinch>0: distance=clampf(distance-(d-pinch)*.035,4,28)
				pinch=d
			else:
				yaw-=event.relative.x*.006
				pitch=clampf(pitch+event.relative.y*.005,.15,1.2)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw-=event.relative.x*.005
		pitch=clampf(pitch+event.relative.y*.005,.15,1.2)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index==MOUSE_BUTTON_WHEEL_UP: distance=maxf(4,distance-1)
		if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: distance=minf(28,distance+1)
	elif event is InputEventKey and event.pressed and event.keycode==KEY_SPACE:
		attack()
func panel(parent: Control,p: Vector2,s: Vector2,c: Color) -> Panel:
	var n := Panel.new()
	n.position=p
	n.size=s
	var st := StyleBoxFlat.new()
	st.bg_color=c
	n.add_theme_stylebox_override("panel",st)
	parent.add_child(n)
	return n
func label_at(parent: Control,t: String,p: Vector2,s: Vector2,ink: Color=Color("#302d28")) -> Label:
	var l := Label.new()
	l.text=t
	l.position=p
	l.size=s
	l.add_theme_color_override("font_color",ink)
	l.mouse_filter=Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l
func btn(parent: Control,t: String,p: Vector2,s: Vector2,cb: Callable,c: Color=Color("#f2e7cf")) -> Button:
	var b := Button.new()
	b.text=t
	b.position=p
	b.size=s
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_color_override("font_color",Color("#302d28"))
	b.add_theme_color_override("font_hover_color",Color("#302d28"))
	b.add_theme_color_override("font_pressed_color",Color("#302d28"))
	b.add_theme_color_override("font_focus_color",Color("#302d28"))
	var st := StyleBoxFlat.new()
	st.bg_color=c
	st.border_color=Color("#b0a997")
	st.set_border_width_all(1)
	for state in ["normal","hover","pressed","focus"]:
		b.add_theme_stylebox_override(state,st)
	b.pressed.connect(cb)
	parent.add_child(b)
	return b
func item_name(id: String) -> String:
	var index := gear_keys.find(id)
	if index>=0:
		var en: String=["Right weapon","Left weapon","Mask","Cloak","Loot robot","Helmet","Shirt","Gloves","Trousers","Boots"][index]
		return tr3(gear_th[index],en,gear_cn[index])
	if id=="potion": return tr3("ยาฟื้นฟู HP","HP potion","生命药水")
	return id
func item_icon(id: String) -> Texture2D:
	if item_icons.has(id): return item_icons[id]
	var shapes := {
		"weapon":'<path d="M25 6 L28 3 L29 12 L13 28 L8 23 Z" fill="#bdc7d2"/><path d="M5 20 L15 30 M5 30 L10 25" stroke="#996a36" stroke-width="4"/>',
		"weapon_left":'<path d="M25 6 L28 3 L29 12 L13 28 L8 23 Z" fill="#bdc7d2"/><path d="M5 20 L15 30 M5 30 L10 25" stroke="#996a36" stroke-width="4"/>',
		"hat":'<path d="M5 20 Q5 5 17 5 Q29 5 29 20 L29 26 L21 26 L21 17 L13 17 L13 26 L5 26Z" fill="#687a8c"/>',
		"shirt":'<path d="M11 5 L5 9 L1 17 L8 21 L11 16 L11 31 L23 31 L23 16 L26 21 L33 17 L29 9 L23 5 L17 10 Z" fill="#4c7193"/>',
		"gloves":'<path d="M7 30 L5 16 L8 13 L11 18 L11 6 Q13 2 15 6 L15 15 L17 4 L20 4 L20 15 L23 6 L26 7 L25 18 L28 11 L31 13 L27 27 L23 30Z" fill="#786451"/>',
		"pants":'<path d="M7 4 H27 L29 31 H19 L17 15 L15 31 H5 Z" fill="#59616e"/>',
		"shoes":'<path d="M8 4 H20 V19 L28 22 Q32 24 32 30 H4 V22 L8 18Z" fill="#68503b"/>',
		"potion":'<path d="M12 4 H22 V11 L27 17 Q32 30 17 31 Q2 30 7 17 L12 11Z" fill="#d65858" stroke="#813c3c" stroke-width="1.5"/><path d="M11 4 H23 V8 H11Z" fill="#ab8a59"/><path d="M17 16 V25 M12.5 20.5 H21.5" stroke="white" stroke-width="2"/>'
	}
	var body: String=shapes.get(id,'<rect x="7" y="7" width="20" height="20" rx="3" fill="#74828d"/>')
	var img := Image.new()
	img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="34" height="34" viewBox="0 0 34 34">'+body+'</svg>')
	var tex := ImageTexture.create_from_image(img)
	item_icons[id]=tex
	return tex
func set_item_icon(b: Button,id: String) -> void:
	b.text=""
	if id!="":
		b.icon=item_icon(id)
		b.icon_alignment=HORIZONTAL_ALIGNMENT_CENTER
		b.expand_icon=true
		b.add_theme_constant_override("icon_max_width",32)
		b.tooltip_text=item_name(id)
func build_hud() -> void:
	hud=CanvasLayer.new()
	add_child(hud)
	ui=Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter=Control.MOUSE_FILTER_IGNORE
	hud.add_child(ui)
	var font_theme := Theme.new()
	if ResourceLoader.exists("res://fonts/Latin.ttf") and ResourceLoader.exists("res://fonts/Thai.ttf") and ResourceLoader.exists("res://fonts/Chinese.otf"):
		var latin := load("res://fonts/Latin.ttf") as FontFile
		var thai := load("res://fonts/Thai.ttf") as FontFile
		var chinese := load("res://fonts/Chinese.otf") as FontFile
		latin.fallbacks=[thai,chinese]
		ui_font=latin
		font_theme.default_font=ui_font
	font_theme.default_font_size=18
	ui.theme=font_theme
	hud_stats=label_at(ui,"",Vector2(15,12),Vector2(800,36),Color.WHITE)
	joy=panel(ui,Vector2(26,520),Vector2(140,140),Color(0.8,0.8,0.8,.3))
	joy.mouse_filter=Control.MOUSE_FILTER_IGNORE
	knob=ColorRect.new()
	knob.color=Color(1,1,1,.7)
	knob.position=Vector2(52,52)
	knob.size=Vector2(36,36)
	knob.mouse_filter=Control.MOUSE_FILTER_IGNORE
	joy.add_child(knob)
	attack_button=btn(ui,tr3("โจมตี","Attack","攻击"),Vector2(1120,580),Vector2(130,100),attack)
	bag_button=btn(ui,tr3("กระเป๋า","Bag","背包"),Vector2(1140,20),Vector2(110,50),open_ui)
	btn(ui,"1",Vector2(1020,580),Vector2(80,65),attack)
	btn(ui,"2",Vector2(1020,500),Vector2(80,65),attack)
	btn(ui,"3",Vector2(1120,500),Vector2(80,65),attack)
	start_screen=panel(ui,Vector2(390,190),Vector2(500,340),Color("#e5dac1"))
	label_at(start_screen,"CORPSE WAR | สงครามซากผีดิบ",Vector2(25,25),Vector2(450,50))
	btn(start_screen,"ชาย / Male",Vector2(35,100),Vector2(200,130),func(): enter("Male"))
	btn(start_screen,"หญิง / Female",Vector2(265,100),Vector2(200,130),func(): enter("Female"))
func enter(g: String) -> void:
	gender=g
	avatar.queue_free()
	avatar=person(player,Color("#476e9c") if g=="Male" else Color("#a86b91"),1.0 if g=="Male" else .92)
	start_screen.hide()
	started=true
func open_ui() -> void:
	if ui_open or not started: return
	ui_open=true
	stick=Vector2.ZERO
	joy_id=-1
	fingers.clear()
	workspace=Control.new()
	workspace.position=Vector2(100,70)
	workspace.size=Vector2(1080,580)
	ui.add_child(workspace)
	rebuild()
func close_ui() -> void:
	ui_open=false
	workspace.queue_free()
func redraw() -> void:
	call_deferred("rebuild")
func rebuild() -> void:
	if not ui_open: return
	attack_button.text=tr3("โจมตี","Attack","攻击")
	bag_button.text=tr3("กระเป๋า","Bag","背包")
	for n in workspace.get_children():
		workspace.remove_child(n)
		n.queue_free()
	frame=panel(workspace,Vector2.ZERO,Vector2(1080,580),Color(0.9,.85,.74,.8))
	var names := [tr3("กระเป๋า","Bag","背包"),tr3("คลังเก็บของ","Storage","仓库"),tr3("ข้อมูลตัวละคร","Character","角色"),tr3("สกิล","Skills","技能")]
	for i in range(4):
		btn(frame,names[i],Vector2(10+i*180,10),Vector2(170,40),func(): tab=i; selected=-1; redraw(),Color("#999999") if tab==i else Color("#f2e7cf"))
	btn(frame,["TH","EN","CN"][language],Vector2(885,10),Vector2(85,40),func(): language=(language+1)%3; redraw())
	btn(frame,"X",Vector2(1000,10),Vector2(65,40),close_ui,Color("#d85b55"))
	match tab:
		0: bag_view()
		1: storage_view()
		2: status_view()
		3: skills_view()
	visible_slots=workspace.find_children("InventorySlot*","Button",true,false).size()
func grid(parent: Control,items: Array[String],pg: int,bank: bool) -> void:
	for i in range(100):
		var idx := pg*100+i
		var txt := items[idx] if idx<items.size() else ""
		var b := btn(parent,"",Vector2(48+i%10*43,8+floori(i/10.0)*43),Vector2(40,40),func():
			if bank: bank_selected=idx
			else: selected=idx
			redraw()
		,Color("#999999") if idx==(bank_selected if bank else selected) else Color.WHITE)
		b.name=("StorageSlot" if bank else "InventorySlot")+str(idx)
		set_item_icon(b,txt)
	for i in range(2 if bank else 4):
		btn(parent,str(i+1),Vector2(8+i*47,444),Vector2(43,31),func():
			if bank: bank_page=i
			else: page=i
			redraw()
		,Color("#999999") if pg==i else Color("#f2e7cf"))
	label_at(parent,"%d/%d"%[items.size(),200 if bank else 400],Vector2(420,443),Vector2(100,32))
func bag_view() -> void:
	var left := panel(frame,Vector2(8,60),Vector2(525,510),Color(1,1,1,.18))
	var right := panel(frame,Vector2(545,60),Vector2(527,510),Color(1,1,1,.18))
	btn(left,tr3("อุปกรณ์","Equipment","装备"),Vector2(8,8),Vector2(245,38),func(): fashion=false; redraw())
	btn(left,tr3("แฟชั่น","Fashion","时装"),Vector2(265,8),Vector2(245,38),func(): fashion=true; redraw())
	for i in range(10):
		var key: String=("fashion_" if fashion else "")+gear_keys[i]
		var p := Vector2(12 if i<5 else 270,60+i%5*54)
		var b := btn(left,"",p,Vector2(40,40),func(): gear_selected=key; redraw(),Color("#999999") if gear_selected==key else Color.WHITE)
		set_item_icon(b,str(gear.get(key,"")))
		label_at(left,item_name(gear_keys[i]),p+Vector2(46,0),Vector2(190,40))
	if not fashion:
		for i in range(3):
			var key: String=["buff_pet","mount","buff_other"][i]
			var b := btn(left,"",Vector2(145+i*80,347),Vector2(40,40),func(): gear_selected=key; redraw(),Color("#999999") if gear_selected==key else Color.WHITE)
			set_item_icon(b,str(gear.get(key,"")))
			label_at(left,[tr3("สัตว์บัฟ","Buff pet","宠物"),tr3("สัตว์ขี่","Mount","坐骑"),tr3("บัฟอื่นๆ","Other","增益")][i],Vector2(140+i*80,400),Vector2(80,28))
	btn(left,tr3("ถอดอุปกรณ์ที่เลือก","Unequip selected","卸下装备"),Vector2(8,442),Vector2(505,32),func():
		if gear.has(gear_selected) and inventory.size()<400:
			inventory.append(gear[gear_selected])
			gear.erase(gear_selected)
			redraw()
	)
	label_at(left,tr3("แคช: 0   โบนัสแคช: 0","Cash: 0   Bonus cash: 0","点券: 0   赠送点券: 0"),Vector2(10,477),Vector2(490,30))
	grid(right,inventory,page,false)
	label_at(right,tr3("เงิน: ","Gold: ","金币: ")+str(gold),Vector2(8,478),Vector2(160,28))
	btn(right,tr3("สวมใส่","Equip","装备"),Vector2(180,477),Vector2(160,30),func():
		if selected>=0 and selected<inventory.size():
			var item := inventory[selected]
			if item=="potion":
				hp=mini(100,hp+25)
				inventory.remove_at(selected)
			elif item in gear_keys:
				var key := ("fashion_" if fashion else "")+item
				inventory.remove_at(selected)
				if gear.has(key): inventory.append(gear[key])
				gear[key]=item
			selected=-1
			redraw()
	)
	btn(right,tr3("จัดเรียง","Sort","整理"),Vector2(350,477),Vector2(160,30),func(): inventory.sort(); selected=-1; redraw())
func storage_view() -> void:
	var left := panel(frame,Vector2(8,60),Vector2(525,510),Color(1,1,1,.18))
	var right := panel(frame,Vector2(545,60),Vector2(527,510),Color(1,1,1,.18))
	grid(left,storage,bank_page,true)
	grid(right,inventory,page,false)
	btn(left,tr3("ถอน","Withdraw","取出"),Vector2(310,477),Vector2(200,30),func():
		if bank_selected>=0 and bank_selected<storage.size() and inventory.size()<400:
			inventory.append(storage[bank_selected]); storage.remove_at(bank_selected); bank_selected=-1; redraw()
	)
	btn(right,tr3("ฝาก","Deposit","存入"),Vector2(310,477),Vector2(200,30),func():
		if selected>=0 and selected<inventory.size() and storage.size()<200:
			storage.append(inventory[selected]); inventory.remove_at(selected); selected=-1; redraw()
	)
	btn(left,tr3("เงิน: ","Gold: ","金币: ")+str(bank_gold),Vector2(8,477),Vector2(250,30),money_popup)
	btn(right,"Gold: "+str(gold),Vector2(8,477),Vector2(250,30),money_popup)
func money_popup() -> void:
	var p := panel(frame,Vector2(340,170),Vector2(400,190),Color("#eee1c7"))
	var amount := LineEdit.new()
	amount.position=Vector2(20,35)
	amount.size=Vector2(360,45)
	amount.placeholder_text=tr3("จำนวนเงิน","Amount","金额")
	p.add_child(amount)
	btn(p,tr3("ฝาก","Deposit","存入"),Vector2(20,100),Vector2(170,45),func():
		var n := amount.text.to_int()
		if n>0 and n<=gold: gold-=n; bank_gold+=n; redraw()
	)
	btn(p,tr3("ถอน","Withdraw","取出"),Vector2(210,100),Vector2(170,45),func():
		var n := amount.text.to_int()
		if n>0 and n<=bank_gold: bank_gold-=n; gold+=n; redraw()
	)
func status_view() -> void:
	label_at(frame,tr3("เพศ: %s   เลเวล %d\nHP: %d / 100   MP: 100 / 100\nEXP: %d    โจมตี: 10    ป้องกัน: 0    ความเร็ว: 4–9\nPvE / PvP: ยังอยู่ระหว่างพัฒนา","Gender: %s   Level %d\nHP: %d / 100   MP: 100 / 100\nEXP: %d    ATK: 10    DEF: 0    MOVE: 4–9\nPvE / PvP: Prototype","性别: %s   等级 %d\nHP: %d / 100   MP: 100 / 100\nEXP: %d    攻击: 10    防御: 0    移速: 4–9\nPvE / PvP: 开发中")%[tr3("ชาย","Male","男") if gender=="Male" else tr3("หญิง","Female","女"),1+xp/100,hp,xp],Vector2(40,90),Vector2(950,300))
func skills_view() -> void:
	label_at(frame,tr3("ตัวอย่างอนิเมชัน (ชั่วคราว)","Animation preview (placeholder)","动画预览（占位）"),Vector2(25,85),Vector2(450,70))
	label_at(frame,skill_preview,Vector2(25,175),Vector2(450,70))
	for i in range(3):
		btn(frame,active_skills[i] if active_skills[i]!="" else "—",Vector2(25+i*145,400),Vector2(110,60),func(): active_skills[i]=skill_preview if unlocked.has(skill_preview) else ""; redraw())
		btn(frame,"X",Vector2(137+i*145,400),Vector2(25,30),func(): active_skills[i]=""; redraw())
	label_at(frame,"SP: "+str(skill_points)+"    PP: 0",Vector2(25,485),Vector2(450,35))
	for i in range(2):
		btn(frame,["AOE","Single"][i],Vector2(550+i*250,80),Vector2(240,45),func(): skill_branch=i; redraw(),Color("#999999") if skill_branch==i else Color("#f2e7cf"))
	for i in range(5):
		var key: String=["AOE","Single"][skill_branch]+" "+str(i+1)
		btn(frame,key+(" ✓" if unlocked.has(key) else ""),Vector2(690,145+i*75),Vector2(240,55),func():
			skill_preview=key
			var previous: String=["AOE","Single"][skill_branch]+" "+str(i)
			if skill_points>0 and not unlocked.has(key) and (i==0 or unlocked.has(previous)):
				unlocked[key]=true; skill_points-=1
			redraw()
		)
		if i<4: label_at(frame,"│",Vector2(802,200+i*75),Vector2(30,20))

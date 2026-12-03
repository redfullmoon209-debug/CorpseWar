extends Node3D

var ui: Control
var world: Node3D
var player: Node3D
var camera: Camera3D
var rig: Node3D
var preview: Node3D
var gender := 0
var hair := 0
var face := 0
var skin := 0
var stature := 1.0
var character_name := "Survivor"
var yaw := 0.0
var pitch := 0.45
var distance := 9.0
var active := false
var touches := {}
var move_id := -1
var move_start := Vector2.ZERO
var move_axis := Vector2.ZERO
var pinch := 0.0
var bag: Panel
var bag_grid: GridContainer
var page_label: Label
var page := 0
var selected := -1
var selected_equip := ""
var bag_lang := 0
var bag_tab := 0
var fashion := false
var fashion_equipped := {}
var storage_items := {}
var storage_selected := -1
var storage_page := 0
var gold := 0
var stored_gold := 0
var bag_content: Control
var storage_grid: GridContainer
var bag_status: Label
var bag_labels := {
	"Right weapon":["อาวุธขวา","Right weapon","右手武器"],
	"Left weapon":["อาวุธซ้าย","Left weapon","左手武器"],
	"Mask":["หน้ากาก","Mask","面具"],
	"Cloak":["ผ้าคลุม","Cloak","披风"],
	"Loot robot":["หุ่นเก็บของ","Loot robot","拾取机器人"],
	"Helmet":["หมวก","Helmet","头盔"],
	"Shirt":["เสื้อ","Shirt","上衣"],
	"Gloves":["ถุงมือ","Gloves","手套"],
	"Pants":["กางเกง","Pants","裤子"],
	"Boots":["รองเท้า","Boots","靴子"],
	"Buff pet":["สัตว์บัฟ","Buff pet","增益宠物"],
	"Mount":["สัตว์ขี่","Mount","坐骑"],
	"Other buff":["บัฟอื่นๆ","Other buff","其他增益"]
}
var bag_items := {0:"Starter sword",1:"Survivor shirt"}
var equipped := {}
var equip_buttons := {}
var stick: ColorRect
var knob: ColorRect
var walk_phase := 0.0
var legs: Array[Node3D] = []
var arms: Array[Node3D] = []

func _ready():
	var layer := CanvasLayer.new()
	add_child(layer)
	ui = Control.new()
	layer.add_child(ui)
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_IGNORE
	loading("CORPSE WAR", login)

func reset_ui():
	for child in ui.get_children():
		ui.remove_child(child)
		child.queue_free()
	touches.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	pinch = 0.0

func screen(title: String) -> VBoxContainer:
	reset_ui()
	var bg := ColorRect.new()
	bg.color = Color("#20282c")
	ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	bg.add_child(center)
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var box := VBoxContainer.new()
	box.custom_minimum_size.x = 460
	box.add_theme_constant_override("separation", 14)
	center.add_child(box)
	var label := Label.new()
	label.text = title
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", 36)
	box.add_child(label)
	return box

func button(parent: Node, title: String, action: Callable) -> Button:
	var b := Button.new()
	b.text = title
	b.custom_minimum_size = Vector2(90,44)
	b.pressed.connect(action)
	parent.add_child(b)
	return b

func loading(title: String, next: Callable):
	var box := screen(title)
	var bar := ProgressBar.new()
	box.add_child(bar)
	var tween := create_tween()
	tween.tween_property(bar,"value",100.0,0.7)
	tween.tween_callback(next)

func login():
	var box := screen("CORPSE WAR | Login")
	var field := LineEdit.new()
	field.placeholder_text = "Player ID (local test)"
	box.add_child(field)
	button(box,"Guest / Enter",choose_gender)

func choose_gender():
	var box := screen("Character Selection")
	button(box,"Male",func(): gender = 0; customize())
	button(box,"Female",func(): gender = 1; customize())

func customize():
	var box := screen("Character Creation")
	var name_field := LineEdit.new()
	name_field.placeholder_text = "Character name"
	name_field.text = character_name
	box.add_child(name_field)
	for key in ["Hair","Face","Skin"]:
		var row := HBoxContainer.new()
		box.add_child(row)
		var label := Label.new()
		label.text = key
		row.add_child(label)
		var choices := OptionButton.new()
		for i in range(3):
			choices.add_item(key+" "+str(i+1))
		row.add_child(choices)
		choices.item_selected.connect(func(i):
			match key:
				"Hair": hair = i
				"Face": face = i
				"Skin": skin = i
		)
	var height := HSlider.new()
	height.min_value = 0.85
	height.max_value = 1.15
	height.step = 0.01
	height.value = stature
	box.add_child(height)
	height.value_changed.connect(func(v): stature = v)
	button(box,"Enter World",func():
		character_name = name_field.text.strip_edges()
		if character_name.is_empty():
			character_name = "Survivor"
		loading("Entering world", gameplay)
	)
	button(box,"Back",choose_gender)

func mesh(parent: Node3D, size: Vector3, pos: Vector3, color: Color, sphere := false) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	if sphere:
		var s := SphereMesh.new()
		s.radius = 0.5
		s.height = 1.0
		s.radial_segments = 12
		s.rings = 6
		m.mesh = s
		m.scale = size
	else:
		var b := BoxMesh.new()
		b.size = size
		m.mesh = b
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	m.material_override = mat
	parent.add_child(m)
	m.position = pos
	return m

func human(parent: Node3D):
	var body_color := Color("#455e70") if gender == 0 else Color("#795772")
	var skin_color: Color = [Color("#f4c9a7"),Color("#c99168"),Color("#805338")][skin]
	mesh(parent,Vector3(0.65,0.7,0.38),Vector3(0,1.12,0),body_color)
	mesh(parent,Vector3(0.48+face*0.035,0.53,0.45),Vector3(0,1.75,0),skin_color,true)
	if hair > 0:
		mesh(parent,Vector3(0.49,0.18+hair*0.07,0.46),Vector3(0,1.99,0),Color("#302522"),true)
	for side in [-1,1]:
		var leg := Node3D.new()
		parent.add_child(leg)
		leg.position = Vector3(side*0.17,0.78,0)
		mesh(leg,Vector3(0.24,0.68,0.25),Vector3(0,-0.33,0),Color("#363d43"))
		legs.append(leg)
		var arm := Node3D.new()
		parent.add_child(arm)
		arm.position = Vector3(side*0.43,1.42,0)
		mesh(arm,Vector3(0.2,0.62,0.22),Vector3(0,-0.26,0),skin_color)
		arms.append(arm)
	parent.scale = Vector3.ONE*stature

func gameplay():
	reset_ui()
	world = Node3D.new()
	add_child(world)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color("#829aa5")
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.7
	env.environment = e
	world.add_child(env)
	var sun := DirectionalLight3D.new()
	world.add_child(sun)
	sun.rotation_degrees = Vector3(-55,-30,0)
	mesh(world,Vector3(450,0.2,450),Vector3(0,-0.11,0),Color("#65744c"))
	mesh(world,Vector3(30,0.08,30),Vector3(0,0,0),Color("#a8b7ae"))
	for side in [-1,1]:
		mesh(world,Vector3(30,0.1,0.2),Vector3(0,0.08,side*15),Color("#e5ebc6"))
		mesh(world,Vector3(0.2,0.1,30),Vector3(side*15,0.08,0),Color("#e5ebc6"))
	var rng := RandomNumberGenerator.new()
	rng.seed = 45030
	for kind in range(10):
		var angle := TAU*kind/10.0
		var center := Vector3(cos(angle)*125,0,sin(angle)*125)
		for i in range(11):
			var p := center+Vector3(rng.randf_range(-25,25),0,rng.randf_range(-25,25))
			spawn_mob(p,kind,1.8 if i == 10 else 1.0)
	spawn_mob(Vector3(0,0,-200),10,4.5)
	player = Node3D.new()
	world.add_child(player)
	human(player)
	rig = Node3D.new()
	world.add_child(rig)
	camera = Camera3D.new()
	rig.add_child(camera)
	camera.current = true
	camera.far = 500
	active = true
	hud()
	update_camera()

func spawn_mob(pos: Vector3, kind: int, size_factor: float):
	var mob := Node3D.new()
	world.add_child(mob)
	mob.position = pos
	var c := Color.from_hsv(float(kind)/11.0,0.6,0.72)
	mesh(mob,Vector3(0.9+kind*0.04,1.2,0.6),Vector3(0,0.7,0),c,kind%2==0)
	mesh(mob,Vector3(0.65,0.65,0.65),Vector3(0,1.65,0),c.lightened(0.15),true)
	for side in [-1,1]:
		mesh(mob,Vector3(0.25,0.85,0.25),Vector3(side*0.5,0.9,0),c)
	mob.scale = Vector3.ONE*size_factor
	if size_factor > 1.0:
		var label := Label3D.new()
		label.text = "WORLD BOSS" if kind==10 else "ELITE "+str(kind+1)
		label.position.y = 2.4
		label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		mob.add_child(label)

func hud():
	var name_label := Label.new()
	name_label.text = character_name+"  |  Lv.1  |  HP 100/100"
	name_label.position = Vector2(20,15)
	ui.add_child(name_label)
	var b := button(ui,"Bag",toggle_bag)
	b.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	b.position = Vector2(1160,20)
	stick = ColorRect.new()
	stick.color = Color(1,1,1,0.18)
	stick.size = Vector2(140,140)
	stick.position = Vector2(60,530)
	stick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(stick)
	knob = ColorRect.new()
	knob.color = Color(1,1,1,0.45)
	knob.size = Vector2(48,48)
	knob.position = Vector2(46,46)
	knob.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stick.add_child(knob)
	var hint := Label.new()
	hint.text = "Left: move  |  Right: orbit  |  Pinch: zoom"
	hint.position = Vector2(400,675)
	ui.add_child(hint)
	bag = Panel.new()
	ui.add_child(bag)
	bag.position = Vector2(44,35)
	bag.size = Vector2(1192,650)
	var style := flat(Color(0.94,0.90,0.81,0.80))
	bag.add_theme_stylebox_override("panel",style)
	var theme := Theme.new()
	theme.default_font_size = 18
	for state in ["normal","hover","pressed","focus","disabled"]:
		theme.set_color("font_color" if state == "normal" else "font_"+state+"_color","Button",Color("#292923"))
	theme.set_color("font_color","Label",Color("#292923"))
	theme.set_stylebox("normal","Button",flat(Color("#eee5d1")))
	theme.set_stylebox("hover","Button",flat(Color("#ded7c8")))
	theme.set_stylebox("pressed","Button",flat(Color("#aaa9a5")))
	bag.theme = theme
	draw_bag()
	bag.hide()

func flat(color: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_border_width_all(1)
	style.border_color = Color(0.35,0.35,0.32,0.35)
	return style

func tr3(th: String, en: String, cn: String) -> String:
	return [th,en,cn][bag_lang]

func at(parent: Control, child: Control, pos: Vector2, extent: Vector2):
	parent.add_child(child)
	child.position = pos
	child.size = extent

func fixed_button(parent: Control, text: String, pos: Vector2, extent: Vector2, action: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.pressed.connect(action)
	b.clip_text = true
	at(parent,b,pos,extent)
	return b

func label_at(parent: Control, text: String, pos: Vector2, extent: Vector2) -> Label:
	var l := Label.new()
	l.text = text
	at(parent,l,pos,extent)
	return l

func change_tab(tab: int):
	bag_tab = tab
	selected = -1
	selected_equip = ""
	storage_selected = -1
	draw_bag()

func change_lang(lang: int):
	bag_lang = lang
	draw_bag()

func draw_bag():
	for child in bag.get_children():
		bag.remove_child(child)
		child.queue_free()
	bag_content = Control.new()
	at(bag,bag_content,Vector2.ZERO,bag.size)
	var tabs := [tr3("กระเป๋า","Bag","背包"),tr3("คลังเก็บของ","Storage","仓库"),tr3("ข้อมูลตัวละคร","Character","角色"),tr3("สกิล","Skills","技能")]
	for i in range(4):
		var b := fixed_button(bag_content,tabs[i],Vector2(18+i*170,14),Vector2(164,46),func(): change_tab(i))
		if bag_tab == i:
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	for i in range(3):
		var b := fixed_button(bag_content,["TH","EN","CN"][i],Vector2(895+i*65,14),Vector2(58,46),func(): change_lang(i))
		if bag_lang == i:
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	var close := fixed_button(bag_content,"X",Vector2(1102,14),Vector2(70,46),toggle_bag)
	close.add_theme_stylebox_override("normal",flat(Color("#b94141")))
	close.add_theme_color_override("font_color",Color.WHITE)
	if bag_tab == 0:
		draw_inventory()
	elif bag_tab == 1:
		draw_storage()
	elif bag_tab == 2:
		label_at(bag_content,character_name+"  |  Lv.1",Vector2(35,100),Vector2(900,45))
		label_at(bag_content,"HP 100/100     MP 100/100",Vector2(35,160),Vector2(900,45))
		label_at(bag_content,tr3("ข้อมูลพื้นฐานตัวละคร","Basic character information","角色基本资料"),Vector2(35,220),Vector2(900,45))
	else:
		label_at(bag_content,tr3("ยังไม่มีสกิลที่ปลดล็อก","No skills unlocked","尚未解锁技能"),Vector2(35,110),Vector2(900,45))
	label_at(bag_content,tr3("เงิน: ","Gold: ","金币: ")+str(gold)+"     Cash: 0     Bonus Cash: 0",Vector2(22,600),Vector2(850,38))

const INVENTORY_SLOT := 64.0

func inventory_slot(parent: Control, item: String, pos: Vector2, chosen: bool, action: Callable) -> Button:
	var symbol := "" if item.is_empty() else ("⚔" if item.contains("sword") else "◆")
	var b := fixed_button(parent,symbol,pos,Vector2(INVENTORY_SLOT,INVENTORY_SLOT),action)
	b.tooltip_text = item
	b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if chosen else Color.WHITE))
	return b

func equip_slot(key: String, pos: Vector2, items: Dictionary):
	var caption: String = bag_labels[key][bag_lang]
	var l := label_at(bag_content,caption,pos+Vector2(-22,-22),Vector2(108,22))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",14)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var item := str(items.get(key,""))
	var b := inventory_slot(bag_content,item,pos,selected_equip==key,func():
		selected_equip=key
		selected=-1
		draw_bag()
	)
	b.tooltip_text = caption if item.is_empty() else caption+" : "+item
	equip_buttons[key] = b

func inventory_preview():
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(bag_content,container,Vector2(112,126),Vector2(250,326))
	var viewport := SubViewport.new()
	viewport.size = Vector2i(250,326)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	container.add_child(viewport)
	var stage := Node3D.new()
	viewport.add_child(stage)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color.WHITE
	e.ambient_light_energy = 0.85
	env.environment = e
	stage.add_child(env)
	var light := DirectionalLight3D.new()
	stage.add_child(light)
	light.rotation_degrees = Vector3(-40,-30,0)
	light.light_energy = 0.9
	if is_instance_valid(player):
		var model := player.duplicate() as Node3D
		stage.add_child(model)
		model.position = Vector3.ZERO
		model.rotation = Vector3.ZERO
		for part in model.get_children():
			if part is Node3D:
				part.rotation = Vector3.ZERO
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(0,1.5,4.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.85
	cam.look_at(Vector3(0,1.07*stature,0))
	cam.current = true

func draw_inventory():
	var eq := equipped if not fashion else fashion_equipped
	var equipment_tab := fixed_button(bag_content,tr3("อุปกรณ์","Equipment","装备"),Vector2(18,74),Vector2(220,40),func(): fashion=false; selected_equip=""; draw_bag())
	var fashion_tab := fixed_button(bag_content,tr3("แฟชั่น","Fashion","时装"),Vector2(246,74),Vector2(220,40),func(): fashion=true; selected_equip=""; draw_bag())
	var active_tab := fashion_tab if fashion else equipment_tab
	active_tab.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	equip_buttons.clear()
	inventory_preview()
	var left_keys := ["Right weapon","Left weapon","Mask","Cloak","Loot robot"]
	var right_keys := ["Helmet","Shirt","Gloves","Pants","Boots"]
	for i in range(5):
		equip_slot(left_keys[i],Vector2(30,140+i*86),eq)
		equip_slot(right_keys[i],Vector2(380,140+i*86),eq)
	if not fashion:
		var extra_keys := ["Buff pet","Mount","Other buff"]
		for i in range(3):
			equip_slot(extra_keys[i],Vector2(122+i*82,478),eq)
	for i in range(40):
		var index := page*40+i
		var item := str(bag_items.get(index,""))
		var pos := Vector2(490+(i%10)*68,90+floori(float(i)/10.0)*68)
		inventory_slot(bag_content,item,pos,selected==index,func():
			selected=index
			selected_equip=""
			draw_bag()
		)
	fixed_button(bag_content,"‹",Vector2(490,374),Vector2(64,44),func(): page=maxi(0,page-1); selected=-1; draw_bag())
	label_at(bag_content,str(page+1)+"/10   •   "+str(bag_items.size())+"/400",Vector2(570,374),Vector2(240,44))
	fixed_button(bag_content,"›",Vector2(815,374),Vector2(64,44),func(): page=mini(9,page+1); selected=-1; draw_bag())
	label_at(bag_content,str(bag_items.get(selected,eq.get(selected_equip,""))),Vector2(490,440),Vector2(672,40))
	fixed_button(bag_content,tr3("สวมใส่","Equip","穿戴"),Vector2(490,512),Vector2(162,52),equip_selected)
	fixed_button(bag_content,tr3("ถอดชุดที่เลือก","Unequip","卸下"),Vector2(660,512),Vector2(162,52),func(): unequip(selected_equip))
	fixed_button(bag_content,tr3("จัดเรียง","Sort","整理"),Vector2(830,512),Vector2(162,52),sort_bag)
	fixed_button(bag_content,tr3("ปิด","Close","关闭"),Vector2(1000,512),Vector2(162,52),toggle_bag)

func draw_storage():
	label_at(bag_content,tr3("คลังเก็บของ (ทดสอบ)","Storage (test)","仓库（测试）"),Vector2(22,72),Vector2(550,40))
	label_at(bag_content,tr3("กระเป๋า","Bag","背包"),Vector2(612,72),Vector2(550,40))
	for side in range(2):
		var grid := GridContainer.new()
		grid.columns = 8
		grid.add_theme_constant_override("h_separation",4)
		grid.add_theme_constant_override("v_separation",4)
		at(bag_content,grid,Vector2(22+590*side,118),Vector2(550,350))
		var items := storage_items if side==0 else bag_items
		var p := storage_page if side==0 else page
		for i in range(40):
			var index := p*40+i
			var item := str(items.get(index,""))
			var b := button(grid,"" if item.is_empty() else "◆",func(): select_storage(side,index))
			b.custom_minimum_size = Vector2(INVENTORY_SLOT,INVENTORY_SLOT)
			b.tooltip_text = item
			var chosen := storage_selected==index if side==0 else selected==index
			b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if chosen else Color.WHITE))
		fixed_button(bag_content,"‹",Vector2(22+590*side,470),Vector2(60,42),func(): storage_turn(side,-1))
		label_at(bag_content,str(p+1)+"/10",Vector2(100+590*side,470),Vector2(100,42))
		fixed_button(bag_content,"›",Vector2(210+590*side,470),Vector2(60,42),func(): storage_turn(side,1))
	fixed_button(bag_content,tr3("ฝากไอเทม","Deposit item","存入物品"),Vector2(612,526),Vector2(220,48),func(): transfer_item(false))
	fixed_button(bag_content,tr3("ถอนไอเทม","Withdraw item","取出物品"),Vector2(22,526),Vector2(220,48),func(): transfer_item(true))
	fixed_button(bag_content,tr3("ฝาก/ถอนเงิน","Gold transfer","金币存取"),Vector2(252,526),Vector2(220,48),money_dialog)
	label_at(bag_content,tr3("เงินในคลัง: ","Stored gold: ","仓库金币: ")+str(stored_gold),Vector2(252,570),Vector2(340,28))

func select_storage(side: int, index: int):
	if side == 0:
		storage_selected = index
		selected = -1
	else:
		selected = index
		storage_selected = -1
	draw_bag()

func storage_turn(side: int, step: int):
	if side == 0:
		storage_page = clampi(storage_page+step,0,9)
		storage_selected = -1
	else:
		page = clampi(page+step,0,9)
		selected = -1
	draw_bag()

func transfer_item(withdraw: bool):
	var source := storage_items if withdraw else bag_items
	var target := bag_items if withdraw else storage_items
	var index := storage_selected if withdraw else selected
	if not source.has(index):
		return
	for i in range(400):
		if not target.has(i):
			target[i] = source[index]
			source.erase(index)
			break
	selected = -1
	storage_selected = -1
	draw_bag()

func money_dialog():
	var dialog := ConfirmationDialog.new()
	dialog.title = tr3("ฝาก/ถอนเงิน","Gold transfer","金币存取")
	dialog.ok_button_text = tr3("ฝาก","Deposit","存入")
	dialog.add_button(tr3("ถอน","Withdraw","取出"),true,"withdraw")
	var amount := SpinBox.new()
	amount.min_value = 0
	amount.max_value = 1000000000
	amount.step = 1
	dialog.add_child(amount)
	dialog.confirmed.connect(func(): transfer_gold(int(amount.value),false); dialog.queue_free())
	dialog.custom_action.connect(func(_action): transfer_gold(int(amount.value),true); dialog.queue_free())
	dialog.canceled.connect(dialog.queue_free)
	bag.add_child(dialog)
	dialog.popup_centered(Vector2i(360,160))

func transfer_gold(amount: int, withdraw: bool):
	if withdraw and stored_gold >= amount:
		stored_gold -= amount
		gold += amount
	elif not withdraw and gold >= amount:
		gold -= amount
		stored_gold += amount
	draw_bag()

func toggle_bag():
	bag.visible = not bag.visible
	touches.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	pinch = 0.0

func equip_selected():
	if fashion or not bag_items.has(selected):
		return
	var item := str(bag_items[selected])
	var key := "Right weapon" if item.contains("sword") else "Shirt"
	if equipped.has(key):
		return
	equipped[key] = item
	bag_items.erase(selected)
	selected = -1
	draw_bag()

func unequip(key: String):
	if fashion or not equipped.has(key):
		return
	for i in range(400):
		if not bag_items.has(i):
			bag_items[i] = equipped[key]
			equipped.erase(key)
			selected_equip = ""
			draw_bag()
			return

func sort_bag():
	var items := bag_items.values()
	bag_items.clear()
	for i in range(items.size()):
		bag_items[i] = items[i]
	selected = -1
	draw_bag()

func _input(event):
	if not active or bag.visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			touches[event.index] = event.position
			if event.position.x < 280 and event.position.y > 380 and move_id == -1:
				move_id = event.index
				move_start = event.position
			if touches.size() == 2:
				var vals := touches.values()
				pinch = vals[0].distance_to(vals[1])
		else:
			touches.erase(event.index)
			pinch = 0.0
			if event.index == move_id:
				move_id = -1
				move_axis = Vector2.ZERO
	elif event is InputEventScreenDrag:
		if not touches.has(event.index):
			return
		touches[event.index] = event.position
		if event.index == move_id:
			move_axis = ((event.position-move_start)/60.0).limit_length()
		elif touches.size() == 1:
			yaw -= event.relative.x*0.008
			pitch = clampf(pitch-event.relative.y*0.005,0.12,1.2)
		if touches.size() == 2 and move_id == -1:
			var vals := touches.values()
			var d: float = vals[0].distance_to(vals[1])
			if pinch > 0:
				distance = clampf(distance-(d-pinch)*0.025,3,24)
			pinch = d
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		yaw -= event.relative.x*0.008
		pitch = clampf(pitch-event.relative.y*0.005,0.12,1.2)
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			distance = maxf(3,distance-1)
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			distance = minf(24,distance+1)

func _process(delta):
	if not active:
		return
	var axis := move_axis
	if not bag.visible:
		axis += Vector2(float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A)),float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W)))
	axis = axis.limit_length()
	var direction := Vector3(axis.x,0,axis.y).rotated(Vector3.UP,yaw)
	if direction.length() > 0.05:
		player.position += direction*lerpf(2.5,7.0,axis.length())*delta
		player.position.x = clampf(player.position.x,-224,224)
		player.position.z = clampf(player.position.z,-224,224)
		player.rotation.y = atan2(direction.x,direction.z)
		walk_phase += delta*10.0
		for i in range(2):
			legs[i].rotation.x = sin(walk_phase+i*PI)*0.55
			arms[i].rotation.x = -legs[i].rotation.x
	else:
		for part in legs+arms:
			part.rotation.x = lerpf(part.rotation.x,0,0.2)
	knob.position = Vector2(46,46)+move_axis*44
	update_camera()

func update_camera():
	rig.position = player.position+Vector3(0,1.3,0)
	rig.rotation.y = yaw
	camera.position = Vector3(0,sin(pitch)*distance,cos(pitch)*distance)
	camera.look_at(rig.global_position)

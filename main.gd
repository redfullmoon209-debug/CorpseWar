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
const PROFILE_PATH := "user://corpsewar_profiles.cfg"
var current_account := "guest"
var local_accounts: Dictionary = {}
var creation_model: Node3D
var creation_name: LineEdit
var creation_status: Label
var creation_confirm: Button
var male_button: Button
var female_button: Button
var yaw := 0.0
var pitch := 0.45
var distance := 9.0
var active := false
var touches := {}
var move_id := -1
var move_start := Vector2.ZERO
var move_axis := Vector2.ZERO
var pinch := 0.0
var inventory_model: Node3D
var inventory_yaw := 0.0
var inventory_drag_id := -1
var inventory_mouse_drag := false
var bag: Panel
var bag_grid: GridContainer
var page_label: Label
var page := 0
var selected := -1
var selected_equip := ""
var bag_lang := 0
var bag_tab := 0
var skill_branch := 0
var skill_selected := 0
var skill_slots: Array[int] = [-1,-1,-1]
var skill_slot_selected := 0
var skill_demo_tween: Tween
var skill_demo_fx: Node3D
var skill_job := 0
const SKILL_JOBS := [["เริ่มต้น","Starter","初始"],["Striker","Striker","Striker"],["Ranger","Ranger","Ranger"],["Catalyst","Catalyst","Catalyst"],["Specialist","Specialist","Specialist"]]
const SKILLS := [
	{"id":0,"job":0,"branch":0,"level":1,"starter":true,"radius":2.5,"names":["ฟันกวาด","Sweep","横扫"],"desc":["โจมตีพื้นที่รอบตัว","Area attack around the player","攻击周围区域"]},
	{"id":1,"job":0,"branch":1,"level":1,"starter":true,"radius":2,"names":["ฟันตรง","Slash","直斩"],"desc":["โจมตีเป้าหมายเดียวด้านหน้า","Strike one target ahead","攻击前方单个目标"]},
	{"id":2,"job":0,"branch":1,"level":1,"starter":true,"radius":2,"names":["ฟันหนัก","Heavy Strike","重斩"],"desc":["โจมตีเป้าหมายเดียวด้านหน้า","Strike one target ahead","攻击前方单个目标"]},
	{"id":3,"job":1,"branch":0,"level":10,"starter":false,"radius":3,"names":["ดาบกวาด","Blade Sweep","剑刃横扫"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":4,"job":1,"branch":0,"level":20,"starter":false,"radius":4,"names":["คลื่นดาบ","Blade Wave","剑气"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":5,"job":1,"branch":0,"level":30,"starter":false,"radius":5,"names":["พายุคมดาบ","Blade Storm","剑刃风暴"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":6,"job":1,"branch":1,"level":10,"starter":false,"radius":2,"names":["แทงทะลวง","Piercing Thrust","穿刺"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":7,"job":1,"branch":1,"level":20,"starter":false,"radius":2.5,"names":["ฟันต่อเนื่อง","Combo Strike","连击"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":8,"job":2,"branch":0,"level":10,"starter":false,"radius":4,"names":["กระสุนระเบิด","Explosive Shot","爆裂射击"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":9,"job":2,"branch":0,"level":20,"starter":false,"radius":5,"names":["ยิงกวาด","Barrage","弹幕"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":10,"job":2,"branch":0,"level":30,"starter":false,"radius":6,"names":["ฝนกระสุน","Bullet Rain","弹雨"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":11,"job":2,"branch":1,"level":10,"starter":false,"radius":12,"names":["ยิงแม่นยำ","Precision Shot","精准射击"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":12,"job":2,"branch":1,"level":20,"starter":false,"radius":16,"names":["ยิงทะลุเกราะ","Armor Shot","穿甲射击"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":13,"job":3,"branch":0,"level":10,"starter":false,"radius":4,"names":["ระเบิดเคมี","Chemical Bomb","化学炸弹"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":14,"job":3,"branch":0,"level":20,"starter":false,"radius":5,"names":["หมอกสารเคมี","Chemical Cloud","化学云"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":15,"job":3,"branch":0,"level":30,"starter":false,"radius":6,"names":["ปฏิกิริยาลูกโซ่","Chain Reaction","连锁反应"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":16,"job":3,"branch":1,"level":10,"starter":false,"radius":7,"names":["ลูกบอลสารเคมี","Chemical Orb","化学球"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":17,"job":3,"branch":1,"level":20,"starter":false,"radius":9,"names":["สารกัดกร่อน","Corrosive Shot","腐蚀射击"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":18,"job":4,"branch":0,"level":10,"starter":false,"radius":3,"names":["ค้อนกระแทก","Hammer Smash","重锤冲击"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":19,"job":4,"branch":0,"level":20,"starter":false,"radius":4,"names":["คลื่นสนับสนุน","Support Wave","辅助波"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":20,"job":4,"branch":0,"level":30,"starter":false,"radius":5,"names":["ออร่าป้องกัน","Guard Aura","防御光环"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":21,"job":4,"branch":1,"level":10,"starter":false,"radius":2,"names":["หมัดหนัก","Power Fist","重拳"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]},
	{"id":22,"job":4,"branch":1,"level":20,"starter":false,"radius":2.5,"names":["หมัดต่อเนื่อง","Fist Combo","连续拳"],"desc":["สกิลตัวอย่างหลังเปลี่ยนอาชีพ","Prototype job skill","转职技能示例"]}
]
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
	"Loot robot":["หุ่นเก็บของ","Robot","拾取机器人"],
	"Helmet":["หมวก","Helmet","头盔"],
	"Shirt":["เสื้อ","Shirt","上衣"],
	"Gloves":["ถุงมือ","Gloves","手套"],
	"Pants":["กางเกง","Pants","裤子"],
	"Boots":["รองเท้า","Boots","靴子"],
	"Buff pet":["สัตว์บัฟ","Buff pet","增益宠物"],
	"Mount":["สัตว์ขี่","Mount","坐骑"],
	"Other buff":["บัฟอื่นๆ","Buff","其他增益"]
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
	var root_theme := Theme.new()
	if ResourceLoader.exists("res://fonts/ui_font.tres"):
		root_theme.default_font = load("res://fonts/ui_font.tres") as Font
	root_theme.default_font_size = 18
	ui.theme = root_theme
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
	var config := ConfigFile.new()
	if config.load(PROFILE_PATH) == OK:
		var stored: Variant = config.get_value("profiles","accounts",{})
		if stored is Dictionary:
			local_accounts = stored
	var box := screen("CORPSE WAR | Login")
	var field := LineEdit.new()
	field.placeholder_text = "Player ID (local test)"
	field.text = "" if current_account=="guest" else current_account
	box.add_child(field)
	button(box,"Login / Guest",func():
		current_account = field.text.strip_edges().to_lower()
		if current_account.is_empty():
			current_account = "guest"
		character_selection()
	)
	var note := Label.new()
	note.text = "Local profile test only"
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)

func account_characters() -> Array:
	var records: Array = local_accounts.get(current_account,[])
	return records

func profile_screen(title: String) -> Control:
	reset_ui()
	var bg := ColorRect.new()
	bg.color = Color("#20282c")
	ui.add_child(bg)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var heading := label_at(bg,title,Vector2(35,24),Vector2(1210,52))
	heading.add_theme_color_override("font_color",Color.WHITE)
	heading.add_theme_font_size_override("font_size",32)
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return bg

func profile_text(parent: Control, text: String, pos: Vector2, extent: Vector2) -> Label:
	var l := label_at(parent,text,pos,extent)
	l.add_theme_color_override("font_color",Color("#e9edef"))
	l.add_theme_font_size_override("font_size",20)
	return l

func profile_button(parent: Control, text: String, pos: Vector2, extent: Vector2, tint: Color, action: Callable) -> Button:
	var b := fixed_button(parent,text,pos,extent,action)
	b.add_theme_font_size_override("font_size",24)
	b.add_theme_stylebox_override("normal",flat(tint))
	b.add_theme_stylebox_override("hover",flat(tint.lightened(0.13)))
	b.add_theme_stylebox_override("pressed",flat(tint.darkened(0.2)))
	b.add_theme_color_override("font_color",Color("#161a1c") if tint.get_luminance()>0.42 else Color.WHITE)
	return b

func profile_preview(parent: Control, pos: Vector2, extent: Vector2):
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(parent,container,pos,extent)
	var vp := SubViewport.new()
	vp.size = Vector2i(extent)
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	container.add_child(vp)
	var stage := Node3D.new()
	vp.add_child(stage)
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
	creation_model = Node3D.new()
	stage.add_child(creation_model)
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(0,1.45,5)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 2.95
	cam.look_at(Vector3(0,1.12,0))
	cam.current = true
	refresh_profile_preview()

func refresh_profile_preview():
	if not is_instance_valid(creation_model):
		return
	for child in creation_model.get_children():
		creation_model.remove_child(child)
		child.queue_free()
	human(creation_model,false)

func load_character(record: Dictionary):
	character_name = str(record.get("name","Survivor"))
	gender = clampi(int(record.get("gender",0)),0,1)
	hair = clampi(int(record.get("hair",0)),0,2)
	face = clampi(int(record.get("face",0)),0,2)
	skin = clampi(int(record.get("skin",0)),0,2)
	stature = clampf(float(record.get("height",1.0)),0.85,1.15)

func character_selection(index: int = -1):
	var bg := profile_screen(tr3("เลือกตัวละคร","Character Selection","选择角色"))
	var records := account_characters()
	profile_text(bg,"ID: "+current_account,Vector2(36,82),Vector2(520,32))
	if not records.is_empty():
		index = clampi(index if index>=0 else records.size()-1,0,records.size()-1)
		var record: Dictionary = records[index]
		load_character(record)
		profile_preview(bg,Vector2(410,95),Vector2(440,535))
		profile_text(bg,character_name+"  |  Lv.1",Vector2(870,150),Vector2(370,45))
	else:
		profile_text(bg,tr3("ยังไม่มีตัวละคร","No characters yet","尚无角色"),Vector2(460,300),Vector2(420,50))
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	at(bg,scroll,Vector2(35,130),Vector2(350,420))
	var list := VBoxContainer.new()
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation",8)
	scroll.add_child(list)
	for i in range(records.size()):
		var record: Dictionary = records[i]
		var entry := button(list,str(record.get("name",""))+"  |  Lv.1",func(): character_selection(i))
		entry.custom_minimum_size = Vector2(320,62)
		entry.add_theme_font_size_override("font_size",22)
		if i == index:
			entry.add_theme_stylebox_override("normal",flat(Color("#637b64")))
	profile_button(bg,tr3("สร้างตัวละครใหม่","Create character","创建角色"),Vector2(35,570),Vector2(350,62),Color("#d3cbbb"),begin_creation)
	var enter := profile_button(bg,tr3("เข้าเกม","Enter world","进入游戏"),Vector2(870,570),Vector2(350,62),Color("#ffc629"),func(): loading("Entering world",gameplay))
	enter.disabled = records.is_empty()
	profile_button(bg,tr3("กลับ","Back","返回"),Vector2(35,645),Vector2(160,45),Color("#49545b"),login)

func begin_creation():
	gender = 0
	hair = 0
	face = 0
	skin = 0
	stature = 1.0
	customize()

func select_gender(value: int):
	gender = value
	male_button.text = ("✓ " if gender==0 else "")+tr3("ชาย","Male","男性")
	female_button.text = ("✓ " if gender==1 else "")+tr3("หญิง","Female","女性")
	refresh_profile_preview()

func customize():
	var bg := profile_screen(tr3("สร้างตัวละคร","Character Creation","创建角色"))
	male_button = profile_button(bg,tr3("ชาย","Male","男性"),Vector2(65,128),Vector2(265,86),Color("#eb2027"),func(): select_gender(0))
	female_button = profile_button(bg,tr3("หญิง","Female","女性"),Vector2(65,268),Vector2(265,86),Color("#ffa9c7"),func(): select_gender(1))
	profile_preview(bg,Vector2(345,95),Vector2(480,535))
	profile_text(bg,tr3("ชื่อตัวละคร","Character name","角色名称"),Vector2(850,110),Vector2(365,30))
	creation_name = LineEdit.new()
	creation_name.placeholder_text = tr3("ตั้งชื่อ","Enter name","输入名称")
	creation_name.add_theme_font_size_override("font_size",24)
	creation_name.max_length = 20
	at(bg,creation_name,Vector2(850,147),Vector2(365,54))
	creation_status = profile_text(bg,"",Vector2(850,202),Vector2(365,38))
	creation_status.add_theme_font_size_override("font_size",19)
	creation_name.text_changed.connect(func(_value): validate_creation_name())
	var labels := [tr3("ทรงผม","Hair","发型"),tr3("หน้าตา","Face","脸型"),tr3("สีผิว","Skin","肤色")]
	for i in range(3):
		profile_text(bg,labels[i],Vector2(850,254+i*63),Vector2(138,48))
		var choices := OptionButton.new()
		choices.add_theme_font_size_override("font_size",20)
		for j in range(3):
			choices.add_item(labels[i]+" "+str(j+1))
		at(bg,choices,Vector2(990,254+i*63),Vector2(225,48))
		choices.item_selected.connect(func(v): change_appearance(i,v))
	profile_text(bg,tr3("ความสูง","Height","身高"),Vector2(850,450),Vector2(138,48))
	var height := HSlider.new()
	height.min_value = 0.85
	height.max_value = 1.15
	height.step = 0.01
	height.value = stature
	at(bg,height,Vector2(990,450),Vector2(225,48))
	height.value_changed.connect(func(v):
		stature = v
		refresh_profile_preview()
	)
	creation_confirm = profile_button(bg,tr3("ตกลงเลือก","Confirm","确认创建"),Vector2(850,570),Vector2(365,65),Color("#ffc629"),confirm_creation)
	profile_button(bg,tr3("กลับ","Back","返回"),Vector2(65,570),Vector2(265,65),Color("#49545b"),character_selection)
	select_gender(gender)
	validate_creation_name()

func change_appearance(kind: int, value: int):
	match kind:
		0: hair = value
		1: face = value
		2: skin = value
	refresh_profile_preview()

func name_available(candidate: String) -> bool:
	var normalized := candidate.strip_edges().to_lower()
	for account in local_accounts.values():
		if account is Array:
			for record in account:
				if record is Dictionary and str(record.get("name","")).strip_edges().to_lower()==normalized:
					return false
	return true

func validate_creation_name() -> bool:
	var candidate := creation_name.text.strip_edges()
	var valid := candidate.length()>=2 and candidate.length()<=20
	if not valid:
		creation_status.text = tr3("กรอกชื่อ 2–20 ตัวอักษร","Enter 2–20 characters","请输入2–20个字符")
		creation_status.add_theme_color_override("font_color",Color("#e8e8e8"))
	elif not name_available(candidate):
		valid = false
		creation_status.text = tr3("ชื่อนี้ซ้ำ กรุณาใช้ชื่ออื่น","Name already taken","名称已被使用")
		creation_status.add_theme_color_override("font_color",Color("#ff6666"))
	else:
		creation_status.text = tr3("ใช้ชื่อนี้ได้","Name available","名称可用")
		creation_status.add_theme_color_override("font_color",Color("#66e68b"))
	creation_confirm.disabled = not valid
	return valid

func confirm_creation():
	if not validate_creation_name():
		return
	var records := account_characters().duplicate()
	records.append({"name":creation_name.text.strip_edges(),"gender":gender,"hair":hair,"face":face,"skin":skin,"height":stature})
	var next_accounts := local_accounts.duplicate()
	next_accounts[current_account] = records
	var config := ConfigFile.new()
	config.set_value("profiles","accounts",next_accounts)
	if config.save(PROFILE_PATH) != OK:
		creation_status.text = tr3("บันทึกไม่สำเร็จ","Save failed","保存失败")
		creation_status.add_theme_color_override("font_color",Color("#ff6666"))
		return
	local_accounts = next_accounts
	character_selection(records.size()-1)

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

func human(parent: Node3D, track_animation := true):
	var body_color := Color("#455e70") if gender == 0 else Color("#795772")
	var skin_color: Color = [Color("#f4c9a7"),Color("#c99168"),Color("#805338")][skin]
	mesh(parent,Vector3(0.65,0.7,0.38),Vector3(0,1.12,0),body_color)
	mesh(parent,Vector3(0.48+face*0.035,0.53,0.45),Vector3(0,1.75,0),skin_color,true)
	for side in [-1,1]:
		mesh(parent,Vector3(0.055+face*0.012,0.05,0.035),Vector3(side*0.10,1.79,0.222),Color("#27272a"),true)
	if hair > 0:
		mesh(parent,Vector3(0.49,0.18+hair*0.07,0.46),Vector3(0,1.99,0),Color("#302522"),true)
		if hair == 2:
			mesh(parent,Vector3(0.35,0.36,0.21),Vector3(0,1.75,-0.19),Color("#302522"),true)
	for side in [-1,1]:
		var leg := Node3D.new()
		parent.add_child(leg)
		leg.position = Vector3(side*0.17,0.78,0)
		mesh(leg,Vector3(0.24,0.68,0.25),Vector3(0,-0.33,0),Color("#363d43"))
		if track_animation:
			legs.append(leg)
		var arm := Node3D.new()
		parent.add_child(arm)
		arm.position = Vector3(side*0.43,1.42,0)
		mesh(arm,Vector3(0.2,0.62,0.22),Vector3(0,-0.26,0),skin_color)
		if track_animation:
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
	legs.clear()
	arms.clear()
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
	theme.default_font = ui.theme.default_font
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
	if skill_demo_tween != null and skill_demo_tween.is_valid():
		skill_demo_tween.kill()
	skill_demo_fx = null
	inventory_drag_id = -1
	inventory_mouse_drag = false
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
		draw_character_info()
	else:
		draw_skills()
	label_at(bag_content,tr3("เงิน: ","Gold: ","金币: ")+str(gold)+"     Cash: 0     Bonus Cash: 0",Vector2(22,600),Vector2(850,38))

const INVENTORY_SLOT := 64.0

func inventory_slot(parent: Control, item: String, pos: Vector2, chosen: bool, action: Callable) -> Button:
	var symbol := "" if item.is_empty() else (tr3("ดาบ","Sword","剑") if item.contains("sword") else tr3("เสื้อ","Shirt","上衣"))
	var b := fixed_button(parent,symbol,pos,Vector2(INVENTORY_SLOT,INVENTORY_SLOT),action)
	b.tooltip_text = item
	b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if chosen else Color.WHITE))
	return b

func equip_slot(key: String, pos: Vector2, items: Dictionary):
	var caption: String = bag_labels[key][bag_lang]
	var l := label_at(bag_content,caption,pos+Vector2(-8,-22),Vector2(80,22))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.add_theme_font_size_override("font_size",13)
	l.clip_text = true
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var item := str(items.get(key,""))
	var b := inventory_slot(bag_content,item,pos,selected_equip==key,func():
		selected_equip=key
		selected=-1
		draw_bag()
	)
	b.tooltip_text = caption if item.is_empty() else caption+" : "+item
	equip_buttons[key] = b

func inventory_preview(pos := Vector2(112,126), extent := Vector2(250,326), demo := false):
	var container := SubViewportContainer.new()
	container.stretch = true
	container.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(bag_content,container,pos,extent)
	var viewport := SubViewport.new()
	viewport.size = Vector2i(extent)
	viewport.own_world_3d = true
	viewport.transparent_bg = true
	viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	viewport.gui_disable_input = true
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
		inventory_model = model
		model.rotation = Vector3(0,inventory_yaw,0)
		for part in model.get_children():
			if part is Node3D:
				part.rotation = Vector3.ZERO
	var cam := Camera3D.new()
	stage.add_child(cam)
	cam.position = Vector3(0,1.5,4.0)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	cam.size = 5.6 if demo else 2.85
	if demo:
		cam.position = Vector3(0,3.7,5.5)
	cam.look_at(Vector3(0,1.07*stature,0))
	cam.current = true
	var drag_surface := Control.new()
	drag_surface.mouse_filter = Control.MOUSE_FILTER_STOP
	drag_surface.mouse_default_cursor_shape = Control.CURSOR_DRAG
	at(bag_content,drag_surface,pos,extent)
	drag_surface.gui_input.connect(rotate_inventory_model)

func rotate_inventory_model(event: InputEvent):
	if event is InputEventScreenTouch:
		if event.pressed and inventory_drag_id == -1:
			inventory_drag_id = event.index
		elif not event.pressed and event.index == inventory_drag_id:
			inventory_drag_id = -1
	elif event is InputEventScreenDrag:
		if event.index == inventory_drag_id:
			spin_inventory(event.relative.x)
	elif event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			inventory_mouse_drag = event.pressed
	elif event is InputEventMouseMotion:
		if inventory_mouse_drag and inventory_drag_id == -1 and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			spin_inventory(event.relative.x)

func spin_inventory(dx: float):
	inventory_yaw = fposmod(inventory_yaw+dx*0.018,TAU)
	if is_instance_valid(inventory_model):
		inventory_model.rotation.y = inventory_yaw

func draw_inventory():
	var eq := equipped if not fashion else fashion_equipped
	var equipment_tab := fixed_button(bag_content,tr3("อุปกรณ์","Equipment","装备"),Vector2(18,74),Vector2(220,40),func(): fashion=false; selected_equip=""; draw_bag())
	var fashion_tab := fixed_button(bag_content,tr3("แฟชั่น","Fashion","时装"),Vector2(246,74),Vector2(220,40),func(): fashion=true; selected_equip=""; draw_bag())
	var active_tab := fashion_tab if fashion else equipment_tab
	active_tab.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	equip_buttons.clear()
	inventory_preview()
	var rotate_hint := label_at(bag_content,tr3("ลากเพื่อหมุน","Drag to rotate","拖动旋转"),Vector2(112,440),Vector2(250,24))
	rotate_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	rotate_hint.add_theme_font_size_override("font_size",14)
	var left_keys := ["Right weapon","Left weapon","Mask","Cloak","Loot robot"]
	var right_keys := ["Helmet","Shirt","Gloves","Pants","Boots"]
	for i in range(5):
		equip_slot(left_keys[i],Vector2(30,140+i*86),eq)
		equip_slot(right_keys[i],Vector2(380,140+i*86),eq)
	if not fashion:
		var extra_keys := ["Buff pet","Mount","Other buff"]
		for i in range(3):
			equip_slot(extra_keys[i],Vector2(112+i*86,494),eq)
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

func character_stat_values() -> Dictionary:
	# Prototype values only. No random dodge or combat system is implemented yet.
	var weapon_atk := 10 if equipped.get("Right weapon","") == "Starter sword" else 0
	var armor_def := 5 if equipped.get("Shirt","") == "Survivor shirt" else 0
	return {"HP":"100 / 100","MP":"100 / 100","ATK":str(5+weapon_atk),"DMG":str(5+weapon_atk),"DEF":str(armor_def),"Chem DMG":"0","Chem DEF":"0","Crit Rate":"0%","Crit DMG":"150%","ATK Speed":"1.00 / s","Penetration":"0","Block":"0%","HP Regen":"0 / s","MP Regen":"0 / s","Walk Speed":"2.5 m/s","Run Speed":"7.0 m/s","Range":"—","Resistance":"0%"}

func stat_card(title: String, rows: Array, pos: Vector2):
	var panel := Panel.new()
	panel.add_theme_stylebox_override("panel",flat(Color(1,1,1,0.88)))
	at(bag_content,panel,pos,Vector2(357,238))
	var header := ColorRect.new()
	header.color = Color("#d8d0be")
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	at(panel,header,Vector2.ZERO,Vector2(357,38))
	var heading := label_at(panel,title,Vector2(12,0),Vector2(333,38))
	heading.add_theme_font_size_override("font_size",20)
	for i in range(rows.size()):
		var record: Array = rows[i]
		var y := 40.0+i*31.0
		if i%2==1:
			var stripe := ColorRect.new()
			stripe.color = Color(0.85,0.82,0.75,0.27)
			stripe.mouse_filter = Control.MOUSE_FILTER_IGNORE
			at(panel,stripe,Vector2(1,y),Vector2(355,31))
		var name_label := label_at(panel,str(record[0]),Vector2(12,y),Vector2(221,31))
		name_label.add_theme_font_size_override("font_size",15)
		name_label.clip_text = true
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		var value_label := label_at(panel,str(record[1]),Vector2(235,y),Vector2(110,31))
		value_label.add_theme_font_size_override("font_size",17)
		value_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		value_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER

func draw_character_info():
	var stats := character_stat_values()
	var frame := Panel.new()
	frame.add_theme_stylebox_override("panel",flat(Color(1,1,1,0.32)))
	at(bag_content,frame,Vector2(18,78),Vector2(408,490))
	var heading := label_at(bag_content,character_name,Vector2(30,88),Vector2(384,44))
	heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	heading.add_theme_font_size_override("font_size",25)
	heading.clip_text = true
	var meta := label_at(bag_content,"Lv.1   |   "+(tr3("ชาย","Male","男性") if gender==0 else tr3("หญิง","Female","女性"))+"   |   "+tr3("ผู้เล่นทั่วไป","Survivor","幸存者"),Vector2(30,132),Vector2(384,32))
	meta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	meta.add_theme_font_size_override("font_size",17)
	inventory_preview(Vector2(34,171),Vector2(376,340))
	var hint := label_at(bag_content,tr3("ลากซ้าย-ขวาเพื่อหมุน 360°","Drag to rotate 360°","左右拖动旋转360°"),Vector2(30,520),Vector2(384,36))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint.add_theme_font_size_override("font_size",15)
	stat_card(tr3("พลังชีวิตและมานา","Health & Mana","生命与法力"),[
		["HP · "+tr3("พลังชีวิต","Health","生命"),stats["HP"]],
		["MP · "+tr3("มานา","Mana","法力"),stats["MP"]],
		[tr3("ฟื้นฟู HP","HP Regen","生命恢复"),stats["HP Regen"]],
		[tr3("ฟื้นฟู MP","MP Regen","法力恢复"),stats["MP Regen"]]
	],Vector2(438,78))
	stat_card(tr3("พลังโจมตี","Offense","攻击属性"),[
		["ATK · "+tr3("พลังโจมตี","Attack","攻击力"),stats["ATK"]],
		["DMG · "+tr3("ความเสียหาย","Damage","伤害"),stats["DMG"]],
		[tr3("ความเสียหายเคมี","Chem Damage","化学伤害"),stats["Chem DMG"]],
		[tr3("โอกาสคริติคอล","Critical Rate","暴击率"),stats["Crit Rate"]],
		[tr3("ความเสียหายคริติคอล","Critical Damage","暴击伤害"),stats["Crit DMG"]],
		[tr3("ความเร็วโจมตี","Attack Speed","攻击速度"),stats["ATK Speed"]]
	],Vector2(807,78))
	stat_card(tr3("พลังป้องกัน","Defense","防御属性"),[
		["DEF · "+tr3("ป้องกันกายภาพ","Physical Defense","物理防御"),stats["DEF"]],
		[tr3("ป้องกันเคมี","Chem Defense","化学防御"),stats["Chem DEF"]],
		[tr3("อัตราป้องกันการโจมตี","Block Rate","格挡率"),stats["Block"]],
		[tr3("ความต้านทานสถานะ","Resistance","状态抗性"),stats["Resistance"]]
	],Vector2(438,330))
	stat_card(tr3("ความสามารถเพิ่มเติม","Utility","辅助属性"),[
		[tr3("ความเร็วเดิน","Walk Speed","步行速度"),stats["Walk Speed"]],
		[tr3("ความเร็ววิ่ง","Run Speed","奔跑速度"),stats["Run Speed"]],
		[tr3("ระยะโจมตี","Attack Range","攻击距离"),stats["Range"]],
		[tr3("เจาะเกราะ","Penetration","护甲穿透"),stats["Penetration"]]
	],Vector2(807,330))
	var note := label_at(bag_content,tr3("ค่าสถานะทดสอบ — ยังไม่ใช่ระบบต่อสู้จริง","Prototype stats — combat not yet implemented","测试属性 — 战斗系统尚未实现"),Vector2(438,574),Vector2(726,25))
	note.add_theme_font_size_override("font_size",13)

func skill_name(id: int) -> String:
	return str(SKILLS[id]["names"][bag_lang])

func visible_skill_ids() -> Array[int]:
	var ids: Array[int] = []
	for record in SKILLS:
		if int(record["job"])==skill_job and int(record["branch"])==skill_branch:
			ids.append(int(record["id"]))
	return ids

func set_skill_job(job: int):
	skill_job = job
	skill_branch = 0
	var ids := visible_skill_ids()
	if not ids.is_empty():
		skill_selected = ids[0]
	draw_bag()

func set_skill_branch(branch: int):
	skill_branch = branch
	var ids := visible_skill_ids()
	if not ids.is_empty():
		skill_selected = ids[0]
	draw_bag()

func select_skill(id: int):
	skill_selected = id
	draw_bag()

func choose_skill_slot(index: int):
	skill_slot_selected = index
	draw_bag()

func install_skill():
	if not bool(SKILLS[skill_selected]["starter"]):
		return
	for i in range(3):
		if skill_slots[i]==skill_selected:
			skill_slots[i]=-1
	skill_slots[skill_slot_selected]=skill_selected
	draw_bag()

func remove_skill(index: int):
	skill_slots[index]=-1
	draw_bag()

func skill_label(parent: Control, caption: String, pos: Vector2, extent: Vector2, font_size: int) -> Label:
	var l := label_at(parent,caption,pos,extent)
	l.add_theme_font_size_override("font_size",font_size)
	l.clip_text = true
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l

func draw_skills():
	var item: Dictionary = SKILLS[skill_selected]
	var preview_frame := Panel.new()
	preview_frame.add_theme_stylebox_override("panel",flat(Color(1,1,1,0.44)))
	at(bag_content,preview_frame,Vector2(18,78),Vector2(455,507))
	skill_label(bag_content,tr3("ตัวอย่างสกิล","Skill Preview","技能预览"),Vector2(34,83),Vector2(420,36),23)
	inventory_preview(Vector2(34,125),Vector2(423,260),true)
	var detail := skill_label(bag_content,skill_name(skill_selected),Vector2(34,390),Vector2(420,38),23)
	detail.add_theme_color_override("font_color",Color("#302e28"))
	skill_label(bag_content,str(item["desc"][bag_lang]),Vector2(34,430),Vector2(420,34),16)
	var range_caption := tr3("รัศมีตัวอย่าง","Preview radius","示例半径") if int(item["branch"])==0 else tr3("ระยะตัวอย่าง","Preview range","示例距离")
	skill_label(bag_content,range_caption+" : "+str(item["radius"])+" m",Vector2(34,465),Vector2(420,30),16)
	fixed_button(bag_content,tr3("เล่นท่าตัวอย่าง","Play preview","播放预览"),Vector2(34,511),Vector2(423,56),play_skill_demo)
	for job in range(5):
		var job_button := fixed_button(bag_content,str(SKILL_JOBS[job][bag_lang]),Vector2(490+job*138,78),Vector2(130,44),func(): set_skill_job(job))
		job_button.add_theme_font_size_override("font_size",17)
		if skill_job==job:
			job_button.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	var aoe := fixed_button(bag_content,tr3("AOE · โจมตีหมู่","AOE · Area","AOE · 群攻"),Vector2(490,130),Vector2(333,44),func(): set_skill_branch(0))
	var single := fixed_button(bag_content,tr3("Single · เป้าหมายเดียว","Single · Target","Single · 单体"),Vector2(833,130),Vector2(339,44),func(): set_skill_branch(1))
	var active_branch := aoe if skill_branch==0 else single
	active_branch.add_theme_stylebox_override("normal",flat(Color("#aaa9a5")))
	skill_label(bag_content,tr3("สายสกิลและเงื่อนไข","Skill path & requirements","技能路线与条件"),Vector2(490,179),Vector2(682,28),16)
	var ids := visible_skill_ids()
	for i in range(ids.size()):
		var id: int = ids[i]
		var record: Dictionary = SKILLS[id]
		var x := 490.0+i*232.0
		if i>0 and skill_job!=0:
			var line := ColorRect.new()
			line.color = Color("#928a7a")
			line.mouse_filter = Control.MOUSE_FILTER_IGNORE
			at(bag_content,line,Vector2(x-23,245),Vector2(23,3))
		var unlocked: bool = record["starter"]
		var b := fixed_button(bag_content,skill_name(id),Vector2(x,212),Vector2(218,66),func(): select_skill(id))
		b.add_theme_font_size_override("font_size",20)
		b.add_theme_stylebox_override("normal",flat(Color("#b7c9ae") if skill_selected==id else (Color.WHITE if unlocked else Color("#d6d1c8"))))
		b.tooltip_text = str(record["desc"][bag_lang])
		var state := tr3("พร้อมใช้","Available","可用") if unlocked else tr3("ยังล็อก","Locked","未解锁")
		var status := skill_label(bag_content,state,Vector2(x,280),Vector2(218,28),15)
		status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		status.add_theme_color_override("font_color",Color("#2f6937") if unlocked else Color("#85443c"))
		var requirement := "Lv."+str(record["level"])
		if not unlocked:
			requirement += " / "+tr3("ต้องเปลี่ยนอาชีพ","Job required","需转职") if int(record["level"])==10 else " / "+tr3("สกิลก่อนหน้า","Previous skill","前置技能")
		var req := skill_label(bag_content,requirement,Vector2(x,310),Vector2(218,34),14)
		req.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skill_label(bag_content,tr3("ช่องติดตั้งสกิล (เลือกได้ 3 ช่อง)","Quick slots (3 skills)","快捷技能（3格）"),Vector2(490,354),Vector2(682,38),19)
	for i in range(3):
		var x := 490.0+i*232.0
		var id: int = skill_slots[i]
		var caption := str(i+1)+"  "+(skill_name(id) if id>=0 else tr3("ว่าง","Empty","空"))
		var b := fixed_button(bag_content,caption,Vector2(x,400),Vector2(180,68),func(): choose_skill_slot(i))
		b.add_theme_stylebox_override("normal",flat(Color("#aaa9a5") if skill_slot_selected==i else Color.WHITE))
		var remove := fixed_button(bag_content,"X",Vector2(x+184,400),Vector2(34,68),func(): remove_skill(i))
		remove.disabled = id<0
		remove.add_theme_stylebox_override("normal",flat(Color("#b94141")))
		remove.add_theme_color_override("font_color",Color.WHITE)
	var install := fixed_button(bag_content,tr3("ติดตั้งสกิล","Assign skill","装备技能"),Vector2(490,485),Vector2(682,52),install_skill)
	install.disabled = not bool(item["starter"])
	skill_label(bag_content,tr3("สกิลและระยะเป็นตัวอย่างทดสอบ ยังไม่ใช่ระบบต่อสู้จริง","Prototype skills and ranges; combat not implemented","测试技能与距离，尚未实现战斗"),Vector2(490,550),Vector2(682,35),14)

func play_skill_demo():
	if not is_instance_valid(inventory_model):
		return
	if skill_demo_tween != null and skill_demo_tween.is_valid():
		skill_demo_tween.kill()
	if is_instance_valid(skill_demo_fx):
		skill_demo_fx.queue_free()
	var stage := inventory_model.get_parent() as Node3D
	if stage == null:
		return
	var item: Dictionary = SKILLS[skill_selected]
	var aoe := int(item["branch"])==0
	inventory_model.rotation = Vector3(0,0,0)
	skill_demo_fx = Node3D.new()
	stage.add_child(skill_demo_fx)
	var effect := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = [Color("#f6aa39"),Color("#dd514a"),Color("#9669d9"),Color("#4ca6e5"),Color("#6abd88")][skill_job]
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	effect.material_override = mat
	skill_demo_fx.add_child(effect)
	if aoe:
		var ring := TorusMesh.new()
		ring.inner_radius = 0.88
		ring.outer_radius = 1.0
		ring.rings = 24
		ring.ring_segments = 12
		effect.mesh = ring
		effect.position.y = 0.08
		effect.scale = Vector3(0.25,0.15,0.25)
	else:
		var target := mesh(skill_demo_fx,Vector3(0.45,1.1,0.45),Vector3(0,0.55,1.65),Color("#52626a"))
		var slash := BoxMesh.new()
		slash.size = Vector3(0.10,0.18,1.1)
		effect.mesh = slash
		effect.position = Vector3(0,1.05,0.65)
		effect.rotation.z = 0.6
		target.visible = true
	skill_demo_tween = inventory_model.create_tween()
	if aoe:
		skill_demo_tween.tween_property(inventory_model,"rotation:y",TAU,0.65)
		skill_demo_tween.parallel().tween_property(effect,"scale",Vector3(2.1,0.15,2.1),0.65)
	else:
		skill_demo_tween.tween_property(inventory_model,"rotation:y",-0.65,0.18)
		skill_demo_tween.tween_property(inventory_model,"rotation:y",0.65,0.18)
		skill_demo_tween.parallel().tween_property(effect,"position:z",1.65,0.18)
		skill_demo_tween.tween_property(inventory_model,"rotation:y",0.0,0.2)
	skill_demo_tween.tween_callback(func():
		if is_instance_valid(skill_demo_fx):
			skill_demo_fx.queue_free()
		if is_instance_valid(inventory_model):
			inventory_model.rotation.y=inventory_yaw
	)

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
			var b := button(grid,"" if item.is_empty() else (tr3("ดาบ","Sword","剑") if item.contains("sword") else tr3("เสื้อ","Shirt","上衣")),func(): select_storage(side,index))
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
	inventory_drag_id = -1
	inventory_mouse_drag = false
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

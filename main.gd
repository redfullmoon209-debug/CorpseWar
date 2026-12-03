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
	bag.position = Vector2(180,70)
	bag.size = Vector2(920,580)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.91,0.86,0.73,0.96)
	bag.add_theme_stylebox_override("panel",style)
	var root := VBoxContainer.new()
	bag.add_child(root)
	root.position = Vector2(16,12)
	root.size = Vector2(888,550)
	var top := HBoxContainer.new()
	root.add_child(top)
	button(top,"Bag",func(): pass)
	button(top,"Close X",toggle_bag)
	var columns := HBoxContainer.new()
	root.add_child(columns)
	var left := VBoxContainer.new()
	columns.add_child(left)
	for key in ["Right weapon","Left weapon","Mask","Cloak","Loot robot"]:
		equip_buttons[key] = button(left,key,func(): unequip(key))
	var right := VBoxContainer.new()
	columns.add_child(right)
	for key in ["Helmet","Shirt","Gloves","Pants","Boots"]:
		equip_buttons[key] = button(right,key,func(): unequip(key))
	bag_grid = GridContainer.new()
	bag_grid.columns = 8
	columns.add_child(bag_grid)
	var controls := HBoxContainer.new()
	root.add_child(controls)
	button(controls,"<",func(): page=maxi(0,page-1); refresh_bag())
	page_label = Label.new()
	controls.add_child(page_label)
	button(controls,">",func(): page=mini(9,page+1); refresh_bag())
	button(controls,"Equip",equip_selected)
	button(controls,"Sort",sort_bag)
	var money := Label.new()
	money.text = "Gold 0 | Cash 0 | Bonus Cash 0"
	money.modulate = Color("#303030")
	root.add_child(money)
	refresh_bag()
	bag.hide()

func toggle_bag():
	bag.visible = not bag.visible
	touches.clear()
	move_id = -1
	move_axis = Vector2.ZERO
	pinch = 0.0

func refresh_bag():
	for child in bag_grid.get_children():
		bag_grid.remove_child(child)
		child.queue_free()
	for i in range(40):
		var index := page*40+i
		var item := str(bag_items.get(index,""))
		var b := button(bag_grid,item if not item.is_empty() else str(index+1),func(): selected=index; refresh_bag())
		b.custom_minimum_size = Vector2(64,44)
		var style := StyleBoxFlat.new()
		style.bg_color = Color("#a6a6a6") if selected==index else Color.WHITE
		b.add_theme_stylebox_override("normal",style)
		b.add_theme_color_override("font_color",Color("#222222"))
	page_label.text = str(page+1)+"/10"
	page_label.modulate = Color("#222222")

func equip_selected():
	if not bag_items.has(selected):
		return
	var item := str(bag_items[selected])
	var key := "Right weapon" if item.contains("sword") else "Shirt"
	if equipped.has(key):
		return
	equipped[key] = item
	bag_items.erase(selected)
	equip_buttons[key].text = key+": "+item
	refresh_bag()

func unequip(key: String):
	if not equipped.has(key):
		return
	for i in range(400):
		if not bag_items.has(i):
			bag_items[i] = equipped[key]
			equipped.erase(key)
			equip_buttons[key].text = key
			refresh_bag()
			return

func sort_bag():
	var items := bag_items.values()
	bag_items.clear()
	for i in range(items.size()):
		bag_items[i] = items[i]
	refresh_bag()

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

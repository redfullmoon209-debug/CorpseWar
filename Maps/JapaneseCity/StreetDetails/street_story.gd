extends Node3D
# Fixed, modular street dressing for the reference's abandoned junction.
# All dimensions in metres; local coordinates share the parent city origin.
var mats: Dictionary = {}
var batches: Dictionary = {}
const DIR = "res://Maps/JapaneseCity/Textures/"

func _ready() -> void:
	_palette()
	_bus(Vector3(-5.5,0.0,-26.0))
	_traffic_light(Vector3(-12.3,0.18,-12.3),0.0)
	_traffic_light(Vector3(12.3,0.18,12.3),PI)
	_traffic_light(Vector3(12.3,0.18,-12.3),-PI/2.0)
	_traffic_light(Vector3(-12.3,0.18,12.3),PI/2.0)
	_guardrail(Vector3(-11.9,0.0,21.0),0.0,5.6)
	_guardrail(Vector3(11.9,0.0,-22.0),0.0,5.6)
	_guardrail(Vector3(26.0,0.0,-11.9),PI/2.0,7.2)
	_barrier(Vector3(6.8,0.0,-18.0),0.12)
	_barrier(Vector3(-7.1,0.0,19.0),-0.15)
	_storefront()
	_flush_batches()

func _mat(key: String, color: Color, rough: float, metal: float=0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = rough
	m.metallic = metal
	mats[key] = m
	return m

func _textured(key: String, source: String, tint: Color, rough: float, metal: float=0.0) -> void:
	var m := _mat(key,tint,rough,metal)
	m.albedo_texture = load(DIR+source+"_base.jpg") as Texture2D
	m.normal_enabled = true
	m.normal_texture = load(DIR+source+"_normal.png") as Texture2D
	m.normal_scale = 0.8
	m.uv1_scale = Vector3(2,2,2)

func _palette() -> void:
	_textured("steel","steel",Color(0.65,0.72,0.75),0.68,0.55)
	_textured("rust","rust",Color(0.68,0.63,0.60),0.91,0.20)
	_textured("bus","paint_cream",Color(0.72,0.75,0.73),0.70,0.10)
	_textured("red","paint_red",Color(0.67,0.70,0.70),0.76,0.10)
	_textured("concrete","concrete",Color(0.65,0.73,0.78),0.92)
	_mat("rubber",Color("#242729"),0.98)
	_mat("void",Color("#141c20"),0.95)
	_mat("glass",Color("#283a42"),0.22,0.12)
	_mat("yellow",Color("#807044"),0.86)
	_mat("green",Color("#486252"),0.77)
	_mat("white",Color("#a0a5a3"),0.82)
	var red_light := _mat("signal_red",Color("#a84932"),0.39)
	red_light.emission_enabled = true
	red_light.emission = Color("#e24021")
	red_light.emission_energy_multiplier = 0.8

func _box(p: Vector3, size: Vector3, key: String, yaw: float=0.0) -> void:
	_queue("box",key,Transform3D(Basis(Vector3.UP,yaw).scaled(size),p))

func _rod(a: Vector3, b: Vector3, radius: float, key: String) -> void:
	var delta := b-a
	var axis := delta.normalized()
	var side := axis.cross(Vector3.FORWARD)
	if side.length_squared() < 0.01:
		side = axis.cross(Vector3.RIGHT)
	side = side.normalized()
	var third := side.cross(axis).normalized()
	var basis := Basis(side*radius*2.0,axis*delta.length(),third*radius*2.0)
	_queue("cylinder",key,Transform3D(basis,(a+b)*0.5))

func _queue(shape: String,key: String,t: Transform3D) -> void:
	var id := shape+":"+key
	if not batches.has(id):
		batches[id] = []
	batches[id].append(t)

func _flush_batches() -> void:
	for id in batches:
		var keys: PackedStringArray = str(id).split(":")
		var mesh: PrimitiveMesh
		if keys[0] == "box":
			var b := BoxMesh.new()
			b.size = Vector3.ONE
			mesh = b
		else:
			var c := CylinderMesh.new()
			c.top_radius = 0.5
			c.bottom_radius = 0.5
			c.height = 1.0
			c.radial_segments = 12
			mesh = c
		mesh.material = mats[keys[1]]
		var transforms: Array = batches[id]
		var mm := MultiMesh.new()
		mm.transform_format = MultiMesh.TRANSFORM_3D
		mm.mesh = mesh
		mm.instance_count = transforms.size()
		for i in range(transforms.size()):
			mm.set_instance_transform(i,transforms[i])
		var batch := MultiMeshInstance3D.new()
		batch.name = "Detail_"+keys[0]+"_"+keys[1]
		batch.multimesh = mm
		add_child(batch)

func _collision(p: Vector3,size: Vector3,yaw: float=0.0) -> void:
	var body := get_parent().get_node("Collision") as StaticBody3D
	var shape := BoxShape3D.new()
	shape.size = size
	var node := CollisionShape3D.new()
	node.shape = shape
	node.position = p
	node.rotation.y = yaw
	body.add_child(node)

func _bus(p: Vector3) -> void:
	# Abandoned 10.2 m Japanese transit bus: wheels, floor, pillars, glazing,
	# roof, split doors, bumpers and layered trim. Missing panels expose cabin.
	_box(p+Vector3(0,0.65,0),Vector3(2.46,0.35,10.0),"rust")
	_box(p+Vector3(0,1.10,0),Vector3(2.48,1.0,10.15),"bus")
	_box(p+Vector3(0,1.42,0),Vector3(2.51,0.20,10.18),"red")
	_box(p+Vector3(0,2.92,0),Vector3(2.38,0.29,10.05),"bus")
	_box(p+Vector3(0,3.12,0.8),Vector3(1.75,0.12,2.3),"steel")
	for side in [-1.0,1.0]:
		for i in range(7):
			var z := -4.45+float(i)*1.48
			_box(p+Vector3(side*1.22,2.22,z-0.68),Vector3(0.10,1.24,0.12),"rust")
			if i != 2 and i != 5:
				_box(p+Vector3(side*1.18,2.20,z),Vector3(0.035,1.12,1.32),"glass")
			else:
				_box(p+Vector3(side*0.88,2.17,z),Vector3(0.05,0.76,0.80),"void")
				_box(p+Vector3(side*1.18,1.79,z-0.28),Vector3(0.04,0.25,0.48),"glass")
			_box(p+Vector3(side*1.26,1.64,z),Vector3(0.06,0.08,1.40),"steel")
		for z in [-3.15,3.05]:
			_rod(p+Vector3(side*0.93,0.48,z),p+Vector3(side*1.31,0.48,z),0.48,"rubber")
			_rod(p+Vector3(side*1.30,0.48,z),p+Vector3(side*1.34,0.48,z),0.26,"rust")
		_box(p+Vector3(side*1.25,0.46,0.1),Vector3(0.08,0.22,4.3),"rust")
	for end in [-1.0,1.0]:
		_box(p+Vector3(0,1.14,end*5.08),Vector3(2.4,0.91,0.12),"bus")
		_box(p+Vector3(0,2.22,end*5.04),Vector3(2.23,1.15,0.10),"glass")
		_box(p+Vector3(0,2.20,end*5.11),Vector3(0.10,1.18,0.08),"rust")
		_box(p+Vector3(0,0.54,end*5.18),Vector3(2.52,0.24,0.24),"rust")
		for x in [-0.91,0.91]:
			_box(p+Vector3(x,0.90,end*5.16),Vector3(0.34,0.19,0.08),"white" if end > 0.0 else "red")
	_box(p+Vector3(0,2.78,5.13),Vector3(1.72,0.18,0.06),"void")
	_collision(p+Vector3(0,1.55,0),Vector3(2.55,3.1,10.35))

func _traffic_light(p: Vector3,yaw: float) -> void:
	var b := Basis(Vector3.UP,yaw)
	_rod(p,p+Vector3.UP*5.6,0.11,"steel")
	_rod(p+Vector3.UP*5.4,p+b*Vector3(4.1,5.4,0),0.075,"steel")
	_box(p+b*Vector3(3.80,5.04,0),Vector3(0.98,0.31,0.29),"void",yaw)
	for i in range(3):
		var q := p+b*Vector3(3.48+float(i)*0.31,5.04,0.17)
		_box(q,Vector3(0.24,0.24,0.11),"signal_red" if i == 0 else "rubber",yaw)
		_box(q+Vector3.UP*0.15,Vector3(0.27,0.08,0.23),"void",yaw)
	_box(p+Vector3.UP*0.8,Vector3(0.32,0.45,0.27),"rust")
	_collision(p+Vector3.UP*0.9,Vector3(0.25,1.8,0.25))

func _guardrail(p: Vector3,yaw: float,length: float) -> void:
	var b := Basis(Vector3.UP,yaw)
	for i in range(4):
		_box(p+b*Vector3(0,0.45,-length*0.5+length*float(i)/3.0),Vector3(0.11,0.90,0.14),"rust",yaw)
	_box(p+Vector3.UP*0.70,Vector3(0.16,0.19,length),"steel",yaw)
	_box(p+Vector3.UP*0.49,Vector3(0.13,0.14,length),"rust",yaw)
	_collision(p+Vector3.UP*0.42,Vector3(0.22,0.84,length),yaw)

func _barrier(p: Vector3,yaw: float) -> void:
	var b := Basis(Vector3.UP,yaw)
	for x in [-0.74,0.74]:
		_box(p+b*Vector3(x,0.36,0),Vector3(0.09,0.72,0.12),"rust",yaw)
		_box(p+b*Vector3(x,0.07,0),Vector3(0.20,0.14,0.68),"rust",yaw)
	_box(p+Vector3.UP*0.66,Vector3(1.7,0.26,0.12),"void",yaw)
	for i in range(5):
		_box(p+b*Vector3(-0.65+float(i)*0.32,0.66,0.073),Vector3(0.18,0.25,0.025),"yellow",yaw)
	_collision(p+Vector3.UP*0.43,Vector3(1.7,0.86,0.7),yaw)

func _storefront() -> void:
	# Weathered Japanese commercial trim on the east shop facing the junction.
	# Preserve existing glazing, signs and core building geometry.
	var z := 36.5
	for i in range(3):
		var key: String = ["green","white","red"][i]
		_box(Vector3(52.0,3.13+float(i)*0.11,z-1.49),Vector3(23.0,0.105,0.055),key)
	for x in [38.0,66.0]:
		_box(Vector3(x,1.8,z-0.23),Vector3(0.10,2.75,0.10),"rust")
	# Grounded debris at shop edges, away from crossing/road centre.
	var rng := RandomNumberGenerator.new()
	rng.seed = 31742
	for i in range(42):
		var x := rng.randf_range(36.0,67.0)
		var y := rng.randf_range(0.035,0.095)
		var zz := rng.randf_range(33.4,34.5)
		_box(Vector3(x,0.18+y*0.5,zz),Vector3(rng.randf_range(0.09,0.40),y,rng.randf_range(0.08,0.34)),"concrete" if i%3 else "rust",rng.randf_range(0,TAU))

extends Node3D
# Independent in-engine quarantine vault; front faces local +Z.
var caption: String="WARP / QUARANTINE"
var mats: Dictionary={}
var batches: Dictionary={}
var box:=BoxMesh.new()
var rng:=RandomNumberGenerator.new()

func _ready() -> void:
	box.size=Vector3.ONE
	rng.seed=8251
	_weather("concrete","#777970",0.0,0.94)
	_weather("iron","#51483f",0.6,0.83)
	_weather("door","#625951",0.6,0.8)
	_weather("rust","#694a35",0.42,0.88)
	_flat("dark","#212a2a")
	_flat("glass","#334a4b")
	_flat("scratch","#8d9c98")
	_flat("yellow","#b49a43")
	_flat("lamp","#c0d89a",true)
	# Thick cracked concrete frame and inset side windows.
	for side in [-1.0,1.0]:
		_block(Vector3(side*2.75,2.18,0),Vector3(0.65,4.36,0.95),"concrete")
		_block(Vector3(side*1.99,0.35,0),Vector3(0.86,0.70,0.84),"concrete")
		_block(Vector3(side*1.99,2.18,-0.23),Vector3(0.84,3.04,0.13),"dark")
		for yy in [0.82,3.72]:
			_block(Vector3(side*1.99,yy,0.03),Vector3(0.94,0.11,0.14),"iron")
		for xx in [-0.42,0.42]:
			_block(Vector3(side*1.99+xx,2.28,0.03),Vector3(0.10,2.9,0.14),"iron")
		# Broken window shards represented by actual triangles around a dark opening.
		var st:=_batch("glass")
		for k in range(5):
			var y: float=0.92+float(k)*0.53
			var x: float=side*1.99
			for v in [Vector3(x-0.35,y,0.08),Vector3(x-0.35,y+0.45,0.08),Vector3(x+rng.randf_range(-0.12,0.18),y+0.23,0.08)]:
				st.set_normal(Vector3.FORWARD)
				st.add_vertex(v)
			for v in [Vector3(x+0.35,y+0.45,0.08),Vector3(x+0.35,y,0.08),Vector3(x+rng.randf_range(-0.18,0.12),y+0.16,0.08)]:
				st.set_normal(Vector3.BACK)
				st.add_vertex(v)
		for j in range(4):
			var y: float=0.42+float(j)*1.02
			_block(Vector3(side*2.75,y,0.52),Vector3(0.28,0.42,0.10),"rust")
			for bolt in [-1.0,1.0]:
				_cylinder(Vector3(side*2.75,y+bolt*0.13,0.60),0.055,0.09,"iron",true)
		# Industrial pipework across the concrete shoulders.
		var x: float=side*2.48
		_pipe(Vector3(x,0.25,0.65),Vector3(x,3.65,0.65),0.10)
		_pipe(Vector3(x,3.65,0.65),Vector3(side*2.10,4.03,0.65),0.10)
		_pipe(Vector3(side*2.10,4.03,0.65),Vector3(side*1.18,4.03,0.65),0.10)
		for y in [0.9,2.4,3.5]:
			_cylinder(Vector3(x,y,0.65),0.14,0.10,"iron",false)
		for j in range(3):
			_block(Vector3(side*1.99-0.28+float(j)*0.26,0.35,0.46),Vector3(0.12,0.45,0.025),"yellow",0.48)
	_block(Vector3(0,4.03,0),Vector3(5.1,0.68,0.95),"concrete")
	_block(Vector3(0,0.10,0),Vector3(3.08,0.20,1.08),"iron")
	_block(Vector3(0,2.02,-0.17),Vector3(3.08,3.78,0.55),"dark")
	for side in [-1.0,1.0]:
		_block(Vector3(side*1.43,2.05,0.18),Vector3(0.26,3.78,0.48),"iron")
		for i in range(8):
			_cylinder(Vector3(side*1.43,0.48+float(i)*0.45,0.47),0.048,0.09,"rust",true)
	_block(Vector3(0,3.82,0.18),Vector3(2.88,0.26,0.48),"iron")
	# Oval-looking vault disk with a raised ring, hinges and mechanical handwheel.
	_cylinder(Vector3(0,1.99,0.16),1.33,0.36,"iron",true,1.23)
	_cylinder(Vector3(0,1.99,0.39),1.22,0.16,"door",true,1.23)
	for i in range(18):
		var a:=TAU*float(i)/18.0
		_cylinder(Vector3(cos(a)*1.18,1.99+sin(a)*1.45,0.52),0.043,0.09,"rust",true)
	for yy in [0.96,3.00]:
		_block(Vector3(0.90,yy,0.59),Vector3(0.78,0.36,0.18),"iron")
		_cylinder(Vector3(1.18,yy,0.65),0.12,0.52,"rust",false)
	for i in range(24):
		var a:=TAU*float(i)/24.0
		var b:=TAU*float(i+1)/24.0
		_rod(Vector3(cos(a)*0.36,1.99+sin(a)*0.36,0.77),Vector3(cos(b)*0.36,1.99+sin(b)*0.36,0.77),0.047,"iron")
	for i in range(5):
		var a:=TAU*float(i)/5.0
		_rod(Vector3(0,1.99,0.77),Vector3(cos(a)*0.36,1.99+sin(a)*0.36,0.77),0.034,"iron")
	_cylinder(Vector3(0,1.99,0.77),0.12,0.16,"rust",true)
	_block(Vector3(0,3.56,0.46),Vector3(0.68,0.13,0.08),"lamp")
	# Raised warning symbol, kept separate from the wheel for readability.
	var warning:=Label3D.new()
	warning.text="☣"
	warning.font_size=96
	warning.pixel_size=0.009
	warning.modulate=Color("#c2a348")
	warning.outline_size=0
	warning.position=Vector3(-0.56,2.65,0.54)
	add_child(warning)
	var title:=Label3D.new()
	title.text=caption
	title.font_size=64
	title.pixel_size=0.008
	title.modulate=Color("#d4ceaf")
	title.position=Vector3(0,4.52,0.18)
	add_child(title)
	for key in batches:
		var st: SurfaceTool=batches[key]
		var mi:=MeshInstance3D.new()
		mi.mesh=st.commit()
		add_child(mi)
	var body:=StaticBody3D.new()
	body.position=Vector3(0,2.2,0)
	add_child(body)
	var col:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(6.1,4.4,1.0)
	col.shape=shape
	body.add_child(col)

func _weather(key: String,color: String,metal: float,rough: float) -> void:
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://Maps/MainCity/fortification.gdshader")
	mat.set_shader_parameter("base_color",Color(color))
	mat.set_shader_parameter("metal_amount",metal)
	mat.set_shader_parameter("roughness_amount",rough)
	if key=="concrete":
		mat.set_shader_parameter("wall_detail",1.0)
	mats[key]=mat

func _flat(key: String,color: String,glow: bool=false) -> void:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color(color)
	mat.roughness=0.83
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	if glow:
		mat.emission_enabled=true
		mat.emission=Color(color)
	mats[key]=mat

func _batch(key: String) -> SurfaceTool:
	if not batches.has(key):
		var st:=SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(mats[key])
		batches[key]=st
	return batches[key]

func _block(p: Vector3,size: Vector3,key: String,angle: float=0.0) -> void:
	_batch(key).append_from(box,0,Transform3D((Basis(Vector3.BACK,angle) * Basis.from_scale(size)),p))

func _cylinder(p: Vector3,r: float,h: float,key: String,front: bool,stretch: float=1.0) -> void:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=r
	mesh.bottom_radius=r
	mesh.height=h
	mesh.radial_segments=32 if r>0.3 else 8
	mesh.rings=1
	var basis:=Basis(Vector3.RIGHT,PI*0.5) if front else Basis.IDENTITY
	if front:
		basis=basis.scaled(Vector3(1.0,stretch,1.0))
	_batch(key).append_from(mesh,0,Transform3D(basis,p))

func _rod(a: Vector3,b: Vector3,r: float,key: String) -> void:
	var delta:=b-a
	var up:=delta.normalized()
	var ref_axis:=Vector3.UP if absf(up.y)<0.95 else Vector3.RIGHT
	var right:=up.cross(ref_axis).normalized()
	var front:=right.cross(up).normalized()
	var mesh:=CylinderMesh.new()
	mesh.top_radius=r
	mesh.bottom_radius=r
	mesh.height=delta.length()
	mesh.radial_segments=8
	mesh.rings=1
	_batch(key).append_from(mesh,0,Transform3D(Basis(right,up,front),(a+b)*0.5))

func _pipe(a: Vector3,b: Vector3,r: float) -> void:
	_rod(a,b,r,"rust")

extends Node3D
# Owner review stage: never merge this layer into the locked terrain.
const SURVIVOR_KIT = preload("res://Maps/MainCity/survivor_structure_kit.gd")
const TREE_A = preload("res://AssetUploads/MainCity/CommonTree_1.gltf")
const TREE_B = preload("res://AssetUploads/MainCity/CommonTree_3.gltf")
const BUSH = preload("res://AssetUploads/MainCity/Bush_Common_Flowers.gltf")
const FERN = preload("res://AssetUploads/MainCity/Fern_1.gltf")
const ROCK = preload("res://AssetUploads/MainCity/Rock_Medium_1.gltf")
var ground: Node3D
var architecture: Node3D
var vegetation: Node3D
var effects: Node3D
var solids: Array[Dictionary]=[]
var mats: Dictionary={}
var box_meshes: Dictionary={}

func _ready() -> void:
	architecture=Node3D.new()
	architecture.name="EditableStaticArchitecture"
	add_child(architecture)
	vegetation=Node3D.new()
	vegetation.name="IndependentVegetation"
	add_child(vegetation)
	effects=Node3D.new()
	effects.name="IndependentEffectsAndSigns"
	add_child(effects)
	_make_materials()
	_perimeter()
	_plants()
	var kit= SURVIVOR_KIT.new()
	kit.install(self)

func _material(key: String, color: Color, metal: float=0.0, rough: float=0.9, glow: bool=false) -> void:
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=color
	mat.metallic=metal
	mat.roughness=rough
	if glow:
		mat.emission_enabled=true
		mat.emission=color
		mat.emission_energy_multiplier=0.6
	mats[key]=mat

func _make_materials() -> void:
	_material("stone",Color("#77766e"))
	_material("base",Color("#484d4b"))
	_material("plaster",Color("#aaa396"))
	_material("dark",Color("#353b3d"),0.15)
	_material("wood",Color("#59483a"))
	_material("roof",Color("#4b5354"),0.3)
	_material("redroof",Color("#694744"),0.18)
	_material("trim",Color("#9b998b"))
	_material("glass",Color("#bf935a"),0.18,0.35,true)
	_material("cloth",Color("#8c5550"))
	_material("canvas",Color("#b2ab93"))
	_material("lamp",Color("#f5c783"),0.0,0.45,true)
	_material("green",Color("#63bc8a"),0.1,0.42,true)
	_material("blue",Color("#6caaca"),0.1,0.42,true)
	_material("purple",Color("#9b79ce"),0.1,0.42,true)
	_material("red",Color("#c76a65"),0.1,0.42,true)
	_material("gold",Color("#d2b16d"),0.1,0.42,true)

func _site(parent: Node3D,title: String,x: float,z: float,yaw: float=0.0) -> Node3D:
	var n:=Node3D.new()
	n.name=title
	n.position=Vector3(x,float(ground.call("floor_y",x,z)),z)
	n.rotation.y=yaw
	parent.add_child(n)
	return n

func _box(parent: Node3D,pos: Vector3,size: Vector3,key: String,roll: float=0.0) -> MeshInstance3D:
	var mesh:=BoxMesh.new()
	mesh.size=size
	var n:=MeshInstance3D.new()
	n.mesh=mesh
	n.material_override=mats[key]
	n.position=pos
	n.rotation.z=roll
	parent.add_child(n)
	return n

func _solid(parent: Node3D,center: Vector3,size: Vector3) -> void:
	# Player is a manually moved Node3D; store matching OBBs as well as physics shapes.
	var body:=StaticBody3D.new()
	body.position=center
	parent.add_child(body)
	var shape:=BoxShape3D.new()
	shape.size=size
	var col:=CollisionShape3D.new()
	col.shape=shape
	body.add_child(col)
	solids.append({"transform":body.global_transform,"size":size})

func _label(parent: Node3D,title: String,pos: Vector3,scale_text: float=0.023) -> void:
	var sign:=Label3D.new()
	sign.text=title
	sign.font_size=64
	sign.outline_size=8
	sign.modulate=Color("#e5d5b2")
	sign.pixel_size=scale_text
	sign.position=pos
	# World-facing signage, not screen UI.
	parent.add_child(sign)

# Modular quarantine fortification: one editable site per span, separate from terrain.
func _wall_material(key: String, color: Color, metal: float, rough: float) -> void:
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://Maps/MainCity/fortification.gdshader")
	mat.set_shader_parameter("base_color",color)
	mat.set_shader_parameter("metal_amount",metal)
	mat.set_shader_parameter("roughness_amount",rough)
	mats[key]=mat

func _finish_module(n: Node3D) -> void:
	# Batch primitive details inside each module only. Keep modules independently movable.
	var batches: Dictionary={}
	var remove: Array[Node]=[]
	for child in n.get_children():
		if not child is MeshInstance3D:
			continue
		var mi:=child as MeshInstance3D
		var mat:=mi.material_override
		if not batches.has(mat):
			var st:=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			st.set_material(mat)
			batches[mat]=st
		var batch: SurfaceTool=batches[mat]
		batch.append_from(mi.mesh,0,mi.transform)
		remove.append(mi)
	var merged:=ArrayMesh.new()
	for mat in batches:
		var batch: SurfaceTool=batches[mat]
		batch.commit(merged)
	for child in remove:
		n.remove_child(child)
		child.free()
	var mesh:=MeshInstance3D.new()
	mesh.name="ModuleGeometry"
	mesh.mesh=merged
	n.add_child(mesh)

func _profile(parent: Node3D,pos: Vector3,width: float,profile: PackedVector2Array,key: String) -> void:
	# A beveled, battered cross-section instead of a plain rectangular wall.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var low: float=-width*0.5
	var high: float=width*0.5
	for i in range(profile.size()):
		var j: int=(i+1)%profile.size()
		var a: Vector2=profile[i]
		var b: Vector2=profile[j]
		for v in [Vector3(low,a.x,a.y),Vector3(high,a.x,a.y),Vector3(high,b.x,b.y),Vector3(low,a.x,a.y),Vector3(high,b.x,b.y),Vector3(low,b.x,b.y)]:
			st.add_vertex(v)
	for i in range(1,profile.size()-1):
		for v in [Vector3(low,profile[0].x,profile[0].y),Vector3(low,profile[i].x,profile[i].y),Vector3(low,profile[i+1].x,profile[i+1].y),Vector3(high,profile[0].x,profile[0].y),Vector3(high,profile[i+1].x,profile[i+1].y),Vector3(high,profile[i].x,profile[i].y)]:
			st.add_vertex(v)
	st.generate_normals()
	var n:=MeshInstance3D.new()
	n.mesh=st.commit()
	n.material_override=mats[key]
	n.position=pos
	parent.add_child(n)

func _warning_strip(parent: Node3D,x: float,y: float,z: float,side: float) -> void:
	_box(parent,Vector3(x,y,z),Vector3(1.65,0.34,0.08),"dark")
	for i in range(4):
		_box(parent,Vector3(x-0.60+float(i)*0.40,y,z+side*0.055),Vector3(0.14,0.36,0.04),"hazard",0.42)

func _wall_span(p: Vector2,q: Vector2,idx: int) -> void:
	var center: Vector2=(p+q)*0.5
	var v: Vector2=q-p
	var n:=_site(architecture,"FortificationSpan_%03d"%idx,center.x,center.y,atan2(-v.y,v.x))
	var span:=v.length()+0.12
	# Heavy battered foundation, layered concrete and replaceable armor skin.
	_profile(n,Vector3.ZERO,span,PackedVector2Array([Vector2(-0.20,-1.80),Vector2(0.85,-1.80),Vector2(1.45,-1.18),Vector2(5.7,-0.88),Vector2(5.7,0.88),Vector2(1.45,1.18),Vector2(0.85,1.80),Vector2(-0.20,1.80)]),"concrete")
	_box(n,Vector3(0,0.28,0),Vector3(span,0.55,3.76),"foundation")
	_box(n,Vector3(0,5.85,0),Vector3(span,0.33,2.27),"steel")
	_box(n,Vector3(0,6.13,0),Vector3(span,0.22,2.02),"foundation")
	var columns:=maxi(2,roundi(span/2.45))
	var panel_width:=span/float(columns)
	for i in range(columns):
		var x: float=-span*0.5+(float(i)+0.5)*panel_width
		for side in [-1.0,1.0]:
			_box(n,Vector3(x,3.48,side*0.99),Vector3(panel_width-0.13,3.38,0.18),"armor")
			_box(n,Vector3(x,1.47,side*1.20),Vector3(panel_width-0.09,0.23,0.30),"steel")
			_box(n,Vector3(x,5.25,side*1.05),Vector3(panel_width-0.10,0.13,0.30),"steel")
			for end in [-1.0,1.0]:
				_box(n,Vector3(x+end*(panel_width*0.5-0.22),4.96,side*1.12),Vector3(0.13,0.13,0.10),"bolt")
			# Segmented protective parapets with shadow breaks.
			_box(n,Vector3(x,6.58,side*0.77),Vector3(panel_width-0.21,0.72,0.45),"armor")
	# Angled vertical support at the module join.
	for side in [-1.0,1.0]:
		_profile(n,Vector3(-span*0.5+0.25,0,0),0.74,PackedVector2Array([Vector2(0,-2.02),Vector2(1.35,-2.02),Vector2(5.65,-1.20),Vector2(5.65,1.20),Vector2(1.35,2.02),Vector2(0,2.02)]),"foundation")
		break
	if idx%4==0:
		for side in [-1.0,1.0]:
			_warning_strip(n,0,2.12,side*1.11,side)
			_box(n,Vector3(0,4.65,side*1.19),Vector3(0.86,0.35,0.35),"dark")
			_box(n,Vector3(0,4.65,side*1.38),Vector3(0.68,0.20,0.10),"lamp")
	_solid(n,Vector3(0,3.1,0),Vector3(span,6.2,3.15))
	_finish_module(n)

func _gate(p: Vector2,q: Vector2,idx: int) -> void:
	var center: Vector2=(p+q)*0.5
	var v: Vector2=q-p
	var n:=_site(architecture,"QuarantineGate_%d"%idx,center.x,center.y,atan2(-v.y,v.x))
	var span:=v.length()+0.16
	var opening:=minf(10.0,span-5.0)
	var shoulder: float=(span-opening)*0.5
	for side in [-1.0,1.0]:
		var x: float=side*(opening*0.5+shoulder*0.5)
		_box(n,Vector3(x,3.6,0),Vector3(shoulder,7.2,3.4),"concrete")
		_box(n,Vector3(x,0.45,0),Vector3(shoulder+0.18,0.9,4.0),"foundation")
		_box(n,Vector3(x,7.25,0),Vector3(shoulder+0.28,0.42,3.9),"steel")
		_box(n,Vector3(side*(opening*0.5+0.32),3.35,0),Vector3(0.62,6.7,3.95),"armor")
		for face in [-1.0,1.0]:
			_box(n,Vector3(x,4.25,face*1.77),Vector3(maxf(0.5,shoulder-0.38),3.15,0.26),"armor")
			_warning_strip(n,x,1.65,face*1.95,face)
			_box(n,Vector3(side*(opening*0.5+0.36),5.2,face*2.02),Vector3(0.3,1.1,0.17),"lamp")
		_solid(n,Vector3(x,3.6,0),Vector3(shoulder,7.2,3.4))
	# Open passage: overhead structure only, no ground-level collider across road.
	_box(n,Vector3(0,7.0,0),Vector3(opening+0.50,1.55,3.5),"steel")
	_box(n,Vector3(0,7.88,0),Vector3(span+0.4,0.32,4.0),"foundation")
	for face in [-1.0,1.0]:
		_box(n,Vector3(0,7.03,face*1.84),Vector3(5.6,0.80,0.17),"dark")
		_box(n,Vector3(0,7.51,face*1.91),Vector3(opening-0.5,0.11,0.10),"lamp")
		var sign:=Label3D.new()
		sign.text=["EAST  /  01","SOUTH  /  02","WEST  /  03","NORTH  /  04"][idx]
		sign.font_size=64
		sign.pixel_size=0.018
		sign.modulate=Color("#ded6c0")
		sign.position=Vector3(0,7.03,face*1.96)
		sign.rotation.y=0.0 if face>0 else PI
		n.add_child(sign)
	_finish_module(n)

func _edge_point(index: int) -> Vector2:
	var a:=TAU*float(index)/96.0
	var dir:=Vector2(cos(a),sin(a))
	var radius:=float(ground.call("city_radius",dir.x,dir.y))-5.0
	return dir*radius

func _perimeter() -> void:
	_wall_material("concrete",Color("#85877f"),0.0,0.94)
	_wall_material("foundation",Color("#575f5e"),0.10,0.88)
	_wall_material("armor",Color("#4b555a"),0.58,0.66)
	_wall_material("steel",Color("#313a3e"),0.72,0.55)
	_material("bolt",Color("#a2a29b"),0.75,0.52)
	_material("hazard",Color("#a99550"),0.1,0.82)
	for i in range(96):
		var part:=i%24
		if part<2 or part>=22:
			continue
		_wall_span(_edge_point(i),_edge_point(i+1),i)
	for i in range(4):
		_gate(_edge_point(i*24-2),_edge_point(i*24+2),i)

func _plant(scene: PackedScene,title: String,x: float,z: float,scale_value: float,yaw: float) -> void:
	if not bool(ground.call("is_city",x,z)):
		return
	var n:=_site(vegetation,title,x,z,yaw)
	var model:=scene.instantiate() as Node3D
	model.scale=Vector3.ONE*scale_value
	n.add_child(model)
	n.set_meta("keep_separate_for_wind",true)

func _plants() -> void:
	# Preserve original asset hierarchies and imported leaf materials for later wind.
	for p in [Vector2(-35,-27),Vector2(-36,27),Vector2(32,-32),Vector2(32,32),Vector2(-30,-42),Vector2(30,-42),Vector2(-35,43),Vector2(35,43),Vector2(-73,-35),Vector2(-73,35)]:
		_plant(TREE_A if p.x<0 else TREE_B,"CityTree",p.x,p.y,0.78,0.37*p.x)
		_plant(BUSH,"CityFlowerBush",p.x+2.0,p.y,0.85,0.0)
		_plant(FERN,"CityFern",p.x,p.y+2.0,0.8,0.5)
	for p in [Vector2(-27,-12),Vector2(-27,12),Vector2(27,-12),Vector2(27,12)]:
		var n:=_site(architecture,"StoneGardenAccent",p.x,p.y)
		var rock:=ROCK.instantiate() as Node3D
		rock.scale=Vector3.ONE*0.45
		n.add_child(rock)

func elevated_walk_offset(pos: Vector3) -> float:
	# Separate accessible deck overlay; terrain, spawn and collision stay locked.
	if absf(pos.x-46.0)>1.36:
		return 0.0
	var dz:=absf(pos.z+20.0)
	if dz>10.0:
		return 0.0
	return 1.2 if dz<=6.0 else 1.2*(10.0-dz)/4.0

func _blocked(pos: Vector3) -> bool:
	for s in solids:
		var tr: Transform3D=s["transform"]
		var half: Vector3=s["size"]*0.5
		var p:=tr.affine_inverse()*pos
		if absf(p.x)<half.x+0.38 and absf(p.z)<half.z+0.38:
			return true
	return false

func constrain_walk(wanted: Vector3,previous: Vector3) -> Vector3:
	var current:=previous
	var steps:=maxi(1,ceili(Vector2(wanted.x-previous.x,wanted.z-previous.z).length()/0.3))
	for i in range(steps):
		var step: Vector3=(wanted-previous)/float(steps)
		var p:=current+Vector3(step.x,0,step.z)
		if not _blocked(p):
			current=p
		else:
			p=current+Vector3(step.x,0,0)
			if not _blocked(p):
				current=p
			p=current+Vector3(0,0,step.z)
			if not _blocked(p):
				current=p
	current.y=wanted.y
	return current

func camera_end(origin: Vector3,desired: Vector3) -> Vector3:
	# Only shorten the camera if it would enter an actual solid structure.
	for i in range(1,41):
		var f:=float(i)/40.0
		var pos:=origin.lerp(desired,f)
		for s in solids:
			var tr: Transform3D=s["transform"]
			var p:=tr.affine_inverse()*pos
			var half: Vector3=s["size"]*0.5+Vector3.ONE*0.2
			if absf(p.x)<half.x and absf(p.y)<half.y and absf(p.z)<half.z:
				return origin.lerp(desired,maxf(0.04,f-0.05))
	return desired

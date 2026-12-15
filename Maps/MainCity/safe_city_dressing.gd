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
	var kit= SURVIVOR_KIT.new()
	kit.install(self)
	var fence = preload("res://Maps/MainCity/map_edge_fence.gd").new()
	fence.name="MapEdgeFence"
	fence.ground=ground
	add_child(fence)
	var portal = preload("res://Maps/MainCity/quarantine_warp_door.gd").new()
	portal.name="NorthWarpDoor"
	portal.caption="SKILL TRAINING / WARP"
	portal.position=Vector3(0,float(ground.call("floor_y",0,-45)),-45)
	add_child(portal)
	_solid(portal,Vector3(0,2.2,0),Vector3(6.1,4.4,1.0))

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

# Low-poly but genuinely three-dimensional, chipped quarantine barrier.
func _wall_quad(st: SurfaceTool,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	for v in [a,b,c,a,c,d]:
		st.add_vertex(v)

func _wall_mesh(n: Node3D,st: SurfaceTool,key: String) -> void:
	st.generate_normals()
	var m:=MeshInstance3D.new()
	m.mesh=st.commit()
	m.material_override=mats[key]
	n.add_child(m)

func _wall_rod(st: SurfaceTool,a: Vector3,b: Vector3,r: float,tip: float) -> void:
	var delta:=b-a
	if delta.length_squared()<0.000001:
		return
	var axis:=delta.normalized()
	var ref_axis:=Vector3.UP if absf(axis.y)<0.9 else Vector3.RIGHT
	var u:=axis.cross(ref_axis).normalized()
	var v:=axis.cross(u).normalized()
	for k in range(4):
		var angle:=TAU*float(k)/4.0
		var next_angle:=TAU*float(k+1)/4.0
		var d0:=u*cos(angle)+v*sin(angle)
		var d1:=u*cos(next_angle)+v*sin(next_angle)
		_wall_quad(st,a+d0*r,a+d1*r,b+d1*tip,b+d0*tip)

func _wall_span(p: Vector2,q: Vector2,idx: int) -> void:
	var center: Vector2=(p+q)*0.5
	var v: Vector2=q-p
	var n:=_site(architecture,"FortificationSpan_%03d"%idx,center.x,center.y,atan2(-v.y,v.x))
	var span:=v.length()+0.12
	var rng:=RandomNumberGenerator.new()
	rng.seed=12017+idx*71
	var damaged:=idx%4==1 or idx%7==3
	# Continuous structural core, broad concrete faces and a flared chipped footing.
	_profile(n,Vector3.ZERO,span,PackedVector2Array([Vector2(-0.20,-1.65),Vector2(0.82,-1.65),Vector2(1.35,-1.14),Vector2(1.35,1.14),Vector2(0.82,1.65),Vector2(-0.20,1.65)]),"wall_concrete")
	var cuts:=maxi(6,ceili(span/0.62))
	var tops:=PackedFloat32Array()
	var depths:=PackedFloat32Array()
	for i in range(cuts+1):
		var t:=float(i)/float(cuts)
		var dip:=maxf(0.0,1.0-absf(t-0.53)*3.5) if damaged else 0.0
		tops.append(5.68-rng.randf_range(0.0,0.27)-dip*1.55 if i>0 and i<cuts else 5.68)
		depths.append(rng.randf_range(0.91,1.04) if i>0 and i<cuts else 1.0)
	var core:=SurfaceTool.new()
	core.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(cuts):
		var x0: float=-span*0.5+span*float(i)/float(cuts)
		var x1: float=-span*0.5+span*float(i+1)/float(cuts)
		var h0: float=tops[i]
		var h1: float=tops[i+1]
		var z0: float=depths[i]
		var z1: float=depths[i+1]
		_wall_quad(core,Vector3(x0,1.25,1.14),Vector3(x0,h0,z0),Vector3(x1,h1,z1),Vector3(x1,1.25,1.14))
		_wall_quad(core,Vector3(x1,1.25,-1.14),Vector3(x1,h1,-z1),Vector3(x0,h0,-z0),Vector3(x0,1.25,-1.14))
		_wall_quad(core,Vector3(x0,h0,-z0),Vector3(x1,h1,-z1),Vector3(x1,h1,z1),Vector3(x0,h0,z0))
		if i==0:
			_wall_quad(core,Vector3(x0,1.25,-1.14),Vector3(x0,h0,-z0),Vector3(x0,h0,z0),Vector3(x0,1.25,1.14))
		if i==cuts-1:
			_wall_quad(core,Vector3(x1,1.25,1.14),Vector3(x1,h1,z1),Vector3(x1,h1,-z1),Vector3(x1,1.25,-1.14))
	_wall_mesh(n,core,"wall_concrete")
	var rods:=SurfaceTool.new()
	rods.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Bolted patch plates leave the majority of the concrete visible.
	for face in [-1.0,1.0]:
		_box(n,Vector3(0,0.40,face*1.66),Vector3(span,0.76,0.045),"wall_stripe")
		for k in range(2):
			var x: float=span*(-0.32+float(k)*0.64)+rng.randf_range(-0.10,0.10)
			var w:=minf(1.15,span*0.20)
			var h:=rng.randf_range(0.85,1.40)
			var y:=4.65 if k==0 else 3.40
			_box(n,Vector3(x,y,face*1.14),Vector3(w,h,0.16),"wall_patch",rng.randf_range(-0.06,0.06))
			for end in [-1.0,1.0]:
				for vert in [-1.0,1.0]:
					var bolt_pos:=Vector3(x+end*(w*0.5-0.12),y+vert*(h*0.5-0.12),face*1.24)
					_wall_rod(rods,bolt_pos,bolt_pos+Vector3(0,0,face*0.09),0.075,0.065)
		for edge in [-1.0,1.0]:
			_box(n,Vector3(edge*(span*0.5-0.35),2.2,face*1.15),Vector3(0.70,0.24,0.16),"wall_patch")
	# Exposed, bent reinforcement follows the irregular damaged crown.
	for i in range(cuts+1):
		var x: float=-span*0.5+span*float(i)/float(cuts)
		var y: float=tops[i]
		var h:=rng.randf_range(0.38,0.75)
		if damaged and y<5.1:
			h=5.7-y
		var start:=Vector3(x,y-0.18,0.34)
		var knee:=Vector3(x+rng.randf_range(-0.09,0.09),y+h*0.7,0.34)
		_wall_rod(rods,start,knee,0.035,0.035)
		_wall_rod(rods,knee,knee+Vector3(rng.randf_range(-0.18,0.18),h*0.3,0.08),0.035,0.024)
	# Rusted steel pickets with tapered tips, plus a lightweight concertina silhouette.
	var posts:=maxi(3,ceili(span/1.25))
	for i in range(posts):
		var x: float=-span*0.5+(float(i)+0.5)*span/float(posts)
		var foot:=Vector3(x,5.48,0)
		var shoulder:=Vector3(x+rng.randf_range(-0.13,0.13),6.96+rng.randf_range(-0.12,0.18),0)
		if damaged:
			foot.y=4.0
		_wall_rod(rods,foot,shoulder,0.105,0.09)
		_wall_rod(rods,shoulder,shoulder+Vector3(0.04,0.34,0),0.09,0.003)
	var turns:=maxi(3,ceili(span/0.90))
	var steps:=turns*10
	for i in range(steps):
		var t0:=float(i)/float(steps)
		var t1:=float(i+1)/float(steps)
		var a0:=TAU*float(turns)*t0
		var a1:=TAU*float(turns)*t1
		var pa:=Vector3(-span*0.5+span*t0,6.42+cos(a0)*0.48,sin(a0)*0.48)
		var pb:=Vector3(-span*0.5+span*t1,6.42+cos(a1)*0.48,sin(a1)*0.48)
		_wall_rod(rods,pa,pb,0.022,0.022)
		if i%4==0:
			_wall_rod(rods,pa-Vector3(0.04,0.06,0.03),pa+Vector3(0.04,0.06,0.03),0.019,0.007)
	for y in [6.10,6.72]:
		_wall_rod(rods,Vector3(-span*0.5,y,0.15),Vector3(span*0.5,y,0.15),0.025,0.025)
	_wall_mesh(n,rods,"wall_rust")
	# Keep the original collision envelope and gate clearance; damaged tops are cosmetic.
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
	_wall_material("wall_concrete",Color("#777970"),0.0,0.94)
	(mats["wall_concrete"] as ShaderMaterial).set_shader_parameter("wall_detail",1.0)
	_wall_material("wall_stripe",Color("#a58a39"),0.0,0.94)
	(mats["wall_stripe"] as ShaderMaterial).set_shader_parameter("stripe_band",1.0)
	_wall_material("wall_patch",Color("#57504a"),0.62,0.83)
	_wall_material("wall_rust",Color("#594438"),0.55,0.88)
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

func elevated_walk_offset(_pos: Vector3) -> float:
	return 0.0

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

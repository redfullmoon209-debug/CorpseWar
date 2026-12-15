extends Node3D
# Owner review stage: never merge this layer into the locked terrain.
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
	_north()
	_east()
	_west()
	_south()
	_perimeter()
	_plants()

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

func _window(n: Node3D,x: float,y: float,z: float,w: float=1.25,h: float=1.5) -> void:
	_box(n,Vector3(x,y,z),Vector3(w+0.24,h+0.24,0.18),"dark")
	_box(n,Vector3(x,y,z+0.11),Vector3(w,h,0.1),"glass")
	_box(n,Vector3(x,y,z+0.19),Vector3(0.08,h,0.08),"wood")
	_box(n,Vector3(x,y,z+0.19),Vector3(w,0.08,0.08),"wood")
	_box(n,Vector3(x,y-h*0.5-0.14,z+0.16),Vector3(w+0.32,0.15,0.42),"trim")

func _house(title: String,x: float,z: float,yaw: float,w: float,depth: float,h: float,roof: String,sign: String) -> Node3D:
	var n:=_site(architecture,title,x,z,yaw)
	_box(n,Vector3(0,0.3,0),Vector3(w+0.4,0.6,depth+0.4),"base")
	_box(n,Vector3(0,h*0.5+0.3,0),Vector3(w,h,depth),"plaster")
	var rise:=w*0.22
	var length:=sqrt(pow(w*0.5+0.6,2)+rise*rise)
	var slope:=atan2(rise,w*0.5+0.6)
	for side in [-1.0,1.0]:
		_box(n,Vector3(side*w*0.25,h+0.35+rise*0.5,0),Vector3(length,0.24,depth+1.1),roof,-side*slope)
		_box(n,Vector3(side*(w*0.5-0.25),h*0.5+0.35,depth*0.5+0.1),Vector3(0.35,h,0.28),"wood")
		_box(n,Vector3(side*(w*0.5-0.25),h*0.5+0.35,-depth*0.5-0.1),Vector3(0.35,h,0.28),"wood")
	_box(n,Vector3(0,h+rise+0.25,0),Vector3(0.36,0.25,depth+1.25),"trim")
	_box(n,Vector3(0,h+0.1,depth*0.5+0.08),Vector3(w,0.33,0.26),"wood")
	_box(n,Vector3(0,0.45,depth*0.5+0.08),Vector3(w,0.35,0.25),"stone")
	_box(n,Vector3(0,1.35,depth*0.5+0.12),Vector3(2.2,2.7,0.28),"dark")
	_box(n,Vector3(0,1.35,depth*0.5+0.28),Vector3(1.76,2.35,0.12),"wood")
	_box(n,Vector3(0.65,1.3,depth*0.5+0.38),Vector3(0.12,0.22,0.14),"gold")
	for side in [-1.0,1.0]:
		_window(n,side*w*0.3,2.15,depth*0.5+0.12)
		_box(n,Vector3(side*1.65,2.7,depth*0.5+0.28),Vector3(0.22,0.46,0.25),"lamp")
	if h>4.6:
		for side in [-1.0,1.0]:
			_window(n,side*w*0.25,h-1.05,depth*0.5+0.12,1.1,1.2)
	_box(n,Vector3(0,3.25,depth*0.5+0.32),Vector3(minf(w-1.0,5.3),0.85,0.22),"dark")
	_label(n,sign,Vector3(0,3.25,depth*0.5+0.46),0.016)
	_box(n,Vector3(0,0.2,depth*0.5+0.6),Vector3(2.9,0.4,1.1),"stone")
	_solid(n,Vector3(0,h*0.5,0),Vector3(w,h+0.5,depth))
	return n

func _lamp(x: float,z: float) -> void:
	var n:=_site(architecture,"Lantern",x,z)
	_box(n,Vector3(0,0.22,0),Vector3(0.65,0.44,0.65),"stone")
	_box(n,Vector3(0,1.55,0),Vector3(0.14,2.7,0.14),"dark")
	_box(n,Vector3(0,3.0,0),Vector3(0.48,0.58,0.48),"lamp")
	_box(n,Vector3(0,3.34,0),Vector3(0.64,0.14,0.64),"dark")

func _stall(x: float,z: float,yaw: float,roof: String) -> void:
	var n:=_site(architecture,"MarketStall",x,z,yaw)
	for xx in [-2.1,2.1]:
		for zz in [-1.55,1.55]:
			_box(n,Vector3(xx,1.35,zz),Vector3(0.18,2.7,0.18),"wood")
	_box(n,Vector3(0,2.86,0),Vector3(4.9,0.15,3.7),roof)
	_box(n,Vector3(0,2.57,1.82),Vector3(4.9,0.4,0.12),roof)
	_box(n,Vector3(0,0.66,0.68),Vector3(3.9,1.0,1.0),"wood")
	_box(n,Vector3(0,1.22,0.68),Vector3(4.1,0.17,1.22),"trim")
	_solid(n,Vector3(0,0.6,0.68),Vector3(4.0,1.2,1.15))
	for i in range(3):
		_box(n,Vector3(-1.4+i*1.25,1.43,0.65),Vector3(0.75,0.3,0.65),"base")

func _portal(x: float,z: float,yaw: float,key: String,title: String) -> void:
	var n:=_site(architecture,"PortalFrame_"+title,x,z,yaw)
	_box(n,Vector3(0,0.18,0),Vector3(7.4,0.36,3.4),"stone")
	for side in [-1.0,1.0]:
		_box(n,Vector3(side*2.25,2.55,0),Vector3(1.15,5.1,1.45),"base")
		_box(n,Vector3(side*2.25,0.5,0),Vector3(1.55,1.0,1.8),"trim")
		_box(n,Vector3(side*2.25,4.72,0),Vector3(1.5,0.38,1.7),"trim")
		_box(n,Vector3(side*1.64,2.7,0.82),Vector3(0.14,3.65,0.14),key)
	_box(n,Vector3(0,5.2,0),Vector3(5.8,0.85,1.5),"stone")
	_box(n,Vector3(0,5.78,0),Vector3(6.3,0.3,1.75),"trim")
	_label(n,title,Vector3(0,5.18,0.84),0.017)
	# Separate emissive preview insert; gates are not functional yet.
	var glow:=_site(effects,"PortalPreview_"+title,x,z,yaw)
	_box(glow,Vector3(0,2.55,0),Vector3(3.25,4.28,0.14),key)
	_solid(n,Vector3(0,2.6,0),Vector3(5.7,5.2,1.6))

func _north() -> void:
	for i in range(5):
		var x: float=float(i-2)*10.0
		var z: float=-59.0+absf(x)*0.18
		_portal(x,z,atan2(-x,-z),["green","blue","gold","red","purple"][i],["START","DUNGEON","CITY","BOSS","PVP"][i])
	for side in [-1.0,1.0]:
		_lamp(side*9.0,-44.0)
		_lamp(side*30.0,-43.0)

func _east() -> void:
	_house("WeaponShop",50,-17,-PI*0.5,10,9,5.2,"roof","WEAPONS")
	_house("ArmorShop",63,-17,-PI*0.5,10,8,5.0,"redroof","ARMOR")
	_house("PotionShop",50,17,-PI*0.5,10,9,4.2,"roof","POTIONS")
	_house("CraftWorkshop",63,17,-PI*0.5,10,8,5.0,"redroof","CRAFT")
	for z in [-12.0,12.0]:
		_lamp(40.0,z)
		_lamp(57.0,z)

func _west() -> void:
	_house("StorageBank",-43,-17,PI*0.5,10,9,5.2,"roof","STORAGE")
	_house("MarketHall",-87,-15,PI*0.5,13,10,6.2,"redroof","MARKET")
	_house("TradeWarehouse",-84,18,PI*0.5,11,10,4.7,"roof","TRADE")
	for x in [-57.0,-69.0]:
		for z in [-23.0,-14.0,14.0,23.0]:
			_stall(x,z,0.0 if z<0 else PI,"canvas" if int(absf(z))%2==0 else "cloth")
	for x in [-43.0,-59.0,-75.0,-90.0]:
		_lamp(x,-6.0)
		_lamp(x,6.0)
	# Keep the central market apron broad and clear for player gatherings.

func _south() -> void:
	_house("GuildHall",-18,55,PI,15,11,7.0,"redroof","GUILD")
	_house("SocialLounge",18,55,PI,11,9,4.8,"roof","LOUNGE")
	for x in [-10.0,10.0]:
		_lamp(x,40.0)
		_lamp(x,66.0)
	for x in [-25.0,-13.0,13.0,25.0]:
		var n:=_site(architecture,"Bench",x,38.0)
		_box(n,Vector3(0,0.62,0),Vector3(2.8,0.18,0.75),"wood")
		_box(n,Vector3(0,0.35,0),Vector3(2.45,0.55,0.48),"base")
		_box(n,Vector3(0,1.06,-0.34),Vector3(2.8,0.48,0.15),"wood")
		_solid(n,Vector3(0,0.55,0),Vector3(2.8,1.1,0.8))

func _perimeter() -> void:
	# Irregular low fortification following the existing safe-zone edge.
	# Leave four generous gaps for roads to the forest.
	for i in range(80):
		var a:=TAU*float(i)/80.0
		var next:=TAU*float(i+1)/80.0
		var mid:=(a+next)*0.5
		if absf(sin(mid*2.0))<0.22:
			continue
		var r1:=float(ground.call("city_radius",cos(a),sin(a)))-5.0
		var r2:=float(ground.call("city_radius",cos(next),sin(next)))-5.0
		var p:=Vector2(cos(a),sin(a))*r1
		var q:=Vector2(cos(next),sin(next))*r2
		var center:=(p+q)*0.5
		var v:=q-p
		var n:=_site(architecture,"PerimeterWall",center.x,center.y,atan2(-v.y,v.x))
		var span:=v.length()+0.08
		_box(n,Vector3(0,1.05,0),Vector3(span,2.1,0.95),"stone")
		_box(n,Vector3(0,2.16,0),Vector3(span,0.22,1.24),"trim")
		_box(n,Vector3(0,0.23,0),Vector3(span,0.46,1.2),"base")
		_solid(n,Vector3(0,1.1,0),Vector3(span,2.2,1.0))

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

extends Node3D
# Independent open-front survivor service shelters, no residential buildings.
var host
var rng:=RandomNumberGenerator.new()

func _ready() -> void:
	rng.seed=15592
	host._wall_material("shop_rust",Color("#725344"),0.55,0.86)
	host._wall_material("shop_tin",Color("#77746a"),0.55,0.80)
	host._wall_material("shop_wood",Color("#66503b"),0.0,0.95)
	host._wall_material("shop_canvas",Color("#77735c"),0.0,0.96)
	host._wall_material("shop_sand",Color("#8d8062"),0.0,0.96)
	host._material("shop_med",Color("#a4a69a"),0.0,0.88)
	host._material("shop_cross",Color("#883b35"),0.0,0.91)
	# Face the central pedestrian corridor. No structure on an axial road.
	_stall("Weapons",44,-14,-PI*0.5,"WEAPONS",0)
	_stall("Armor",44,14,-PI*0.5,"ARMOR",1)
	_stall("Medical",56,-27,-PI*0.5,"MEDICAL",2)
	_stall("Repair",56,27,-PI*0.5,"REPAIR",3)
	_stall("Supplies",-50,-15,PI*0.5,"SUPPLIES",4)
	_stall("Exchange",-50,15,PI*0.5,"EXCHANGE",5)

func _b(n: Node3D,p: Vector3,s: Vector3,key: String,roll: float=0.0) -> MeshInstance3D:
	return host._box(n,p,s,key,roll)

func _beam(n: Node3D,a: Vector3,b: Vector3,w: float,key: String) -> void:
	var delta:=b-a
	var up:=delta.normalized()
	var ref_axis:=Vector3.FORWARD if absf(up.z)<0.95 else Vector3.RIGHT
	var right:=up.cross(ref_axis).normalized()
	var piece:=_b(n,(a+b)*0.5,Vector3(w,delta.length(),w),key)
	piece.basis=Basis(right,up,right.cross(up).normalized())

func _crate(n: Node3D,x: float,z: float,y: float=0.0) -> void:
	_b(n,Vector3(x,y+0.31,z),Vector3(0.76,0.62,0.65),"shop_wood")
	for side in [-1.0,1.0]:
		_b(n,Vector3(x+side*0.27,y+0.32,z+0.34),Vector3(0.10,0.62,0.06),"shop_tin")
		_b(n,Vector3(x+side*0.27,y+0.65,z),Vector3(0.10,0.06,0.65),"shop_tin")

func _sandbags(n: Node3D,x: float,z: float) -> void:
	for k in range(2):
		for i in range(3):
			var bag:=_b(n,Vector3(x+float(i)*0.52+float(k)*0.13,0.13+float(k)*0.24,z),Vector3(0.58,0.25,0.45),"shop_sand")
			bag.rotation.y=rng.randf_range(-0.13,0.13)

func _stall(name_text: String,x: float,z: float,yaw: float,sign: String,kind: int) -> void:
	var n: Node3D=host._site(self,name_text,x,z,yaw)
	var w:=6.8
	var depth:=4.8
	var roof:=3.65
	_b(n,Vector3(0,0.06,0),Vector3(w+0.45,0.12,depth+0.4),"foundation")
	for xx in [-3.25,3.25]:
		for zz in [-2.18,2.18]:
			_b(n,Vector3(xx,0.22,zz),Vector3(0.50,0.44,0.50),"foundation")
			_b(n,Vector3(xx,1.90,zz),Vector3(0.18,3.65,0.18),"shop_wood" if kind==3 else "shop_rust")
			host._solid(n,Vector3(xx,1.90,zz),Vector3(0.36,3.65,0.36))
		for zz in [-1.9,-0.9,0.1]:
			_b(n,Vector3(xx,1.30,zz),Vector3(0.12,2.55,0.95),"shop_canvas" if kind==2 else "shop_tin")
		host._solid(n,Vector3(xx,1.30,-0.9),Vector3(0.22,2.60,2.9))
		_beam(n,Vector3(xx,2.65,-2.1),Vector3(xx,3.58,-0.9),0.10,"shop_rust")
	for i in range(13):
		var xx: float=-3.12+float(i)*0.52
		_b(n,Vector3(xx,1.42,-2.23),Vector3(0.50,2.80,0.15),"shop_canvas" if kind==2 else "shop_tin")
		if kind!=2:
			_b(n,Vector3(xx+0.22,1.42,-2.12),Vector3(0.075,2.8,0.08),"shop_rust")
		var sheet:=_b(n,Vector3(xx,roof,-0.06),Vector3(0.55,0.13,5.30),"shop_canvas" if kind==2 else ("shop_rust" if i%4==0 else "shop_tin"))
		sheet.rotation.x=0.09
		if kind!=2:
			var rib:=_b(n,Vector3(xx+0.22,roof+0.10,-0.06),Vector3(0.075,0.10,5.28),"shop_tin")
			rib.rotation.x=0.09
	host._solid(n,Vector3(0,1.4,-2.23),Vector3(w,2.8,0.24))
	_b(n,Vector3(0,3.32,2.48),Vector3(4.6,0.55,0.13),"dark")
	host._label(n,sign,Vector3(0,3.32,2.58),0.016)
	_b(n,Vector3(0,3.08,1.85),Vector3(0.70,0.14,0.22),"lamp")
	# Open counter and shelves; players can approach from the front.
	_b(n,Vector3(0,0.58,0.97),Vector3(4.45,1.12,0.74),"shop_wood" if kind==3 else "shop_tin")
	_b(n,Vector3(0,1.19,0.97),Vector3(4.65,0.13,0.94),"shop_wood")
	host._solid(n,Vector3(0,0.60,0.97),Vector3(4.45,1.2,0.75))
	for y in [0.42,1.3,2.18]:
		_b(n,Vector3(0,y,-1.65),Vector3(5.65,0.13,0.62),"shop_wood")
	for xx in [-2.65,2.65]:
		_b(n,Vector3(xx,1.40,-1.65),Vector3(0.12,2.80,0.70),"shop_rust")
	for i in range(3):
		_crate(n,-2.30+float(i)*0.87,-1.65,0.48)
	_crate(n,2.55,-1.12)
	_crate(n,2.55,-1.12,0.63)
	if kind==2:
		_b(n,Vector3(0,2.65,2.50),Vector3(0.73,0.71,0.08),"shop_med")
		_b(n,Vector3(0,2.65,2.56),Vector3(0.16,0.51,0.04),"shop_cross")
		_b(n,Vector3(0,2.65,2.56),Vector3(0.51,0.16,0.04),"shop_cross")
		for i in range(4):
			_b(n,Vector3(-1.35+float(i)*0.47,1.43,0.98),Vector3(0.34,0.34,0.30),"shop_med")
	elif kind==3:
		_b(n,Vector3(-1.05,1.46,0.98),Vector3(0.45,0.42,0.40),"shop_rust")
		_b(n,Vector3(-1.05,1.70,0.98),Vector3(0.65,0.16,0.31),"steel")
		for i in range(5):
			_b(n,Vector3(0.12+float(i)*0.32,1.30,0.95),Vector3(0.10,0.08,0.52),"steel",float(i)*0.14)
	elif kind==0:
		# Stylized stock on the weapon rack; no gameplay logic.
		for i in range(5):
			var xx: float=-1.9+float(i)*0.85
			_b(n,Vector3(xx,1.85,-1.33),Vector3(0.13,0.95,0.13),"steel",-0.22)
			_b(n,Vector3(xx,1.63,-1.24),Vector3(0.48,0.12,0.18),"shop_wood",-0.22)
	elif kind==1:
		for i in range(3):
			_b(n,Vector3(-1.35+float(i)*1.1,1.72,-1.33),Vector3(0.70,0.86,0.27),"armor")
	else:
		for i in range(4):
			_crate(n,-1.55+float(i)*0.95,-1.65,1.38)
	_sandbags(n,-3.15,2.05)
	_sandbags(n,1.85,2.05)
	host._finish_module(n)

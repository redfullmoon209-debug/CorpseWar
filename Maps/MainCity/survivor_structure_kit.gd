extends RefCounted
# Actual reusable 3D modules. All coordinates are independent of the locked terrain mesh.
const VEHICLES = preload("res://Maps/JapaneseCity/Vehicles/vehicle_kit.gd")
const VINE_SHADER = preload("res://Maps/MainCity/survivor_vine.gdshader")
var host
var skyline: Node3D
var vine_material: ShaderMaterial

func install(owner_node: Node3D) -> void:
	host=owner_node
	host._wall_material("scrap",Color("#66574b"),0.42,0.82)
	host._wall_material("deck",Color("#646c69"),0.45,0.78)
	host._wall_material("tarp",Color("#777964"),0.0,0.95)
	host._wall_material("rubble",Color("#555852"),0.0,0.95)
	host._material("signal",Color("#e4a85f"),0.0,0.45,true)
	host._material("window",Color("#233137"),0.23,0.42)
	vine_material=ShaderMaterial.new()
	vine_material.shader=VINE_SHADER
	_towers_and_checkpoints()
	_market()
	_services()
	_north_and_south()
	_catwalk()
	_wrecks()
	_skyline()

func _site(title: String,x: float,z: float,yaw: float=0.0) -> Node3D:
	return host._site(host.architecture,title,x,z,yaw)

func _box(n: Node3D,p: Vector3,sz: Vector3,key: String,roll: float=0.0) -> MeshInstance3D:
	return host._box(n,p,sz,key,roll)

func _beam(n: Node3D,a: Vector3,b: Vector3,width: float,key: String,depth: float=0.0) -> void:
	var d:=b-a
	if d.length()<0.001:
		return
	var m:=_box(n,(a+b)*0.5,Vector3(width,d.length(),width if depth<=0.0 else depth),key)
	var up:=d.normalized()
	var ref:=Vector3.FORWARD if absf(up.dot(Vector3.FORWARD))<0.95 else Vector3.RIGHT
	var right:=up.cross(ref).normalized()
	m.basis=Basis(right,up,right.cross(up).normalized())

func _cylinder(n: Node3D,p: Vector3,r: float,h: float,key: String) -> void:
	var mesh:=CylinderMesh.new()
	mesh.top_radius=r
	mesh.bottom_radius=r
	mesh.height=h
	mesh.radial_segments=10
	mesh.rings=1
	var m:=MeshInstance3D.new()
	m.mesh=mesh
	m.material_override=host.mats[key]
	m.position=p
	n.add_child(m)

func _sign(n: Node3D,text: String,p: Vector3,width: float=5.0) -> void:
	_box(n,p,Vector3(width,0.72,0.16),"steel")
	host._label(n,text,p+Vector3(0,0,0.11),0.017)

func _tower(x: float,z: float,yaw: float,idx: int) -> void:
	var n:=_site("SurvivorWatchtower_%02d"%idx,x,z,yaw)
	_box(n,Vector3(0,0.25,0),Vector3(4.6,0.5,4.6),"foundation")
	for xx in [-1.7,1.7]:
		for zz in [-1.7,1.7]:
			_box(n,Vector3(xx,0.6,zz),Vector3(0.86,1.2,0.86),"concrete")
			_beam(n,Vector3(xx,0.7,zz),Vector3(xx*0.83,8.7,zz*0.83),0.28,"steel")
	for side in [-1.0,1.0]:
		for level in [1.0,4.8]:
			_beam(n,Vector3(-1.65,level,side*1.64),Vector3(1.65,level+3.6,side*1.49),0.16,"scrap")
			_beam(n,Vector3(1.65,level,side*1.64),Vector3(-1.65,level+3.6,side*1.49),0.16,"steel")
			_beam(n,Vector3(side*1.64,level,-1.65),Vector3(side*1.49,level+3.6,1.65),0.16,"scrap")
			_beam(n,Vector3(side*1.64,level,1.65),Vector3(side*1.49,level+3.6,-1.65),0.16,"steel")
	_box(n,Vector3(0,8.7,0),Vector3(5.2,0.40,5.2),"deck")
	_box(n,Vector3(0,9.10,0),Vector3(4.5,0.46,4.5),"foundation")
	for side in [-1.0,1.0]:
		_box(n,Vector3(0,9.55,side*2.10),Vector3(4.5,0.85,0.27),"armor")
		_box(n,Vector3(side*2.10,9.55,0),Vector3(0.27,0.85,4.5),"armor")
		_box(n,Vector3(0,10.55,side*2.10),Vector3(4.45,0.18,0.20),"steel")
		_box(n,Vector3(side*2.10,10.55,0),Vector3(0.20,0.18,4.45),"steel")
		for cross in [-1.98,1.98]:
			_box(n,Vector3(cross,10.1,side*1.98),Vector3(0.25,2.55,0.25),"steel")
	_box(n,Vector3(0,11.45,0),Vector3(5.3,0.24,5.3),"scrap")
	_box(n,Vector3(0,11.68,0),Vector3(4.85,0.18,4.85),"armor")
	_cylinder(n,Vector3(1.55,12.9,-1.55),0.065,2.6,"steel")
	_beam(n,Vector3(0.8,13.75,-1.55),Vector3(2.3,13.75,-1.55),0.065,"steel")
	_box(n,Vector3(0,10.3,2.43),Vector3(1.15,0.56,0.48),"dark")
	_box(n,Vector3(0,10.3,2.71),Vector3(0.91,0.40,0.12),"signal")
	for i in range(19):
		_box(n,Vector3(0,0.7+i*0.42,-1.93),Vector3(0.72,0.10,0.12),"steel")
	for side in [-1.0,1.0]:
		_box(n,Vector3(side*0.41,4.5,-1.93),Vector3(0.10,8.0,0.12),"steel")
	host._solid(n,Vector3(0,4.4,0),Vector3(4.2,8.8,4.2))
	host._finish_module(n)

func _barrier(n: Node3D,x: float,z: float,span: float) -> void:
	host._profile(n,Vector3(x,0,z),span,PackedVector2Array([Vector2(0,-0.53),Vector2(0.25,-0.53),Vector2(1.12,-0.25),Vector2(1.12,0.25),Vector2(0.25,0.53),Vector2(0,0.53)]),"concrete")
	_box(n,Vector3(x,0.82,z+0.31),Vector3(span-0.12,0.24,0.04),"hazard")
	host._solid(n,Vector3(x,0.55,z),Vector3(span,1.1,1.10))

func _checkpoint(x: float,z: float,yaw: float,idx: int) -> void:
	var n:=_site("QuarantineCheckpoint_%02d"%idx,x,z,yaw)
	# Open-sided scanner canopy, well outside the road center.
	for xx in [-2.5,2.5]:
		for zz in [-1.8,1.8]:
			_box(n,Vector3(xx,0.3,zz),Vector3(0.82,0.6,0.82),"foundation")
			_box(n,Vector3(xx,2.1,zz),Vector3(0.31,4.2,0.31),"steel")
			host._solid(n,Vector3(xx,2.1,zz),Vector3(0.65,4.2,0.65))
	_box(n,Vector3(0,4.3,0),Vector3(6.0,0.36,4.5),"armor")
	for i in range(9):
		_box(n,Vector3(-2.65+i*0.66,4.53,0),Vector3(0.10,0.14,4.52),"scrap")
	_box(n,Vector3(-1.6,1.2,-1.2),Vector3(1.5,2.4,1.0),"foundation")
	_box(n,Vector3(-1.6,1.75,-0.65),Vector3(1.16,0.65,0.12),"window")
	host._solid(n,Vector3(-1.6,1.2,-1.2),Vector3(1.5,2.4,1.0))
	_barrier(n,0,2.15,4.8)
	_sign(n,"QUARANTINE",Vector3(0,3.85,2.15),4.2)
	_box(n,Vector3(0,3.4,2.1),Vector3(1.0,0.12,0.12),"signal")
	host._finish_module(n)

func _towers_and_checkpoints() -> void:
	for i in range(8):
		var angle:=TAU*(float(i)+0.5)/8.0
		var dir:=Vector2(cos(angle),sin(angle))
		var radius: float=float(host.ground.call("city_radius",dir.x,dir.y))-11.5
		_tower(dir.x*radius,dir.y*radius,-angle+PI*0.5,i)
	for i in range(4):
		var a:=TAU*float(i)/4.0
		var dir:=Vector2(cos(a),sin(a))
		var side:=Vector2(-dir.y,dir.x)
		var radius: float=float(host.ground.call("city_radius",dir.x,dir.y))-15.0
		var p:=dir*radius+side*11.0
		_checkpoint(p.x,p.y,-a+PI*0.5,i)

func _shelter(title: String,x: float,z: float,yaw: float,w: float,d: float,sign: String) -> void:
	var n:=_site(title,x,z,yaw)
	var h:=3.85
	for xx in [-w*0.5,w*0.5]:
		for zz in [-d*0.5,d*0.5]:
			_box(n,Vector3(xx,0.22,zz),Vector3(0.65,0.44,0.65),"foundation")
			_box(n,Vector3(xx,h*0.5,zz),Vector3(0.22,h,0.22),"steel")
			host._solid(n,Vector3(xx,h*0.5,zz),Vector3(0.48,h,0.48))
	for side in [-1.0,1.0]:
		_beam(n,Vector3(-w*0.5,h,side*d*0.5),Vector3(w*0.5,h,side*d*0.5),0.24,"steel")
		_beam(n,Vector3(side*w*0.5,h-1.1,-d*0.5),Vector3(side*(w*0.5-1.3),h,-d*0.5),0.14,"scrap")
	for i in range(ceili(w/0.85)):
		var px: float=-w*0.5+(float(i)+0.5)*0.85
		_box(n,Vector3(px,h+0.12,0),Vector3(0.84,0.14,d+0.75),"scrap" if i%3==0 else "armor")
		_box(n,Vector3(px-0.38,h+0.23,0),Vector3(0.08,0.12,d+0.75),"steel")
	for zz in [-d*0.28,d*0.28]:
		_beam(n,Vector3(-w*0.5,h-0.13,zz),Vector3(w*0.5,h-0.13,zz),0.15,"steel")
	_box(n,Vector3(0,h-0.24,0),Vector3(w*0.6,0.11,0.14),"lamp")
	_sign(n,sign,Vector3(0,h-0.4,d*0.5+0.10),minf(w-0.5,5.8))
	# Low back barricade only; front and sides remain open.
	_barrier(n,0,-d*0.5,w-0.9)
	host._finish_module(n)

func _bunker(title: String,x: float,z: float,yaw: float,w: float,d: float,sign: String) -> void:
	var n:=_site(title,x,z,yaw)
	_box(n,Vector3(0,0.26,0),Vector3(w+0.5,0.52,d+0.5),"foundation")
	_box(n,Vector3(0,2.15,0),Vector3(w,3.9,d),"concrete")
	_box(n,Vector3(0,4.25,0),Vector3(w+0.6,0.45,d+0.6),"steel")
	_box(n,Vector3(0,4.55,0),Vector3(w-0.15,0.22,d-0.15),"armor")
	for side in [-1.0,1.0]:
		_box(n,Vector3(side*(w*0.5-0.22),2.05,d*0.5+0.15),Vector3(0.52,4.1,0.48),"foundation")
		_box(n,Vector3(side*w*0.30,2.6,d*0.5+0.10),Vector3(w*0.22,0.8,0.22),"steel")
		_box(n,Vector3(side*w*0.30,2.6,d*0.5+0.24),Vector3(w*0.19,0.43,0.09),"window")
		for i in range(4):
			_box(n,Vector3(side*w*0.30-w*0.075+i*w*0.05,2.6,d*0.5+0.31),Vector3(0.10,0.55,0.10),"steel")
		_box(n,Vector3(side*w*0.27,1.24,d*0.5+0.12),Vector3(w*0.26,1.3,0.17),"armor")
		_box(n,Vector3(side*1.52,2.8,d*0.5+0.36),Vector3(0.23,0.44,0.25),"signal")
	_box(n,Vector3(0,1.52,d*0.5+0.18),Vector3(2.7,3.04,0.28),"steel")
	_box(n,Vector3(0,1.45,d*0.5+0.36),Vector3(2.38,2.86,0.14),"armor")
	for i in range(7):
		_box(n,Vector3(0,0.35+i*0.37,d*0.5+0.46),Vector3(2.28,0.065,0.08),"steel")
	_sign(n,sign,Vector3(0,3.67,d*0.5+0.36),minf(w-1.0,6.2))
	_box(n,Vector3(0,3.25,d*0.5+0.72),Vector3(4.1,0.23,1.25),"scrap")
	_box(n,Vector3(w*0.28,4.98,-d*0.20),Vector3(1.65,0.75,1.3),"steel")
	for i in range(5):
		_box(n,Vector3(w*0.28,4.72+i*0.12,-d*0.20+0.67),Vector3(1.52,0.045,0.10),"trim")
	_cylinder(n,Vector3(-w*0.28,5.02,-d*0.20),0.22,1.1,"scrap")
	host._solid(n,Vector3(0,2.2,0),Vector3(w,4.4,d))
	host._finish_module(n)
	_vines(x,z,yaw,w,d)

func _market() -> void:
	_shelter("SalvageMarketShelter_A",-58,-17,PI,12,7,"SALVAGE / A")
	_shelter("SalvageMarketShelter_B",-58,17,0.0,12,7,"SALVAGE / B")
	_shelter("SalvageMarketShelter_C",-78,-17,PI,12,7,"EXCHANGE / C")
	_shelter("SalvageMarketShelter_D",-78,17,0.0,12,7,"EXCHANGE / D")
	_bunker("ReinforcedStorage",-88,-27,PI*0.5,8,6,"STORAGE")
	# Keep the west axial road and broad social apron open: storage offset away from z=0.
	# Storage sits on its own side of the market, not across the road.

func _services() -> void:
	_bunker("SurvivorArmory",57,-23,-PI*0.5,10,8,"ARMORY")
	_bunker("FieldMedicalDepot",57,23,-PI*0.5,10,8,"MEDICAL")
	_shelter("MaintenanceOutpost",44,23,-PI*0.5,9,6,"REPAIR")

func _north_and_south() -> void:
	_shelter("WarpStagingNorthWest",-23,-48,0.0,10,6,"TRANSIT / A")
	_shelter("WarpStagingNorthEast",23,-48,0.0,10,6,"TRANSIT / B")
	_bunker("GuildCommandPost",-20,53,PI,12,8,"GUILD COMMAND")
	_shelter("SurvivorAssembly",20,50,PI,13,8,"ASSEMBLY")

func _catwalk() -> void:
	# Low walkable scrap deck along the east service zone. Ends meet original +3m ground.
	var n:=_site("WalkableServiceCatwalk",46,-20,0.0)
	_box(n,Vector3(0,1.07,0),Vector3(3.1,0.26,12.0),"deck")
	for end in [-1.0,1.0]:
		var ramp:=_box(n,Vector3(0,0.51,end*8.0),Vector3(3.1,0.18,sqrt(16.0+1.44)),"scrap")
		ramp.rotation.x=end*atan2(1.2,4.0)
	for side in [-1.0,1.0]:
		for z in [-5.5,-2.75,0.0,2.75,5.5]:
			_box(n,Vector3(side*1.44,0.52,z),Vector3(0.18,1.04,0.18),"steel")
			_box(n,Vector3(side*1.44,1.64,z),Vector3(0.10,0.88,0.10),"steel")
		_box(n,Vector3(side*1.44,2.03,0),Vector3(0.12,0.12,12.0),"steel")
		_box(n,Vector3(side*1.44,1.65,0),Vector3(0.08,0.08,12.0),"scrap")
		host._solid(n,Vector3(side*1.50,1.0,0),Vector3(0.16,2.0,12.0))
	for i in range(24):
		_box(n,Vector3(0,1.205,-5.75+i*0.5),Vector3(2.74,0.025,0.045),"steel")
	host._finish_module(n)

func _vines(x: float,z: float,yaw: float,w: float,d: float) -> void:
	# Independent foliage strip with time-driven leaf movement, never merged with bunker.
	var n: Node3D=host._site(host.vegetation,"IndependentWallVines",x,z,yaw)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(vine_material)
	for strand in range(3):
		var xx: float=-w*0.43+strand*0.43
		for j in range(9):
			var y: float=4.2-j*0.32
			var p:=Vector3(xx+0.14*sin(float(j)*1.9+strand),y,d*0.5+0.20)
			var leaf:=0.22+0.035*sin(float(j+strand))
			for v in [p+Vector3(-leaf,0,0),p+Vector3(0,leaf*0.7,0.08),p+Vector3(leaf,0,0),p+Vector3(-leaf,0,0),p+Vector3(leaf,0,0),p+Vector3(0,-leaf*0.7,0.08)]:
				st.set_color(Color(0.32+strand*0.05,0.43+float(j%3)*0.035,0.24))
				st.add_vertex(v)
	st.generate_normals()
	var mi:=MeshInstance3D.new()
	mi.mesh=st.commit()
	n.add_child(mi)
	n.set_meta("keep_separate_for_wind",true)

func _wrecks() -> void:
	var kit=VEHICLES.new()
	kit._palette()
	var car: Mesh=kit._make_vehicle(0)
	var van: Mesh=kit._make_vehicle(2)
	kit.free()
	var sites: Array[Vector2]=[Vector2(82,16),Vector2(-113,-15),Vector2(14,-83),Vector2(-15,84)]
	for i in range(sites.size()):
		var p: Vector2=sites[i]
		var n:=_site("PerimeterWreck_%02d"%i,p.x,p.y,float(i)*1.6+0.2)
		var m:=MeshInstance3D.new()
		m.mesh=car if i%2==0 else van
		m.rotation.z=0.085 if i%2==0 else -0.055
		n.add_child(m)
		host._solid(n,Vector3(0,0.85,0),Vector3(2.0,1.7,4.9))
		for j in range(3):
			var debris:=_box(n,Vector3(1.7+0.3*j,0.1,0.6-j*0.8),Vector3(0.46,0.12,0.63),"scrap")
			debris.rotation.y=0.4*j

func _skyline() -> void:
	skyline=Node3D.new()
	skyline.name="IndependentForbiddenUrbanSilhouettes"
	host.add_child(skyline)
	var rng:=RandomNumberGenerator.new()
	rng.seed=94107
	# Outside walk bounds only, no collider, separated from locked mountain terrain.
	for i in range(22):
		var a:=TAU*float(i)/22.0+rng.randf_range(-0.06,0.06)
		var radius:=rng.randf_range(395.0,610.0)
		var p:=Vector2(cos(a),sin(a))*radius
		var n: Node3D=host._site(skyline,"RuinedSkyline_%02d"%i,p.x,p.y,a)
		n.position.y-=3.0
		var w:=rng.randf_range(12.0,24.0)
		var depth:=rng.randf_range(12.0,21.0)
		var floors:=rng.randi_range(7,17)
		var h:=float(floors)*3.5
		_box(n,Vector3(-w*0.14,h*0.5,0),Vector3(w*0.72,h,depth),"rubble")
		_box(n,Vector3(w*0.36,h*0.36,0),Vector3(w*0.28,h*0.72,depth),"foundation")
		for f in range(floors):
			var y:=float(f)*3.5+1.8
			for side in [-1.0,1.0]:
				_box(n,Vector3(-w*0.14,y,side*(depth*0.5+0.05)),Vector3(w*0.65,1.22,0.13),"dark")
				for j in range(3):
					_box(n,Vector3(-w*0.40+j*w*0.25,y,side*(depth*0.5+0.16)),Vector3(0.35,1.45,0.25),"rubble")
		for j in range(4):
			var xx: float=-w*0.42+j*w*0.20
			var high:=rng.randf_range(1.5,7.0)
			_box(n,Vector3(xx,h+high*0.5,0),Vector3(w*0.12,high,depth*0.8),"rubble")
		host._finish_module(n)

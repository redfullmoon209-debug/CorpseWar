extends Node3D
# Original unbranded Japanese vehicle kit. Four distinct curved meshes, shared per type.
# Replaces original car collision proxies and their baked triangles at scene load.
const PAINT = preload("res://Maps/JapaneseCity/Vehicles/vehicle_paint.gdshader")
const GLASS = preload("res://Maps/JapaneseCity/Vehicles/vehicle_glass.gdshader")
const TEX = "res://Maps/JapaneseCity/Textures/"
var models: Array[ArrayMesh] = []
var materials: Dictionary = {}
var mesh_tools: Dictionary = {}
var old_boxes: Array[AABB] = []
var grid: Dictionary = {}
const CELL := 10.0

func install(city: Node3D) -> void:
	var collision := city.get_node("Collision") as StaticBody3D
	var locations: Array[Transform3D] = []
	for child in collision.get_children():
		var c := child as CollisionShape3D
		if c == null or not c.shape is BoxShape3D:
			continue
		var size := (c.shape as BoxShape3D).size
		if absf(size.x-1.83)>0.002 or absf(size.y-1.5)>0.002:
			continue
		locations.append(c.transform)
		var half := Vector3(1.12,1.13,size.z*0.5+0.18)
		var box := c.transform * AABB(-half,half*2.0)
		box.position.y = -0.035
		box.size.y = 2.12
		_register_box(box)
		collision.remove_child(c)
		c.queue_free()
	_strip_old(city.get_node("Geometry"))
	_palette()
	for kind in range(4):
		models.append(_make_vehicle(kind))
	# Keep approximately half the old locations clear for MMORPG movement.
	for i in range(locations.size()):
		if i%2 != 0:
			continue
		var t: Transform3D = locations[i]
		var kind := i%3
		_place(collision,kind,t.origin*Vector3(1,0,1),t.basis.get_euler().y,i)
	_place(collision,3,Vector3(-5.5,0,-26),0.0,72)

func _register_box(b: AABB) -> void:
	var index := old_boxes.size()
	old_boxes.append(b)
	for x in range(floori(b.position.x/CELL),floori(b.end.x/CELL)+1):
		for z in range(floori(b.position.z/CELL),floori(b.end.z/CELL)+1):
			var k := Vector2i(x,z)
			if not grid.has(k):
				grid[k] = []
			grid[k].append(index)

func _old_triangle(a: Vector3,b: Vector3,c: Vector3) -> bool:
	var center := (a+b+c)/3.0
	if center.y<0.035 or center.y>2.1:
		return false
	var k := Vector2i(floori(center.x/CELL),floori(center.z/CELL))
	for idx in grid.get(k,[]):
		var box: AABB = old_boxes[idx]
		if box.has_point(center) and box.has_point(a) and box.has_point(b) and box.has_point(c):
			return true
	return false

func _strip_old(node: Node) -> void:
	if node is MeshInstance3D:
		var instance := node as MeshInstance3D
		if instance.mesh is ArrayMesh:
			var source := instance.mesh as ArrayMesh
			var result := ArrayMesh.new()
			var changed := false
			for j in range(source.get_surface_count()):
				var mat := instance.get_active_material(j) as StandardMaterial3D
				var key := "" if mat == null else mat.resource_name.to_lower()
				if mat != null and mat.albedo_texture != null:
					var filename := mat.albedo_texture.resource_path.get_file().get_basename()
					if filename.ends_with("_base"):
						key = filename.trim_suffix("_base")
				if key == "puddle":
					changed = true
					continue
				var arrays := source.surface_get_arrays(j)
				if key in ["paint_cream","paint_blue","paint_red","steel","rust","glass","tire","white"]:
					var vertices: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
					var indices: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
					if indices.is_empty():
						for i in range(vertices.size()):
							indices.append(i)
					var kept := PackedInt32Array()
					# Geometry is authored in map-space; glTF chunk instances are identity.
					for i in range(0,indices.size()-2,3):
						var a := indices[i]
						var b := indices[i+1]
						var c := indices[i+2]
						if _old_triangle(vertices[a],vertices[b],vertices[c]):
							changed = true
						else:
							kept.append(a)
							kept.append(b)
							kept.append(c)
					if kept.is_empty():
						continue
					arrays[Mesh.ARRAY_INDEX] = kept
				result.add_surface_from_arrays(source.surface_get_primitive_type(j),arrays)
				result.surface_set_material(result.get_surface_count()-1,source.surface_get_material(j))
			if changed:
				instance.mesh = result
	for child in node.get_children():
		_strip_old(child)

func _mat(key: String,color: Color,rough: float,metal: float=0.0) -> void:
	var m := StandardMaterial3D.new()
	m.albedo_color=color
	m.roughness=rough
	m.metallic=metal
	m.cull_mode=BaseMaterial3D.CULL_DISABLED
	materials[key]=m

func _palette() -> void:
	for i in range(4):
		var m := ShaderMaterial.new()
		m.shader=PAINT
		m.set_shader_parameter("paint",[Color("#c4c5bd"),Color("#9aa7ad"),Color("#d2cec1"),Color("#c9c7bb")][i])
		m.set_shader_parameter("corrosion",load(TEX+"rust_base.jpg"))
		materials["body"+str(i)]=m
	var glass := ShaderMaterial.new()
	glass.shader=GLASS
	materials["glass"]=glass
	_mat("rubber",Color("#262827"),0.94)
	_mat("trim",Color("#24292b"),0.76)
	_mat("steel",Color("#727777"),0.56,0.65)
	_mat("rust",Color("#604637"),0.91,0.18)
	_mat("lamp",Color("#b7b8ac"),0.36,0.1)
	_mat("tail",Color("#703229"),0.49)
	_mat("amber",Color("#a57836"),0.48)
	_mat("plate",Color("#a9aaa1"),0.82)
	_mat("yellowplate",Color("#b09b49"),0.82)
	_mat("blue",Color("#405d73"),0.73)
	_mat("redstripe",Color("#86514a"),0.75)

func _st(key: String) -> SurfaceTool:
	if not mesh_tools.has(key):
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		tool.set_material(materials[key])
		mesh_tools[key]=tool
	return mesh_tools[key]

func _tri(key: String,a: Vector3,b: Vector3,c: Vector3,uv_a: Vector2=Vector2.ZERO,uv_b: Vector2=Vector2.RIGHT,uv_c: Vector2=Vector2.ONE) -> void:
	var st := _st(key)
	st.set_uv(uv_a); st.add_vertex(a)
	st.set_uv(uv_b); st.add_vertex(b)
	st.set_uv(uv_c); st.add_vertex(c)

func _quad(key: String,a: Vector3,b: Vector3,c: Vector3,d: Vector3) -> void:
	_tri(key,a,b,c,Vector2.ZERO,Vector2.RIGHT,Vector2.ONE)
	_tri(key,a,c,d,Vector2.ZERO,Vector2.ONE,Vector2.DOWN)

func _patch(key: String,a: Vector3,b: Vector3,c: Vector3,d: Vector3,steps: int=6) -> void:
	for i in range(steps):
		var t0 := float(i)/float(steps)
		var t1 := float(i+1)/float(steps)
		var p0 := a.lerp(b,t0)
		var p1 := a.lerp(b,t1)
		var p2 := d.lerp(c,t1)
		var p3 := d.lerp(c,t0)
		_tri(key,p0,p1,p2,Vector2(t0,0),Vector2(t1,0),Vector2(t1,1))
		_tri(key,p0,p2,p3,Vector2(t0,0),Vector2(t1,1),Vector2(t0,1))

func _box(key: String,p: Vector3,size: Vector3) -> void:
	var h:=size*0.5
	var v: Array[Vector3]=[]
	for y in [-1.0,1.0]:
		for z in [-1.0,1.0]:
			for x in [-1.0,1.0]:
				v.append(p+Vector3(x*h.x,y*h.y,z*h.z))
	for face in [[0,2,3,1],[4,5,7,6],[0,1,5,4],[2,6,7,3],[0,4,6,2],[1,3,7,5]]:
		_quad(key,v[face[0]],v[face[1]],v[face[2]],v[face[3]])

func _ring_point(center: Vector3,side: float,angle: float,r: float,axial: float) -> Vector3:
	return center+Vector3(side*axial,cos(angle)*r,sin(angle)*r)

func _wheel(center: Vector3,side: float,r: float,width: float,spokes: int) -> void:
	# Rounded tyre shoulders, recessed alloy rim and real radial spokes.
	var profile := [[-0.5,0.77],[-0.50,0.90],[-0.38,0.985],[-0.20,1.0],[0.20,1.0],[0.38,0.985],[0.50,0.90],[0.50,0.77]]
	for j in range(profile.size()-1):
		for i in range(40):
			var a:=TAU*float(i)/40.0
			var b:=TAU*float(i+1)/40.0
			var p: Array=profile[j]
			var q: Array=profile[j+1]
			_quad("rubber",_ring_point(center,side,a,r*p[1],width*p[0]),_ring_point(center,side,b,r*p[1],width*p[0]),_ring_point(center,side,b,r*q[1],width*q[0]),_ring_point(center,side,a,r*q[1],width*q[0]))
	var front := width*0.50+0.008
	for i in range(40):
		var a:=TAU*float(i)/40.0
		var b:=TAU*float(i+1)/40.0
		_quad("steel",_ring_point(center,side,a,r*0.76,front),_ring_point(center,side,b,r*0.76,front),_ring_point(center,side,b,r*0.64,front),_ring_point(center,side,a,r*0.64,front))
		_tri("trim",center+Vector3(side*(front-0.045),0,0),_ring_point(center,side,a,r*0.64,front-0.045),_ring_point(center,side,b,r*0.64,front-0.045))
		_tri("rust",center+Vector3(side*(front+0.008),0,0),_ring_point(center,side,a,r*0.20,front+0.008),_ring_point(center,side,b,r*0.20,front+0.008))
	for i in range(spokes):
		var a:=TAU*float(i)/float(spokes)
		_quad("steel",_ring_point(center,side,a-0.15,r*0.20,front),_ring_point(center,side,a+0.15,r*0.20,front),_ring_point(center,side,a+0.10,r*0.65,front),_ring_point(center,side,a-0.10,r*0.65,front))
		_box("rust",_ring_point(center,side,a,r*0.13,front+0.015),Vector3(0.02,0.027,0.027))

func _dims(kind: int) -> Vector3:
	return [Vector3(1.48,1.58,3.39),Vector3(1.78,1.45,4.55),Vector3(1.82,1.98,4.70),Vector3(2.48,3.06,10.2)][kind]

func _make_vehicle(kind: int) -> ArrayMesh:
	mesh_tools.clear()
	var dim := _dims(kind)
	var w:=dim.x*0.5
	var l:=dim.z*0.5
	var h:=dim.y
	var bus:=kind==3
	var van:=kind==2
	var r:=0.48 if bus else (0.32 if kind!=0 else 0.28)
	var axle:=l*(0.66 if bus else 0.63)
	var sill:=0.23 if not bus else 0.31
	var belt:=h*(0.49 if bus else (0.54 if van else 0.60))
	var roof_start: float = -l*(0.88 if bus else (0.89 if van else 0.70))
	var roof_end: float = l*(0.91 if bus else (0.58 if van else (0.25 if kind==1 else 0.36)))
	var front_glass:=l*(0.95 if bus else (0.89 if van else 0.61))
	var back_glass: float = -l*(0.94 if bus or van else (0.80 if kind==1 else 0.88))
	var body:="body"+str(kind)
	var steps:=ceili(dim.z/0.065)
	# Swept sculpted side panels. Real arch openings, rounded nose and tail.
	for i in range(steps):
		var z0:=lerpf(-l,l,float(i)/float(steps))
		var z1:=lerpf(-l,l,float(i+1)/float(steps))
		var x0:=_half_width(z0,l,w)
		var x1:=_half_width(z1,l,w)
		var low0:=_arch(z0,axle,r,sill)
		var low1:=_arch(z1,axle,r,sill)
		var top0:=_belt(z0,l,belt,bus,van)
		var top1:=_belt(z1,l,belt,bus,van)
		for side in [-1.0,1.0]:
			var p0:=Vector3(side*x0*0.94,low0,z0)
			var p1:=Vector3(side*x1*0.94,low1,z1)
			var m0:=Vector3(side*x0,lerpf(low0,top0,0.47),z0)
			var m1:=Vector3(side*x1,lerpf(low1,top1,0.47),z1)
			var t0:=Vector3(side*x0*0.94,top0,z0)
			var t1:=Vector3(side*x1*0.94,top1,z1)
			_quad(body,p0,p1,m1,m0)
			_quad(body,m0,m1,t1,t0)
			if bus:
				var stripe_y:=belt*0.70
				if low0<stripe_y-0.12 and low1<stripe_y-0.12:
					_quad("blue",Vector3(side*x0*0.998,stripe_y-0.13,z0),Vector3(side*x1*0.998,stripe_y-0.13,z1),Vector3(side*x1*0.998,stripe_y+0.11,z1),Vector3(side*x0*0.998,stripe_y+0.11,z0))
			elif van and low0<belt*0.66-0.07 and low1<belt*0.66-0.07:
				var sy:=belt*0.66
				_quad("redstripe",Vector3(side*x0*0.998,sy-0.06,z0),Vector3(side*x1*0.998,sy-0.06,z1),Vector3(side*x1*0.998,sy+0.06,z1),Vector3(side*x0*0.998,sy+0.06,z0))
		# Hood and rear deck, never cover cabin glazing.
		if z0>=front_glass or z1<=back_glass:
			_quad(body,Vector3(-x0*0.94,top0,z0),Vector3(x0*0.94,top0,z0),Vector3(x1*0.94,top1,z1),Vector3(-x1*0.94,top1,z1))
	# Sloping cabin glazing and separate curved roof shell.
	var roof_w:=w*(0.91 if bus or van else 0.76)
	var edge_y:=h-0.13
	_patch("glass",Vector3(-w*0.89,belt,front_glass),Vector3(w*0.89,belt,front_glass),Vector3(roof_w,edge_y,roof_end),Vector3(-roof_w,edge_y,roof_end))
	_patch("glass",Vector3(w*0.89,belt,back_glass),Vector3(-w*0.89,belt,back_glass),Vector3(-roof_w,edge_y,roof_start),Vector3(roof_w,edge_y,roof_start))
	for i in range(12):
		var x0:=lerpf(-roof_w,roof_w,float(i)/12.0)
		var x1:=lerpf(-roof_w,roof_w,float(i+1)/12.0)
		var y0:=edge_y+0.13*(1.0-pow(absf(x0/roof_w),2.0))
		var y1:=edge_y+0.13*(1.0-pow(absf(x1/roof_w),2.0))
		_quad(body,Vector3(x0,y0,roof_start),Vector3(x1,y1,roof_start),Vector3(x1,y1,roof_end),Vector3(x0,y0,roof_end))
	for side in [-1.0,1.0]:
		var n:=7 if bus else (3 if van else 2)
		var x: float = float(side)*w*0.91
		var roof_x: float = float(side)*roof_w
		# Front and back pillars follow windshield rake.
		_quad(body,Vector3(x,belt,front_glass),Vector3(x,belt,front_glass-0.11),Vector3(roof_x,edge_y,roof_end-0.11),Vector3(roof_x,edge_y,roof_end))
		_quad(body,Vector3(x,belt,back_glass+0.11),Vector3(x,belt,back_glass),Vector3(roof_x,edge_y,roof_start),Vector3(roof_x,edge_y,roof_start+0.11))
		for i in range(n):
			var t0:=float(i)/float(n)
			var t1:=float(i+1)/float(n)
			var zb0:=lerpf(back_glass+0.12,front_glass-0.12,t0)
			var zb1:=lerpf(back_glass+0.12,front_glass-0.12,t1)
			var zt0:=lerpf(roof_start+0.07,roof_end-0.07,t0)
			var zt1:=lerpf(roof_start+0.07,roof_end-0.07,t1)
			var mat:=body if van and i<2 else "glass"
			_patch(mat,Vector3(x,belt+0.025,zb0+0.045),Vector3(x,belt+0.025,zb1-0.045),Vector3(roof_x,edge_y,zt1-0.04),Vector3(roof_x,edge_y,zt0+0.04))
			_quad(body,Vector3(x,belt,zb0-0.025),Vector3(x,belt,zb0+0.045),Vector3(roof_x,edge_y,zt0+0.045),Vector3(roof_x,edge_y,zt0-0.025))
			if not bus:
				_box("trim",Vector3(side*w*0.975,belt-0.13,zb1-0.20),Vector3(0.045,0.045,0.16))
		_box("trim",Vector3(side*(w+0.045),belt-0.05,front_glass-0.16),Vector3(0.19,0.08,0.08))
		_box(body,Vector3(side*(w+0.14),belt+0.03,front_glass-0.16),Vector3(0.18,0.15,0.20))
		_box("glass",Vector3(side*(w+0.14),belt+0.03,front_glass-0.27),Vector3(0.15,0.11,0.02))
		for z in [-axle,axle]:
			_wheel(Vector3(side*(w-0.09),r,z),side,r,0.20 if not bus else 0.28,8 if kind==1 else 6)
	# Front and rear fascia, recessed grille, separate bumper, lenses and plate.
	for end in [-1.0,1.0]:
		var zz: float = float(end)*l
		var ew:=_half_width(zz,l,w)*0.94
		var top:=_belt(zz,l,belt,bus,van)
		_quad(body,Vector3(-ew,sill,zz),Vector3(ew,sill,zz),Vector3(ew,top,zz),Vector3(-ew,top,zz))
		_box("trim",Vector3(0,sill+0.07,zz),Vector3(w*1.65,0.15,0.09))
		for side in [-1.0,1.0]:
			_box("trim",Vector3(side*w*0.67,top-0.16,zz+end*0.015),Vector3(w*0.51,0.22,0.06))
			_box("lamp" if end>0.0 else "tail",Vector3(side*w*0.67,top-0.16,zz+end*0.05),Vector3(w*0.43,0.15,0.045))
			_box("amber",Vector3(side*w*0.87,top-0.16,zz+end*0.055),Vector3(0.07,0.13,0.05))
		_box("trim",Vector3(0,top-0.28,zz+end*0.035),Vector3(w*0.73,0.22,0.06))
		for row in range(3):
			_box("steel",Vector3(0,top-0.36+float(row)*0.075,zz+end*0.07),Vector3(w*0.65,0.018,0.022))
		_box("yellowplate" if kind==0 else "plate",Vector3(0,sill+0.22,zz+end*0.075),Vector3(0.32,0.16,0.027))
	# Dark underbody, not visible through wheel arches.
	_box("trim",Vector3(0,sill+0.05,0),Vector3(w*1.36,0.16,dim.z*0.83))
	if bus:
		_box(body,Vector3(0,h+0.07,-0.8),Vector3(dim.x*0.69,0.19,2.3))
		_box("trim",Vector3(0,h+0.08,-2.01),Vector3(dim.x*0.61,0.11,0.05))
	var result := ArrayMesh.new()
	for key in mesh_tools:
		var tool: SurfaceTool=mesh_tools[key]
		tool.generate_normals()
		tool.index()
		tool.commit(result)
	return result

func _half_width(z: float,l: float,w: float) -> float:
	return w*(1.0-0.15*pow(absf(z/l),12.0))

func _arch(z: float,axle: float,r: float,sill: float) -> float:
	var delta:=absf(absf(z)-axle)
	var arch:=r+0.065
	return maxf(sill,r+sqrt(maxf(0.0,arch*arch-delta*delta))) if delta<arch else sill

func _belt(z: float,l: float,belt: float,bus: bool,van: bool) -> float:
	return belt-(0.025 if bus else (0.08 if van else 0.16))*pow(absf(z/l),5.0)

func _place(collision: StaticBody3D,kind: int,p: Vector3,yaw: float,id: int) -> void:
	var dim:=_dims(kind)
	var model:=MeshInstance3D.new()
	model.name="UnbrandedVehicle_%d_%d"%[kind,id]
	model.mesh=models[kind]
	model.position=p
	model.rotation.y=yaw
	add_child(model)
	var proxy:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(dim.x+0.08,dim.y,dim.z+0.08)
	proxy.shape=shape
	proxy.position=p+Vector3.UP*dim.y*0.5
	proxy.rotation.y=yaw
	collision.add_child(proxy)
	# Fictional Japanese-format plates, no manufacturer badges or real company names.
	for end in [-1.0,1.0]:
		var plate:=Label3D.new()
		plate.text="%02d-%02d"%[(id*17+31)%100,(id*29+42)%100]
		plate.font_size=42
		plate.pixel_size=0.0018
		plate.outline_size=0
		plate.modulate=Color("#28332c")
		plate.position=Vector3(0,(0.31 if kind==3 else 0.23)+0.22,end*(dim.z*0.5+0.091))
		plate.rotation.y=0.0 if end>0.0 else PI
		model.add_child(plate)
	if kind==3:
		var route:=Label3D.new()
		route.text="C10  CITY LOOP"
		route.font_size=48
		route.pixel_size=0.0025
		route.modulate=Color("#a39b73")
		route.outline_size=0
		route.position=Vector3(0,dim.y-0.22,dim.z*0.5-0.02)
		model.add_child(route)

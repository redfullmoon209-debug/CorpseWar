extends Node3D
# Visual fence at the actual edge of the locked 500m main map.
# Player movement remains limited by MainCityGround.walk_position (249m).
var ground: Node3D
const EDGE:=249.5
const HEIGHT:=3.2
var unit:=BoxMesh.new()
var iron:=StandardMaterial3D.new()
var sign_mat:=StandardMaterial3D.new()
var dark:=StandardMaterial3D.new()

func _ready() -> void:
	unit.size=Vector3.ONE
	iron.albedo_color=Color("#51453b")
	iron.metallic=0.55
	iron.roughness=0.88
	dark.albedo_color=Color("#2b2e2b")
	dark.roughness=0.92
	sign_mat.albedo_color=Color("#8f773b")
	sign_mat.roughness=0.94
	for i in range(4):
		_side(i)

func _point(i: int,t: float) -> Vector3:
	var p:=Vector3(t,0,EDGE)
	p=p.rotated(Vector3.UP,float(i)*PI*0.5)
	p.y=float(ground.call("floor_y",p.x,p.z))
	return p

func _beam(st: SurfaceTool,a: Vector3,b: Vector3,w: float,depth: float) -> void:
	var delta:=b-a
	if delta.length_squared()<0.00001:
		return
	var up:=delta.normalized()
	var ref_axis:=Vector3.UP if absf(up.y)<0.95 else Vector3.RIGHT
	var right:=up.cross(ref_axis).normalized()
	var front:=right.cross(up).normalized()
	st.append_from(unit,0,Transform3D(Basis(right*w,up*delta.length(),front*depth),(a+b)*0.5))

func _side(i: int) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(iron)
	var panels:=100
	var low:=10000.0
	var high:=-10000.0
	for j in range(panels+1):
		var t: float=-EDGE+2.0*EDGE*float(j)/float(panels)
		var p:=_point(i,t)
		low=minf(low,p.y)
		high=maxf(high,p.y)
		_beam(st,p-Vector3.UP*0.25,p+Vector3.UP*(HEIGHT+0.20),0.16,0.16)
		if j==panels:
			continue
		var q:=_point(i,t+2.0*EDGE/float(panels))
		for y in [0.30,1.55,3.02]:
			_beam(st,p+Vector3.UP*float(y),q+Vector3.UP*float(y),0.075,0.075)
		for k in range(1,8):
			var b:=_point(i,lerpf(t,t+2.0*EDGE/float(panels),float(k)/8.0))
			_beam(st,b+Vector3.UP*0.17,b+Vector3.UP*HEIGHT,0.055,0.055)
		if j%9==4:
			_warning(i,t+2.0)
	var n:=MeshInstance3D.new()
	n.name="OpenIronFence_%d"%i
	n.mesh=st.commit()
	add_child(n)
	# Collision remains continuous even through the visible gaps.
	var body:=StaticBody3D.new()
	body.name="BoundaryCollision_%d"%i
	body.position=Vector3(0,(low+high+HEIGHT)*0.5,EDGE).rotated(Vector3.UP,float(i)*PI*0.5)
	body.rotation.y=float(i)*PI*0.5
	add_child(body)
	var col:=CollisionShape3D.new()
	var shape:=BoxShape3D.new()
	shape.size=Vector3(2.0*EDGE+0.2,high-low+HEIGHT+2.0,0.18)
	col.shape=shape
	body.add_child(col)

func _warning(i: int,t: float) -> void:
	var n:=Node3D.new()
	n.name="RestrictedAreaSign"
	var p:=_point(i,t)
	var inward:=Vector3(0,0,-1).rotated(Vector3.UP,float(i)*PI*0.5)
	n.position=p+Vector3.UP*2.12+inward*0.12
	n.rotation.y=float(i)*PI*0.5+PI
	add_child(n)
	var panel:=MeshInstance3D.new()
	var mesh:=BoxMesh.new()
	mesh.size=Vector3(1.45,0.84,0.07)
	panel.mesh=mesh
	panel.material_override=sign_mat
	n.add_child(panel)
	var label:=Label3D.new()
	label.text="DANGER\nห้ามเข้า / NO ENTRY"
	label.font_size=56
	label.pixel_size=0.008
	label.modulate=Color("#161616")
	label.outline_size=0
	label.position.z=0.045
	n.add_child(label)

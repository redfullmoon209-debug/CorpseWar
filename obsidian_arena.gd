extends Node3D
## Obsidian Arena — port of arena.html geometry. Built once on entering the GM test map.
var vertices = PackedVector3Array()
var normals = PackedVector3Array()
var colors = PackedColorArray()
var seed_value: int = 89212
const STONE = Color(0.37,0.38,0.39)
const TRIM = Color(0.49,0.47,0.41)
const DARK = Color(0.22,0.25,0.28)
const GOLD = Color(0.55,0.39,0.19)
const CLOTH = Color(0.28,0.055,0.042)

func rand_unit() -> float:
	seed_value = (seed_value * 1664525 + 1013904223) & 0xffffffff
	return float(seed_value)/4294967296.0

func tint(c: Color, amount: float = 0.13) -> Color:
	return c * (1.0+(rand_unit()-0.5)*amount)

func tri(a: Vector3,b: Vector3,c: Vector3,col: Color, mat: int = 0, n: Vector3 = Vector3.ZERO):
	if n == Vector3.ZERO:
		n = (b-a).cross(c-a).normalized()
	# Godot uses clockwise front faces; original WebGL uses counterclockwise.
	for p in [a,c,b]:
		vertices.append(p)
		normals.append(n)
		colors.append(Color(col.r,col.g,col.b,float(mat)/3.0))

func quad(a: Vector3,b: Vector3,c: Vector3,d: Vector3,col: Color,mat: int = 0):
	tri(a,b,c,col,mat)
	tri(a,c,d,col,mat)

func polar(r: float,a: float,y: float) -> Vector3:
	return Vector3(r*cos(a),y,r*sin(a))

func wedge(r0: float,r1: float,a0: float,a1: float,y0: float,y1: float,col: Color,mat: int):
	var a = polar(r0,a0,y0)
	var b = polar(r1,a0,y0)
	var c = polar(r1,a1,y0)
	var d = polar(r0,a1,y0)
	var aa = polar(r0,a0,y1)
	var bb = polar(r1,a0,y1)
	var cc = polar(r1,a1,y1)
	var dd = polar(r0,a1,y1)
	quad(aa,dd,cc,bb,col,mat)
	quad(a,b,bb,aa,col*0.85,mat)
	quad(b,c,cc,bb,col*0.85,mat)
	quad(c,d,dd,cc,col*0.85,mat)
	quad(d,a,aa,dd,col*0.85,mat)

func ring(r0: float,r1: float,y0: float,y1: float,count: int,col: Color,mat: int = 0,gap: float = 0.003,offset: float = 0.0):
	for i in range(count):
		var a = offset+i*TAU/count
		wedge(r0,r1,a+gap,a+TAU/count-gap,y0,y1,tint(col),mat)

func loc(cx: float,cz: float,rot: float,u: float,v: float,y: float) -> Vector3:
	return Vector3(cx+u*cos(rot)-v*sin(rot),y,cz+u*sin(rot)+v*cos(rot))

func box(x: float,y: float,z: float,w: float,h: float,d: float,col: Color,rot: float = 0.0,mat: int = 0,bevel: float = 0.055):
	var b = minf(minf(bevel,w*0.22),minf(d*0.22,h*0.22))
	var pts = []
	for layer in range(4):
		var yy = [-h/2,-h/2+b,h/2-b,h/2][layer]
		var inset = b if layer==0 or layer==3 else 0.0
		var ww = w/2-inset
		var dd = d/2-inset
		var corners = []
		for pair in [Vector2(-ww,-dd),Vector2(ww,-dd),Vector2(ww,dd),Vector2(-ww,dd)]:
			corners.append(loc(x,z,rot,pair.x,pair.y,y+yy))
		pts.append(corners)
	for i in range(3):
		for j in range(4):
			var k = (j+1)%4
			quad(pts[i][j],pts[i+1][j],pts[i+1][k],pts[i][k],col,mat)
	quad(pts[3][3],pts[3][2],pts[3][1],pts[3][0],col,mat)
	quad(pts[0][0],pts[0][1],pts[0][2],pts[0][3],col,mat)

func lbox(cx: float,cz: float,rot: float,u: float,v: float,y: float,w: float,h: float,d: float,col: Color,mat: int = 0):
	var p = loc(cx,cz,rot,u,v,y)
	box(p.x,y,p.z,w,h,d,col,rot,mat)

func cylinder(x: float,z: float,y0: float,y1: float,r0: float,r1: float,n: int,col: Color,mat: int = 0,flute: float = 0.0):
	for i in range(n):
		var a = i*TAU/n
		var b = (i+1)*TAU/n
		var fa = flute if i%2 else 0.0
		var fb = flute if (i+1)%2 else 0.0
		var offset = Vector3(x,0,z)
		var aa = offset+polar(r0+fa,a,y0)
		var bb = offset+polar(r0+fb,b,y0)
		var cc = offset+polar(r1+fb,b,y1)
		var dd = offset+polar(r1+fa,a,y1)
		quad(aa,dd,cc,bb,tint(col,0.045),mat)
		tri(Vector3(x,y1,z),cc,dd,col,mat,Vector3.UP)

func arch(cx: float,cz: float,rot: float,base: float,inner: float,outer: float,depth: float,col: Color):
	for i in range(18):
		var a = i*PI/18+0.009
		var b = (i+1)*PI/18-0.009
		var p = []
		for v in [-depth/2,depth/2]:
			p.append(loc(cx,cz,rot,inner*cos(a),v,base+inner*sin(a)))
			p.append(loc(cx,cz,rot,outer*cos(a),v,base+outer*sin(a)))
			p.append(loc(cx,cz,rot,outer*cos(b),v,base+outer*sin(b)))
			p.append(loc(cx,cz,rot,inner*cos(b),v,base+inner*sin(b)))
		var c = tint(col)
		quad(p[0],p[1],p[2],p[3],c)
		quad(p[7],p[6],p[5],p[4],c)
		quad(p[0],p[4],p[5],p[1],c)
		quad(p[3],p[2],p[6],p[7],c)
		quad(p[0],p[3],p[7],p[4],c*0.83)
		quad(p[1],p[5],p[6],p[2],c)

func banner_point(cx: float,cz: float,rot: float,u: float,v: float) -> Vector3:
	return loc(cx,cz,rot,(u-0.5)*1.65,1.06+sin(u*PI*4+v)*0.09,8.9-v*3.4+absf(u-0.5)*v*0.45)

func terrain_point(r: float,a: float) -> Vector3:
	return polar(r,a,-0.6+sin(a*9+r*0.2)*0.35)

func terrain(r0: float,r1: float,col: Color):
	for i in range(100):
		var a = i*TAU/100
		var b = (i+1)*TAU/100
		quad(terrain_point(r0,a),terrain_point(r0,b),terrain_point(r1,b),terrain_point(r1,a),tint(col,0.4))

func add_flame(p: Vector3):
	var light = OmniLight3D.new()
	light.position = p+Vector3.UP*0.5
	light.light_color = Color(1.0,0.37,0.08)
	light.light_energy = 1.45
	light.omni_range = 6.0
	add_child(light)
	var particles = CPUParticles3D.new()
	particles.position = p
	particles.amount = 48
	particles.lifetime = 0.75
	particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	particles.emission_sphere_radius = 0.22
	particles.direction = Vector3.UP
	particles.spread = 15.0
	particles.gravity = Vector3(0,0.8,0)
	particles.initial_velocity_min = 0.55
	particles.initial_velocity_max = 1.6
	particles.scale_amount_min = 0.35
	particles.scale_amount_max = 1.0
	var flame_mesh = QuadMesh.new()
	flame_mesh.size = Vector2(0.22,0.4)
	var flame_mat = StandardMaterial3D.new()
	flame_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flame_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	flame_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	flame_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color(1,0.85,0.32,0.85),Color(1,0.2,0.025,0)])
	particles.color_ramp = gradient
	flame_mat.vertex_color_use_as_albedo = true
	flame_mesh.material = flame_mat
	particles.mesh = flame_mesh
	add_child(particles)

func _ready():
	ring(0.02,4,-0.22,0.015,36,Color(0.30,0.32,0.34),1,0.001)
	for i in range(12):
		var a = i*TAU/12
		var p = polar(0.4,a,0.035)
		var q = polar(3.55,a,0.035)
		tri(p,polar(1.25,a+0.15,0.035),q,GOLD if i%3==0 else TRIM,2,Vector3.UP)
		tri(p,q,polar(1.25,a-0.15,0.035),DARK,2,Vector3.UP)
	ring(3.6,3.78,0.01,0.038,90,GOLD,2,0.001)
	ring(4.05,4.3,-0.1,0.035,80,TRIM,2,0.001)
	for j in range(6):
		var r = 4.35+j*2.15
		ring(r,r+2.12,-0.3,0,roundi(r*5.1),Color(0.35,0.36,0.36) if j%2==0 else Color(0.31,0.33,0.34),1,0.004,j*0.027)
	ring(17.3,17.6,-0.1,0.05,120,GOLD,2,0.001)
	ring(17.65,19.2,-0.25,0.03,110,STONE,1,0.004)
	ring(19.2,19.75,-0.2,0.18,100,TRIM)
	ring(19.75,20.2,-0.2,0.29,100,DARK)
	for i in range(8):
		var a = i*TAU/8
		for j in range(7):
			var p = polar(5+j*1.75,a,0.028)
			box(p.x,p.y,p.z,0.65,0.028,0.12,GOLD,a,2,0.008)
	for j in range(7):
		var r = 20.2+j*1.16
		var y = 0.35+(j+1)*0.54
		ring(r,r+1.15,-0.3,y,roundi(r*4),STONE if j%2 else DARK,0,0.0025,j*0.014)
		ring(r,r+0.17,y-0.11,y+0.025,roundi(r*4),TRIM,0,0.0025,j*0.014)
	ring(28.32,32.2,-0.3,4.15,128,STONE,1,0.002)
	ring(28.2,28.52,4.05,4.38,128,TRIM,0,0.0015)
	ring(31.7,32.2,4.15,4.65,128,DARK,0,0.002)
	var radius = 30.25
	var span = TAU*radius/28
	for i in range(28):
		var a = (i+0.5)*TAU/28
		var rot = a+PI/2
		var cx = radius*cos(a)
		var cz = radius*sin(a)
		arch(cx,cz,rot,8.0,2.32,2.96,1.38,TRIM)
		arch(cx,cz,rot,8.0,2.15,2.31,1.53,DARK)
		for side in [-1,1]:
			for j in range(7):
				lbox(cx,cz,rot,side*2.63,0,4.55+j*0.53,0.65,0.49,1.45,tint(STONE))
		lbox(cx,cz,rot,0,0,11.35,span-0.05,0.65,1.55,STONE)
		lbox(cx,cz,rot,0,0,11.78,span-0.07,0.23,1.83,TRIM)
		lbox(cx,cz,rot,0,0,12.18,span-0.08,0.5,1.35,DARK)
		for k in range(5):
			lbox(cx,cz,rot,(k-2)*1.12,0,12.66,0.65,0.48,1.35,STONE)
		var pa = i*TAU/28
		var px = radius*cos(pa)
		var pz = radius*sin(pa)
		box(px,4.4,pz,1.75,0.55,1.9,TRIM,pa)
		box(px,4.85,pz,1.42,0.35,1.55,DARK,pa)
		cylinder(px,pz,5.0,10.7,0.62,0.49,24,STONE,0,-0.075)
		cylinder(px,pz,5.0,5.26,0.77,0.68,24,TRIM)
		cylinder(px,pz,10.65,10.96,0.5,0.74,24,TRIM)
		box(px,11.05,pz,1.57,0.24,1.65,TRIM,pa)
		if i%4==0:
			lbox(cx,cz,rot,0,0.98,9.0,2.15,0.10,0.12,GOLD,2)
			for j in range(14):
				var v = j/14.0
				var w = (j+1)/14.0
				for k in range(8):
					var u = k/8.0
					var t = (k+1)/8.0
					var col = GOLD if k==0 or k==7 or j==0 else CLOTH
					quad(banner_point(cx,cz,rot,u,v),banner_point(cx,cz,rot,t,v),banner_point(cx,cz,rot,t,w),banner_point(cx,cz,rot,u,w),col,3)
	ring(32,34,-0.5,3.7,120,DARK,0,0.004)
	ring(33.7,34.25,3.55,3.9,120,TRIM,0,0.002)
	for i in range(8):
		var a = (i+0.5)*TAU/8
		var p = polar(18.45,a,0)
		box(p.x,0.17,p.z,1.15,0.34,1.15,DARK,a)
		box(p.x,0.48,p.z,0.82,0.32,0.82,TRIM,a)
		cylinder(p.x,p.z,0.64,1.85,0.24,0.18,12,GOLD,2)
		cylinder(p.x,p.z,1.83,2.15,0.26,0.62,20,DARK,2)
		cylinder(p.x,p.z,2.15,2.26,0.62,0.69,20,GOLD,2)
		add_flame(Vector3(p.x,2.24,p.z))
	terrain(34,57,Color(0.24,0.27,0.29))
	terrain(57,90,Color(0.19,0.23,0.27))
	terrain(90,180,Color(0.17,0.22,0.27))
	for i in range(42):
		var a = i*TAU/42+rand_unit()*0.07
		var r = 73+rand_unit()*52
		var x = cos(a)*r
		var z = sin(a)*r
		var w = 7+rand_unit()*15
		var h = 7+rand_unit()*27
		var layers = []
		for j in range(5):
			var t = j/4.0
			var rad = w*(1-t*0.89)
			var layer = []
			for k in range(9):
				var q = k*TAU/9
				layer.append(Vector3(x+cos(q)*rad*(0.7+rand_unit()*0.4)+t*3*sin(a),-0.8+h*t+(rand_unit()-0.5)*h*0.15,z+sin(q)*rad*(0.7+rand_unit()*0.4)))
			layers.append(layer)
		for j in range(4):
			for k in range(9):
				var n = (k+1)%9
				quad(layers[j][k],layers[j+1][k],layers[j+1][n],layers[j][n],tint(Color(0.25,0.29,0.33),0.35))
	# One batched mesh with per-vertex material IDs and stone grain.
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	var built_mesh = ArrayMesh.new()
	built_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var instance = MeshInstance3D.new()
	instance.name = "OriginalArenaGeometry"
	instance.mesh = built_mesh
	var shader = Shader.new()
	shader.code = """shader_type spatial;
render_mode cull_disabled;
varying vec3 pos;
void vertex(){ pos = VERTEX; }
float grain(vec3 p){return fract(sin(dot(floor(p),vec3(12.9898,78.233,37.719)))*43758.5453);}
void fragment(){
	float m = COLOR.a*3.0;
	float noise = grain(pos*27.0);
	float broad = grain(pos*2.1);
	vec3 col = COLOR.rgb*(0.79+0.26*broad+0.18*noise);
	ALBEDO = col;
	ROUGHNESS = m>1.5 && m<2.5 ? 0.43 : 0.9;
	METALLIC = m>1.5 && m<2.5 ? 0.52 : 0.0;
}"""
	var mat = ShaderMaterial.new()
	mat.shader = shader
	instance.material_override = mat
	add_child(instance)
	vertices.clear()
	normals.clear()
	colors.clear()

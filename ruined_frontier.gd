extends "res://obsidian_arena.gd"
## Ruined Frontier: isolated 450 m exploration map, with a non-playable distant skyline.
## All geometry is batched; no external assets or server dependencies.
var blockers: Array[Vector3] = []
var crystal_vertices = PackedVector3Array()
var crystal_colors = PackedColorArray()
var stone_shader: ShaderMaterial
const ROAD = Color(0.32,0.32,0.31)
const PALE = Color(0.52,0.51,0.44)
const OBSIDIAN = Color(0.16,0.19,0.24)
const SKYLINE = Color(0.23,0.26,0.32)

func block_at(x: float,z: float,r: float):
	blockers.append(Vector3(x,z,r))

func walk_position(p: Vector3,previous: Vector3) -> Vector3:
	var q = Vector2(clampf(p.x,-224.0,224.0),clampf(p.z,-224.0,224.0))
	for b in blockers:
		var center = Vector2(b.x,b.y)
		var d = q-center
		if d.length_squared() < b.z*b.z:
			var old = Vector2(previous.x,previous.z)-center
			q = center+(d.normalized() if d.length()>0.01 else (old.normalized() if old.length()>0.01 else Vector2.RIGHT))*b.z
	return Vector3(clampf(q.x,-224.0,224.0),p.y,clampf(q.y,-224.0,224.0))

func make_environment() -> Environment:
	var env = Environment.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#202c4d")
	sky_mat.sky_horizon_color = Color("#a79a9c")
	sky_mat.ground_bottom_color = Color("#272c38")
	sky_mat.ground_horizon_color = Color("#8e8991")
	sky_mat.sun_angle_max = 18.0
	var sky = Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("#b9c9ef")
	env.ambient_light_energy = 0.65
	env.fog_enabled = true
	env.fog_light_color = Color("#9698ae")
	env.fog_density = 0.00115
	return env

func flush_stone(title: String):
	if vertices.is_empty():
		return
	if stone_shader == null:
		var sh = Shader.new()
		sh.code = """shader_type spatial;
render_mode cull_disabled;
varying vec3 world_p;
void vertex(){ world_p = (MODEL_MATRIX * vec4(VERTEX,1.0)).xyz; }
float hash(vec3 p){return fract(sin(dot(p,vec3(12.9898,78.233,37.719)))*43758.5453);}
float noise3(vec3 p){
	vec3 i=floor(p); vec3 f=fract(p); f=f*f*(3.0-2.0*f);
	return mix(mix(mix(hash(i),hash(i+vec3(1,0,0)),f.x),mix(hash(i+vec3(0,1,0)),hash(i+vec3(1,1,0)),f.x),f.y),
	mix(mix(hash(i+vec3(0,0,1)),hash(i+vec3(1,0,1)),f.x),mix(hash(i+vec3(0,1,1)),hash(i+vec3(1,1,1)),f.x),f.y),f.z);
}
void fragment(){
	float m = COLOR.a*3.0;
	float broad = noise3(world_p*0.41);
	float fine = noise3(world_p*8.5);
	float grain = hash(floor(world_p*41.0));
	float pat = 0.76+0.28*broad+0.13*fine+0.10*grain;
	ALBEDO = COLOR.rgb*pat;
	ROUGHNESS = (m>1.5 && m<2.5)?0.46:0.91;
	METALLIC = (m>1.5 && m<2.5)?0.44:0.0;
}"""
		stone_shader = ShaderMaterial.new()
		stone_shader.shader = sh
	var arr = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vertices
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_COLOR] = colors
	var m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var mi = MeshInstance3D.new()
	mi.name = title
	mi.mesh = m
	mi.material_override = stone_shader
	add_child(mi)
	vertices = PackedVector3Array()
	normals = PackedVector3Array()
	colors = PackedColorArray()

func ground_quad(x: float,z: float,w: float,d: float,y: float,col: Color):
	quad(Vector3(x-w/2,y,z-d/2),Vector3(x-w/2,y,z+d/2),Vector3(x+w/2,y,z+d/2),Vector3(x+w/2,y,z-d/2),col,1)

func road_segment(a: Vector2,b: Vector2,width: float):
	var direction = b-a
	var length = direction.length()
	var n = Vector2(-direction.y,direction.x).normalized()
	var steps = maxi(1,ceili(length/2.5))
	for i in range(steps):
		var c = a.lerp(b,float(i)/steps)
		var d = a.lerp(b,float(i+1)/steps)
		var across = 4
		for j in range(across):
			var lo = -width/2+width*j/across+0.025
			var hi = -width/2+width*(j+1)/across-0.025
			var p0 = c+n*lo
			var p1 = c+n*hi
			var p2 = d+n*hi
			var p3 = d+n*lo
			var col = tint(ROAD,0.32)
			quad(Vector3(p0.x,0.018,p0.y),Vector3(p1.x,0.018,p1.y),Vector3(p2.x,0.018,p2.y),Vector3(p3.x,0.018,p3.y),col,1)

func column(x: float,z: float,h: float,r: float,broken: bool = false):
	box(x,0.17,z,r*3.1,0.34,r*3.1,TRIM)
	box(x,0.47,z,r*2.55,0.28,r*2.55,DARK)
	cylinder(x,z,0.6,h,r,r*0.8,16,STONE,0,-r*0.10)
	if not broken:
		cylinder(x,z,h,h+0.24,r*0.85,r*1.28,16,TRIM)
		box(x,h+0.38,z,r*2.75,0.27,r*2.75,TRIM)
	else:
		for k in range(6):
			var a = k*TAU/6
			tri(Vector3(x,h+0.3*rand_unit(),z),Vector3(x+cos(a)*r,h,z+sin(a)*r),Vector3(x+cos(a+TAU/6)*r,h,z+sin(a+TAU/6)*r),DARK)
	block_at(x,z,r*1.55+0.45)

func gate(x: float,z: float,rot: float,scale_factor: float,ruined: bool = false):
	var h = 5.8*scale_factor
	for side in [-1,1]:
		var p = loc(x,z,rot,side*4.1*scale_factor,0,0)
		var hh = h*(0.56 if ruined and side==1 else 1.0)
		column(p.x,p.z,hh,0.82*scale_factor,ruined and side==1)
		var q = loc(x,z,rot,side*5.3*scale_factor,0,0)
		box(q.x,hh*0.36,q.z,1.1*scale_factor,hh*0.72,2.5*scale_factor,DARK,rot)
		block_at(q.x,q.z,1.3*scale_factor+0.4)
	if not ruined:
		arch(x,z,rot,h,3.25*scale_factor,4.9*scale_factor,1.6*scale_factor,TRIM)
		arch(x,z,rot,h,3.05*scale_factor,3.25*scale_factor,1.8*scale_factor,GOLD)
		lbox(x,z,rot,0,0,h+5.15*scale_factor,10.4*scale_factor,0.6*scale_factor,2.1*scale_factor,DARK)
		for j in range(7):
			lbox(x,z,rot,(j-3)*1.45*scale_factor,0,h+5.75*scale_factor,0.75*scale_factor,0.8*scale_factor,1.5*scale_factor,STONE)

func broken_wall(x: float,z: float,rot: float,count: int,height: int):
	for i in range(count):
		var u = (i-(count-1)/2.0)*1.95
		var hh = maxi(1,height-int(rand_unit()*3.2))
		for j in range(hh):
			var p = loc(x,z,rot,u+(j%2)*0.12,0,0)
			box(p.x,0.45+j*0.91,p.z,1.90,0.87,1.45,tint(OBSIDIAN,0.4),rot,0,0.055)
		var q = loc(x,z,rot,u,0,0)
		block_at(q.x,q.z,1.24)
		if i%3==0:
			var r = loc(x,z,rot,u,2.0,0)
			box(r.x,0.28,r.z,0.7+rand_unit()*0.7,0.5,0.85,tint(STONE),rot+rand_unit())

func tower(x: float,z: float,w: float,h: float,col: Color,spire: bool = true,detail: bool = false):
	box(x,h*0.48,z,w,h*0.96,w*0.83,col)
	box(x,h*0.12,z,w*1.13,h*0.09,w*0.98,col*1.09)
	box(x,h*0.94,z,w*1.11,h*0.045,w*0.96,col*1.12)
	for k in [-1,1]:
		for j in [-1,1]:
			var xx = x+k*w*0.43
			var zz = z+j*w*0.36
			box(xx,h*0.48,zz,w*0.17,h*0.96,w*0.17,col*0.83)
			if spire:
				cylinder(xx,zz,h*0.96,h*1.18,w*0.10,0.015,6,col*0.85)
	if spire:
		cylinder(x,z,h*0.94,h*1.47,w*0.52,0.035,8,col*0.84)
	else:
		for k in range(5):
			box(x+(k-2)*w*0.2,h*0.99,z+w*0.43,w*0.12,w*0.14,w*0.10,col*1.13)
	if detail:
		for i in range(3):
			var y = h*(0.22+i*0.22)
			box(x,y,z+w*0.419,w*0.17,h*0.13,0.06,Color("#11131d"))
			box(x,y,z-w*0.419,w*0.17,h*0.13,0.06,Color("#11131d"))
			arch(x,z+w*0.43,0,y+h*0.065,w*0.085,w*0.115,0.18,col*1.2)

func crystal_tri(a: Vector3,b: Vector3,c: Vector3,col: Color):
	for p in [a,c,b]:
		crystal_vertices.append(p)
		crystal_colors.append(col)

func crystal(x: float,z: float,y: float,r: float,h: float,col: Color):
	var center = Vector3(x,y,z)
	for i in range(6):
		var a = center+polar(r,i*TAU/6,h*0.30)
		var b = center+polar(r,(i+1)*TAU/6,h*0.30)
		var cc = center+polar(r*0.68,(i+1)*TAU/6,h*0.74)
		var d = center+polar(r*0.68,i*TAU/6,h*0.74)
		var c0 = col*(0.64+i*0.085)
		crystal_tri(center,a,b,c0)
		crystal_tri(a,b,cc,c0)
		crystal_tri(a,cc,d,c0)
		crystal_tri(d,cc,center+Vector3.UP*h,c0*1.2)

func flush_crystals():
	var arr = []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = crystal_vertices
	arr[Mesh.ARRAY_COLOR] = crystal_colors
	var m = ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arr)
	var n = MeshInstance3D.new()
	n.name = "SanctuaryAndCorruptionCrystals"
	n.mesh = m
	var mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	n.material_override = mat
	add_child(n)

func brazier(x: float,z: float,fire: bool = false):
	box(x,0.19,z,1.35,0.38,1.35,DARK)
	cylinder(x,z,0.38,1.85,0.36,0.24,10,TRIM)
	cylinder(x,z,1.75,2.12,0.34,0.75,12,DARK)
	cylinder(x,z,2.12,2.24,0.75,0.8,12,GOLD,2)
	crystal(x,z,2.18,0.32,0.58,Color("#ff842c"))
	block_at(x,z,0.85)
	if fire:
		add_flame(Vector3(x,2.2,z))

func sanctuary():
	# Clear square 30 x 30; all four main exits stay open.
	for z in range(-6,6):
		for x in range(-6,6):
			ground_quad((x+0.5)*2.5,(z+0.5)*2.5,2.47,2.47,0.035,tint(PALE,0.22))
	for i in range(4):
		var r = 2.1+i*2.2
		ring(r,r+0.20,0.035,0.055,72,GOLD,2,0.001)
	for i in range(8):
		var a = i*TAU/8.0
		tri(polar(1.4,a,0.06),polar(3.0,a+0.23,0.06),polar(8.2,a,0.06),GOLD,2,Vector3.UP)
		tri(polar(1.4,a,0.06),polar(8.2,a,0.06),polar(3.0,a-0.23,0.06),TRIM,2,Vector3.UP)
	# Obelisk stands to the north of spawn rather than on player start.
	var cx = 0.0
	var cz = -5.0
	cylinder(cx,cz,0.04,0.30,2.2,2.1,12,TRIM)
	cylinder(cx,cz,0.3,0.6,1.8,1.5,12,DARK)
	cylinder(cx,cz,0.6,1.5,1.15,0.78,8,GOLD,2)
	crystal(cx,cz,1.35,0.94,6.2,Color("#76caff"))
	block_at(cx,cz,2.3)
	for sx in [-1,1]:
		for sz in [-1,1]:
			var x = sx*12.0
			var z = sz*12.0
			column(x,z,5.5,0.58)
			crystal(x,z,5.9,0.38,1.7,Color("#8be0ff"))
			brazier(sx*9.4,sz*9.4,true)
			for j in range(3):
				broken_wall(sx*(10.0+j*1.65),sz*14.5,0,1,3)
				broken_wall(sx*14.5,sz*(10.0+j*1.65),PI/2,1,3)
	for i in range(4):
		var a = i*PI/2.0
		var p = polar(15.0,a,0)
		gate(p.x,p.z,a+PI/2,0.62)
	flush_stone("Sanctuary")

func landmark(x: float,z: float,rot: float,kind: int):
	# Open central fight yard; ruins and props flank the road and leave approaches clear.
	for i in range(4):
		var r = 5.2+i*3.2
		ring_local(x,z,r,r+0.23,0.024,GOLD if kind>=6 else TRIM)
	for i in range(10):
		var a = i*TAU/10.0+rot
		var p = Vector2(x,z)+Vector2(cos(a),sin(a))*17.5
		if i==0 or i==5:
			continue
		if kind%3==0:
			column(p.x,p.y,2.7+rand_unit()*4.6,0.62,i%2==0)
		elif kind%3==1:
			broken_wall(p.x,p.y,a+PI/2,3,3+kind/3)
		else:
			column(p.x,p.y,4.3+rand_unit()*6,0.75,true)
			var q = p+Vector2(cos(a),sin(a))*3
			broken_wall(q.x,q.y,a+PI/2,2,5)
		if kind>=5 and i%2==0:
			var v = p+Vector2(cos(a),sin(a))*1.8
			crystal(v.x,v.y,0,0.48,1.8+rand_unit()*2.3,Color("#a348ed") if kind<8 else Color("#f45168"))
			block_at(v.x,v.y,0.65)
	var p0 = Vector2(x,z)+Vector2(cos(rot+PI/2),sin(rot+PI/2))*22.0
	gate(p0.x,p0.y,rot,0.9+float(kind)*0.035,kind%4==0)
	if kind%2==0:
		brazier(x-11,z+10)
		brazier(x+11,z-10)
	if kind>=3:
		var p = Vector2(x,z)+Vector2(cos(rot-PI/2),sin(rot-PI/2))*28
		tower(p.x,p.y,5+kind*0.2,8+kind*0.8,OBSIDIAN,kind%2==0,true)
		block_at(p.x,p.y,4.7)
	flush_stone("LevelRegion_%02d"%kind)

func ring_local(x: float,z: float,r0: float,r1: float,y: float,col: Color):
	for i in range(72):
		var a = i*TAU/72+0.004
		var b = (i+1)*TAU/72-0.004
		var p = Vector3(x,0,z)
		quad(p+polar(r0,a,y),p+polar(r0,b,y),p+polar(r1,b,y),p+polar(r1,a,y),tint(col),2)

func boss_court():
	var x = 0.0
	var z = -190.0
	for i in range(5):
		var r = 4.0+i*4.0
		ring_local(x,z,r,r+0.36,0.045,Color("#825452"))
	for i in range(16):
		var a = i*TAU/16
		var c = Vector2(x,z)+Vector2(cos(a),sin(a))*25.0
		if i in [3,4,5,11,12,13]:
			continue
		column(c.x,c.y,10.5+rand_unit()*3.0,1.1,i%3==0)
		if i%2==0:
			crystal(c.x,c.y,0,0.8,4.8,Color("#f04d68"))
	gate(0,-216,0,1.4)
	tower(-32,-210,9,23,OBSIDIAN,true,true)
	tower(32,-210,9,23,OBSIDIAN,true,true)
	block_at(-32,-210,6.8)
	block_at(32,-210,6.8)
	flush_stone("WorldBossCourt")

func ridge(radius: float,width: float,height: float,base_color: Color,phase: float):
	var count = 104
	var layers = []
	for j in range(5):
		var row = []
		for i in range(count):
			var a = i*TAU/count
			var wave = 0.48+0.29*sin(a*9+phase)+0.15*sin(a*17-phase)+0.08*sin(a*41)
			var y = -16.0+height*(maxf(0.14,wave))*(1.0-absf(j-2.0)/2.15)
			var r = radius+(j-2)*width/4.0+sin(a*13+phase)*width*0.12
			row.append(polar(r,a,y))
		layers.append(row)
	for j in range(4):
		for i in range(count):
			var k = (i+1)%count
			var c = tint(base_color,0.42)
			if j==1 or j==2:
				c = c.lerp(Color("#939bb1"),0.24 if layers[2][i].y>height*0.66 else 0.04)
			quad(layers[j][i],layers[j][k],layers[j+1][k],layers[j+1][i],c)

func far_world():
	# Extended non-playable land and a layered ruined skyline visible from inside the boundary.
	for i in range(4):
		var r = 230.0+i*130.0
		for j in range(100):
			var a = j*TAU/100
			var b = (j+1)*TAU/100
			var y0 = -0.5-i*3.0
			var y1 = -3.5-i*3.0
			quad(polar(r,a,y0),polar(r,b,y0),polar(r+130,b,y1),polar(r+130,a,y1),tint(SKYLINE,0.24))
	# Dead city, two concentric layers with alleys and ruined towers.
	for band in range(2):
		for i in range(65):
			var a = i*TAU/65+band*0.046
			var r = 285+band*110+rand_unit()*60
			var x = r*cos(a)
			var z = r*sin(a)
			var w = 7+rand_unit()*16
			var h = 10+rand_unit()*37+band*8
			tower(x,z,w,h,SKYLINE.lerp(OBSIDIAN,0.55-band*0.2),i%3!=0,false)
			if i%5==0:
				tower(x+cos(a+PI/2)*14,z+sin(a+PI/2)*14,w*0.68,h*0.65,SKYLINE,false)
		flush_stone("DeadCity_%d"%band)
	# Monumental forbidden citadel beyond the north boundary.
	var center_z = -515.0
	for i in range(-4,5):
		var xx = i*32.0
		var h = 62.0+maxf(0.0,4.0-absf(i))*15.0
		tower(xx,center_z+absf(i)*14.0,29.0,h,OBSIDIAN,true,true)
		if i<4:
			box(xx+16,21,center_z+absf(i)*9,33,42,22,OBSIDIAN)
	for i in range(-2,3):
		tower(i*36,-552,31,100-absf(i)*12,Color("#202536"),true,true)
	tower(0,-576,48,160,Color("#181d2d"),true,true)
	# Violet beacon and red corruption channels on the distant central façade.
	crystal(0,-548,102,6,75,Color("#b94bef"))
	for i in [-1,1]:
		crystal(i*65,-486,24,4,38,Color("#da455f"))
	flush_stone("ForbiddenCitadel")
	ridge(660,230,210,Color("#46516a"),0.8)
	ridge(880,300,290,Color("#69748d"),2.2)
	ridge(1140,360,360,Color("#78859e"),3.8)
	flush_stone("MountainHorizons")

func _ready():
	seed_value = 220126
	# Ground remains flat for the original Corpse War controller.
	for j in range(36):
		for i in range(36):
			var x = -225.0+(i+0.5)*12.5
			var z = -225.0+(j+0.5)*12.5
			var r = Vector2(x,z).length()
			var col = Color("#474b42").lerp(Color("#343842"),clampf(r/255.0,0,1))
			ground_quad(x,z,12.5,12.5,-0.018,tint(col,0.32))
	# Roads branch from the sanctuary, with a loop linking the ten leveling courts.
	var centers: Array[Vector2] = []
	for i in range(10):
		var a = i*TAU/10+PI/10
		var r = 72.0 if i in [0,1,8,9] else (118.0 if i in [2,3,6,7] else 154.0)
		var c = Vector2(cos(a),sin(a))*r
		centers.append(c)
		var entry = Vector2(cos(a),sin(a))*18.0
		var bend = c*0.58+Vector2(-sin(a),cos(a))*9.0
		road_segment(entry,bend,5.5)
		road_segment(bend,c,5.5)
		var outer = c.normalized()*minf(210.0, c.length()+50.0)
		road_segment(c,outer,4.2)
	for i in range(10):
		road_segment(centers[i],centers[(i+1)%10],4.2)
	road_segment(Vector2(0,-15),Vector2(0,-190),7.0)
	flush_stone("TerrainAndRoadNetwork")
	sanctuary()
	for i in range(10):
		var p = centers[i]
		var tier = i if i<5 else 9-i
		landmark(p.x,p.y,atan2(p.y,p.x),tier*2+i%2)
	boss_court()
	# Low perimeter relics and boundary cairns; the distant skyline is not playable.
	for i in range(36):
		var a = i*TAU/36
		var p = Vector2(cos(a),sin(a))*211.0
		if absf(p.x)<12 or absf(p.y)<12:
			continue
		if i%3==0:
			gate(p.x,p.y,a+PI/2,0.72,true)
		else:
			broken_wall(p.x,p.y,a+PI/2,3,4)
	flush_stone("OuterRuins")
	far_world()
	flush_crystals()

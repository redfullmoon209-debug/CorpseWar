extends "res://obsidian_arena.gd"
## Quarantine Zero. Fictional modern Asian metropolis, 450 m playable area.
var stone_shader: ShaderMaterial
var blockers: Array[Rect2] = []
const ROAD = Color("#2c3034")
const CONCRETE = Color("#686b68")
const FRAME = Color("#3b4245")
const WINDOW = Color("#14222b")
const PALE = Color("#b0afa0")
const YELLOW = Color("#b0a04e")
const RED = Color("#dd372d")
const GRID = 5.0

func raw_height(x: float,z: float) -> float:
	var hill = 15.0*exp(-((x+150.0)*(x+150.0)+(z+125.0)*(z+125.0))/10000.0)
	var ridge_h = 8.5*exp(-((x-155.0)*(x-155.0)+(z-110.0)*(z-110.0))/14000.0)
	var valley = -4.2*exp(-((x-115.0)*(x-115.0)+(z+95.0)*(z+95.0))/6500.0)
	return smoothstep(24.0,65.0,Vector2(x,z).length())*(hill+ridge_h+valley+1.2*sin(x*0.024)*cos(z*0.022))

func height_at(x: float,z: float) -> float:
	var x0 = floor(x/GRID)*GRID
	var z0 = floor(z/GRID)*GRID
	var u = (x-x0)/GRID
	var v = (z-z0)/GRID
	var a = raw_height(x0,z0)
	var b = raw_height(x0+GRID,z0)
	var c = raw_height(x0,z0+GRID)
	var d = raw_height(x0+GRID,z0+GRID)
	return a+(b-a)*u+(c-a)*v if u+v<=1.0 else d+(c-d)*(1.0-u)+(b-d)*(1.0-v)

func mark(x: float,z: float,w: float,d: float):
	blockers.append(Rect2(x-w/2-0.38,z-d/2-0.38,w+0.76,d+0.76))

func walk_position(p: Vector3,previous: Vector3,jump: float=0.0) -> Vector3:
	var q = Vector2(clampf(p.x,-224.0,224.0),clampf(p.z,-224.0,224.0))
	var old = Vector2(previous.x,previous.z)
	for b in blockers:
		if not b.has_point(q):
			continue
		if not b.has_point(Vector2(old.x,q.y)):
			q.x = old.x
		elif not b.has_point(Vector2(q.x,old.y)):
			q.y = old.y
		else:
			var ds = [absf(q.x-b.position.x),absf(b.end.x-q.x),absf(q.y-b.position.y),absf(b.end.y-q.y)]
			match ds.find(ds.min()):
				0: q.x = b.position.x-0.03
				1: q.x = b.end.x+0.03
				2: q.y = b.position.y-0.03
				3: q.y = b.end.y+0.03
	q.x = clampf(q.x,-224.0,224.0)
	q.y = clampf(q.y,-224.0,224.0)
	return Vector3(q.x,height_at(q.x,q.y)+maxf(0.0,jump),q.y)

func ground_ray(origin: Vector3,direction: Vector3) -> Variant:
	var prior = origin
	for i in range(1,181):
		var p = origin+direction*(i*2.5)
		if absf(p.x)>225.0 or absf(p.z)>225.0:
			return null
		if p.y<=height_at(p.x,p.z):
			var lo = prior
			var hi = p
			for j in range(9):
				var mid = lo.lerp(hi,0.5)
				if mid.y>height_at(mid.x,mid.z):
					lo = mid
				else:
					hi = mid
			hi.y = height_at(hi.x,hi.z)
			return hi
		prior = p
	return null

func camera_end(origin: Vector3,target: Vector3) -> Vector3:
	var previous = origin
	for i in range(1,25):
		var p = origin.lerp(target,i/24.0)
		if p.y<height_at(p.x,p.z)+0.35:
			return previous
		for b in blockers:
			if b.has_point(Vector2(p.x,p.z)):
				return previous
		previous = p
	return target

func make_environment() -> Environment:
	var e = Environment.new()
	var sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color("#17212e")
	sky_mat.sky_horizon_color = Color("#938780")
	sky_mat.ground_bottom_color = Color("#21282b")
	sky_mat.ground_horizon_color = Color("#636b70")
	sky_mat.sun_angle_max = 7.0
	var sky = Sky.new()
	sky.sky_material = sky_mat
	e.sky = sky
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#a3b6c7")
	e.ambient_light_energy = 0.62
	e.fog_enabled = true
	e.fog_light_color = Color("#7c858b")
	e.fog_density = 0.00145
	return e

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
	EMISSION = m>2.5 ? COLOR.rgb*1.6 : vec3(0.0);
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

func surface(x: float,z: float,offset: float=0.0) -> Vector3:
	return Vector3(x,height_at(x,z)+offset,z)

func shift(start: int,dy: float):
	for i in range(start,vertices.size()):
		vertices[i] = vertices[i]+Vector3.UP*dy

func patch(x: float,z: float,w: float,d: float,offset: float,col: Color):
	var nx = maxi(1,ceili(w/2.5))
	var nz = maxi(1,ceili(d/2.5))
	for j in range(nz):
		for i in range(nx):
			var x0 = x-w/2+w*i/nx
			var x1 = x-w/2+w*(i+1)/nx
			var z0 = z-d/2+d*j/nz
			var z1 = z-d/2+d*(j+1)/nz
			quad(surface(x0,z0,offset),surface(x0,z1,offset),surface(x1,z1,offset),surface(x1,z0,offset),col,1)

func strip(a: Vector2,b: Vector2,w: float,y: float,col: Color):
	var n = Vector2(-(b-a).y,(b-a).x).normalized()*w*0.5
	var count = maxi(1,ceili(a.distance_to(b)/2.5))
	for i in range(count):
		var c = a.lerp(b,float(i)/count)
		var d = a.lerp(b,float(i+1)/count)
		var p = c-n
		var q = c+n
		var t = d+n
		var u = d-n
		quad(surface(p.x,p.y,y),surface(q.x,q.y,y),surface(t.x,t.y,y),surface(u.x,u.y,y),col,1)

func street(a: Vector2,b: Vector2,w: float):
	strip(a,b,w+3.2,0.018,CONCRETE)
	strip(a,b,w,0.038,ROAD)
	var n = Vector2(-(b-a).y,(b-a).x).normalized()
	for side in [-1,1]:
		strip(a+n*side*(w/2-0.35),b+n*side*(w/2-0.35),0.10,0.062,PALE*0.7)
	var count = maxi(1,int(a.distance_to(b)/8.0))
	for i in range(count):
		strip(a.lerp(b,(i+0.12)/count),a.lerp(b,(i+0.55)/count),0.11,0.063,YELLOW)
		if i%3==0:
			var c = a.lerp(b,(i+0.73)/count)
			strip(c-n*w*0.4,c+n*w*0.31,0.07,0.066,Color("#14191d"))

func plaque(msg: String,x: float,y: float,z: float,col: Color,size_m: float=0.65):
	var l = Label3D.new()
	l.text = msg
	l.font_size = 48
	l.pixel_size = size_m/48.0
	l.modulate = col
	l.outline_size = 3
	l.outline_modulate = Color("#101518")
	l.position = Vector3(x,height_at(x,z)+y,z)
	add_child(l)

func lamp(x: float,z: float,rot: float,live: bool):
	var start = vertices.size()
	cylinder(x,z,0,6.0,0.11,0.07,8,FRAME,2)
	var p = loc(x,z,rot,1.1,0,5.8)
	box((x+p.x)*0.5,5.8,(z+p.z)*0.5,2.2,0.11,0.11,FRAME,rot,2)
	box(p.x,5.7,p.z,0.53,0.12,0.31,Color("#cdd9b8") if live else WINDOW,rot,3 if live else 2)
	shift(start,height_at(x,z))
	mark(x,z,0.3,0.3)
	if live:
		var light = OmniLight3D.new()
		light.position = p+Vector3.UP*(height_at(x,z)-0.3)
		light.light_color = Color("#c5d7b6")
		light.light_energy = 1.1
		light.omni_range = 11.0
		add_child(light)

func barrier(x: float,z: float,rot: float):
	var start = vertices.size()
	lbox(x,z,rot,0,0,0.16,2.8,0.32,0.9,CONCRETE)
	lbox(x,z,rot,0,0,0.58,2.8,0.53,0.52,CONCRETE)
	for j in range(5):
		lbox(x,z,rot,(j-2)*0.52,0.27,0.59,0.24,0.31,0.015,YELLOW if j%2==0 else FRAME,1)
	shift(start,height_at(x,z))
	mark(x,z,2.8 if absf(cos(rot))>0.7 else 0.9,0.9 if absf(cos(rot))>0.7 else 2.8)

func building(x: float,z: float,w: float,d: float,floors: int,style: int,near: bool):
	var start = vertices.size()
	var h = floors*3.25
	var col = [Color("#6c6b62"),Color("#53616a"),Color("#77756b"),Color("#4c555b")][style%4]
	box(x,h*0.5-1.5,z,w,h+3.0,d,col,0,0,0.12)
	box(x,h+0.15,z,w+0.35,0.45,d+0.35,FRAME)
	for s in [-1,1]:
		box(x+s*(w/2-0.12),h+0.62,z,0.24,0.58,d,CONCRETE)
		box(x,h+0.62,z+s*(d/2-0.12),w,0.58,0.24,CONCRETE)
	box(x-w*0.22,h+1.3,z+d*0.16,w*0.26,2.0,d*0.27,FRAME)
	if style%3==0:
		cylinder(x+w*0.24,z-d*0.22,h,h+5.0,0.10,0.05,8,FRAME,2)
		box(x+w*0.24,h+4.3,z-d*0.22,2.7,0.08,0.08,FRAME,0,2)
	for row in range(0,floors,1 if near else 3):
		var y = 1.85+row*3.25
		for face in range(4):
			var a = face*PI/2.0
			var fw = w if face%2==0 else d
			var dep = d if face%2==0 else w
			var count = maxi(2,int(fw/3.3))
			for k in range(count):
				var u = ((k+0.5)/count-0.5)*fw
				var panel = fw/count*0.7
				var lit = near and rand_unit()<0.025
				var pane = Color("#90554a") if lit else WINDOW.lerp(Color("#070b10"),rand_unit()*0.65)
				var plane = dep*0.5+0.028
				quad(loc(x,z,a,u-panel/2,plane,y-0.90),loc(x,z,a,u+panel/2,plane,y-0.90),loc(x,z,a,u+panel/2,plane,y+0.90),loc(x,z,a,u-panel/2,plane,y+0.90),pane,3 if lit else 2)
				if near:
					lbox(x,z,a,u,dep*0.5+0.09,y-0.97,panel+0.15,0.12,0.28,FRAME)
					lbox(x,z,a,u,dep*0.5+0.075,y,0.055,1.8,0.07,FRAME,2)
					if row>0 and style%2==0 and k%2==0:
						lbox(x,z,a,u+panel*0.45,dep*0.5+0.25,y-0.52,0.72,0.48,0.43,PALE)
			if near:
				lbox(x,z,a,0,dep*0.5+0.07,y-1.45,fw,0.14,0.23,CONCRETE)
				if row>0 and style%3==0:
					lbox(x,z,a,0,dep*0.5+0.58,y-1.1,fw-0.45,0.18,1.16,CONCRETE)
					lbox(x,z,a,0,dep*0.5+1.07,y-0.56,fw-0.5,0.07,0.07,FRAME,2)
	if near:
		var front = z+d/2+0.24
		for k in range(maxi(2,int(w/4.0))):
			var n = maxi(2,int(w/4.0))
			var xx = x+((k+0.5)/n-0.5)*w
			box(xx,1.22,front,w/n*0.78,2.44,0.10,FRAME)
			for j in range(8):
				box(xx,0.25+j*0.27,front+0.06,w/n*0.76,0.045,0.055,CONCRETE)
		box(x,3.12,front+0.47,w+0.1,0.18,1.55,Color("#63504b"))
		box(x,3.65,front+0.06,w*0.78,0.82,0.13,Color("#323c43"))
	shift(start,height_at(x,z))
	if near:
		mark(x,z,w+0.4,d+0.4)
		var words = ["NOVA MART","KAI PHARMACY","HARBOR CLINIC","LOTUS TRANSIT","MIRA MARKET","EAST DISTRICT"]
		plaque(words[style%words.size()],x,3.66,z+d/2+0.42,PALE,0.5)

func wreck(x: float,z: float,rot: float,kind: int):
	var start = vertices.size()
	var col = [Color("#57636d"),Color("#79534d"),Color("#999488"),Color("#45584f")][kind%4]
	var w = 1.9 if kind%3 else 2.45
	var length = 4.5 if kind%3 else 6.6
	lbox(x,z,rot,0,0,0.58,w,0.61,length,col,2)
	lbox(x,z,rot,0,-length*0.31,0.91,w*0.94,0.17,length*0.3,col,2)
	lbox(x,z,rot,0,length*0.35,0.88,w*0.95,0.17,length*0.24,col,2)
	lbox(x,z,rot,0,0,1.23,w*0.84,0.65,length*0.43,WINDOW,2)
	lbox(x,z,rot,0,0,1.59,w*0.81,0.13,length*0.38,col,2)
	for side in [-1,1]:
		for t in [-1,1]:
			var p = loc(x,z,rot,side*w*0.46,t*length*0.32,0.42)
			for k in range(12):
				var a = k*TAU/12
				var b = (k+1)*TAU/12
				var aa = loc(p.x,p.z,rot,-0.17,cos(a)*0.42,0.42+sin(a)*0.42)
				var bb = loc(p.x,p.z,rot,-0.17,cos(b)*0.42,0.42+sin(b)*0.42)
				var cc = loc(p.x,p.z,rot,0.17,cos(b)*0.42,0.42+sin(b)*0.42)
				var dd = loc(p.x,p.z,rot,0.17,cos(a)*0.42,0.42+sin(a)*0.42)
				quad(aa,bb,cc,dd,Color("#141719"))
				tri(loc(p.x,p.z,rot,-0.17,0,0.42),bb,aa,FRAME,2)
				tri(loc(p.x,p.z,rot,0.17,0,0.42),dd,cc,FRAME,2)
		lbox(x,z,rot,side*w*0.32,-length*0.5,0.66,0.42,0.19,0.055,PALE,2)
		lbox(x,z,rot,side*w*0.32,length*0.5,0.66,0.36,0.16,0.055,Color("#642723"),2)
	shift(start,height_at(x,z))
	mark(x,z,absf(cos(rot))*w+absf(sin(rot))*length,absf(sin(rot))*w+absf(cos(rot))*length)

func cable(a: Vector3,b: Vector3):
	for j in range(8):
		var t0 = j/8.0
		var t1 = (j+1)/8.0
		var p = a.lerp(b,t0)-Vector3.UP*sin(t0*PI)*1.1
		var q = a.lerp(b,t1)-Vector3.UP*sin(t1*PI)*1.1
		var n = (q-p).cross(Vector3.UP).normalized()*0.025
		quad(p-n,p+n,q+n,q-n,FRAME,2)
		quad(p-Vector3.UP*0.025,p+Vector3.UP*0.025,q+Vector3.UP*0.025,q-Vector3.UP*0.025,FRAME,2)

func camp():
	patch(0,0,30,30,0.075,Color("#73766e"))
	for side in [-1,1]:
		for j in [-4,-3,-2,2,3,4]:
			barrier(j*3.0,side*14.2,0)
			barrier(side*14.2,j*3.0,PI/2)
	for sx in [-1,1]:
		for sz in [-1,1]:
			lamp(sx*10.8,sz*10.8,0,true)
			var start = vertices.size()
			box(sx*9,1.32,sz*9,4.1,2.64,2.8,Color("#536051"))
			for j in range(8):
				box(sx*9-1.8+j*0.51,1.32,sz*9+1.43,0.065,2.5,0.09,FRAME)
			shift(start,height_at(sx*9,sz*9))
			mark(sx*9,sz*9,4.1,2.8)
	plaque("SURVIVOR CHECKPOINT  /  00",0,3.1,-12.8,Color("#c1dbcb"),0.72)
	flush_stone("SurvivorCheckpoint")

func boss_zone():
	patch(0,-190,45,46,0.075,CONCRETE)
	for side in [-1,1]:
		building(side*35,-192,15,32,5,2,true)
		for k in range(5):
			barrier(side*19,-207+k*3.1,PI/2)
	for x in [-13,13]:
		lamp(x,-208,0,true)
		lamp(x,-176,PI,true)
	plaque("CONTAINMENT  /  RESTRICTED",0,4.4,-218,Color("#ed5444"),0.9)
	var start = vertices.size()
	box(0,5.2,-218,20,1.3,1.5,FRAME)
	for x in [-11,11]:
		box(x,2.5,-218,1.4,5,1.4,CONCRETE)
		box(x,5.4,-218,0.5,0.4,0.5,RED,0,3)
		mark(x,-218,1.4,1.4)
	shift(start,height_at(0,-218))
	flush_stone("ContainmentBossDistrict")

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

func ground_quad(x: float,z: float,w: float,d: float,y: float,col: Color):
	quad(Vector3(x-w/2,y,z-d/2),Vector3(x-w/2,y,z+d/2),Vector3(x+w/2,y,z+d/2),Vector3(x+w/2,y,z-d/2),col,1)

func far_world():
	# Continuous exterior land, never inside the playable square.
	ground_quad(0,-722.5,1440,995,-3.0,Color("#42494b"))
	ground_quad(0,722.5,1440,995,-3.0,Color("#42494b"))
	ground_quad(-722.5,0,995,450,-3.0,Color("#42494b"))
	ground_quad(722.5,0,995,450,-3.0,Color("#42494b"))
	for band in range(3):
		for i in range(52):
			var a = i*TAU/52+band*0.04
			var rad = 290.0+band*125+rand_unit()*48
			var x = cos(a)*rad
			var z = sin(a)*rad
			building(x,z,12+rand_unit()*17,11+rand_unit()*16,5+int(rand_unit()*14)+band*2,i,false)
		flush_stone("DeadCityLayer%d"%band)
	# Enormous sealed research complex; all geometry is beyond the playable boundary.
	for i in range(-3,4):
		building(i*37,-510+absf(i)*14,30,34,22-abs(i)*3,1,false)
	building(0,-560,48,42,36,1,false)
	for side in [-1,1]:
		building(side*83,-557,30,31,25,3,false)
		box(side*59,52,-523,18,6,20,FRAME)
	for i in range(-3,4):
		box(i*31,24,-487,0.7,24,0.7,RED,0,3)
	flush_stone("ForbiddenQuarantineMegastructure")
	ridge(690,250,240,Color("#424e5c"),0.9)
	ridge(930,320,300,Color("#627184"),2.4)
	ridge(1170,380,360,Color("#758392"),3.9)
	flush_stone("MountainHorizons")

func hazard_light(x: float,z: float):
	var start = vertices.size()
	box(x,0.7,z,0.45,1.4,0.45,FRAME)
	box(x,1.48,z,0.38,0.16,0.38,RED,0,3)
	shift(start,height_at(x,z))
	mark(x,z,0.5,0.5)
	var light = OmniLight3D.new()
	light.position = surface(x,z,1.7)
	light.light_color = Color("#ff3e23")
	light.light_energy = 1.45
	light.omni_range = 9.0
	add_child(light)

func smoke(x: float,z: float):
	var p = CPUParticles3D.new()
	p.position = surface(x,z,0.6)
	p.amount = 28
	p.lifetime = 5.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.45
	p.direction = Vector3(0.28,1,0.12)
	p.spread = 15.0
	p.gravity = Vector3(0,0.12,0)
	p.initial_velocity_min = 0.55
	p.initial_velocity_max = 1.2
	p.scale_amount_min = 0.9
	p.scale_amount_max = 2.3
	var m = QuadMesh.new()
	m.size = Vector2(2.8,2.8)
	var sh = Shader.new()
	sh.code = """shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never;
void vertex(){ MODELVIEW_MATRIX=VIEW_MATRIX*mat4(INV_VIEW_MATRIX[0],INV_VIEW_MATRIX[1],INV_VIEW_MATRIX[2],MODEL_MATRIX[3]); }
void fragment(){ float d=length(UV-vec2(0.5)); ALBEDO=vec3(0.18,0.20,0.21); ALPHA=0.15*(1.0-smoothstep(0.13,0.49,d)); }"""
	var mat = ShaderMaterial.new()
	mat.shader = sh
	m.material = mat
	p.mesh = m
	add_child(p)

func _ready():
	seed_value = 291205
	# Every terrain triangle uses the same height function as the avatar.
	for j in range(90):
		for i in range(90):
			var x = -225.0+i*GRID
			var z = -225.0+j*GRID
			var a = surface(x,z)
			var b = surface(x+GRID,z)
			var c = surface(x,z+GRID)
			var d = surface(x+GRID,z+GRID)
			var col = tint(Color("#494d45").lerp(Color("#3b4244"),clampf(Vector2(x,z).length()/280.0,0,1)),0.2)
			tri(a,c,b,col,1)
			tri(d,b,c,col,1)
	# Streets are aligned to the city blocks and follow hills.
	for line in [-180,-120,-60,0,60,120,180]:
		street(Vector2(line,-225),Vector2(line,225),10.5 if line==0 else 7.5)
		street(Vector2(-225,line),Vector2(225,line),10.5 if line==0 else 7.5)
	flush_stone("GradedUrbanTerrain")
	camp()
	var courts: Array[Vector2] = []
	for i in range(10):
		var a = i*TAU/10+PI/10
		var rad = 72.0 if i in [0,1,8,9] else (118.0 if i in [2,3,6,7] else 154.0)
		var p = Vector2(cos(a),sin(a))*rad
		courts.append(p)
		patch(p.x,p.y,22,22,0.065,CONCRETE)
	for row in range(-4,4):
		for col in range(-4,4):
			var x = col*60.0+30.0
			var z = row*60.0+30.0
			if absf(x)>211 or absf(z)>211 or (absf(x)<31 and absf(z)<31) or (absf(x)<61 and z< -165):
				continue
			var skip = false
			for p in courts:
				if p.distance_to(Vector2(x,z))<27.0:
					skip = true
			if skip:
				continue
			var floors = 3+int(rand_unit()*6)+int(Vector2(x,z).length()/115.0)
			building(x-7,z,12,17,floors,row*row+col*col,true)
			building(x+9,z-6,12,13,maxi(2,floors-2),row*row+col*col+1,true)
		flush_stone("UrbanBlockRow%d"%(row+4))
	# Asian-style street corridors: overhead utility lines, shopfronts, buses and abandoned cars.
	for axis in [-120,-60,60,120]:
		var previous = Vector3.ZERO
		for i in range(7):
			var z = -180.0+i*60.0+8.0
			var x = axis+6.0
			lamp(x,z,PI,i==3 and axis==-60)
			var p = Vector3(x,height_at(x,z)+5.5,z)
			if i>0:
				cable(previous,p)
			previous = p
			if i%2==1:
				wreck(axis-2.1,z+9.0,0,i+abs(axis))
	for i in range(10):
		var p = courts[i]
		wreck(p.x+8.0,p.y-7.0,PI/2,i)
		barrier(p.x-8.0,p.y+8.0,0)
		plaque("SECTOR %02d"%(i+1),p.x,2.0,p.y+10.0,PALE,0.45)
	for pos in [Vector2(-55,-42),Vector2(58,79),Vector2(116,-93),Vector2(-123,104),Vector2(4,-174)]:
		hazard_light(pos.x,pos.y)
	for pos in [Vector2(-57,-37),Vector2(64,83),Vector2(-119,110),Vector2(117,-88)]:
		smoke(pos.x,pos.y)
	flush_stone("StreetFurniture")
	boss_zone()
	far_world()

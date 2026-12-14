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
	var dist = Vector2(p.x-previous.x,p.z-previous.z).length()
	if dist>0.38:
		var n = ceili(dist/0.36)
		var cursor = previous
		for i in range(1,n+1):
			cursor = slide_to(cursor+(p-previous)/float(n),cursor,jump)
		return cursor
	return slide_to(p,previous,jump)

func slide_to(p: Vector3,previous: Vector3,jump: float) -> Vector3:
	var q = Vector2(clampf(p.x,-225.0,225.0),clampf(p.z,-225.0,225.0))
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
	q.x = clampf(q.x,-225.0,225.0)
	q.y = clampf(q.y,-225.0,225.0)
	return Vector3(q.x,floor_y(q.x,q.y)+maxf(0.0,jump),q.y)

func ground_ray(origin: Vector3,direction: Vector3) -> Variant:
	var prior = origin
	for i in range(1,181):
		var p = origin+direction*(i*2.5)
		if absf(p.x)>225.0 or absf(p.z)>225.0:
			return null
		if p.y<=floor_y(p.x,p.z):
			var lo = prior
			var hi = p
			for j in range(9):
				var mid = lo.lerp(hi,0.5)
				if mid.y>floor_y(mid.x,mid.z):
					lo = mid
				else:
					hi = mid
			hi.y = floor_y(hi.x,hi.z)
			return hi
		prior = p
	return null

func camera_end(origin: Vector3,target: Vector3) -> Vector3:
	var previous = origin
	for i in range(1,25):
		var p = origin.lerp(target,i/24.0)
		if absf(p.z-180.0)<5.6 and absf(p.y-19)<1.4 and (p.x<64 or p.x>88):
			return previous
		if p.y<floor_y(p.x,p.z)+0.35:
			return previous
		for b in blockers:
			if b.has_point(Vector2(p.x,p.z)):
				return previous
		previous = p
	return target

func make_environment() -> Environment:
	var e = Environment.new()
	var sky_mat = ShaderMaterial.new()
	sky_mat.shader = preload("res://storm.gdshader")
	sky_mat.set_shader_parameter("field",preload("res://overcast.png"))
	var sky = Sky.new()
	sky.sky_material = sky_mat
	e.sky = sky
	e.background_mode = Environment.BG_SKY
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color("#a3b6c7")
	e.ambient_light_energy = 0.62
	e.fog_enabled = true
	e.fog_light_color = Color("#7c858b")
	e.fog_density = 0.00106
	e.fog_sky_affect = 0.12
	e.fog_height = -3.8
	e.fog_height_density = 0.094
	e.adjustment_enabled = true
	e.adjustment_contrast = 1.09
	e.adjustment_saturation = 0.87
	return e

func flush_stone(title: String):
	if vertices.is_empty():
		return
	if stone_shader == null:
		stone_shader = ShaderMaterial.new()
		stone_shader.shader = preload("res://metro.gdshader")
		stone_shader.set_shader_parameter("weather",preload("res://weather.png"))
		stone_shader.set_shader_parameter("relief",preload("res://relief.png"))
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
	if title.begins_with("DeadCity") or title=="MountainHorizons" or title.begins_with("Forbidden"):
		mi.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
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
	l.visibility_range_end = 64.0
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
		light.light_color = Color("#ffb45c")
		light.light_energy = 4.2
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
				if near and row<=3 and k%3==0:
					var chip = loc(x,z,a,u,plane+0.018,y)
					tri(chip,loc(x,z,a,u+0.44,plane+0.02,y+0.9),loc(x,z,a,u-0.61,plane+0.02,y+0.9),Color("#060a0b"))
				if near and row<4:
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
	var w = 2.45 if kind%5 in [1,2,4] else 1.9
	var length = [4.5,8.7,5.6,4.6,6.3][kind%5]
	col = [col,Color("#a78955"),PALE,Color("#243347"),Color("#485038")][kind%5]
	if kind%5 in [1,2,4]:
		lbox(x,z,rot,0,0,1.61,w-0.12,1.52,length-0.22,col,2)
		lbox(x,z,rot,0,-length/2+0.08,1.73,w-0.23,0.87,0.08,WINDOW,2)
		for side in [-1,1]:
			for i in range(6 if kind%5==1 else 2):
				lbox(x,z,rot,side*(w/2-0.05),-length/2+0.84+i*1.28,1.75,0.06,0.82,1.1,WINDOW,2)
			if kind%5==2:
				lbox(x,z,rot,side*w/2,1.22,1.58,0.06,1.18,0.32,RED)
				lbox(x,z,rot,side*w/2,1.22,1.58,0.07,0.32,1.18,RED)
	if kind%5 in [2,3]:
		for t in [-1,1]:
			lbox(x,z,rot,t*0.33,0,2.44 if kind%5==2 else 1.74,0.6,0.16,0.3,RED if t==1 else Color("#286cce"),3)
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
	for i in range(start,vertices.size()):
		var v = vertices[i]
		vertices[i].y += height_at(v.x,v.z)+0.045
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
	plaque("SURVIVOR CHECKPOINT  /  00",0,3.1,-12.8,Color("#ffcf85"),0.52)
	base_camp()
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
	plaque("CONTAINMENT  /  RESTRICTED",0,5.1,-217.16,Color("#ed5444"),0.69)
	var start = vertices.size()
	box(0,5.2,-218,20,1.3,1.5,FRAME)
	for x in [-11,11]:
		box(x,2.5,-218,1.4,5,1.4,CONCRETE)
		box(x,5.4,-218,0.5,0.4,0.5,RED,0,3)
		mark(x,-218,1.4,1.4)
	shift(start,height_at(0,-218))
	flush_stone("ContainmentBossDistrict")

func ridge(radius: float,width: float,height: float,base_color: Color,phase: float):
	var count = 280
	var layers = []
	for j in range(9):
		var row = []
		for i in range(count):
			var a = i*TAU/count
			var wave = 0.48+0.29*sin(a*9+phase)+0.15*sin(a*17-phase)+0.08*sin(a*41)+0.034*sin(a*87+phase+j*.3)+rand_unit()*.036
			var y = -16.0+height*(maxf(0.14,wave))*(1.0-absf(j-4.0)/4.15)
			var r = radius+(j-4)*width/8.0+sin(a*13+phase)*width*0.12
			row.append(polar(r,a,y))
		layers.append(row)
	for j in range(8):
		for i in range(count):
			var k = (i+1)%count
			var c = tint(base_color,0.42)
			if j==1 or j==2:
				c = c.lerp(Color("#939bb1"),0.09 if layers[4][i].y>height*0.66 else 0.04)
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
			var rad = 350.0+band*125+rand_unit()*48
			var x = cos(a)*rad
			var z = sin(a)*rad
			if absf(x)<48 and z<0:
				continue
			tower(x,z,15+rand_unit()*17,14+rand_unit()*16,24+rand_unit()*78+band*9,i)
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
	quarantine()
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
	light.add_to_group("metro_flash")
	light.light_energy = 1.45
	light.omni_range = 9.0
	add_child(light)

func smoke(x: float,z: float):
	var p = CPUParticles3D.new()
	p.position = surface(x,z,0.6)
	p.amount = 28
	p.lifetime = 5.5
	p.preprocess = 5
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
	build_city_details()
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
	courts.clear()
	for i in range(10):
		var a = i*TAU/10+PI/10
		var rad = 72.0 if i in [0,1,8,9] else (118.0 if i in [2,3,6,7] else 154.0)
		var p = Vector2(cos(a),sin(a))*rad
		courts.append(p)
		patch(p.x,p.y,22,22,0.065,CONCRETE)
	flush_stone("LevelCourts")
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
			if skip or (row==-3 and col==-3):
				continue
			var floors = 3+int(rand_unit()*6)+int(Vector2(x,z).length()/115.0)
			var district = posmod(row*7+col*11,10)
			var tx = x-8.0 if col!=-4 else x-5.0
			building(tx,z,13,17,floors,district,true)
			if district in [1,4,7]:
				tower(x+9,z-6,12,14,36+floors*3,district)
				mark(x+9,z-6,12.3,14.3)
			else:
				building(x+9,z-6,11,13,maxi(2,floors-2),district+1,true)
			flush_stone("Block_%d_%d"%[col,row])
			var full=get_child(-1)
			var keep_seed=seed_value
			building(tx,z,13,17,floors,district,false)
			if district in [1,4,7]:
				tower(x+9,z-6,12,14,36+floors*3,district)
			else:
				building(x+9,z-6,11,13,maxi(2,floors-2),district+1,false)
			seed_value=keep_seed
			flush_stone("Distant_%d_%d"%[col,row])
			var proxy=get_child(-1)
			proxy.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			lod_pairs.append([full,proxy])
			full.visibility_range_end=110
			proxy.visibility_range_begin=110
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

	for pos in [Vector2(-55,-42),Vector2(58,79),Vector2(116,-93),Vector2(-123,104),Vector2(4,-174)]:
		hazard_light(pos.x,pos.y)
	for pos in [Vector2(-57,-37),Vector2(64,83),Vector2(-119,110),Vector2(117,-88)]:
		smoke(pos.x,pos.y)
	flush_stone("StreetFurniture")
	for i in range(10):
		sector(i,courts[i])
		flush_stone("District%d"%i)
	boss_zone()
	far_world()

var courts: Array[Vector2] = []
var chunks: Dictionary = {}
var lod_pairs=[]
var detail_radius = 98.0
var last_cell = Vector2i(999,999)
var elapsed = 0.0
const RUST = Color("#824535")
const AQUA = Color("#59bbbd")
const INK = Color("#19242a")
const AMBER = Color("#ffac4a")
const NAMES = ["CINDER  /  MARKET","ARC  /  TRANSIT","NORTHSTAR  /  MALL","SOUTH  /  SCHOOL","UNIT 04  /  POLICE","LUMEN  /  MEDICAL","FERRY  /  REFINERY","Q  /  VIROLOGY","ORBIT  /  FUEL","VISTA  /  RESIDENCE"]

func floor_y(x:float,z:float)->float:
	if absf(x+150)<=5.0 and z>=-149 and z<=-125:
		return terrace(x,z)
	var y = height_at(x,z)
	if maxf(absf(x),absf(z))<=15.0 or (absf(x)<=22.5 and absf(z+190)<=23):
		return y+0.075
	for p in courts:
		if absf(x-p.x)<=11 and absf(z-p.y)<=11:
			return y+0.065
	var dx = absf(wrapf(x+30,0,60)-30)
	var dz = absf(wrapf(z+30,0,60)-30)
	if dx<(5.25 if absf(x)<6 else 3.75) or dz<(5.25 if absf(z)<6 else 3.75):
		return y+0.038
	return y+0.018 if minf(dx,dz)<5.35 else y

func terrace(x:float,z:float)->float:
	var h = height_at(-150,-125)
	var t = clampf((-125-z)/14.0,0,1)
	return h+4.2*(floor(t*24.0)/24.0 if x< -150 else t)

func spawn_point(kind:int,slot:int)->Vector3:
	var p=courts[kind]
	if slot<10:
		p+=Vector2.from_angle(slot*TAU/10.0)*6.5
	var start=Vector3(p.x,0,p.y)
	return slide_to(start,start,0)

# Low-cost prism for facade trim; use the inherited bevel on substantial pieces.
func box(x:float,y:float,z:float,w:float,h:float,d:float,col:Color,rot:float=0.0,mat:int=0,bevel:float=0.055):
	if minf(w,minf(h,d))>0.44 and bevel>0:
		super.box(x,y,z,w,h,d,col,rot,mat,bevel)
		return
	var v=Vector3.UP*h
	var a=loc(x,z,rot,-w/2,-d/2,y-h/2)
	var b=loc(x,z,rot,w/2,-d/2,y-h/2)
	var c=loc(x,z,rot,w/2,d/2,y-h/2)
	var f=loc(x,z,rot,-w/2,d/2,y-h/2)
	quad(a,a+v,b+v,b,col,mat)
	quad(b,b+v,c+v,c,col,mat)
	quad(c,c+v,f+v,f,col,mat)
	quad(f,f+v,a+v,a,col,mat)
	quad(a,b,c,f,col,mat)
	quad(f+v,c+v,b+v,a+v,col,mat)

func tower(x:float,z:float,w:float,d:float,h:float,style:int):
	var bottom = height_at(x,z)-3.2
	var tone = [Color("#465966"),Color("#675e54"),Color("#394958"),Color("#586359")][style%4]
	var cut = 0.53+0.12*(style%3)
	for tier in range(2):
		var ww=w*(1.0 if tier==0 else 0.78)
		var dd=d*(1.0 if tier==0 else 0.82)
		var low=bottom+(0.0 if tier==0 else h*cut)
		var high=bottom+(h*cut if tier==0 else h)
		box(x,(low+high)/2,z,ww,high-low,dd,tone,0,0,0)
		for face in range(4):
			var a=face*PI/2
			var width=ww if face%2==0 else dd
			var plane=(dd if face%2==0 else ww)*0.5+0.06
			for k in range(ceili((high-low-2.7)/3.5)):
				var y=low+1+k*3.5
				var l=-width*.47
				var r=width*.47
				if style%6==3 and tier==1:
					r-=maxf(0.0,1-(high-y)/18.0)*width*0.64
				quad(loc(x,z,a,l,plane,y),loc(x,z,a,r,plane,y),loc(x,z,a,r,plane,y+1.95),loc(x,z,a,l,plane,y+1.95),WINDOW.lerp(INK,rand_unit()),2)
			for edge in [-1,1]:
				lbox(x,z,a,width*edge*.34,plane+0.1,(high+low)/2,0.46,high-low,0.32,FRAME)
	if style%3==0:
		cylinder(x,z,bottom+h,bottom+h+13,0.42,0.11,6,FRAME)
		box(x,bottom+h+13,z,.55,.55,.55,RED,0,3)

func quarantine():
	# External landmark is separated from the walkable map and its collision set.
	for side in [-1,1]:
		tower(side*71,-461,41,46,148,3)
		box(side*42,107,-453,42,8,16,FRAME)
		for j in range(3):
			cylinder(side*(28+12*j),-415,0,62,5.8,5.8,12,PALE)
			cylinder(side*(28+12*j),-415,50,53,6,6,12,RED,3)
	cylinder(0,-448,0,198,35,23,16,INK,2)
	for i in range(12):
		var a=TAU*i/12
		var p=polar(33,a,0)
		p.z-=448
		cylinder(p.x,p.z,0,210,4.8,2.1,6,CONCRETE)
		cylinder(p.x,p.z,207,211,2.3,2.3,6,RED,3)
		cylinder(p.x,p.z,211,234,0.49,0.12,6,FRAME)
	for h in [76,119,163,181,193]:
		cylinder(0,-448,h,h+5,38,39,32,FRAME)
		cylinder(0,-448,h+5,h+6.5,39,39,32,RED,3)
	cylinder(0,-448,196,214,24,15,24,CONCRETE)
	cylinder(0,-448,214,261,1.65,0.22,8,RED,3)
	for side in [-1,1]:
		for j in range(11):
			var x=side*(14+34*j)
			box(x,29,-320,34,2.2,11,FRAME)
			cylinder(x,-320,-5,28,1.1,2.5,8,CONCRETE)
			box(x,30.8,-314.8,34,1.2,.45,CONCRETE)

func base_camp():
	for side in [-1,1]:
		var x=side*6.8
		box(x,1.35,-5,5.2,2.6,3.8,Color("#736a4c"))
		mark(x,-5,5.25,3.85)
		for k in [-1,1]:
			var edge=x+k*2.95
			quad(Vector3(x,3.9,-7.5),Vector3(x,3.9,-2.5),Vector3(edge,2.5,-2.5),Vector3(edge,2.5,-7.5),Color("#bfaa7a"))
			tri(Vector3(x,3.9,-2.5),Vector3(edge,2.5,-2.5),Vector3(x,2.5,-2.5),Color("#a49366"))
			box(x+k*2.27,1.27,-2.56,.095,2.55,.095,FRAME)
			mark(x+k*2.27,-2.56,.1,.1)
		box(x,1.25,-3.08,2.1,2.45,.06,INK)
		box(x,2.4,-2.49,4.7,.48,.09,INK)
		plaque("01   /   TRIAGE" if side==-1 else "02   /   SUPPLY",x,2.4,-2.41,AMBER,.37)
		box(x,3.07,-2.4,1.0,.22,.06,RED if side==-1 else AMBER,0,3)
		if side==-1:
			box(x,3.07,-2.39,.22,.93,.06,RED,0,3)
		box(side*4.2,2,-12.8,.35,4,.35,FRAME)
		mark(side*4.2,-12.8,.35,.35)
		for j in range(12):
			box(side*(5+j*.72),1.5,-14.2,.045,1.85,.045,FRAME)
		for j in range(6):
			box(side*9,1.1+j*.23,-14.2,8,.04,.04,FRAME)
		for j in range(3):
			for k in range(5-j):
				box(side*(5.2+k*.76+j*.38),.21+j*.32,4.3,.78,.35,.54,tint(Color("#837a55")),0,0,.14)
		mark(side*6.7,4.3,3.8,.6)
		var light=OmniLight3D.new()
		light.position=Vector3(x,2.1,-1.8)
		light.light_color=AMBER
		light.omni_range=8
		light.light_energy=3.3
		add_child(light)
	box(0,3.17,-12.95,8.75,1.2,.24,INK)
	box(0,4.0,-12.95,9.2,.13,.64,AMBER,0,3)
	box(10,.73,0,2,1.4,1.4,YELLOW)
	mark(10,0,2,1.4)
	for j in range(10):
		box(9.4+j*.13,.77,.72,.063,.81,.035,INK)
	cylinder(10.6,0,1.4,2.2,.1,.1,8,FRAME)

func sector(i:int,p:Vector2):
	var x=p.x
	var z=p.y-18
	var y=height_at(x,z)
	var accent=[RUST,AQUA,AMBER,Color("#7eaa85"),Color("#417fc9"),RED,YELLOW,AQUA,AMBER,PALE][i]
	var start=vertices.size()
	if i in [0,1,8]:
		for k in range(-1,2):
			var xx=x+k*6
			var roof=4.7 if i!=0 else 3.15
			for side in [-1,1]:
				box(xx+side*2.6,roof/2-0.6,z,.22,roof+1.4,.22,FRAME)
				mark(xx+side*2.6,z,.23,.23)
				quad(Vector3(xx-3,roof,z+side*4),Vector3(xx+3,roof,z+side*4),Vector3(xx+3,roof+1,z),Vector3(xx-3,roof+1,z),accent if k!=0 else PALE)
			if i==8:
				box(xx,.9,z,1.12,2.55,.88,RED)
				box(xx,1.6,z+.46,.82,.49,.06,INK)
				mark(xx,z,1.15,.93)
			elif i==0:
				box(xx,.32,z,4.7,1.6,1.4,FRAME)
				for j in range(5):
					box(xx-1.8+j*.9,1.28,z,.8,.44,.74,tint(RUST,.6))
				mark(xx,z,4.8,1.4)
		if i==1:
			for j in [-1,1]:
				box(x,0.12,z-j*.82,28,.16,.14,FRAME,0,2)
			for j in range(25):
				box(x+j-12,.03,z,.22,.09,2.4,RUST)
		shift(start,y)
	else:
		building(x,z,18,10,[1,1,4,3,4,7,2,4,1,11][i],i,true)
		start=vertices.size()
		if i==2:
			for j in range(5):
				box(x,2.65+j*2.1,z+5.5,19-j*.44,.53,1.05,PALE)
			for k in [-1,1]:
				cylinder(x+k*6,z+4,-2,15,1.54,1.54,10,WINDOW,2)
		if i==3:
			cylinder(x,z,9,14,2,2,8,CONCRETE)
			for k in range(12):
				box(x+sin(k*PI/6)*1.4,12+cos(k*PI/6)*1.4,z+2.12,.18,.23,.13,INK)
			box(x,12.5,z+2.2,.1,1.2,.08,INK)
		if i==4:
			for k in range(6):
				box(x-1.25+k*.5,14.8,z,.14,3.2,.14,FRAME)
			cylinder(x,z,13,24,.14,.045,8,RED,3)
		if i==5:
			box(x,21,z+5.3,4,1,1,RED,0,3)
			box(x,21,z+5.35,1,4,1,RED,0,3)
		if i in [6,7]:
			for j in [-1,1]:
				var h=31 if i==6 else 17
				cylinder(x+j*6,z,6,h,2.1,1.4,12,RUST if i==6 else PALE,2)
				for k in range(3):
					cylinder(x+j*6,z,h-k*2,h-k*2+.8,1.72,1.72,12,RED)
				if i==6:
					smoke(x+j*6,z)
					get_child(-1).position.y+=h
		if i==9:
			for j in range(9):
				box(x,6+j*3.25,z+5.6,17,.28,1.28,PALE)
				box(x,7+j*3.25,z+6.2,17,.09,.09,FRAME)
		shift(start,y)
	var post=p+Vector2(-8,-8)
	var py=height_at(post.x,post.y)
	box(post.x,py+1.65,post.y,.18,3.3,.18,FRAME)
	mark(post.x,post.y,.2,.2)
	box(post.x,py+2.8,post.y,6.4,.94,.24,INK)
	box(post.x,py+3.32,post.y,6.5,.1,.28,accent,0,3)
	plaque("%02d · "%(i+1)+NAMES[i],post.x,2.8,post.y+.14,PALE,.36)

func build_city_details():
	# Split stair and accessible incline converge at the same overlook.
	for j in range(24):
		var z=-125-j*14.0/24
		var h=terrace(-153,z-.15)
		box(-152.5,h-3,z-7.0/24,5,6,14.0/24,CONCRETE,0,0,0)
	quad(Vector3(-150,terrace(-150,-125),-125),Vector3(-145,terrace(-145,-125),-125),Vector3(-145,terrace(-145,-139),-139),Vector3(-150,terrace(-150,-139),-139),FRAME)
	var top=terrace(-150,-144)
	box(-150,top-3,-144,10,6,10,CONCRETE,0,0,0)
	for side in [-1,1]:
		box(-150+side*5.13,top-3,-137,.26,7,24,FRAME)
		mark(-150+side*5.13,-137,.26,24)
	box(-150,top+.5,-149,10,1,.31,FRAME)
	mark(-150,-149,10,.31)
	for i in range(-19,20):
		var x=i*16.0+8
		if i in [4,5]:
			continue
		box(x,19,180,16,1.2,10,CONCRETE)
		for side in [-1,1]:
			box(x,20,180+side*4.8,16,.9,.38,FRAME)
			box(x,20.3,180+side*4.8,15.9,.1,.4,YELLOW)
			if i%2==0:
				cylinder(x,180+side*4,-4,18.5,.68,1.12,8,FRAME)
				mark(x,180+side*4,2.1,2.1)
	for j in range(14):
		box(65,18.7,175+j*.71,3+rand_unit()*3,.08,.08,RUST)
	flush_stone("BrokenViaduct")
	for side in [-1,1]:
		for j in range(4):
			var x=side*(18+j*6.2)
			building(x,-26,5.85,10,2+j%3,j+1,true)
			for k in range(4):
				box(x-2+k*1.33,3.36,-20.03,1.32,.31,.47,PALE if k%2==0 else RUST)
		# Exposed slabs, snapped columns and projecting reinforcement.
		for j in range(5):
			var w=14-j*2
			box(side*28,1+j*3.2,26,w,.39,11,CONCRETE)
			for k in [-1,1]:
				box(side*28+k*(w*.5-.55),1.6+j*3.2,26,.57,4.25,.62,FRAME)
				for t in range(3):
					box(side*28+k*(w*.5-.55)+t*.12,4+j*3.2,26,.055,1.2+rand_unit(),.06,RUST)
		mark(side*28,26,14,11)
		for j in range(5):
			var xx=side*(4.6+j*1.3)
			patch(xx,-17,.64,3.3,.079,PALE)
		lamp(side*5.7,-18,PI if side==1 else 0,true)
		box(side*5.7,4.1,-18,.63,1.77,.46,INK)
		for k in range(3):
			box(side*5.7,4.63-k*.52,-17.75,.38,.37,.09,RED if k==0 else FRAME,0,3 if k==0 else 0)
		cable(Vector3(side*5.7,5.34,-18),Vector3(side*19,6.3,-21))
		wreck(side*3.5,-31 if side==1 else -41,0,2 if side==1 else 3)
	flush_stone("EvacuationRow")
	for gx in range(-3,3):
		for gz in range(-3,3):
			var center=Vector2(gx*72+36,gz*72+36)
			var plants=[]
			for j in range(14):
				var p=center+Vector2(rand_unit()-.5,rand_unit()-.5)*69
				if p.length()<20:
					continue
				var v=surface(p.x,p.y,.08)
				for k in range(8):
					var q=v+Vector3(rand_unit()*3,0,rand_unit()*2)
					q.y=height_at(q.x,q.z)+.07
					var w=.05+rand_unit()*.41
					box(q.x,q.y,q.z,w,w*.54,w*.83,tint(CONCRETE,.68) if k%3 else WINDOW,rand_unit()*PI,2 if k%3==0 else 0,0)
				if j%2==0:
					for k in range(14):
						var q=v+Vector3(rand_unit()*2,0,rand_unit()*2)
						q.y=height_at(q.x,q.z)
						plants.append(Transform3D(Basis(Vector3.UP,rand_unit()*TAU).scaled(Vector3.ONE*(rand_unit()+.43)),q))
				if j%5==0 and absf(wrapf(p.x+30,0,60)-30)>8 and absf(wrapf(p.y+30,0,60)-30)>8:
					cylinder(p.x,p.y,v.y-.3,v.y+4,.24,.08,7,Color("#392e26"))
					mark(p.x,p.y,.42,.42)
					for k in range(6):
						var a=k*TAU/6
						var q=v+polar(1.25,a,3.2+rand_unit()*1.8)
						tri(v+Vector3.UP*2.1,v+Vector3(.2,2.55,.1),q,FRAME)
						cylinder(q.x,q.z,q.y-.65,q.y+.55,1.18,.39,6,tint(Color("#43502c"),.47))
			flush_stone("Rubble%d_%d"%[gx,gz])
			var part=get_child(-1)
			var grass=MultiMeshInstance3D.new()
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			if grass_mesh==null:
				for k in range(7):
					var a=k*TAU/7
					tri(polar(.09,a,0),polar(.09,a+1.4,0),polar(.31,a,.23+rand_unit()*.5),tint(Color("#85904d"),.72))
				flush_stone("GrassSource")
				grass_mesh=get_child(-1).mesh
				get_child(-1).hide()
			mm.mesh=grass_mesh
			mm.instance_count=plants.size()
			for k in range(plants.size()):
				mm.set_instance_transform(k,plants[k])
			grass.multimesh=mm
			grass.material_override=stone_shader
			grass.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			part.add_child(grass)
			remove_child(part)
			chunks[center]=part
	for j in range(7):
		smoke(-190+j*58,-342-j*9)
		var cloud=get_child(-1)
		cloud.position.y+=36+rand_unit()*35
		cloud.lifetime=13
		cloud.initial_velocity_min=4
		cloud.initial_velocity_max=7
		cloud.preprocess=12
		cloud.mesh.size=Vector2(39,46)
	weather_fx()

var grass_mesh:Mesh

func set_quality(q:int):
	detail_radius=[66.0,110.0,162.0][clampi(q,0,2)]
	last_cell=Vector2i(999,999)
	for pair in lod_pairs:
		pair[0].visibility_range_end=detail_radius
		pair[1].visibility_range_begin=detail_radius
	for child in get_children():
		if child is CPUParticles3D:
			child.emitting=q>0 or child.amount<30

func _process(delta):
	elapsed+=delta
	for light in get_tree().get_nodes_in_group("metro_flash"):
		light.light_energy=3.2 if fposmod(elapsed+light.position.x,1.6)<.32 else .18
	var cam=get_viewport().get_camera_3d()
	if not cam:
		return
	var p=Vector2(cam.global_position.x,cam.global_position.z)
	var cell=Vector2i((p/10).floor())
	if cell==last_cell:
		return
	last_cell=cell
	for center in chunks:
		var part=chunks[center]
		if center.distance_to(p)<detail_radius+44:
			if not part.is_inside_tree():
				add_child(part)
		elif part.is_inside_tree():
			remove_child(part)

func _exit_tree():
	if has_node("MetroWind"):
		$MetroWind.stop()
	for part in chunks.values():
		if not part.get_parent():
			part.free()
	chunks.clear()

func weather_fx():
	for pos in [Vector3(5.7,4,-18),Vector3(-4,3,-207),Vector3(60,4,80)]:
		var fx=CPUParticles3D.new()
		fx.position=pos
		fx.amount=22
		fx.lifetime=.82
		fx.explosiveness=.91
		fx.initial_velocity_min=1
		fx.initial_velocity_max=3.2
		fx.spread=85
		fx.gravity=Vector3(0,-9,0)
		var spark=BoxMesh.new()
		spark.size=Vector3(.018,.079,.018)
		var mat=StandardMaterial3D.new()
		mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.albedo_color=AMBER
		spark.material=mat
		fx.mesh=spark
		add_child(fx)
	var papers=CPUParticles3D.new()
	papers.position=Vector3(0,3,-27)
	papers.amount=62
	papers.lifetime=9
	papers.preprocess=5
	papers.emission_shape=CPUParticles3D.EMISSION_SHAPE_BOX
	papers.emission_box_extents=Vector3(24,2,19)
	papers.gravity=Vector3(.32,-.18,.08)
	papers.angular_velocity_max=174
	var scrap=BoxMesh.new()
	scrap.size=Vector3(.14,.005,.18)
	papers.mesh=scrap
	add_child(papers)
	if DisplayServer.get_name()=="headless":
		return
	var wind=AudioStreamPlayer.new()
	wind.stream=preload("res://wind.wav")
	wind.volume_db=-19
	add_child(wind)
	wind.play()
	wind.name="MetroWind"

# Shared indexed-by-type art for the GM infected. Combat nodes and stats stay in main.
var infected_meshes={}
func infected(mob:Node3D,kind:int):
	if not infected_meshes.has(kind):
		var suit=[RUST,Color("#617476"),Color("#706454"),Color("#526346"),Color("#344559"),Color("#b2b19e"),Color("#795237"),Color("#b29252"),Color("#4e6057"),Color("#644749"),Color("#402c30")][kind]
		var skin=Color("#8f9482")
		var width=.23+kind*.004
		var boss=kind==10
		for side in [-1,1]:
			var hip=Vector3(side*.115,.89,0)
			var knee=Vector3(side*.134,.51,side*.105+.045)
			var foot=Vector3(side*.153,.106,side*.17)
			limb(hip,knee,.124,.091,INK)
			limb(knee,foot,.092,.062,FRAME)
			box(foot.x,.079,foot.z+.045,.16,.145,.28,INK)
			var sh=Vector3(side*width,1.41,.125)
			var elbow=Vector3(side*(width+.11),1.12,.26+side*.084)
			var wrist=Vector3(side*(width+.06),1.08+side*.1,.55)
			limb(sh,elbow,.116,.071,suit)
			limb(elbow,wrist,.078,.042,skin)
			limb(wrist,wrist+Vector3(.016,-.128,.056),.055,.037,skin)
			if kind in [4,7,10]:
				limb(sh,sh+Vector3(.04*side,-.105,.048),.16,.147,FRAME)
			if boss:
				for j in range(5):
					limb(sh+Vector3(0,-j*.07,0),sh+Vector3(side*(.34-j*.04),.39-j*.12,-.3),.087,.004,RUST)
		limb(Vector3(0,.83,0),Vector3(0,1.09,0),.18,.158,suit)
		limb(Vector3(0,1.02,0),Vector3(0,1.44,.123),.166,width,suit)
		limb(Vector3(0,1.44,.123),Vector3(.02,1.52,.18),width,.086,suit)
		limb(Vector3(.02,1.43,.16),Vector3(.055,1.66,.27),.096,.064,skin)
		limb(Vector3(.055,1.54,.28),Vector3(.055,1.73,.255),.079,.128,skin)
		limb(Vector3(.055,1.73,.255),Vector3(.048,1.81,.25),.128,.058,FRAME if kind%2 else skin)
		box(.055,1.68,.368,.20,.065,.048,INK)
		for s in [-1,1]:
			box(.055+s*.048,1.68,.395,.035,.017,.018,RED,0,3)
		box(.055,1.607,.38,.12,.059,.041,RUST)
		box(0,1.022,.012,.35,.067,.29,INK)
		for j in range(4):
			box(.12-j*.026,1.4-j*.06,.327-j*.027,.078,.066,.037,RUST)
		flush_stone("InfectedSource")
		var src=get_child(-1)
		infected_meshes[kind]=src.mesh
		remove_child(src)
		src.free()
	var inst=MeshInstance3D.new()
	inst.mesh=infected_meshes[kind]
	inst.material_override=stone_shader
	inst.visibility_range_end=155 if kind==10 else 68
	mob.add_child(inst)

func limb(a:Vector3,b:Vector3,r:float,s:float,c:Color):
	var axis=(b-a).normalized()
	var u=axis.cross(Vector3.RIGHT).normalized()
	var v=axis.cross(u)
	for i in range(8):
		var t=TAU*i/8
		var l=u*cos(t)+v*sin(t)
		var h=u*cos(t+PI/4)+v*sin(t+PI/4)
		quad(a+l*r,a+h*r,b+h*s,b+l*s,c)
		tri(b,b+l*s,b+h*s,c)
		tri(a,a+h*r,a+l*r,c)

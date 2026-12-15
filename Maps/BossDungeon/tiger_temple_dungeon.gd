extends "res://obsidian_arena.gd"
# Dedicated boss dungeon. Uses the existing batched geometry toolkit, not image planes.
const FLOOR_RADIUS:=32.0
const WALK_RADIUS:=30.4
const ROCK:=Color(0.32,0.34,0.32)
const BRONZE:=Color(0.46,0.37,0.23)
const WOOD:=Color(0.23,0.17,0.13)
const TILE:=Color(0.23,0.29,0.27)
const MOSS:=Color(0.24,0.29,0.16)
var obstacles: Array[Vector3]=[]
var distant: Node3D
var elapsed:=0.0

func _ready():
	# Flat combat surface, with shallow stone relief and a cliff below it.
	cylinder(0,0,-1.5,-0.04,32,32,96,ROCK)
	for j in range(8):
		var r: float=0.05+float(j)*3.85
		ring(r,r+3.82,-0.15,0.0, maxi(12,roundi(r*3.0)),ROCK,1,0.003,j*0.037)
	for r in [5.0,5.45,15.8,16.12,30.6,31.4]:
		ring(float(r),float(r)+0.17,-0.04,0.028,96,BRONZE,2,0.001)
	ring(31.7,32.2,-1.3,0.14,96,TRIM,0,0.004)
	for i in range(8):
		var a:=float(i)*TAU/8.0
		# Eight engraved radial panels and a stylized raised tiger relief.
		wedge(6.0,29.7,a-0.105,a+0.105,-0.01,0.018,Color(0.22,0.28,0.24),1)
		for side in [-1.0,1.0]:
			var angle: float=a+side*0.105
			wedge(6.0,29.7,angle-0.0025,angle+0.0025,0.018,0.041,BRONZE,2)
		_tiger(a,17.8)
	for i in range(72):
		var a:=float(i)*TAU/72.0
		var p:=polar(31.4,a,0.0)
		box(p.x,0.58,p.z,0.55,1.18,0.59,ROCK,a,0,0.08)
		if i%11!=5 and i%11!=6:
			var q:=polar(31.4,a+TAU/144.0,0.0)
			box(q.x,0.93,q.z,2.55,0.22,0.36,TRIM,a+PI/2.0)
			box(q.x,0.28,q.z,2.55,0.20,0.35,ROCK,a+PI/2.0)
	_cliff(0,0,-1.5,32,26,36,ROCK)
	# Carved columns and fiery braziers around the clear combat zone.
	for i in range(6):
		var a:=TAU*(float(i)+0.5)/6.0
		var p:=polar(26.0,a,0.0)
		_pillar(p.x,p.z,0.0,1.0,i%3==1)
		obstacles.append(Vector3(p.x,2.05,p.z))
	for i in range(4):
		var a:=TAU*(float(i)+0.5)/4.0
		var p:=polar(21.8,a,0.0)
		_brazier(p.x,p.z)
		obstacles.append(Vector3(p.x,1.65,p.z))
	_gatehouse(0,23.0,0.0,1.0)
	for x in [-5.2,-2.8,2.8,5.2]:
		obstacles.append(Vector3(x,0.95,23.0))
	_altar(0,-7.8)
	obstacles.append(Vector3(0,2.0,-7.8))
	# Small rubble fragments and moss at the outer edge only.
	for i in range(80):
		var a:=rand_unit()*TAU
		var p:=polar(29.0+rand_unit()*1.8,a,0)
		box(p.x,0.06,p.z,0.18+rand_unit()*0.5,0.12,0.25+rand_unit()*0.4,MOSS if i%3==0 else ROCK,a)
	_flush(self,"TigerTemplePlayableGeometry")
	distant=Node3D.new()
	distant.name="NonPlayableFloatingSkyRuins"
	add_child(distant)
	_build_sky_ruins()
	_flush(distant,"BatchedDistantRuins")
	_cloud_layer(-10.0,340.0,0.0)
	_cloud_layer(-26.0,620.0,19.0)
	_cloud_layer(-44.0,900.0,43.0)

func _stroke(a: Vector3,b: Vector3,width: float,col: Color,material_id: int=2) -> void:
	var delta:=b-a
	if delta.length_squared()<0.00001:
		return
	var n:=Vector3(-delta.z,0,delta.x).normalized()*width*0.5
	if n.length_squared()<0.000001:
		n=Vector3.RIGHT*width*0.5
	quad(a+n,b+n,b-n,a-n,col,material_id)

func _tiger(angle: float,r: float) -> void:
	# Deliberately stylized bronze line relief, not a photogrammetry carving.
	var outline: Array[Vector2]=[Vector2(-1.8,1.2),Vector2(-1.0,1.85),Vector2(-0.3,1.5),Vector2(0.5,1.8),Vector2(1.25,1.15),Vector2(1.75,0.6),Vector2(1.2,0.1),Vector2(0.45,0.05),Vector2(0.7,-1.3),Vector2(1.3,-1.8),Vector2(0.55,-1.85),Vector2(-0.15,-0.85),Vector2(-0.8,-0.5),Vector2(-1.1,-1.5),Vector2(-1.8,-1.85),Vector2(-2.0,-1.3),Vector2(-1.4,-0.15),Vector2(-1.8,0.45),Vector2(-1.8,1.2)]
	var c:=polar(r,angle,0.055)
	for k in range(outline.size()-1):
		var a:=outline[k]
		var b:=outline[k+1]
		_stroke(loc(c.x,c.z,angle,a.x,a.y,0.055),loc(c.x,c.z,angle,b.x,b.y,0.055),0.10,BRONZE)
	for i in range(6):
		var u: float=-1.3+float(i)*0.37
		_stroke(loc(c.x,c.z,angle,u,1.05,0.06),loc(c.x,c.z,angle,u+0.32,0.32,0.06),0.12,BRONZE)
	for side in [-1.0,1.0]:
		_stroke(loc(c.x,c.z,angle,0.9,0.9+side*0.2,0.06),loc(c.x,c.z,angle,1.45,0.7+side*0.18,0.06),0.10,BRONZE)
	for i in range(8):
		var p:=Vector2(-1.7-float(i)*0.10,-0.2+sin(float(i)*0.5)*1.0)
		var q:=Vector2(-1.8-float(i)*0.10,-0.2+sin(float(i+1)*0.5)*1.0)
		_stroke(loc(c.x,c.z,angle,p.x,p.y,0.055),loc(c.x,c.z,angle,q.x,q.y,0.055),0.11,BRONZE)

func _pillar(x: float,z: float,y: float,s: float,broken: bool=false) -> void:
	box(x,y+0.24*s,z,3.2*s,0.48*s,3.2*s,ROCK,0,0,0.14*s)
	box(x,y+0.68*s,z,2.75*s,0.42*s,2.75*s,TRIM)
	var h: float=4.4*s if broken else 8.3*s
	cylinder(x,z,y+0.9*s,y+h,1.03*s,0.93*s,22,ROCK,0,0.065*s)
	for k in [1.0,3.15,5.9]:
		if k*s<h-0.2*s:
			cylinder(x,z,y+k*s,y+(k+0.19)*s,1.12*s,1.12*s,24,BRONZE,2)
			for i in range(12):
				var a:=float(i)*TAU/12.0
				var p:=Vector3(x,0,z)+polar(1.12*s,a,y+(k+0.09)*s)
				box(p.x,p.y,p.z,0.12*s,0.12*s,0.12*s,TRIM,a,2)
	for k in range(4):
		var a:=float(k)*PI*0.5
		var p:=Vector3(x,0,z)+polar(1.02*s,a,y+2.25*s)
		box(p.x,p.y,p.z,0.52*s,0.8*s,0.20*s,TRIM,a+PI*0.5)
	# stepped capital with missing stones.
	if not broken:
		for j in range(3):
			box(x,y+h+float(j)*0.24*s,z,(2.1+float(j)*0.40)*s,0.28*s,(2.1+float(j)*0.40)*s,TRIM)
	for i in range(7):
		var a:=float(i)*TAU/7.0
		var p:=Vector3(x,0,z)+polar(0.82*s,a,y+h+0.22*s)
		box(p.x,p.y,p.z,0.63*s,(0.22+rand_unit()*0.28)*s,0.62*s,ROCK,a)

func _brazier(x: float,z: float) -> void:
	for i in range(3):
		var p:=Vector3(x,0,z)+polar(0.63,float(i)*TAU/3.0,0.0)
		cylinder(p.x,p.z,0.05,0.9,0.22,0.31,10,BRONZE,2)
	cylinder(x,z,0.72,1.25,0.72,1.16,32,BRONZE,2)
	cylinder(x,z,1.25,1.62,1.16,1.08,32,BRONZE,2)
	for i in range(32):
		var a:=float(i)*TAU/32.0
		var b:=float(i+1)*TAU/32.0
		var c:=Vector3(x,0,z)
		quad(c+polar(0.83,a,1.67),c+polar(0.83,b,1.67),c+polar(1.16,b,1.67),c+polar(1.16,a,1.67),BRONZE,2)
	for side in [-1.0,1.0]:
		box(x+side*0.88,1.9,z-0.18,0.12,0.54,0.14,BRONZE)
		box(x+side*0.88,1.9,z+0.18,0.12,0.54,0.14,BRONZE)
		box(x+side*0.88,2.15,z,0.12,0.13,0.48,BRONZE)
	add_flame(Vector3(x,1.7,z))

func _roof(cx: float,cz: float,y: float,w: float,d: float,s: float,damage: bool) -> void:
	# Curved tiled eaves, individual battens and exposed rafters.
	for side in [-1.0,1.0]:
		for j in range(5):
			var t0:=float(j)/5.0
			var t1:=float(j+1)/5.0
			var z0: float=side*d*0.5*t0
			var z1: float=side*d*0.5*t1
			var y0: float=y+1.5*s*(1.0-t0)*(1.0-t0)+0.3*s*pow(t0,5.0)
			var y1: float=y+1.5*s*(1.0-t1)*(1.0-t1)+0.3*s*pow(t1,5.0)
			var cols:=maxi(8,roundi(w/(0.38*s)))
			for i in range(cols):
				if damage and i>cols/2-2 and i<cols/2+2 and j<3:
					continue
				var x0: float=-w*0.5+float(i)*w/float(cols)
				var x1: float=x0+w/float(cols)
				var lift: float=0.45*s*pow(absf(x0)/(w*0.5),6.0)*pow(t0,3.0)
				quad(Vector3(cx+x0,y0+lift,cz+z0),Vector3(cx+x1,y0+lift,cz+z0),Vector3(cx+x1,y1+lift,cz+z1),Vector3(cx+x0,y1+lift,cz+z1),tint(TILE,0.26))
				box(cx+(x0+x1)*0.5,(y0+y1)*0.5+lift-0.07*s,cz+(z0+z1)*0.5,0.12*s,0.13*s,absf(z1-z0)+0.14*s,WOOD)
		box(cx,y+0.22*s,cz+side*d*0.5,w,0.19*s,0.24*s,TRIM)
	box(cx,y+1.55*s,cz,w*0.88,0.22*s,0.26*s,BRONZE)

func _gatehouse(x: float,z: float,y: float,s: float) -> void:
	for px in [-5.2,-2.8,2.8,5.2]:
		box(x+px*s,y+0.47*s,z,1.4*s,0.94*s,1.5*s,ROCK)
		box(x+px*s,y+3.0*s,z,0.68*s,4.5*s,0.76*s,WOOD)
	box(x,y+5.25*s,z,12.4*s,0.48*s,1.3*s,WOOD)
	_roof(x,z,y+5.55*s,13.6*s,5.2*s,s,true)
	_roof(x,z,y+7.05*s,7.8*s,4.4*s,s*0.9,true)
	for side in [-1.0,1.0]:
		for i in range(4):
			box(x+side*(3.4+float(i)*0.38)*s,y+4.74*s,z,0.26*s,0.46*s,1.0*s,WOOD)
		for j in range(7):
			var x0: float=x+side*3.6*s
			var yy: float=y+4.9*s-float(j)*0.30*s
			quad(Vector3(x0-0.50*s,yy,z+0.58*s),Vector3(x0+0.50*s,yy,z+0.58*s),Vector3(x0+0.38*s,yy-0.31*s,z+0.58*s+sin(float(j))*0.09*s),Vector3(x0-0.42*s,yy-0.31*s,z+0.58*s),CLOTH,3)

func _chain(a: Vector3,b: Vector3) -> void:
	var delta:=b-a
	var links:=maxi(2,ceili(delta.length()/0.30))
	for i in range(links):
		var t:=float(i)/float(links-1)
		var center:=a.lerp(b,t)-Vector3.UP*sin(t*PI)*0.27
		var link:=TorusMesh.new()
		link.inner_radius=0.09
		link.outer_radius=0.145
		link.rings=8
		link.ring_segments=6
		var instance:=MeshInstance3D.new()
		instance.mesh=link
		var material:=StandardMaterial3D.new()
		material.albedo_color=Color("#554033")
		material.metallic=0.65
		material.roughness=0.85
		instance.material_override=material
		instance.position=center
		instance.rotation=Vector3(PI/2.0 if i%2==0 else 0.0,atan2(delta.x,delta.z),0)
		add_child(instance)

func _altar(x: float,z: float) -> void:
	box(x,0.24,z,3.7,0.48,3.7,ROCK)
	box(x,0.62,z,3.2,0.28,3.2,TRIM)
	box(x,1.60,z,2.4,1.75,2.4,ROCK)
	box(x,2.58,z,3.0,0.40,3.0,TRIM)
	box(x,2.86,z,3.25,0.20,3.25,ROCK)
	for side in [-1.0,1.0]:
		_chain(Vector3(x-1.35,2.56,z+side*1.28),Vector3(x+1.35,0.85,z+side*1.28))
		_chain(Vector3(x+side*1.28,2.56,z-1.35),Vector3(x+side*1.28,0.85,z+1.35))
	var light:=OmniLight3D.new()
	light.position=Vector3(x,3.15,z)
	light.light_color=Color("#ffb34e")
	light.light_energy=1.3
	light.omni_range=7.0
	add_child(light)
	var core:=MeshInstance3D.new()
	var sm:=CylinderMesh.new()
	sm.top_radius=0.48
	sm.bottom_radius=0.48
	sm.height=0.055
	sm.radial_segments=32
	core.mesh=sm
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=Color("#f4ae45")
	mat.emission_enabled=true
	mat.emission=Color("#ff9b31")
	mat.emission_energy_multiplier=2.0
	core.material_override=mat
	core.position=Vector3(x,2.99,z)
	add_child(core)

func _cliff(x: float,z: float,y: float,r: float,h: float,count: int,col: Color) -> void:
	var layers: Array=[]
	for j in range(5):
		var t:=float(j)/4.0
		var rad:=r*(1.0-0.86*t)
		var row: Array[Vector3]=[]
		for i in range(count):
			var a:=float(i)*TAU/float(count)
			var rr:=rad*(0.86+rand_unit()*0.24)
			row.append(Vector3(x+rr*cos(a),y-h*t+(rand_unit()-0.5)*h*0.07,z+rr*sin(a)))
		layers.append(row)
	for j in range(4):
		for i in range(count):
			var k: int=(i+1)%count
			quad(layers[j][i],layers[j][k],layers[j+1][k],layers[j+1][i],tint(col,0.35))

func _build_sky_ruins() -> void:
	# Four types of distant landmarks, no physics bodies and never walkable.
	var x: float=-102.0
	var z: float=-104.0
	var y: float=8.0
	_cliff(x,z,y,31,49,22,ROCK)
	cylinder(x,z,y-1.0,y,30,30,48,ROCK)
	_gatehouse(x,z+12,y,1.9)
	_gatehouse(x,z-9,y,2.35)
	for i in range(4):
		_pillar(x-20+float(i)*13,z-17,y,1.8,i%2==0)
	x=115.0
	z=-110.0
	y=4.0
	_cliff(x,z,y,19,42,20,ROCK)
	cylinder(x,z,y-1,y,18,18,36,ROCK)
	for i in range(4):
		var sz: float=16.0-float(i)*2.7
		var yy: float=y+float(i)*7.4
		box(x,yy+3.0,z,sz*0.62,6.0,sz*0.62,WOOD)
		_roof(x,z,yy+5.7,sz,sz,1.4,false)
	for i in range(5):
		var px: float=87.0+float(i)*11.0
		var pz: float=94.0+rand_unit()*17.0
		var py: float=8.0+rand_unit()*13.0
		_cliff(px,pz,py,5.5,16.0,9,ROCK)
		_pillar(px,pz,py,1.8,i%2==0)
	for i in range(12):
		var a:=float(i)*TAU/12.0
		var p:=polar(83.0+rand_unit()*48.0,a,-3.0+rand_unit()*16.0)
		_cliff(p.x,p.z,p.y,2.0+rand_unit()*5.0,6.0+rand_unit()*10.0,9,ROCK)

func _flush(parent: Node3D,title: String) -> void:
	var arrays: Array=[]
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX]=vertices
	arrays[Mesh.ARRAY_NORMAL]=normals
	arrays[Mesh.ARRAY_COLOR]=colors
	var model:=ArrayMesh.new()
	model.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	var node:=MeshInstance3D.new()
	node.name=title
	node.mesh=model
	var shader:=Shader.new()
	shader.code="""shader_type spatial;
render_mode cull_disabled;
varying vec3 p;
void vertex(){p=VERTEX;}
float h(vec2 x){return fract(sin(dot(x,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 float m=COLOR.a*3.0;
 vec2 q=vec2(p.x+p.z*0.62,p.y+p.z*0.38);
 float broad=n(q*0.58);
 float grit=n(q*24.0);
 float crack=(1.0-smoothstep(0.006,0.024,abs(n(q*1.6)+n(q*5.0)*0.12-0.55)))*smoothstep(0.28,0.66,broad);
 vec3 c=COLOR.rgb*mix(0.63,1.22,broad)*mix(0.77,1.17,grit);
 float stone=1.0-step(1.5,m);
 c*=1.0-crack*0.52*stone;
 c=mix(c,vec3(0.105,0.14,0.065),stone*smoothstep(0.64,0.91,broad)*0.45);
 ALBEDO=c;
 METALLIC=(m>1.5 && m<2.5)?0.55:0.0;
 ROUGHNESS=(m>1.5 && m<2.5)?0.65:0.94;
}"""
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	node.material_override=mat
	parent.add_child(node)
	vertices.clear()
	normals.clear()
	colors.clear()

func _cloud_layer(y: float,size: float,offset: float) -> void:
	var node:=MeshInstance3D.new()
	node.name="DistantCloudSea"
	var plane:=PlaneMesh.new()
	plane.size=Vector2(size,size)
	node.mesh=plane
	node.position=Vector3(0,y,0)
	node.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader:=Shader.new()
	shader.code="""shader_type spatial;
render_mode unshaded, cull_disabled, blend_mix, depth_draw_never;
uniform float phase=0.0;
varying vec3 p;
void vertex(){p=VERTEX;}
float h(vec2 x){return fract(sin(dot(x,vec2(127.1,311.7)))*43758.5453);}
float n(vec2 x){vec2 i=floor(x),f=fract(x);f=f*f*(3.0-2.0*f);return mix(mix(h(i),h(i+vec2(1,0)),f.x),mix(h(i+vec2(0,1)),h(i+vec2(1,1)),f.x),f.y);}
void fragment(){
 vec2 q=p.xz*0.035+vec2(TIME*0.025,phase);
 float f=n(q)*0.55+n(q*2.1)*0.29+n(q*4.3)*0.16;
 float edge=smoothstep(0.28,0.66,f);
 ALBEDO=mix(vec3(0.28,0.35,0.43),vec3(0.68,0.73,0.77),edge);
 ALPHA=smoothstep(0.27,0.62,f)*0.70;
}"""
	var mat:=ShaderMaterial.new()
	mat.shader=shader
	mat.set_shader_parameter("phase",offset)
	node.material_override=mat
	add_child(node)

func make_environment() -> Environment:
	var env:=Environment.new()
	var sky_mat:=ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("#333c55")
	sky_mat.sky_horizon_color=Color("#b5a8a0")
	sky_mat.ground_horizon_color=Color("#8f9ba9")
	sky_mat.ground_bottom_color=Color("#444c61")
	var sky:=Sky.new()
	sky.sky_material=sky_mat
	env.background_mode=Environment.BG_SKY
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#bdc4d0")
	env.ambient_light_energy=0.78
	env.fog_enabled=true
	env.fog_light_color=Color("#9ba6b6")
	env.fog_density=0.0033
	env.fog_height=-9.0
	env.fog_height_density=0.032
	return env

func walk_position(wanted: Vector3,previous: Vector3) -> Vector3:
	var p:=Vector2(previous.x,previous.z).limit_length(WALK_RADIUS)
	var dest:=Vector2(wanted.x,wanted.z).limit_length(WALK_RADIUS)
	var steps:=maxi(1,ceili(p.distance_to(dest)/0.35))
	var step: Vector2=(dest-p)/float(steps)
	for i in range(steps):
		var q: Vector2=p+step
		for obj in obstacles:
			var center:=Vector2(obj.x,obj.z)
			var v:=q-center
			if v.length()<obj.y+0.36:
				q=center+(v.normalized() if v.length()>0.001 else Vector2(0,1))*(obj.y+0.36)
		p=q.limit_length(WALK_RADIUS)
	return Vector3(p.x,wanted.y,p.y)

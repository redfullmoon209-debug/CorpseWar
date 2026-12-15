extends Node3D
# Owner-approved terrain footprint. Geometry and spawn radius locked; materials may be recolored.
const WALK_MESH_PATH := "res://Maps/MainCity/LockedWalkableGround.res"
const COLLISION_PATH := "res://Maps/MainCity/LockedWalkableCollision.res"
const HORIZON_PATH := "res://Maps/MainCity/LockedForbiddenHorizon.res"
const PLAY_LIMIT := 249.0
const SPAWN_RADIUS := 18.0
const PATH_SQUARE = preload("res://AssetUploads/MainCity/RockPath_Square_Wide.gltf")
const PATH_ROUND = preload("res://AssetUploads/MainCity/RockPath_Round_Wide.gltf")
var terrain_material: ShaderMaterial
var stone_meshes: Dictionary = {}
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	var assets: Dictionary = {}
	if ResourceLoader.exists(WALK_MESH_PATH) and ResourceLoader.exists(COLLISION_PATH) and ResourceLoader.exists(HORIZON_PATH):
		assets={"walk":load(WALK_MESH_PATH),"collision":load(COLLISION_PATH),"horizon":load(HORIZON_PATH)}
		set_meta("prebaked_ground",true)
	else:
		# Editor/source checkout fallback; release builds bake before export.
		assets=generate_locked_assets()
		set_meta("prebaked_ground",false)
	var walk:=MeshInstance3D.new()
	walk.name="LockedWalkableGround"
	walk.mesh=assets["walk"]
	walk.set_surface_override_material(0,_mixed_ground_material())
	walk.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(walk)
	var body:=StaticBody3D.new()
	body.name="WalkableCollision"
	walk.add_child(body)
	var collider:=CollisionShape3D.new()
	collider.shape=assets["collision"]
	body.add_child(collider)
	var horizon:=MeshInstance3D.new()
	horizon.name="LockedForbiddenHorizon"
	horizon.mesh=assets["horizon"]
	horizon.set_surface_override_material(0,_mixed_ground_material())
	horizon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(horizon)

func _mixed_ground_material() -> ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://Maps/MainCity/terrain_draft.gdshader")
	mat.set_shader_parameter("japanese_asphalt",preload("res://Maps/JapaneseCity/Textures/asphalt_base.jpg"))
	mat.set_shader_parameter("japanese_orm",preload("res://Maps/JapaneseCity/Textures/asphalt_orm.jpg"))
	return mat

func generate_locked_assets() -> Dictionary:
	terrain_material=_mixed_ground_material()
	var ground:=SurfaceTool.new()
	ground.begin(Mesh.PRIMITIVE_TRIANGLES)
	ground.set_material(terrain_material)
	for z in range(-250,250,50):
		for x in range(-250,250,50):
			ground.append_from(_tile_mesh(float(x),float(z),50.0,2.0),0,Transform3D.IDENTITY)
	var walk:=ground.commit()
	# The original continuous terrain alone is the walking collider; stone relief
	# stays decorative, exactly as in the approved draft.
	var collision:=walk.create_trimesh_shape()
	var stones:=SurfaceTool.new()
	stones.begin(Mesh.PRIMITIVE_TRIANGLES)
	stone_meshes[0]=_extract_mesh(PATH_SQUARE)
	stone_meshes[1]=_extract_mesh(PATH_ROUND)
	var source: Mesh=stone_meshes[0]
	stones.set_material(source.surface_get_material(0))
	_build_paths(stones)
	stones.commit(walk)
	var backdrop:=SurfaceTool.new()
	backdrop.begin(Mesh.PRIMITIVE_TRIANGLES)
	backdrop.set_material(terrain_material)
	for z in range(-750,750,250):
		for x in range(-750,750,250):
			if x>=-250 and x<250 and z>=-250 and z<250:
				continue
			backdrop.append_from(_tile_mesh(float(x),float(z),250.0,10.0,true),0,Transform3D.IDENTITY)
	return {"walk":walk,"collision":collision,"horizon":backdrop.commit()}

func city_radius(x: float,z: float) -> float:
	# An expanded west lobe accommodates a market twice the other districts.
	var angle := atan2(z,x)
	var west := pow(maxf(0.0,-cos(angle)),4.0)
	return 72.0+31.0*west+3.0*sin(angle*3.0)+2.0*cos(angle*5.0)

func is_city(x: float,z: float) -> bool:
	return Vector2(x,z).length() <= city_radius(x,z)

func _raw_height(x: float,z: float) -> float:
	var radius := Vector2(x,z).length()
	var edge := city_radius(x,z)
	if radius <= 20.0:
		return 0.0
	if radius <= 39.0:
		return 3.0*smoothstep(20.0,39.0,radius)
	if radius <= edge:
		return 3.0
	var blend := smoothstep(edge,edge+24.0,radius)
	var hill := 3.0+4.0*sin(x*0.026)*cos(z*0.031)+2.2*sin((x+z)*0.049)+1.6*cos((x-z)*0.061)
	var road := minf(absf(x),absf(z))
	hill=lerpf(3.0,hill,smoothstep(4.0,17.0,road))
	var outer := smoothstep(222.0,340.0,maxf(absf(x),absf(z)))
	var mountain := 26.0+22.0*sin(x*0.012+z*0.006)+24.0*cos(z*0.010-x*0.008)+18.0*sin((x+z)*0.018)
	return lerpf(3.0,hill,blend)+outer*maxf(10.0,42.0+mountain)

func floor_y(x: float,z: float) -> float:
	# Match the two triangles of each 2 m grid cell exactly.
	var gx:=floorf(x/2.0)*2.0
	var gz:=floorf(z/2.0)*2.0
	var u: float=(x-gx)*0.5
	var v: float=(z-gz)*0.5
	var a:=_raw_height(gx,gz)
	var b:=_raw_height(gx+2.0,gz)
	var c:=_raw_height(gx,gz+2.0)
	var d:=_raw_height(gx+2.0,gz+2.0)
	if u+v<=1.0:
		return a+(b-a)*u+(c-a)*v
	return d+(c-d)*(1.0-u)+(b-d)*(1.0-v)

func spawn_point() -> Vector3:
	var angle := rng.randf_range(0.0,TAU)
	var radius := sqrt(rng.randf())*SPAWN_RADIUS
	var x := cos(angle)*radius
	var z := sin(angle)*radius
	return Vector3(x,floor_y(x,z),z)

func walk_position(wanted: Vector3,_previous: Vector3,jump_height: float=0.0) -> Vector3:
	var x := clampf(wanted.x,-PLAY_LIMIT,PLAY_LIMIT)
	var z := clampf(wanted.z,-PLAY_LIMIT,PLAY_LIMIT)
	return Vector3(x,floor_y(x,z)+maxf(0.0,jump_height),z)

func ground_ray(origin: Vector3,direction: Vector3) -> Variant:
	var prev := origin
	for i in range(1,501):
		var p := origin+direction*float(i)
		if absf(p.x)>250.0 or absf(p.z)>250.0:
			return null
		if p.y<=floor_y(p.x,p.z):
			for j in range(9):
				var mid := (prev+p)*0.5
				if mid.y>floor_y(mid.x,mid.z):
					prev=mid
				else:
					p=mid
			p.y=floor_y(p.x,p.z)
			return p
		prev=p
	return null

func camera_end(origin: Vector3,desired: Vector3) -> Vector3:
	for i in range(1,41):
		var f:=float(i)/40.0
		var p:=origin.lerp(desired,f)
		if p.y<floor_y(p.x,p.z)+0.32:
			return origin.lerp(desired,maxf(0.03,f-0.04))
	return desired

func make_environment() -> Environment:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.sky_top_color=Color("#29343e")
	sky_mat.sky_horizon_color=Color("#7a8589")
	sky_mat.ground_horizon_color=Color("#555e5c")
	sky_mat.ground_bottom_color=Color("#2a3331")
	sky_mat.sun_angle_max=0.0
	var sky := Sky.new()
	sky.sky_material=sky_mat
	env.background_mode=Environment.BG_SKY
	env.sky=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("#b8c7ce")
	env.ambient_light_energy=0.82
	env.fog_enabled=true
	env.fog_light_color=Color("#68777b")
	env.fog_density=0.0038
	env.fog_height=1.0
	env.fog_height_density=0.012
	return env

func _ground_color(x: float,z: float) -> Color:
	var radius := Vector2(x,z).length()
	var road := minf(absf(x),absf(z))
	var city := 1.0-smoothstep(city_radius(x,z)-3.0,city_radius(x,z)+3.0,radius)
	var dirt := Color("#525c42").lerp(Color("#383c31"),0.5+0.5*sin(x*0.081)*cos(z*0.097))
	var paving := Color("#77776d").lerp(Color("#959488"),0.5+0.5*sin(x*0.13)*sin(z*0.12))
	if radius<20.0:
		paving=Color("#99978b")
	var c:=dirt.lerp(paving,city)
	c=c.lerp(Color("#837b68"),(1.0-smoothstep(3.5,6.5,road))*(1.0-city)*0.8)
	return c

func _tile_mesh(x0: float,z0: float,size: float,step: float,far: bool=false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(terrain_material)
	var n:=roundi(size/step)
	for iz in range(n):
		for ix in range(n):
			var x:=x0+float(ix)*step
			var z:=z0+float(iz)*step
			var points: Array[Vector2]=[Vector2(x,z),Vector2(x+step,z),Vector2(x,z+step),Vector2(x+step,z),Vector2(x+step,z+step),Vector2(x,z+step)]
			for p in points:
				st.set_color(_ground_color(p.x,p.y) if not far else Color("#394642").lerp(Color("#59635c"),0.5+0.5*sin(p.x*0.028)*cos(p.y*0.026)))
				st.add_vertex(Vector3(p.x,_raw_height(p.x,p.y),p.y))
	st.index()
	st.generate_normals()
	return st.commit()

func _extract_mesh(scene: PackedScene) -> Mesh:
	var sample := scene.instantiate()
	var m: Mesh = null
	if sample is MeshInstance3D:
		m=sample.mesh
	else:
		var nodes := sample.find_children("*","MeshInstance3D",true,false)
		if not nodes.is_empty():
			m=(nodes[0] as MeshInstance3D).mesh
	sample.free()
	return m

func _path(stones: SurfaceTool,kind: int,x: float,z: float,angle: float,scale_size: float) -> void:
	var mesh: Mesh=stone_meshes.get(kind)
	var normal:=Vector3(floor_y(x-0.8,z)-floor_y(x+0.8,z),1.6,floor_y(x,z-0.8)-floor_y(x,z+0.8)).normalized()
	var forward:=Vector3(sin(angle),0,cos(angle))
	var right:=normal.cross(forward).normalized()
	forward=right.cross(normal).normalized()
	var placement:=Transform3D(Basis(right*scale_size,normal*0.28,forward*scale_size),Vector3(x,floor_y(x,z)+0.016,z))
	stones.append_from(mesh,0,placement)

func _build_paths(stones: SurfaceTool) -> void:
	# Approved original tile placements, merged into one textured surface.
	for i in range(40):
		var a:=TAU*float(i)/40.0
		_path(stones,1,cos(a)*17.0,sin(a)*17.0,-a,1.42)
	for dir in [Vector2(0,-1),Vector2(1,0),Vector2(-1,0),Vector2(0,1)]:
		var direction: Vector2=dir
		var side:=Vector2(-direction.y,direction.x)
		for i in range(18):
			var p:=direction*(21.0+float(i)*3.1)
			for lane in [-1.0,1.0]:
				var q:=p+side*float(lane)*1.5
				_path(stones,0,q.x,q.y,atan2(direction.x,direction.y),1.5)
	# West market perimeter, wider than the remaining three reserved pads.
	for iz in range(-5,6):
		for ix in [-1,1]:
			_path(stones,0,-65.0+float(ix)*16.0,float(iz)*3.1,0.0,1.5)

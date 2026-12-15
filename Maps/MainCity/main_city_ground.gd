extends Node3D
# Owner-approved terrain footprint. Geometry and spawn radius locked; materials may be recolored.
const STREAM = preload("res://Maps/MainCity/world_streamer.gd")
const TILE_DIR := "res://Maps/MainCity/StreamTiles"
const HORIZON_PATH := "res://Maps/MainCity/LockedForbiddenHorizon.res"
const PLAY_LIMIT := 249.0
const SPAWN_RADIUS := 18.0
const PATH_SQUARE = preload("res://AssetUploads/MainCity/RockPath_Square_Wide.gltf")
const PATH_ROUND = preload("res://AssetUploads/MainCity/RockPath_Round_Wide.gltf")
var terrain_material: ShaderMaterial
var stone_meshes: Dictionary = {}
var rng := RandomNumberGenerator.new()
var streamer: Node3D
var path_filter:=Vector2i(-1,-1)
var path_count:=0

func _ready() -> void:
	rng.randomize()
	terrain_material=_mixed_ground_material()
	streamer=STREAM.new()
	streamer.name="StreamedWalkableGround"
	streamer.source=self
	add_child(streamer)
	var horizon:=MeshInstance3D.new()
	horizon.name="LockedForbiddenHorizon"
	horizon.mesh=ResourceLoader.load(HORIZON_PATH) if ResourceLoader.exists(HORIZON_PATH) else generate_horizon()
	horizon.set_surface_override_material(0,terrain_material)
	horizon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(horizon)
	set_meta("prebaked_ground",ResourceLoader.exists(tile_path(Vector2i(5,5))) and ResourceLoader.exists(HORIZON_PATH))

func _mixed_ground_material() -> ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://Maps/MainCity/terrain_draft.gdshader")
	mat.set_shader_parameter("japanese_asphalt",preload("res://Maps/JapaneseCity/Textures/asphalt_base.jpg"))
	mat.set_shader_parameter("japanese_orm",preload("res://Maps/JapaneseCity/Textures/asphalt_orm.jpg"))
	return mat

func chunk_id(pos: Vector3) -> Vector2i:
	return Vector2i(clampi(floori((pos.x+250.0)/50.0),0,9),clampi(floori((pos.z+250.0)/50.0),0,9))

func tile_path(id: Vector2i) -> String:
	return "%s/tile_%d_%d.res"%[TILE_DIR,id.x,id.y]

func collision_path(id: Vector2i) -> String:
	return "%s/collision_%d_%d.res"%[TILE_DIR,id.x,id.y]

func generate_stream_tile(id: Vector2i) -> Dictionary:
	if terrain_material==null:
		terrain_material=_mixed_ground_material()
	var x: float=-250.0+float(id.x)*50.0
	var z: float=-250.0+float(id.y)*50.0
	var mesh:=_tile_mesh(x,z,50.0,2.0)
	var collision:=mesh.create_trimesh_shape()
	if stone_meshes.is_empty():
		stone_meshes[0]=_extract_mesh(PATH_SQUARE)
		stone_meshes[1]=_extract_mesh(PATH_ROUND)
	var stones:=SurfaceTool.new()
	stones.begin(Mesh.PRIMITIVE_TRIANGLES)
	var source: Mesh=stone_meshes[0]
	stones.set_material(source.surface_get_material(0))
	path_filter=id
	path_count=0
	_build_paths(stones)
	path_filter=Vector2i(-1,-1)
	if path_count>0:
		stones.commit(mesh)
	return {"mesh":mesh,"collision":collision}

func load_stream_tile(id: Vector2i) -> Dictionary:
	# Ignore the resource cache for the individual tile, so unloading really releases it.
	if ResourceLoader.exists(tile_path(id)) and ResourceLoader.exists(collision_path(id)):
		var mesh:=ResourceLoader.load(tile_path(id),"ArrayMesh",ResourceLoader.CACHE_MODE_IGNORE) as ArrayMesh
		var shape:=ResourceLoader.load(collision_path(id),"ConcavePolygonShape3D",ResourceLoader.CACHE_MODE_IGNORE) as ConcavePolygonShape3D
		if mesh!=null and shape!=null:
			return {"mesh":mesh,"collision":shape}
	return generate_stream_tile(id)

func generate_horizon() -> ArrayMesh:
	if terrain_material==null:
		terrain_material=_mixed_ground_material()
	var backdrop:=SurfaceTool.new()
	backdrop.begin(Mesh.PRIMITIVE_TRIANGLES)
	backdrop.set_material(terrain_material)
	for z in range(-750,750,250):
		for x in range(-750,750,250):
			if x>=-250 and x<250 and z>=-250 and z<250:
				continue
			backdrop.append_from(_tile_mesh(float(x),float(z),250.0,10.0,true),0,Transform3D.IDENTITY)
	return backdrop.commit()

func _lod_vertex(st: SurfaceTool,p: Vector2) -> void:
	st.set_color(_ground_color(p.x,p.y))
	st.add_vertex(Vector3(p.x,_raw_height(p.x,p.y),p.y))

func generate_proxy(id: Vector2i) -> ArrayMesh:
	# 10m interior cells; 2m outer edges share the exact detailed tile boundary.
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_material(terrain_material)
	var ox: float=-250.0+float(id.x)*50.0
	var oz: float=-250.0+float(id.y)*50.0
	for iz in range(5):
		for ix in range(5):
			var x: float=ox+float(ix)*10.0
			var z: float=oz+float(iz)*10.0
			var corners: Array[Vector2]=[Vector2(x,z),Vector2(x+10,z),Vector2(x+10,z+10),Vector2(x,z+10)]
			var rim: Array[Vector2]=[]
			for k in range(4):
				var detail: bool=(k==0 and iz==0) or (k==1 and ix==4) or (k==2 and iz==4) or (k==3 and ix==0)
				var steps:=5 if detail else 1
				for j in range(steps):
					rim.append(corners[k].lerp(corners[(k+1)%4],float(j)/float(steps)))
			var mid:=Vector2(x+5,z+5)
			for k in range(rim.size()):
				_lod_vertex(st,mid)
				_lod_vertex(st,rim[k])
				_lod_vertex(st,rim[(k+1)%rim.size()])
	st.index()
	st.generate_normals()
	return st.commit()

func stream_at(pos: Vector3) -> void:
	if is_instance_valid(streamer):
		streamer.update_position(pos)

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
	var spawn:=Vector3(x,floor_y(x,z),z)
	if is_instance_valid(streamer):
		streamer.prime(spawn)
	return spawn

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
	if path_filter.x>=0 and chunk_id(Vector3(x,0,z))!=path_filter:
		return
	path_count+=1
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

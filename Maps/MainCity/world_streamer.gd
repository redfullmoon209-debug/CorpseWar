extends Node3D
# Generic 50m grid streamer. Source supplies chunk id, detail resources and cheap proxies.
# Web export has threads disabled: keep one warm/load job per game frame, not background threads.
var source: Node3D
var center:=Vector2i(-99,-99)
var live: Dictionary={}
var warm: Dictionary={}
var proxies: Dictionary={}
var pending: Array[Vector2i]=[]
const DETAIL_RADIUS:=1
const WARM_RADIUS:=2
const GRID:=10

func _ready() -> void:
	for z in range(GRID):
		for x in range(GRID):
			var id:=Vector2i(x,z)
			var n:=MeshInstance3D.new()
			n.name="FarTile_%d_%d"%[x,z]
			n.mesh=source.call("generate_proxy",id)
			n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(n)
			proxies[id]=n

func _range(id: Vector2i) -> int:
	return maxi(absi(id.x-center.x),absi(id.y-center.y))

func _square(radius: int) -> Array[Vector2i]:
	var out: Array[Vector2i]=[]
	for z in range(maxi(0,center.y-radius),mini(GRID,center.y+radius+1)):
		for x in range(maxi(0,center.x-radius),mini(GRID,center.x+radius+1)):
			out.append(Vector2i(x,z))
	out.sort_custom(func(a: Vector2i,b: Vector2i): return a.distance_squared_to(center)<b.distance_squared_to(center))
	return out

func _load(id: Vector2i) -> void:
	if not warm.has(id):
		warm[id]=source.call("load_stream_tile",id)

func _activate(id: Vector2i) -> void:
	if live.has(id):
		return
	_load(id)
	var data: Dictionary=warm[id]
	var n:=MeshInstance3D.new()
	n.name="DetailTile_%d_%d"%[id.x,id.y]
	n.mesh=data["mesh"]
	n.set_surface_override_material(0,source.get("terrain_material"))
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	var body:=StaticBody3D.new()
	body.name="WalkableCollision"
	n.add_child(body)
	var col:=CollisionShape3D.new()
	col.shape=data["collision"]
	body.add_child(col)
	live[id]=n
	proxies[id].hide()

func _recenter(id: Vector2i) -> void:
	center=id
	for key in live.keys():
		if _range(key)>DETAIL_RADIUS:
			var node: Node=live[key]
			remove_child(node)
			node.queue_free()
			live.erase(key)
			proxies[key].show()
	for key in warm.keys():
		if _range(key)>WARM_RADIUS:
			warm.erase(key)
	pending.clear()
	for key in _square(WARM_RADIUS):
		if _range(key)<=DETAIL_RADIUS:
			if warm.has(key):
				_activate(key)
			else:
				pending.append(key)
		elif not warm.has(key):
			pending.append(key)

func prime(pos: Vector3) -> void:
	# Spawn/teleport: ensure the destination and adjacent tiles before play.
	var id: Vector2i=source.call("chunk_id",pos)
	_recenter(id)
	for key in _square(DETAIL_RADIUS):
		_activate(key)
	for key in pending.duplicate():
		if live.has(key):
			pending.erase(key)

func update_position(pos: Vector3) -> void:
	var id: Vector2i=source.call("chunk_id",pos)
	if id!=center:
		if maxi(absi(id.x-center.x),absi(id.y-center.y))>1:
			prime(pos)
		else:
			_recenter(id)
	# Never leave the player on a proxy, even on a rapid movement.
	_activate(id)
	pending.erase(id)
	if not pending.is_empty():
		var key: Vector2i=pending.pop_front()
		_load(key)
		if _range(key)<=DETAIL_RADIUS:
			_activate(key)

func counts() -> Dictionary:
	return {"live":live.size(),"warm":warm.size(),"proxies":proxies.size(),"pending":pending.size()}

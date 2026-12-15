extends Node3D
# GM-only stationary combat targets. Original GLB materials and rig are preserved.
const PATHS = [
	"res://CorpseWar_Bosses_Optimized/Boss_Poison_Optimized.glb",
	"res://CorpseWar_Bosses_Optimized/Boss_Lava_Optimized.glb",
	"res://CorpseWar_Bosses_Optimized/Boss_Winged_Optimized.glb"]
const COLORS = [Color("#82ff27"),Color("#ff5e19"),Color("#b28aff")]
const HEIGHTS = [4.5,5.1,5.8]
var kind:=0
var pivot: Node3D
var model: Node3D
var clip: AnimationPlayer
var attack_clip: StringName
var idle_clip: StringName
var rig: Skeleton3D
var bone_rest: Dictionary={}
var elapsed:=0.0
var timer:=0.0
var cooldown:=1.8
var fired:=false
var ready_model:=false
var target_height:=4.5

static func model_bounds(root: Node3D) -> AABB:
	var result:=AABB()
	var found:=false
	var inverse:=root.global_transform.affine_inverse()
	for child in root.find_children("*","MeshInstance3D",true,false):
		var mi:=child as MeshInstance3D
		if mi.mesh==null:
			continue
		var box: AABB=(inverse*mi.global_transform)*mi.get_aabb()
		result=box if not found else result.merge(box)
		found=true
	return result

static func red_sword() -> Node3D:
	var packed:=load("res://ดาบแดง.glb") as PackedScene
	if packed==null:
		return null
	var holder:=Node3D.new()
	holder.name="UploadedRedSword"
	var prop:=packed.instantiate() as Node3D
	if prop==null:
		holder.free()
		return null
	holder.add_child(prop)
	return holder

static func fit_sword(holder: Node3D) -> void:
	var prop:=holder.get_child(0) as Node3D
	var box:=model_bounds(holder)
	var length:=maxf(box.size.x,maxf(box.size.y,box.size.z))
	if length<0.0001:
		return
	# Align the longest dimension to +Z, matching the existing weapon grip convention.
	var axis:=Vector3.RIGHT if box.size.x>=maxf(box.size.y,box.size.z) else (Vector3.UP if box.size.y>=box.size.z else Vector3.BACK)
	var grip:=box.get_center()-axis*length*0.34
	var rotation_basis:=Basis(Quaternion(axis,Vector3.BACK))
	var factor:=1.65/length
	var original:=prop.transform
	prop.transform=Transform3D(rotation_basis.scaled(Vector3.ONE*factor),-(rotation_basis*grip)*factor)*original

func setup(id: int) -> bool:
	kind=id
	target_height=float(HEIGHTS[kind])
	cooldown=1.3+float(kind)*0.6
	var packed:=load(PATHS[kind]) as PackedScene
	if packed==null:
		return false
	pivot=Node3D.new()
	pivot.name="AttackPose"
	add_child(pivot)
	var asset:=Node3D.new()
	asset.name="NormalizedModel"
	pivot.add_child(asset)
	model=packed.instantiate() as Node3D
	if model==null:
		return false
	asset.add_child(model)
	var bounds:=model_bounds(asset)
	if bounds.size.y<0.0001:
		return false
	var factor: float=target_height/bounds.size.y
	asset.scale=Vector3.ONE*factor
	asset.position=Vector3(-bounds.get_center().x,-bounds.position.y,-bounds.get_center().z)*factor
	for node in model.find_children("*","AnimationPlayer",true,false):
		var candidate:=node as AnimationPlayer
		for name_value in candidate.get_animation_list():
			var key:=str(name_value).to_lower()
			if "attack" in key or "strike" in key or "slash" in key or "combat" in key:
				clip=candidate
				attack_clip=name_value
				break
		if clip!=null:
			break
	if clip!=null:
		for name_value in clip.get_animation_list():
			if "idle" in str(name_value).to_lower():
				idle_clip=name_value
				clip.play(idle_clip)
				break
	else:
		var rigs:=model.find_children("*","Skeleton3D",true,false)
		if not rigs.is_empty():
			rig=rigs[0] as Skeleton3D
			for i in range(rig.get_bone_count()):
				var key:=str(rig.get_bone_name(i)).to_lower()
				if "bone_armup_" in key or "bone_ar_wing_01_" in key or "bone_body02_" in key:
					bone_rest[i]=rig.get_bone_pose_rotation(i)
	ready_model=true
	return true

func _pose(amount: float,wind: float) -> void:
	if not ready_model or clip!=null:
		return
	var wave:=sin(elapsed*2.2)
	pivot.position=Vector3(0,0.055*wave+amount*(0.55 if kind==2 else 0.18),amount*0.48)
	pivot.rotation=Vector3(-0.17*wind+0.30*amount,0.0,0.055*wave+amount*0.13*(1 if kind==0 else -1))
	pivot.scale=Vector3(1.0+0.065*amount,1.0-0.08*amount+0.025*wave,1.0+0.065*amount)
	if is_instance_valid(rig):
		for i in bone_rest:
			var key:=str(rig.get_bone_name(int(i))).to_lower()
			var side: float=-1.0 if "_l_" in key else 1.0
			var angle: float=(0.12*wave+0.40*wind-0.65*amount)*side if "wing" in key else (0.44*wind-0.72*amount)*side if "armup" in key else 0.18*amount
			var base: Quaternion=bone_rest[i]
			rig.set_bone_pose_rotation(int(i),base*Quaternion(Vector3.FORWARD if "wing" in key else Vector3.RIGHT,angle))
		rig.force_update_all_bone_transforms()

func step_attack(delta: float,player_pos: Vector3) -> bool:
	# Return true once at impact; the game decides whether the player is in range.
	if not ready_model:
		return false
	elapsed+=delta
	var offset:=player_pos-global_position
	offset.y=0.0
	var near:=offset.length()<=9.0
	var impact:=false
	if timer<=0.0:
		_pose(0.0,0.0)
		cooldown=maxf(0.0,cooldown-delta)
		if near:
			rotation.y=atan2(offset.x,offset.z)
		if near and cooldown<=0.0:
			timer=1.8
			fired=false
			if clip!=null:
				clip.play(attack_clip)
			_warning()
		return false
	timer=maxf(0.0,timer-delta)
	var t:=1.8-timer
	var wind:=sin(clampf(t/0.85,0.0,1.0)*PI*0.5) if t<0.85 else 0.0
	var amount:=sin(clampf((t-0.85)/0.95,0.0,1.0)*PI)
	_pose(amount,wind)
	if t>=1.03 and not fired:
		fired=true
		_burst()
		impact=true
	if timer<=0.0:
		cooldown=2.5+float(kind)*0.35
		_pose(0.0,0.0)
		if clip!=null and not idle_clip.is_empty():
			clip.play(idle_clip)
	return impact

func _glow(color: Color,alpha: float=1.0) -> StandardMaterial3D:
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=Color(color.r,color.g,color.b,alpha)
	mat.emission_enabled=true
	mat.emission=color
	mat.emission_energy_multiplier=2.0
	if alpha<1.0:
		mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	return mat

func _ring(radius: float,y: float,color: Color,alpha: float) -> MeshInstance3D:
	var n:=MeshInstance3D.new()
	var mesh:=TorusMesh.new()
	mesh.inner_radius=radius-0.12
	mesh.outer_radius=radius
	mesh.rings=40
	mesh.ring_segments=6
	n.mesh=mesh
	n.material_override=_glow(color,alpha)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(n)
	n.position.y=y
	return n

func _warning() -> void:
	var n:=_ring(5.0,0.07,COLORS[kind],0.48)
	var tween:=n.create_tween()
	tween.tween_interval(1.03)
	tween.tween_callback(n.queue_free)

func _burst() -> void:
	var color: Color=COLORS[kind]
	var wave:=_ring(1.2,0.15,color,0.8)
	var motion:=wave.create_tween()
	motion.tween_property(wave,"scale",Vector3(4.15,1,4.15),0.40)
	motion.tween_callback(wave.queue_free)
	var light:=OmniLight3D.new()
	light.light_color=color
	light.light_energy=3.0
	light.omni_range=9.0
	add_child(light)
	light.position=Vector3(0,1.7,0)
	var flash:=light.create_tween()
	flash.tween_property(light,"light_energy",0.0,0.55)
	flash.tween_callback(light.queue_free)
	# Poison: low spores; lava: upward erupting shards; winged: higher arc.
	var mat:=_glow(color,0.85)
	for i in range(12):
		var angle:=TAU*float(i)/12.0
		var p:=Vector3(cos(angle),0,sin(angle))
		var shard:=MeshInstance3D.new()
		var shape:=SphereMesh.new()
		shape.radius=0.12
		shape.height=0.24
		shape.radial_segments=8
		shape.rings=4
		shard.mesh=shape
		shard.material_override=mat
		shard.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(shard)
		shard.position=p*0.8+Vector3.UP*(0.4 if kind==0 else 1.1)
		shard.scale=Vector3(1,2.5 if kind==1 else 1,1)
		var flight:=shard.create_tween()
		flight.tween_property(shard,"position",p*4.6+Vector3.UP*(0.5 if kind==0 else 2.4 if kind==1 else 3.5),0.46)
		flight.tween_property(shard,"scale",Vector3.ZERO,0.18)
		flight.tween_callback(shard.queue_free)

extends RefCounted
## Targets are offsets from the shoulder in units of the performer's arm length.
## Side, lift and reach are authored in character space, then solved against the live rig.
const ACTIONS = ["opening","heavy","signature","travel","sweep","finish","break"]
var remaining := 0.0
var duration := 0.0
var action := ""
var job := 0
var branch := 0
var parity := 0

func begin(profession:int,path:int,record:Dictionary,span:float):
	job=profession
	branch=maxi(0,path)
	duration=maxf(.08,span)
	remaining=duration
	parity=1-parity
	var id:=int(record.get("id",-1))
	action="basic"
	if id>=3 and id<=107 and str(record.get("role","")) in ["target","aoe"]:
		action=ACTIONS[(id-3)%14] if (id-3)%14<7 else "basic"
	if str(record.get("role","")).begins_with("buff"):
		action="break" if str(record.get("support_key",""))=="BOSS BREAK" else "signal"

var actor:Node3D
var rig:Skeleton3D
var bones:Dictionary

func bind(model:Node3D,skeleton:Skeleton3D,mapping:Dictionary):
	actor=model
	rig=skeleton
	bones=mapping
	remaining=0.0

func aim(parent:String,child:String,direction:Vector3):
	var i:=int(bones[parent])
	var pose:=rig.get_bone_global_pose(i)
	var src:=rig.get_bone_global_pose(bones[child]).origin-pose.origin
	var dst:=rig.global_transform.basis.inverse()*(actor.global_transform.basis*direction)
	if minf(src.length_squared(),dst.length_squared())<.00000001:
		return
	var orientation:=pose.basis.orthonormalized().get_rotation_quaternion()
	var turn:=Quaternion(src.normalized(),dst.normalized())
	rig.set_bone_pose_rotation(i,(rig.get_bone_pose_rotation(i)*orientation.inverse()*turn*orientation).normalized())

func joint(idx:int)->Vector3:
	return actor.to_local(rig.to_global(rig.get_bone_global_pose(idx).origin))

func solve_arm(side:String,offset:Vector3,pole:Vector3,weight:float,absolute:bool=false):
	var names:Array=[side+"Arm",side+"ForeArm",side+"Hand"]
	for key in names:
		if not bones.has(key):
			return
	var a:=joint(bones[names[0]])
	var b:=joint(bones[names[1]])
	var c:=joint(bones[names[2]])
	var upper:=a.distance_to(b)
	var lower:=b.distance_to(c)
	if minf(upper,lower)<.0001:
		return
	var target:=c.lerp(offset if absolute else a+offset*(upper+lower),weight)
	var axis:=a.direction_to(target)
	var reach:=clampf(a.distance_to(target),absf(upper-lower)+.00001,(upper+lower)*.985)
	var along:=(upper*upper-lower*lower+reach*reach)/(2.0*reach)
	var plane:=pole-axis*pole.dot(axis)
	var elbow:=axis*along+plane.normalized()*sqrt(maxf(0.0,upper*upper-along*along))
	aim(names[0],names[1],elbow)
	aim(names[1],names[2],axis*reach-elbow)

func apply(delta:float):
	if remaining<=0:
		return
	if not is_instance_valid(actor) or not is_instance_valid(rig):
		remaining=0
		return
	remaining=maxf(0,remaining-delta)
	var phase:=1.0-remaining/duration
	if not bones.has("RightArm") or not bones.has("LeftArm"):
		return
	var sign_x:=signf(joint(bones["RightArm"]).x-joint(bones["LeftArm"]).x)
	if is_zero_approx(sign_x):
		sign_x=1
	var guard:=Vector3(.13,-.30,.53)
	var cock:=Vector3(.56,.22,.04)
	var impact:=Vector3(-.38,-.08,.86)
	var tip_a:=Vector3(.58,.75,-.16)
	var tip_b:=Vector3(-.67,.04,.80)
	var brace:=job==2 or (branch==0 and job in [1,4])
	var overhead:=action in ["heavy","finish","break"]
	var wide:=action in ["sweep","signature"]
	var power:=1.0 if overhead or wide else .74
	if job==1:
		if overhead:
			cock=Vector3(.27,.67,.13)
			impact=Vector3(-.13,-.42,.80)
			tip_a=Vector3(.18,.83,-.56)
			tip_b=Vector3(-.27,-.45,.86)
		elif wide:
			cock=Vector3(.85,.03,-.10)
			impact=Vector3(-.68,.04,.62)
		elif branch==1 or action=="travel":
			cock=Vector3(.32,-.22,.16)
			impact=Vector3(-.08,-.02,.95)
			tip_b=Vector3(-.06,.02,1.0)
	elif job==2:
		guard=Vector3(-.12,-.22,.42)
		cock=Vector3(-.12,-.07,.42)
		impact=Vector3(-.12,.00 if branch==0 else -.055,.33)
		tip_a=Vector3(.13 if wide else 0,.09 if branch==0 else 0,1)
		tip_b=Vector3(-.15 if wide else 0,.23*power if branch==0 else .065*power,1)
	elif job==3:
		cock=Vector3(.42,.29,.19) if branch==0 else Vector3(.20,-.12,.28)
		impact=Vector3(-.27,.28 if wide else .04,.78)
		tip_a=Vector3(.15,.95,-.16)
		tip_b=Vector3(-.37,.58,.72) if branch==0 else Vector3(-.03,.16,.98)
	elif job==4 and branch==0:
		cock=Vector3(.37,.64,.11)
		impact=Vector3(-.32,-.50,.70)
		if wide:
			cock=Vector3(.75,.12,-.05)
			impact=Vector3(-.59,-.08,.63)
		tip_a=Vector3(.23,.81,-.54)
		tip_b=Vector3(-.32,-.60,.75) if not wide else Vector3(-.77,.05,.62)
	else:
		guard=Vector3(-.15,-.07,.39)
		cock=Vector3(.28,-.39,.14)
		impact=Vector3(-.11,.04 if not overhead else .31,.91)
		tip_a=Vector3(0,.38,.75)
		tip_b=Vector3(0,.08,1)
	if action=="signal":
		cock=Vector3(-.24,-.15,.30)
		impact=Vector3(.45,.57,.37)
		brace=false
	var dual:=branch==1 and job in [1,4]
	var alternate:=dual and parity==0 and action!="signal"
	var active_side:="Left" if alternate else "Right"
	var idle_side:="Right" if alternate else "Left"
	var handed:=-sign_x if alternate else sign_x
	if action=="break":
		tip_b.y-=.24
		impact.y-=.16
	elif action=="finish":
		cock.y+=.16
	elif action=="sweep":
		cock.x+=.18
		impact.x-=.19
	elif action=="travel":
		cock.z+=.20
		impact.z+=.11
	var hit:=smoothstep(.10,.42,phase)
	var recover:=smoothstep(.52,1.0,phase)
	var weight:=maxf(.42,smoothstep(0,.12,phase))*(1.0-recover)
	# Turn the chest into the strike with a smaller follow-through on precision shots.
	if bones.has("Spine2"):
		var spine:=int(bones.Spine2)
		var base:=rig.get_bone_global_pose(spine).basis.orthonormalized()
		var twist_axis:=base.inverse()*(rig.global_transform.basis.inverse()*actor.global_transform.basis.y)
		var wind:=.09 if job==2 else (.31 if wide else .20)
		var twist:=lerpf(-wind,wind*1.15,hit)*handed*weight
		rig.set_bone_pose_rotation(spine,(rig.get_bone_pose_rotation(spine)*Quaternion(twist_axis.normalized(),twist)).normalized())
	var swing:=cock.lerp(impact,hit).lerp(guard,recover)
	swing.x*=handed
	solve_arm(active_side,swing,Vector3(handed,-.8,-.25),weight)
	var axis:=tip_a.lerp(tip_b,hit).normalized()
	axis.x*=handed
	var lead_hand:=joint(bones[active_side+"Hand"])
	var off:=Vector3(-.16,-.19,.48)
	if job==3:
		off=Vector3(-.42,.35,.47).lerp(Vector3(-.12,.09,.73),hit)
	if dual and action in ["signature","sweep","finish"]:
		off=guard.lerp(impact,sin(PI*clampf((phase-.29)/.68,0,1)))
	off.x*=-handed
	if brace:
		var grip_distance:=.27 if job==2 else -.15
		var grip:=lead_hand+axis*grip_distance
		solve_arm(idle_side,grip,Vector3(-handed,-.9,-.20),weight,true)
	else:
		solve_arm(idle_side,off,Vector3(-handed,-.72,-.18),weight)
	for i in range(2):
		var socket=rig.get_node_or_null("ImportedWeaponSocket"+str(i))
		if not socket or not socket.get_child_count():
			continue
		var prop:=socket.get_child(0) as Node3D
		var dir:=axis if ((i==1)==alternate) else Vector3(-handed*.25,.56,.64)
		var world_dir:Vector3=actor.global_transform.basis*dir
		# BoneAttachment3D consumes skeleton changes at the end of the frame.
		# Use the freshly solved hand for this frame's orientation.
		var hand_key:="RightHand" if i==0 else "LeftHand"
		var hand_basis:=rig.global_transform.basis*rig.get_bone_global_pose(int(bones[hand_key])).basis
		var local_dir:Vector3=hand_basis.inverse()*world_dir
		var up:Vector3=hand_basis.inverse()*actor.global_transform.basis.y
		if absf(local_dir.normalized().dot(up.normalized()))<.995:
			prop.quaternion=Quaternion.IDENTITY.slerp(Basis.looking_at(local_dir,up,true).get_rotation_quaternion(),weight)

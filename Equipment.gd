extends Node3D
# Supply sex before adding this character to the tree.
@export_enum("Male","Female") var sex: String = "Male"
@export_enum("Striker","Ranger","Catalyst","Specialist") var profession: String = "Striker"
@export_range(1,10) var tier: int = 1
@export var masked: bool = true
const ROOT = "res://"
const SLOTS = [["Chest","Shoulders"], ["Gloves"], ["Lower","Girdle"], ["Boots","Knees","Cuffs"], []]
static var pooled := {}
var rig: Skeleton3D
var nodes := {}
var attachments := {}
var mounted := {}
var source_scene: PackedScene
var trim_scene: PackedScene

func _ready():
 source_scene = load(ROOT + sex + "_Base.glb")
 trim_scene = load(ROOT + sex + "_Parts.glb")
 var base=source_scene.instantiate()
 add_child(base)
 rig=base.find_children("*","Skeleton3D",true,false)[0]
 for part in base.find_children("*","MeshInstance3D",true,false):
  nodes[str(part.name)] = part
 var bank=trim_scene.instantiate()
 var old: Skeleton3D = bank.find_children("*","Skeleton3D",true,false)[0]
 for p in bank.find_children("*","MeshInstance3D",true,false):
  var remap_skin: Skin = p.skin.duplicate()
  for i in remap_skin.get_bind_count():
   var name_in_bank=remap_skin.get_bind_name(i)
   if name_in_bank == &"":
    name_in_bank=old.get_bone_name(remap_skin.get_bind_bone(i))
   var bone=rig.find_bone(name_in_bank)
   assert(bone >= 0, str(name_in_bank))
   remap_skin.set_bind_name(i,name_in_bank)
   remap_skin.set_bind_bone(i,bone)
  attachments[str(p.name)] = [p.mesh,remap_skin]
 bank.free()
 equip(profession,tier,masked)

func surface_for(job:String,level:int,is_mask:bool):
 var key="%s_T%02d" % [job,level]
 if is_mask: key += "_Mask"
 if pooled.has(key):
  var live=pooled[key].get_ref()
  if live: return live
 var path=ROOT+"Atlas/"+key
 var m=StandardMaterial3D.new()
 m.resource_name=key
 m.cull_mode=BaseMaterial3D.CULL_DISABLED
 m.albedo_texture=load(path+"_Color.webp")
 m.normal_enabled=true
 m.normal_texture=load(path+"_Normal.webp")
 var orm=load(path+"_ORM.webp")
 m.metallic_texture=orm
 m.roughness_texture=orm
 m.metallic_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_BLUE
 m.roughness_texture_channel=BaseMaterial3D.TEXTURE_CHANNEL_GREEN
 m.metallic=1.0
 m.roughness=1.0
 pooled[key]=weakref(m)
 return m

func equip_slot(slot:int,job:String,level:int):
 assert(slot>=0 and slot<=4 and level>=1 and level<=10)
 var surface=surface_for(job,level,slot==4)
 for name_key in SLOTS[slot]:
  if not nodes.has(name_key):continue
  var n:MeshInstance3D=nodes[name_key]
  for i in n.mesh.get_surface_count():
   if n.mesh.surface_get_material(i).resource_name=="CW_Armor": n.set_surface_override_material(i,surface)
 if mounted.has(slot):
  mounted[slot].free()
  mounted.erase(slot)
 var key=""
 if slot==0 and level>=7:key="Pauldrons"+str(level)
 if slot==2 and level>=4:key="Drape"+str(level)
 if slot==4:key="Mask"+str(ceili(level/2.0))
 if key!="":
  var part=MeshInstance3D.new()
  part.name=key
  part.mesh=attachments[key][0]
  part.skin=attachments[key][1]
  part.skeleton=NodePath("..")
  part.material_override=surface
  rig.add_child(part)
  mounted[slot]=part
  if slot==4:part.visible=masked

func set_slot_visible(slot:int,enabled:bool):
 for key in SLOTS[slot]:
  if nodes.has(key):nodes[key].visible=enabled
 if mounted.has(slot):mounted[slot].visible=enabled
 if slot==4:masked=enabled

func equip(job:String,level:int,with_mask:bool=true):
 profession=job
 tier=level
 masked=with_mask
 for slot in 5:
  equip_slot(slot,job,level)
  set_slot_visible(slot,with_mask if slot==4 else true)


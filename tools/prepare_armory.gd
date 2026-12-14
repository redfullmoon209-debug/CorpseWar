extends SceneTree
# Keep the four source archives in Git and unpack only game resources.
const JOBS := ["Striker","Ranger","Catalyst","Specialist"]
const SUFFIXES := ["_Color.webp","_Normal.webp","_ORM.webp","_Mask_Color.webp","_Mask_Normal.webp","_Mask_ORM.webp"]

func _initialize():
	var folder := ProjectSettings.globalize_path("res://Atlas")
	if DirAccess.make_dir_recursive_absolute(folder)!=OK and not DirAccess.dir_exists_absolute(folder):
		push_error("Cannot create Atlas")
		quit(1)
		return
	var count := 0
	for job in JOBS:
		var archive := ZIPReader.new()
		if archive.open("res://"+job+"_Atlas.zip")!=OK:
			push_error("Cannot open "+job+"_Atlas.zip")
			quit(1)
			return
		var names := {}
		for path in archive.get_files():
			var leaf := path.get_file()
			if not leaf.is_empty():
				names[leaf]=path
		for tier in range(1,11):
			for suffix in SUFFIXES:
				var name := "%s_T%02d%s" % [job,tier,suffix]
				if not names.has(name):
					push_error("Missing "+name+" in "+job+"_Atlas.zip")
					quit(1)
					return
				var data := archive.read_file(str(names[name]))
				if data.size()<12 or data.slice(0,4).get_string_from_ascii()!="RIFF" or data.slice(8,12).get_string_from_ascii()!="WEBP":
					push_error("Invalid WebP: "+name)
					quit(1)
					return
				var output := FileAccess.open(folder.path_join(name),FileAccess.WRITE)
				if output==null:
					push_error("Cannot write "+name)
					quit(1)
					return
				output.store_buffer(data)
				output.close()
				count+=1
				var sidecar := name+".import"
				if names.has(sidecar):
					var settings := archive.read_file(str(names[sidecar]))
					if settings.get_string_from_utf8().contains('source_file="res://Atlas/'+name+'"'):
						var config := FileAccess.open(folder.path_join(sidecar),FileAccess.WRITE)
						if config!=null:
							config.store_buffer(settings)
							config.close()
		archive.close()
	print("PASS: extracted ",count," mobile WebP armor textures")
	quit(0 if count==240 else 1)

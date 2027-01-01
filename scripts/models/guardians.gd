extends SceneTree

## godot --headless -s scripts/models/guardians.gd [-- 0 1 ...]
const ARTISTS:=["orchard","canopy","pharaoh","geode","depths","blizzard","cirrus","clock","forge","eclipse"]

func _init()->void:
	var requested:=Array(OS.get_cmdline_user_args())
	if not requested:requested=range(10)
	var rc:=0
	for id in requested:
		var w:=int(id)
		var artist:Script=load("res://scripts/models/masters/%s.gd"%ARTISTS[w])
		if not artist or not artist.can_instantiate():
			rc=1
			continue
		Clay.tolerance=.258
		var library:Sculpture=artist.new().create(w)
		Clay.tolerance=.61
		preload("res://scripts/models/views/arenas.gd").new().paint(library,w)
		var path:="res://assets/models/lord%d.res"%w
		var err:=ResourceSaver.save(library,path,ResourceSaver.FLAG_COMPRESS)
		print(path," ",library.meshes.size()," meshes ",error_string(err))
		if err!=OK:rc=1
	quit(rc)

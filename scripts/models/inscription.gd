extends SceneTree

## Convert the triangulated Fredoka outlines to the game's material layout.
## Run python3 scripts/models/lettering.py first.
func _init()->void:
	var path:="res://build/lettering.json"
	if not FileAccess.file_exists(path):
		printerr("Lance d’abord python3 scripts/models/lettering.py")
		quit(1)
		return
	var data:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(path))
	var label:=Sculpture.new()
	for name in data:
		var shape:=Clay.new()
		var v:Array=data[name][0]
		for i in range(0,v.size(),11):
			shape._p.append(Vector3(v[i],v[i+1],v[i+2]))
			shape._n.append(Vector3(v[i+3],v[i+4],v[i+5]))
			shape._c.append(Color(v[i+6],v[i+7],v[i+8],v[i+9]))
			shape._u.append(Vector2(v[i+10],0))
		shape._i=PackedInt32Array(data[name][1])
		print(name," ",shape.count()," vertices")
		label.meshes[name]=shape.bake()
	preload("res://scripts/models/views/harbour.gd").new().paint(label,0)
	preload("res://scripts/models/views/archipelago.gd").new().paint(label,0)
	var err:=ResourceSaver.save(label,"res://assets/models/signature.res",ResourceSaver.FLAG_COMPRESS)
	quit(err)

extends SceneTree

## godot --headless -s scripts/models/bake.gd [-- 0 1 ...]
const Relief:=preload("res://scripts/models/relief.gd")
const Works:=preload("res://scripts/models/works.gd")
func _init()->void:
	var craft:=Works.new()
	var common:=Sculpture.new()
	for key in ["mill","sails","fences","balloon","cog","hill","coin","shard","plank","spoke","axle","amber","wall","ring","roller","icicle","floe","glider","feather","rail","piston","rod","basalt"]:
		common.meshes[key]=craft.call(key)
	for j in 3:common.meshes["planet%d"%j]=craft.planet(j)
	for j in 6:common.meshes["deck%d"%j]=craft.deck(j)
	for j in 5:common.meshes["block%d"%j]=craft.block(j)
	_save(common,"works")
	var requested:=Array(OS.get_cmdline_user_args())
	if not requested:requested=range(10)
	requested.erase("works")
	for id in requested:
		var w:=int(id)
		var artist:=Relief.new(w)
		var bank:=Sculpture.new()
		for j in 3:
			bank.meshes["ground%d"%j]=artist.ground(j)
			bank.meshes["grass%d"%j]=artist.grass(j)
		for j in 2:
			bank.meshes["grove%d"%j]=artist.grove(j)
			bank.meshes["bush%d"%j]=artist.bush(j)
			bank.meshes["ledge%d"%j]=artist.ledge(j)
		_save(bank,"zone%d"%w)
	quit()

func _save(bank:Sculpture,name:String)->void:
	var file:="res://assets/models/"+name+".res"
	var err:=ResourceSaver.save(bank,file,ResourceSaver.FLAG_COMPRESS)
	print(file," ",bank.meshes.size()," meshes ",error_string(err))
	if err!=OK:
		push_error(file)
		quit(1)

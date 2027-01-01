extends SceneTree

## godot --headless -s scripts/models/bake.gd [-- 0 1 ...]
const Visibility:=preload("res://scripts/models/visibility.gd")
const Armament:=preload("res://scripts/models/armament.gd")
const Aviary:=preload("res://scripts/models/zephyr.gd")
const Cloister:=preload("res://scripts/models/views/cloister.gd")
const Orchard:=preload("res://scripts/models/views/orchard.gd")
const Canopy:=preload("res://scripts/models/views/canopy.gd")
const Caravan:=preload("res://scripts/models/views/caravan.gd")
const Amethyst:=preload("res://scripts/models/views/amethyst.gd")
const Depths:=preload("res://scripts/models/views/depths.gd")
const Alpine:=preload("res://scripts/models/views/alpine.gd")
const Heavens:=preload("res://scripts/models/views/heavens.gd")
const Steel:=preload("res://scripts/models/views/steel.gd")
const Kiln:=preload("res://scripts/models/views/kiln.gd")
const Sidereal:=preload("res://scripts/models/views/sidereal.gd")
const Waymarks:=preload("res://scripts/models/waymarks.gd")
const Corolla:=preload("res://scripts/models/corolla.gd")
const Altars:=preload("res://scripts/models/altars.gd")
const Structures:=preload("res://scripts/models/structures.gd")
const Relief:=preload("res://scripts/models/relief.gd")
const Fauna:=preload("res://scripts/models/fauna.gd")
const Works:=preload("res://scripts/models/works.gd")
func _init()->void:
	Clay.tolerance=.324
	var craft:=Works.new()
	var common:=Sculpture.new()
	preload("res://scripts/models/brigade.gd").new().paint(common,-1)
	Cloister.new().paint(common,-1)
	Aviary.new().forge(common)
	preload("res://scripts/models/gnasher.gd").new().paint(common,-1)
	Armament.new().forge(common)
	var marker:=Waymarks.new()
	common.meshes["board"]=marker.board()
	common.meshes["star"]=marker.star()
	for i in 3:common.meshes["arch%d"%i]=marker.arch(i)
	for i in 2:
		common.meshes["pennant%d"%i]=marker.pennant(bool(i))
		common.meshes["flag%d"%i]=marker.flag(bool(i))
	var flower:=Corolla.new()
	common.meshes.calyx=flower.calyx()
	for j in 2:
		common.meshes["pistil%d"%j]=flower.pistil(bool(j))
		common.meshes["bract%d"%j]=flower.bract(bool(j))
	common.meshes.pointer=flower.pointer()
	for j in 3:common.meshes["petals%d"%j]=flower.petals(j)
	var wards:=Altars.new()
	for key in ["cap","lens","gear","bud","pearl","cage"]:
		common.meshes["ward_"+key]=wards.call(key)
	common.meshes.ward_fuse=wards.slab(true)
	common.meshes.ward_slab=wards.slab(false)
	var builder:=Structures.new()
	for key in ["sliding_ice","silt","stratus","fracture","vault","lintel","portcullis","latch","bar","blade","needles","thorn","thicket","axle_ball","chain","scale_pan","sheave","cord"]:
		common.meshes[key]=builder.call(key)
	for key in ["mill","sails","fences","balloon","cog","hill","coin","shard","plank","spoke","axle","amber","wall","ring","roller","icicle","floe","glider","feather","rail","piston","rod","basalt","aegis","beat","fin","roulon","target"]:
		Clay.tolerance=.8 if key in ["sails","mill","fences","balloon","hill","cog"] else .38
		common.meshes[key]=craft.call(key)
	Clay.tolerance=.41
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
		Clay.tolerance=.62
		bank.meshes["cliff"]=artist.cliff()
		bank.meshes["ridge"]=artist.ridge()
		for j in 3:
			Clay.tolerance=.54
			bank.meshes["ground%d"%j]=artist.ground(j)
			bank.meshes["grass%d"%j]=artist.grass(j)
			Clay.tolerance=.24
			var species:=Fauna.new(w,j)
			bank.meshes["beast%d"%j]=species.body()
			if species.gaze:bank.meshes["face%d"%j]=species.gaze
			for s in [-1,1]:
				bank.meshes["limb%d_%d"%[j,s]]=species.limb(s)
		Clay.tolerance=.55
		for j in 2:
			if w!=0:
				bank.meshes["grove%d"%j]=artist.grove(j)
				bank.meshes["bush%d"%j]=artist.bush(j)
			bank.meshes["ledge%d"%j]=artist.ledge(j)
		if w==0:preload("res://scripts/models/views/orchard_trees.gd").new().paint(bank,w)
		Clay.tolerance=.77
		preload("res://scripts/models/views/wing.gd").new().paint(bank,w)
		preload("res://scripts/models/views/travel.gd").new().paint(bank,w)
		var artist_view:=[Orchard,Canopy,Caravan,Amethyst,Depths,Alpine,Heavens,Steel,Kiln,Sidereal]
		artist_view[w].new().paint(bank,w)
		_save(bank,"zone%d"%w)
	quit()

func _save(bank:Sculpture,name:String)->void:
	var file:="res://assets/models/"+name+".res"
	for key in bank.meshes:
		var mesh:Mesh=bank.meshes[key]
		if not mesh or mesh.get_surface_count()==0:
			push_error("Missing mesh %s in %s"%[key,file])
			quit(1)
			return
		Visibility.trim(bank,key)
	var err:=ResourceSaver.save(bank,file,ResourceSaver.FLAG_COMPRESS)
	print(file," ",bank.meshes.size()," meshes ",error_string(err))
	if err!=OK:
		push_error(file)
		quit(1)

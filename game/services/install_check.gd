class_name InstallCheck
extends RefCounted

## Optional desktop diagnostic. Read real imported files, including those in the release PCK.
## Nothing is downloaded or written to the player's profile.
const TILES := {
	"cliffs":10, "costumes":6, "powers":6, "dangers":20, "fauna_0":15, "fauna_1":15,
	"garden_0":15, "garden_1":15, "guardians_a":6, "guardians_b":6,
	"islands":10, "mechanisms":16, "platforms":10, "treasures":25
}
const VIEWS:=[
	"hamlet sluice paddles orchids apiary orchard passage cascade rivulet",
	"outpost temple mask canyon banyan fruit cascade rivulet",
	"citadel scarab pyramids sandstone oasis souk cadran dial",
	"prisms stalactites lift_bridge cabin gallery mushrooms ore beacon bead",
	"wreck sunken jelly tendrils nautilus manta flipper forest pharos",
	"group ski tower wire gondola icefalls chateau snowcat hostel",
	"spire gateway dirigible propeller ark kite sakura billow lyre",
	"belfry minute hour locomotive coal smoke sawtooth pump blockhead piston_pair tracks",
	"caldera plume slag totem hearth bellows hammer fortress crags calm cascade rivulet",
	"eclipse sheath station meteor cruiser comet void_hall astrolabe iris shards"
]
var checks:=0
var problems:=0
var atlas_count:=0
var audio_count:=0

func verify(ok:bool,label:String) -> bool:
	checks+=1
	if not ok:
		problems+=1
		printerr("FAIL ",label)
	return ok

func inspect_stream(path:String,loop:bool) -> void:
	var sound:AudioStreamOggVorbis=load(path)
	if not verify(sound!=null,path):return
	verify(sound.loop==loop and is_zero_approx(sound.loop_offset),"loop "+path)
	verify(sound.get_length()>(1.0 if loop else 0.02),"length "+path)
	audio_count+=1

func inspect_tiles(bank:ArtBank,key:String,minimum:int) -> void:
	if not verify(bank.textures.get(key) is Texture2D and bank.slices.has(key),"atlas "+key):
		return
	var texture:Texture2D=bank.textures[key]
	var extent:=Rect2(Vector2.ZERO,texture.get_size())
	var frames:Array=bank.slices[key]
	verify(frames.size()>=minimum,"poses "+key)
	for i in frames.size():
		var tile:Rect2=frames[i]
		verify(extent.encloses(tile) and tile.has_area(),"rect %s#%d"%[key,i])
	atlas_count+=1

func inspect_hero(bank:ArtBank) -> void:
	var spec:=bank.sheet
	if not verify(spec.has_all(["atlas","texture","clips","height","source_height"]),"animations.json"):return
	inspect_tiles(bank,spec.atlas,1)
	verify(spec.height>0 and spec.source_height>0,"positive sprite heights")
	if not verify(spec.clips.has("idle") and not spec.clips.idle.frames.is_empty(),"idle pose"):return
	var count:int=bank.slices[spec.atlas].size()
	for key in spec.clips:
		var clip:Dictionary=spec.clips[key]
		verify(clip.get("fps",1)>0,"fps "+key)
		for frame in clip.get("intro",[])+clip.frames:
			verify(Journal._integer(frame,count-1),"frame "+key)
	for pin in spec.get("anchors",[]):
		verify(pin.size()==2 and is_finite(pin[0]) and is_finite(pin[1]),"costume anchor")
	verify(bank.pose("missing",37)==bank.pose("idle",37),"fallback to idle")
	if spec.clips.has("look"):
		var idx:=bank.pose("look")
		verify(bank.pose("look",0,-1)==idx,"one front profile for both directions")
		verify(idx!=bank.pose("idle") and idx!=bank.pose("idle",0,-1),"distinct front pose")
	for code in spec.get("adjust",{}):
		var fix:Dictionary=spec.adjust[code]
		verify(code.is_valid_int() and int(code)>=0 and int(code)<count,"adjustment for an existing pose")
		var facing:Variant=fix.get("facing",1)
		verify((facing==-1 or facing==0 or facing==1) and fix.get("scale",1)>0 and fix.get("scale_y",1)>0,"pose orientation and scale "+code)

func inspect_models(bank:ArtBank,w:int)->void:
	var region:="zone%d"%w
	var master:="lord%d"%w
	var groups:=[region,master]
	if w==0:groups.append_array(["works","signature"])
	for key:String in groups:
		var lib:=bank.textures.get(key) as Sculpture
		if not verify(lib is Sculpture,"models "+key):continue
		for prefix:String in ["ground","grass","beast","face"]:
			if key==region:
				for n in 3:
					if prefix=="face" and w==7 and n==1:continue
					verify(lib.meshes.has(prefix+str(n)),"%s %s%d"%[key,prefix,n])
		if key==region:
			for view in VIEWS[w].split(" "):verify(lib.meshes.has(view),"landmark "+view)
			if region=="zone0":verify(lib.meshes.has("lining"),"apiary lining")
			for edge in ["fringe","verge","bays","pendant","voyager"]:verify(lib.meshes.has(edge),"landscape "+region+" "+edge)
			verify(lib.meshes.has("cliff") and lib.meshes.has("ridge"),"hills "+region)
			for n in 3:
				for s in [-1,1]:
					verify(lib.meshes.has("limb%d_%d"%[n,s]),"limb "+region)
			for n in 2:
				for prefix in ["grove","bush","ledge"]:
					verify(lib.meshes.has(prefix+str(n)),"%s %s%d"%[key,prefix,n])
		if key=="signature":
			for n in 10:
				for stem in ["isle","bank","crest"]:
					verify(lib.meshes.has(stem+str(n)),"world island "+stem+str(n))
			for name in ["blades","beam","hand","causeway","start","record","journey","blocked"]:
				verify(lib.meshes.has(name),"map "+name)
			for name in ["SUPER","CHOCHODILE","BROS","backing","gondola","prow","footprint","fan","wing","bunting"]:
				verify(lib.meshes.has(name),"lettering and ship "+name)
		if key=="works":
			var expected:=["mill","sails","fences","balloon","cog","hill","coin","shard","plank","spoke","axle","amber","wall","ring","roller","icicle","floe","glider","feather","rail","piston","rod","basalt","aegis","beat","fin","roulon","target"]
			expected.append_array(["lancer","spat","shield_plate","croque","pit","leaf_rotor","ice_cap","snowdrop"])
			expected.append_array(["calyx","pointer","petals0","petals1","petals2"])
			for ritual in ["cap","slab","gear","fuse","pearl","bud","lens","cage"]:
				expected.append("ward_"+ritual)
			expected.append_array(Diorama.EXTRAS.values())
			expected.append_array(Diorama.BLOCKS.values())
			expected.append_array(["muncher","muzzle","paddle","biscuit0","biscuit1","diver","quay","oyster","doline","talisman","seam","shale","skate","tassel","pinions","cornice","plume_tip","beacon","shuttle"])
			expected.append_array(["pistil0","pistil1","bract0","bract1","tablet","arcade","lamp","meridian","azimuth","azur_bank","azure_pad","rose_window","sunwheel","seal","wisp0","wisp1","wing0","wing1"])
			expected.append_array(["board","star","arch0","arch1","arch2","pennant0","pennant1","flag0","flag1"])
			expected.append_array(["vault","lintel","portcullis","latch","bar","blade","needles","thorn","thicket","axle_ball","chain","scale_pan","sheave","cord","block4","planet0","planet1","planet2"])
			for name in expected:verify(lib.meshes.has(name),"missing model "+name)
		if key==master:
			if w==9:
				for piece in ["cosmic0","cosmic1","cosmic_pin"]:verify(lib.meshes.has(piece),"finale "+piece)
			for prop in ["wall","vista","signal","dial"]:
				verify(lib.meshes.has("arena_"+prop),"arena "+prop+" "+master)
			verify(lib.forms.size()==(3 if w==9 else 1),"forms "+master)
			for j in lib.forms.size():
				var skeleton:Array=lib.forms[j]
				var names:={}
				for i in skeleton.size():
					var joint:Array=skeleton[i]
					var name:String=joint[0]
					verify(not names.has(name) and lib.meshes.has(str(j)+name),"joint %s/%d/%s"%[master,j,name])
					names[name]=true
					verify((i==0 and joint[1]==-1 and name=="body") or (joint[1]>=0 and joint[1]<i),"parent "+name)
					verify(joint[2] is Vector3 and joint[2].is_finite(),"pivot "+name)
				verify(skeleton.size()>=8,"rig "+master)
		for name in lib.meshes:
			var model:ArrayMesh=lib.meshes[name]
			var tag:="%s/%s"%[key,name]
			if not verify(model and model.get_surface_count()==1,"mesh "+tag):continue
			verify(model.get_aabb().has_volume() and model.get_aabb().is_finite(),"bounds "+tag)
			verify(model.surface_get_array_index_len(0)>=3 and model.surface_get_array_len(0)>=3,"geometry "+tag)

func run(bank:ArtBank,catalog:Array,tree:SceneTree) -> bool:
	print("Installation • ",OS.get_name()," • ",ProjectSettings.get_setting("application/config/version"))
	var pending:=TILES.duplicate()
	pending.portraits=2*Atlas.COSTUMES.size()
	for w in 10:
		bank.prepare(w,true)
		var deadline:=Time.get_ticks_msec()+30000
		while not bank.poll() and Time.get_ticks_msec()<deadline:
			await tree.process_frame
		verify(bank.stream.is_empty(),"loading "+str(w))
		verify(bank.textures.get(ArtBank.vista(w)) is Texture2D,"panorama "+str(w))
		for key in pending.keys():
			if bank.textures.has(key):
				inspect_tiles(bank,key,pending[key])
				pending.erase(key)
		inspect_models(bank,w)
		if w==0:inspect_hero(bank)
		if w==9:print("Atlas • ",atlas_count,"   Mondes • ",w+1)
		await tree.process_frame
	verify(not pending,"missing atlases "+str(pending.keys()))
	verify(bank.problems.is_empty(),"loading failures "+str(bank.problems))
	verify(bank.large.base_font!=null and bank.small.base_font!=null,"fonts")
	for key in ["chart","title"]:
		verify(bank.textures.get(key) is Texture2D,key)
	for file in ["notices/Godot-COPYRIGHT.txt","notices/Godot-LICENSE.txt","assets/fonts/Nunito-OFL.txt","assets/fonts/Fredoka-OFL.txt"]:
		verify(FileAccess.file_exists("res://"+file),file)
	for i in 15:
		inspect_stream("res://assets/music/%d.ogg"%i,true)
	for i in 10:
		inspect_stream("res://assets/sounds/amb%d.ogg"%i,true)
	var sounds:={}
	for name in Soundscape.EVENTS.values():
		if not sounds.has(name):
			inspect_stream("res://assets/sounds/%s.ogg"%name,false)
			sounds[name]=true
	verify(audio_count==49,"audio resources")
	verify(catalog.size()==100,"level index")
	verify(Blaze.rules.size()==100,"challenge index")
	for id in 100:
		verify(id<Blaze.rules.size() and Blaze.valid(Blaze.rules[id]),"challenge "+str(id))
		var level:=Route.read(id)
		if verify(Route.validate(level).is_empty(),"level "+str(id)) and id<catalog.size():
			verify(catalog[id]==JSON.parse_string(JSON.stringify(Route.summary(level))),"index "+str(id))
			var game:=Tour.new(level)
			game.step(1,Drive.JUMP|Drive.FIRE)
			verify(game.state==Tour.State.PLAY and game.time==1,"first tick "+str(id))
	print("ASSETS %d checks, %d files of sound, %d problems"%[checks,audio_count,problems])
	return problems==0

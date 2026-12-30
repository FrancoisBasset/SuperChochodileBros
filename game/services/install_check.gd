class_name InstallCheck
extends RefCounted

## Optional desktop diagnostic. Read real imported files, including those in the release PCK.
## Nothing is downloaded or written to the player's profile.
const TILES := {
	"cliffs":10, "costumes":6, "dangers":20, "fauna_0":15, "fauna_1":15,
	"garden_0":15, "garden_1":15, "guardians_a":6, "guardians_b":6,
	"islands":10, "mechanisms":16, "platforms":10, "treasures":25
}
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
		for frame in clip.frames:
			verify(Journal._integer(frame,count-1),"frame "+key)
	for pin in spec.get("anchors",[]):
		verify(pin.size()==2 and is_finite(pin[0]) and is_finite(pin[1]),"costume anchor")
	verify(bank.pose("missing",37)==bank.pose("idle",37),"fallback to idle")

func run(bank:ArtBank,catalog:Array,tree:SceneTree) -> bool:
	print("Installation • ",OS.get_name()," • ",ProjectSettings.get_setting("application/config/version"))
	var pending:=TILES.duplicate()
	for w in 10:
		bank.prepare(w)
		var deadline:=Time.get_ticks_msec()+30000
		while not bank.poll() and Time.get_ticks_msec()<deadline:
			await tree.process_frame
		verify(bank.stream.is_empty(),"loading "+str(w))
		verify(bank.textures.get(ArtBank.vista(w)) is Texture2D,"panorama "+str(w))
		for key in pending.keys():
			if bank.textures.has(key):
				inspect_tiles(bank,key,pending[key])
				pending.erase(key)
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
	for i in 12:
		inspect_stream("res://assets/music/%d.ogg"%i,true)
	for i in 10:
		inspect_stream("res://assets/sounds/amb%d.ogg"%i,true)
	var sounds:={}
	for name in Soundscape.EVENTS.values():
		if not sounds.has(name):
			inspect_stream("res://assets/sounds/%s.ogg"%name,false)
			sounds[name]=true
	verify(audio_count==46,"audio resources")
	verify(catalog.size()==100,"level index")
	for id in 100:
		var level:=Route.read(id)
		if verify(Route.validate(level).is_empty(),"level "+str(id)) and id<catalog.size():
			verify(catalog[id]==JSON.parse_string(JSON.stringify(Route.summary(level))),"index "+str(id))
			var game:=Tour.new(level)
			game.step(1,Drive.JUMP|Drive.FIRE)
			verify(game.state==Tour.State.PLAY and game.time==1,"first tick "+str(id))
	print("ASSETS %d checks, %d files of sound, %d problems"%[checks,audio_count,problems])
	return problems==0

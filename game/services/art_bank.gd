class_name ArtBank
extends RefCounted

## Shared atlases stay resident. Only the current vista and the relevant family of
## enemies, scenery and guardians are retained when a new world is entered.
const HERO_FILE := "res://assets/hero/animations.json"
const RANGES := "res://assets/art/regions.json"
const FACE := "res://assets/fonts/Fredoka.ttf"
const BODY := "res://assets/fonts/Nunito.ttf"
var slices := {}
var textures := {}
var sheet: Dictionary
var large: FontVariation
var small: FontVariation
var halo: GradientTexture2D
var shade: GradientTexture2D
var edge: GradientTexture2D
var stream := []
var files := {}
var total := 0
var problems := []
var region := -1
var with_guardian:=false
var _retired := []
var _last_load_frame := 0

func _init() -> void:
	sheet = Route.load_file(HERO_FILE)
	var table := Route.load_file(RANGES)
	if sheet.has("regions"):
		table[sheet.atlas] = sheet.regions
	for key in table:
		var list: Array[Rect2] = []
		for tile in table[key]:
			list.append(Rect2(tile[0],tile[1],tile[2],tile[3]))
		slices[key] = list
	large = _font(FACE,700)
	small = _font(BODY,850)
	halo = _gradient(true,[Color(1,1,1,0.98),Color(1,1,1,0.46),Color(1,1,1,0.11),Color(1,1,1,0)],[0.0,0.20,0.56,1.0])
	shade = _gradient(false,[Color.WHITE,Color(1,1,1,0)],[0.0,1.0])
	edge = _gradient(false,[Color(1,1,1,0),Color(1,1,1,0.15),Color.WHITE],[0.0,0.58,1.0])
	textures.title = load("res://assets/art/title.png")
	textures.treasures = load("res://assets/art/treasures.png")
	textures[sheet.atlas] = load(sheet.texture)
	_request("powers","res://assets/hero/powers.png")
	_request("signature","res://assets/models/signature.res")
	_request("islands")
	_request("costumes")
	_request("portraits")
	_request("mechanisms")
	_request("dangers")
	_request("platforms")
	_request("cliffs")
	_request("chart")
	_request("works","res://assets/models/works.res")
	prepare(0)

func _font(file: String, weight: int) -> FontVariation:
	var v := FontVariation.new()
	v.base_font = load(file)
	v.variation_opentype = {TextServerManager.get_primary_interface().name_to_tag("wght"):weight}
	return v

func _gradient(radial: bool, colors: Array, stops: Array) -> GradientTexture2D:
	var texture := GradientTexture2D.new()
	texture.gradient = Gradient.new()
	texture.gradient.colors = PackedColorArray(colors)
	texture.gradient.offsets = PackedFloat32Array(stops)
	texture.width = 224 if radial else 4
	texture.height = 224
	texture.fill = GradientTexture2D.FILL_RADIAL if radial else GradientTexture2D.FILL_LINEAR
	texture.fill_from = Vector2(0.5,0.5) if radial else Vector2.ZERO
	texture.fill_to = Vector2(1,0.5) if radial else Vector2(0,1)
	return texture

static func family(region_id: int) -> String:
	return "0" if region_id<5 else "1"

static func boss_family(region_id: int) -> String:
	return "guardians_a" if region_id < 6 else "guardians_b"

static func vista(region_id: int) -> String:
	return "vista_%d" % region_id

func _request(key: String, file := "") -> void:
	if textures.has(key) or stream.has(key):
		return
	if file == "":
		file = "res://assets/art/%s.png" % key
	files[key] = file
	var err := ResourceLoader.load_threaded_request(file,"" if file.ends_with(".res") else "Texture2D")
	if err == OK:
		stream.append(key)
	else:
		problems.append(file)

func prepare(world: int,guarded:=false) -> void:
	region = world
	with_guardian=guarded
	if guarded:_request("lord%d"%world,"res://assets/models/lord%d.res"%world)
	_request("zone%d"%world,"res://assets/models/zone%d.res"%world)
	_request(vista(world),"res://assets/worlds/%d.png" % (world+1))
	_request("fauna_"+family(world))
	_request("garden_"+family(world))
	_request(boss_family(world))
	total = stream.size()
	_prune()

func _prune() -> void:
	for key in textures.keys():
		if (key.begins_with("lord") and (not with_guardian or key!="lord%d"%region)) or (key.begins_with("zone") and key!="zone%d"%region) or (key.begins_with("vista") and key != vista(region)) or (key.begins_with("garden") and key != "garden_"+family(region)) or (key.begins_with("fauna") and key != "fauna_"+family(region)) or (key.begins_with("guardians") and key != boss_family(region)):
			# A retained CanvasItem may redraw the last frame until its new scenery
			# is ready. Don't recycle the underlying RID while that frame is live.
			_retired.append(textures[key])
			_last_load_frame=Engine.get_process_frames()
			textures.erase(key)

func poll() -> bool:
	if stream:
		_last_load_frame=Engine.get_process_frames()
	elif _retired and Engine.get_process_frames()>_last_load_frame+2:
		_retired.clear()
	for i in range(stream.size()-1,-1,-1):
		var key: String = stream[i]
		var file: String = files[key]
		var state := ResourceLoader.load_threaded_get_status(file)
		if state == ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			continue
		if state == ResourceLoader.THREAD_LOAD_LOADED:
			textures[key] = ResourceLoader.load_threaded_get(file)
		else:
			problems.append(file)
		stream.remove_at(i)
		_prune()
	if stream.is_empty():
		total = 0
	return stream.is_empty()

func progress() -> float:
	return 1.0 if not total else 1.0 - float(stream.size())/total

func region_rect(key: String, index: int) -> Rect2:
	return slices[key][index]

## One source of animation timing for the player, portraits, editor and loading screen.
## A custom sprite sheet can begin with just one idle frame.
func pose(action: String, ticks := 0, face := 1.0) -> int:
	if face<0 and sheet.clips.has(action+"_left"):
		action+="_left"
	var clip: Dictionary = sheet.clips.get(action,sheet.clips.idle)
	if clip.get("frames",[]).is_empty():
		clip = sheet.clips.idle
	var frame := floori(maxi(0,ticks)*float(clip.get("fps",1))/60.0)
	if clip.has("intro"):
		if frame<clip.intro.size():return int(clip.intro[frame])
		frame-=clip.intro.size()
	var count: int = clip.frames.size()
	return int(clip.frames[frame % count if clip.get("loop",true) else mini(count-1,frame)])

func image_for(world: int) -> Texture2D:
	return textures.get(vista(world),textures.title)

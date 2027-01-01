class_name Journal
extends RefCounted

## A complete run is committed at the exit. A separate snapshot checkpoints a run in progress.
## One previous generation is retained if the app stops in the middle of a write.
const VERSION := 1
const DEFAULTS := {
	"music": 65, "sound": 85, "rumble": true, "touch": 0, "graphics": 0, "shake": true,
	"lefty": false, "hints": true, "outline": false, "guide": true, "mirror": true, "splits": true
}
var path: String
var levels := {}
var trials := {}
var passages:={}
var prefs := DEFAULTS.duplicate()
var checkpoint := {}
var costume := 0
var ribbon:=0
var deaths := 0
var played := 0
var practice:=0
var wins := 0
var failed := false
var stats := {}
var recovered := false
var _valid_primary := false

func _init(location := "user://voyage.save") -> void:
	path = location
	if not path.is_empty():
		for suffix in ["", ".new", ".bak"]:
			if _read(path + suffix):
				_valid_primary = suffix.is_empty()
				recovered = not _valid_primary
				break
	refresh()

static func _integer(value:Variant,maximum:=9007199254740991) -> bool:
	return (value is int or value is float) and is_finite(value) and value>=0 and value<=maximum and value==int(value)

func _read(file_name: String) -> bool:
	if not FileAccess.file_exists(file_name):
		return false
	var outer := JSON.new()
	if outer.parse(FileAccess.get_file_as_string(file_name)) != OK or typeof(outer.data) != TYPE_DICTIONARY:
		return false
	var text: Variant = outer.data.get("contents")
	if typeof(text) != TYPE_STRING or text.sha256_text() != outer.data.get("check"):
		return false
	var parsed := JSON.new()
	if parsed.parse(text) != OK or typeof(parsed.data) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed.data
	if d.get("format") != VERSION or not d.get("levels") is Dictionary:
		return false
	for key in d.levels:
		if not str(key).is_valid_int() or int(key) < 0 or int(key) >= 100 or key!=str(int(key)):
			return false
		var record: Variant = d.levels[key]
		if not record is Dictionary or not record.has_all(["stars","secret","coins","shards","score","time"]):
			return false
		if not _integer(record.stars,7) or not record.secret is bool:
			return false
		for field in ["coins","shards","score","time"]:
			if not _integer(record[field]):
				return false
		if not _valid_times(record):return false
		if record.has("shortcut") and (not Route.valid_exit(int(key),record.shortcut) or record.stars!=7):return false
	if not d.get("trials",{}) is Dictionary:return false
	for key in d.get("trials",{}):
		if not str(key).is_valid_int() or int(key)<0 or int(key)>=100 or key!=str(int(key)):
			return false
		var trial:Variant=d.trials[key]
		if not trial is Dictionary or trial.has("shortcut") or not trial.has_all(["time","score","rev"]) or not _valid_times(trial) or trial.time<1:
			return false
	for field in ["costume","deaths","played","wins","ribbon"]:
		if not _integer(d.get(field,0)):
			return false
	if _integer(d.get("practice"),Practice.all):practice=int(d.practice)
	levels = d.levels
	trials = d.get("trials",{})
	if d.get("prefs") is Dictionary:
		for key in DEFAULTS:
			var value: Variant = d.prefs.get(key, DEFAULTS[key])
			if typeof(DEFAULTS[key]) == TYPE_BOOL:
				if value is bool:prefs[key] = value
			elif typeof(value) in [TYPE_INT, TYPE_FLOAT]:
				prefs[key] = clampi(int(value), 0, 2 if key=="touch" else (3 if key=="graphics" else 100))
		if not d.prefs.has("graphics") and d.prefs.get("power") is bool and d.prefs.power:
			prefs.graphics=Cadence.Preset.BATTERY
	checkpoint = d.checkpoint if d.get("checkpoint") is Dictionary else {}
	if not _integer(checkpoint.get("id"),99) or not _integer(checkpoint.get("flag"),1999):
		checkpoint = {}
	ribbon=clampi(int(d.get("ribbon",0)),0,Atlas.RIBBONS.size()-1)
	costume = clampi(int(d.get("costume", 0)), 0, Atlas.COSTUMES.size() - 1)
	deaths = maxi(int(d.get("deaths", 0)), 0)
	played = maxi(int(d.get("played", 0)), 0)
	wins = maxi(int(d.get("wins", levels.size())), 0)
	return true

static func _valid_times(record:Dictionary)->bool:
	if record.has("album") and not Album.valid(record.album):return false
	for field in ["score","time","peak","best_coins","best_shards"]:
		if not _integer(record.get(field,0)):return false
	return record.get("rev","") is String and _integer(record.get("ghost",0),Encore.MAX_TICKS)

func save() -> bool:
	if path.is_empty():
		return true
	var payload := JSON.stringify({
		"format":VERSION,"prefs":prefs,"levels":levels,"costume":costume,"deaths":deaths,
		"checkpoint":checkpoint,"played":played,"wins":wins,"practice":practice,"trials":trials,"ribbon":ribbon
	})
	var tmp := path + ".new"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	failed = true
	if f == null:
		return false
	f.store_string(JSON.stringify({"contents":payload,"check":payload.sha256_text()}))
	f.flush()
	var ok := f.get_error() == OK
	f.close()
	if not ok:
		return false
	if FileAccess.file_exists(path) and _valid_primary:
		if FileAccess.file_exists(path + ".bak"):
			if DirAccess.remove_absolute(path + ".bak") != OK:
				return false
		if DirAccess.rename_absolute(path, path + ".bak") != OK:
			return false
		_valid_primary = false
	if DirAccess.rename_absolute(tmp, path) != OK:
		return false
	_valid_primary = true
	failed = false
	return true

static func count(mask: int) -> int:
	return (mask & 1) + ((mask >> 1) & 1) + ((mask >> 2) & 1)

func refresh() -> void:
	passages.clear()
	stats = {"shortcuts":0,"stars":0,"secrets":0,"coins":0,"shards":0,"score":0,"seals":0,"trials":trials.size(),"peak":0}
	for key in levels:
		var s: Dictionary = levels[key]
		if s.has("shortcut"):
			passages[int(s.shortcut)]=int(key)
			stats.shortcuts+=1
		stats.stars += count(int(s.stars))
		stats.secrets += int(bool(s.secret))
		for item in ["coins","shards","score"]:
			stats[item] += int(s[item])
		stats.seals += int(int(key) % 10 == 9)
	for history:Dictionary in [levels,trials]:
		for entry:Dictionary in history.values():stats.peak=maxi(int(stats.peak),int(entry.get("peak",0)))
	if not owns_ribbon(ribbon):ribbon=0
	if not owns(costume):
		costume = 0

func owns_ribbon(index:int)->bool:
	var entry:Dictionary=Atlas.RIBBONS[index]
	return stats[entry.what]>=entry.need

func owns(index: int) -> bool:
	var suit: Dictionary = Atlas.COSTUMES[index]
	return stats[suit.what] >= suit.need

func open(id: int) -> bool:
	return id >= 0 and id < 100 and (id==0 or passages.has(id) or levels.has(str(id-1)) or levels.has(str(id)) or trials.has(str(id-1)) or trials.has(str(id)))

func unlocked(expert:=false) -> int:
	var history:=trials if expert else levels
	# Continue along discovered branches. The main road stays playable
	# and the missing courses are suggested once the last world is won.
	var i:=0
	while i<100:
		if not history.has(str(i)):return i
		i=int(history[str(i)].get("shortcut",i+1))
	for skipped in 100:
		if not history.has(str(skipped)):return skipped
	return 99

func record(id:int,expert:=false) -> Dictionary:
	var history:=trials if expert else levels
	return history.get(str(id), {"stars":0,"secret":false,"time":0,"score":0,"coins":0,"shards":0})

func finish(id:int,result:Dictionary) -> Dictionary:
	var expert:bool=result.get("blaze",false)
	var old:=record(id,expert)
	var best:=old.duplicate()
	var revision:String=result.get("rev","")
	if old.get("rev","")!=revision:
		# Courses were extended. Keep the old totals and medals, but compare
		# times and scores only against runs with identical geometry.
		if old.time:best.archive={"time":old.time,"score":old.score,"rev":old.get("rev","")}
		old=old.duplicate()
		old.time=0
		old.score=0
		best.time=0
		best.score=0
		best.ghost=0
		best.erase("album")
	best.rev=revision
	if result.get("ghost",0):best.ghost=result.ghost
	best.peak=maxi(int(best.get("peak",0)),int(result.get("peak",0)))
	best.score=maxi(int(best.score),int(result.score))
	best.time=int(result.time) if not best.time else mini(int(best.time),int(result.time))
	wins+=1
	if expert:
		trials[str(id)]=best
		refresh()
		save()
		return old
	if Route.valid_exit(id,result.get("shortcut",-1)) and result.stars==7:
		best.shortcut=int(result.shortcut)
	best.stars = int(best.stars) | int(result.stars)
	best.secret = best.secret or result.secret
	Album.combine(best,result)
	levels[str(id)] = best
	if int(checkpoint.get("id",-1)) == id:
		checkpoint = {}
	refresh()
	save()
	return old

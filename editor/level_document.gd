class_name LevelDocument
extends RefCounted

## Native editor model. Temporary inconsistencies (e.g. placing a socket before
## its orb) are allowed, but only structurally valid data reaches the renderer.
const GROUPS:=["surfaces","fields","items","enemies"]
const SETS:={"surfaces":Route.SURFACES,"fields":Route.FIELDS,"items":Route.ITEMS,"enemies":Route.STYLES}
const SPECIAL:=["start","goal","boss"]
const UNDO_CAP:=70
var level:Dictionary
var section:="start"
var index:=-1
var undo_stack:=[]
var redo_stack:=[]
var path:=""
var original:=""
var dirty:=false
var last_error:=""
var snap:=10

func blank(id:int) -> void:
	var main:={"id":id,"name":"Nouvelle traversée","hint":"Atteins le portail doré.","rev":1,
		"par":30,"start":{"x":140,"y":500},"goal":{"x":2140,"y":500},
		"surfaces":[{"type":"land","x":0,"y":500,"w":825,"h":400},{"type":"land","x":1000,"y":500,"w":1450,"h":400}],
		"fields":[],"enemies":[],"items":[{"type":"star","value":0,"x":450,"y":458},
			{"type":"star","value":1,"x":910,"y":345},{"type":"star","value":2,"x":1980,"y":458},
			{"type":"checkpoint","x":1150,"y":500},{"type":"secret","x":1520,"y":458}]}
	if id%10==9:
		main.boss={"x":1960,"y":500}
		main.items[3].x=1100
	reset(main,"")
	dirty=true

func load_level(file:String) -> bool:
	var candidate:=Route.load_file(file)
	if not _safe(candidate):return false
	reset(candidate,file)
	return true

func reset(data:Dictionary,file:String) -> void:
	level=data.duplicate(true)
	path=file
	undo_stack.clear()
	redo_stack.clear()
	select("start")
	original=JSON.stringify(level)
	dirty=false
	last_error=""

func _safe(candidate:Dictionary) -> bool:
	var errors:=Route.validate(candidate,false)
	for message in errors:
		if message.begins_with("Passage azur incomplet") or message.begins_with("Numérote les balises") or message.begins_with("Sanctuaire incomplet") or message.begins_with("Numérote les lucioles") or message.begins_with("Luciole hors") or message.begins_with("Associe deux plateaux") or message.begins_with("Les deux plateaux") or message.begins_with("Ajoute un Roulon") or message.begins_with("Circuit incomplet") or message.begins_with("Prérequis de circuit") or message.begins_with("Associe chaque orbe"):
			continue
		last_error=message
		return false
	last_error=""
	return true

func selected() -> Dictionary:
	return level[section][index] if index>=0 else level.get(section,{})

func select(group:String,i:=-1) -> void:
	section=group
	index=i

func _state() -> Dictionary:
	return {"level":level.duplicate(true),"section":section,"index":index}

func remember() -> void:
	undo_stack.append(_state())
	if undo_stack.size()>UNDO_CAP:undo_stack.pop_front()
	redo_stack.clear()
	dirty=true

func restore(undo:=true) -> bool:
	var source:=undo_stack if undo else redo_stack
	var dest:=redo_stack if undo else undo_stack
	if source.is_empty():return false
	dest.append(_state())
	var state:Dictionary=source.pop_back()
	level=state.level
	select(state.section,state.index)
	dirty=original!=JSON.stringify(level)
	return true

func snap_point(at:Vector2) -> Vector2:
	return at.snapped(Vector2.ONE*snap).clamp(Vector2(-99990,-99990),Vector2(99990,99990))

func move(to:Vector2,align:=true) -> void:
	var obj:=selected()
	if not obj:return
	var target:=snap_point(to) if align else to
	if section=="start":target.x=minf(target.x,level.goal.x-1)
	if section=="goal":target.x=maxf(target.x,maxf(1,level.start.x+1))
	obj.x=roundi(target.x)
	obj.y=roundi(target.y)
	dirty=true

func add(group:String,kind:String,at:Vector2) -> void:
	last_error=""
	if not SETS.has(group) or kind not in SETS[group]:return
	var p:=snap_point(at)
	var data:={"type":kind,"x":roundi(p.x),"y":roundi(p.y)}
	match group:
		"surfaces":
			data.w=242
			data.h=60
			match kind:
				"land","sand":data.h=404
				"crate","crust","glass","melt","stone","cache":data.w=60
				"rusk":
					data.w=172
					data.h=55
					data.phase=0
				"shale":
					data.w=145
					data.h=68
				"sunbud":
					data.w=192
					data.h=63
					data.period=166
					data.phase=0
				"pulley":
					data.w=176
					data.h=48
					data.dy=114
					data.speed=151
					data.link=_balance_id()
				"slope":
					data.w=426
					data.h=402
					data.dy=163
				"basalt":
					data.w=172
					data.h=55
					data.period=36
					data.speed=1310
				"floe":
					data.w=202
					data.h=50
					data.period=33
				"prism":
					data.w=186
					data.h=42
					data.phase=1
					data.link="lumiere"
				"wall","amber":
					data.w=68
					data.h=276
				"wheel","lift","recoil","cart":
					data.w=155
					data.dx=109 if kind=="wheel" else (613 if kind=="cart" else 0)
					data.dy=109 if kind=="wheel" else (158 if kind=="recoil" else (-259 if kind=="lift" else 0))
					data.period=212
				"move","raft":
					data.dx=96
					data.dy=0
					data.period=210
				"gate":
					data.link="A"
					data.w=50
					data.h=544
				"bridge":data.link="A"
				"belt":data.speed=140
		"fields":
			data.w=120
			data.h=80
			match kind:
				"airway":
					data.w=2200
					data.h=560
					data.a=359
					data.b=359
					data.speed=394
				"archway":
					data.w=52
					data.h=223
				"shortcut":
					if int(level.id)%10>7:
						last_error="Il faut deux niveaux après le départ du passage dans le même monde."
						return
					for spec:Dictionary in level.fields:
						if spec.type in ["sanctuary","shortcut"]:
							last_error="Ce niveau possède déjà une salle annexe."
							return
					data.w=1800
					data.h=1610
					data.text="Passage azur"
					data.link="Azur"
					data.period=475
					data.value=mini(level.id+3,level.id-int(level.id)%10+9)
					data.to_x=data.x+1630
					data.to_y=data.y+880
				"sanctuary":
					data.w=1830
					data.h=1100
					data.text="Sanctuaire"
					data.link="Salle"
					data.period=530
				"lotus":
					data.w=156
					data.h=156
					data.period=183
					data.a=-31
					data.travel=47
					data.speed=972
				"planet":
					data.w=242
					data.h=242
					data.speed=374
				"nebula":
					data.w=1406
					data.h=601
				"eruption":
					data.w=1150
					data.h=880
					data.speed=99
					data.phase=44
				"rail":
					data.w=1450
					data.h=218
					data.speed=550
				"press":
					data.w=140
					data.h=420
					data.period=153
				"lagoon":
					data.w=823
					data.h=398
					data.dy=55
					data.period=271
				"cross":
					data.w=173
					data.h=224
					data.force=-324
				"bubbles":
					data.w=144
					data.h=272
					data.force=617
				"water","current":
					data.w=640
					data.h=270
					data.force=77 if kind=="current" else 0
				"gravity":
					data.w=855
					data.h=860
					data.force=0.56
				"wind","well":
					data.h=429
					data.force=-350
					data.a=0
				"vine":data.h=370
				"icicle":
					data.w=47
					data.h=105
					data.dy=248
					data.travel=235
					data.period=24
				"hunt":
					data.h=823
					data.w=1937
					data.speed=273
					data.phase=65
					data.a=495
				"boulder":
					data.h=174
					data.w=1744
					data.speed=414
					data.dy=0
					data.travel=29
				"swing":
					data.h=338
					data.w=56
					data.period=212
					data.travel=46
				"spikes","thorn","lava":data.h=34
				"mist","veil":
					data.w=180
					data.h=165
				"chain":
					data.travel=145
					data.period=212
					data.h=31
					data.w=31
				"vent":
					data.period=197
					data.h=347
					data.force=591
				"tide":
					data.dy=95
					data.period=217
					data.w=258
				"spark":
					data.w=32
					data.h=294
				"saw":
					data.w=80
					data.dx=0
					data.dy=38
			if kind in Fields.TIMED:
				data.period=165
				data.phase=0
		"items":
			match kind:
				"wisp":
					data.link="Salle"
					for field in level.fields:
						if field.type=="sanctuary":data.link=field.link
					data.value=1
					while level.items.any(func(other):return other.type=="wisp" and other.value==data.value):data.value+=1
				"mirror":
					data.a=1
				"star":
					data.value=0
					for i in 3:
						if not level.items.any(func(o): return o.type=="star" and o.value==i):
							data.value=i
							break
				"lever","key","orb","socket","torch","plate","gong","target":data.link="A"
				"rune","switch":
					data.link="A"
					data.value=1 if kind=="rune" else 354
				"portal","warp":
					data.to_x=data.x+430
					data.to_y=data.y
				"armadillo":data.value=480
				"bubble":data.value=600
				"snowdrop":data.value=650
				"sign","beacon":data.text="Attention au ravin !"
		"enemies":
			data.skin=1 if kind in ["orbit","float","fly","dive","sniper","beat"] else (2 if kind in ["guard","shoot","bastion","shield"] else 0)
			data.travel=33 if kind in ["beat","chomper"] else (167 if kind=="lancer" else 86)
			if kind=="chomper":
				data.dy=19
				data.period=182
			if kind=="roller":data.travel=24
	remember()
	if group=="fields" and kind=="shortcut":_create_course(data)
	if group=="surfaces" and kind=="pulley":
		var right:=data.duplicate()
		right.x+=345
		right.y+=95
		level[group].append(right)
	level[group].append(data)
	select(group,level[group].size()-1)

func _create_course(spec:Dictionary)->void:
	var x:int=spec.x
	var y:int=spec.y
	var gate:Dictionary=level.goal
	level.surfaces.append_array([
		{"type":"ledge","x":x+1,"y":y+1060,"w":303,"h":51},
		{"type":"ledge","x":x+505,"y":y+996,"w":158,"h":48,"link":spec.link,"value":1},
		{"type":"crumble","x":x+940,"y":y+845,"w":151,"h":48,"link":spec.link,"value":2},
		{"type":"ledge","x":x+1348,"y":y+953,"w":442,"h":51}
	])
	level.items.append_array([
		{"type":"warp","x":gate.x-200,"y":gate.y-43,"to_x":x+168,"to_y":y+1060,"link":spec.link},
		{"type":"warp","x":x+86,"y":y+1017,"to_x":gate.x-200,"to_y":gate.y}
	])

func _balance_id()->String:
	var occupied:={}
	for group in GROUPS:
		for item in level[group]:
			if item.has("link"):
				for slot in item.link.split("+"):occupied[slot]=true
	var n:=1
	while occupied.has("Poulie%d"%n):n+=1
	return "Poulie%d"%n

func partner() -> int:
	if section!="surfaces" or index<0 or selected().type!="pulley":return -1
	var id:String=selected().link
	for j in level.surfaces.size():
		var other:Dictionary=level.surfaces[j]
		if j!=index and other.type=="pulley" and other.link==id:return j
	return -1

func clone_selection() -> void:
	if index<0:return
	remember()
	var copy:=selected().duplicate(true)
	var other:=partner()
	if other>=0:
		var mate:Dictionary=level.surfaces[other].duplicate(true)
		var offset:=maxf(copy.x+copy.w,mate.x+mate.w)-minf(copy.x,mate.x)+96
		copy.link=_balance_id()
		mate.link=copy.link
		mate.x+=offset
		copy.x+=offset
		level.surfaces.append(mate)
	else:copy.x+=60
	level[section].append(copy)
	index=level[section].size()-1

func delete_selection() -> void:
	if index<0:return
	remember()
	var other:=partner()
	if other>=0:
		level.surfaces.remove_at(maxi(other,index))
		level.surfaces.remove_at(mini(other,index))
	else:level[section].remove_at(index)
	select("start")

func inspector() -> Dictionary:
	var meta:={}
	for field in ["id","name","hint","par","rev"]:
		meta[field]=level.get(field,1)
	meta.scenery=level.get("scenery",[]).duplicate(true)
	return meta

func update_from_json(text:String,metadata:=false) -> bool:
	var parser:=JSON.new()
	if parser.parse(text)!=OK or not parser.data is Dictionary:
		last_error="JSON • ligne %d • %s"%[parser.get_error_line(),parser.get_error_message()]
		return false
	var copy:=level.duplicate(true)
	var data:Dictionary=parser.data
	if metadata:
		if not data.has_all(["id","name","hint","par","rev"]) or not Route._number(data.id) or not Route._number(data.rev) or data.rev<1 or int(data.rev)!=data.rev:
			last_error="Métadonnées incomplètes ou révision invalide."
			return false
		for field in ["id","name","hint","par","rev"]:copy[field]=data[field]
		if data.has("scenery"):copy.scenery=data.scenery
		if int(copy.id)%10==9 and not copy.has("boss"):copy.boss={"x":copy.goal.x-180,"y":copy.goal.y}
		if int(copy.id)%10!=9:copy.erase("boss")
	elif index>=0:copy[section][index]=data
	else:copy[section]=data
	if not _safe(copy):return false
	if JSON.stringify(copy)!=JSON.stringify(level):
		remember()
		level=copy
		if not level.has(section):select("start")
	return true

func export_text() -> String:
	# Keep individual objects on one line to keep changes legible in Git.
	var lines:=PackedStringArray()
	for key in level:
		var head:String='  "' + key + '": '
		if not level[key] is Array:
			lines.append(head+JSON.stringify(level[key],"",false))
			continue
		var part:=PackedStringArray()
		for value in level[key]:part.append("    "+JSON.stringify(value,"",false))
		lines.append(head+"[\n"+",\n".join(part)+"\n  ]")
	return "{\n"+",\n".join(lines)+"\n}\n"

func write_file(file:String,content:String) -> bool:
	var global:=ProjectSettings.globalize_path(file)
	var temporary:=global+".atelier.tmp"
	var writer:=FileAccess.open(temporary,FileAccess.WRITE)
	if not writer:
		last_error="Écriture impossible • "+file
		return false
	writer.store_string(content)
	writer.flush()
	var ok:=writer.get_error()==OK
	writer.close()
	if not ok or FileAccess.get_file_as_string(temporary)!=content:
		last_error="Écriture incomplète • "+file
		return false
	if DirAccess.rename_absolute(temporary,global)!=OK:
		last_error="Renommage impossible • "+file
		return false
	return true

func save_copy(file:String,mark:=true) -> bool:
	var errors:=Route.validate(level,false)
	if errors:
		last_error=errors[0]
		return false
	if not file.to_lower().ends_with(".json"):
		last_error="Choisis un nom terminé par .json."
		return false
	if ProjectSettings.localize_path(file.simplify_path()).begins_with("res://levels/"):
		last_error="Utilise « Intégrer » pour modifier la campagne."
		return false
	if not write_file(file,export_text()):return false
	if mark:
		path=file
		original=JSON.stringify(level)
		dirty=false
	last_error=""
	return true

func integrate() -> bool:
	var id:=int(level.id)
	var errors:=Route.validate(level)
	if errors:
		last_error=errors[0]
		return false
	var catalog:Variant=JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG))
	if not catalog is Array or catalog.size()!=100:
		last_error="Catalogue de campagne illisible."
		return false
	var target:=Route.file_name(id)
	var old:=FileAccess.get_file_as_string(target)
	var old_level:=Route.read(id)
	if old_level.is_empty():
		last_error="Niveau d’origine illisible."
		return false
	var backup:="user://atelier-%02d-%d-%d.json"%[id,Time.get_unix_time_from_system(),Time.get_ticks_usec()]
	if not write_file(backup,old):return false
	level.erase("legacy_rev")
	level.rev=maxi(int(level.get("rev",1)),int(old_level.get("rev",1))+1)
	catalog[id]=Route.summary(level)
	if not write_file(target,export_text()):return false
	if not write_file(Route.CATALOG,JSON.stringify(catalog,"  ",false)+"\n"):
		write_file(target,old)
		return false
	reset(level,target)
	return true

class_name Azure
extends RefCounted

## Alternate exits are one continuous challenge. No rescue flag or loot
## is added. Dropping out restores the player's borrowed time bonuses.
var pads:Array[int]=[]
var old:={}

func _init(spec:Dictionary,data:Dictionary)->void:
	var area:=Route.box(spec)
	for i in data.surfaces.size():
		var tile:Dictionary=data.surfaces[i]
		if tile.has("value") and tile.get("link","")==spec.link and area.has_point(Route.point(tile)):
			pads.append(i)
	pads.sort_custom(func(a:int,b:int):return data.surfaces[a].value<data.surfaces[b].value)

func begin(g:Tour,hall:Sanctuary)->void:
	old={}
	for key in ["haste","shield","shell","rime","suds","feather","magnet","hp"]:
		old[key]=g.hero[key]
		if key!="hp":g.hero[key]=false if key=="feather" else 0
	_reset(g,hall)
	g.say("Pose-toi sur les balises dans l’ordre. Le chrono part à la première.",193)

func leave(g:Tour)->void:
	for key in old:g.hero[key]=old[key]
	old.clear()

func _reset(g:Tour,hall:Sanctuary)->void:
	hall.solved=false
	hall.progress=0
	hall.done=0
	hall.remaining=0
	hall.cleared=0
	hall.sparked=0
	g.hero.hp=old.hp
	for i in pads:
		var s:=g.stage.all[i]
		s.trigger=-1
		s.warning=0.
		s.enabled=true
		s.tick(g.t,g.switches)

func _retry(g:Tour,hall:Sanctuary,why:String)->void:
	_reset(g,hall)
	g.shots.clear()
	g.events.append(["warp",g.hero.pos])
	g.transport(hall.start)
	g.say(why+"  •  Réessaie ou reviens par le portail.",123)

func tick(g:Tour,hall:Sanctuary)->void:
	var h:=g.hero
	if h.pos.y>hall.bounds.end.y:
		_retry(g,hall,"Chute")
		return
	if h.hp<old.hp:
		_retry(g,hall,"Touché")
		return
	if hall.solved:return
	if hall.remaining>0:
		hall.remaining-=1
		if not hall.remaining:
			_retry(g,hall,"Temps écoulé")
			return
	var index:=hall.done
	if index<pads.size() and h.ground and h.ground.id==pads[index]:
		if not index:hall.remaining=hall.window
		hall.sparked=14
		hall.done+=1
		hall.progress=hall.done
		g.events.append(["wisp",h.pos,hall.done])
		if hall.done==pads.size():g.say("Rejoins l’arche azur !",73)
	if hall.done==hall.total and h.center().distance_to(hall.prize)<62:
		hall.solved=true
		hall.remaining=0
		hall.cleared=74
		g.shortcut=hall.to
		g.events.append(["dispel",hall.prize])

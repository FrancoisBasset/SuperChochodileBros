class_name Sanctuary
extends RefCounted

## A side room lives in the same level, so gems, lives and timers always
## have a single owner. Only the unfinished wisp sequence resets on a miss.
var to:=-1
var run:Azure
var bounds:Rect2
var name:String
var channel:String
var inside:=false
var solved:=false
var wisps:Array[int]=[]
var wardens:Array[Critter]=[]
var circuit:=PackedStringArray()
var prize:=Vector2.ZERO
var start:=Vector2.ZERO
var progress:=0
var remaining:=0
var window:=0
var sparked:=0
var cleared:=0
var age:=0
var total:=0
var done:=0
var held_outside:=""
var left:float
var right:float

func _init(spec:Dictionary,data:Dictionary,actors:Array[Critter])->void:
	bounds=Route.box(spec)
	name=spec.get("text","Sanctuaire")
	channel=spec.link
	window=int(spec.get("period",540))
	if spec.type=="shortcut":
		to=int(spec.value)
		prize=Vector2(spec.to_x,spec.to_y)
		run=Azure.new(spec,data)
		total=run.pads.size()
		return
	if spec.get("requires",""):circuit=spec.requires.split("+")
	for i in data.items.size():
		var entry:Dictionary=data.items[i]
		if entry.type=="wisp" and entry.link==channel:wisps.append(i)
		if entry.type=="secret" and entry.get("requires","")==channel:prize=Route.point(entry)
	wisps.sort_custom(func(a:int,b:int)->bool:return data.items[a].value<data.items[b].value)
	for foe in actors:
		if foe.channel==channel and foe.kind not in ["beat","roller"]:wardens.append(foe)
	total=wisps.size()+wardens.size()+circuit.size()

func relocate(g:Tour,destination:Vector2)->void:
	var entering:=bounds.has_point(destination)
	if entering==inside:return
	if entering:
		left=g.stage.left
		right=g.stage.right
		g.stage.left=bounds.position.x+Runner.HALF
		g.stage.right=bounds.end.x-Runner.HALF
		held_outside=g.hero.carrying
		g.hero.carrying=""
		start=destination
		age=0
		progress=0
		remaining=0
		cleared=0
		sparked=0
		solved=g.switches.has(channel)
		if run:
			run.begin(g,self)
		elif not solved:
			var intro:="Récupère les lucioles dans l’ordre."
			if wardens:intro="Élimine les gardes de la relique."
			if circuit:intro="Active les mécanismes de la salle."
			g.say(intro,116)
	else:
		# Return an unplaced room orb to its cradle. It must not
		# occupy the single carry slot in the main level.
		if g.hero.carrying:
			for i in g.data.items.size():
				var item:Dictionary=g.data.items[i]
				if item.type=="orb" and item.link==g.hero.carrying and bounds.has_point(Route.point(item)):
					g.taken.erase(i)
		if run:run.leave(g)
		g.hero.carrying=held_outside
		g.stage.left=left
		g.stage.right=right
		g.message_time=0
	g.shots.clear()
	inside=entering

func tick(g:Tour)->void:
	if not inside:return
	age+=1
	cleared=maxi(0,cleared-1)
	sparked=maxi(0,sparked-1)
	if run:
		run.tick(g,self)
		return
	var h:=g.hero
	if h.pos.y>bounds.end.y or h.pos.x<bounds.position.x-1 or h.pos.x>bounds.end.x+1:
		_retry(g)
		return
	if solved:return
	if remaining:
		remaining-=1
		if remaining==0:
			_retry(g)
			return
	if progress<wisps.size():
		var wisp:=Route.point(g.data.items[wisps[progress]])
		var touch:=wisp.clamp(h.body().position,h.pos+Vector2(Runner.HALF,0))
		if wisp.distance_squared_to(touch)<34*34:
			if not progress:remaining=window
			progress+=1
			sparked=14
			g.events.append(["wisp",wisp,progress])
			if progress==wisps.size():remaining=0
	done=progress
	for foe in wardens:done+=int(foe.dead)
	for key in circuit:done+=int(g.switches.has(key))
	if done==total:
		solved=true
		cleared=74
		g.switches[channel]=true
		g.events.append(["dispel",prize])
		g.say("La relique est libérée !",94)

func _retry(g:Tour)->void:
	if not solved:
		done-=progress
		progress=0
	remaining=0
	g.events.append(["warp",g.hero.pos])
	g.shots.clear()
	g.transport(start)
	g.say("Réessaie ou quitte la salle par le portail.",109)

func goal()->String:
	if run:return "Sortie "+Atlas.label(to) if solved else "Balises"
	if solved:return "Relique libérée"
	if wisps and progress<wisps.size():return "Lucioles"
	if wardens:return "Gardes"
	return "Mécanismes"

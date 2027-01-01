extends SceneTree

var errors := 0
var wins := 0
var full := 0
var steps := 0
var routes := {}
var trace := false
var blaze := false
var pace := false
var by_world := {}
var option := 0
var resume := false
var restarted := 0
var expected := 0
var crystals := 0
var lives := 0
var stars := 0
var secrets := 0
var catalog: Array
var branches:={}
var alternate:=false

func _init() -> void:
	var list := OS.get_cmdline_user_args()
	trace = list.has("trace")
	alternate=list.has("azure")
	if alternate:branches=Route.load_file("res://tests/azure.json")
	blaze = list.has("blaze")
	pace = blaze and list.has("pace")
	resume = list.has("resume")
	routes = Route.load_file("res://tests/routes.json")
	catalog = JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG))
	if catalog.size()!=100 or routes.size()!=100 or Blaze.rules.size()!=100:
		printerr("Atlas et itinéraires incomplets")
		quit(1)
		return
	var ids := []
	for value in list:
		if value.is_valid_int():
			ids.append(int(value))
		if value.begins_with("v="):
			option = int(value.trim_prefix("v="))
	if ids.is_empty():
		if alternate:
			for id in 100:
				if catalog[id].has("shortcut"):ids.append(id)
		else:ids = range(100)
	if alternate and (blaze or not ids or branches.size()!=10):
		printerr("Les dix passages azur se vérifient en Aventure.")
		quit(1)
		return
	var signatures := {}
	for id in ids:
		if id<0 or id>=catalog.size() or (alternate and (not branches.has(str(id)) or not catalog[id].has("shortcut"))):
			printerr("FORMAT Trajet inconnu ",id)
			errors+=1
			continue
		var d := Route.read(id)
		var bad := Route.validate(d)
		if not Blaze.valid(Blaze.rules[id]):bad.append("Brasier invalide")
		if not bad and catalog[id] != JSON.parse_string(JSON.stringify(Route.summary(d))):
			bad.append("Index des niveaux périmé")
		if not bad.is_empty():
			print("FORMAT ",id," ",bad)
			errors += 1
			continue
		var signature := JSON.stringify(d.surfaces).sha256_text()
		if signatures.has(signature) or int(d.id)!=id:
			print("DUPLICATE ",id)
			errors += 1
			continue
		signatures[signature] = true
		if not list.has("format"):
			run(id,d)
	if pace:
		for w in by_world:
			var s:Dictionary=by_world[w]
			var margins:Array=s.margins
			margins.sort()
			var median:float=(margins[margins.size()/2]+margins[(margins.size()-1)/2])*.5
			print("PACE %02d   %d trials   %d goals   %d jumps   %d hits   %.1f%% time left (median)" % [w+1,margins.size(),s.rules.size(),s.leaps,s.hits,median])
	if resume:
		print("RESUME %d/%d checkpoints" % [restarted,expected])
		if restarted!=expected:
			errors += 1
	if not list.has("format"):
		print("TREASURE %d stars, %d relics, %d shards, %d extra lives"%[stars,secrets,crystals,lives])
	print(("BRASIER" if blaze else "CAMPAIGN")+" %d/%d won, %d perfect, %d ticks, %d problems" % [wins,ids.size(),full,steps,errors])
	quit(1 if errors else 0)

func run(id: int,d: Dictionary) -> void:
	var plan: Array = routes[str(id)]
	if alternate:plan=plan.slice(0,-1)+branches[str(id)]
	var g := Tour.new(d,{},blaze)
	var p := CampaignPilot.new(g,plan,trace,option)
	var flags := {}
	var jumps:=0
	if resume:
		for item in d.items:
			if item.type=="checkpoint":expected+=1
	while g.state==Tour.State.PLAY and p.idx<plan.size() and p.error.is_empty() and g.time<30000:
		p.update()
		if pace:
			for event in g.events:
				if event[0]=="jump" or event[0]=="double":jumps+=1
		if resume and g.flag!=-1 and not flags.has(g.flag):
			flags[g.flag]=[p.idx, JSON.parse_string(JSON.stringify(g.last_save))]
	steps += g.time
	if blaze and (g.state!=Tour.State.WON or not g.blaze.done() or g.hero.lives!=1 or g.deaths or g.blaze.remaining<=0):
		print("BRASIER FAIL %02d @%d %s %s t=%d left=%d"%[id,p.idx,g.blaze.failure,g.blaze.status(),g.time,g.blaze.remaining])
		errors+=1
		return
	if g.state!=Tour.State.WON or (alternate and g.shortcut!=catalog[id].shortcut) or (not alternate and g.shortcut!=-1):
		var cause := p.error if p.error else ("chute" if g.hero.hp>0 else "vie")
		print("FAIL %02d @%d %s %s pos=%s hp=%d t=%d %s" % [id,p.idx,cause,plan[p.idx] if p.idx<plan.size() else {},g.hero.pos,g.hero.hp,g.time,g.prompt])
		errors += 1
		return
	if alternate:print("AZUR %02d -> %02d    %d ticks"%[id,g.shortcut,g.sanctuary.age])
	if pace:
		if not by_world.has(g.world):
			by_world[g.world]={"leaps":0,"hits":0,"margins":[],"rules":{}}
		var s:Dictionary=by_world[g.world]
		s.leaps+=jumps
		s.hits+=g.hero.hits
		s.margins.append(100.0*g.blaze.remaining/g.blaze.limit)
		s.rules[g.blaze.goal]=true
	wins += 1
	var lost := []
	crystals+=g.shards
	stars+=Journal.count(g.stars)
	secrets+=int(g.secret)
	for i in d.items.size():
		var it: Dictionary = d.items[i]
		if it.type not in ["secret","star","shard","life","magnet","haste","shield"]:continue
		if not g.taken.has(i):lost.append([it.type,it.x,it.y])
		elif it.type=="life":lives+=1
	if g.stars!=7 or not g.secret or lost:
		print("MISS %02d %s" % [id,lost])
		errors += 1
		return
	full += 1
	if resume:
		for mark in flags.values():
			verify_save(d,plan,mark[0],mark[1])
	if trace:
		print("OK ",id," ",g.result())

func verify_save(d:Dictionary,plan:Array,at:int,saved:Dictionary) -> void:
	var g:=Tour.new(d,saved)
	if g.flag!=saved.flag or g.time!=saved.time or g.stars!=saved.stars or g.hero.pos!=Route.point(d.items[g.flag]) or not g.hero.ground:
		print("RESTORE ERROR %02d @%d"%[d.id,at])
		errors+=1
		return
	var p:=CampaignPilot.new(g,plan,trace,option)
	p.idx=at
	while g.state==Tour.State.PLAY and p.idx<plan.size() and p.error.is_empty() and g.time<30000:
		p.update()
	steps+=g.time-int(saved.time)
	if g.state!=Tour.State.WON or g.stars!=7 or not g.secret or (alternate and g.shortcut!=catalog[int(d.id)].shortcut):
		print("RESUME FAIL %02d from=%d @%d %s %s pos=%s hp=%d t=%d stars=%d relic=%d %s" % [d.id,at,p.idx,p.error,plan[p.idx] if p.idx<plan.size() else {},g.hero.pos,g.hero.hp,g.time,g.stars,int(g.secret),g.prompt])
		errors+=1
		return
	restarted+=1

extends SceneTree

var errors := 0
var wins := 0
var full := 0
var steps := 0
var routes := {}
var trace := false
var option := 0

func _init() -> void:
	var list := OS.get_cmdline_user_args()
	trace = list.has("trace")
	routes = Route.load_file("res://tests/routes.json")
	var ids := []
	for value in list:
		if value.is_valid_int():
			ids.append(int(value))
		if value.begins_with("v="):
			option = int(value.trim_prefix("v="))
	if ids.is_empty():
		ids = range(100)
	var signatures := {}
	for id in ids:
		var d := Route.read(id)
		var bad := Route.validate(d)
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
	print("CAMPAIGN %d/%d won, %d perfect, %d ticks, %d problems" % [wins,ids.size(),full,steps,errors])
	quit(1 if errors else 0)

func run(id: int,d: Dictionary) -> void:
	var plan: Array = routes[str(id)]
	var g := Tour.new(d)
	var p := CampaignPilot.new(g,plan,trace,option)
	while g.state==Tour.State.PLAY and p.idx<plan.size() and p.error.is_empty() and g.time<30000:
		p.update()
	steps += g.time
	if g.state!=Tour.State.WON:
		var cause := p.error if p.error else ("chute" if g.hero.hp>0 else "vie")
		print("FAIL %02d @%d %s %s pos=%s hp=%d t=%d %s" % [id,p.idx,cause,plan[p.idx] if p.idx<plan.size() else {},g.hero.pos,g.hero.hp,g.time,g.prompt])
		errors += 1
		return
	wins += 1
	if g.stars!=7 or not g.secret:
		var lost := []
		for i in d.items.size():
			var it: Dictionary = d.items[i]
			if it.type in ["secret","star"] and not g.taken.has(i):
				lost.append([it.type,it.x,it.y])
		print("MISS %02d %s" % [id,lost])
		errors += 1
		return
	full += 1
	if trace:
		print("OK ",id," ",g.result())

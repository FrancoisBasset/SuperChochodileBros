extends SceneTree

## Verify the union of the normal campaign and the optional detours. Each
## detour starts on frame zero and uses exactly the same controls as the
## main run up to the fork, then a short list of recorded inputs. Never
## restore or copy the player, actors, timers, terrain or inventory.
var reached:=0
var count:=0
var detours:=0
var ticks:=0
var errors:=0

func _init() -> void:
	var routes:=Route.load_file("res://tests/routes.json")
	var branches:=Route.load_file("res://tests/branches.json")
	var list:=OS.get_cmdline_user_args()
	var selected:=[]
	for value in list:
		if value.is_valid_int():selected.append(int(value))
	if not selected:selected=range(100)
	for id in selected:
		var key:=str(id)
		if not branches.has(key) or not routes.has(key):
			printerr("FAIL missing routes for ",id)
			errors+=1
			continue
		verify(Route.read(id),routes[key],branches[key])
		if id%10==9:print("Coins through world ",id/10+1," • ",reached,"/",count)
	print("COINS %d/%d, %d detours, %d ticks, %d problems"%[reached,count,detours,ticks,errors])
	quit(1 if errors or not count or reached!=count else 0)

func verify(level:Dictionary,plan:Array,paths:Array) -> void:
	var g:=Tour.new(level)
	var p:=CampaignPilot.new(g,plan)
	var tape:=PackedVector2Array()
	while g.state==Tour.State.PLAY and p.idx<plan.size() and not p.error and g.time<30000:
		p.update()
		tape.append(Vector2(p.horizontal,p.buttons))
	if g.state!=Tour.State.WON:
		printerr("FAIL unfinished coin route ",level.id)
		errors+=1
		return
	var found:=g.taken.duplicate()
	for panel in g.stage.all:
		if panel.kind!="cache":continue
		if not panel.used:
			printerr("FAIL unopened cache ",level.id," at ",panel.original.position)
			errors+=1
		if panel.link not in ["heart","shield"]:
			count+=5
			if panel.used:reached+=5
	ticks+=g.time
	for path in paths:
		var branch:=Tour.new(level)
		var fork:=int(path[0])
		if fork<0 or fork>=tape.size():
			printerr("FAIL invalid fork ",level.id," at ",fork)
			errors+=1
			continue
		for i in fork:
			branch.step(tape[i].x,int(tape[i].y))
		for chord in path[1]:
			for n in int(chord[0]):
				branch.step(chord[1],int(chord[2]))
		detours+=1
		ticks+=branch.time
		if not (branch.state==Tour.State.WON or (branch.state==Tour.State.PLAY and (branch.hero.ground or branch.hero.swimming))):
			printerr("FAIL unsafe detour ",level.id," after ",fork)
			errors+=1
			continue
		found.merge(branch.taken)
	for i in level.items.size():
		if level.items[i].type!="coin":continue
		count+=1
		if found.has(i):
			reached+=1
		else:
			printerr("FAIL missing coin ",level.id," #",i," at ",Route.point(level.items[i]))
			errors+=1

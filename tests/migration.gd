extends SceneTree

## The writer runs inside the archived project (1.0.1 or 2.0.0). The reader runs with
## the current code and its own control markers for the new geometry.
var folder:=OS.get_environment("SCB_UPGRADE").trim_suffix("/")
var saves:=0
var failures:=0
var ticks:=0
var history:=Journal.new("")
var finishes:=0
var retries:=0
var phases:={}

func _init()->void:
	var args:=OS.get_cmdline_user_args()
	var writing:=args.has("write")
	if not folder.is_absolute_path() or not DirAccess.dir_exists_absolute(folder) or (writing and not DirAccess.get_files_at(folder).is_empty()):
		printerr("FAIL dossier de migration invalide")
		quit(1)
		return
	var plans:=Route.load_file("res://tests/routes.json")
	var ids:=[]
	for key in args:
		if key.is_valid_int():ids.append(int(key))
	if not ids:ids=range(100)
	var expected:=0
	for id in ids:
		var level:=Route.read(id)
		for item in level.items:
			if item.type=="checkpoint":expected+=1
		if writing:record(id,level,plans[str(id)])
		else:resume(id,level,plans[str(id)],args.has("trace"))
		if (id+1)%10==0:print("Monde ",(id+1)/10," • ",saves," drapeaux, ",failures," échecs")
	if not writing:print("LEGACY ",finishes," wins, ",retries," timing retries, start delays in ticks ",phases)
	print("MIGRATION %s %d/%d checkpoints, %d ticks, %d problems"%["write" if writing else "read",saves,expected,ticks,failures])
	quit(0 if saves==expected and failures==0 else 1)

func record(id:int,d:Dictionary,data:Array)->void:
	var game:=Tour.new(d)
	var pilot:=CampaignPilot.new(game,data)
	var prev:=-1
	while game.state==Tour.State.PLAY and not pilot.error and pilot.idx<data.size() and game.time<30000:
		pilot.update()
		ticks+=1
		if game.flag!=prev:
			prev=game.flag
			var profile:=Journal.new(folder+"/%d-%d.save"%[id,prev])
			if profile.prefs.has("model"):profile.prefs.model=(id%2==0)
			profile.prefs.music=75
			profile.prefs.lefty=true
			profile.levels=history.levels.duplicate(true)
			profile.wins=history.wins
			profile.refresh()
			profile.played=game.time
			profile.checkpoint=game.last_save.duplicate(true)
			if not profile.save():failures+=1
			saves+=1
	if game.state!=Tour.State.WON:failures+=1
	# Persist the archived game's own record format. A raw level result can
	# include sentinel values such as shortcut = -1 which never go to disk.
	history.finish(id,game.result())

func resume(id:int,d:Dictionary,data:Array,trace:bool)->void:
	for index in d.items.size():
		var marker:Dictionary=d.items[index]
		if marker.type!="checkpoint":continue
		var file:="%d-%d.save"%[id,index]
		var profile:=Journal.new(folder+"/"+file)
		var snap:=profile.checkpoint
		if profile.prefs.has("model") or profile.prefs.get("outline")!=false:
			printerr("FAIL legacy hero setting ",file)
			failures+=1
		if not profile.open(id) or profile.wins!=id or profile.stats.stars!=3*id or profile.recovered or not profile.prefs.lefty or profile.prefs.music!=75 or not Tour.accepts(d,snap) or snap.flag!=index:
			printerr("FAIL profile ",file)
			failures+=1
			continue
		var game:=Tour.new(d,snap)
		var pilot:=CampaignPilot.new(game,data,trace)
		pilot.idx=data.find_custom(func(step):return step.get("do")=="flag" and step.x==marker.x)
		if pilot.idx<0 or game.flag!=index or game.time!=profile.played or game.hero.lives!=snap.lives or not game.hero.ground or game.stars!=snap.stars or game.coins!=snap.coins or game.shards!=snap.shards or game.secret!=snap.secret:
			printerr("FAIL checkpoint ",file)
			failures+=1
			continue
		# Older clocks put hazards and moving decks at different points
		# of their cycles. Retry with only a short wait at the flag.
		var first:=pilot.idx
		for delay:int in [0,17,31,49,66,79,98,118,144]:
			if delay:
				retries+=1
				game=Tour.new(d,snap)
				pilot=CampaignPilot.new(game,data,trace)
				pilot.idx=first
				for i in delay:
					game.step(0,0)
					ticks+=1
			while game.state==Tour.State.PLAY and not pilot.error and pilot.idx<data.size() and game.time<30000:
				pilot.update()
				ticks+=1
			if game.state==Tour.State.WON and game.stars==7 and game.secret:
				phases[delay]=phases.get(delay,0)+1
				finishes+=1
				break
		if game.state!=Tour.State.WON or game.stars!=7 or not game.secret:
			printerr("FAIL ",file," @",pilot.idx," ",data[pilot.idx] if pilot.idx<data.size() else {}," ",pilot.error," t=",game.time," stars=",game.stars," secret=",game.secret," p=",game.hero.pos," hp=",game.hero.hp)
			failures+=1
		saves+=1

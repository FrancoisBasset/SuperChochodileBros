class_name Tour
extends RefCounted

## Deterministic gameplay kernel, independent of display, filesystem, sound and UI.
## One call consumes one input sample. Consumers read events before the next tick.
enum State { PLAY, FALL, WON, LOST }
const ASSIST_RANGE := 459.0
const POINTS := {"coin":10,"shard":90,"star":600,"secret":1250}
const USE_ITEMS := ["lever","orb","socket","portal","warp","switch","rune","sign"]
const CLUES := {
	"lever":"Action • Basculer le levier","orb":"Action • Porter l’orbe",
	"socket":"Action • Déposer l’orbe","portal":"Action • Traverser","warp":"Action • Explorer",
	"switch":"Action • Alimenter le pont","rune":"Action • Lire la rune",
	"target":"Vise le centre avec un Roulon.","plate":"Plonge sur la dalle","torch":"Vise la vasque avec une flamme",
	"gong":"Frappe le gong en glissant","sign":"Action • Lire"
}
var hero := Runner.new()
var stage: Terrain
var foam:=Foam.new()
var sanctuary:Sanctuary
var shortcut:=-1
var boss: Guardian
var enemies: Array[Critter] = []
var shots: Array[Shot] = []
var data: Dictionary
var world: int
var id: int
var state := State.PLAY
var t := 0
var time := 0
var deaths := 0
var pending := 0
var switches := {}
var timed := {}
var taken := {}
var events := []
var last_save := {}
var flag := -1
var coins := 0
var awarded_coins := 0
var stars := 0
var shards := 0
var secret := false
var defeated := 0
var prompt := ""
var near := -1
var message := ""
var message_time := 0
var gate_message := 0
var start: Vector2
var camera_cut := false
var control := Drive.new()
var _checkpoint_pending := false
var _version: String
var combo:=0
var peak:=0
var style_points:=0
var combo_left:=0
var rings:={}
var chases:={}
var hunts:Array[Pursuit]=[]
var drops:={}
var volcanoes:={}
var fresh:=true
var at_rest:=true
var sentries:={}
var blaze:Blaze

func _init(level: Dictionary, saved := {}, trial:=false) -> void:
	data = level
	id = int(level.id)
	world = floori(id/10.0)
	_version = str(level.get("rev",1))
	_create_stage()
	start = stage.start
	hero.spawn(start,stage)
	if trial:
		blaze=Blaze.new(id)
		hero.lives=1
	last_save = snapshot()
	if not trial and accepts(level,saved):
		fresh=false
		last_save = saved.duplicate(true)
		if saved.rev!=_version:
			# Items still have their original indices. Some crates and panes have
			# become platforms underneath optional paths that must remain usable.
			last_save.broken=last_save.broken.filter(func(i):return data.surfaces[int(i)].type in ["crate","glass","melt","crust"])
			last_save.rev=_version
		_restore(last_save)
		time = int(saved.time)
		deaths = int(saved.deaths)
		hero.lives = int(saved.lives)

func _create_stage() -> void:
	shortcut=-1
	foam=Foam.new()
	stage = Terrain.new(data)
	enemies.clear()
	sentries.clear()
	for i in data.enemies.size():
		var foe:=Critter.new(data.enemies[i],world,i)
		if foe.kind in ["walk","guard","dash"]:
			for ramp:Platform in stage.surfaces(foe.home.x):
				if ramp.rise and ramp.rect.position.x<foe.home.x and ramp.rect.end.x>foe.home.x and absf(foe.home.y-ramp.top(foe.home.x))<2.0:
					foe.slope=ramp
					break
		enemies.append(foe)
		if foe.kind=="lancer" and foe.channel:
			if not sentries.has(foe.channel):sentries[foe.channel]=[]
			sentries[foe.channel].append(foe)
	hunts.clear()
	for i in data.fields.size():
		var field:Dictionary=data.fields[i]
		if field.type in ["sanctuary","shortcut"]:
			sanctuary=Sanctuary.new(field,data,enemies)
		if field.type=="hunt":
			hunts.append(Pursuit.new(field,i,stage))
	if data.has("boss"):
		boss = Guardian.new(world,Route.point(data.boss),true)
		if world==9:boss.sky=Constellation.new(boss.anchor,stage)
	shots.clear()
	stage.tick(0,{})

static func accepts(level: Dictionary,s: Dictionary) -> bool:
	if not level.has_all(["id","enemies","surfaces","items"]) or s.get("id",-1)!=level.id:
		return false
	# Campaign edits preserve pickup and flag indices. Workshop integrations
	# invalidate old checkpoints unless an explicit migration is supplied.
	var version:=str(level.get("rev",1))
	var previous:bool=level.has("legacy_rev") and s.get("rev","")==str(level.legacy_rev)
	if s.get("rev","")!=version and not previous:
		return false
	if not s.has_all(["flag","stars","coins","shards","secret","dead","taken","switches","broken","carrying","time","deaths","lives","tick"]):
		return false
	if not s.secret is bool or not s.carrying is String or not s.switches is Dictionary:
		return false
	for key in ["flag","stars","coins","shards","time","deaths","lives","tick"]:
		if not Journal._integer(s[key]):return false
	var max_coins:int=level.items.size()+Route.prizes(level)
	if s.lives<1 or s.tick>s.time or s.stars>7 or s.coins>max_coins or s.shards>level.items.size():
		return false
	if not Journal._integer(s.get("awarded_coins",0),max_coins/50):
		return false
	for key in ["style","peak","hits"]:
		if s.has(key) and not Journal._integer(s[key]):return false
	for key in s.switches:
		if not key is String or not s.switches[key] is bool or not s.switches[key]:
			return false
	var mapping:={"dead":"enemies","broken":"surfaces","taken":"items"}
	for key in mapping:
		if not s[key] is Array:return false
		var count:int=level[mapping[key]].size()
		if s[key].size()>count:return false
		for i in s[key]:
			if not Journal._integer(i,count-1):return false
	if s.has("spent"):
		if not s.spent is Array or s.spent.size()>level.surfaces.size():return false
		for i in s.spent:
			if not Journal._integer(i,level.surfaces.size()-1) or level.surfaces[int(i)].type!="cache":return false
	var index := int(s.flag)
	return index<level.items.size() and level.items[index].type=="checkpoint"

func snapshot() -> Dictionary:
	var dead := []
	var broken := []
	for i in enemies.size():
		if enemies[i].dead:
			dead.append(i)
	for s in stage.all:
		if s.broken:
			broken.append(s.id)
	var spent:=[]
	for panel in stage.all:
		if panel.kind=="cache" and panel.used:spent.append(panel.id)
	var persistent := switches.duplicate()
	for k in timed:
		persistent.erase(k)
	return {"id":id,"rev":_version,"spent":spent,"peak":peak,"style":style_points,"hits":hero.hits,"time":time,"tick":t,"deaths":deaths,"lives":hero.lives,
		"flag":flag,"stars":stars,"coins":coins,"awarded_coins":awarded_coins,
		"shards":shards,"secret":secret,"dead":dead,
		"broken":broken,"taken":taken.keys(),"switches":persistent,"carrying":hero.carrying}

func _restore(s: Dictionary) -> void:
	_create_stage()
	t = int(s.tick)
	flag = int(s.flag)
	start = Route.point(data.items[flag]) if flag >= 0 else stage.start
	style_points=int(s.get("style",0))
	peak=int(s.get("peak",0))
	hero.hits=maxi(hero.hits,int(s.get("hits",0)))
	combo=0
	combo_left=0
	rings.clear()
	chases.clear()
	drops.clear()
	volcanoes.clear()
	stars = int(s.stars)
	coins = int(s.coins)
	awarded_coins = int(s.get("awarded_coins",coins/50))
	shards = int(s.shards)
	secret = bool(s.secret)
	taken.clear()
	for key in s.taken:
		taken[int(key)] = true
	switches = s.switches.duplicate()
	timed.clear()
	defeated = 0
	for i in s.dead:
		if int(i) >= 0 and int(i) < enemies.size():
			enemies[int(i)].dead = true
			defeated += 1
	for i in s.broken:
		if int(i) >= 0 and int(i) < stage.all.size():
			stage.all[int(i)].smash()
	for i in s.get("spent",[]):stage.all[int(i)].used=true
	stage.tick(t, switches)
	hero.spawn(start,stage)
	hero.carrying = s.carrying
	hero.invul = 85
	at_rest=true
	camera_cut = true
	message_time = 0
	control.reset()

func result() -> Dictionary:
	var bounty := 2500 if boss and boss.dead else (3200 if shortcut>=0 else 0)
	var bonus := maxi(0,int(data.par*60-time)) / 6
	var score := style_points+coins*POINTS.coin+Journal.count(stars)*POINTS.star+shards*POINTS.shard+defeated*75+int(secret)*POINTS.secret+bounty+bonus+hero.hp*100
	return {"id":id,"shortcut":shortcut,"coins":coins,"stars":stars,"shards":shards,"secret":secret,"time":time,"score":score,
		"album":Album.bag(self) if not blaze else {},"peak":peak,"rev":_version,"continuous":fresh and not deaths,"blaze":blaze!=null}

func step(axis: float, held: int) -> void:
	events.clear()
	camera_cut = false
	if state == State.FALL:
		pending -= 1
		if pending <= 0:
			if hero.lives <= 0:
				state = State.LOST
				events.append(["lost",hero.pos])
			else:
				_restore(last_save)
				state = State.PLAY
				events.append(["return",hero.pos])
		return
	if state != State.PLAY:
		return
	t += 1
	time += 1
	message_time = maxi(0,message_time-1)
	gate_message = maxi(0,gate_message-1)
	combo_left=maxi(0,combo_left-1)
	if combo_left==0:combo=0
	control.sample(axis,held)
	if at_rest and (held or axis or hero.pos.distance_squared_to(start)>16):at_rest=false
	for k in timed.keys():
		if t >= int(timed[k]):
			switches.erase(k)
			timed.erase(k)
	stage.tick(t,switches,hero,events)
	_catapult()
	var env := Fields.environment(stage,data,hero,t,switches)
	if boss and not in_room():
		boss.step(hero,shots,events)
		if boss.active and not boss.dead:
			stage.left = boss.anchor.x+Guardian.WEST
			stage.right = boss.anchor.x+Guardian.EAST
			env.flow = boss.fx.x
			if boss.locked():boss.ward.terrain(env,hero)
			if boss.fx.y and hero.pos.x > boss.pos.x-145:
				env.wind = boss.fx.y
		else:
			stage.left = stage.start.x-110
			stage.right = stage.goal.x+168
	if control.pressed & Drive.USE:
		# A contextual action has priority, including during a jump.
		for index in stage.items(hero.pos.x):
			var item:Dictionary=data.items[index]
			if item.type in USE_ITEMS and not taken.has(index) and not hidden(item) and hero.center().distance_to(Route.point(item))<116:
				env.use=true
				break
	var previous:=hero.pos
	hero.tick(t,control,stage,env,events)
	if hero.suds or foam.ttl:foam.tick(hero,previous,events)
	if boss and boss.aligning():boss.sky.contact(hero,shots,events)
	if boss and boss.locked():
		boss.ward.contact(hero,previous,stage,events)
	var jumped:=false
	for e in events:
		if e[0] in ["jump","double"]:jumped=true
		if e[0]=="catch":
			var line:String=data.fields[e[2]].get("link","")
			if line and not switches.has(line):
				switches[line]=true
				events.append(["petal",e[1]])
		if e[0] in ["fire","nova"]:
			_breathe(e[1],e[2],e[0]=="nova")
		if e[0]=="cache":
			_reward(e[1],e[2])
		if e[0] == "impact":
			_shock(e[1])
	if jumped:_flip()
	_fields_and_pickups()
	_projectiles()
	_enemies()
	if sentries:_sentries()
	if in_room():sanctuary.tick(self)
	if boss and boss.active and not boss.dead:
		_guardian()
		# Projectiles emitted by the defence close with it. An already
		# parried meteor flies back on the ritual arc from the interception.
		if boss.ward and boss.ward.burst==35:shots.clear()
	# A broken seal releases a healing spark. Phase changes are also a short respite.
	if boss and boss.transition == 67 and hero.hp > 0:
		hero.hp = mini(Runner.MAX_HP,hero.hp+1)
		hero.haste = 310
		events.append(["heal",hero.pos])
		if world == 9:
			hero.shield = 780
			events.append(["shield",hero.center()])
			say("Les neuf sceaux te protègent !",96)
		else:
			say("Sceau brisé • Une étincelle te soigne !",96)
	_chain()
	if blaze:
		blaze.tick(self)
		if blaze.failure:
			_failed_trial(blaze.failure)
			return
	if hero.hp <= 0 or (not in_room() and stage.fell(hero.pos)):
		_fall()
		return
	if _checkpoint_pending:
		_checkpoint_pending = false
		last_save = snapshot()
		events.append(["checkpoint",start])
	if shortcut>=0 or (not in_room() and hero.pos.x >= stage.goal.x-35 and absf(hero.pos.y-stage.goal.y)<176 and (not boss or boss.dead)):
		if blaze and not blaze.done():
			_failed_trial("goal")
			return
		state = State.WON
		hero.vel = Vector2.ZERO
		events.append(["win",sanctuary.prize if shortcut>=0 else stage.goal])

func say(text: String, ticks := 182) -> void:
	message = text
	message_time = ticks

func _failed_trial(reason:String)->void:
	blaze.failure=reason
	state=State.LOST
	events.append(["lost",hero.pos])

func _fall() -> void:
	if blaze:blaze.failure="fall"
	state = State.FALL
	pending = 53
	hero.lives -= 1
	deaths += 1
	_checkpoint_pending = false
	last_save.lives = maxi(1,hero.lives)
	last_save.time = time
	last_save.deaths = deaths
	# A life is consumed immediately. Its source cannot reappear at every retry.
	# Coins themselves still roll back, so records reflect a single traversal.
	last_save.awarded_coins=awarded_coins
	for index in taken:
		if data.items[index].type=="life" and not last_save.taken.has(index):
			last_save.taken.append(index)
	events.append(["fall",hero.pos])

func _reward(p:Vector2,s:Platform)->void:
	var amount:=Album.BONUS
	if s.link=="heart":
		hero.hp=mini(Runner.MAX_HP,hero.hp+1)
		events.append(["heal",p])
	elif s.link=="shield":
		hero.shield=420
		events.append(["shield",p])
	else:
		_gain(amount)
		events.append(["prize",p,amount])

func _gain(amount:int)->void:
	coins+=amount
	if coins/50>awarded_coins:
		awarded_coins=coins/50
		if not blaze:hero.lives+=1
		events.append(["life",hero.pos])

func _chain()->void:
	var add:=0
	for e in events:
		match e[0]:
			"hurt":
				combo=0
				combo_left=0
				return
			"poof","kick","vault","prize","strike","ring","parry","shatter","sling","chime","petal","liberate","weigh","dispel","bloom","thread","bore","kindle","chill","carom","splinter":
				add+=1
	if add:
		combo+=add
		peak=maxi(combo,peak)
		combo_left=135
		if combo>1:
			var earned:=mini(10,combo)*75
			style_points+=earned
			events.append(["combo",hero.center(),earned])

func _breathe(p: Vector2, d: float,charged:bool) -> void:
	var v := Vector2(d*692,0)
	if boss and boss.active and not boss.dead and not boss.locked() and not boss.aligning() and (boss.weak().x-p.x)*d>0 and (p.distance_to(boss.weak())<ASSIST_RANGE or (charged and p.distance_to(boss.weak())<673.0)):
		v = p.direction_to(boss.weak())*706
	else:
		var best := 315.0
		if boss and boss.locked() and boss.ward.kind in ["bud","cage","lens"]:
			var dest:=boss.ward.at-p
			if dest.x*d>0 and absf(dest.y)<(53 if boss.ward.kind=="bud" else 86) and absf(dest.x)<552:v=dest.normalized()*692
		for i in stage.items(p.x):
			var item: Dictionary = data.items[i]
			if item.type != "torch" or taken.has(i):
				continue
			var diff := Route.point(item)-p
			if diff.x*d > 0 and absf(diff.y)<130 and diff.length()<best:
				v = diff.normalized()*692
				best = diff.length()
		if best==315.0:
			best=470.0 if not charged else 630.0
			for bud in stage.buds:
				if bud.heat>0 and bud.warning<=0:continue
				var diff:=bud.bud()-p
				if diff.x*d>31 and absf(diff.y)<171 and diff.length()<best:
					v=diff.normalized()*692
					best=diff.length()
	var track:=-1
	if hero.rime:
		# Prefer a living spring in front, even during a high rebound.
		# Frozen flowers are transparent to subsequent ice shots.
		var gap:=762.0 if charged else 568.0
		for n in enemies.size():
			var mouth:Critter=enemies[n]
			if mouth.kind!="chomper" or mouth.chill or mouth.dead:continue
			var diff:=mouth.pos-Vector2(0,34)-p
			var distance:=diff.length()
			if diff.x*d>=-16 and absf(diff.y)<564 and distance<gap:
				gap=distance
				track=n
				v=diff.normalized()*798
	if control.held & Drive.UP and not hero.climbing:
		v=Vector2(d*491,-497)
		track=-1
	if hero.planet>=0:v=v.rotated(hero.angle)
	var flame:=Shot.new("fire",p,v,12,44)
	flame.cold=hero.rime>0
	flame.fruit=track
	if charged:
		if hero.suds:foam.blow(hero,stage,events)
		flame.power=3
		flame.radius=22
		flame.time=58
		flame.vel*=1.24
	shots.append(flame)

func _shock(p: Vector2) -> void:
	for enemy in enemies:
		if p.distance_to(enemy.pos)<122 and enemy.strike(2,events):
			defeated += 1
	for s: Platform in stage.surfaces(p.x):
		if s.kind in ["crate","glass","crust"] and s.enabled and s.rect.grow(85).has_point(p):
			s.smash()
			events.append(["break",s.rect.get_center()])
	if boss and p.distance_to(boss.weak()) < 112:
		boss.hit(boss.weak(),2,shots,events)

func _guard_message() -> void:
	for s: Platform in stage.surfaces(hero.pos.x):
		if s.kind == "gate" and s.enabled and s.rect.grow(70).has_point(hero.pos):
			var left := 0
			for c in s.link.split("+"):
				left += int(not switches.has(c))
			if left > 0:
				prompt = "Porte • %d circuit%s à activer" % [left, "s" if left>1 else ""]
				return

func _fields_and_pickups() -> void:
	Fields.hurt(stage,data,hero,t,switches,events)
	if hero.manta>=0:
		for i in stage.fields(hero.pos.x):
			var field:Dictionary=data.fields[i]
			if field.type=="archway":
				Zephyr.check(i,Fields.bounds(field,t),self)
	for hunt:Pursuit in hunts:hunt.check(self)
	_roll()
	_eruption()
	_ice()
	var p := hero.center()
	near = -1
	prompt = ""
	var nearest := 140.0
	for i in stage.items(hero.pos.x):
		if taken.has(i):
			continue
		var item: Dictionary = data.items[i]
		var at := Route.point(item)
		var dist := p.distance_to(at)
		var r := 42 if item.type=="star" else 38
		if hidden(item) or (item.type in ["secret","life"] and locked(item)):continue
		if sealed_star(item):continue
		match item.type:
			"wisp":continue
			"checkpoint":
				if absf(hero.pos.x-at.x)<48 and absf(hero.pos.y-at.y)<144 and i!=flag and at.x >= start.x:
					flag = i
					hero.hp = mini(Runner.MAX_HP,hero.hp+1)
					start = at
					_checkpoint_pending = true
				continue
			"coin","shard":
				if hero.magnet:
					r = 205
				elif at.y<p.y:
					# Accept contact along the upper body, including the crest. A
					# coin that brushes the head should not require another jump.
					var top:=hero.pos.y-hero.height()
					dist=at.distance_to(Vector2(p.x,maxf(top,at.y)))
			"snowdrop":
				if dist<58 and hero.rime<=60:
					hero.shell=0
					hero.suds=0
					foam=Foam.new()
					hero.rime=int(item.get("value",650))
					events.append(["rime",at])
				continue
			"bubble":
				if dist<58 and hero.suds<=60:
					hero.shell=0
					hero.rime=0
					hero.suds=int(item.get("value",600))
					if hero.ground:foam.tick(hero,hero.pos,events)
					events.append(["suds",at])
				continue
			"armadillo":
				# The shrine regrows. Waiting, taking a hit or exploring a
				# wrong tunnel can never lock a relic behind a broken power-up.
				if dist<58 and hero.shell<=60:
					hero.suds=0
					foam=Foam.new()
					hero.rime=0
					hero.shell=int(item.get("value",480))
					events.append(["armor",at])
				continue
			"feather":
				if dist<62 and not hero.feather:
					hero.feather=true
					events.append(["feather",at])
				continue
			"ring":
				if dist<54 and not hero.ground and hero.swing<0 and not hero.climbing and not hero.swimming and int(rings.get(i,0))<=t:
					rings[i]=t+90
					hero.dashes=1
					hero.jumping=1
					if not hero.diving:hero.vel.y=minf(hero.vel.y,-167.0)
					events.append(["ring",at])
				continue
			"secret":
				r = 45
			"heal":
				if hero.hp>=Runner.MAX_HP:
					continue
			"target":
				if dist<107:prompt=CLUES.target
				continue
			"plate":
				if hero.pulse > 0 and hero.pos.distance_to(at)<88:
					_activate(i)
				elif dist<112:
					prompt = CLUES.plate
				continue
			"gong":
				if hero.sliding and dist<55:
					_activate(i)
				elif dist<135:
					prompt = CLUES.gong
				continue
			"torch":
				if dist<160:
					prompt = CLUES.torch
				continue
			"beacon":
				if dist < item.get("value",106):
					say(item.get("text",""))
					taken[i] = true
				continue
			"flower":
				if dist<52:
					events.append(["petals",at])
					taken[i] = true
				continue
			"key":
				if dist < 48:
					_activate(i)
				continue
		if item.type in USE_ITEMS:
			if dist < nearest and dist < (109 if item.type in ["portal","warp"] else 95):
				near = i
				nearest = dist
			continue
		if dist < r:
			_collect(i)
	if near >= 0:
		prompt = CLUES[data.items[near].type]
		if data.items[near].type=="warp" and sanctuary:
			if in_room():prompt="Action • Retour au niveau"
			elif sanctuary.bounds.has_point(Vector2(data.items[near].to_x,data.items[near].to_y)):
				prompt="Action • "+("Passage azur" if sanctuary.to>=0 else sanctuary.name)
		if control.pressed & Drive.USE:
			_use(near)
	elif prompt.is_empty():
		_guard_message()

## The trigger belongs to this run. A boulder stays at rest until the runner
## crosses its start and an older one cannot spawn on a new checkpoint.
func _roll()->void:
	for index in stage.fields(hero.pos.x):
		var f:Dictionary=data.fields[index]
		if f.type!="boulder" or absf(f.y-hero.pos.y)>1380 or f.x<start.x or f.x>hero.pos.x or chases.has(index):continue
		if hero.pos.x>f.x+f.w:continue
		chases[index]=t
		events.append(["roar",Route.point(f)])
	for index in chases:
		var f:Dictionary=data.fields[index]
		var age:int=t-chases[index]
		if age<0:continue
		var point:=Fields.stone(f,age)
		if point.x>f.x+f.w+f.h:continue
		var radius:float=f.h*0.5
		if age%5==1 and absf(hero.pos.x-point.x)<790:
			events.append(["rolling",point+Vector2(0,radius-6)])
		if age<=f.get("travel",29):continue
		var body:=hero.body()
		var nearest:=point.clamp(body.position,body.end)
		if point.distance_squared_to(nearest)<pow(radius-4.0,2):
			hero.hurt(point,events,stage,"boulder")
		for s:Platform in stage.surfaces(point.x):
			if s.kind in ["crate","glass","amber"] and s.enabled and point.clamp(s.rect.position,s.rect.end).distance_to(point)<radius:
				s.smash()
				events.append(["break",s.rect.get_center()])
		for enemy in enemies:
			if not enemy.dead and point.distance_to(enemy.pos-Vector2(0,22))<radius+15:
				enemy.strike(2,events)

func _catapult()->void:
	for deck in stage.moving:
		if deck.kind!="basalt" or deck.trigger<0:continue
		if t-deck.trigger!=clampi(deck.period,14,100):continue
		var point:=deck.rect.get_center()
		if hero.ground==deck:
			hero.bounce(clampf(deck.speed,915.0,1536.0))
			hero.boost=22
			hero.buffer=0
		if absf(hero.pos.x-point.x)<790:
			events.append(["burst",point])
		for foe in enemies:
			if not foe.dead and foe.pos.distance_to(point)<191:
				foe.strike(2,events)

## The simulation, hazard renderer and light source use this same surface.
## Every checkpoint restart resets the local trigger, even on a late attempt.
func lava_rect(index:int)->Rect2:
	var f:Dictionary=data.fields[index]
	var r:=Route.box(f)
	if f.type!="eruption":return Fields.bounds(f,t)
	var height:=100.0
	if volcanoes.has(index):
		var age:int=t-int(volcanoes[index])
		var rate:=clampf(f.get("speed",87),11,413)
		height+=maxf(0,age-f.get("phase",34))*Runner.STEP*rate
	var floor_y:=r.end.y
	r.size.y=clampf(height,0.0,r.size.y)
	r.position.y=floor_y-r.size.y
	return r

func _eruption()->void:
	for index in stage.fields(hero.pos.x):
		var f:Dictionary=data.fields[index]
		if f.type!="eruption" or absf(f.y-hero.pos.y)>f.h+1024 or switches.has(f.get("link","")):continue
		if not volcanoes.has(index):
			if hero.pos.x<f.x or hero.pos.x>=f.x+f.w:continue
			volcanoes[index]=t
			events.append(["roar",hero.pos])
		var b:=lava_rect(index)
		if b.grow(-1.0).intersects(hero.body()):
			hero.hurt(Vector2(hero.pos.x-24,b.position.y),events,stage,"eruption")
		if b.position.y-hero.pos.y<216 and t%13==0:
			events.append(["seethe",Vector2(hero.pos.x,b.position.y)])

func _ice()->void:
	for index in stage.fields(hero.pos.x):
		var f:Dictionary=data.fields[index]
		if f.type!="icicle" or drops.has(index):continue
		var point:=Route.box(f).get_center()
		if absf(hero.pos.x-point.x)<f.get("travel",235) and hero.pos.y>point.y and hero.pos.y<point.y+f.get("dy",248)+700:
			drops[index]=t
			events.append(["warn",point])
	for index in drops:
		var tick:int=drops[index]
		if tick<0:continue
		var f:Dictionary=data.fields[index]
		var rect:=Fields.frost_tip(f,t-tick)
		var center:=rect.get_center()
		var end:=center+Vector2(0,rect.size.y/2)
		if t-tick>=maxi(12,int(f.get("period",24))) and hero.body().intersects(rect.grow(-5)):
			hero.hurt(center,events,stage,"icicle")
		if rect.position.y>=f.y+f.get("dy",248):
			drops[index]=-1
			events.append(["ice",end])

## Each visible circuit changes once per real launch. A second press thus
## restores the initial colour. Leaving a ledge or bouncing does not flip it.
func _flip()->void:
	var groups:={}
	for panel in stage.moving:
		if panel.kind!="prism" or groups.has(panel.link):continue
		if panel.rect.grow_individual(525,434,395,449).has_point(hero.pos):
			groups[panel.link]=true
	if not groups:return
	for channel in groups:
		if switches.has(channel):switches.erase(channel)
		else:switches[channel]=true
	for panel in stage.moving:
		if panel.kind=="prism" and groups.has(panel.link):
			panel.tick(t,switches)
			if panel.enabled and absf(hero.pos.x-panel.rect.get_center().x)<576:
				events.append(["flip",Vector2(panel.rect.get_center().x,panel.rect.position.y),panel.phase%2])

func _activate(i: int) -> void:
	var item: Dictionary = data.items[i]
	var required: String = item.get("requires","")
	if required and not switches.has(required):
		var clue: String = item.get("text","Active d’abord le mécanisme précédent.")
		if item.type == "lever" or item.type == "torch":
			clue = "Active d’abord le mécanisme précédent."
		if message != clue or message_time <= 0:
			events.append(["clang",Route.point(item)])
		say(clue,120)
		return
	var channel: String = item.get("link","")
	switches[channel] = true
	if item.type == "switch":
		timed[channel] = t+int(item.get("value",340))
	else:
		taken[i] = true
	events.append(["key" if item.type=="key" else "switch",Route.point(item)])
	_check_circuits(channel)

func _check_circuits(key: String) -> void:
	for s in stage.moving:
		if s.kind not in ["gate","bridge"] or key not in s.link.split("+"):
			continue
		var left := 0
		for k in s.link.split("+"):
			left += int(not switches.has(k))
		if left > 0:
			say("Encore %d circuit%s à activer" % [left,"s" if left>1 else ""],100)
		elif s.kind == "gate":
			say("Porte déverrouillée",80)
			events.append(["unlock",Vector2(s.rect.get_center().x,s.rect.end.y-64)])
		else:
			say("Le pont est alimenté",90)

func _use(i: int) -> void:
	var item: Dictionary = data.items[i]
	var link: String = item.get("link","")
	match item.type:
		"orb":
			if hero.carrying.is_empty():
				hero.carrying = link
				taken[i] = true
				events.append(["orb",Route.point(item)])
				say("Porte l’orbe jusqu’à son socle.",100)
			else:
				say("Un seul orbe à la fois.",100)
		"socket":
			if hero.carrying == link and link != "":
				hero.carrying = ""
				_activate(i)
			else:
				say("Il manque l’orbe de ce socle.",100)
		"portal","warp":
			if hero.warp <= 0:
				events.append(["warp",hero.pos])
				transport(Vector2(item.to_x,item.to_y))
		"sign":
			say(item.get("text",""),210)
			events.append(["sign",Route.point(item)])
		_:
			_activate(i)
	prompt = ""

func hidden(item:Dictionary)->bool:
	return item.type=="warp" and sanctuary and sanctuary.to>=0 and item.get("link","")==sanctuary.channel and (blaze!=null or stars!=7)

func in_room()->bool:
	return sanctuary!=null and sanctuary.inside

func sealed_star(item:Dictionary)->bool:
	# The prize is visible in the right-hand beacon until its owner falls.
	# Custom stages may place their own stars anywhere before the barrier.
	return item.type=="star" and boss and not boss.dead and item.x>boss.anchor.x+Guardian.EAST

func locked(item:Dictionary)->bool:
	return item.get("requires","")!="" and not switches.has(item.requires)

func transport(dest:Vector2)->void:
	if sanctuary:sanctuary.relocate(self,dest)
	foam=Foam.new()
	hero.arrive(dest,stage)
	camera_cut=true
	events.append(["arrive",dest])

func _collect(i: int) -> void:
	var item: Dictionary = data.items[i]
	taken[i] = true
	match item.type:
		"coin":
			_gain(1)
		"shard":
			shards += 1
		"star":
			stars |= 1 << int(item.value)
			if not blaze and sanctuary and sanctuary.run and stars==7:
				say("Passage azur ouvert ! Utilise Action sous les ailes avant l’arrivée.",197)
		"life":
			if not blaze:hero.lives += 1
		"shield":
			hero.shield = 780
		"haste":
			hero.haste = 570
		"magnet":
			hero.magnet = 780
		"secret":
			secret = true
			say("Relique trouvée • "+Atlas.RELICS[world].capitalize(),137)
		"heal":
			hero.hp = mini(Runner.MAX_HP,hero.hp+1)
	events.append([item.type,Route.point(item)])

func _projectiles() -> void:
	var killed := false
	for s in shots:
		if s.fruit>=0:
			var fruit:=enemies[s.fruit]
			var aim:=fruit.rect().get_center()-s.pos
			if fruit.chill or aim.dot(s.vel)<=0:s.fruit=-1
			else:s.vel=aim.normalized()*s.vel.length()
		s.update(hero.center())
		if s.dead or s.wait > 0:
			continue
		if not s.ally:
			# Stray bolts disperse at the arrival point until the first input.
			# Leave telegraphs, ambient animation and the trial clock running.
			if at_rest and s.area==Vector2.ZERO and s.pos.distance_to(hero.center())<74.0:
				s.dead=true
				events.append(["guard",s.pos])
				continue
			if s.kind=="return":
				for panel:Platform in stage.surfaces(s.pos.x):
					if panel.enabled and panel.solid and s.hits(panel.rect):
						s.dead=true
						break
				if s.dead:continue
			if s.hits(hero.body()):
				if (hero.dash or hero.twirl or hero.drilling()) and s.area==Vector2.ZERO and s.radius<29:
					if s.kind=="return":
						s.ally=true
						s.vel=-s.vel.normalized()*827
						s.power=3
						s.kind="fire"
						s.age=0
					elif boss and boss.active and not boss.dead:
						if boss.locked() and boss.ward.kind=="return" and s.kind=="meteorite":
							boss.ward.activate(events,s.pos)
							s.dead=true
							events.append(["parry",s.pos])
							continue
						s.ally=true
						s.kind="fire"
						s.power=2
						s.age=0
						s.time=83
						s.homing=0
						s.accel=Vector2.ZERO
						s.spin=0
						s.gravity=0
						s.floor_y=INF
						s.vel=s.pos.direction_to(boss.weak())*827
					else:
						s.dead=true
					events.append(["parry",s.pos])
					continue
				hero.hurt(s.pos,events,stage,"shot" if s.area==Vector2.ZERO and s.radius<29 else "blast")
				if s.area==Vector2.ZERO:
					s.dead = true
			continue
		if boss and boss.locked() and boss.ward.absorb(s,events):continue
		for index in stage.fields(s.pos.x):
			var f:Dictionary=data.fields[index]
			if f.type!="icicle" or drops.get(index,0)==-1:continue
			var ice:=Fields.frost_tip(f,t-int(drops.get(index,t+1)))
			if s.hits(ice):
				drops[index]=-1
				events.append(["ice",ice.get_center()])
				if s.power<=1:s.dead=true
				break
		if s.dead:continue
		for panel: Platform in stage.surfaces(s.pos.x):
			if panel.kind=="sunbud":
				if panel.bud().distance_squared_to(s.pos)<pow(34+s.radius,2):
					panel.kindle(s,t,events)
					if s.dead:
						if not panel.heat:say("Maintiens Feu puis relâche pour ouvrir la fleur mauve.",87)
						break
				continue
			if not panel.solid or not panel.enabled or not s.hits(panel.rect):
				continue
			if panel.kind=="amber" and s.power>1:
				panel.smash()
				events.append(["shatter",panel.rect.get_center()])
				continue
			if panel.kind in ["glass","crate","melt"]:
				panel.smash()
				events.append(["break",panel.rect.get_center()])
			s.dead = true
			break
		if s.dead:
			continue
		for i in stage.items(s.pos.x):
			var item: Dictionary = data.items[i]
			if item.type=="mirror" and s.mirror!=i and s.pos.distance_squared_to(Route.point(item))<=32*32:
				s.mirror=i
				var slope:float=-1.0 if item.get("a",1)>=0 else 1.0
				s.vel=Vector2(s.vel.y,s.vel.x)*slope
				s.pos=Route.point(item)+s.vel.normalized()*19.0
				s.prev=s.pos
				s.time=mini(154,s.time+31)
				events.append(["reflect",s.pos])
				break
			if item.type == "torch" and not taken.has(i) and s.pos.distance_to(Route.point(item)) < 36:
				_activate(i)
				s.dead = true
				break
		if s.dead:
			continue
		for foe in enemies:
			if not foe.dead and foe.kind!="beat" and not foe.returning and s.hits(foe.rect()):
				if foe.kind=="chomper" or (s.cold and foe.kind!="roller"):
					if foe.chill:continue
					if s.cold:
						foe.chill=243 if s.power>1 else 144
						foe.counter=0
						foe.telegraph=false
						events.append(["freeze",foe.rect().get_center()])
						s.power-=1
						s.dead=s.power<=0
					else:
						events.append(["clang",s.pos])
						s.dead=true
				elif foe.kind=="roller":
					if foe.rolling:continue
					if s.power>1:_send(foe,signf(s.vel.x),true)
					elif not foe.ricochet:
						foe.ricochet=36
						events.append(["clang",s.pos])
					s.dead=true
				elif foe.deflects(s.vel.x):
					s.dead=true
					if s.power>=2:foe.split(events)
					elif not foe.ricochet:
						foe.ricochet=16
						events.append(["clang",s.pos])
				elif foe.armored() and s.power==1:
					if foe.ricochet==0:
						foe.ricochet=36
						if foe.counter<=0 and foe.cooldown<=0 and world>=1 and absf(s.vel.x)>75:
							foe.counter=32-world
							foe.cooldown=127
							foe.lock=Vector2(-signf(s.vel.x),0)
						events.append(["clang",s.pos])
					s.dead=true
				else:
					if foe.strike(s.power,events):defeated+=1
					s.power-=1
					s.dead=s.power<=0 or not foe.dead
				break
		if not s.dead and boss and boss.active and not boss.dead:
			if s.pos.distance_to(boss.weak()) <= boss.weak_radius()+s.radius:
				s.dead = true
				if boss.hit(s.pos,2 if s.power>1 else 1,shots,events):
					killed = boss.dead or boss.transition>0 or boss.aligning()
					if killed:
						break
				else:
					events.append(["clang",s.pos])
			elif s.hits(boss.body().grow(-11)):
				s.dead = true
	if killed:
		shots.clear()
	else:
		for i in range(shots.size()-1,-1,-1):
			if shots[i].dead:
				shots.remove_at(i)

## A Croquepom is a hazard until flash-frozen. A successful vault
## releases it immediately. Only the first vault advances a trial.
func _chomper(foe:Critter)->void:
	if foe.hit:return
	if not foe.chill:
		if foe.rect().intersects(hero.body()):hero.hurt(foe.pos,events,stage,foe.kind)
		return
	var top:=foe.pos.y-64
	if hero.ground or hero.vel.y<=0 or absf(hero.pos.x-foe.pos.x)>61:return
	if hero.pos.y<top or hero.pos.y-hero.vel.y*Runner.STEP>top+16:return
	hero.pos.y=top
	hero.bounce(1154 if hero.diving else (941 if control.held & Drive.JUMP else 806))
	hero.buffer=0
	foe.hit=21
	foe.chill=0
	if foe.channel and not switches.has(foe.channel):
		switches[foe.channel]=true
		_check_circuits(foe.channel)
	events.append(["carom" if not foe.strummed else "thaw",hero.pos])
	foe.strummed=true

## A drum is harmless from below. Sweep the feet through the skin, even
## during a dive. Its first note can energise a bridge and starts a combo.
func _drum(foe:Critter)->void:
	if hero.ground or hero.vel.y<=0 or absf(hero.pos.x-foe.pos.x)>60:return
	var top:=foe.pos.y-42
	if hero.pos.y<top or hero.pos.y-hero.vel.y*Runner.STEP>top+12:return
	var power:=1130 if hero.diving else (914 if control.held & Drive.JUMP else 808)
	hero.pos.y=top
	hero.bounce(power)
	hero.buffer=0
	foe.hit=18
	if foe.channel:switches[foe.channel]=true
	events.append(["chime" if not foe.strummed else "bounce",hero.pos])
	foe.strummed=true

func _sentries()->void:
	for key:String in sentries:
		if switches.has(key):continue
		var guarded:=false
		for foe:Critter in sentries[key]:
			if not foe.dead:
				guarded=true
				break
		if not guarded:
			switches[key]=true
			_check_circuits(key)

func _enemies() -> void:
	for foe in enemies:
		if sanctuary and in_room()!=sanctuary.bounds.has_point(foe.home):continue
		if foe.dead or (absf(foe.home.x-hero.pos.x)>1020 and not foe.rolling and not foe.returning):
			continue
		foe.step(hero,shots,events)
		if foe.kind in ["walk","guard","dash"] and foe.slope:
			foe.pos.y=foe.slope.top(foe.pos.x)
		if foe.kind=="roller":
			_ball(foe)
			continue
		if foe.kind=="chomper":
			_chomper(foe)
			continue
		if foe.kind=="beat":
			_drum(foe)
			continue
		var rect := foe.rect()
		if not rect.intersects(hero.body()) or foe.hit>0:
			continue
		var above := hero.vel.y>0 and hero.pos.y-hero.vel.y*Runner.STEP <= rect.position.y+13
		if foe.chill:
			if above or hero.dash or hero.sliding or hero.diving or hero.tumble:
				if foe.strike(2,events):
					defeated+=1
					events.append(["splinter",foe.rect().get_center()])
					if above or hero.diving:hero.bounce(840)
			continue
		if foe.kind=="lancer" and not above and not hero.diving and not hero.shell and foe.deflects(foe.pos.x-hero.pos.x):
			if hero.dash or hero.tumble or hero.sliding:
				hero.bounce(487)
				hero.sliding=0
				hero.vel.x=foe.face*289
				hero.invul=maxi(hero.invul,9)
				foe.ricochet=16
				events.append(["clang",hero.center()])
			else:hero.hurt(foe.pos,events,stage,foe.kind)
			continue
		if hero.tumble and (hero.shell or foe.kind!="bastion"):
			if foe.strike(2,events):defeated+=1
			events.append(["bowl",foe.pos])
			continue
		if (hero.dash or hero.twirl or (hero.surge and not foe.armored())) and foe.kind!="bastion":
			if foe.strike(2,events):defeated+=1
			events.append(["parry",foe.pos])
			continue
		if (above and foe.skin != 2 and hero.manta<0) or hero.diving or (hero.sliding and foe.skin==0 and not foe.armored()):
			if foe.strike(2 if hero.diving else 1,events):
				defeated += 1
			if not hero.sliding:
				hero.bounce(877 if control.held & Drive.JUMP else 632)
				events.append(["bounce",hero.pos])
		else:
			hero.hurt(foe.pos,events,stage,foe.kind)

func _guardian() -> void:
	if boss.aligning():return
	if hero.diving and hero.pos.distance_to(boss.weak())<boss.weak_radius()+12:
		if boss.hit(hero.pos,2,shots,events):
			hero.bounce(620)
			return
	if boss.body().intersects(hero.body()) and boss.transition == 0 and boss.stagger == 0:
		hero.hurt(boss.pos,events,stage,"guardian")

func _send(foe:Critter,dir:float,lob:bool)->void:
	foe.send(dir,lob,events)
	events[-1].append("roller")
	# Kick events for a wall jump include style points. A reusable Roulon
	# awards those only on its first launch and on real impacts.
	if foe.strummed:events[-1][0]="slide"
	foe.strummed=true

func _ball(foe:Critter)->void:
	if foe.returning or foe.rolling:
		foe.roll(stage,events)
		if not foe.rolling:return
		var point:=foe.pos-Vector2(0,25)
		for index in stage.items(point.x):
			var item:Dictionary=data.items[index]
			if item.type!="target" or taken.has(index):continue
			if point.distance_to(Route.bullseye(item,t))<=51:
				_activate(index)
				events.append(["strike",point])
				foe.recall(events)
				return
		for other in enemies:
			if not other.dead and other!=foe and other.rect().grow(23).has_point(point):
				if other.strike(3,events):defeated+=1
		for shot in shots:
			if not shot.ally and not shot.wait and shot.area==Vector2.ZERO and shot.pos.distance_to(point)<shot.radius+21:
				shot.dead=true
				events.append(["parry",shot.pos])
		return
	var distance:=foe.pos-hero.pos
	if absf(distance.x)<168 and absf(distance.y)<81 and not prompt:
		prompt="Glisse pour le lancer • Feu chargé pour le lober"
	if not foe.rect().grow(5).intersects(hero.body()):return
	if hero.sliding or hero.dash:
		_send(foe,hero.face,false)
	elif hero.diving or (hero.vel.y>0 and hero.pos.y-hero.vel.y*Runner.STEP<=foe.pos.y-28):
		_send(foe,hero.face,true)
		hero.bounce(847)
		events.append(["bounce",hero.pos])

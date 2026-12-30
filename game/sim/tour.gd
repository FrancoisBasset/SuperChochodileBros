class_name Tour
extends RefCounted

## Deterministic gameplay kernel, independent of display, filesystem, sound and UI.
## One call consumes one input sample. Consumers read events before the next tick.
enum State { PLAY, FALL, WON, LOST }
const ASSIST_RANGE := 583.0
const POINTS := {"coin":10,"shard":90,"star":600,"secret":1250}
const USE_ITEMS := ["lever","orb","socket","portal","warp","switch","rune","sign"]
const CLUES := {
	"lever":"Action • Basculer le levier","orb":"Action • Porter l’orbe",
	"socket":"Action • Déposer l’orbe","portal":"Action • Traverser","warp":"Action • Explorer",
	"switch":"Action • Alimenter le pont","rune":"Action • Lire la rune",
	"plate":"Plonge sur la dalle","torch":"Vise la vasque avec une flamme",
	"gong":"Frappe le gong en glissant","sign":"Action • Lire"
}
var hero := Runner.new()
var stage: Terrain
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

func _init(level: Dictionary, saved := {}) -> void:
	data = level
	id = int(level.id)
	world = floori(id/10.0)
	_version = str(level.get("rev",1))
	_create_stage()
	start = stage.start
	hero.spawn(start,stage)
	last_save = snapshot()
	if accepts(level,saved):
		last_save = saved.duplicate(true)
		_restore(last_save)
		time = int(saved.time)
		deaths = int(saved.deaths)
		hero.lives = int(saved.lives)

func _create_stage() -> void:
	stage = Terrain.new(data)
	enemies.clear()
	for i in data.enemies.size():
		enemies.append(Critter.new(data.enemies[i],world,i))
	if data.has("boss"):
		boss = Guardian.new(world,Route.point(data.boss))
	shots.clear()
	stage.tick(0,{})

static func accepts(level: Dictionary,s: Dictionary) -> bool:
	if not level.has_all(["id","enemies","surfaces","items"]) or s.get("id",-1)!=level.id or s.get("rev","")!=str(level.get("rev",1)):
		return false
	if not s.has_all(["flag","stars","coins","shards","secret","dead","taken","switches","broken","carrying","time","deaths","lives","tick"]):
		return false
	if not s.secret is bool or not s.carrying is String or not s.switches is Dictionary:
		return false
	for key in ["flag","stars","coins","shards","time","deaths","lives","tick"]:
		if not Journal._integer(s[key]):return false
	if s.lives<1 or s.tick>s.time or s.stars>7 or s.coins>level.items.size() or s.shards>level.items.size():
		return false
	if not Journal._integer(s.get("awarded_coins",0),level.items.size()/50):
		return false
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
	var persistent := switches.duplicate()
	for k in timed:
		persistent.erase(k)
	return {"id":id,"rev":_version,"time":time,"tick":t,"deaths":deaths,"lives":hero.lives,
		"flag":flag,"stars":stars,"coins":coins,"awarded_coins":awarded_coins,
		"shards":shards,"secret":secret,"dead":dead,
		"broken":broken,"taken":taken.keys(),"switches":persistent,"carrying":hero.carrying}

func _restore(s: Dictionary) -> void:
	_create_stage()
	t = int(s.tick)
	flag = int(s.flag)
	start = Route.point(data.items[flag]) if flag >= 0 else stage.start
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
	stage.tick(t, switches)
	hero.spawn(start,stage)
	hero.carrying = s.carrying
	hero.invul = 85
	camera_cut = true
	message_time = 0
	control.reset()

func result() -> Dictionary:
	var bounty := 2500 if boss and boss.dead else 0
	var bonus := maxi(0,int(data.par*60-time)) / 6
	var score := coins*POINTS.coin+Journal.count(stars)*POINTS.star+shards*POINTS.shard+defeated*75+int(secret)*POINTS.secret+bounty+bonus+hero.hp*100
	return {"id":id,"coins":coins,"stars":stars,"shards":shards,"secret":secret,"time":time,"score":score}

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
	control.sample(axis,held)
	for k in timed.keys():
		if t >= int(timed[k]):
			switches.erase(k)
			timed.erase(k)
	stage.tick(t,switches)
	var env := Fields.environment(stage,data,hero,t,switches)
	if boss:
		boss.step(hero,shots,events)
		if boss.active and not boss.dead:
			stage.left = boss.anchor.x-830
			stage.right = boss.anchor.x+165
			env.flow = boss.fx.x
			if boss.fx.y and hero.pos.x > boss.pos.x-145:
				env.wind = boss.fx.y
		else:
			stage.right = stage.goal.x+168
	hero.tick(t,control,stage,env,events)
	for e in events:
		if e[0] == "fire":
			_breathe(e[1],e[2])
		if e[0] == "impact":
			_shock(e[1])
	_fields_and_pickups()
	_projectiles()
	_enemies()
	if boss and boss.active and not boss.dead:
		_guardian()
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
	if hero.hp <= 0 or stage.fell(hero.pos):
		_fall()
		return
	if _checkpoint_pending:
		_checkpoint_pending = false
		last_save = snapshot()
		events.append(["checkpoint",start])
	if hero.pos.x >= stage.goal.x-35 and absf(hero.pos.y-stage.goal.y)<176 and (not boss or boss.dead):
		state = State.WON
		hero.vel = Vector2.ZERO
		events.append(["win",stage.goal])

func say(text: String, ticks := 182) -> void:
	message = text
	message_time = ticks

func _fall() -> void:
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

func _breathe(p: Vector2, d: float) -> void:
	var v := Vector2(d*692,0)
	if boss and boss.active and not boss.dead and (boss.weak().x-p.x)*d>0 and p.distance_to(boss.weak())<ASSIST_RANGE:
		v = p.direction_to(boss.weak())*706
	else:
		var best := 315.0
		for i in stage.items(p.x):
			var item: Dictionary = data.items[i]
			if item.type != "torch" or taken.has(i):
				continue
			var diff := Route.point(item)-p
			if diff.x*d > 0 and absf(diff.y)<130 and diff.length()<best:
				v = diff.normalized()*692
				best = diff.length()
	shots.append(Shot.new("fire",p,v,12,53))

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
		match item.type:
			"checkpoint":
				if absf(hero.pos.x-at.x)<48 and absf(hero.pos.y-at.y)<144 and i!=flag and at.x >= start.x:
					flag = i
					hero.hp = Runner.MAX_HP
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
			"secret":
				r = 45
			"heal":
				if hero.hp>=Runner.MAX_HP:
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
		if control.pressed & Drive.USE:
			_use(near)
	elif prompt.is_empty():
		_guard_message()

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
				hero.pos = Vector2(item.to_x,item.to_y)
				hero.vel = Vector2.ZERO
				hero.ground = stage.on_surface(hero.pos)
				hero.warp = 26
				hero.invul = maxi(36,hero.invul)
				hero.diving = false
				hero.sliding = 0
				hero.climbing = false
				hero.jumping = 0
				camera_cut = true
				events.append(["arrive",hero.pos])
		"sign":
			say(item.get("text",""),210)
			events.append(["sign",Route.point(item)])
		_:
			_activate(i)
	prompt = ""

func _collect(i: int) -> void:
	var item: Dictionary = data.items[i]
	taken[i] = true
	match item.type:
		"coin":
			coins += 1
			if coins/50>awarded_coins:
				awarded_coins=coins/50
				hero.lives += 1
				events.append(["life",hero.pos])
		"shard":
			shards += 1
		"star":
			stars |= 1 << int(item.value)
		"life":
			hero.lives += 1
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
		s.update(hero.center())
		if s.dead or s.wait > 0:
			continue
		if not s.ally:
			if s.hits(hero.body()):
				hero.hurt(s.pos,events,stage)
				if s.area==Vector2.ZERO:
					s.dead = true
			continue
		for panel: Platform in stage.surfaces(s.pos.x):
			if not panel.solid or not panel.enabled or not s.hits(panel.rect):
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
			if item.type == "torch" and not taken.has(i) and s.pos.distance_to(Route.point(item)) < 36:
				_activate(i)
				s.dead = true
				break
		if s.dead:
			continue
		for foe in enemies:
			if not foe.dead and s.hits(foe.rect()):
				if foe.strike(1,events):
					defeated += 1
				s.dead = true
				break
		if not s.dead and boss and boss.active and not boss.dead:
			if s.pos.distance_to(boss.weak()) <= boss.weak_radius()+s.radius:
				s.dead = true
				if boss.hit(s.pos,1,shots,events):
					killed = boss.dead or boss.transition>0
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

func _enemies() -> void:
	for foe in enemies:
		if foe.dead or absf(foe.home.x-hero.pos.x) > 1020:
			continue
		foe.step(hero,shots,events)
		var rect := foe.rect()
		if not rect.intersects(hero.body()) or foe.hit>0:
			continue
		var above := hero.vel.y>0 and hero.pos.y-hero.vel.y*Runner.STEP <= rect.position.y+13
		if (above and foe.skin != 2) or hero.diving or (hero.sliding and foe.skin==0):
			if foe.strike(2 if hero.diving else 1,events):
				defeated += 1
			if not hero.sliding:
				hero.bounce(632)
				events.append(["bounce",hero.pos])
		else:
			hero.hurt(foe.pos,events,stage)

func _guardian() -> void:
	if hero.diving and hero.pos.distance_to(boss.weak())<boss.weak_radius()+12:
		if boss.hit(hero.pos,2,shots,events):
			hero.bounce(620)
			return
	if boss.body().intersects(hero.body()) and boss.transition == 0 and boss.stagger == 0:
		hero.hurt(boss.pos,events,stage)

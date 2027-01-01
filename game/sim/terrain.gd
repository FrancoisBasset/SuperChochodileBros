class_name Terrain
extends RefCounted

## Panels have a one-way top unless explicitly marked solid. A broad phase indexed
## along X bounds the per-tick work even on the longest routes.
const CELL := 480
var balances:Array[Balance]=[]
var buds:Array[Platform]=[]
var all: Array[Platform] = []
var moving: Array[Platform] = []
var _cells := {}
var _fields := {}
var _items := {}
var voids := {}
var pools: Array[Rect2] = []
var flags:=PackedFloat32Array()
var left: float
var right: float
var goal: Vector2
var start: Vector2
var world: int

func _init(level: Dictionary) -> void:
	start = Route.point(level.start)
	goal = Route.point(level.goal)
	left = start.x - 110
	right = goal.x + 168
	world = floori(level.id / 10.0)
	var room:=Rect2()
	for field in level.fields:
		if field.type in ["sanctuary","shortcut"]:
			room=Route.box(field)
			break
	var pairs:={}
	for o in level.surfaces:
		var s := Platform.new(o,all.size())
		all.append(s)
		if s.kind=="sunbud":buds.append(s)
		if s.kind=="pulley":
			if pairs.has(s.link):balances.append(Balance.new(pairs[s.link],s))
			else:pairs[s.link]=s
		if s.dynamic:
			moving.append(s)
		var a := s.rect.position.x - absf(s.motion.x)
		var b := s.rect.end.x + absf(s.motion.x)
		_store(_cells, a-80,b+80,s)
		if not room.has_point(s.rect.position) and s.kind not in ["gate","ceiling","stone","crate","glass","melt","wall","amber","cache","shale"]:
			for j in range(cell(a-230),cell(b+230)+1):
				voids[j] = maxf(voids.get(j,-INF), maxf(s.rect.position.y,s.rect.position.y+s.rise) + absf(s.motion.y) + 375)
	for i in level.fields.size():
		var f: Dictionary = level.fields[i]
		var margin := absf(f.get("dx",0)) + 70
		if f.type=="planet":margin+=119
		# Adjacent launch flowers may occupy different horizontal cells.
		# Allow the full descent on either side while crossing the gap.
		if f.type=="lotus" and not room.has_point(Route.point(f)):
			for j in range(cell(f.x-225),cell(f.x+f.w+225)+1):
				voids[j]=maxf(voids.get(j,-INF),f.y+f.h+346)
		if f.type=="chain":margin+=absf(f.get("travel",114))
		if f.type=="icicle":margin+=absf(f.get("travel",235))
		var local:=room.has_point(Route.point(f))
		if f.type=="swing":margin+=f.h
		if f.type=="swing" and not local:
			for j in range(cell(f.x-margin),cell(f.x+f.w+margin)+1):
				voids[j]=maxf(voids.get(j,-INF),f.y+f.h+416)
		_store(_fields,f.x-margin,f.x+f.w+margin,i)
		if f.type in ["water","current","lagoon"]:
			var pool := Route.box(f)
			pools.append(pool.grow_individual(-40,-36,-40,0))
		if not local and f.type in ["water","vine","wind","well","current","lagoon","rail","planet","nebula","lotus","airway"]:
			for j in range(cell(f.x),cell(f.x+f.w)+1):
				voids[j] = maxf(voids.get(j,-INF), f.y + f.h + 180)
	for i in level.items.size():
		var o: Dictionary = level.items[i]
		if o.type=="checkpoint":flags.append(float(o.x))
		_store(_items,o.x-290,o.x+290,i)

func _store(grid: Dictionary, a: float, b: float, value: Variant) -> void:
	for i in range(cell(a),cell(b)+1):
		if not grid.has(i):
			grid[i] = []
		grid[i].append(value)

static func cell(x: float) -> int:
	return floori(x/CELL)

func surfaces(x: float) -> Array:
	return _cells.get(cell(x),[])

func fields(x: float) -> Array:
	return _fields.get(cell(x),[])

func items(x: float) -> Array:
	return _items.get(cell(x),[])

func tick(time: int, switches: Dictionary, rider:Runner=null, events:Array=[]) -> void:
	for pair in balances:pair.tick(rider,self,switches,events)
	for s in moving:
		s.tick(time,switches)

func fell(p: Vector2) -> bool:
	return p.y > voids.get(cell(p.x), start.y+500)

func head_blocked(p: Vector2, height: float) -> bool:
	var top := Rect2(p.x-Runner.HALF,p.y-height,Runner.HALF*2,height)
	for s: Platform in surfaces(p.x):
		if s.enabled and s.solid and s.rect.intersects(top):
			return true
	return false

func on_surface(p: Vector2) -> Platform:
	for s: Platform in surfaces(p.x):
		if s.enabled and p.x >= s.rect.position.x and p.x <= s.rect.end.x and absf(p.y - s.top(p.x)) <= 2:
			return s
	return null

func floor_y(p: Vector2) -> float:
	var y := INF
	for s: Platform in surfaces(p.x):
		if s.enabled and p.x >= s.rect.position.x and p.x <= s.rect.end.x and p.y <= s.top(p.x)+2:
			y = minf(y, s.top(p.x))
	return y

## Sweep in two axes. A descending character must have been above the *previous*
## top of a moving deck. This excludes catching the player from the side.
func move(hero: Runner, dt: float, belt: float, triggers: Array) -> void:
	var p := hero.pos
	var vx := hero.vel.x + belt
	var next_x := clampf(p.x + vx*dt,left,right)
	# The rock below each bank blocks swimmers trying to exit under the shore.
	for pool in pools:
		if pool.has_point(p) and p.y > pool.position.y+2:
			next_x = clampf(next_x,pool.position.x+Runner.HALF,pool.end.x-Runner.HALF)
	var candidates := surfaces(p.x)
	var h := hero.height()
	for s: Platform in candidates:
		if not s.enabled or not s.solid:
			continue
		var b := s.rect
		if p.y <= b.position.y+0.01 or p.y-h >= b.end.y-0.01:
			continue
		var pierce:bool=(s.kind=="shale" and hero.shell and (hero.tumble or hero.dash)) or (s.kind=="amber" and hero.dash) or (hero.tumble and s.kind in ["amber","crate","glass"])
		if pierce and next_x+Runner.HALF>b.position.x and next_x-Runner.HALF<b.end.x:
			s.smash()
			triggers.append(["bore" if s.kind=="shale" else ("shatter" if s.kind=="amber" else "break"),b.get_center()])
			continue
		if vx > 0 and p.x + Runner.HALF <= b.position.x + 0.01 and next_x + Runner.HALF > b.position.x:
			if s.kind=="wall":hero.cling(1)
			next_x = b.position.x - Runner.HALF
			hero.vel.x = 0
		elif vx < 0 and p.x - Runner.HALF >= b.end.x - 0.01 and next_x - Runner.HALF < b.end.x:
			if s.kind=="wall":hero.cling(-1)
			next_x = b.end.x + Runner.HALF
			hero.vel.x = 0
	p.x = next_x
	var next_y := p.y + hero.vel.y*dt
	var landing: Platform
	var previous := hero.ground
	hero.ground = null
	for s: Platform in candidates:
		if not s.enabled or p.x+Runner.HALF <= s.rect.position.x or p.x-Runner.HALF >= s.rect.end.x:
			continue
		if hero.vel.y < 0 and s.solid and p.y-h >= s.rect.end.y - 0.01 and next_y-h < s.rect.end.y:
			if s.kind=="cache" and not s.used:
				s.used=true
				s.bump=hero.clock
				triggers.append(["cache",s.rect.get_center(),s])
			next_y = s.rect.end.y+h
			hero.vel.y = 0
			continue
		var dy := s.delta.y if s != previous else 0.0
		var floor_now:=s.top(next_x)
		var floor_before:=s.top(hero.pos.x)-dy
		var following:=false
		if previous and (previous.rise or s.rise) and hero.vel.y>=0.0:
			# Allow the feet to follow the tangent across adjoining
			# ramps, without snapping down to a different ledge.
			var tangent:=maxf(absf(s.grade()),absf(previous.grade()))
			following=absf(p.y-floor_now)<=0.25+absf(next_x-hero.pos.x)*tangent
			if not s.rise and previous.rise and previous.rect.position.x<next_x and previous.rect.end.x>next_x:
				continue
			if s.rise and (next_x<s.rect.position.x or next_x>s.rect.end.x) and not following:continue
		if not following and (p.y > floor_before+0.15 or next_y < floor_now or hero.vel.y < 0):
			continue
		if landing and next_y<floor_now and not following:continue
		if hero.diving and (s.kind in ["crust","crate","glass"] or (hero.shell and s.kind=="shale")):
			s.smash()
			triggers.append(["bore" if s.kind=="shale" else "break",s.rect.get_center()])
			continue
		if s == hero.ignore:
			continue
		if s.rise and (next_x<s.rect.position.x or next_x>s.rect.end.x) and landing:continue
		next_y=floor_now
		landing = s
	hero.pos = Vector2(p.x, next_y)
	if landing:
		hero.land(landing,triggers)

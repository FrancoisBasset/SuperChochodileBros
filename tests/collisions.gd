extends SceneTree

## Exercise normal inputs from every starting point and every checkpoint.
## Reproducible, irregular input catches failures outside the perfect runs.
## Optional integer argument replaces the default seed for a second pass.
const AXES := [-1.0,0.0,0.4,1.0,1.0,1.0,1.0]
const BUTTONS := [Drive.JUMP,Drive.FIRE,Drive.USE,Drive.DOWN,Drive.UP]
const TRIALS := 5
var rng:=RandomNumberGenerator.new()
var failures:=0
var ticks:=0
var supports:=0
var checkpoints:=0
var trials:=0
var solids:=0
var max_gap:=0.0
var changes:=0
var origin:=""

func _init() -> void:
	var routes:=Route.load_file("res://tests/routes.json")
	var args:=OS.get_cmdline_user_args()
	rng.seed=int(args[0]) if args and args[0].is_valid_int() else 112354
	print("Seed ",rng.seed)
	for id in 100:
		var level:=Route.read(id)
		var starts:=run_route(level,routes[str(id)])
		for saved in starts:
			for attempt in TRIALS:
				origin="flag %d, trial %d"%[saved.get("flag",-1),attempt]
				try_inputs(Tour.new(level,saved))
		if id%10==9:print("World ",(id+1)/10," • ",ticks," ticks, ",failures," problems")
	if checkpoints!=325 or trials!=(100+checkpoints)*TRIALS:
		printerr("FAIL incomplete collision coverage")
		failures+=1
	print("COLLISIONS ",ticks," ticks, ",checkpoints," flags, ",trials," extra runs, ",changes," input changes, ",
		supports," land checks, ",solids," solid checks, max ground gap ",max_gap,", ",failures," problems")
	quit(1 if failures else 0)

func run_route(level:Dictionary,plan:Array) -> Array:
	var game:=Tour.new(level)
	var pilot:=CampaignPilot.new(game,plan)
	var starts:=[{}]
	var last:=-1
	origin="campaign"
	while game.state==Tour.State.PLAY and pilot.idx<pilot.plan.size() and not pilot.error and game.time<30000:
		pilot.update()
		if not verify(game):break
		if game.flag!=last:
			last=game.flag
			starts.append(JSON.parse_string(JSON.stringify(game.last_save)))
			checkpoints+=1
	if game.state!=Tour.State.WON:problem(game,"campaign did not finish")
	return starts

func try_inputs(game:Tour) -> void:
	trials+=1
	var duration:=0
	var axis:=0.0
	var buttons:=0
	for tick in 570:
		if game.state in [Tour.State.LOST,Tour.State.WON]:break
		duration-=1
		if duration<=0:
			changes+=1
			duration=rng.randi_range(1,38)
			axis=AXES[rng.randi_range(0,AXES.size()-1)]
			buttons=0
			for key in BUTTONS:
				if rng.randf()<0.38:buttons|=int(key)
		game.step(axis,buttons)
		if not verify(game):break

func verify(game:Tour) -> bool:
	ticks+=1
	if game.state!=Tour.State.PLAY:return true
	var h:=game.hero
	if not h.pos.is_finite() or not h.vel.is_finite() or h.pos.x<game.stage.left-1 or h.pos.x>game.stage.right+1:
		return problem(game,"stage bounds")
	if h.ground:
		supports+=1
		var distance:=absf(h.ground.rect.position.y-h.pos.y)
		max_gap=maxf(distance,max_gap)
		if distance>0.25:return problem(game,"support height")
	# One-way platforms allow passage from below. Only closed solids count.
	var body:=h.body().grow(-0.15)
	for s:Platform in game.stage.surfaces(h.pos.x):
		if not s.enabled or not s.solid:continue
		solids+=1
		if body.intersects(s.rect):return problem(game,"%s %d intersects %s at %s"%[s.kind,s.id,body,s.rect])
	return true

func problem(game:Tour,detail:String) -> bool:
	failures+=1
	if failures<=25:printerr("FAIL ",Atlas.label(game.id)," ",origin," tick ",game.time," at ",game.hero.pos," ",detail)
	return false

class_name Playfield
extends Ink

var g: Tour
var animator:=Animator.new()
var camera:=CameraRig.new()
var trails:=Trails.new()
var horizon: Horizon
var landscape: Landscape
var interaction: Interactions
var actors: Encounter
var depths := Depth.new()
var suit:=0
var low:=false
var prefs: Dictionary
var size:=Vector2(1280,720)
var victory_time:=0
var _victory_elapsed:=0.0
var sparkle := 0

func _init() -> void:
	add_child(depths)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	visible=false

func bind(tour: Tour, bank: ArtBank, journal: Journal, screen: Vector2) -> void:
	g=tour
	art=bank
	prefs=journal.prefs
	suit=journal.costume
	camera=CameraRig.new()
	trails=Trails.new()
	animator=Animator.new()
	horizon=Horizon.new(g.world,g.id)
	landscape=Landscape.new(g.stage)
	interaction=Interactions.new(g)
	actors=Encounter.new(g)
	victory_time=0
	_victory_elapsed=0
	sparkle=0
	size=screen
	camera.follow(g,screen,0,0)
	visible=true
	advance(0,screen)

func motion() -> void:
	if g.stage != landscape.stage:
		landscape=Landscape.new(g.stage)
		sparkle=0
	if g.camera_cut:
		camera.snap = true
	trails.consume(g.events,horizon.colors[5])
	if g.hero.attack>9:
		sparkle=8
	sparkle=maxi(0,sparkle-1)
	if g.hero.ground and absf(g.hero.vel.x)>280 and g.t%9==0:
		trails.spray(g.hero.pos-Vector2(21*g.hero.face,2),2,horizon.colors[0],"dust",0.31)
	if g.hero.haste and g.t%5==1:
		trails.spray(g.hero.center(),2,Color("fff3a7"),"spark",0.58)
	if g.hero.swimming and g.t%6==0:
		trails.spray(g.hero.center(),1,Color("88eafb"),"dust",0.39)

func advance(dt: float,screen: Vector2) -> void:
	if not g:
		return
	size=screen
	clock += dt
	low=prefs.power
	landscape.low=low
	trails.low=low
	trails.step(dt)
	var won:=g.state==Tour.State.WON
	if won:
		_victory_elapsed+=dt
		victory_time=floori(_victory_elapsed*60)
	camera.follow(g,size,dt,trails.shake if prefs.shake else 0)
	animator.update(g.hero,g.time+victory_time,won,g.state in [Tour.State.FALL,Tour.State.LOST])
	var flare:=Vector2(-1000,-1000)
	if sparkle>0:
		flare=g.hero.center()-camera.offset
	elif g.boss and g.boss.active and not g.boss.dead:
		flare=g.boss.weak()-camera.offset
	else:
		for i in g.stage.items(g.hero.pos.x):
			if not g.taken.has(i) and g.data.items[i].type=="star":
				flare=Route.point(g.data.items[i])-camera.offset
				break
	depths.update(self,size,camera.offset,flare,low,g.world)
	queue_redraw()

func _draw() -> void:
	if not g:
		return
	var o:=camera.offset
	horizon.background(self,o,size,low,g.hero.pos.x/g.stage.goal.x)
	landscape.draw(self,o,size,g)
	interaction.draw_fields(self,o,size,false)
	interaction.draw_objects(self,o,size)
	actors.inhabitants(self,o,size)
	actors.guardian(self,o)
	_player(o)
	actors.projectiles(self,o,size)
	interaction.draw_fields(self,o,size,true)
	if not low:
		horizon.near(self,o,size)
	trails.draw(self,o,Rect2(Vector2.ZERO,size))

func _player(o: Vector2) -> void:
	var h:=g.hero
	var foot:=h.pos-o
	var center:=h.center()-o
	var support:=g.stage.floor_y(h.pos)
	if support < h.pos.y+270:
		var diff := clampf((support-h.pos.y)/270,0,1)
		shadow(Vector2(foot.x,support-o.y+2),55-21*diff,0.74-0.44*diff)
	var alpha := 1.0
	if h.invul>0 and (g.t/5)%2==1 and h.hit_stun<=0:
		alpha=0.56
	var angle:=0.0
	if g.state==Tour.State.FALL:
		var time:=1-g.pending/53.0
		foot.y+=time*(time-0.43)*390
		angle=time*PI*0.88
	if h.pulse:
		var k:=h.pulse/13.0
		draw_arc(foot,162*(1-k)+13,PI,TAU,32,Color(HONEY,k),7,true)
	if h.haste or h.shield or sparkle:
		glow(center,94,Color("78eaff72") if h.shield else Color("ffc44472"))
	if h.shield:
		draw_circle(center,58,Color("65dffb37"))
		draw_arc(center,58,0,TAU,50,Color("deffffc7"),3,true)
		draw_arc(center,54,PI*1.17,PI*1.51,20,Color("ecffffdc"),5,true)
	if h.diving:
		triangle(foot+Vector2(-23,-46),foot+Vector2(0,-144),foot+Vector2(23,-46),Color("ffcc5e92"))
	if h.magnet:
		for i in 3:
			draw_arc(center,32+fposmod(clock*94+i*52,146),0,TAU,35,Color("ffba7d5e"),1.4,true)
	animator.paint(self,foot+Vector2(0,3),g.time+victory_time,suit,h.face,1,Color(1,1,1,alpha),angle)
	if h.carrying:
		sprite("mechanisms",11,center+Vector2(28*h.face,-1),40,WHITE)

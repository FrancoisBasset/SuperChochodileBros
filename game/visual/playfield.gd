class_name Playfield
extends Ink

const LAVA:=preload("res://game/visual/lava.gdshader")
const WATER:=preload("res://game/visual/water.gdshader")
var waters:Array[ColorRect]=[]
var g: Tour
var figure: Ember
var echo: Ember
var double: Animator
var race: Encore
var opacity:=0.0
var depth_stage:Diorama
var projection:=false
var animator:=Animator.new()
var camera:=CameraRig.new()
var trails:=Trails.new()
var ribbon:Ribbon
var horizon: Horizon
var sky:=TextureRect.new()
var landscape: Landscape
var interaction: Interactions
var actors: Encounter
var depths := Depth.new()
var suit:=0
var low:=false
var cadence:=Cadence.new()
var prefs: Dictionary
var size:=Vector2(1280,720)
var victory_time:=0
var _victory_elapsed:=0.0
var sparkle := 0
var arrival:=-30
var arrival_pos:=Vector2.ZERO

func _init() -> void:
	sky.show_behind_parent=true
	sky.mouse_filter=Control.MOUSE_FILTER_IGNORE
	sky.expand_mode=TextureRect.EXPAND_IGNORE_SIZE
	sky.stretch_mode=TextureRect.STRETCH_SCALE
	add_child(sky)
	add_child(depths)
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	visible=false

func bind(tour: Tour, bank: ArtBank, journal: Journal, screen: Vector2) -> void:
	g=tour
	art=bank
	if figure:figure.reset()
	if echo:echo.reset()
	race=Encore.new(g,journal)
	double=Animator.new()
	opacity=0.0
	prefs=journal.prefs
	suit=journal.costume
	ribbon=Ribbon.new(journal.ribbon)
	camera=CameraRig.new()
	trails=Trails.new()
	animator=Animator.new()
	horizon=Horizon.new(g.world,g.id)
	horizon.light.zones=g.data.get("scenery",[])
	landscape=Landscape.new(g.stage)
	interaction=Interactions.new(g)
	interaction.has_volume=true
	interaction.known=Album.previous(g,journal)
	landscape.known=interaction.known
	actors=Encounter.new(g)
	victory_time=0
	arrival=-30
	_victory_elapsed=0
	sparkle=0
	size=screen
	camera.follow(g,screen,0,0)
	visible=true
	advance(0,screen)

func motion() -> void:
	race.frame(g)
	ribbon.trace(g)
	if g.stage != landscape.stage:
		landscape=Landscape.new(g.stage)
		landscape.known=interaction.known
		sparkle=0
	if g.camera_cut:
		camera.snap = true
	trails.consume(g.events,horizon.colors[5])
	for event in g.events:
		if event[0]=="fire" or event[0]=="nova":sparkle=8
		if event[0]=="arrive":
			arrival=g.time
			arrival_pos=g.hero.center()
	sparkle=maxi(0,sparkle-1)
	if g.hero.ground and absf(g.hero.vel.x)>280 and g.t%9==0:
		trails.spray(g.hero.pos-Vector2(21*g.hero.face,2),2,horizon.colors[0],"dust",0.31)
	if g.hero.haste and g.t%5==1:
		trails.spray(g.hero.center(),2,Color("fff3a7"),"spark",0.58)
	if g.hero.tumble:
		trails.spray(g.hero.pos-Vector2(24*g.hero.face,13),3,Color("ff8c23"),"spark",0.67,false)
	elif g.hero.dash:
		trails.spray(g.hero.center()-35*_heading(g.hero),3,Color("51fbff"),"spark",0.47,false)
	elif g.hero.wall and not g.hero.ground and g.t%4==0:
		trails.spray(g.hero.center()+Vector2(18*g.hero.wall,21),2,MILK,"dust",0.31)
	elif g.hero.boost:
		trails.spray(g.hero.pos,2,Color("fff19b"),"spark",0.24,false)
	if g.hero.swimming and g.t%6==0:
		trails.spray(g.hero.center(),1,Color("88eafb"),"dust",0.39)

func advance(dt: float,screen: Vector2) -> void:
	if not g:
		return
	size=screen
	clock += dt
	cadence.configure(prefs.graphics)
	low=cadence.tier==2
	landscape.low=low
	interaction.low=low
	trails.low=low
	trails.step(dt)
	var won:=g.state==Tour.State.WON
	if won:
		_victory_elapsed+=dt
		victory_time=floori(_victory_elapsed*60)
	camera.follow(g,size,dt,trails.shake if prefs.shake else 0)
	horizon.light.locate(g.hero.pos.x,g.in_room())
	horizon.light.tune(sky,art,camera.offset,size,g.hero.pos.x/g.stage.goal.x,clock,low)
	animator.update(g.hero,g.time+victory_time,won,g.state in [Tour.State.FALL,Tour.State.LOST])
	projection=prefs.model and DisplayServer.get_name()!="headless"
	if projection:
		if not figure:
			figure=Ember.new()
			add_child(figure)
		var firelight:=clampf(sparkle/9.0,0.0,1.0)*0.086
		figure.pose(g.hero,animator.state,g.time+victory_time,suit,g.world,g.time+victory_time-animator.since,firelight,horizon.light)
	_chase()
	var flare:=Vector2(-1000,-1000)
	if sparkle>0:
		flare=g.hero.center()-camera.offset+Vector2(62*g.hero.face,-6).rotated(g.hero.angle if g.hero.planet>=0 else 0.0)
	elif g.boss and g.boss.active and not g.boss.dead:
		flare=g.boss.weak()-camera.offset
	else:
		for i in g.stage.items(g.hero.pos.x):
			if not g.taken.has(i) and g.data.items[i].type=="star":
				flare=Route.point(g.data.items[i])-camera.offset
				break
	for index in g.volcanoes:
		var b:=g.lava_rect(index)
		var dist:=b.position.y-g.hero.pos.y
		if b.position.x<g.hero.pos.x and b.end.x>g.hero.pos.x and dist<240 and not sparkle:
			flare=Vector2(g.hero.pos.x,b.position.y)-camera.offset
			break
	if DisplayServer.get_name()!="headless":
		if not depth_stage:
			depth_stage=Diorama.new()
			add_child(depth_stage)
		depth_stage.present(g,art,camera.offset,size,cadence.tier,clock,flare,0.63 if sparkle else 0.41,horizon.light,figure if projection else null)
	_basins()
	depths.update(self,size,camera.offset,flare,low,g.world,horizon.light,g.hero.center()-camera.offset)
	queue_redraw()

## Pool the translucent surfaces. CanvasItem.draw_mesh ignores the mesh
## material on this renderer, so each visible waterline has a ColorRect.
func _basins()->void:
	var area:=Rect2(camera.offset,size).grow(18)
	var n:=0
	for i in g.data.fields.size():
		var f:Dictionary=g.data.fields[i]
		var hot:bool=f.type in ["lava","tide","eruption"]
		if (not hot and f.type not in ["water","current","lagoon"]) or g.switches.has(f.get("link","")):continue
		var b:=g.lava_rect(i) if hot else Fields.bounds(f,g.t)
		if not area.intersects(b):continue
		n=_pool(n,b,hot,float(f.get("force",0)))
	if g.boss and g.boss.locked():
		var w:=g.boss.ward
		if w.water.has_area():n=_pool(n,w.water,false,-52*sin(w.age*0.031))
		if w.lava.has_area():n=_pool(n,w.lava.grow_individual(0,0,0,23),true,0.0)
	for j in range(n,waters.size()):waters[j].visible=false

func _pool(n:int,b:Rect2,hot:bool,flow:float)->int:
	if n==waters.size():
		var layer:=ColorRect.new()
		layer.mouse_filter=Control.MOUSE_FILTER_IGNORE
		var mat:=ShaderMaterial.new()
		mat.shader=WATER
		layer.material=mat
		add_child(layer)
		move_child(layer,0)
		waters.append(layer)
	var water:=waters[n]
	n+=1
	water.visible=true
	water.position=b.position-camera.offset-Vector2(0,12)
	water.size=Vector2(b.size.x,maxf(22,b.size.y+(12 if hot else -20)))
	var fluid:=LAVA if hot else WATER
	if water.material.shader!=fluid:water.material.shader=fluid
	water.material.set_shader_parameter("phase",clock)
	if not hot:
		water.material.set_shader_parameter("flow",flow)
		water.material.set_shader_parameter("hero",g.hero.center()-b.position+Vector2(0,12))
	water.material.set_shader_parameter("extent",water.size)
	water.material.set_shader_parameter("origin",b.position)
	water.material.set_shader_parameter("cheap",low)
	return n

func _draw() -> void:
	if not g:
		return
	var o:=camera.offset
	if g.in_room():Cloister.backdrop(self,o,size,g,low)
	else:horizon.background(self,o,size,low,g.hero.pos.x/g.stage.goal.x,true)
	if g.boss and g.boss.active:
		actors.arena(self,o,size,low)
	if depth_stage:
		draw_texture_rect(depth_stage.get_texture(),Rect2(Vector2.ZERO,size),false)
	if g.boss and g.boss.active:Arena.beacons(self,g.boss,o,low)
	landscape.draw(self,o,size,g,depth_stage!=null)
	interaction.draw_fields(self,o,size,false)
	interaction.draw_objects(self,o,size,depth_stage!=null)
	actors.inhabitants(self,o,size,depth_stage!=null)
	actors.guardian(self,o,depth_stage!=null and depth_stage.sovereign!=null,low)
	ribbon.draw(self,o,low)
	if g.hero.suds or g.foam.ttl:Lustre.draw(self,g,o,low,projection)
	if opacity>0:_rival(o)
	_player(o)
	actors.projectiles(self,o,size)
	actors.outline(self,o)
	interaction.draw_fields(self,o,size,true)
	trails.draw(self,o,Rect2(Vector2.ZERO,size))
	if g.time>=arrival and g.time<arrival+18:
		Cloister.passage(self,arrival_pos-o,size,(g.time-arrival)/18.0,low)

func _player(o: Vector2) -> void:
	var h:=g.hero
	var foot:=h.pos-o
	var center:=h.center()-o
	var support:=g.stage.floor_y(h.pos)
	if support < h.pos.y+270 and h.planet<0 and h.manta<0:
		var diff := clampf((support-h.pos.y)/270,0,1)
		var landing:=Vector2(foot.x,support-o.y+2)
		shadow(landing,56-22*diff,(0.68 if not low else 0.83)-0.37*diff)
		if prefs.guide and h.swing<0 and h.bud<0 and not h.ground and not h.swimming and not h.climbing and diff>0.15:
			var spot:=Color("ffea7cd0")
			draw_set_transform(landing,0,Vector2(1,0.27))
			draw_arc(Vector2.ZERO,18-diff*5,0,TAU,32,spot,3.8,true)
			draw_set_transform_matrix(Transform2D.IDENTITY)
			draw_circle(landing,3.1,Ink.WHITE,true,-1,true)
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
	if h.manta>=0:
		_wings(h,foot)
		if h.twirl:angle=sin(h.twirl*TAU/Zephyr.ROLL)*0.46
	if h.rail>=0:
		pill(foot-Vector2(0,4),Vector2(83,12),NAVY,6)
		pill(foot-Vector2(0,6),Vector2(82,6),HONEY,4)
		for j in 11:
			var q:=fposmod(g.t*0.089+j*0.409,1.0)
			var p:=foot-Vector2(27+118*q,4+q*(32+sin(j*3.0)*29))
			draw_line(p,p+Vector2(12*q,2),Color(MINT,1.0-q),4,true)
	if h.planet>=0:
		var normal:=Vector2.UP.rotated(h.angle)
		var touch:=center-normal*Runner.HEIGHT*0.5
		ellipse(touch,31,5,Color("22183260"),h.angle)
		if prefs.guide:
			var dir:=(normal*831+normal.orthogonal()*h.orbit_speed*0.57).normalized()
			for j in 3:
				var p:=center+dir*(64+18*j+5*sin(clock*8))
				line_strip([p+dir.orthogonal()*7,p+dir*6,p-dir.orthogonal()*7],Color("f3ffff",0.86-0.23*j),4)
	elif h.trail or h.fx.has("space") or h.pollen:
		glow(center,76,Color("72eaff5b"))
		for i in 7:
			var t:=fposmod(g.t*0.06+i*0.47,1.0)
			starlet(center-h.vel*t*0.23+Vector2(12*cos(i*83),19*sin(i*8)),6,Color(MINT,1.0-t),clock)
	if h.rime:
		var pulse:float=1.0 if h.rime>99 else .52+.48*cos(g.time*.17)
		glow(center,85,Color(Regalia.POOL,.44*pulse))
		if not projection:Regalia.flake(self,center-Vector2(0,53),15,Regalia.PEARL,clock*.77)
		for j in 3:
			var a:=g.t*.056+TAU*j/3.
			starlet(center+Vector2.from_angle(a)*51-h.vel*.032,4.7,Color(Regalia.PEARL,pulse),a)
	if h.shell:
		var at:=center-Vector2(0,7)
		var pulse:float=1.0 if h.shell>121 else .5+.5*absf(sin(g.time*.17))
		glow(at,83,Color(Regalia.MINT,.55*pulse))
		if h.drilling():
			var lamp:=at+Vector2(12*h.face,-36).rotated((h.rotation if h.tumble else 1.65)*h.face)
			glow(lamp,78,Color("ccff9f87"))
		if h.drilling() or not projection:
			for i in 4:
				var a:=g.time*.19+i*PI*.5
				draw_arc(at,45+4*sin(2*a),a,a+.9,13,Color(Regalia.MINT,pulse),5,true)
	if h.tumble:
		var fire:=foot-Vector2(0,39)
		glow(fire,114,Color("ff8812ba"))
		var slope:float=atan(h.ground.grade()) if h.ground else h.vel.angle()+(PI if h.face<0 else 0)
		var heading:=Vector2.from_angle(slope)*h.face
		var side:=heading.orthogonal()
		var flame:=Color("2beec3db") if h.shell else Color("ff6322df")
		for j in 9:
			var root:=fire+side*(j-4)*9-heading*17
			var tip:=root-heading*(117-absf(j-4)*22+16*sin(j*1.6+g.t*0.49))
			triangle(root-side*10,tip,root+side*10,Color("ffb41fe6") if j%2 else flame)
		for j in 3:
			var a:=h.rotation*h.face+j*TAU/3.0
			draw_arc(fire,41,a,a+1.79,18,flame,7.3,true)
			draw_arc(fire,40,a,a+1.52,18,Color("fff09e"),4,true)
	if h.surge:
		var dir:=h.jet.normalized()
		for j in 7:
			var a:=center+dir.orthogonal()*(j-3.0)*6
			draw_line(a,a-dir*(69+j%3*29),Color("83ffffac"),5.8,true)
			draw_arc(a-dir*(88+j%3*29),4+j%2*4,0,TAU,11,Ink.MILK,1.6,true)
	if h.dash:
		var dir:=_heading(h)
		var src:=center+Vector2(0,-6)
		var side:=dir.orthogonal()
		for j in 7:
			var start:=src+side*(j-3)*7.41
			var b:=start-dir*(106+58*cos(j*1.6+g.t*0.3))
			triangle(start-side*7,b,start+side*7,Color("ccfcffbe") if j%2 else Color("21e5ff86"))
		glow(src-dir*56,118,Color("50dfffd8"),0.43)
	if h.charge>9:
		var f:=clampf(h.charge/float(Runner.CHARGE_TICKS),0,1)
		var jaw:=center+Vector2(40*h.face,-16 if not h.sliding else -1).rotated(h.angle if h.planet>=0 else 0.0)
		glow(jaw,48*f,Color("37e3ffc5") if h.rime else Color("ff7322c5"))
		draw_circle(jaw,13*f,Regalia.POOL if h.rime else Color("ff9f19"),true,-1,true)
		draw_circle(jaw-Vector2(2,1),8*f,Regalia.PEARL if h.rime else Color("fff6ad"),true,-1,true)
		for i in 4:
			starlet(jaw+Vector2.from_angle(clock*7+i*PI/2)*(17+14*(1-f)),(6+2*sin(clock*34))*f,Ink.MILK,clock*5)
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
	if projection:
		var ratio:=0.99
		var pivot:=foot-Vector2(0,Ember.CENTER*ratio-2)
		var extent:=Vector2.ONE*Ember.UNIT*ratio
		if h.tumble:pivot.y+=8
		elif h.sliding:pivot.y+=3
		if h.diving:pivot.y-=2
		if h.dash:
			pivot.y-=6
			if h.fx.has("space"):angle=Vector2(absf(h.jet.x),h.jet.y).angle()
		if h.pollen:
			pivot=center
			angle=Vector2(absf(h.vel.x),h.vel.y).angle()
		elif h.bud>=0:pivot.y+=12
		if suit==5:glow(center,84,Color("d4a9ff83"))
		if h.planet>=0:
			pivot=center+Vector2.UP.rotated(h.angle)*(Ember.CENTER*ratio-Runner.HEIGHT*0.5-2)
			angle=h.angle*h.face
		draw_set_transform(pivot,angle*h.face)
		draw_texture_rect(figure.get_texture(),Rect2(-0.5*extent,extent),false,Color(1,1,1,alpha))
		draw_set_transform_matrix(Transform2D.IDENTITY)
		if animator.state=="sleep":
			txt("Z",pivot+Vector2(48,-6+sin(clock*3)*3),21,WHITE,true,4)
	else:
		if h.tumble:angle=h.rotation
		elif h.planet>=0:
			angle=h.angle*h.face
			foot=center+Vector2(0,10)+Vector2.UP.rotated(h.angle)*10+Vector2(0,Runner.HEIGHT*0.5)
		animator.paint(self,foot+Vector2(0,3),g.time+victory_time,suit,h.face,1.16,Color(1,1,1,alpha),angle)
	if h.carrying:
		sprite("mechanisms",11,center+Vector2(37*h.face,1).rotated(h.angle if h.planet>=0 else 0.0),44,WHITE)

func _heading(h:Runner)->Vector2:
	return h.jet.normalized() if h.fx.has("space") and h.jet else Vector2(h.face,0)

## The record holder has a separate world, animator and camera texture.
## Fade it out where silhouettes overlap and at the edges of the screen.
func _chase()->void:
	opacity=0.0
	if not prefs.mirror or not race.leader or g.state!=Tour.State.PLAY:return
	var h:=race.leader.hero
	var p:=h.center()-camera.offset
	var margin:=minf(minf(p.x,size.x-p.x),minf(p.y,size.y-p.y))
	var distance:=p.distance_to(g.hero.center()-camera.offset)
	opacity=0.59*smoothstep(-43,71,margin)*smoothstep(66,151,distance)
	opacity*=1.0-smoothstep(race.best,race.best+50,g.time)
	if opacity<=0:return
	double.update(h,g.time,race.leader.state==Tour.State.WON)
	if not projection or low:return
	if not echo:
		echo=Ember.new(144)
		echo.name="Record"
		echo.msaa_3d=Viewport.MSAA_DISABLED
		echo.varnish.set_shader_parameter("echo",1.0)
		add_child(echo)
	echo.pose(h,double.state,g.time,0,g.world,g.time-double.since)

func _rival(o:Vector2)->void:
	var h:=race.leader.hero
	var foot:=h.pos-o
	var mid:=h.center()-o
	var tint:=Color("67edff",opacity)
	var tilt:=h.angle if h.planet>=0 else 0.0
	glow(mid,84,Color("66dfff",opacity*0.55),0.66)
	if projection and not low:
		var pivot:=foot-Vector2(0,44.5)
		if h.tumble:pivot.y+=8
		elif h.sliding:pivot.y+=3
		if h.diving:pivot.y-=2
		if h.dash:
			pivot.y-=6
			if h.fx.has("space"):tilt=Vector2(absf(h.jet.x),h.jet.y).angle()*h.face
		if h.pollen:
			pivot=mid
			tilt=Vector2(absf(h.vel.x),h.vel.y).angle()*h.face
		elif h.bud>=0:pivot.y+=12
		if h.planet>=0:pivot=mid+Vector2.UP.rotated(tilt)*(44.5-Runner.HEIGHT*0.5)
		var extent:=Vector2.ONE*Ember.UNIT*0.99
		draw_set_transform(pivot,tilt)
		draw_texture_rect(echo.get_texture(),Rect2(-0.5*extent,extent),false,Color(1,1,1,opacity))
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		double.paint(self,foot+Vector2(0,3),g.time,0,h.face,1.16,tint,tilt*h.face)
	var p:=mid-Vector2(0,79)
	var amount:=opacity/0.59
	pill(p,Vector2(91,26),Color(NAVY,amount*0.86),13)
	txt("Record",p,18,Color("a7faff",amount))
	triangle(p+Vector2(-6,13),p+Vector2(6,13),p+Vector2(0,20),Color("a7faff",amount))

func _wings(h:Runner,p:Vector2)->void:
	var arc:=clampf(h.vel.y/309,-1,1)*.21
	for i in 6:
		var ratio:=fposmod(g.t*.034+i*.337,1)
		var tail:=p+Vector2((-101-140*ratio)*h.face,42-69*ratio*arc+14*sin(i*8+ratio*3.1))
		starlet(tail,8*(1-ratio),Color(Ink.MINT if i%2 else Ink.HONEY,1-ratio),ratio*3.1)
	if h.twirl:
		glow(p,155,Color("3cf5ff96"))
		for i in 3:
			var a:=g.t*.46+i*TAU/3
			draw_arc(p,87,a,a+1.6,22,Ink.MINT,7,true)
			draw_arc(p,84,a+.17,a+1.4,22,Ink.MILK,3.8,true)

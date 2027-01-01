class_name Frontispiece
extends Diorama

## Native title, menu, map and costume previews share one scene and one
## camera. Released before gameplay so the two never compete for memory.
const SCREENS:=["title","menu","levels","worlds","intro","collection","epilogue","stats","victory","lost"]
const SHAPE:=[
	[10,-12,20,-21,8,7,-24,24,-14,19],[-9,24,-9,14,-13,-2,32,1,18,-16],
	[16,-13,-18,13,28,8,-11,-19,18,-12],[21,11,-22,4,14,-8,10,26,-32,7],
	[-16,22,-19,-7,24,17,14,-17,21,3],[18,1,-17,24,-9,-19,21,-4,4,19],
	[-5,24,2,-14,11,7,-24,5,21,-12],[4,-23,18,-27,6,9,-19,24,-19,6],
	[23,-14,5,23,-7,-12,15,-18,13,22],[-10,23,-8,18,-19,14,-6,20,-5,13]]
var cells:Array[Vector2]=[]
var avatar:=Vector2.ZERO
var foot:=Vector2.ZERO
var depart:=Vector2.ZERO
var destination:=-1
var here:=-99.0
var lord:Guardian
var zoo:Array[Critter]=[]
var leaf:=-1
var map_time:=0.0
var logo:Sculpture
var model:=Runner.new()
var deck:=Platform.new({"type":"land","x":0,"y":0,"w":300,"h":400},0)
var seat:=Node3D.new()
var lead:Ember
var mark:=Vector2.ZERO
var scale_mark:=1.0
var twinkle:=Vector2.ZERO
var origin:=Vector2.ZERO
var width_ship:=1.0
var place:=""
var panorama:Horizon
var showpiece:=false

func _init()->void:
	super()
	name="Avant-scène"
	add_child(seat)
	lead=Ember.new(2,seat)
	add_child(lead)
	lead.varnish.set_shader_parameter("edge",.38)
	paint[METAL].set_shader_parameter("oblique",0.0)
	paint[METAL].set_shader_parameter("ground_shadow",0.0)
	paint[METAL].set_shader_parameter("edge",.39)
	paint[MIDDLE].set_shader_parameter("haze",.265)
	paint[LOOT].set_shader_parameter("edge",.28)

static func target(c:Interface)->int:
	if c.screen=="title" or c.screen=="worlds":return 0
	if c.screen=="menu":return int(c.journal.checkpoint.get("id",c.journal.unlocked()))/10
	return c.world

func update(c:Interface)->void:
	var art:=c.art
	var w:=target(c)
	var key:="zone%d"%w
	if not art.textures.has("works") or not art.textures.has("signature") or (not art.textures.has(key) and c.screen!="worlds"):
		place=""
		return
	var before:=active
	active=0
	if world!=w:
		world=w
		panorama=Horizon.new(world,world*10)
		var col:=Skylight.rgb(Atlas.COLORS[world][6]).lerp(Vector3.ONE,.42)
		for p in paint:p.set_shader_parameter("fog_color",col)
	zone=art.textures.get(key)
	common=art.textures.works
	logo=art.textures.signature
	time=c.clock
	ticks=int(time*60)
	if place!=c.screen:
		destination=-1
		map_time=c.clock
	place=c.screen
	leaf=c.page
	showpiece=c.screen=="title" or c.screen=="menu"
	paint[HERBS].set_shader_parameter("phase",time)
	var extent:=c.box.size
	var eco:bool=c.journal.prefs.power
	if view!=extent or sparse!=eco:
		view=extent
		lens.size=view.y
		sparse=eco
		var budget:=minf(1.0,1984.0/extent.x)
		size=Vector2i((extent*(.77 if eco else 1.0)*budget).round()).max(Vector2i.ONE*2)
		msaa_3d=Viewport.MSAA_DISABLED if eco else Viewport.MSAA_2X
	seat.visible=showpiece
	if showpiece:
		_welcome(c)
	elif place=="worlds":
		_archipelago(c)
	elif place=="levels":
		_map(c)
	elif place=="intro":
		_chapter(c)
	elif place=="collection":
		if leaf==0:_showroom(c)
		elif leaf==3:_book(c)
	elif place=="stats" and not leaf:
		var island:=c.center+Vector2(-386,49+5*sin(time*1.35))
		place_island(world,island,.993,.301*sin(time*.95),LOOT)
	elif place=="epilogue":
		_finale(c)
	elif place in ["victory","lost"]:_plinth(c)
	for i in range(active,before):
		pieces[i].visible=false
		pieces[i].mesh=null
	render_target_update_mode=UPDATE_ONCE

func _welcome(c:Interface)->void:
	var title:=place=="title"
	var k:=clampf(c.safe.size.y/694,.85,1.08)
	var phase:=time*.83
	var size_x:=c.safe.size.x
	var dive:=cos(1.7*time)
	var factor:=1.0+.043*sin(PI*clampf(c.screen_time*2.7,0,1))
	var bob:=sin(phase*1.76)
	var x:=c.safe.position.x+size_x*(.275 if title else .272)
	var y:=c.center.y
	scale_mark=minf(size_x*(.000737 if title else .000595),1.06 if title else .825)*factor*minf(1.0,k)
	mark=Vector2(x,y-(98 if title else 199)*k+4*sin(phase*2.4))
	width_ship=minf(size_x*.000769,1.04)*minf(1.03,k)
	origin=Vector2(c.safe.position.x+size_x*.761+12*cos(phase*.56),y+(175+15*bob)*k)
	var gain:=width_ship
	# Vista and foreground drift at different speeds from the windship.
	_landmarks()
	var ship:=Basis.from_euler(Vector3(-.054+.024*sin(phase+.4),.287+.107*cos(.9*phase),.045*dive-.021)).scaled(Vector3.ONE*gain)
	var keel:=Transform3D(ship,project(origin.x,origin.y,14))
	var fan:=Transform3D(Basis(Vector3.RIGHT,-time*13.47),Vector3(346,-58,0))
	spawn(logo.meshes.gondola,METAL).transform=keel
	spawn(logo.meshes.prow,METAL).transform=keel
	spawn(logo.meshes.fan,METAL).transform=keel*fan
	for s:int in [-1,1]:
		var fin:=Transform3D(Basis.from_euler(Vector3(-.25*s+.16*sin(time*3.1),-.13*s,.1+.17*sin(time*3.1))),Vector3(132,-41,173*s))
		if s<0:fin.basis=fin.basis.scaled(Vector3(1,1,-1))
		spawn(logo.meshes.wing,METAL).transform=keel*fin
	var jump:=fmod(time+1.4,6.53)
	var wave:=clampf((jump-3.1)/1.06,0.0,1.0)
	var up:=4*wave*(1-wave)
	model.face=-1
	model.ground=null if up else deck
	model.vel.y=(2*wave-1)*541
	model.vel.x=0
	var motion:="jump" if up else "greet"
	lead.pose(model,motion,ticks,c.journal.costume,world,ticks)
	var hero_size:=4.01 if title else 3.93
	seat.transform=keel*Transform3D(Basis(Vector3.UP,-.22).scaled(Vector3.ONE*hero_size),Vector3(-12,13+(76 if title else 48)*up,7))
	var lit:=Basis.IDENTITY.scaled(Vector3(1-.24*up,1,1-.31*up))
	spawn(logo.meshes.footprint,LOOT).transform=keel*Transform3D(lit,Vector3(-18,10,8))
	var star_scale:=gain*(1.46+.085*sin(time*3.1))
	twinkle=origin+Vector2(-246-7*sin(phase*1.3),-303+23*cos(time*1.68))*gain
	_piece("star",twinkle.x,twinkle.y,433,Vector3.ONE*star_scale,LOOT,Vector3(-ANGLE,cos(time*2.5)*.51,.21*sin(time*3.7)))
	for i in 2:
		var gem:=origin+Vector2(173+54*i+7*sin(time+i),-312-67*i-23*sin(1.75*time+i))*gain
		_piece("shard",gem.x,gem.y,321,Vector3.ONE*(1.73-.41*i)*gain,LOOT,Vector3(-ANGLE,time*2.2+i,-.31+.23*sin(time*2.8)))
	var badge:=Basis.from_euler(Vector3(-ANGLE+.031*dive,.039*sin(phase),.011*bob)).scaled(Vector3.ONE*scale_mark)
	for i in 4:
		var tag:String=["backing","SUPER","CHOCHODILE","BROS"][i]
		var at:=project(mark.x,mark.y,901)
		if i:at.y+=sin(phase*2.91+i*3.2)*1.6
		spawn(logo.meshes[tag],LOOT).transform=Transform3D(badge,at)
	for s:int in [-1,1]:
		var star:=mark+Vector2(-216 if s<0 else 156,-69 if s<0 else -123)*scale_mark
		_piece("star",star.x,star.y,941,Vector3.ONE*scale_mark*(1.22 if s<0 else .7),LOOT,Vector3(-ANGLE,.27*cos(1.65*time),.32*s+.09*sin(time*2.7)))

func _landmarks()->void:
	var lift:=cos(time*.65)*23
	var left:=view.x*.04-53*sin(time*.27)
	var x:=view.x*.775
	if world==0:
		var y:=view.y*.926+lift
		vistas._valley(self,"m",view.x*.49+28*sin(time*.31),y,-1367,.715,1)
		vistas._valley(self,"v",left-27,y+37,-1281,.62,3)
		vistas._valley(self,"o",view.x+29+17*sin(time*.62),y-13,-1453,.95,6)
		_piece("balloon",x-308+78*sin(time*.11),view.y*.24+13*sin(time*.92),-1719,Vector3.ONE*.61,MIDDLE,Vector3(0,.35*time,.063*sin(time*1.74)))
		_piece("balloon",view.x*.061+41*cos(time*.18),view.y*.34+16*sin(time*.87),-1610,Vector3.ONE*.35,MIDDLE)
	else:
		var id:=world*10
		vistas.course=Landmarks.COURSES[world][1]
		vistas.world=world
		vistas.seed_id=id
		vistas.span=747
		o.x=1017-254*cos(time*.17)
		vistas.draw(self,view.y*.81+lift)
	if not sparse:
		for i in range(-1,ceili(view.x/211)+2):
			var dx:=218*i+fposmod(time*30,218)
			var j:=int(floorf(time*30/218))-i
			var h:=.97+.16*cos(j*521)
			var base:=view.y+66+29*sin(1.04*j)
			_piece("bush%d"%posmod(j,2),dx,base,-252,Vector3.ONE*h*1.66,FOLIAGE,Vector3(0,.24*cos(j),.02*sin(time+j)))
			_piece("grass%d"%posmod(j,3),dx+84,base-38,-229,Vector3.ONE*h*1.8,HERBS)

func draw(c:Interface)->void:
	var img:=c.art.image_for(world)
	c.cover(img,c.box,Ink.WHITE,Vector2(.44+.29*cos(.11*time),.48+.21*cos(.29*time)),1.125)
	c.draw_texture_rect(c.art.edge,c.box,false,Color("19306961"))
	c.glow(mark,483*scale_mark,Color("35cde66f"),.72)
	c.glow(twinkle,172*width_ship,Color("fff087ed"))
	if not sparse:panorama.weather(c,Vector2(-time*85,0),view,false)
	c.draw_texture_rect(get_texture(),c.box,false)
	c.starlet(mark+Vector2(-204,-94)*scale_mark,13+7*cos(time*4),Ink.WHITE,time*.71)
	c.starlet(mark+Vector2(245,29)*scale_mark,14+6*sin(3.1*time),Ink.WHITE,.47*sin(time*1.72))
	c.icon("fire",mark+Vector2(172+1.5*sin(time*.8),82+5*sin(time*3))*scale_mark,81*scale_mark,Ink.WHITE,.23+.08*sin(time*2.7))
	for i in 3:
		var p:=twinkle+Vector2.from_angle(2.07*i+time)*width_ship*49
		c.starlet(p,8.5+3*sin(time*3.1+i),Ink.MILK,time*i)
	c.motes()

static func islands(c:Interface)->Array[Vector2]:
	var pts:Array[Vector2]=[]
	var stride:=minf(289,c.safe.size.x/5.15)
	var height:=minf(286,c.safe.size.y*.37)
	for i in 10:
		var col:=i%5 if i<5 else 4-i%5
		var sway:=sin(c.clock*1.41+i*.52)*6
		var y:=(height if i>=5 else 0.0)-height*.5+16*sin(1.81*i)+sway
		pts.append(c.center+Vector2(stride*(col-2),y))
	return pts

static func route(c:Interface)->Array[Vector2]:
	var pts:Array[Vector2]=[]
	var span:=minf(271,(c.safe.size.x-322)*.25)
	var high:=c.safe.position.y+214
	var low:=c.safe.end.y-288
	var upper:=lerpf(high,low,.5)-minf(134.0,(low-high)*.5)
	var lower:=lerpf(high,low,.5)+minf(134.0,(low-high)*.5)
	for i in 10:
		var col:=i%5 if i<5 else 4-i%5
		var amp:=minf(span*.103,23)
		var xx:float=c.center.x+(col-2)*span+amp*sin(i*7.9+c.world*1.91)
		var yy:float=(upper if i<5 else lower)+SHAPE[c.world][i]+2.7*sin(c.clock*.91+i*1.287)
		pts.append(Vector2(xx,yy))
	return pts

func place_island(w:int,at:Vector2,s:float,dir:float,mat:int,depth:=0.0,raise:=0.0)->void:
	var prop:=Basis.from_euler(Vector3(.064,dir,0)).scaled(Vector3.ONE*s)
	var root:=Transform3D(prop,project(at.x,at.y,depth))
	var top:=root.translated_local(Vector3.UP*raise)
	spawn(logo.meshes["isle%d"%w],mat).transform=root
	spawn(logo.meshes["crest%d"%w],mat).transform=top
	if w==0:
		var spin:=Basis(Vector3.BACK,time*.91+.5)
		spawn(logo.meshes.blades,mat).transform=top*Transform3D(spin,Vector3(0,89,67))
	elif w==7:
		var spin:=Basis(Vector3.BACK,-time*2.7)
		spawn(logo.meshes.hand,mat).transform=top*Transform3D(spin,Vector3(0,112,74))
	elif w==1 or w==3:
		var spin:=Basis(Vector3.UP,time*2.9).scaled(Vector3.ONE*.65)
		spawn(logo.meshes.beam,mat).transform=top*Transform3D(spin,Vector3(0,186+11*sin(time*2.21),3))

func _archipelago(c:Interface)->void:
	cells=islands(c)
	var base:=minf(.698,(c.safe.size.x/5.15)*.00251)
	for i in 10:
		var p:=cells[i]
		var open:=c.journal.open(i*10)
		var hover:=c.hot("world/%d"%i)
		var chosen:=c.world==i or hover
		var scale0:=base*(1.105 if hover else (1.061 if chosen else 1.0))
		var yaw:=sin(i*49.0)*.24+.136*sin(time*1.07+i)
		var mat:=LOOT if open or hover else FOLIAGE
		place_island(i,p,scale0,yaw,mat,(i/5)*388.0)
		if not sparse and i in [3,5,8,9]:
			var a:=.63*time+i
			var r:=.88*scale0
			var position0:=Vector3(p.x+93*cos(a),p.y-45+9*sin(time*1.5+i),386*(i/5)+112*sin(a))
			spawn(common.meshes.shard,mat).transform=Transform3D(Basis.from_euler(Vector3(-ANGLE,2.1*time,.29*cos(a))).scaled(Vector3.ONE*r),project(position0.x,position0.y,position0.z))

func _map(c:Interface)->void:
	cells=route(c)
	vistas.course=Landmarks.COURSES[world][(c.index%10)]
	vistas.world=world
	vistas.seed_id=world*10+2
	vistas.span=747
	o.x=862+262*sin(time*.136+world)
	vistas.draw(self,view.y*.93)
	# Bridges are projected from the same moving anchors as the islands.
	for j in range(1,cells.size()):
		var end:=cells[j]
		var begin:=cells[j-1]
		var s:=1.0 if end.x>begin.x else -1.0
		if j==5:s=1.0
		var v:=(end-begin)*s
		var length:=maxf(24,v.length()-86)
		var a:=v.angle()
		var basis:=Basis(Vector3.RIGHT,-ANGLE)*Basis(Vector3.BACK,-a)*Basis(Vector3.RIGHT,.55)
		var m:=LOOT if c.journal.open(world*10+j) else FOLIAGE
		var origin_at:=(begin+end)*.5
		spawn(logo.meshes.causeway,m).transform=Transform3D(basis.scaled_local(Vector3(length/100.0,1.0,1.0)),project(origin_at.x,origin_at.y,-327))
	for j in cells.size():
		var p:=cells[j]
		var id:=world*10+j
		var open:=c.journal.open(id)
		var chosen:=c.index==id
		var done:bool=(c.journal.trials if c.expert else c.journal.levels).has(str(id))
		var s:=(1.03 if chosen else (1.0 if c.hot("select/%d"%id) else .91))
		var h:=57.3*(j/5)
		var direction:=-1.0 if j%2 else 1.0
		var base:=Basis(Vector3.RIGHT,.238)
		var pos:=project(p.x,p.y,h)
		var hue:=LOOT if open else FOLIAGE
		spawn(logo.meshes["bank%d"%world],hue).transform=Transform3D(base.scaled(Vector3(s,.866,.91)),pos)
		var tag:="journey" if done else ("record" if c.expert else "start")
		if not open:tag="blocked"
		spawn(logo.meshes[tag],LOOT).transform=Transform3D(base.scaled(Vector3.ONE*s),pos+Vector3.UP*5)
		if not sparse:
			_piece("grove%d"%(j%2),p.x+direction*56,p.y-12,h-71,Vector3.ONE*(.256+.06*sin(j*12.7)),hue,Vector3(0,.41*cos(j),.034*sin(time*3.2+j)))
			_piece("grass%d"%(j%3),p.x-direction*56,p.y-3,h+2,Vector3.ONE*.68,hue)
		if done and j!=9:
			_piece("pennant1",p.x-48*direction,p.y-3,h+33,Vector3.ONE*.47,LOOT)
			_piece("flag1",p.x-48*direction,p.y-49,h+43,Vector3.ONE*.47,LOOT,Vector3(-ANGLE,.46*sin(time*3.2+j),.067*sin(time*6.6)))
	_guardian(c,cells[9]-Vector2(7,22),.403,1)
	_march(c)

func _guardian(c:Interface,at:Vector2,s:float,facing:int)->void:
	var key:="lord%d"%world
	if not c.art.textures.has(key):return
	if not lord or lord.world!=world:
		lord=Guardian.new(world,Vector2.ZERO)
	lord.facing=facing
	lord.timer=ticks%198
	lord.pulse=.028*sin(time*3)
	lord.tilt=.05*sin(time*1.88)
	lord.action=Guardian.PATTERNS[world][(ticks/198)%Guardian.PATTERNS[world].size()]
	animator.draw(self,c.art.textures[key],lord,at,s,true)

func _march(c:Interface)->void:
	var j:=c.index%10
	var target_point:=cells[j]-Vector2(0,25)
	if j==9:target_point.x+=69
	if destination<0 or absi(c.index/10-destination/10)>0:
		avatar=target_point
		depart=avatar
		destination=c.index
		here=time-1.0
	if c.index!=destination:
		depart=avatar
		destination=c.index
		here=time
	var progress:=clampf((time-here)/.37,0,1)
	var delta_y:=-sin(progress*PI)*58
	avatar=depart.lerp(target_point,smoothstep(0,1,progress))+Vector2(0,delta_y)
	seat.visible=true
	var angle:=-.31 if progress==1.0 else .03
	model.face=signf(target_point.x-depart.x) if progress<1 else (-1.0 if j>4 else 1.0)
	if not model.face:model.face=1.0
	model.ground=deck if progress>=1 else null
	model.vel.y=(progress-.5)*675
	lead.pose(model,"idle" if progress==1.0 else "jump",ticks,c.journal.costume,world,ticks)
	seat.transform=Transform3D(Basis(Vector3.UP,angle*model.face).scaled(Vector3.ONE*.873),project(avatar.x,avatar.y,743))

func _chapter(c:Interface)->void:
	var mid:=c.center
	var surge:=pow(1-smoothstep(0,.66,c.screen_time),2)
	var spin:=.38*sin(time*.45)
	var bob:=sin(time*1.55)*7
	var hero:=mid+Vector2(-178-157*surge,-9+bob)
	var rival:=mid+Vector2(313+203*surge,4-bob)
	var realm:=mid+Vector2(-382+16*sin(.7*time),-65-bob)
	if not sparse:_landmarks()
	place_island(world,realm,.964,spin,FOLIAGE,-981)
	var power:=.81+.05*cos(3.1*time)
	for i in 5:
		var at:=hero.lerp(rival,.246+i*.114)+Vector2(0,-120-72*sin((i+1)*PI/6)+8*sin(time*1.73+i))
		_piece("shard",at.x,at.y,-367,Vector3.ONE*power,LOOT,Vector3(-ANGLE,time*2.7+.61*i,-.37+i*.16))
	for j in 2:
		var at:=rival if j==1 else hero
		var sz:=1.52 if j==1 else 1.15
		var ring:=Transform3D(Basis(Vector3.RIGHT,.15).scaled(Vector3.ONE*sz),project(at.x,at.y+16,27))
		spawn(logo.meshes["bank%d"%world],LOOT).transform=ring
		var pad_scale:=Vector3(1.13,.91,1.13) if j==1 else Vector3.ONE
		spawn(logo.meshes.record if j==1 else logo.meshes.start,LOOT).transform=ring.scaled_local(pad_scale)
	model.face=1.0
	seat.visible=true
	var jump:=fmod(c.screen_time,5.6)
	var air:=4*jump/.73*(1-jump/.73) if jump<.73 else 0.0
	model.ground=null if air else deck
	model.vel.y=590*(jump-.365)
	lead.pose(model,"jump" if air else "greet",ticks,c.journal.costume,world,ticks)
	seat.transform=Transform3D(Basis(Vector3.UP,-.13).scaled(Vector3.ONE*2.05),project(hero.x,hero.y-5-69*air,519))
	_guardian(c,rival-Vector2(0,8),.977,-1)

func _showroom(c:Interface)->void:
	var t:=c.clock-c.fitting_start
	var s:=2.935*(1.0-.12*exp(-7*t)*cos(14*t))
	var at:=c.fitting_at+Vector2(0,83)
	var yaw:=c.fitting_angle+.212*sin(time*.95)
	var pose:String=["greet","run","win"][c.fitting_pose]
	if pose=="win":s*=.892
	elif pose=="run":s*=.94
	seat.visible=true
	model.face=1.0
	model.ground=deck
	model.vel=Vector2(353,0) if pose=="run" else Vector2.ZERO
	lead.pose(model,pose,ticks,c.fitting,0,ticks)
	seat.transform=Transform3D(Basis(Vector3.UP,yaw-.48).scaled(Vector3.ONE*s),project(at.x,at.y,507))
	var plinth:=Transform3D(Basis(Vector3.RIGHT,-.022).scaled(Vector3(2.703,.836,2.1)),project(at.x,at.y+13,200))
	spawn(logo.meshes.journey if c.journal.owns(c.fitting) else logo.meshes.blocked,METAL).transform=plinth
	if sparse:return
	for i in 4:
		var theta:=time*.9+i*PI*.5
		var point:=c.fitting_at+Vector2(147*cos(theta),-43+84*sin(theta)+24.5*cos(1.46*time+i))
		_piece("star",point.x,point.y,27,Vector3.ONE*.65,LOOT,Vector3(-ANGLE,.51*cos(theta),.4*sin(theta)))

func _book(c:Interface)->void:
	if not c.journal.open(world*10):return
	if not zoo or zoo[0].world!=world:
		zoo.clear()
		for i in 3:
			zoo.append(Critter.new({"x":0,"y":0,"type":["patrol","fly","turret"][i],"skin":i},world,i))
	for i in 3:
		var wave:=sin(time*2.7+i)
		var heading:=.53*cos(.765*time+i*.93)
		var feet:=c.center+Vector2((i-1.5)*277,81+wave*(9 if i==1 else 2))
		zoo[i].telegraph=i==2 and ticks%211<29
		critter(zoo[i],feet,heading+.072,1.56 if i else 1.64)
	if c.journal.open(world*10+9):
		_guardian(c,c.center+Vector2(415.5,93),.578,-1)

func _finale(c:Interface)->void:
	seat.visible=true
	model.face=1
	model.ground=deck
	model.vel=Vector2.ZERO
	lead.pose(model,"win",ticks,c.journal.costume,world,ticks)
	var at:=c.center-Vector2(0,39)
	seat.transform=Transform3D(Basis(Vector3.UP,.23*cos(time*1.94)).scaled(Vector3.ONE*1.837),project(at.x,at.y,411))
	for i in 10:
		var a:=i*TAU/10-PI/2+time*.026
		var p:=c.center+Vector2(cos(a)*494,sin(a)*244)
		var size0:=.47+.045*sin(i+time*1.8)
		place_island(i,p,size0,.38*cos(.81*time+i),LOOT)

func _plinth(c:Interface)->void:
	var win:=place=="victory"
	var t:=maxf(0.0,c.screen_time-(Interface.CELEBRATE if win else 0.0))
	var at:=c.center+Vector2(-296,99)
	var angle:=-.14+.2*sin(t*1.6)
	var enter:=smoothstep(0,.29,t)
	var size_actor:=(2.76 if win else 2.98)*(1.0+.12*sin(PI*enter))
	var base:=Transform3D(Basis(Vector3.RIGHT,.072).scaled(Vector3(2.98,1.22,2.52)),project(at.x,at.y+18,200))
	spawn(logo.meshes["bank%d"%world],LOOT).transform=base
	spawn(logo.meshes.journey if win else logo.meshes.start,METAL).transform=base
	seat.visible=c.journal.prefs.model
	model.ground=deck
	model.vel=Vector2.ZERO
	model.face=1.0
	lead.pose(model,"win" if win else "tired",int(60*t),c.journal.costume,world,int(60*t))
	seat.transform=Transform3D(Basis(Vector3.UP,angle).scaled(Vector3.ONE*size_actor),project(at.x,at.y,507))
	if not win or sparse:return
	for i in 5:
		var theta:=t*1.77+i*TAU/5.0
		var point:=at+Vector2(184*cos(theta),-57+87*sin(theta)+10*cos(2.01*t+i))
		_piece("shard" if i%2 else "coin",point.x,point.y,347+207*sin(theta),Vector3.ONE*.85,LOOT,Vector3(-ANGLE,t*3.1+i,.1*sin(theta)))

class_name Frontispiece
extends Diorama

## Native title, menu, map and costume previews share one scene and one
## camera. Released before gameplay so the two never compete for memory.
const PERSPECTIVE:=Vector3(-ANGLE,0,0)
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
	if c.screen=="title":return 0
	if c.screen=="menu":return int(c.journal.checkpoint.get("id",c.journal.unlocked()))/10
	return c.world

func update(c:Interface)->void:
	var art:=c.art
	var w:=target(c)
	var key:="zone%d"%w
	if not art.textures.has("works") or not art.textures.has("signature") or not art.textures.has(key):
		place=""
		return
	var before:=active
	active=0
	if world!=w:
		world=w
		panorama=Horizon.new(world,world*10)
		var col:=Skylight.rgb(Atlas.COLORS[world][6]).lerp(Vector3.ONE,.42)
		for p in paint:p.set_shader_parameter("fog_color",col)
	zone=art.textures[key]
	common=art.textures.works
	logo=art.textures.signature
	time=c.clock
	ticks=int(time*60)
	place=c.screen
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

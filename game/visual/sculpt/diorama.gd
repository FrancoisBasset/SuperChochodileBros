class_name Diorama
extends SubViewport

## A single orthographic camera for all 3D terrain. All transforms start at
## the gameplay plane. Increasing Z comes towards the viewer. Parts further
## away also scroll more slowly. No work occurs when the field is paused.
const Excursion:=preload("res://game/visual/sculpt/excursion.gd")
const ENAMEL:=preload("res://game/visual/sculpt/enamel.gdshader")
const ANGLE:=0.207
const DEPTH:=2350.0
const WIDTH:=240.0
const LEDGE:=176.0
const SOIL:=0
const HERBS:=1
const FOLIAGE:=2
const MIDDLE:=3
const DISTANCE:=4
const METAL:=5
const LOOT:=6
const BEAST:=7
const HURT:=8
const FROZEN:=9
const DIAL:=10
const COURT:=11
const PROSCENIUM:=12
const ARCHITECTURE:=13
const EXTRAS:={"pulley":"scale_pan","move":"deck0","pulse":"deck1","belt":"deck2","spring":"deck3","bridge":"deck4","raft":"plank","wheel":"deck5","lift":"deck0","cart":"deck5","recoil":"deck3","floe":"floe","basalt":"basalt","sand":"silt","crumble":"fracture","ice":"sliding_ice","cloud":"stratus"}
const BLOCKS:={"stone":"block3","crate":"block0","glass":"block1","crust":"block1","melt":"block2"}
var exposure:=-1
var lens:=Camera3D.new()
var paint:Array[ShaderMaterial]=[]
var common:Sculpture
var zone:Sculpture
var view:=Vector2.ZERO
var o:=Vector2.ZERO
var pieces:Array[MeshInstance3D]=[]
var active:=0
var ticks:=0
var world:=-1
var current:Terrain
var arena:=false
var interior:=false
var ground:Array[Rect2]=[]
var adornments:Array=[]
var sparse:=false
var quality:=-1
var time:=0.0
var fog:=Color("8effff")
var seed_id:=0
var turns:={}
var previous_tick:=-1
var sunshine:=BounceLight.new()
var animator:=Sovereign.new()
var vistas:=Landmarks.new()
var sovereign:Sculpture

func _init()->void:
	name="Diorama"
	own_world_3d=true
	transparent_bg=true
	render_target_update_mode=UPDATE_DISABLED
	lens.projection=Camera3D.PROJECTION_ORTHOGONAL
	lens.position=Vector3(0,sin(ANGLE)*DEPTH,cos(ANGLE)*DEPTH)
	lens.rotation.x=-ANGLE
	lens.near=200
	lens.far=5480
	add_child(lens)
	for i in 14:
		var mat:=ShaderMaterial.new()
		mat.shader=ENAMEL
		mat.set_shader_parameter("breeze",{HERBS:.12,FOLIAGE:.018}.get(i,0.))
		mat.set_shader_parameter("edge",0.17 if i!=METAL else 0.32)
		mat.set_shader_parameter("haze",{FOLIAGE:.10,MIDDLE:.465,DISTANCE:.59,ARCHITECTURE:.32}.get(i,0.))
		if i in [SOIL,METAL]:
			mat.set_shader_parameter("oblique",0.000255)
			mat.set_shader_parameter("ground_shadow",1.0)
		if i in [BEAST,HURT,FROZEN]:
			mat.set_shader_parameter("edge",0.51)
			if i==HURT:mat.set_shader_parameter("flash",0.68)
			if i==FROZEN:mat.set_shader_parameter("echo",.87)
		paint.append(mat)

func configure_buffer(extent:Vector2,detail:int)->void:
	if view==extent and quality==detail:return
	view=extent
	quality=detail
	sparse=quality==2
	size=Cadence.buffer(extent,quality)
	lens.size=extent.y
	msaa_3d=Viewport.MSAA_DISABLED if quality>0 else Viewport.MSAA_2X

func _palette(g:Tour,art:ArtBank,light:Skylight)->void:
	world=g.world
	exposure=light.revision
	interior=g.in_room()
	seed_id=g.id
	common=art.textures.works
	zone=art.textures["zone%d"%world]
	fog=Atlas.palette(world)[6]
	var fog_light:=Vector3(fog.r,fog.g,fog.b).lerp(light.mist,lerpf(.41,.86,smoothstep(.15,.55,light.dark)))
	for i in paint.size():
		var m:=paint[i]
		var strength:=0.94 if i in [FOLIAGE,MIDDLE,DISTANCE] else (0.32 if i>=LOOT else 0.69)
		var ambience:Vector3=Ember.WASH[world]*Vector3.ONE.lerp(light.wash,strength)
		if i in [FOLIAGE,MIDDLE,DISTANCE]:ambience*=1-light.dark*0.13
		var tint:=fog_light
		if i==ARCHITECTURE:
			tint=tint.lerp(Vector3(.245,.206,.46),.41)
			ambience*=Vector3(.88,.85,.89)
		if i==PROSCENIUM:
			ambience*=Vector3(.58,.68,.78)*Vector3.ONE.lerp(light.wash,.53)
			m.set_shader_parameter("breeze",.046 if world in [0,1,4,6] else .0)
		if interior and i in [FOLIAGE,MIDDLE,DISTANCE]:
			tint=Skylight.rgb(Cloister.TINT[world])*0.78
			ambience*=Vector3(0.7,0.65,0.82)
		m.set_shader_parameter("fog_color",tint)
		m.set_shader_parameter("sun",light.sun)
		m.set_shader_parameter("fill",ambience)
		m.set_shader_parameter("gleam",light.rim if world!=8 else Vector3(1.0,0.53,0.28))

func _index(g:Tour)->void:
	current=g.stage
	vistas.prepare(g)
	turns.clear()
	previous_tick=-1
	adornments.clear()
	ground.clear()
	var sorted:Array[Rect2]=[]
	for s in current.all:
		if s.kind=="land" and s.link!="mine":sorted.append(s.rect)
	sorted.sort_custom(func(a:Rect2,b:Rect2)->bool:return a.position.x<b.position.x)
	var rng:=RandomNumberGenerator.new()
	rng.seed=(g.id+12)*754+234
	# Walkable spans share a mesh until the exact end of a support.
	for r in sorted:
		if ground and is_equal_approx(ground[-1].end.x,r.position.x) and ground[-1].position.y==r.position.y:
			ground[-1].size.x+=r.size.x
		else:
			if is_equal_approx(r.position.x,current.start.x-142):
				r.position.x-=490
				r.size.x+=490
			ground.append(r)
	for index in ground.size():
		var r:=ground[index]
		# Preserve a hollow under an overhang by ending the bank before it.
		var max_drop:=INF
		for below in current.all:
			var b:=below.rect
			if b.position.x>=r.end.x or b.end.x<=r.position.x or b.position.y<=r.position.y+52:continue
			max_drop=minf(max_drop,b.position.y-r.position.y-130)
		ground[index].size.y=max_drop
		var y:=r.position.y
		var x:=r.position.x+rng.randf_range(24,78)
		while x<r.end.x-18:
			var id:=rng.randi_range(0,2)
			adornments.append([x,y,"grass%d"%id,rng.randf_range(0.61,1.08),-73.0,HERBS])
			x+=rng.randf_range(66,138)
		x=r.position.x+rng.randf_range(57,134)
		while x<r.end.x-34:
			var bush:=rng.randf()>0.4
			var key:=("bush" if bush else "grove")+str(rng.randi_range(0,1))
			var scale:=rng.randf_range(0.67,1.21) if bush else rng.randf_range(0.64,1.25)
			if g.id%10==9 and x>current.goal.x-1750:break
			if not bush and (absf(current.start.x-x)<893 or absf(current.goal.x-x)<354):
				key="bush1"
			if world in [0,5] and rng.randf()>0.71 and x<r.end.x-120 and x>491:
				key="fences"
			if x<-191 or x>501 or world!=0:
				var internal:=false
				for section:Dictionary in g.data.get("scenery",[]):
					if section.style=="vault" and x>=section.x-50 and x<=section.x+section.w+60:
						internal=true
						break
				if internal and key.begins_with("grove"):
					# Low plantings fit below the lintel. Large groves belong outside.
					if world in [0,1,4,5]:adornments.append([x,y+5,"bush0",.77*scale,-214.0,FOLIAGE])
				elif not bush or world in [0,1,5,6]:adornments.append([x,y+5,key,scale,-214.0,FOLIAGE])
			x+=rng.randf_range(211,447)
	if world==0:
		adornments.append([-182.0,current.start.y+2,"grove0",1.31,-193.0,FOLIAGE])
		adornments.append([-84.0,current.start.y+1,"fences",1.07,-157.0,FOLIAGE])

func present(g:Tour,art:ArtBank,offset:Vector2,extent:Vector2,detail:int,clock:float,source:Vector2,power:float,light:Skylight,hero:Ember=null)->void:
	if world!=g.world or seed_id!=g.id or not common or exposure!=light.revision or interior!=g.in_room():_palette(g,art,light)
	if current!=g.stage:_index(g)
	time=clock
	ticks=g.t
	arena=not g.in_room() and Arena.visible(g.boss,offset,extent)
	configure_buffer(extent,detail)
	o=offset
	paint[SOIL].set_shader_parameter("visible_width",view.x)
	paint[METAL].set_shader_parameter("visible_width",view.x)
	sunshine.exposure(g,self,light,source,power,hero)
	var before:=active
	active=0
	if g.in_room():Cloister.gallery(self,g.sanctuary)
	else:
		_parallax(light)
		_ground()
		if not sparse and not arena:_foreground(g.hero.pos-o)
	_platforms()
	_spoils(g)
	_devices(g)
	_critters(g)
	for hunt:Pursuit in g.hunts:
		if hunt.t and hunt.off<51:_boar(hunt)
	sovereign=art.textures.get("lord%d"%g.world) if g.boss else null
	if sovereign and arena:
		Arena.build(self,g.boss)
		if g.boss.aligning():Arena.daises(self,g.boss.sky)
	if sovereign and Rect2(o,view).grow(356).has_point(g.boss.pos):
		animator.draw(self,sovereign,g.boss,g.boss.pos-o)
	if g.boss and g.boss.locked():_ward(g.boss.ward)
	if g.hero.gliding and g.state==Tour.State.PLAY:
		var p:=g.hero.pos-o
		_piece("glider",p.x,p.y-75,279,Vector3.ONE,LOOT,Vector3(-0.15,time*0.93,g.hero.face*0.104+sin(time*4.3)*0.041))
	elif g.hero.feather and not g.hero.dash:
		var p:=g.hero.pos-o
		_piece("feather",p.x-g.hero.face*32,p.y-64+3*sin(time*5.4),230,Vector3.ONE*0.55,LOOT,Vector3(-ANGLE,0.44,0.52*g.hero.face))
	for index in g.chases:
		var f:Dictionary=g.data.fields[index]
		var p:=Fields.stone(f,ticks-g.chases[index])
		if p.x<f.x+f.w+f.h and p.x>o.x-f.h and p.x<o.x+view.x+f.h:
			var angle:float=(p.x-f.x)/(f.h*0.5)
			_piece("roller",p.x-o.x,p.y-o.y,240,Vector3.ONE*f.h/174.0,LOOT,Vector3(-ANGLE,0,-angle))
	for k in range(active,before):
		pieces[k].visible=false
		pieces[k].mesh=null
	render_target_update_mode=UPDATE_ONCE

func _boar(q:Pursuit)->void:
	var p:=q.bite()-o
	if p.x< -185 or p.x>view.x+410:return
	var tremor:=cos(q.t*.91)*.064 if q.pause else .0
	var head:=q.slope+.066*sin(q.t*.061)+tremor
	var f:=smoothstep(0,51,q.off)
	head-=f*2.7
	p+=Vector2(-56*f,819*f-95*sin(PI*f))
	var rise:=smoothstep(0,q.delay*.81,q.t)
	var yaw:=-.27-.097*cos(q.t*.036)
	var base:=Transform3D(Basis(Vector3.BACK,head)*Basis(Vector3.UP,yaw),project(p.x,p.y,247))
	base.basis=base.basis.scaled_local(Vector3.ONE*(.67+.26*rise))
	var part:=spawn(common.meshes.muncher,FROZEN if q.pause else BEAST)
	part.transform=base
	var jaw:=.16+.14*sin(time*8.15)
	if q.next<q.decks.size():
		var until_bite:=q.decks[q.next].rect.get_center().x-q.nose.x
		jaw+=.63*(1.0-smoothstep(52,147,until_bite))
	elif not q.off:jaw+=.252
	if q.chomp:jaw=.48*(1-smoothstep(0,16,q.chomp))
	if q.pause:jaw=.46+tremor
	var lower:=spawn(common.meshes.muzzle,FROZEN if q.pause else BEAST)
	lower.transform=base*Transform3D(Basis(Vector3.BACK,-jaw),Vector3(-84,-4,0))
	for side:int in [-1,1]:
		var fin:=spawn(common.meshes.paddle,BEAST)
		var flap:=sin(q.t*.227)*.36-.18
		fin.transform=base*Transform3D(Basis(Vector3.BACK,flap).scaled_local(Vector3(1,1,side)),Vector3(-119,7,side*103))

func _ward(w:Ritual)->void:
	var p:=w.at-o
	var u:=float(w.beat)
	var speed:=smoothstep(0,12,u)
	var scale:=Vector3.ONE*(0.78+0.22*speed+0.08*sin(PI*speed))
	if w.kind=="return":return
	if w.kind=="wind":
		_piece("ring",p.x,p.y,205,Vector3.ONE*1.17,LOOT,Vector3(-ANGLE,0,time*1.3))
		return
	var angle:=Vector3.ZERO
	match w.kind:
		"gear":angle=Vector3(-ANGLE,0,u*0.046)
		"cap":scale.y*=1+0.061*sin(0.18*u)
		"pearl","bud":angle=Vector3(-0.15,0.12*sin(2*time),0.17*cos(3*time))
		"cage":angle=Vector3(-0.07,0.18*sin(time*2),0)
		"lens":
			angle.y=0.16*cos(u*0.08)
			_piece("shard",p.x,p.y-205,188,Vector3.ONE*1.7,LOOT,Vector3(-ANGLE,time*2,0))
	_piece("ward_"+w.kind,p.x,p.y,213,scale,LOOT,angle)

func _piece(key:String,x:float,y:float,z:float,s:Vector3,mat:int,rot:=Vector3.ZERO)->void:
	var mesh:Mesh=zone.meshes.get(key) if zone.meshes.has(key) else common.meshes[key]
	var part:=spawn(mesh,mat)
	part.transform=Transform3D(Basis.from_euler(rot).scaled_local(s),project(x,y,z))

func project(x:float,y:float,z:float)->Vector3:
	return Vector3(x-view.x/2,(view.y/2-y+z*sin(ANGLE))/cos(ANGLE),z)

func spawn(mesh:Mesh,mat:int)->MeshInstance3D:
	var part:MeshInstance3D
	if active==pieces.size():
		part=MeshInstance3D.new()
		part.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(part)
		pieces.append(part)
	else:
		part=pieces[active]
	active+=1
	if part.mesh!=mesh:part.mesh=mesh
	if part.material_override!=paint[mat]:part.material_override=paint[mat]
	if not part.visible:part.visible=true
	return part

func _critters(g:Tour)->void:
	var region:=Rect2(o,view).grow(122)
	var snap:=previous_tick<0 or absi(ticks-previous_tick)>12
	var elapsed:=clampi(ticks-previous_tick,0,9)
	previous_tick=ticks
	for i in g.enemies.size():
		var foe:=g.enemies[i]
		if foe.dead or not region.has_point(foe.pos):continue
		var turn:=foe.face
		if not snap and turns.has(i):
			turn=move_toward(turns[i],turn,0.26*elapsed)
		turns[i]=turn
		critter(foe,foe.pos-o,turn)

## A shared local transform keeps each pivot attached during turns, recoil
## and landing squash. Wing beats, strides and rotors use the simulation clock.
func critter(foe:Critter,point:Vector2,turn:float,magnify:=1.0)->void:
	if foe.chill:
		_piece("ice_cap",point.x,point.y-(64 if foe.kind=="chomper" else 45)*magnify,382,Vector3.ONE*magnify*(1.0 if foe.kind=="chomper" else .76),LOOT)
	if foe.kind=="chomper":
		var spin:=sin(foe.timer*.29)
		var flap:=spin*.32
		var open:=.36+spin*.21 if foe.telegraph else .09+spin*.05
		if foe.chill:
			open=.03
			flap=.39
		var squash:=sin(foe.hit*PI/21)*.33
		var deform:=Vector3(1+squash*.53,1-squash,1)*magnify
		var pivot:=point.y-32*deform.y
		var yaw:=turn*.49
		for s:int in [-1,1]:
			_piece("leaf_rotor",point.x+s*27*deform.x,pivot,332,Vector3(s*magnify,magnify,magnify),FROZEN if foe.chill else BEAST,Vector3(-ANGLE,0,s*flap))
		var mat:=FROZEN if foe.chill else BEAST
		_piece("croque",point.x,pivot,365,deform,mat,Vector3(-ANGLE-open*.64,yaw,0))
		_piece("pit",point.x,pivot,365,deform,mat,Vector3(-ANGLE+open*.82,yaw,0))
		return
	if foe.kind=="lancer":
		_lancer(foe,point,turn,magnify)
		return
	if foe.kind=="roller":
		var roll:=foe.spin if foe.rolling else -turn*0.125*sin(foe.timer*0.085)
		var pulse:=sin((ticks+foe.phase)*0.14)*0.054 if not foe.rolling else 0.0
		var amount:=Vector3(1-pulse,1+pulse,1)*magnify
		if foe.returning:amount*=smoothstep(4,19,absf(float(foe.returning)-19))
		if amount.x<=0.01:return
		_piece("roulon",point.x,point.y-29*amount.y,365,amount,BEAST,Vector3(-ANGLE,turn*0.31,-roll))
		return
	if foe.kind=="beat":
		var lip:=-42.0+foe.squash*34
		var speed:=sin((ticks+foe.phase)*0.32)*0.62
		var deform:=Vector3(1+foe.squash*0.63,1-foe.squash,1)*magnify
		_piece("beat",point.x,point.y+lip*magnify,368,deform,BEAST,Vector3(0,turn*0.22,0))
		for s in [-1,1]:
			_piece("fin",point.x+s*36*deform.x,point.y-23*deform.y,365,Vector3(s*magnify,magnify,magnify),BEAST,Vector3(0,0,s*speed))
		return
	var skin:=foe.skin
	var aerial:=skin==1
	var armored:=skin==2
	var phase:float=(ticks+foe.phase)*(0.225 if aerial else 0.172)
	var step:=sin(phase)
	var flap:=sin(phase*(1.84 if world in [0,2,3] else 1.17))
	var speed:=1.03 if not armored else 0.94
	if world in [1,2,5,9] and skin==0:speed*=0.91
	var squash:=foe.squash*0.19
	if foe.telegraph:squash+=0.1+0.06*step
	if foe.hit:squash-=0.13
	var height:float=(29 if skin==0 or (armored and world<4) else 32)*(1-squash)
	if not aerial and (not armored or world<4):height+=2.96*absf(step)
	var yaw:=0.66*turn
	var roll:=0.053*step
	if foe.telegraph:roll=0.13*turn
	elif foe.hit:roll=turn*-0.34
	if armored and world>=4:
		height+=sin(phase*0.39)*2
		roll+=cos(phase*0.321)*0.20
	if aerial and foe.kind=="dive":roll-=0.31*turn*foe.squash
	var factor:=magnify*speed
	var deform:=Vector3(1+squash,1-squash,1.0)*factor
	var palette:=FROZEN if foe.chill else (HURT if foe.hit>0 else BEAST)
	var root_basis:=Basis(Vector3.RIGHT,-ANGLE+0.061)*Basis(Vector3.BACK,roll)*Basis(Vector3.UP,yaw)
	_piece("beast%d"%skin,point.x,point.y-height*factor,365.0,Vector3.ONE,palette)
	var model:=pieces[active-1]
	var body:=Transform3D(root_basis.scaled_local(deform),model.position)
	model.transform=body
	if world!=7 or skin!=1:
		var blink:=maxi(0,5-absi((ticks+foe.phase*2)%183-5))/5.0
		var focus:=0.64 if foe.telegraph else 1.0
		if foe.hit:focus=0.22
		var open:=maxf(0.13,focus*(1-blink))
		var eye_basis:=Basis.IDENTITY.scaled(Vector3(1,open,1))
		_piece("face%d"%skin,point.x,point.y,365,Vector3.ONE,palette)
		pieces[active-1].transform=body*Transform3D(eye_basis,Vector3(0,3.8*(1-open),0.05))
	if foe.armored():
		var recoil:=smoothstep(25,36,foe.ricochet)
		var shield_rot:=Basis(Vector3.RIGHT,-ANGLE)*Basis(Vector3.BACK,phase*0.153+0.32*recoil)
		_piece("aegis",point.x,point.y-33*magnify,422,Vector3.ONE*magnify*(1.0+0.19*recoil),HURT if recoil>0 else BEAST,shield_rot.get_euler())
	for s in [-1,1]:
		var pin:=Vector3(12*s,-18,0)
		var rot:=Vector3(s*step*0.49,0,0)
		if skin==0 and world==4:
			pin=Vector3(s*13,-14,-2)
			rot=Vector3(0.23*step*s,0,0)
		if armored and world>=4:
			pin=Vector3(s*20,-8,5)
			rot=Vector3(0.33*flap,0,0)
		if aerial:
			pin=Vector3(14*s,4,-7)
			rot=Vector3(0.13*step,0.2*s,s*flap*0.73)
			if world in [0,2,3]:rot.z+=s*0.61
			if world==4:
				pin.y=-2
				rot.z*=0.53
			elif world==7:
				pin=Vector3(0,29,0)
				rot=Vector3(0,ticks*0.494,0)
			elif world==9:
				pin=Vector3(0,-8,0)
				rot=Vector3(0.21*sin(phase),0.17*cos(phase),0.24*s*flap)
		_piece("limb%d_%d"%[skin,s],point.x,point.y,365,Vector3.ONE,palette)
		pieces[active-1].transform=body*Transform3D(Basis.from_euler(rot),pin)

func _ground()->void:
	for rect in ground:
		if rect.end.x<o.x-20 or rect.position.x>o.x+view.x+20:continue
		var n:=maxi(1,roundi(rect.size.x/WIDTH))
		var width:=rect.size.x/n
		var y:=rect.position.y-o.y
		for i in n:
			var x:=rect.position.x+i*width-o.x
			if x+width<0 or x>view.x:continue
			var variant:=posmod(i+int(rect.position.x),3)
			if y>-496:_piece("ground%d"%variant,x,y,0,Vector3(width/WIDTH,1,1),SOIL)
			if world==7 and variant<2 and width>136 and not sparse and y>-231 and y<view.y+66:
				for j in 2:
					var ax:=x+(81+78*variant)*width/WIDTH
					var factor:=minf(width/WIDTH,1.0)*.47
					_piece("cog",ax,y+91+92*j,74,Vector3.ONE*factor,SOIL,Vector3(-ANGLE,0,time*(.76 if j else -.76)))
			var depth:=405.0
			if y< -791:depth+=maxf(0,floor((-y-depth)/396.0)*396)
			while y+depth<view.y+66 and depth<rect.size.y:
				var tall:=minf(1.0,(rect.size.y-depth)/412)
				if tall>0.1:_piece("cliff",x,y+depth,-2,Vector3(width/WIDTH,tall,1),SOIL)
				depth+=396.0
	for deco in adornments:
		var x:float=deco[0]-o.x
		if x<-247 or x>view.x+247:continue
		if sparse and deco[5]==HERBS and int(deco[0])%2:continue
		_piece(deco[2],x,deco[1]-o.y-10,deco[4],Vector3.ONE*deco[3],deco[5])

func _rigging()->void:
	for pair in current.balances:
		var a:=pair.left.rect.get_center().x-o.x
		var b:=pair.right.rect.get_center().x-o.x
		var high:=pair.top-o.y
		if b< -51 or a>view.x+51 or high>view.y+48:continue
		for pan in [pair.left,pair.right]:
			var sign_x:=1 if pan==pair.left else -1
			var x:float=pan.rect.get_center().x-o.x
			var cord:float=pan.rect.position.y-o.y-69-high
			_piece("cord",x,high+cord*0.5,-36,Vector3(1,cord/97.8,1),LOOT)
			_piece("sheave",x+26*sign_x,high,14,Vector3.ONE,LOOT,Vector3(-ANGLE,0,pair.distance/25.33))
		_piece("cord",(a+b)*0.5,high-27,-52,Vector3(1,(b-a-45)/100.0,1),LOOT,Vector3(0,0,PI*0.5))

func _platforms()->void:
	_rigging()
	var centers:={}
	for s in current.all:
		if s.broken or s.kind=="constellation" or (s.kind=="land" and s.link!="mine") or (not s.enabled and s.kind not in ["gate","sunbud"]):continue
		var x:=s.rect.position.x-o.x
		var y:=s.rect.position.y-o.y
		var width:=s.rect.size.x
		if s.kind in ["ceiling","gate"]:
			if x+width>-66 and x<view.x+66 and y+s.rect.size.y>-33 and y<view.y+66:_structure(s,x+width/2,y)
			continue
		if s.kind=="slope":
			if x+width<0 or x>view.x:continue
			var n:=maxi(1,roundi(width/WIDTH))
			var span:=width/n
			for i in n:
				var high:=y+s.rise*i/n
				var depth:=405
				while high+depth<view.y+maxf(169,absf(s.rise/n)):
					_piece("cliff",x+span*i,high+depth,-2,Vector3(span/WIDTH,1,1),SOIL)
					pieces[active-1].transform.basis.x.y=-s.rise/n/WIDTH/cos(ANGLE)
					depth+=396
				_piece("ground%d"%((i+s.id)%3),x+span*i,high,0,Vector3(span/WIDTH,1,1),SOIL)
				var slope:=pieces[active-1]
				var tr:=slope.transform
				tr.basis.x.y=-s.rise/n/WIDTH/cos(ANGLE)
				slope.transform=tr
			continue
		if s.kind=="wheel":
			var pivot:=s.original.position+Vector2(width/2,28)-o
			var segment:=s.rect.position-s.original.position
			if pivot.x<-350 or pivot.x>view.x+350:continue
			if not centers.has(pivot):
				centers[pivot]=true
				_piece("axle",pivot.x,pivot.y,13,Vector3.ONE,LOOT,Vector3(-ANGLE,0,-segment.angle()))
			_piece("spoke",pivot.x,pivot.y,-23,Vector3(segment.length()/120,1,1),LOOT,Vector3(-ANGLE,0,-segment.angle()))
		if x+width<-40 or x>view.x+40 or y+s.rect.size.y<-135 or y>view.y+(537 if s.link=="mine" else 40):continue
		if s.kind=="rusk":
			var active_bell:=s.phase and not s.used
			var shake:float=11*sin(PI*clampf((ticks-s.bump)/13.0,0,1)) if s.used else 0.0
			_piece("biscuit%d"%int(active_bell),x+width*.5,y+shake,87,Vector3(width/LEDGE,1.0,1.0),METAL)
			continue
		if s.kind=="ledge" and s.link=="marina":
			_piece("quay",x+width*.5,y+5,84,Vector3(width/181.0,1,1),METAL)
			_piece("oyster",x+width*.5,y+28+2*sin(4*time+s.id),165,Vector3.ONE,LOOT,Vector3(-ANGLE,.23*sin(2.9*time+s.id),.07*cos(time*3.4+s.id)))
			continue
		if s.kind=="shale":
			var cols:=maxi(1,roundi(width/66))
			var rows:=maxi(1,roundi(s.rect.size.y/66))
			var unit:=Vector2(width/cols,s.rect.size.y/rows)
			for i in cols:
				for j in rows:
					var spin:float=0 if width>=s.rect.size.y else PI*.5
					_piece("shale",x+unit.x*(i+.5),y+unit.y*(j+.5),109,Vector3(unit.x/64,unit.y/64,1.3) if not spin else Vector3(unit.y/64,unit.x/64,1.3),METAL,Vector3(-ANGLE,0,spin))
			continue
		if s.kind=="land" and s.link=="mine":
			var n:=maxi(1,roundi(width/240))
			var space:=width/n
			var h:=clampf(s.phase,148,540)
			for j in n:
				var u:=x+(j+.5)*space
				if u< -200 or u>view.x+200:continue
				_piece("doline",u,y-h*.5,-468,Vector3(space/237,h/238,1),FOLIAGE,Vector3(-ANGLE,0,0))
				if j%2==0:
					_piece("seam",u,y-h*.5,-345,Vector3(1,h/243,1),LOOT,Vector3(-ANGLE,0,0))
				var corner:=u-space*.5
				_piece("ground%d"%posmod(j,3),corner,y,0,Vector3(space/WIDTH,1,1),SOIL)
				var drop:=404.0
				while y+drop<view.y+66:
					_piece("cliff",corner,y+drop,-1,Vector3(space/WIDTH,1,1),SOIL)
					drop+=396
			continue
		if s.kind=="sunbud":
			var cx:=x+width*.5
			var cy:=y+19+(0.0 if s.enabled else 5.3*sin(time*3.4+s.id))
			var tilt:=(1.34+.078*cos(time*2.7+s.id))*(1-s.unfurl)+.14*s.warning*sin(37*time)
			var n:=width/196
			_piece("pistil%d"%int(s.enabled),cx,cy,147,Vector3.ONE,LOOT,Vector3(-ANGLE,0.12*sin(time*3.6),0.048*sin(time*6)))
			for side:int in [-1,1]:
				_piece("bract%d"%s.phase,cx+side*9,cy,128,Vector3(n,1,1),LOOT,Vector3(0,0.0 if side>0 else PI,tilt))
			continue
		if s.kind in ["amber","wall","cache"]:
			var height:=s.rect.size.y
			var unit:=128.0 if s.kind=="wall" else 64.0
			var count:=maxi(1,roundi(height/unit))
			var key:=s.kind if s.kind!="cache" else ("block3" if s.used else "block4")
			var tap:=-18*sin(PI*clampf((ticks-s.bump)/14.0,0,1)) if s.used else 0.0
			for i in count:
				var sy:=height/count
				_piece(key,x+width/2,y+sy*i+tap,85,Vector3(width/(72 if s.kind=="wall" else 64),sy/unit,0.82),METAL)
			continue
		if s.kind=="prism":
			_piece("deck%d"%(0 if s.phase%2==0 else 1),x+width/2,y,87,Vector3(width/LEDGE,1.0,0.86),METAL)
			continue
		if s.kind in EXTRAS:
			var scale:=1.0 if s.kind=="pulley" else 1.0-0.21*s.warning
			var dx:=sin(time*37)*s.warning*3 if s.kind in ["sand","crumble","cloud"] else 0.0
			_piece(EXTRAS[s.kind],x+width/2+dx,y,87,Vector3(width/LEDGE,scale,0.86),METAL)
			continue
		if s.kind in BLOCKS:
			_piece(BLOCKS[s.kind],x+width/2,y,62,Vector3(width/64,s.rect.size.y/64,1),METAL)
			continue
		var n:=maxi(1,ceili(width/372))
		var step:=width/n
		for i in n:
			var shake:=sin(time*37)*s.warning*3
			_piece("ledge%d"%(s.id%2),x+i*step+shake,y,94,Vector3(step/LEDGE,0.85,0.71),SOIL)

func _structure(s:Platform,x:float,y:float)->void:
	var width:=s.rect.size.x
	var height:=s.rect.size.y
	if s.kind=="ceiling":
		var rows:=maxi(1,roundi(height/108))
		var tall:=(height-14)/rows
		for i in rows:
			var mid:=y+(i+0.5)*tall
			if mid+tall/2>=-9 and mid-tall/2<=view.y+20:
				_piece("vault",x,mid,78,Vector3(width/185,tall/106,1),METAL)
		# The slanted front face stops just above the physical underside.
		_piece("lintel",x,y+height-8,102,Vector3(width/185,1,1),METAL)
		return
	var floor_y:=y+height
	var age:=ticks-s.unlocked
	var amount:=1.0 if s.enabled else 1.0-smoothstep(0,14,age)
	_piece("bar",x,floor_y,86,Vector3.ONE,METAL)
	if amount<=0.0:return
	var n:=ceili(height/115.0)
	var unit:=height/n
	for j in n:
		var middle:=floor_y-(j+0.5)*unit*amount
		if middle<-71 or middle>view.y+71:continue
		_piece("portcullis",x,middle,92,Vector3(width/46,amount*unit/110,1),METAL)
	_piece("latch",x,floor_y-108*amount,146,Vector3.ONE*amount,LOOT,Vector3(-ANGLE,0,(1-amount)*1.31))

func _devices(g:Tour)->void:
	for index in g.data.fields.size():
		var f:Dictionary=g.data.fields[index]
		if f.type in ["airway","archway"]:
			Aviary.draw(self,g,f,index)
			continue
		if f.type=="lotus":
			var bloom:=Fields.bounds(f,ticks)
			if not Rect2(o,view).grow(90).intersects(bloom):continue
			var p:=bloom.get_center()-o
			var hold:bool=g.hero.bud==index
			var phase:float=time*2.7+index*14
			var size_p:=Vector3.ONE*bloom.size.x/156.0
			var factor:=1.0+sin(phase)*0.051
			if hold:factor+=sin(time*8)*0.062-0.084
			_piece("calyx",p.x,p.y,51,size_p,LOOT,Vector3(-ANGLE,0,time*0.41))
			_piece("petals%d"%(index%3),p.x,p.y,85,size_p*factor,LOOT,Vector3(-ANGLE,0,-time*0.31))
			var aim:=Fields.petals(f,ticks)
			_piece("pointer",p.x,p.y,156,size_p,LOOT,Vector3(-ANGLE,0,-aim.angle()))
			continue
		if f.type in ["saw","chain","spikes","thorn"]:
			if g.switches.has(f.get("link","")):continue
			var bounds:=Fields.bounds(f,ticks)
			if not Rect2(o,view).grow(48).intersects(bounds):continue
			bounds.position-=o
			_blades(f,bounds)
			continue
		if f.type=="planet":
			var world_box:=Route.box(f)
			if not Rect2(o,view).grow(70).intersects(world_box):continue
			var w:=world_box.get_center()-o
			_piece("planet%d"%int(posmod(index+seed_id,3)),w.x,w.y,54,Vector3.ONE*world_box.size.x/256.0,LOOT,Vector3(-ANGLE,0.035*sin(time),time*0.046))
			continue
		if f.type=="rail" and f.x<o.x+view.x+120 and f.x+f.w>o.x-120:
			var n:=ceili(f.w/240.0)
			var dx:float=f.w/n
			for i in n:
				var x:float=f.x+(i+0.5)*dx-o.x
				if x<-130 or x>view.x+130:continue
				for y in [f.y,f.y+f.h]:
					_piece("rail",x,y-o.y,122,Vector3(dx/240.0,1.0,1.0),METAL)
			continue
		if f.type=="press" and not g.switches.has(f.get("link","")):
			var box:=Fields.bounds(f,ticks)
			if not Rect2(o,view).grow(90).intersects(box):continue
			var x:=box.get_center().x-o.x
			_piece("piston",x,box.end.y-o.y,102,Vector3(box.size.x/134.0,minf(1.0,box.size.y/78.0),1),METAL)
			_piece("rod",x,box.position.y-o.y,82,Vector3(box.size.x/134.0,maxf(0.13,(box.size.y-59)/100),1.0),METAL)
			continue
		if f.type!="icicle" or g.drops.get(index,0)==-1:continue
		if f.x<o.x-120 or f.x>o.x+view.x+120:continue
		var b:=Fields.frost_tip(f,g.t-int(g.drops.get(index,g.t+1)))
		_piece("icicle",b.get_center().x-o.x,b.position.y-o.y,134,Vector3(b.size.x/48,b.size.y/100,1),LOOT)

func _blades(f:Dictionary,b:Rect2)->void:
	var p:=b.get_center()
	match f.type:
		"saw":
			_piece("blade",p.x,p.y,187,Vector3.ONE*b.size.x/100,LOOT,Vector3(-ANGLE,0,-time*4.3))
		"chain":
			var arm:=Fields.arm(f,ticks)
			var rot:=Vector3(-ANGLE,0,-arm.angle())
			_piece("chain",p.x,p.y,219,Vector3(arm.length()/120,f.w/26,1),LOOT,rot)
			_piece("axle_ball",p.x,p.y,231,Vector3.ONE,LOOT,rot)
		_:
			if b.size.y>b.size.x and f.type=="thorn":
				var n:=ceili(b.size.y/112)
				var h:=b.size.y/n
				for j in n:
					_piece("thicket",p.x,b.position.y+(j+0.5)*h,142,Vector3(b.size.x/83,h/112,1),LOOT,Vector3(-ANGLE,0.12*sin(time*2.7+j),0))
				return
			var unit:=maxi(1,roundi(b.size.x/93))
			var width:=b.size.x/unit
			for i in unit:
				var x:=b.position.x+(i+0.5)*width
				if x+width/2<0 or x-width/2>view.x:continue
				_piece("thorn" if f.type=="thorn" else "needles",x,b.position.y,137,Vector3(width/94,b.size.y/34,1),LOOT)

func _spoils(g:Tour)->void:
	var region:=Rect2(o,view).grow(65)
	var last:=current.goal-o
	var first:=current.start-o-Vector2(102,0)
	if first.x> -70 and first.x<view.x+62:
		_piece("board",first.x,first.y,121,Vector3.ONE,LOOT,Vector3(-ANGLE,0.12,0))
	if last.x>-120 and last.x<view.x+120:
		_piece("arch2",last.x,last.y,127,Vector3.ONE*1.56,LOOT,Vector3(-ANGLE,0,0))
		_piece("star",last.x,last.y-91+sin(time*2.7)*6,193,Vector3.ONE,LOOT,Vector3(-ANGLE,sin(time*3.1)*.52,time*.23))
	for i in g.data.items.size():
		var item:Dictionary=g.data.items[i]
		var key:String=item.type
		if key=="wisp" and g.in_room():
			Cloister.wisp(self,item,g.sanctuary)
			continue
		if key=="warp" and g.sanctuary and g.sanctuary.run and not g.in_room() and item.get("link","")==g.sanctuary.channel:
			if not g.hidden(item) and region.has_point(Route.point(item)):
				Cloister.gate(self,Route.point(item)-o-Vector2(0,19),.84,true)
			continue
		if key in ["star","portal","warp","checkpoint","sign"] and not g.taken.has(i):
			var p:=Route.point(item)-o
			if p.x< -106 or p.x>view.x+96 or p.y< -70 or p.y>view.y+159:continue
			match key:
				"star":
					var sway:=sin(time*3.2+item.x*.012)
					_piece("star",p.x,p.y+5*sway,232,Vector3.ONE,LOOT,Vector3(-ANGLE,.16+.51*cos(time*2.9),.16*sway))
				"portal","warp":
					var tag:=1 if key=="warp" else 0
					_piece("arch%d"%tag,p.x,p.y+43,139,Vector3.ONE*.92,LOOT,Vector3(-ANGLE,0,0))
				"checkpoint":
					var tag:=1 if g.flag==i else 0
					_piece("pennant%d"%tag,p.x,p.y,126,Vector3.ONE,LOOT,Vector3(-ANGLE,0,0))
					_piece("flag%d"%tag,p.x,p.y-96,131,Vector3.ONE,LOOT,Vector3(-ANGLE,sin(time*4.25)*.37,sin(time*5.7)*.09))
				"sign":
					_piece("board",p.x,p.y+36,123,Vector3.ONE,LOOT,Vector3(-ANGLE,0.12,0))
			continue
		if key in ["armadillo","bubble","snowdrop"]:
			var p:=Route.point(item)-o
			var diver:=key=="bubble"
			var left:=g.hero.rime if key=="snowdrop" else (g.hero.suds if diver else g.hero.shell)
			if region.has_point(Route.point(item)) and left<=60:
				_piece("snowdrop" if key=="snowdrop" else ("diver" if diver else "talisman"),p.x,p.y+5*sin(time*3.2+item.x*.012),230,Vector3.ONE,LOOT,Vector3(-ANGLE+.09*sin(time*3),.4*sin(time*4),.11*sin(time*2.7)))
			continue
		if key=="target" and not g.taken.has(i):
			var mark:=Route.bullseye(item,ticks)
			if region.has_point(mark):
				_piece("target",mark.x-o.x,mark.y-o.y,215,Vector3.ONE,LOOT,Vector3(-ANGLE,-0.24,sin(ticks*0.075)*0.09))
			continue
		if key=="feather" and not g.hero.feather and region.has_point(Route.point(item)):
			var p:=Route.point(item)-o
			_piece("feather",p.x,p.y+5*sin(time*3),231,Vector3.ONE,LOOT,Vector3(-ANGLE,sin(time*3.71)*0.54,0.49))
			continue
		if key=="ring" and int(g.rings.get(i,0))<=ticks:
			var anchor:=Route.point(item)-o
			if anchor.x>-90 and anchor.x<view.x+90:
				_piece("ring",anchor.x,anchor.y,205,Vector3.ONE,LOOT,Vector3(-ANGLE,0,time*1.35))
			continue
		if key not in ["coin","shard"] or g.taken.has(i):continue
		var pos:=Route.point(item)
		if not region.has_point(pos):continue
		var p:=pos-o
		var rise:=sin(time*3.2+pos.x*0.012)
		var rot:=Vector3(-ANGLE,0.58+time*3.8+pos.x*0.003,0.024*rise)
		if key=="shard":rot=Vector3(-0.2,time*3.15,-0.41+0.12*rise)
		_piece(key,p.x,p.y+rise*3,223,Vector3.ONE,LOOT,rot)

## Keep the leading foot, take-off point and landing visible during a drop.
## Anchor to whole positions in the level, never wrap at the screen edge.
func _foreground(hero:Vector2)->void:
	var stride:=446.0
	var cam:=o.x*1.195
	var first:=floori(cam/stride)-1
	var end:=ceili((cam+view.x)/stride)+1
	var height:=minf(1.05,view.y/684)
	paint[PROSCENIUM].set_shader_parameter("phase",time)
	for i in range(first,end):
		var seed_index:=i+seed_id*67
		var x:=stride*i-cam+116*sin(seed_index*5.137)
		if x< -273 or x>view.x+273:continue
		var lift:=height*(55+21*cos(seed_index*4.79))
		var scale:=.93+.26*sin(seed_index*2.83)
		var over:=(1.0-smoothstep(0,355,absf(x-hero.x)))*smoothstep(.59,.83,hero.y/view.y)
		var y:=view.y+105*height*scale-lift*(1.-.91*over)+12*sin(o.y*.003+i)
		var a:=(.11 if world in [0,1,4,6] else .025)*sin(seed_index*67.4)
		var key:="fringe" if posmod(i+seed_id,2)==0 else "verge"
		_piece(key,x,y,658,Vector3(1.33,1.,1.)*height*scale,PROSCENIUM,Vector3(0,.27*sin(seed_index*18.41+4.3),a))

func _parallax(light:Skylight)->void:
	var delta:float=o.y-current.start.y+view.y*0.67
	var top:=view.y*0.71-0.123*view.y*tanh(delta/461.0)
	if not arena or o.x<current.goal.x-2170:vistas.draw(self,top)
	Excursion.draw(self,light,top)
	if sparse or arena or world not in [0,1,5,6]:return
	var x1:=o.x*0.54
	var span:=291.0
	for i in range(floori(x1/span)-1,ceili((x1+view.x)/span)+1):
		var x:=i*span-x1
		var y:=maxf(view.y*0.99,top+215+84*sin(i+seed_id))
		var s:=1.52+sin(i*3.47+seed_id)*0.27
		_piece("bush%d"%posmod(i,2),x,y,-551,Vector3.ONE*s,DISTANCE)

func _lancer(foe:Critter,p:Vector2,dir:float,mag:float)->void:
	var fast:=foe.rush and not foe.telegraph
	var stride:=sin(ticks*(.483 if fast else .092))*(1.0 if fast else (.15 if not foe.telegraph else .51))
	var pressure:=foe.squash*.29
	var scale:=Vector3(1+pressure*.6,1-pressure,1+pressure*.53)*mag
	var lean:=.46 if fast else (-.24 if foe.rest else .071)
	var rot:=Basis.from_euler(Vector3(-ANGLE+lean,dir*.846,-dir*.05*stride))
	var center:=p-Vector2(0,((38-foe.squash*8)+absf(stride)*3)*mag)
	var base:=Transform3D(rot.scaled_local(scale),project(center.x,center.y,364))
	spawn(common.meshes.lancer,BEAST).transform=base
	for s:int in [-1,1]:
		var move:=Basis.from_euler(Vector3(.5*stride*s,dir*.99,0)).scaled(Vector3.ONE*mag)
		var pin:=project(p.x+(s*13+stride*12*dir*s)*mag,p.y-(7+maxf(0,-stride*s)*8)*mag,364-dir*s*14)
		spawn(common.meshes.spat,BEAST).transform=Transform3D(move,pin)
	if foe.crack>0:return
	var kick:=smoothstep(6,16,foe.ricochet)
	var ext:=mag*(1+kick*.149)
	var open:=1.0 if foe.braced else .26
	var angle:=dir*(.85 if foe.braced else 1.21)
	var ring:=Basis.from_euler(Vector3(.27*(1-open)-.051,angle,dir*.11-.53*(1-open))).scaled(Vector3.ONE*ext)
	var z:=project(p.x+dir*(35*open-kick*9)*mag,p.y-(17+12*open+absf(stride)*3)*mag,393 if foe.braced else 327)
	spawn(common.meshes.shield_plate,HURT if kick>.36 else BEAST).transform=Transform3D(ring,z)

class_name Trails
extends RefCounted

## A bounded pool of short-lived world-space puffs, glints and shock rings.
const MAXIMUM := 136
var random := RandomNumberGenerator.new()
var particles: Array[Dictionary] = []
var shake := 0.0
var flash := 0.0
var gold := 0.0
var low := false
var callouts:Array[Dictionary]=[]

func spray(p: Vector2, count: int, color: Color, style := "star", width := 1.0, upwards := true) -> void:
	var capacity := 46 if low else MAXIMUM
	for i in (ceili(count*0.45) if low else count):
		if particles.size() >= capacity:
			break
		var angle := random.randf_range(-PI,-0.01) if upwards else random.randf_range(0,TAU)
		var vel := Vector2.from_angle(angle)*random.randf_range(55,301)*width
		var life := random.randf_range(0.30,0.84) if style not in ["dust","spark"] else random.randf_range(0.15,0.40)
		particles.append({
			"p":p,"v":vel,"age":0.0,"life":life,"spin":angle,
			"color":color.lerp(Color.WHITE,random.randf_range(0.0,0.66)),
			"size":random.randf_range(3,10)*width,"style":style
		})

func consume(events: Array, accent: Color) -> void:
	for e in events:
		var p: Vector2 = e[1]
		match e[0]:
			"hunt":
				callouts.append({"text":"Gobe-pont !","at":p,"age":0.0})
				shake=maxf(4.0,shake)
			"crunch","gulp":
				spray(p,13,Color("f59942"),"dust",1.3,false)
				spray(p,8,Ink.MINT,"spark",1.15,false)
				shake=maxf(3.42,shake)
			"chill":
				spray(p,17,Ink.HONEY,"star",1.2)
			"escape":
				callouts.append({"text":"+650" if e[2]==0 else "Échappé !","at":p,"age":0.0})
				spray(p,14,Ink.MINT,"star",1.01,false)
			"charge","skid":
				spray(p,9,Ink.MILK,"dust",.78)
			"split":
				spray(p,13,Ink.HONEY,"star",1.01,false)
				spray(p,12,Ink.MINT,"spark",.98)
				shake=maxf(2.93,shake)
			"kindle":
				spray(p,21,Ink.HONEY,"star",1.14,false)
				shake=maxf(3.47,shake)
			"align","awaken":
				spray(p,23,Ink.SKY,"spark",1.37)
				spray(p,36,Color("d187ff"),"star",1.42,false)
				shake=maxf(8.7,shake)
			"rime":
				callouts.append({"text":"Givre !","at":p,"age":0.0})
				spray(p,17,Regalia.PEARL,"star",1.01,false)
				spray(p,12,Regalia.POOL,"spark",1.26)
			"freeze","thaw","carom","splinter":
				spray(p,12,Regalia.POOL,"spark",1.19,false)
				spray(p,7,Regalia.PEARL,"star",1.09)
				if e[0] in ["carom","splinter"]:shake=maxf(2.91,shake)
			"suds":
				callouts.append({"text":"Bulle !","at":p,"age":0.0})
				spray(p,17,Regalia.POOL,"bead",1.3,false)
				spray(p,11,Regalia.BERRY,"star",1.03,false)
			"blow":
				spray(p,7,Regalia.POOL,"spark",.94,false)
			"foam":
				spray(p,16,Regalia.POOL,"bead",1.27,false)
				spray(p,12,Regalia.BERRY,"star",1.04)
				if e[2]:shake=maxf(3.12,shake)
			"armor":
				callouts.append({"text":"Tatou !","at":p,"age":0.0})
				spray(p,22,Color("3af8be"),"star",1.17,false)
				spray(p,13,Ink.HONEY,"spark",.86)
			"bore":
				spray(p,11,Color("36d9c8"),"dust",.99)
				spray(p,9,Ink.HONEY,"spark",.93)
				shake=maxf(3.35,shake)
			"twirl","takeoff","perch":
				spray(p,9,Ink.MINT,"dust",.87,false)
			"thread":
				spray(p,13,Ink.MINT,"star",1.14,false)
				spray(p,9,Ink.HONEY,"spark",.63)
			"bloom","feed":
				spray(p,17,Ink.HONEY,"star",.87,false)
				spray(p,8,Ink.MINT,"spark",.63)
			"resist":
				spray(p,8,Color("d4afff"),"spark",.79)
			"wisp":
				spray(p,17,Color("65fff0"),"star",0.86,false)
				spray(p,9,Ink.HONEY,"spark",0.94,false)
			"dispel":
				spray(p,41,Ink.HONEY,"star",1.24,false)
				spray(p,16,Color("bd83ff"),"spark",1.35,false)
				shake=maxf(shake,3.8)
			"weigh":
				spray(p,17,Ink.MINT,"spark",1.09)
				shake=maxf(shake,2.4)
			"liberate":
				spray(p,17,Ink.HONEY,"star",1.17,false)
				spray(p,8,Ink.MINT,"spark",1.21,true)
				shake=maxf(shake,2.7)
			"guard":
				spray(p,9,Ink.SKY,"spark",0.47,false)
			"flip":
				spray(p,11,Color("ee8aff") if e[2] else Ink.MINT,"spark",0.73)
			"reflect":
				spray(p,12,Ink.MILK,"star",0.66,false)
			"burst":
				spray(p,22,Color("ff722c"),"star",1.24,true)
				spray(p,12,Ink.HONEY,"spark",1.22,true)
				shake=maxf(shake,4.0)
			"seethe":
				spray(p,4,Color("ff9f3f"),"spark",0.86,true)
				shake=maxf(shake,1.4)
			"ice":
				spray(p,17,Ink.SKY,"star",1.01,false)
				shake=maxf(shake,2.4)
			"chime":
				spray(p,15,Ink.MINT,"star",0.73,false)
				spray(p,8,Ink.MILK,"dust",0.69)
			"feather","fold":
				spray(p,11,Ink.MINT,"dust",0.86,false)
			"surge","wake":
				spray(p,17,Ink.SKY,"spark",0.96,false)
			"rolling":
				spray(p,4,accent,"dust",0.68)
				shake=maxf(shake,1.43)
			"jump","slide","land","bounce","spring","dive":
				spray(p,8,Ink.MILK,"dust",0.54)
			"tumble","bowl","launch":
				spray(p,11,Color("ff9422"),"star",0.76)
				shake=maxf(shake,2.1 if e[0]=="bowl" else 0.9)
			"prize","combo","kick","vault","ring","parry","shatter":
				var label:=""
				match e[0]:
					"prize":label="+%s pièces"%e[2]
					"combo":label="+%s"%e[2]
					"ring":label="Relais !"
					"vault":label="Super saut !"
				if label:callouts.append({"text":label,"at":p,"age":0.0})
				spray(p,9,Ink.HONEY if e[0]!="ring" else Ink.MINT,"star",0.8,false)
			"dash","ready","grip","catch","sling","attach","switch_line":
				spray(p,12,Ink.MINT,"spark",0.74,false)
			"nova":
				spray(p,15,Color("ff9343"),"spark",1.14,false)
				shake=3.0
			"double":
				spray(p,12,Ink.HONEY,"star",0.65,false)
			"fire":
				spray(p,3,Ink.RED,"spark",0.45)
			"coin":
				spray(p,5,Ink.HONEY,"spark",0.53)
			"shard","shield","orb","arrive","warp","switch","unlock":
				spray(p,19,Ink.MINT,"star",0.92,false)
			"impact","break","strike":
				shake = 7
				spray(p,21,accent,"star",1.17)
			"poof":
				spray(p,14,accent,"dust",1.03,false)
				spray(p,6,Ink.WHITE)
			"hurt":
				shake = 9
				flash = 0.48
				spray(p,12,Ink.RED,"spark")
			"star","secret","life","magnet","haste","checkpoint","heal","key","petals":
				spray(p,22,Ink.HONEY,"star",1.14,false)
				gold = 0.17
			"phase","seal","win":
				gold = 0.47
				shake = 13
				for tint in [Ink.MINT,Ink.HONEY,Ink.RED,Ink.WHITE]:
					spray(p,25,tint,"star",1.6,false)

func step(dt: float) -> void:
	for i in range(callouts.size()-1,-1,-1):
		callouts[i].age+=dt
		if callouts[i].age>0.75:callouts.remove_at(i)
	shake = move_toward(shake,0,40*dt)
	flash = move_toward(flash,0,1.9*dt)
	gold = move_toward(gold,0,0.94*dt)
	for i in range(particles.size()-1,-1,-1):
		var f := particles[i]
		f.age += dt
		if f.age > f.life:
			particles.remove_at(i)
		else:
			f.p += f.v*dt
			f.v.y += (84 if f.style=="dust" else 531)*dt
			f.spin += 5.3*dt

func draw(c: Ink,offset: Vector2,box: Rect2) -> void:
	var visible:=box.grow(40.0)
	for f in particles:
		var pos: Vector2 = f.p-offset
		if not visible.has_point(pos):continue
		var k: float = 1.0-f.age/f.life
		var col: Color = f.color
		col.a = minf(1,k*1.72)
		match f.style:
			"bead":
				Lustre.bead(c,pos,f.size*k,col.a,false)
			"dust":
				col.a *= 0.72
				c.draw_circle(pos,f.size*(2.1-k),col,true,-1,true)
			"star":
				c.starlet(pos,f.size*k,col,f.spin)
			"spark":
				c.draw_line(pos,pos+f.v*0.046,col,2.7,true)
	for i in callouts.size():
		var popup:=callouts[i]
		var phase:float=popup.age
		var text_at:Vector2=popup.at-offset-Vector2(0,78+phase*92-22*(i%2))
		c.txt(popup.text,text_at,24,Color("fff088",1.0-smoothstep(0.37,0.75,phase)),true,5)
	if flash>0:
		c.draw_texture_rect(c.art.edge,box,false,Color(1,0.1,0.17,flash))
	if gold>0:
		c.draw_rect(box,Color(1,0.87,0.51,gold*0.51))

class_name AtlasUI
extends RefCounted

static func _word(c: Interface,s: String,mid: Vector2,size: int,color: Color,stroke: int,shadow: Color,width: float) -> void:
	var w:=c.text_width(s,size)
	if w>width:
		size=floori(size*width/w)
		w=c.text_width(s,size)
	var p:=mid+Vector2(-w*0.5,size*0.33)
	var face:=c.art.large
	for i in [3,0]:
		c.draw_string_outline(face,p+Vector2(0,stroke*0.66+i),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,stroke+8,Ink.NAVY)
	c.draw_string_outline(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,stroke+8,Ink.NAVY)
	c.draw_string_outline(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,stroke,Ink.MILK)
	c.draw_string_outline(face,p+Vector2(0,5),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,3,shadow)
	c.draw_string(face,p+Vector2(0,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,shadow)
	c.draw_string(face,p-Vector2(0,1),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

static func _logo(c: Interface,p: Vector2,scale: float) -> void:
	c.draw_set_transform(p,-0.064,Vector2.ONE*scale)
	_word(c,"SUPER",Vector2(-26,-74),77,Color("ffcc2c"),10,Color("e7771b"),394)
	_word(c,"CHOCHODILE",Vector2(0,4),105,Color("ff513a"),11,Color("aa2638"),646)
	_word(c,"BROS",Vector2(16,87),88,Color("22bdeb"),10,Color("0259a9"),355)
	c.starlet(Vector2(162,-67),19,Ink.MILK,0.23)
	c.starlet(Vector2(-154,81),16,Ink.MILK,0.0)
	c.starlet(Vector2(-182,64),9,Ink.HONEY,-0.1)
	c.draw_set_transform_matrix(Transform2D.IDENTITY)
	c.icon("star",p+Vector2(-202,-55)*scale,62*scale,Ink.WHITE,-0.33+0.08*sin(c.clock*2))
	c.icon("fire",p+Vector2(149,66)*scale,55*scale,Ink.WHITE,0.39+0.08*sin(c.clock*2.7))

static func title(c: Interface) -> void:
	var size:=c.safe.size
	var s:=minf(1.0,size.y/690)
	var menu:=c.screen=="menu"
	var show:bool=c.scene!=null and c.scene.place==c.screen
	if show:c.scene.draw(c)
	else:
		c.cover(c.art.textures.title,c.box,Ink.WHITE,Vector2(0.75,0.39+0.1*sin(c.clock*0.22)),1.02+0.006*cos(c.clock*0.23))
		c.draw_texture_rect(c.art.edge,c.box,false,Color("1028595a"))
		c.motes()
	var x:=c.safe.position.x+size.x*0.273
	var y:=c.center.y
	var bounce:=sin(c.clock*1.9)*5
	if not menu:
		var factor:=0.97+0.075*sin(PI*clampf(c.screen_time*2.8,0,1))
		if not show:_logo(c,Vector2(x,y-90*s+bounce),minf(size.x*0.00080,1.08)*s*factor)
		var pos:=Vector2(x,y+162*s)
		c.button("begin",pos,359,78,"Commencer",Interface.GOLD,"play",true,36)
		for j in 3:
			c.starlet(pos+Vector2(193+j*10,-15-j*14),8+3*sin(j+c.clock*4),Ink.WHITE,c.clock*0.16)
		c.txt("SUPER CHOCHODILE BROS   •   "+str(ProjectSettings.get_setting("application/config/version")),Vector2(x,c.safe.end.y-20),14,Ink.MILK,false,4,Ink.NAVY)
		return
	if not show:_logo(c,Vector2(x,y-186*s+bounce),0.81*s)
	var id:int=c.journal.unlocked()
	var save:=c.journal.checkpoint
	var play_text:="Jouer"
	if not save.is_empty():
		id=int(save.id)
		play_text="Reprendre"
	elif id>0:
		play_text="Continuer"
	var py:=y+12*s
	c.button("play",Vector2(x-111,py),268,77,play_text,Interface.GOLD,"play",true,32)
	c.button("blaze",Vector2(x+144,py),204,77,"Brasier",Color("d83f43"),"fire",false,32)
	var sub: String="Départ  •  Monde 1" if play_text=="Jouer" else Atlas.label(id)+"   "+c.routes[id].name
	c.txt(sub,Vector2(x,py+74),22,Ink.MILK,true,6,Ink.NAVY,449)
	c.button("worlds",Vector2(x-121,y+158*s),227,62,"Mondes",Interface.SKY_BLUE,"compass",false,26)
	c.button("collection",Vector2(x+120,y+158*s),230,62,"Collection",Interface.CORAL,"bag",false,26)
	var yy:=y+260*s
	for j in 3:
		var mid:=Vector2(x+(j-1)*144,yy)
		c.circle_button(["stats","guide","credits"][j],mid,29,["stats","help","info"][j])
		c.txt(["Statistiques","Guide","Crédits"][j],mid+Vector2(0,49),17,Ink.WHITE,false,5,Ink.NAVY)
	var row:=c.safe.position.y+42
	c.circle_button("settings",Vector2(c.safe.end.x-48,row),31,"settings")
	c.badge(Vector2(c.safe.end.x-158,row),"star",str(c.journal.stats.stars),123)
	c.badge(Vector2(c.safe.end.x-295,row),"shard",str(c.journal.stats.shards),123)

static func worlds(c: Interface) -> void:
	c.sky()
	var pts:=Frontispiece.islands(c)
	var stride:=minf(289,c.safe.size.x/5.15)
	var size:=minf(220,stride*.84)
	var full:=c.scene and c.scene.place=="worlds"
	_path(c,pts,10)
	for i in 10:
		var name:="world/%d"%i
		if i==c.world or c.hot(name):
			c.glow(pts[i],177,Color("ffdf73b3"),.83)
	if full:c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	c.header("Les dix mondes","Défi Brasier" if c.expert else "La constellation des Brasiers")
	c.badge(Vector2(c.safe.end.x-86,c.safe.position.y+45),"crown","%d / 10"%c.journal.stats.seals,149)
	for i in 10:
		var p:=pts[i]
		var open:=c.journal.open(i*10)
		var chosen:=c.world==i
		var name:="world/%d"%i
		c.register(name,Rect2(p-Vector2(size*.53,104),Vector2(size*1.06,211)),chosen)
		if not full:c.sprite("islands",i,p,size,Ink.WHITE if open else Color("adbbdc"))
		var at:=p+Vector2(0,69)
		var label:="%d   %s"%[i+1,Atlas.SHORT[i]]
		var width:=minf(stride-6,c.text_width(label,23)+48)
		c.pill(at+Vector2(0,4),Vector2(width+2,43),Ink.DARK,19)
		c.pill(at,Vector2(width,42),Interface.GOLD if chosen else Interface.PLATE,19,Ink.WHITE if c.hot(name) else (Ink.HONEY if chosen else Interface.ICE),2)
		c.txt(label,at,23,Ink.NAVY if chosen else Ink.WHITE,true,0,Ink.NAVY,width-23)
		if not open:
			c.draw_circle(p+Vector2(0,27),20,Ink.NAVY,true,-1,true)
			c.icon("lock",p+Vector2(0,25),35)
		else:
			var a:=p+Vector2(58,-56)
			var n:=0
			for j in 10:n+=int((c.journal.trials if c.expert else c.journal.levels).has(str(i*10+j)))
			c.pill(a,Vector2(86,32),Ink.DARK,16,Color("ffffffbe"),2)
			c.icon("crown" if n==10 else ("fire" if c.expert else "star"),a-Vector2(31,1),35)
			c.txt("%d/10"%n,a+Vector2(9,0),18)
	c.txt("Choisis un monde",Vector2(c.center.x,c.safe.end.y-23),21,Ink.MILK,false,5,Ink.NAVY)

static func _path(c: Interface,pts: Array[Vector2],step:int) -> void:
	for i in range(1,pts.size()):
		var end:=pts[i]
		var start:=pts[i-1]
		var open:=c.journal.open((i*step if step==10 else c.world*10+i))
		var count:=maxi(2,roundi(end.distance_to(start)/23))
		for j in range(1,count):
			var k:=float(j)/count
			var p:=start.lerp(end,k)
			p.y+=13*sin(k*PI)*(1 if i%2==0 else -1)
			c.draw_circle(p,5.1,Interface.SHADOW,true,-1,true)
			c.draw_circle(p-Vector2(0,2),4,Ink.HONEY if open else Color("eeeefe9a"),true,-1,true)

static func levels(c: Interface) -> void:
	c.sky(true)
	if c.expert:c.draw_rect(c.box,Color("6a15324e"))
	var x:=c.center.x
	var y:=c.center.y
	var bottom:=c.safe.end.y
	var w:=minf(1254,c.safe.size.x-51)
	var pts:=Frontispiece.route(c)
	var full:=c.scene and c.scene.place=="levels" and c.scene.world==c.world
	for j in 10:
		var p:=pts[j]
		if c.index%10==j or c.hot("select/%d"%(c.world*10+j)):
			c.glow(p,155,Color("ffee95cc"),.92)
		elif not c.journal.open(c.world*10+j):c.glow(p,119,Color("19326260"))
	if full:c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	else:_path(c,pts,1)
	if not c.expert:_shortcut(c,pts)
	c.header(Atlas.WORLDS[c.world],("Défi Brasier    •    " if c.expert else "")+"Monde %02d"%[c.world+1])
	c.button("mode",Vector2(c.safe.position.x+213,c.safe.position.y+50),191,55,"Aventure" if c.expert else "Brasier",Interface.TEAL if c.expert else Color("d83f43"),"compass" if c.expert else "fire",false,24)
	c.circle_button("home",Vector2(c.safe.end.x-48,c.safe.position.y+50),31,"home")
	for i in 10:
		var id:=c.world*10+i
		var name:="select/%d"%id
		var p:=pts[i]
		var open:=c.journal.open(id)
		var done:bool=(c.journal.trials if c.expert else c.journal.levels).has(str(id))
		var current:=id==c.index
		c.register(name,Rect2(p-Vector2(81,81),Vector2(162,156)))
		if not full:c.sprite("islands",c.world,p,154)
		var at:=p+Vector2(0,14)
		var r:=32.0 if current or c.hot(name) else 26.0
		if current or c.hot(name):
			c.ellipse(p,97,46,Color(Ink.HONEY,.25))
			c.draw_arc(at,r+10,.11,TAU-.11,49,Ink.WHITE,4,true)
		var color:=Interface.TEAL if done else (Interface.GOLD if open else Interface.SURF)
		if c.expert and not done and open:color=Interface.CORAL
		c.draw_circle(at+Vector2(0,4),r+4,Ink.NAVY,true,-1,true)
		c.draw_circle(at,r+3,Ink.DARK,true,-1,true)
		c.draw_circle(at,r,color,true,-1,true)
		c.draw_arc(at,r-2,PI*1.08,PI*1.92,26,Color(1,1,1,.65),3.7,true)
		if i==9:
			c.icon("crown",at,45)
		else:c.txt(str(i+1),at,36,Ink.NAVY if open else Interface.ICE)
		if not open:
			var latch:=at+Vector2(r-1,r-7)
			c.draw_circle(latch,16,Ink.NAVY,true,-1,true)
			c.icon("lock",latch,27)
		if open and c.expert:
			c.icon("fire",at+Vector2(0,r+11),36,Ink.WHITE if done else Color("463953bf"))
		elif open:
			c.pill(at+Vector2(0,r+14),Vector2(100,33),Ink.NAVY,16)
			c.stars(at+Vector2(0,r+13),int(c.journal.record(id).stars),27)
			if c.journal.record(id).secret:
				c.sprite("treasures",c.world+10,at+Vector2(31,-19),33)
		if current and not full:
			c.sprite("portraits",c.journal.costume,p-Vector2(0,55),86)
	var stripe:=Rect2(x-w/2,bottom-161,w,145)
	c.card(stripe.get_center(),stripe.size,Interface.PLATE,32)
	var id:=c.index
	var rec:=c.journal.record(id,c.expert)
	var resume:=not c.expert and int(c.journal.checkpoint.get("id",-1))==id
	var icon_center:=stripe.position+Vector2(90,78)
	c.sprite("islands",c.world,icon_center,133)
	var l:=stripe.position.x+169
	var yy:=stripe.position.y
	c.txt("NIVEAU   "+Atlas.label(id),Vector2(l,yy+28),18,Ink.HONEY,false,0,Ink.NAVY,180,1)
	if not c.expert:
		var totals:Dictionary=c.routes[id]
		var n:=Vector2(l+146,yy+27)
		var stats:=[[str(rec.coins)+"/"+str(int(totals.coins)),"coin"],[str(rec.shards)+"/"+str(int(totals.shards)),"shard"]]
		for entry in stats:
			c.icon(entry[1],n,27)
			c.txt(entry[0],n+Vector2(19,1),18,Interface.ICE,true,0,Ink.NAVY,91,1)
			n.x+=106
		c.sprite("treasures",c.world+10,n,31,Ink.WHITE if rec.secret else Color("727692"))
		if w<1180 and c.routes[id].has("shortcut"):
			c.txt("✓" if rec.secret else "?",n+Vector2(22,0),20,Ink.HONEY if rec.secret else Interface.MUTED,true,0,Ink.NAVY,25,1)
		else:c.txt("Trouvée" if rec.secret else "À trouver",n+Vector2(21,0),18,Ink.HONEY if rec.secret else Interface.MUTED,true,0,Ink.NAVY,98,1)
	c.txt(c.routes[id].name,Vector2(l,yy+69),35,Ink.WHITE,true,0,Ink.NAVY,w-532,1)
	var record:="Objectif   "+Atlas.clock(int(c.routes[id].par)*60)
	if rec.time>0:record="Record   %s      •      %d pts"%[Atlas.clock(int(rec.time),true),rec.score]
	if id%10==9 and not rec.time:record=Atlas.BOSSES[c.world]
	if resume:record="Dernier drapeau   •   "+Atlas.clock(int(c.journal.checkpoint.time))
	if c.expert:
		var trial:=Blaze.new(id)
		record=trial.objective()+"   •   "+Atlas.clock(trial.limit)
		if rec.time>0:record+="    /    Record   "+Atlas.clock(rec.time,true)
	if rec.get("ghost",0) and c.journal.prefs.mirror:
		var p:=icon_center+Vector2(0,45)
		c.pill(p,Vector2(141,32),Color("173274f3"),15)
		c.txt("Écho  "+Atlas.clock(rec.ghost,true),p,18,Ink.MINT)
	if c.journal.open(id) and not c.expert and c.routes[id].has("shortcut"):
		var hint:="Passage azur   •   3 étoiles"
		if rec.has("shortcut"):hint="Passage azur   ›   "+Atlas.label(rec.shortcut)
		var pin:=Vector2(stripe.end.x-420,yy+27)
		c.pill(pin,Vector2(208,33),Color("124b69"),16,Ink.MINT,1.4)
		c.txt(hint,pin,18,Ink.MINT,true,0,Ink.DARK,195)
	if not c.journal.open(id):record="Termine le niveau "+Atlas.label(id-1)+" pour continuer."
	c.txt(record,Vector2(l,yy+116),21,Interface.ICE,false,0,Ink.NAVY,w-518,1)
	var at:=Vector2(stripe.end.x-167,yy+76)
	if c.journal.open(id):
		var label:="Reprendre" if resume else ("Rejouer" if rec.time else "Jouer")
		if c.expert:c.button("level",at,272,73,"Défi Brasier",Color("d83f43"),"fire",true,31)
		else:c.button("level",at,272,73,label,Interface.GOLD,"play",true,34)
	else:
		c.icon("lock",at,62)
	c.circle_button("prev_world",Vector2(c.safe.position.x+30,y-64),26,"left")
	c.circle_button("next_world",Vector2(c.safe.end.x-30,y-64),26,"right")

static func _shortcut(c:Interface,pts:Array[Vector2])->void:
	for link:int in c.journal.passages:
		if link/10!=c.world:continue
		var from:int=c.journal.passages[link]
		var start:=pts[from%10]+Vector2(0,14)
		var end:=pts[link%10]+Vector2(0,14)
		var side:=Vector2.UP if from%10>=5 else Vector2.RIGHT
		var bend:=side*minf(92.,start.distance_to(end)*.18)
		var path:=PackedVector2Array()
		for i in 41:
			var t:=i/40.0
			path.append(start.lerp(end,t)+bend*sin(t*PI))
		c.draw_polyline(path,Color("09334dd5"),13,true)
		c.draw_polyline(path,Color("19ddff"),7,true)
		c.draw_polyline(path,Color("dbffff"),2,true)
		for i in 4:
			var step:=posmod(i*10+floori(c.clock*18),40)
			var point:=path[step]
			if point.distance_to(start)<41 or point.distance_to(end)<44:continue
			var dir:=point.direction_to(path[step+1])
			var edge:=dir.orthogonal()
			c.line_strip([point+edge*8-dir*6,point+dir*6,point-edge*8-dir*6],Ink.NAVY,9)
			c.line_strip([point+edge*8-dir*6,point+dir*6,point-edge*8-dir*6],Ink.MINT,5)

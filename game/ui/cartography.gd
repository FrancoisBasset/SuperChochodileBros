class_name Cartography
extends RefCounted

## A survey of the frozen playfield. Drawn from live platforms, including
## slopes and switches. A secret room only gets a chart while inside it.
const PAPER:=Vector2(661,218)
const RIVER:=["water","current","lagoon"]
const LANDMARKS:=["archway","planet","lotus","rail","vine","swing","airway"]
const BLOCK:=["gate","stone","ceiling","wall","amber","shale","crate","cache"]
var g:Tour
var colors:Array[Color]
var limits:=PackedFloat32Array()
var section:=0
var here:=0
var room:=false
var local:=false
var range_x:=Vector2.ZERO
var area:=Rect2()
var remembered:={}
var total:Dictionary
var sections:int:
	get:return limits.size()-1+int(room)

func _init(c:Interface)->void:
	g=c.game
	colors=Atlas.palette(g.world)
	remembered=Album.previous(g,c.journal)
	room=g.in_room()
	total=Route.summary(g.data) if c.preview_only else c.routes[g.id]
	limits.append(g.stage.start.x-112)
	for x in g.stage.flags:
		if x>limits[0] and x<g.stage.goal.x:limits.append(x)
	limits.append(g.stage.goal.x+85)
	limits.sort()
	for i in limits.size()-1:
		if g.hero.pos.x>=limits[i]:here=i
	if room:here=sections-1
	survey(here)

func survey(at:int)->void:
	section=posmod(at,sections)
	local=room and section==sections-1
	if local:
		area=g.sanctuary.bounds
		range_x=Vector2(area.position.x,area.end.x)
	else:range_x=Vector2(limits[section],limits[section+1])
	var floor_y:=-INF
	var ceiling:=INF
	for s in g.stage.all:
		var r:=s.rect
		if not overlaps(r):continue
		floor_y=maxf(floor_y,r.position.y+maxf(s.rise,0.0))
		ceiling=minf(ceiling,r.position.y+minf(s.rise,0.0))
	for f in g.data.fields:
		var r:=Route.box(f)
		if (f.type not in RIVER and f.type not in LANDMARKS) or not overlaps(r):continue
		floor_y=maxf(floor_y,r.end.y)
		ceiling=minf(ceiling,r.position.y)
	for item in g.data.items:
		var p:=Route.point(item)
		if item.type not in ["star","coin","shard","wisp","checkpoint"] or not includes(p):continue
		floor_y=maxf(floor_y,p.y)
		ceiling=minf(ceiling,p.y)
	if here==section:
		floor_y=maxf(floor_y,g.hero.pos.y)
		ceiling=minf(ceiling,g.hero.pos.y)
	if not is_finite(floor_y):
		floor_y=g.stage.start.y
		ceiling=floor_y-400.0
	var h:=maxf(470,floor_y-ceiling)
	area=Rect2(range_x.x,ceiling-144, maxf(120,range_x.y-range_x.x),h+254)

func _same_plane(p:Vector2)->bool:
	return bool(g.sanctuary and g.sanctuary.bounds.has_point(p))==local

func overlaps(rect:Rect2)->bool:
	return _same_plane(rect.position) and rect.end.x>=range_x.x and rect.position.x<=range_x.y

func includes(p:Vector2)->bool:
	return _same_plane(p) and p.x>=range_x.x and p.x<=range_x.y

func project(at:Vector2,p:Vector2)->Vector2:
	var scaled:=((p-area.position)/area.size).clamp(Vector2.ZERO,Vector2.ONE)-Vector2.ONE*.5
	return at+scaled*(PAPER-Vector2(28,27))

func paint(c:Interface,p:Vector2)->void:
	var title:="Tronçon %d / %d"%[section+1,limits.size()-1]
	if local:title=g.sanctuary.name
	elif sections<=1:title="Vue du parcours"
	var pos:=p-Vector2(0,157)
	if sections>1:
		c.circle_button("region_left",pos-Vector2(300,0),27,"left",Interface.SURF)
		c.circle_button("region_right",pos+Vector2(300,0),27,"right",Interface.SURF)
	c.txt(title,pos-Vector2(0,10),27,Ink.MILK,true,0,Ink.DARK,480)
	if sections<=8:
		for i in sections:
			var dot:=pos+Vector2((i-(sections-1)*.5)*34,17)
			var col:=Ink.MINT if i==here else Interface.ICE
			if i==section:c.pill(dot,Vector2(26,9),Ink.HONEY,5)
			else:c.draw_circle(dot,4.7,col,true,-1,true)
	var at:=p+Vector2(0,-7)
	var b:=Rect2(at-PAPER*.5,PAPER)
	c.pill(at,PAPER+Vector2(6,6),Interface.ICE,6)
	c.cover(c.art.image_for(g.world),b,Color("abcce5"),Vector2(clampf(area.get_center().x/g.stage.goal.x,0,1),.43))
	c.draw_rect(b,Color("131e49b2"))
	for i in 12:
		var x:=at.x+(i-5.5)*PAPER.x/12
		c.draw_line(Vector2(x,b.position.y),Vector2(x,b.end.y),Color("bdd9ff23"),1.0)
	for f in g.data.fields:
		var r:=Fields.bounds(f,g.t)
		if not overlaps(r):continue
		var q:=project(at,r.position)
		var lower:=project(at,r.end)
		var far:=Vector2(lower.x,q.y)
		if f.type in RIVER:
			c.draw_rect(Rect2(q,lower-q),Color("16c2ffa0"))
			c.draw_line(q,far,Ink.SKY,2.1,true)
		elif f.type in ["rail","airway"]:
			var tint:=Ink.HONEY if f.type=="rail" else Ink.SKY
			c.draw_line(q,far,tint,2.6,true)
			c.draw_line(Vector2(q.x,lower.y),lower,tint,2.6,true)
		elif f.type=="archway":
			c.draw_circle(q,5,Ink.RED,true,-1,true)
			c.draw_circle(lower,5,Ink.RED,true,-1,true)
		elif f.type in ["planet","lotus"] and includes(r.get_center()):
			var size:=clampf((lower.x-q.x)*.5,6.0,19.5)
			c.draw_circle((q+lower)*.5,size,Color("be82ed") if f.type=="planet" else Color("ff6fa2"),true,-1,true)
			c.draw_circle((q+lower)*.5,size*.48,Ink.HONEY,true,-1,true)
		elif f.type in ["swing","vine"]:
			var end:=Fields.swing_end(f,g.t) if f.type=="swing" else Fields.pivot(f)+Vector2(0,f.h)
			c.draw_line(project(at,Fields.pivot(f)),project(at,end),Ink.MINT,3,true)
		elif f.type in Fields.HARM and not g.switches.has(f.get("link","")):
			c.draw_line(q,far,Ink.RED if Fields.active(f,g.t) else Color("ee926c90"),3,true)
	for surface in g.stage.all:
		if overlaps(surface.rect) and not surface.broken:_ground(c,at,surface)
	for enemy in g.enemies:
		if enemy.dead or not includes(enemy.pos):continue
		var q:=project(at,enemy.pos)-Vector2(0,6)
		var col:=Color("ff825a") if enemy.kind not in ["beat","roller"] else Ink.MINT
		c.draw_circle(q,5.1,Ink.DARK,true,-1,true)
		c.draw_circle(q,3.8,col,true,-1,true)
	for i in g.data.items.size():
		var item:Dictionary=g.data.items[i]
		var point:=Route.point(item)
		if not includes(point) or g.taken.has(i):continue
		var loc:=project(at,point)
		match item.type:
			"coin":
				if not remembered.has(i):c.draw_circle(loc,2.5,Ink.HONEY,true,-1,true)
			"shard":
				if remembered.has(i):c.icon("shard",loc,14,Color("a1e0f6a0"))
				else:
					c.draw_circle(loc,10,Ink.DARK,true,-1,true)
					c.icon("shard",loc,20)
			"key":c.icon("key",loc,21)
			"lever","socket","switch","rune","torch","plate":
				c.pill(loc,Vector2(13,13),Ink.MINT if g.switches.has(item.get("link","")) else Interface.CORAL,3,Ink.DARK,2)
			"wisp":c.starlet(loc,8,Ink.HONEY)
			"star":
				c.glow(loc,38,Color("ffc547bc"))
				c.icon("star",loc,30)
			"checkpoint":
				var active:bool=item.x<=g.start.x and g.flag>=0
				_flag(c,loc,Ink.MINT if active else Ink.WHITE)
	if local and g.sanctuary.run:
		for i in g.sanctuary.run.pads.size():
			var s:=g.stage.all[g.sanctuary.run.pads[i]]
			var loc:=project(at,s.rect.get_center())-Vector2(0,20)
			c.draw_circle(loc,11,Ink.DARK,true,-1,true)
			c.txt(str(i+1),loc,16,Ink.MINT if i<g.sanctuary.done else Ink.HONEY)
		_flag(c,project(at,g.sanctuary.prize),Ink.MINT)
	if not local and includes(g.stage.goal):_flag(c,project(at,g.stage.goal),Ink.HONEY)
	if g.boss and not g.boss.dead and includes(g.boss.pos):
		var q:=project(at,g.boss.pos)-Vector2(0,25)
		c.sprite(ArtBank.boss_family(g.world),g.world%6,q,58)
	if here==section:
		var q:=project(at,g.hero.pos)-Vector2(0,28+3*sin(c.clock*4))
		q.y=maxf(q.y,b.position.y+22)
		c.triangle(q+Vector2(-13,10),q+Vector2(0,27),q+Vector2(13,10),Ink.HONEY)
		c.draw_circle(q,21,Ink.HONEY,true,-1,true)
		c.draw_circle(q,18,Ink.NAVY,true,-1,true)
		c.sprite("portraits",c.journal.costume,q,37)
	var base:=p+Vector2(0,133)
	c.stars(base-Vector2(272,0),g.stars,33)
	c.sprite("treasures",10+g.world,base-Vector2(181,0),43,Ink.WHITE if g.secret else Color("7692af"))
	c.badge(base-Vector2(51,0),"coin","%d/%d"%[g.coins,total.coins],146,43,Ink.DARK)
	c.badge(base+Vector2(93,0),"shard","%d/%d"%[g.shards,total.shards],117,43,Ink.DARK)
	c.txt(Atlas.clock(g.time,true),base+Vector2(253,0),28,Ink.HONEY)
	c.para(advice(),p+Vector2(0,202),650,21,Ink.MILK,1.14)

func _ground(c:Interface,at:Vector2,s:Platform)->void:
	var x1:=maxf(s.rect.position.x,range_x.x)
	var x2:=minf(s.rect.end.x,range_x.y)
	if x1>=x2:return
	var a:=project(at,Vector2(x1,s.top(x1)))
	var b:=project(at,Vector2(x2,s.top(x2)))
	if b.x-a.x<.3:return
	var top:=colors[1]
	var bottom:=colors[4]
	var depth:=clampf(s.rect.size.y*(PAPER.y-27)/area.size.y,4,36)
	if s.kind=="land":depth=45
	elif s.kind in BLOCK:
		top=Color("f9a772") if s.kind!="gate" else Color("ff7161")
		bottom=Color("98445b")
		depth=minf(133,s.rect.size.y*(PAPER.y-27)/area.size.y)
	elif s.dynamic:top=Ink.MINT
	if not s.enabled:
		c.draw_line(a,b,Color(top,.45),2.7,true)
		return
	var edge:=at.y+PAPER.y*.5
	var d:=Vector2(a.x,minf(edge,a.y+depth))
	var e:=Vector2(b.x,minf(edge,b.y+depth))
	c.draw_colored_polygon(PackedVector2Array([a,b,e,d]),bottom)
	c.draw_line(a,b,top,4.8,true)
	c.draw_line(a-Vector2(0,2),b-Vector2(0,2),colors[0],1.6,true)

func _flag(c:Interface,p:Vector2,col:Color)->void:
	c.draw_line(p,p-Vector2(0,31),Ink.DARK,5,true)
	c.draw_line(p,p-Vector2(0,31),Ink.MILK,2.6,true)
	var s:=1 if p.x<c.center.x-231 else -1
	c.triangle(p-Vector2(0,30),p-Vector2(-s*19,23),p-Vector2(0,16),col)

func advice()->String:
	if g.blaze:return g.blaze.hint()
	if local:
		if g.sanctuary.run:return "Pose-toi sur les balises dans l’ordre et rejoins l’arche. Retour libre par le portail du départ."
		if g.sanctuary.solved:return "Prends la relique et rejoins le portail de sortie."
		if g.sanctuary.wardens:return "Élimine les gardes de la relique avant de rejoindre le portail."
		if g.sanctuary.circuit:return "Active les mécanismes pour libérer la relique."
		return "Attrape les lucioles dans l’ordre avant la fin du compte à rebours."
	if g.boss and g.boss.active and here==section and not g.boss.dead:
		if g.boss.aligning():return "Atterris sur les plateformes dorées pour reformer la constellation."
		if g.boss.locked():return Ritual.CLUE[g.boss.ward.kind]
		return Guardian.MOTION[g.world]
	var nearest:=INF
	var text:String=g.data.hint
	for item in g.data.items:
		if item.type!="beacon" or not includes(Route.point(item)):continue
		var distance:=absf(item.x-(g.hero.pos.x if here==section else range_x.x))
		if distance<nearest:
			nearest=distance
			text=item.get("text",text)
	return text

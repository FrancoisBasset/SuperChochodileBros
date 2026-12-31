class_name Encounter
extends RefCounted

var g: Tour
var palette: Array[Color]
const PILLARS:=[11,12,13,18,14,15,15,16,17,18]
const DANGER:=[Color("f45f43"),Color("e23a54"),Color("ffb747"),Color("f151ec"),Color("ee4390"),
	Color("6cfff7"),Color("ffbb57"),Color("ff6134"),Color("ff7837"),Color("f855fc")]

func _init(game: Tour) -> void:
	g=game
	palette = Atlas.palette(g.world)

func inhabitants(c: Ink,o: Vector2,view: Vector2,volume:=false) -> void:
	var window:=Rect2(o,view).grow(167)
	var atlas:="fauna_"+ArtBank.family(g.world)
	for foe in g.enemies:
		if foe.dead or not window.has_point(foe.pos):
			continue
		var at := foe.pos-o
		var phase := (g.t+foe.phase)*0.16
		var hover := foe.skin==1
		var n := g.world%5*3+foe.skin
		var color := Ink.RED if foe.hit>0 else Ink.WHITE
		var wave:=sin(phase)
		var bounce:=absf(wave)*4 if not hover else 0.0
		if not hover:
			c.shadow(at,42)
		var scale:=Vector2(-foe.face*(1+0.14*foe.squash),1.0-foe.squash*0.14+wave*0.034)
		if foe.armored() and not volume:
			var center:=at-Vector2(0,29)
			var pigment:=Color("ffcc46") if foe.ricochet<27 else Ink.WHITE
			c.draw_circle(center,38,Color("4541758a"),true,-1,true)
			c.draw_arc(center,37,0,TAU,36,Color("433356"),7,true)
			c.draw_arc(center,37,0,TAU,36,pigment,3.8,true)
			for j in 6:
				var p:=center+Vector2.from_angle(j*PI/3+phase*0.11)*37
				c.draw_circle(p,6,Ink.NAVY,true,-1,true)
				c.draw_circle(p,3.7,pigment,true,-1,true)
		if foe.telegraph:
			if foe.kind=="sniper":
				c.draw_dashed_line(at-Vector2(0,25),foe.focus-o,Color("ff4848db"),3,10)
				c.draw_arc(foe.focus-o,20,0,TAU,30,Color("fff3a7"),3.2,true)
			c.glow(at-Vector2(0,29),78,Color("ff4637a2"))
			c.txt("!",at-Vector2(0,(109 if foe.hp>1 else 89)+wave*6),36,Ink.HONEY,true,6)
		if not volume:c.sprite(atlas,n,at-Vector2(0,bounce),67 if hover else 63,color,true,wave*(0.09 if hover else 0.058),scale)
		if foe.hp>1:
			for side in [-1,1]:
				var dot:=at-Vector2(6.7*side,85)
				c.draw_circle(dot,6.6,Ink.NAVY,true,-1,true)
				c.draw_circle(dot,4.4,Ink.RED,true,-1,true)
				c.draw_circle(dot-Vector2(1.3,1.3),1.85,Ink.MILK,true,-1,true)

func guardian(c: Ink,o: Vector2,volume:=false) -> void:
	var b:=g.boss
	if not b:
		return
	var p:=b.pos-o
	var art:=ArtBank.boss_family(g.world)
	var frame:=g.world%6
	if g.world==9:
		frame+=b.phase
	if b.dead:
		if b.tail < 89:
			var k:=1.0-b.tail/89.0
			if not volume:c.sprite(art,frame,p,232*k,Color(1,1,1,k),true,b.tail*0.06)
			c.glow(p-Vector2(0,86),299*k,Color(Ink.HONEY,k))
			c.icon("crown",p-Vector2(0,220+27*sin(k*PI)),82,Color(1,1,1,k))
		return
	var center:=p-Vector2(0,102)
	var accent := palette[5]
	if b.transition>0:
		var r:=float(b.transition)/67
		c.glow(center,335,Color(accent,0.72))
		c.draw_arc(center,100+(1-r)*327,0,TAU,73,Color(1,1,1,r),8,true)
	if g.world==9:
		for j in 15:
			var a:=j*TAU/15+c.clock*(b.phase+1)*0.74
			var mid:=center+Vector2.from_angle(a)*(158+18*sin(a*3+g.t*0.08))
			c.starlet(mid,9+4*sin(c.clock*6+j),Ink.MINT if j%2==0 else Ink.HONEY,a)
			if b.phase>0:c.draw_line(mid,center,Color("a084ed59"),2.8,true)
	c.shadow(Vector2(p.x,b.floor_y-o.y),159,0.71)
	var blend:=Color(1.38,1.12,1.02) if b.stagger>4 else Ink.WHITE
	var size:=244.0 if g.world<9 else 258.0+b.phase*27
	var squeeze:=Vector2(-b.facing*(1-b.pulse),1+b.pulse)
	var hop := sin(c.clock*4.6)*(7 if g.world in [0,1,3,4,6,9] else 2)
	if not volume:c.sprite(art,frame,p-Vector2(0,absf(hop)),size,blend,true,b.tilt,squeeze)
	if not b.active:
		return
	var seal:=b.weak()-o
	var color:=(Color("ff9865") if b.tough() else Ink.HONEY) if b.open else Color("72dffa")
	c.glow(seal,98,Color(color,0.84))
	c.draw_circle(seal,34,Color(Ink.NAVY,0.81),true,-1,true)
	for j in 3:
		var start:=c.clock*2+j*TAU/3
		c.draw_arc(seal,32,start,start+1.79,19,color,4,true)
	if b.open:
		c.icon("star",seal,48+6*sin(8*c.clock),Ink.WHITE,0.1*sin(c.clock))
	else:
		c.icon("shield",seal,46)
		if b.seal_time>0 and not b.transition:
			c.draw_arc(seal,42,-PI/2,-PI/2+TAU*(1-float(b.seal_time)/b.opening_tick()),38,Ink.HONEY,4,true)
	if b.tough():
		for j in 3:
			c.icon("fire",seal+Vector2.from_angle(c.clock*1.35+TAU*j/3)*40,25)
	if b.timer>0 and b.timer<36 and not b.transition:
		c.txt("!",p-Vector2(0,size+28),44,Ink.HONEY,true,5)
		if b.action in ["stomp","pounce","dash","roller","crater","vortex"]:
			var marked:=Vector2(b.aimed.x,b.floor_y)-o
			c.ellipse(marked,79,16,Color("fa665aae"))
			c.txt("!",marked-Vector2(0,26),34,Color.WHITE,true,4,Ink.RED)

func projectiles(c: Ink,o: Vector2,view: Vector2) -> void:
	for s in g.shots:
		var p:=s.pos-o
		if s.area != Vector2.ZERO:
			var r:=Rect2(p-s.area*0.5,s.area)
			if r.intersects(Rect2(Vector2.ZERO,view)):_area(c,s,r)
			continue
		if p.x< -72 or p.x>view.x+72:
			continue
		var color:Color=Color("ff9c2c") if s.ally else DANGER[g.world]
		if s.wait>0:
			var foot:=Vector2(p.x,s.floor_y-o.y)
			c.txt("!",foot-Vector2(0,33),34,Ink.HONEY,true,5)
			c.draw_dashed_line(foot,p,Color(1,0.17,0.17,0.56),3,9)
		var dir:=s.vel.normalized()
		if not s.wait:
			for j in 4:
				c.draw_circle(p-dir*j*8,s.radius*(1.0-j*0.14),Color(color,0.57-j*0.12),true,-1,true)
		c.glow(p,s.radius*4.5,Color(color,0.65))
		if s.ally:
			if s.power>1:
				c.glow(p,97,Color("ffb11a98"))
				for k in 5:c.starlet(p+Vector2.from_angle(k*TAU/5+c.clock*8)*31,8,Ink.HONEY,-c.clock*5)
			c.icon("fire",p,s.radius*2.7,Ink.WHITE,s.vel.angle()+PI/2)
			continue
		if s.kind=="wave":
			c.ellipse(p+Vector2(0,s.radius-2),s.radius*1.75,5,Color("fc4d58c9"))
			if g.world==4:
				c.sprite("dangers",10,p-Vector2(0,s.radius*0.22),s.radius*3.1,Ink.WHITE,false,0,Vector2(-signf(s.vel.x),1))
				continue
		var spin:=s.vel.angle()+PI if g.world==3 else c.clock*(3 if g.world!=7 else 8)
		c.draw_circle(p,s.radius*1.17,Color("ff38558e"),false,2.4,true)
		c.sprite("dangers",g.world,p,s.radius*2.49,Ink.WHITE,false,spin)

func _area(c:Ink,s:Shot,r:Rect2) -> void:
	var center:=r.get_center()
	var vertical:=r.size.x<r.size.y
	var base:=Vector2(center.x,r.end.y)
	var col:Color=DANGER[g.world]
	if s.wait:
		var marker:=base-Vector2(0,minf(r.size.y-18,124)) if vertical else center
		var urgency:=1-clampf(s.wait/40.0,0,1)
		c.draw_rect(r,Color(1,0.18,0.09,0.09+0.12*urgency))
		c.draw_rect(r,Color("ff785cac"),false,2.1,true)
		if vertical:
			c.ellipse(base,r.size.x*0.62,10,Color("df174ba4"))
			c.ellipse(base,r.size.x*0.57*urgency,6,Ink.HONEY)
			for j in 3:
				var p:=base-Vector2(0,fposmod(24*j+c.clock*90,80))
				c.line_strip([p+Vector2(-8,8),p,p+Vector2(8,8)],Color("ffebc5bc"),2.6)
		c.draw_circle(marker,16+3*sin(c.clock*22),Color("8b213bc9"),true,-1,true)
		c.txt("!",marker,25,Ink.MILK,true,2,Color("b21b39"))
	elif vertical:
		# The telegraph and the strike use exactly the same collision rectangle.
		var reach:=minf(r.size.y,r.size.x*2.3)
		var shake:=sin(c.clock*34+center.x)
		c.glow(center,r.size.x*0.94,Color(col,0.76),r.size.y/r.size.x)
		c.rounded(r,Color(col,0.3),9,Color(col,0.67),2)
		if g.world in [6,9]:
			for i in 3:
				var strip:=Rect2(r.position+Vector2(3*shake*(-1 if i%2 else 1),r.size.y*i/3.0),Vector2(r.size.x,r.size.y/3.0+2))
				c.paint("dangers",PILLARS[g.world],strip)
		else:
			c.paint("dangers",PILLARS[g.world],r.grow(2))
		c.glow(base,r.size.x*1.4,Color(col,0.81),0.23)
		for j in 5:
			var q:=base+Vector2((j-2)*r.size.x*0.26,-fposmod(c.clock*199+j*57,reach))
			c.starlet(q,4.0+1.6*shake,Ink.MILK,c.clock+j)
	else:
		c.rounded(r,Color("ff4274c7"),8)
		c.rounded(r.grow(-6),Color("fff7c3ee"),8)
		c.glow(center,s.area.x*0.97,Color("ff9454b4"),s.area.y/s.area.x)

class_name Encounter
extends RefCounted

var g: Tour
var palette: Array[Color]

func _init(game: Tour) -> void:
	g=game
	palette = Atlas.palette(g.world)

func inhabitants(c: Ink,o: Vector2,view: Vector2) -> void:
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
		if foe.telegraph:
			c.glow(at-Vector2(0,29),78,Color("ff4637a2"))
			c.txt("!",at-Vector2(0,89+wave*6),36,Ink.HONEY,true,6)
		c.sprite(atlas,n,at-Vector2(0,bounce),67 if hover else 63,color,true,wave*(0.09 if hover else 0.058),scale)
		if foe.hp>1:
			c.draw_circle(at-Vector2(0,72),4,Ink.RED)
			c.draw_circle(at-Vector2(10,72),4,Ink.RED)

func guardian(c: Ink,o: Vector2) -> void:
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
			c.sprite(art,frame,p,232*k,Color(1,1,1,k),true,b.tail*0.06)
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
	c.sprite(art,frame,p-Vector2(0,absf(hop)),size,blend,true,b.tilt,squeeze)
	if not b.active:
		return
	var seal:=b.weak()-o
	var color:=Ink.HONEY if b.open else Color("72dffa")
	c.glow(seal,98,Color(color,0.84))
	c.draw_circle(seal,34,Color(Ink.NAVY,0.81),true,-1,true)
	for j in 3:
		var start:=c.clock*2+j*TAU/3
		c.draw_arc(seal,32,start,start+1.79,19,color,4,true)
	if b.open:
		c.icon("star",seal,48+6*sin(8*c.clock),Ink.WHITE,0.1*sin(c.clock))
	else:
		c.icon("shield",seal,46)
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
			if s.wait>0:
				c.draw_rect(r,Color(1,0.23,0.17,0.28+0.1*sin(c.clock*23)))
				c.draw_rect(r,Color("ff7e58"),3)
				c.txt("!",p,30,Ink.WHITE,true,4)
			else:
				c.rounded(r,Color("ff4274c7"),8)
				var core:=r.grow(-6)
				c.rounded(core,Color("fff7c3ee"),8)
				c.glow(p,s.area.x*0.97,Color("ff9454b4"),s.area.y/s.area.x)
			continue
		if p.x< -72 or p.x>view.x+72:
			continue
		var color:=Color("ff9c2c") if s.ally else palette[5]
		if s.wait>0:
			var foot:=Vector2(p.x,s.floor_y-o.y)
			c.txt("!",foot-Vector2(0,33),34,Ink.HONEY,true,5)
			c.draw_line(foot,p,Color(1,0.17,0.17,0.44),5,true)
		var dir:=s.vel.normalized()
		for j in 4:
			c.draw_circle(p-dir*j*8,s.radius*(1.0-j*0.14),Color(color,0.57-j*0.12),true,-1,true)
		c.glow(p,s.radius*4.9,Color(color,0.77))
		var frame:=4 if s.ally else g.world+10
		if s.kind=="wave":
			c.draw_arc(p,s.radius*1.43,PI,TAU,14,Ink.HONEY,7,true)
		if s.kind in ["frost","hail","storm","eclipse","needles"]:
			frame=1
		c.sprite("treasures",frame,p,s.radius*2.7,Ink.WHITE,false,s.vel.angle()+PI/2 if s.ally else c.clock*5)

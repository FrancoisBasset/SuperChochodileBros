class_name Lustre
extends RefCounted

## Reflections stay in screen space as the bubble grows. Light, water
## and the winding rainbow edge are all drawn into the same gameplay pass.
const SKY:=Color("33cbff")
const PEARL:=Color("f7feff")
const TIDE:=Color("6351d1")
const RAINBOW:=[Color("f790ff"),Color("ff90b5"),Color("ffdf70"),Color("92ffb2"),Color("89ffff"),Color("73beff"),Color("9d86ff")]

static func bead(c:Ink,p:Vector2,r:float,a:=1.0,details:=true)->void:
	var t:=c.clock
	if r<1.6:return
	var steps:=24 if r<27 else 44
	c.draw_circle(p,r+1.5,Color(Regalia.ABYSS,a*.36),true,-1,true)
	c.draw_circle(p,r,Color(SKY,a*.31),true,-1,true)
	c.draw_arc(p,r*.75,0,PI,steps,Color(TIDE,.32*a),r*.46,true)
	c.draw_arc(p,r*.82,3.2,6.11,steps,Color(Regalia.POOL,.44*a),r*.32,true)
	c.draw_arc(p,r,0,TAU,steps,Color(PEARL,a*.95),maxf(1.48,r*.05),true)
	if details:
		for i in RAINBOW.size():
			var d:=TAU/RAINBOW.size()
			var th:=i*d+.72*t
			c.draw_arc(p,r*.89,th,th+d+.03,10,Color(RAINBOW[i],a*.78),r*.12,true)
		c.ellipse(p+Vector2(.16,.71)*r,r*.38,r*.116,Color("ff96ef",a*.78),-.19)
		c.ellipse(p+Vector2(.5,.46)*r,r*.27,r*.12,Color(PEARL,a*.82),-.73)
		c.ellipse(p+Vector2(-.18,-.36)*r,r*.63,r*.29,Color(PEARL,a*.31),-.31)
		c.draw_arc(p,r*.67,3.73,5.08,18,Color(PEARL,a*.93),r*.106,true)
		c.draw_arc(p,r*.73,.47,1.9,17,Color(PEARL,a*.68),r*.045,true)
		c.ellipse(p+Vector2(.47,-.51)*r,r*.095,r*.18,Color(PEARL,a*.94),-.66)
	c.ellipse(p+Vector2(-.46,-.52)*r,r*.236,r*.143,Color(PEARL,a*.99),-.62)
	c.draw_circle(p+Vector2(-.61,-.21)*r,r*.107,Color(PEARL,a),true,-1,true)

static func draw(c:Ink,g:Tour,o:Vector2,low:bool,projection:bool)->void:
	var h:=g.hero
	var t:=c.clock
	var m:=g.foam
	var foot:=h.pos-o
	if h.suds:
		var col:=.46 if h.suds>120 else (.33+.23*sin(g.time*.17))
		c.glow(foot-Vector2(0,36),77,Color("61f8ff",col))
		if not projection:bead(c,foot-Vector2(0,72),15,.93,false)
		if not low:
			for i in 5:
				var age:=fposmod(i*.24+g.t*.018,1.0)
				var u:=foot-Vector2(h.face*(23+i*3.4),99*age+9)-h.vel*.07*age
				bead(c,u+Vector2(11*sin(t*4+i),0),3.7+.61*i,(1-age)*.93,false)
		if h.ground and h.ground.link=="marina" and h.ground.phase:
			var dir:=signi(h.ground.phase)
			var pos:=Vector2(h.ground.rect.get_center().x-o.x,foot.y+31)
			for side in [-1,1]:
				for i in 2:
					var v:=pos+Vector2(47*side+dir*(14*i-6+3*sin(t*6)),0)
					var arrow:=[v+Vector2(-4*dir,-7),v+Vector2(4*dir,0),v+Vector2(-4*dir,7)]
					c.line_strip(arrow,Regalia.ABYSS,8)
					c.line_strip(arrow,Ink.HONEY if absi(h.ground.phase)>1 else PEARL,4)
		if h.charge>7 and m.ready(h):
			var dest:=m.aim(h,g.stage)-o+Vector2(0,43)
			var start:=foot+Vector2(41*h.face,-36)
			var power:=float(h.charge)/Runner.CHARGE_TICKS
			var hot:=power>=1
			if (dest.x-foot.x)*h.face>41:
				for i in 6:
					var f:=fposmod((i+t*2.7)/6,1)
					var tip:=start.lerp(dest,f)-Vector2(0,36*sin(f*PI))
					c.draw_circle(tip,3+f,Color(PEARL,power*(1-f)),true,-1,true)
				c.draw_dashed_line(dest+Vector2(-51,-43),dest+Vector2(51,-43),Color(Ink.HONEY if hot else PEARL,power),4,11,true,true)
				bead(c,dest,41*power,.51*power,false)
	if m.ttl:
		var phase:=Foam.DURATION-m.ttl
		var expand:=minf(phase*.08,1.0)
		var center:=m.spot-o+Vector2(0,36)
		var r:=(47.5+2*sin(4*t)+13*sin(expand*PI))*expand
		var strength:=1.0 if m.ttl>48 else .67+.31*cos(.36*g.t)
		var at:=center.lerp(foot+Vector2(41*h.face,-38),pow(1-expand,2))
		c.glow(at,104*expand,Color(Regalia.POOL,.58*strength))
		for s:int in [-1,1]:
			var edge:=at+Vector2(r*s,6*sin(t*6+s*2))
			bead(c,edge,16*expand,strength,false)
			bead(c,edge+Vector2(-s*5,25),10*expand,strength,false)
		bead(c,at,r,strength,not low)
		if phase>=12:
			c.draw_arc(center+Vector2(0,126),168,-1.96,-1.18,26,Color(TIDE,.73*strength),11,true)
			c.draw_arc(center+Vector2(0,126),168,-1.96,-1.18,26,Color(PEARL,.99*strength),6,true)
			for i in 2:
				var v:=at+Vector2(0,15*i-12-4*cos(t*5))
				var arrow:=[v+Vector2(-13,6),v-Vector2(0,6),v+Vector2(13,6)]
				c.line_strip(arrow,Color(TIDE,strength),9)
				c.line_strip(arrow,Color(PEARL,strength),4.4)
			var a:=.82*cos(t*2.8)-1.4
			c.starlet(at+Vector2.from_angle(a)*r,9,Color(PEARL,strength),t)

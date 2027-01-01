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
		if foe.chill:
			var hit:=foe.rect()
			var middle:=hit.get_center()-o
			var pulse:=foe.chill>36 or foe.chill%9>=4
			var ice:=Color("82ecff") if pulse else Ink.HONEY
			c.glow(middle,92,Color(ice,.59))
			var width:=hit.size.x/2+9
			c.draw_arc(middle,width+6,-PI*.5,TAU*minf(1,foe.chill/144.0)-PI*.5,31,ice,3,true)
			for j in 3:
				c.starlet(middle+Vector2.from_angle(phase*.26+TAU*j/3)*width,6,Ink.WHITE,phase*.24)
			if not volume:c.pill(middle,hit.size+Vector2(12,9),Color(ice,.56),14)
		if foe.kind=="chomper":
			if not volume:
				c.draw_circle(at-Vector2(0,32),34,Color("ff6431"),true,-1,true)
				c.ellipse(at-Vector2(0,28),31,12,Ink.NAVY)
			if foe.chill:
				var p:=at-Vector2(0,100+sin(phase)*5)
				var q:=PackedVector2Array([p+Vector2(-13,9),p,p+Vector2(13,9)])
				c.draw_polyline(q,Ink.NAVY,9,true)
				c.draw_polyline(q,Ink.WHITE,5,true)
			elif foe.telegraph and not foe.hit:
				c.glow(at-Vector2(0,29),81,Color("ff665863"))
			continue
		if foe.kind=="lancer":
			_lancer(c,foe,at,o,volume)
			continue
		if foe.kind=="beat":
			var contact:=at-Vector2(0,42-foe.squash*34)
			if not volume:
				c.draw_circle(at-Vector2(0,16),25,Color("0db7b3"),true,-1,true)
				c.draw_line(contact-Vector2(44,0),contact+Vector2(44,0),Ink.HONEY,12,true)
			if foe.hit or (foe.channel and not foe.strummed):
				c.glow(contact,73,Color("69ffd47e"))
			for j in 2:
				var tip:=contact+Vector2(0,-37+9*j-4*sin(phase))
				var arrow:=PackedVector2Array([tip+Vector2(-10,6),tip,tip+Vector2(10,6)])
				c.draw_polyline(arrow,Color("184d69"),8,true)
				c.draw_polyline(arrow,Color("6dffdb") if j else Ink.WHITE,4,true)
			continue
		if foe.kind=="roller":
			c.shadow(at,33)
			if not volume:
				c.draw_circle(at-Vector2(0,24),23,Color("d36bea"),true,-1,true)
			if not foe.rolling and not foe.returning:
				var p:=at-Vector2(0,79+sin(phase)*3)
				var d:=signf(foe.pos.x-g.hero.pos.x)
				for s in [0,1]:
					var q:=p+Vector2(s*11*d,0)
					var a:=PackedVector2Array([q+Vector2(-6*d,9),q+Vector2(2*d,0),q+Vector2(-6*d,-9)])
					c.draw_polyline(a,Ink.NAVY,9,true)
					c.draw_polyline(a,Ink.HONEY,5,true)
			continue
		if g.in_room() and foe.channel==g.sanctuary.channel:
			var p:=at-Vector2(0,(142 if foe.telegraph else 109)+4*sin(phase))
			var chevrons:=PackedVector2Array([p+Vector2(-11,-9),p,p+Vector2(11,-9)])
			c.draw_polyline(chevrons,Ink.NAVY,9,true)
			c.draw_polyline(chevrons,Ink.HONEY,5,true)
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
		if foe.counter>0:
			var src:=at-Vector2(0,49)
			var radius:=1-foe.counter/32.0
			c.draw_dashed_line(src,src+foe.lock*318,Color("f2355db4"),3.6,12)
			c.glow(src,79*radius,Color("ff2b388c"))
			c.draw_arc(src,36-20*radius,0,TAU,33,Color("ffe173"),4.3,true)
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

func guardian(c: Ink,o: Vector2,volume:=false,eco:=false) -> void:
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
			_finale(c,b,p-Vector2(0,144),k)
		return
	var center:=p-Vector2(0,102)
	var accent := palette[5]
	if b.transition>0:
		var r:=float(b.transition)/67
		c.glow(center,335,Color(accent,0.72))
		c.draw_arc(center,100+(1-r)*327,0,TAU,73,Color(1,1,1,r),8,true)
	if b.active and not b.transition and b.timer>=1 and b.timer<36:
		_windup(c,b,o)
	c.shadow(Vector2(p.x,b.floor_y-o.y),159,0.71)
	var blend:=Color(1.38,1.12,1.02) if b.stagger>4 else Ink.WHITE
	var size:=244.0 if g.world<9 else 258.0+b.phase*27
	var squeeze:=Vector2(-b.facing*(1-b.pulse),1+b.pulse)
	var hop := sin(c.clock*4.6)*(7 if g.world in [0,1,3,4,6,9] else 2)
	if not volume:c.sprite(art,frame,p-Vector2(0,absf(hop)),size,blend,true,b.tilt,squeeze)
	if not b.active:
		return
	if b.aligning():
		Arena.asterism(c,b,o,eco)
		return
	if b.ward:_ritual(c,b,o)
	var seal:=b.weak()-o
	var color:=(Color("ff9865") if b.tough() else Ink.HONEY) if b.open else Color("72dffa")
	c.glow(seal,85,Color(color,0.64))
	c.draw_circle(seal,b.weak_radius(),Color(Ink.DARK,0.83),true,-1,true)
	if b.open:
		c.icon("star",seal,43+4*sin(8*c.clock),Ink.WHITE,0.1*sin(c.clock))
	else:
		c.icon("lock" if b.locked() else "shield",seal,46)
		if b.seal_time>0 and not b.transition:
			c.draw_arc(seal,42,-PI/2,-PI/2+TAU*(1-float(b.seal_time)/b.opening_tick()),38,Ink.HONEY,4,true)
	if b.timer>0 and b.timer<36 and not b.transition:
		if b.action in ["stomp","pounce","dash","roller","crater","vortex"]:
			var marked:=Vector2(b.aimed.x,b.floor_y)-o
			c.ellipse(marked,79,16,Color("fa665aae"))
			c.txt("!",marked-Vector2(0,26),34,Color.WHITE,true,4,Ink.RED)

func _ritual(c:Ink,b:Guardian,o:Vector2)->void:
	var w:=b.ward
	var right:=b.weak()-o
	if w.burst:
		var t:=1-w.burst/35.0
		var point:=(w.last-o).lerp(right,t)
		point.y-=99*sin(t*PI)
		if w.reflected:
			for j in range(6,0,-1):
				var u:=maxf(0,t-j*0.024)
				var tail:=(w.last-o).lerp(right,u)-Vector2(0,99*sin(u*PI))
				c.draw_circle(tail,22-2*j,Color(Ink.MINT,0.64-0.09*j),true,-1,true)
			_meteor(c,point)
		else:
			c.glow(point,75,Color("ffd851f0"))
			c.starlet(point,20+6*sin(PI*t),Ink.MILK,1.36*t)
	if not w.kind:return
	var spot:=w.at-o
	var at:=w.focus()-o
	var tint:=Color("ffe077")
	var time:=w.beat/60.0
	if w.kind=="return":
		var charge:=clampf((w.beat%108)/29.0,0.0,1.0)
		if charge<1:
			c.glow(spot,81*charge,Color("82ffecda"))
			c.draw_arc(spot,27*charge,0,TAU,33,Ink.MILK,4,true)
		return
	if w.kind=="lens":
		c.draw_dashed_line(spot-Vector2(0,41),at+Vector2(0,38),Color("bcf5ffbd"),3.6,12)
		for i in 3:
			var p:=spot-Vector2(0,56+fposmod(time*81+38*i,111))
			Glyph.draw(c,"up",p,18,Ink.MINT)
	elif w.kind=="bud":
		var top:=Vector2(w.center.x+w.route[w.index][1]-o.x,b.floor_y-o.y-313)
		var prev:=top
		var leaf:=Color("45c785")
		for i in range(1,13):
			var t:=i/12.0
			var p:=top.lerp(at,t)
			p.x+=14*sin(PI*t)
			if p.distance_to(at)<34:break
			c.draw_line(prev,p,Ink.NAVY,9,true)
			c.draw_line(prev,p,leaf,5.5,true)
			if i in [3,7]:
				c.ellipse(p+Vector2(9,0),15,7,leaf,0.51)
				c.ellipse(p+Vector2(-12,10),14,6,leaf,-0.41)
			prev=p
		c.ellipse(top,28,8,Ink.NAVY)
		c.ellipse(top,26,6,leaf)
	elif w.kind=="fuse" and w.age%243>113:
		c.draw_dashed_line(w.lava.position-o-Vector2(0,99-w.lava.size.y),Vector2(w.lava.end.x-o.x,b.floor_y-99-o.y),Color("ff693ab5"),2.8,20)
		for j in 17:
			var heat:=Vector2(right.x-777+j*56,b.floor_y-o.y)
			heat.y-=fposmod(time*88+j*73,88)
			c.starlet(heat,5.53,Ink.HONEY,-0.2)
	# A broken golden arc links the actual mechanism to its padlock. The
	# head travels from the goal to the seal to indicate which is the source.
	var control:=at.lerp(right,0.55)-Vector2(0,136)
	for i in 26:
		var t:float=fposmod(i*0.039+time*0.234,1)
		var p:=at.lerp(control,t).lerp(control.lerp(right,t),t)
		if p.distance_to(at)<66 or p.distance_to(right)<38:continue
		c.draw_circle(p,3.6,Color("33164883"),true,-1,true)
		c.draw_circle(p,2.4,tint,true,-1,true)
	var cursor:=spot-Vector2(0,84+6*sin(time*8))
	if w.kind=="cap":cursor.y+=41
	if w.kind=="bud":cursor.y-=11
	if w.kind=="fuse" and w.lava.has_area():cursor.y-=78
	for j in 2:
		var p:=cursor-Vector2(0,j*15)
		var v:=[p+Vector2(-12,-7),p+Vector2(0,2),p+Vector2(12,-7)]
		c.line_strip(v,Ink.NAVY,10)
		c.line_strip(v,tint if not j else Ink.WHITE,5)
	if w.kind in ["lens","bud","cage"]:c.icon("fire",cursor-Vector2(0,43),39)
	if w.kind in ["wind","pearl"]:
		for j in 2:
			var positive:=g.hero.pos.x<w.at.x
			var pos:=spot+Vector2((j-0.5)*22+sin(time*7)*4,0)
			Glyph.draw(c,"right" if positive else "left",pos,37,Ink.NAVY)
			Glyph.draw(c,"right" if positive else "left",pos,29,Ink.WHITE)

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
		if s.cold:color=Regalia.POOL
		if s.wait>0:
			var foot:=Vector2(p.x,s.floor_y-o.y)
			c.txt("!",foot-Vector2(0,33),34,Ink.HONEY,true,5)
			c.draw_dashed_line(foot,p,Color(1,0.17,0.17,0.56),3,9)
		var dir:=s.vel.normalized()
		if not s.wait:
			for j in 4:
				c.draw_circle(p-dir*j*8,s.radius*(1.0-j*0.14),Color(color,0.57-j*0.12),true,-1,true)
		c.glow(p,s.radius*4.5,Color(color,0.65))
		if s.cold:
			c.draw_circle(p,s.radius*.86,Regalia.ABYSS,true,-1,true)
			Regalia.flake(c,p,s.radius*1.45,Ink.WHITE,c.clock*4)
			continue
		if s.ally:
			if s.power>1:
				c.glow(p,97,Color("ffb11a98"))
				for k in 5:c.starlet(p+Vector2.from_angle(k*TAU/5+c.clock*8)*31,8,Ink.HONEY,-c.clock*5)
			if c.art.sheet.clips.has("flame"):
				c.sprite(c.art.sheet.atlas,c.art.pose("flame",s.age),p-dir*s.radius*.25,s.radius*2.94,Ink.WHITE,false,s.vel.angle())
			else:c.icon("fire",p,s.radius*2.7,Ink.WHITE,s.vel.angle()+PI/2)
			continue
		if s.kind=="meteorite":
			_meteor(c,p)
			continue
		if s.kind=="return":
			c.draw_circle(p,15,Color("a9113a"),true,-1,true)
			c.draw_circle(p,11,Ink.RED,true,-1,true)
			c.draw_circle(p,7,Ink.MILK,true,-1,true)
			c.draw_arc(p,18,s.vel.angle()-1,s.vel.angle()+1,13,Ink.HONEY,3.8,true)
			continue
		if s.kind=="wave":
			c.ellipse(p+Vector2(0,s.radius-2),s.radius*1.75,5,Color("fc4d58c9"))
			if g.world==4:
				c.sprite("dangers",10,p-Vector2(0,s.radius*0.22),s.radius*3.1,Ink.WHITE,false,0,Vector2(-signf(s.vel.x),1))
				continue
		var spin:=s.vel.angle()+PI if g.world==3 else c.clock*(3 if g.world!=7 else 8)
		c.draw_circle(p,s.radius*1.17,Color("ff38558e"),false,2.4,true)
		c.sprite("dangers",g.world,p,s.radius*2.49,Ink.WHITE,false,spin)
		# A leading highlight on each round shot marks a returnable bolt.
		if not s.wait and g.boss and g.boss.active and s.radius<29:
			var angle:=s.vel.angle()
			c.draw_arc(p,s.radius*1.21,angle-0.98,angle+0.98,13,Color("321736dd"),4.6,true)
			c.draw_arc(p,s.radius*1.21,angle-0.98,angle+0.98,13,Color("fff3dc"),2.2,true)
			if g.hero.dash:
				c.draw_circle(p,s.radius*1.27,Ink.MINT,false,3,true)

func _meteor(c:Ink,p:Vector2)->void:
	c.glow(p,97,Color("90efffe0"))
	c.draw_circle(p,24,Ink.NAVY,true,-1,true)
	c.draw_circle(p,21,Ink.MILK,true,-1,true)
	c.draw_circle(p,15,Ink.MINT,true,-1,true)
	c.starlet(p,24,Ink.WHITE,c.clock*3)
	c.draw_arc(p,33,c.clock*6,c.clock*6+5.33,26,Ink.WHITE,3.8,true)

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

func _windup(c:Ink,b:Guardian,o:Vector2)->void:
	var t:=b.timer/36.0
	var p:=b.pos-o+Vector2(52*b.facing,-94)
	var accent:Color=DANGER[g.world].lightened(0.25)
	c.glow(p,35+54*t,Color(accent,0.59))
	for i in 7:
		var dir:=Vector2.from_angle(i*TAU/7+1.26*t)
		var pin:=p+dir*(126-97*t)
		c.draw_line(pin,pin+dir*(7+18*t),Color("2b174e98"),4,true)
		c.draw_line(pin,pin+dir*(7+18*t),accent,2,true)
		c.starlet(pin,5+t*4,Ink.MILK,t*3)

## Keep the outline readable over a volley but leave any approaching shots
## visible at the centre, where both collision tests take place.
func outline(c:Ink,o:Vector2)->void:
	var b:=g.boss
	if not b or not b.active or b.dead or b.transition or b.aligning():return
	var p:=b.weak()-o
	var r:=b.weak_radius()+2.1
	var angle:=g.t*0.031
	var color:=Color("82efff") if not b.open else (Color("ff742a") if b.tough() else Color("ffcf15"))
	for j in 3:
		var a:=angle+TAU*j/3
		c.draw_arc(p,r,a,a+1.82,18,Ink.DARK,7.2,true)
		c.draw_arc(p,r,a,a+1.82,18,color,4.71,true)
		c.draw_arc(p,r-1.6,a,a+1.82,18,Color(Ink.MILK,0.89),1.85,true)
		if b.open:c.starlet(p+Vector2.from_angle(a)*r,5.6,Ink.WHITE,angle)
	if b.tough():
		var marker:=p+Vector2(27,-28)
		c.draw_circle(marker,16,Color("512043"),true,-1,true)
		c.icon("fire",marker,31)

func _finale(c:Ink,b:Guardian,mid:Vector2,k:float)->void:
	var size:float=(1.0-k)*338
	var count:=10 if b.world==9 else 7
	for i in count:
		var a:=i*TAU/count+(1.0-k)*2.1
		var p:=mid+Vector2.from_angle(a)*size
		var color:=Atlas.palette(i)[5] if b.world==9 else palette[5]
		c.draw_line(mid.lerp(p,0.72),p,Color(color,0.5*k),4*k,true)
		c.starlet(p,22*k,Color(color,k),a)
		if b.world==9:c.sprite("treasures",10+i,p,51*sqrt(k),Color(1,1,1,minf(1,2*k)),false,a)


func arena(c:Ink,o:Vector2,extent:Vector2,eco:bool)->void:
	var b:=g.boss
	var light:=maxf(0,1.0-b.tail/92.0) if b.dead else minf(1,b.age/36.0)
	if light<=0.01:return
	var center:=b.pos-o-Vector2(0,127)
	var current:=b.phase
	var pulse:=sin(b.transition/67.0*PI)
	var sky:=Rect2(Vector2.ZERO,extent)
	var ambient:=palette[5]
	if g.world==9:ambient=[Color("fad658"),Color("53edff"),Color("ff4141")][current]
	if b.aligning():ambient=Arena.tint(b)
	var alpha:=light*(0.14+current*0.063+0.12*pulse)
	c.draw_rect(sky,Color("22113d",alpha))
	c.draw_texture_rect(c.art.edge,sky,false,Color(ambient,0.13*light))
	var radius:=187+28*current+24*sin(g.t*0.016)
	var intensity:float=light*(0.43+0.26*pulse)
	c.glow(center,radius*1.72,Color(ambient,intensity))
	if g.world!=9:
		if eco or not b.transition:return
		for i in 12:
			var a:=TAU*i/12+c.clock
			var p:=center+Vector2.from_angle(a)*radius
			c.starlet(p,19*pulse,Color(ambient,0.78*pulse),a)
		return
	# On the last stage, a different constellation comes alive in every form.
	var angle:=c.clock*(current+1)*0.14
	var line:=Color(ambient,0.57*intensity)
	c.draw_circle(center,radius*0.91,Color("261346",0.76*intensity),true,-1,true)
	c.draw_circle(center,radius*0.93,line,false,3,true)
	c.draw_circle(center,radius*0.98,line,false,1.6,true)
	for j in 10:
		var a:=j*TAU/10+angle
		var point:=center+Vector2.from_angle(a)*radius
		var next:=center+Vector2.from_angle(a+3*TAU/10)*radius
		c.draw_line(point,next,line,2.1,true)
		c.starlet(point,7+current*2,Color(ambient,0.67*light),a*2)
		if eco:continue
		c.draw_arc(center,radius*1.04,a,a+0.36,17,Color(ambient,intensity),3.4,true)
		var spell:=Vector2.from_angle(a)
		var arc:=Vector2.from_angle(a*2.7)
		var ray:=point+spell*(45+151*pulse)
		c.triangle(point+arc*9,point-arc*9,ray,Color(ambient,intensity*0.33))
		if b.transition:c.sprite("treasures",10+j,ray,44,Color(1,1,1,pulse))

func _lancer(c:Ink,foe:Critter,p:Vector2,o:Vector2,volume:bool)->void:
	c.shadow(p,59)
	if not volume:
		c.sprite("fauna_"+ArtBank.family(g.world),g.world%5*3,p,70,Ink.WHITE,true,0,Vector2(-foe.face,1))
		if foe.braced:
			var guard:=p+Vector2(33*foe.face,-32)
			c.draw_circle(guard,24,Ink.HONEY,true,-1,true)
			c.draw_circle(guard,19,Color("3463cd"),true,-1,true)
			Glyph.draw(c,"up",guard,19,Ink.HONEY)
	if foe.telegraph:
		var dir:=foe.face
		var goal:=Vector2(foe.endpoint-o.x,p.y-4)
		var from:=p+Vector2(38*dir,-4)
		var full:=1.0-(foe.rush-60)/47.0
		c.draw_dashed_line(from,goal,Color("782545af"),9,14)
		c.draw_dashed_line(from,goal,Color("ff6c38"),5,14)
		c.draw_line(from,from.lerp(goal,full),Ink.HONEY,3,true)
		var at:=goal-Vector2(0,17)
		var tri:=PackedVector2Array([at+Vector2(-7*dir,-9),at,at+Vector2(-7*dir,7)])
		c.draw_polyline(tri,Ink.NAVY,9,true)
		c.draw_polyline(tri,Ink.HONEY,4,true)
		var a:=p-Vector2(0,102+3*sin(g.t*.28))
		c.glow(a,45,Color("ff4459d7"))
		c.txt("!",a,39,Ink.HONEY,true,6)
	elif foe.rush:
		for i in 4:
			var a:=p+Vector2(-foe.face*(33+i*7),-16-i*10)
			c.draw_line(a,a-Vector2(foe.face*(13+i*11),0),Color("ffffffbe"),3,true)
	elif foe.rest or foe.crack:
		for i in 3:
			var a:=i*TAU/3+c.clock*4.68
			var at:=p+Vector2(cos(a)*29,-95+sin(a)*6)
			c.starlet(at,8,Ink.HONEY,c.clock*3)
	elif foe.channel:
		var a:=p-Vector2(0,111+4*sin(g.t*.11))
		c.draw_circle(a,15,Ink.NAVY,true,-1,true)
		c.icon("key",a,31)

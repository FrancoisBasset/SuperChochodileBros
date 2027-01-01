class_name Interactions
extends RefCounted

const HARDWARE := {"portal":4,"warp":5,"sign":6,"checkpoint":7,"lever":8,"torch":9,"socket":10,"orb":11,"plate":12,"gong":15}
const SIZES := {"portal":107,"warp":96,"sign":64,"checkpoint":133,"lever":68,"torch":58,"socket":72,"orb":55,"plate":69,"gong":61}
const NAMES := {"lever":"ACTION","socket":"ACTION","orb":"ACTION","portal":"ACTION","warp":"ACTION","plate":"BAS","torch":"FEU","gong":"BAS","switch":"ACTION","rune":"ACTION"}
const KEEP := ["lever","socket","torch","plate","gong","rune","target"]
var known:={}
var g: Tour
var has_volume:=false
var low:=false
var accent: Color

func _init(game: Tour) -> void:
	g = game
	accent = Atlas.palette(g.world)[5]

func draw_fields(c: Ink,o: Vector2,view: Vector2,front: bool) -> void:
	var visible_rect := Rect2(o,view).grow(90)
	for index in g.data.fields.size():
		var f:Dictionary=g.data.fields[index]
		if f.type=="hunt":continue
		if f.type in ["airway","archway"]:
			if not front and visible_rect.intersects(Fields.bounds(f,g.t)):
				_airway(c,o,f,index)
			continue
		if f.type=="icicle":
			if not front and g.drops.get(index,0)!=-1 and f.x>o.x-105 and f.x<o.x+view.x+105:
				var age:=g.t-int(g.drops.get(index,g.t+1))
				var r:=Fields.frost_tip(f,age)
				r.position-=o
				var foot:=Vector2(r.get_center().x,f.y+f.h+f.get("dy",248)-o.y)
				if not has_volume:
					c.triangle(r.position,r.position+Vector2(r.size.x,0),Vector2(r.get_center().x,r.end.y),Ink.SKY)
				if age>=0:
					c.draw_dashed_line(Vector2(foot.x,r.end.y),foot,Color("ef7596c9"),3,10)
					c.ellipse(foot,r.size.x*0.71,10,Color("ed346eab"))
					c.txt("!",foot-Vector2(0,51+6*sin(0.31*age)),34,Ink.HONEY,true,6)
			continue
		if f.type=="press" and not front and Route.box(f).intersects(visible_rect) and not g.switches.has(f.get("link","")):
			var h:=Fields.bounds(f,g.t)
			h.position-=o
			_press(c,h,Vector2(h.get_center().x,f.y+f.h-o.y),Fields.phase(f,g.t))
			continue
		var b := g.lava_rect(index) if f.type=="eruption" else Fields.bounds(f,g.t)
		if f.type=="lotus":
			if not front and b.intersects(visible_rect):_lotus(c,f,index,b.get_center()-o)
			continue
		if not b.intersects(visible_rect) or g.switches.has(f.get("link","")):
			continue
		var foreground: bool = f.type in ["mist","veil","water","current","lagoon","frost","bubbles","cross"]
		if foreground != front:
			continue
		b.position -= o
		var p := b.get_center()
		var t:=c.clock
		match f.type:
			"boulder","press":
				continue
			"rail":
				for y in [b.position.y,b.end.y]:
					if not has_volume:c.draw_line(Vector2(b.position.x,y),Vector2(b.end.x,y),Color("354975"),16,true)
					for j in range(0,int(b.size.x),117):
						var q:=Vector2(b.position.x+fposmod(j+t*81,b.size.x),y-6)
						c.line_strip([q+Vector2(-6,-6),q,q+Vector2(-6,6)],Ink.MILK,3.8)
				for x in [b.position.x,b.end.x]:
					for y in [b.position.y,b.end.y]:
						c.draw_circle(Vector2(x,y),18,Ink.NAVY,true,-1,true)
						c.draw_circle(Vector2(x,y),13,Ink.MINT,true,-1,true)
						c.starlet(Vector2(x,y),9,Ink.WHITE,t)
			"bubbles","cross":
				_stream(c,b,f.type=="bubbles",f.get("force",-1))
			"water","current","lagoon":
				_water(c,b,int(f.get("force",0)),o)
			"swing":
				_swing(c,Fields.pivot(f)-o,Fields.swing_end(f,g.t)-o)
			"vine":
				_vine(c,b)
			"wind","well":
				_wind(c,b,f.get("a",0)==1,signf(f.get("force",1)))
			"mist","veil":
				var amount := clampf((p.distance_to(g.hero.center()-o)-38)/132,0.06,0.96)
				for i in 4:
					var v := p+Vector2(43*sin(t+i*1.7),19*cos(t*0.83+2*i))
					c.glow(v,b.size.x*0.72,Color("d4fbff",amount),0.72)
				var cover := 1 if f.type=="veil" else 2
				c.sprite("garden_"+ArtBank.family(g.world),g.world%5*3+cover,Vector2(p.x,b.end.y),b.size.x*1.15,Color(0.82,0.94,1,amount),true)
				c.starlet(p+Vector2(30,-24+sin(c.clock*2)*5),4+absf(sin(t))*7,Color(1,1,1,amount))
			"planet":
				var r:=b.size.x*0.5
				if not has_volume:c.draw_circle(p,r,Color("8246be"),true,-1,true)
				c.draw_arc(p,r+1.5,0,TAU,79,Color("acfbffd2"),3.6,true)
				for k in 6:
					var alpha:=k*PI/3.0+t*0.26
					c.draw_arc(p,r+6,alpha,alpha+0.27,11,Color("62ffe193"),4.6,true)
					c.starlet(p+Vector2.from_angle(alpha+0.27)*(r+6),6,Ink.WHITE,alpha)
			"nebula":
				c.rounded(b,Color("83c3ff17"),36)
				for j in range(0,int(b.size.x),133):
					var q:=b.position+Vector2(j+54,b.size.y*0.5)
					var r:=b.size.y*(0.296+sin(j*3.1+t*0.6)*0.18)
					c.glow(q,r,Color("5640d955"),1.4)
					for k in 5:
						c.starlet(q+Vector2(cos(j+k*6.92+t)*65,r*cos(j+4.2*k)),5+2*cos(k+t*3),Ink.MILK,t*0.57)
				for xx in [b.position.x,b.end.x]:
					c.draw_dashed_line(Vector2(xx,b.position.y),Vector2(xx,b.end.y),Color("8affffae"),3,14)
			"gravity","frost":
				var color:=Color("c08bff") if f.type=="gravity" else Color("83ddff")
				c.draw_rect(b,Color(color,0.14))
				for i in range(0,int(b.size.x),61):
					var a:=b.position+Vector2(i+22, fposmod((i*17)-(t*34),b.size.y))
					c.starlet(a,8,Color(color.lightened(0.4),0.83),0.28*t)
				c.draw_line(b.position,Vector2(b.position.x,b.end.y),Color(color,0.58),3)
				c.draw_line(b.end,Vector2(b.end.x,b.position.y),Color(color,0.58),3)
			"chain":
				var reach:=Fields.arm(f,g.t)
				var end:=p+reach
				if has_volume:
					c.glow(end,62,Color("ff513a8e"))
					c.starlet(p,8.5,Ink.MILK,g.t*0.04)
					continue
				c.draw_line(p,end,Color("762141"),f.w,true)
				c.draw_line(p,end,Color("ff7429"),f.w*0.57,true)
				var beads:=maxi(1,roundi(reach.length()/f.w))
				for i in range(1,beads+1):
					var q:=p+reach*float(i)/beads
					c.draw_circle(q,0.53*f.w,Color("d02a3a"),true,-1,true)
					c.draw_circle(q,0.384*f.w,Color("ffb32a"),true,-1,true)
					c.draw_circle(q-Vector2(0,4),0.234*f.w,Color("fffc94"),true,-1,true)
				c.glow(end,62,Color("ff513a8e"))
				c.draw_circle(p,20,Ink.NAVY,true,-1,true)
				c.draw_circle(p,14,Ink.HONEY,true,-1,true)
				c.starlet(p,12,Ink.MILK,g.t*0.04)
			"spark":
				var radius:=b.size.x*0.5
				c.rounded(b,Color("ec235898"),radius)
				var a:=Vector2(p.x,b.position.y)
				var n:=ceili(b.size.y/28)
				for i in n:
					var v:=Vector2(p.x+sin(t*22+i*3.54)*radius*0.67,b.position.y+b.size.y*(i+1.0)/n)
					c.draw_line(a,v,Color("fa3958"),10,true)
					c.draw_line(a,v,Color("fff2e0"),4,true)
					a=v
				for y in [b.position.y,b.end.y]:
					c.draw_circle(Vector2(p.x,y),radius+5,Ink.NAVY,true,-1,true)
					c.draw_circle(Vector2(p.x,y),radius,Ink.RED,true,-1,true)
					c.starlet(Vector2(p.x,y),radius*0.73,Ink.MILK,t)
			"tide","eruption":
				_lava(c,b)
			"vent":
				var up:=cos(Fields.phase(f,g.t)*TAU)>=0
				if up:_wind(c,b,false,-1)
				else:c.draw_rect(b,Color("c4e7fc23"))
				c.pill(Vector2(p.x,b.end.y),Vector2(b.size.x,16),Ink.NAVY,7)
				c.pill(Vector2(p.x,b.end.y),Vector2(b.size.x*absf(cos(Fields.phase(f,g.t)*TAU)),10),Ink.MINT if up else Ink.HONEY,6)
			"saw":
				if not has_volume:c.sprite("mechanisms",14,p,b.size.x+8,Color.WHITE,false,t*6)
				c.glow(p,b.size.x*0.57,Color("ff2f473c"))
			"thorn","spikes":
				if not has_volume:_spikes(c,b,f.type=="thorn")
			"lava":
				_lava(c,b)
			"steam","storm","geyser","meteor","laser","jet":
				_timed(c,f,b)

func _lotus(c:Ink,f:Dictionary,i:int,p:Vector2)->void:
	var v:=Fields.petals(f,g.t)
	var r:float=f.w*0.5
	if not has_volume:
		c.draw_circle(p,r,Color("dc5c95"),true,-1,true)
		var d:=v.normalized()
		c.triangle(p+d*r*1.61,p+d*r+d.orthogonal()*26,p+d*r-d.orthogonal()*26,Ink.HONEY)
	var active:=g.hero.bud==i
	var transfer:bool=f.get("link","")!="" and g.switches.has(f.link)
	var tint:=Ink.MINT if transfer else Ink.HONEY
	if not active:
		c.glow(p,r*0.97,Color(tint,0.87))
		c.starlet(p,19,tint,c.clock)
		if transfer:Glyph.draw(c,"check",p,31,Ink.MILK)
		return
	c.glow(p,r*1.37,Color(tint,0.5))
	for j in 3:
		var a:=c.clock*4.3+TAU*j/3
		c.draw_arc(p,r*1.18,a,a+1.6,17,Ink.MILK,3.8,true)
	for j in range(10,Runner.FLIGHT+1,2):
		var at:=Fields.arc(p,v,j)
		var radius:=5.6 if j<28 else 3.9
		c.draw_circle(at,radius+1.8,Color(Ink.NAVY,0.77),true,-1,true)
		c.draw_circle(at,radius,tint if (g.t/4-j/2)%4 else Ink.WHITE,true,-1,true)

func _press(c:Ink,h:Rect2,foot:Vector2,phase:float)->void:
	var head:=Vector2(foot.x,h.end.y)
	var danger:=phase>=0.33 and phase<0.76
	var color:=Color("ff2f48") if danger else Color("21ebcc")
	if not has_volume:c.rounded(h,Color("3c4664"),11)
	c.pill(foot,Vector2(h.size.x,11),Ink.NAVY,6)
	c.pill(foot,Vector2(h.size.x*0.91,6),color,4)
	if danger:
		c.glow(head,color.a*h.size.x,Color(color,0.44))
		if foot.y>head.y+50:
			for i in 3:
				var p:=foot-Vector2(0,30+26*i+cos(c.clock*21)*7)
				c.line_strip([p+Vector2(-17,-10),p,p+Vector2(17,-10)],color,6)

func _lava(c:Ink,b:Rect2) -> void:
	var p:=b.get_center()
	var t:=c.clock
	var heat:=sin(t*3.4+p.x)
	var region:=b.grow_individual(6,5+heat*2,6,19)
	if not has_volume:c.paint("dangers",19,region)
	var count:=ceili(b.size.x/215.0)
	var span:=b.size.x/count
	for i in count:
		var shine:=b.position+Vector2((i+0.5)*span,3)
		c.glow(shine,span*1.36,Color("ff3a1780"),0.62)
		c.glow(shine,span*0.92,Color("ffb43795"),0.24)
	for j in count*(2 if low else 6):
		var amount:=fposmod(j*0.71+t*(0.6+0.13*(j%3)),1)
		var point:=b.position+Vector2(5+fposmod(37*j+t*3+sin(t*1.6+j)*7,maxf(1,b.size.x-10)),9-amount*48)
		c.ellipse(point,3.8-amount*2.1,4.4-amount,Color("ffda63",1-amount))

func _water(c:Ink,b:Rect2,flow:int,_o:Vector2)->void:
	b.size.y=maxf(20,b.size.y-32)
	if not has_volume:
		c.rounded(b,Color("1181ce56"),22)
		c.draw_line(b.position,b.position+Vector2(b.size.x,0),Color("caffffbc"),6.0,true)
	for j in range(ceili(b.size.x/(57 if low else 38))):
		var v:=fposmod(j*71-c.clock*(41+j%5*9),b.size.y)
		var d:=Vector2(fposmod(j*123+c.clock*flow+9*sin(c.clock+j*1.3),b.size.x),v)
		var p:=b.position+d
		var tint:=Color("e6ffff",0.86*sin(v/b.size.y*PI))
		var radius:=2.8+j%6
		c.draw_arc(p,radius,0,TAU,13,tint,1.8,true)
		c.draw_circle(p-Vector2(1,1)*radius*0.44,1.57,tint)
		if flow and j%5==1:
			var dir:=signf(flow)
			c.line_strip([p+Vector2(0,-11),p+Vector2(14*dir,0),p+Vector2(0,11)],tint,4)

func _stream(c:Ink,b:Rect2,rise:bool,velocity:float)->void:
	var time:=c.clock
	var color:=Color("82ffea") if rise else Color("b497fa")
	c.rounded(b,Color(color,0.27),29)
	var length:=b.size.y if rise else b.size.x
	var span:=b.size.x if rise else b.size.y
	var flow:=Vector2.UP if rise else Vector2.RIGHT*signf(velocity)
	var origin:=b.get_center()-flow*(length-34)*0.5
	for i in range(3 if rise else 4):
		var side:=flow.orthogonal()*(span*0.21*(i-1.5))
		for p in range(3):
			var alpha:=fposmod(time*(1.71 if rise else 1.24)+i*0.721+p/3.0,1.0)
			var at:=origin+side+flow*(length-34)*alpha
			var tint:=Color(Ink.MILK,sin(alpha*PI))
			if i==1 or (not rise and i==2):
				c.line_strip([at+flow.orthogonal()*11,at+flow*13,at-flow.orthogonal()*11],tint,5.2)
			else:
				var radius:=7.4+sin(i+p+time)*2.2
				c.draw_arc(at,radius,0,TAU,15,tint,2.1,true)
				c.draw_circle(at-Vector2(2.6,3),2.27,tint,true,-1,true)

func _swing(c:Ink,p:Vector2,q:Vector2)->void:
	var v:=q-p
	var n:=v.orthogonal().normalized()
	c.draw_line(p,q,Color("193b42"),17,true)
	c.draw_line(p,q,Color("54913a"),12,true)
	c.draw_line(p+n*3,q+n*3,Color("ceef49"),4,true)
	for j in 6:
		var at:=p+v*((j+1.0)/8.0)
		var d:=n*(1 if j%2==0 else -1)
		c.ellipse(at+d*16,22,10,Color("176253"),d.angle()+0.52)
		c.ellipse(at+d*16-Vector2(0,4),22,8,Color("8ac530"),d.angle()+0.52)
		c.ellipse(at+d*16-Vector2(1,6),17,3,Ink.MINT,d.angle()+0.52)
	c.draw_circle(p,26,Color("1a4540"),true,-1,true)
	for j in 6:
		var ray:=Vector2.from_angle(j*PI/3+v.angle())
		c.ellipse(p+ray*19,23,13,Color("66d647"),ray.angle())
	c.glow(q,78,Color("fff99893"))
	for center in [p,q]:
		c.draw_circle(center,23,Ink.NAVY,true,-1,true)
		c.draw_circle(center,19,Color("f6840b"),true,-1,true)
		c.draw_circle(center-Vector2(0,3),17,Ink.HONEY,true,-1,true)
		c.draw_circle(center-Vector2(0,3),11,Color("734a24"),true,-1,true)
		c.draw_circle(center-Vector2(6,16),4,Ink.MILK,true,-1,true)

func _vine(c: Ink,b: Rect2) -> void:
	var x:=b.get_center().x
	var branches:=PackedVector2Array()
	for i in range(0,int(b.size.y),6):
		var p:=Vector2(x+sin(i*0.048+c.clock)*6,b.position.y+i)
		branches.append(p)
		if i%30==0:
			var side:=1 if i%60==0 else -1
			c.ellipse(p+Vector2(18*side,-6),17,8,Color("256442"),side*-0.41)
			c.ellipse(p+Vector2(17*side,-9),16,7,Color("8fd94c"),side*-0.37)
	c.draw_polyline(branches,Color("154433"),17,true)
	c.draw_polyline(branches,Color("70b940"),11,true)
	c.draw_polyline(branches,Color("d3f061"),3,true)

func _wind(c: Ink,b: Rect2,horizontal: bool,dir: float) -> void:
	c.glow(b.get_center(),b.size.x*0.71,Color("90fffa70"),b.size.y/b.size.x)
	for i in 13:
		var width:=b.size.x if horizontal else b.size.y
		var height:=b.size.y if horizontal else b.size.x
		var a:=fposmod(101*i+c.clock*191*dir,width)
		var d:=fposmod(47*i+14*sin(c.clock*3+i),height)
		var p:=b.position+(Vector2(a,d) if horizontal else Vector2(d,a))
		var v:=Vector2(dir,0) if horizontal else Vector2(0,dir)
		var color:=Color(1,1,1,sin(a*PI/width)*0.92)
		c.draw_line(p,p-v*36,color,3,true)
		c.line_strip([p-v*8+v.orthogonal()*7,p,p-v*8-v.orthogonal()*7],color,3)
	if not horizontal:
		c.glow(Vector2(b.get_center().x,b.end.y),132,Color("82ffea93"),0.62)

func _spikes(c: Ink,b: Rect2,organic: bool) -> void:
	var n:=ceilf(b.size.x/31.0)
	var w:=b.size.x/n
	c.rounded(Rect2(b.position+Vector2(0,b.size.y-11),Vector2(b.size.x,14)),Color("402143"),5)
	for i in int(n):
		var a:=b.position+Vector2(w*i,b.size.y-6)
		var h: float =b.size.y+(4*sin(c.clock*4+i) if organic else 0)
		var top:=a+Vector2(w*0.53,-h)
		c.triangle(a,top,a+Vector2(w,0),Color("422346"))
		c.triangle(a+Vector2(3,-2),top+Vector2(0,5),a+Vector2(w-3,-2),Color("ea497f") if organic else Color("acbcdb"))
		c.triangle(a+Vector2(4,-3),top+Vector2(0,5),a+Vector2(w*0.47,-3),Color("ffb849") if organic else Ink.WHITE)

func _timed(c: Ink,f: Dictionary,b: Rect2) -> void:
	var active:=Fields.active(f,g.t)
	var warn:=Fields.warning(f,g.t)
	var color:=Color("ff5f55") if f.type not in ["storm","steam"] else Color("89edff")
	var base:=Vector2(b.get_center().x,b.end.y)
	if f.type=="meteor":
		base.y = f.y + f.get("travel",400) + (b.position.y-Fields.bounds(f,g.t).position.y) + b.size.y
	var w:=b.size.x
	c.pill(base,Vector2(w+14,18),Ink.NAVY,7,color,3)
	c.pill(base,Vector2((w-3)*Fields.phase(f,g.t),7),color,4)
	if not active:
		if warn:
			c.draw_rect(Rect2(Vector2(b.position.x,b.position.y),Vector2(w,base.y-b.position.y)),Color(color,0.22))
			c.txt("!",base-Vector2(0,40+sin(c.clock*24)*4),41,Ink.HONEY,true,7,Ink.DARK)
		return
	if f.type=="meteor":
		c.sprite("dangers",8,b.get_center(),b.size.x*1.15,Color.WHITE,false,c.clock*3)
		c.glow(b.get_center(),72,Color(color,0.54))
		return
	if f.type=="laser":
		c.pill(b.get_center(),b.size,color,10)
		c.pill(b.get_center(),b.size-Vector2(7,12),Ink.WHITE,5)
		c.glow(b.get_center(),w,Color(color,0.4),0.36)
		return
	if f.type in ["storm","geyser","jet"]:
		var id:=15 if f.type=="storm" else (17 if g.world==8 else 10)
		c.glow(b.get_center(),w,Color(color,0.55),b.size.y/w)
		c.paint("dangers",id,b.grow(2*sin(c.clock*24)))
		return
	c.rounded(b,Color(color,0.48),11)
	var pieces := floori(b.size.x/14)
	for j in pieces:
		var h:=b.size.y*(0.78+0.22*sin(c.clock*24+j))
		var x:=(j+0.5)*w/pieces
		c.pill(base+Vector2(x-w/2,-h*0.5),Vector2(15,h),Color(color,0.85),7)
		c.pill(base+Vector2(x-w/2,-h*0.38),Vector2(5,h*0.71),Color("fff5d6a5"),4)

func draw_objects(c: Ink,o: Vector2,view: Vector2,volume:=false) -> void:
	var window := Rect2(o,view).grow(178)
	_boulders(c,o,volume)
	for q:Pursuit in g.hunts:
		if not q.t or q.off:continue
		var point:=q.bite()-o
		if q.pause:
			for i in 4:
				var rot:=c.clock*9.0+i*TAU/4
				c.starlet(point+Vector2(81*cos(rot),-152+15*sin(rot)),15+4*sin(rot),Ink.HONEY,rot)
		var edge:=q.nose.x-o.x
		if edge<83:
			var at:=Vector2(55,clampf(point.y,120,view.y*.54))
			var alpha:=1.0-smoothstep(0,83,edge)
			c.pill(at,Vector2(67,50),Color(Ink.NAVY,alpha*.8),19,Color(Ink.MILK,alpha),2)
			c.txt("»",at+Vector2(5*sin(c.clock*13),-4),49,Color(Ink.HONEY,alpha))
	if g.in_room() and g.sanctuary.run:_azure(c,o,window)
	var first:=g.stage.start-o
	var last:=g.stage.goal-o
	if not volume and window.has_point(g.stage.start):
		c.sprite("mechanisms",6,first-Vector2(102,0),64,Ink.WHITE,true)
	if window.has_point(g.stage.goal):
		c.shadow(last,101)
		c.glow(last-Vector2(0,90),169,Color("fff17b71"))
		if volume:
			var center:=last-Vector2(0,92)
			for k in 3:
				var a:=k*TAU/3+c.clock*1.71
				c.draw_arc(center,43+sin(a)*2,a,a+1.12,21,Color("fff3a3cb"),2.8,true)
				c.starlet(center+Vector2.from_angle(a)*43,6.6,Ink.WHITE,c.clock)
		else:
			c.sprite("mechanisms",4,last+Vector2(0,2),182,Ink.WHITE,true)
			c.icon("star",last+Vector2(0,-80+sin(c.clock*3)*6),62,Ink.WHITE,sin(c.clock)*0.15)
		for j in 9:
			c.starlet(last+Vector2(76*cos(c.clock+j*7.7),-fposmod(c.clock*38+j*59,196)),6)
	for i in g.data.items.size():
		var item: Dictionary = g.data.items[i]
		var at:=Route.point(item)
		if not window.has_point(at):
			continue
		var p:=at-o
		var k: String = item.type
		if k=="warp" and g.sanctuary and g.sanctuary.run and item.get("link","")==g.sanctuary.channel:
			if g.blaze:continue
			var cold:=g.hidden(item)
			var label:=p-Vector2(0,119 if not cold else 66)
			if not cold:
				c.glow(p-Vector2(0,22),130,Color("3affee90"))
				_portal(c,"portal",p-Vector2(0,9),i)
			c.pill(label,Vector2(179,33),Color("0c2343df"),16,Ink.MINT,2)
			c.txt("Passage azur" if not cold else "3 étoiles requises",label,18,Ink.MINT)
			continue
		var taken := g.taken.has(i)
		if taken and k not in KEEP:
			continue
		var sway:=sin(c.clock*3.2+at.x*0.012)
		if k in ["armadillo","bubble","snowdrop"]:
			var wet:=k=="bubble"
			var left:=g.hero.rime if k=="snowdrop" else (g.hero.suds if wet else g.hero.shell)
			if left>60:
				c.draw_arc(p,28,0,TAU,33,Color("3efcf08b"),2,true)
				c.starlet(p,8,Ink.MINT)
			else:
				c.glow(p,97,Color("6cebff96") if wet else Color("7dffba86"))
				if not volume:
					if wet:Lustre.bead(c,p,36)
					elif k=="snowdrop":Regalia.flake(c,p,35)
					else:c.icon("shield",p,53)
				for j in 3:
					var a:=c.clock*2.2+j*TAU/3
					c.starlet(p+Vector2.from_angle(a)*45,4.7+sin(a),Ink.MILK,a)
			continue
		if k=="wisp":
			if g.sanctuary:_wisp(c,p,item,volume)
			continue
		if k=="star" and g.sealed_star(item):
			c.glow(p,63,Color("ffdb4082"))
			c.draw_arc(p,39,0,TAU,33,Ink.NAVY,6,true)
			c.draw_arc(p,39,0,TAU,33,Ink.HONEY,3,true)
			c.icon("lock",p+Vector2(0,-38),30)
			continue
		if k in ["secret","life"] and g.locked(item):
			c.glow(p,64,Color("be73ff6c"))
			if k=="life":
				c.icon(k,p,44,Color("a7aad867"))
				c.icon("lock",p+Vector2(14,12),29)
			else:
				c.sprite("treasures",g.world+10,p,48,Color("bfb2ee98"))
				c.icon("lock",p+Vector2(1,-38),30)
			continue
		if volume and k in ["sign","checkpoint","portal","warp"]:
			_portal(c,k,p,i)
		elif k in HARDWARE:
			_machine(c,k,p,i,taken,sway)
		elif k in ["rune","switch"]:
			var on:=taken or g.switches.has(item.link)
			var color:=Ink.MINT if on else Ink.HONEY
			c.sprite("mechanisms",10,p+Vector2(0,44),58)
			c.draw_circle(p-Vector2(0,16),26,Ink.NAVY,true,-1,true)
			c.draw_arc(p-Vector2(0,16),24,0,TAU,39,color,4,true)
			if k=="rune":
				c.txt(str(int(item.value)),p-Vector2(0,16),30,color)
			else:
				var ticks := maxi(0,int(g.timed.get(item.link,0))-g.t)
				c.txt(str(ceili(ticks/60.0)) if ticks else "!",p-Vector2(0,16),27,color)
		elif k=="feather" and not g.hero.feather:
			if not volume:c.ellipse(p,12,26,Ink.MINT,0.57)
			c.glow(p,64,Color("53fcffd0"))
			for j in 8:c.starlet(p+Vector2.from_angle(0.79*j+sway)*41,6,Ink.WHITE)
		elif k=="mirror":
			var a:=Vector2(24,-24 if item.get("a",1)>=0 else 24)
			c.glow(p,64,Color("d9b2ffaa"))
			c.draw_circle(p,32,Color("352056c5"),true,-1,true)
			c.draw_arc(p,30,0,TAU,33,Color("e498ff"),3,true)
			c.draw_line(p-a,p+a,Color("ac65ff"),14,true)
			c.draw_line(p-a,p+a,Ink.MILK,6,true)
			for s in [-1,1]:
				c.draw_circle(p+a*s,9,Ink.NAVY,true,-1,true)
				c.draw_circle(p+a*s,6,Ink.HONEY,true,-1,true)
			c.starlet(p+a*sway*0.7,8,Ink.WHITE,c.clock*0.8)
		elif k=="target":
			var hit:=Route.bullseye(item,g.t)-o if not taken else p
			if p.distance_to(hit)>7:
				c.draw_line(p,hit,Color("44283a"),9,true)
				c.draw_line(p,hit,Ink.HONEY,5,true)
			if not volume or taken:
				for j in 4:
					var colors:=[Ink.NAVY,Ink.RED,Ink.WHITE,Ink.RED]
					c.draw_circle(hit,35-j*8,colors[j] if not taken else [Ink.NAVY,Ink.MINT,Ink.WHITE,Ink.MINT][j],true,-1,true)
			if not taken:c.glow(hit,63,Color("fb6c3e55"))
			else:c.starlet(hit,9,Ink.WHITE)
		elif k=="ring":
			if not volume:c.draw_arc(p,40,0,TAU,32,Ink.MINT,8,true)
			if int(g.rings.get(i,0))<=g.t:
				c.glow(p,64,Color("61fff655"))
				for j in [-1,1]:
					c.line_strip([p+Vector2(-7+j*7,-10),p+Vector2(3+j*7,0),p+Vector2(-7+j*7,10)],Color("efffff"),4.56)
			else:
				c.draw_arc(p,41,0,TAU,37,Color("7eeefe98"),2.4,true)
		elif volume and k in ["coin","shard"]:
			if known and not known.has(i):
				var tint:=Color("8affff") if k=="shard" else Color("fff597")
				var pos:=p+Vector2(0,3*sway)
				var radius:=22.0+1.4*cos(c.clock*3.1)
				c.glow(pos,radius*1.76,Color(tint,.34))
				for k2 in 3:
					var a:=TAU*k2/3+c.clock*1.47
					c.draw_arc(pos,radius,a,a+1.35,12,Color(tint,.90),2.3,true)
			var spark:=cos(6.7*c.clock+at.x*0.011)
			if spark>0.8:
				c.starlet(p+Vector2(-9,-12),31*(spark-0.8),Color("fffede"),c.clock)
		elif k=="coin":
			c.glow(p,28,Color("ffe23b78"))
			c.sprite("treasures",0,p+Vector2(0,3*sway),32,Ink.WHITE,false,0,Vector2(0.80+0.20*cos(3*c.clock+at.x*0.004),1))
		elif k=="flower" and not volume:
			c.sprite("garden_"+ArtBank.family(g.world),g.world%5*3+2,p+Vector2(0,18),68,Ink.WHITE,true,sway*0.092)
		elif k=="star" or k=="secret":
			var q:=p+Vector2(0,5*sway)
			c.glow(q,70+6*sway,Color("ffe03864" if k=="star" else "9feedab3"))
			if k=="star" and volume:
				for j in 3:
					var spin:=c.clock*1.91+j*2.094
					c.starlet(q+Vector2.from_angle(spin)*(31+6*sway),5+sin(c.clock*7+j)*2,Ink.MILK,spin*2)
			else:
				c.sprite("treasures",2 if k=="star" else g.world+10,q,56 if k=="star" else 51,Ink.WHITE,false,sway*0.115)
			c.starlet(q+Vector2(-19,-18),5.6+4.4*cos(6*c.clock))
		elif k in Ink.TYPE:
			var size := 34 if k=="shard" else 47
			c.glow(p,45,Color("beffef94"))
			c.icon(k,p+Vector2(0,5*sway),size,Ink.WHITE,sway*0.09)
		if not taken and k in NAMES and p.distance_to(g.hero.center()-o)<284 and g.near!=i:
			var pos:=p-Vector2(0,98 if k in ["portal","warp"] else 75)
			c.pill(pos,Vector2(78,26),Color(Ink.DARK,0.8),11)
			c.txt(NAMES[k],pos,14,Ink.MILK,false)

func _wisp(c:Ink,p:Vector2,item:Dictionary,volume:bool)->void:
	var hall:=g.sanctuary
	if hall.solved or hall.progress>=int(item.value):return
	var next_in_line:=int(item.value)==hall.progress+1
	if not volume:c.icon("star",p,48,Ink.MINT)
	var here:=p-Vector2(0,58)
	var tint:=Ink.MINT if next_in_line else Color("c2cdf3")
	if next_in_line:
		c.glow(p,85,Color("5afebe77"))
		var t:=c.clock*2.7
		for j in 3:
			c.starlet(p+Vector2.from_angle(t+j*TAU/3)*36,5,Ink.WHITE,c.clock*3)
	c.draw_circle(here,18,Ink.NAVY,true,-1,true)
	c.draw_arc(here,17,0,TAU,33,tint,3,true)
	c.txt(str(int(item.value)),here,19,tint)

func _boulders(c:Ink,o:Vector2,volume:bool)->void:
	for index in g.chases:
		var f:Dictionary=g.data.fields[index]
		var age:int=g.t-g.chases[index]
		var at:=Fields.stone(f,age)
		if at.x>f.x+f.w+f.h:continue
		at-=o
		if not volume:
			c.draw_circle(at,f.h/2.0,Color("854c48"),true,-1,true)
			c.starlet(at,f.h*0.4,Ink.HONEY,age*0.12)
		var d:=at.x+o.x-g.hero.pos.x
		if age<=f.get("travel",29) or (d<0 and d> -405):
			c.glow(at,f.h*0.77,Color("ff680e58"))
			c.txt("!",at-Vector2(0,f.h*0.5+28+5*sin(age*0.41)),46,Ink.HONEY,true,7,Ink.DARK)

func _machine(c: Ink,k: String,p: Vector2,i: int,on: bool,sway: float) -> void:
	var size: float = SIZES[k]
	var base := p
	base.y += 39
	match k:
		"checkpoint":
			base = p
			on = g.flag==i
			c.shadow(p,65)
		"warp","portal":
			base.y+=6
			c.glow(p,93,Color("7841efa1" if k=="warp" else "48e4ffbd"))
		"plate":
			base.y -= 31
			size *= 0.79 if on else 1.0
		"gong":
			base.y -= 13
		"orb":
			base.y -= 11+4*sway
			c.glow(p,65,Color("51fbffb0"))
		"socket":
			if on:
				c.sprite("mechanisms",11,p-Vector2(0,28),50)
		"torch":
			if on:
				c.glow(p-Vector2(0,31),71,Color("ff812aaf"))
				c.icon("fire",p-Vector2(0,32),48+sway*5)
	var tint:=Color("b9ebee") if on else Ink.WHITE
	if k=="checkpoint":
		tint = Color.WHITE if on else Color("a6c1e9")
	if k=="lever" and on:
		c.sprite("mechanisms",8,base,size,tint,true,0,Vector2(-1,1))
	else:
		c.sprite("mechanisms",HARDWARE[k],base,size,tint,true,sway*0.043 if k=="checkpoint" else 0)
	if on and k not in ["torch","plate","socket"]:
		c.starlet(base-Vector2(0,size+9),10,Ink.MINT,c.clock)

func _portal(c:Ink,key:String,p:Vector2,index:int)->void:
	match key:
		"sign":
			c.shadow(p+Vector2(0,33),31,.26)
		"checkpoint":
			c.shadow(p,49,.33)
			if index!=g.flag:return
			c.glow(p-Vector2(0,128),47,Color("5afeb395"))
			c.starlet(p-Vector2(0,128),8+sin(c.clock*3.1)*3,Ink.WHITE,c.clock)
		_:
			var center:=p-Vector2(0,10)
			var color:=Color("d36cff") if key=="warp" else Color("4de6ff")
			c.glow(center,71,Color(color,.43))
			if g.hero.warp>0:color=Ink.WHITE
			for i in 4:
				var a:=i*1.57-c.clock*2.81
				var radius:=14+i*4
				c.draw_arc(center,radius,a,a+1.16,15,Color(color,.74),3.7,true)
				c.starlet(center+Vector2.from_angle(a)*radius,6,Ink.MILK,c.clock*3)
			c.starlet(center,7+2*sin(3*c.clock),Ink.WHITE,c.clock)

func _airway(c:Ink,o:Vector2,f:Dictionary,index:int)->void:
	var b:=Fields.bounds(f,g.t)
	b.position-=o
	var p:=b.get_center()
	if f.type=="airway":
		if not has_volume:c.draw_rect(b,Color("53def533"))
		var at:=c.get_viewport_rect().size
		var x0:=maxf(b.position.x,-35)
		var x1:=minf(b.end.x,at.x+35)
		var step:=233.0 if low else 161.0
		for y in [b.position.y+24.0,b.end.y-24.0]:
			var pos:=Vector2(x0+fposmod(b.position.x-x0+65*c.clock,step),y)
			while pos.x<=x1:
				var mag:=5.8+1.6*sin(c.clock*3.7+.02*pos.x)
				c.line_strip([pos+Vector2(-mag,-mag),pos,pos+Vector2(-mag,mag)],Color("17518e50"),5.9)
				c.line_strip([pos+Vector2(-mag,-mag),pos,pos+Vector2(-mag,mag)],Color("cafffb95"),3.6)
				pos.x+=step
		return
	if not has_volume:
		c.rounded(b,Color("3dc8e037"),6,Ink.MINT,3)
		c.icon("compass",p,32)
	if not g.switches.has("flight#%d"%index):
		c.glow(p,64,Color("5afaff8a"))
		for i in range(-2,3):
			if i:
				c.draw_circle(p+Vector2(i*21.0,4*sin(i+c.clock*3)),3.3,Ink.MILK,true,-1,true)
	for tip in [b.position.y,b.end.y]:
		var end:=Vector2(p.x,tip)
		c.glow(end,48,Color("ff4a7677"))
		if not has_volume:c.draw_line(end-Vector2(24,0),end+Vector2(24,0),Ink.RED,11)

func _azure(c:Ink,o:Vector2,window:Rect2)->void:
	var hall:=g.sanctuary
	for i in hall.run.pads.size():
		var deck:=g.stage.all[hall.run.pads[i]]
		var center:=Vector2(deck.rect.get_center().x,deck.rect.position.y)
		if not window.has_point(center):continue
		var p:=center-o
		if i<hall.done:
			c.draw_arc(p+Vector2(0,17),13,0,TAU,19,Ink.NAVY,6,true)
			c.draw_arc(p+Vector2(0,17),12,0,TAU,19,Ink.MINT,3,true)
			Glyph.draw(c,"check",p+Vector2(0,17),19,Ink.MINT)
			continue
		var now:=i==hall.done
		var color:=Ink.HONEY if now else Ink.SKY
		var at:=p-Vector2(0,52 if now else 38)
		if now:
			at.y+=4*sin(c.clock*5.9)
			c.glow(at,83,Color("48efffbb"))
			c.triangle(at+Vector2(-9,18),at+Vector2(0,30),at+Vector2(9,18),color)
		var r:=21 if now else 15
		c.draw_circle(at,r,Ink.NAVY,true,-1,true)
		c.draw_arc(at,r,0,TAU,28,color,3,true)
		c.txt(str(i+1),at,25 if now else 20,color)
	if window.has_point(hall.prize):
		var p:=hall.prize-o
		if hall.done==hall.total:
			c.glow(p,155,Color("65fffbd6"))
			_portal(c,"portal",p+Vector2(0,10),-1)
		else:c.icon("lock",p,47)
		c.pill(p-Vector2(0,111),Vector2(141,37),Ink.DARK,16,Ink.MINT,2)
		c.txt("Vers le "+Atlas.label(hall.to),p-Vector2(0,111),21,Ink.MINT)

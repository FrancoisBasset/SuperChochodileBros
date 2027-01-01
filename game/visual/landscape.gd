class_name Landscape
extends RefCounted

const CAP := [0.34,0.40,0.21,0.14,0.26,0.22,0.2,0.14,0.15,0.16]
const BLOCKS := {"crate":0,"glass":1,"melt":2,"stone":3,"crust":1}
var world: int
var colors: Array[Color]
var garden: String
var joined := []
var stage: Terrain
var decor := []
var known:={}
var low := false

func _init(terrain: Terrain) -> void:
	world = terrain.world
	stage = terrain
	colors = Atlas.palette(world)
	garden = "garden_"+ArtBank.family(world)
	# Adjacent pieces of land share a top. Each keeps its own gameplay geometry.
	var spans: Array[Rect2] = []
	for s in terrain.all:
		if s.kind=="land":
			if spans and is_equal_approx(spans.back().end.x,s.rect.position.x) and spans.back().position.y == s.rect.position.y:
				spans[-1].size.x += s.rect.size.x
			else:
				spans.append(s.rect)
	for rect in spans:
		while rect.size.x>968:
			var width := minf(748,rect.size.x-319)
			joined.append(Rect2(rect.position,Vector2(width,rect.size.y)))
			rect.position.x += width
			rect.size.x -= width
		joined.append(rect)
	var rng := RandomNumberGenerator.new()
	rng.seed = int(stage.goal.x*933+world*41)
	for r: Rect2 in joined:
		var x := r.position.x + rng.randf_range(49,109)
		while x<r.end.x-44:
			var kind := rng.randi_range(0,2)
			if x<485 and x>45:kind=2
			var size := [rng.randf_range(143,244),rng.randf_range(86,149),rng.randf_range(55,96)]
			if r.size.x<300:kind=2
			decor.append([Vector2(x,r.position.y),kind,size[kind],rng.randf_range(0,TAU)])
			x+=rng.randf_range(183,352)
	decor.append([Vector2(25,stage.start.y),0,291.0,0.0])

func draw(c: Ink,offset: Vector2,view: Vector2,g: Tour,volume:=false) -> void:
	var window := Rect2(offset,view).grow(210)
	for shrub in ([] if volume else decor):
		if window.has_point(shrub[0]) and (not low or shrub[1]!=2):
			var p: Vector2 = shrub[0]-offset-Vector2(0,7)
			c.sprite(garden,(world%5)*3+int(shrub[1]),p,shrub[2],Color("f5f5ff"),true,0.021*sin(c.clock*1.85+shrub[3]))
	for r: Rect2 in ([] if volume else joined):
		if not window.intersects(r):
			continue
		var rect := Rect2(r.position-offset,r.size)
		_slab(c,rect,world,clampf(r.size.x*0.27,93,163),Color.WHITE,true)
	for s in stage.all:
		if s.kind=="land" and s.link=="mine" and volume:
			var step:=s.rect.size.x/maxi(1,roundi(s.rect.size.x/240))
			var left:=s.rect.position.x-offset.x+.5*step
			var y:=s.rect.position.y-offset.y-clampf(s.phase,148,540)*.635
			while left<s.rect.end.x-offset.x:
				if left> -135 and left<view.x+135 and y> -135 and y<view.y+135:
					c.glow(Vector2(left,y),96,Color("ffb76265"))
				left+=step*2
		if s.kind in ["land","constellation"] or not window.intersects(s.rect):
			continue
		if g.boss and g.boss.aligning() and s in g.boss.sky.old:continue
		var box := s.rect
		box.position -= offset
		if s.kind == "gate":
			_gate(c,s,box,g,volume)
			continue
		if s.broken:
			continue
		var x := box.get_center().x
		var y := box.position.y
		var w := box.size.x
		if s.kind=="slope":
			if not volume:
				var p:=box.position
				var q:=p+Vector2(w,s.rise)
				c.draw_colored_polygon(PackedVector2Array([p,q,q+Vector2(0,box.size.y),p+Vector2(0,box.size.y)]),colors[4])
				c.draw_line(p,q,colors[1],20,true)
			continue
		if s.kind=="rusk":
			if not s.enabled:continue
			if not volume:c.rounded(box,Ink.HONEY if s.phase and not s.used else Ink.MINT,8,Ink.NAVY,4)
			var p:=Vector2(x,y+21)
			if s.phase and not s.used:
				c.glow(p,97,Color("ffe45168"))
				for side:int in [-1,1]:
					c.starlet(p+Vector2(side*w*.36,-18+6*sin(5*c.clock)),7+3*sin(c.clock*7),Ink.MILK,c.clock)
			if s.used and g.t-s.bump<31:
				var age:=smoothstep(0,31,g.t-s.bump)
				c.draw_arc(p,20+113*age,0,TAU,33,Color(Ink.HONEY,1-age),5.0,true)
			continue
		if s.kind=="shale":
			if not volume:c.rounded(box,Regalia.SEA,4,Ink.NAVY,4)
			var radius:=54+6*sin(3*c.clock)
			c.glow(box.get_center(),radius,Color(Regalia.TEAL,.38))
			continue
		if s.kind in ["wall","amber","cache"]:
			if not volume:
				c.rounded(box,{"wall":Ink.MINT,"cache":Ink.HONEY,"amber":Ink.RED}[s.kind],5,Ink.NAVY,3)
				c.txt({"wall":"↑","cache":"•","amber":"◆"}[s.kind],box.get_center(),24,Ink.NAVY)
			if s.kind=="cache" and not s.used:
				var mark:=box.get_center()
				if s.link in ["shield","heart"]:c.icon(s.link,mark,28)
				else:
					c.starlet(mark,12+sin(5*c.clock)*2,Ink.MILK,c.clock*0.17)
					if known and not known.has(s.id+Album.CACHE):
						for k in 3:
							var a:=TAU*k/3+c.clock*1.47
							c.draw_arc(mark,minf(box.size.x,box.size.y)*.4,a,a+1.35,12,Ink.MILK,2.4,true)
			continue
		if s.kind in BLOCKS:
			if volume:continue
			shadow_box(c,box)
			c.paint("mechanisms",BLOCKS[s.kind],box.grow(2))
			continue
		if s.kind == "ceiling":
			if not volume:_arch(c,box)
			continue
		if s.kind=="basalt":
			var center:=Vector2(x,y)
			if not s.enabled:
				var age:=g.t-s.trigger-clampi(s.period,14,100)
				if age<28:
					var heat:=1.0-age/28.0
					c.glow(center,103.0*heat,Color("ff743b99"),1.7)
					for i in 7:
						var delta:=Vector2(sin(i*12.7),-2.8+cos(i*13.9))*age*5.2
						c.ellipse(center+delta,9.0*heat,21.0*heat,Ink.HONEY,i*0.52)
				else:c.draw_dashed_line(center-Vector2(w/2,0),center+Vector2(w/2,0),Color("ffbb6780"),3.4,8)
				continue
			if not volume:c.rounded(box,Color("662e4f"),9)
			c.pill(center+Vector2(0,20),Vector2(w*0.71,12),Ink.NAVY,6)
			c.pill(center+Vector2(0,20),Vector2(maxf(6,w*0.65*s.warning),7),Ink.HONEY,4)
			for i in [-1,1]:
				var p:=center+Vector2(i*w*0.34,6)
				c.line_strip([p+Vector2(-7,1),p-Vector2(0,6),p+Vector2(7,1)],Ink.MILK,3.8)
			continue
		if s.kind=="sunbud":
			var tint:=Color("d97cff") if s.phase else Color("ffc83c")
			var center:=Vector2(x,y+19)
			if not volume:c.pill(center,Vector2(w if s.enabled else 63,43),tint,18,Ink.DARK,4)
			if not s.enabled:
				var at:=center+Vector2(0,5.3*sin(c.clock*3.4+s.id))
				c.draw_dashed_line(Vector2(x-w*.5,y),Vector2(x+w*.5,y),Color(tint,.86),3.7,10)
				c.glow(at,83,Color(tint,.55))
				c.draw_circle(at,23,Color("601e57") if s.phase else Color("7c242b"),true,-1,true)
				c.draw_arc(at,23,0,TAU,33,tint,3,true)
				c.icon("fire",at,42 if s.phase else 35)
				if s.phase:
					for side in [-1,1]:c.starlet(at+Vector2(19*side,-16),9,Ink.WHITE,c.clock*.48)
			else:
				var ratio:=clampf(float(s.heat)/s.period,0.0,1.0)
				var at:=center+Vector2(0,37)
				c.pill(at,Vector2(78,10),Ink.DARK,5)
				var bar:=maxf(2,ratio*73)
				c.pill(at,Vector2(bar,6),Color("ff733e") if s.warning else (Ink.HONEY if s.heat>s.period else Ink.MINT),3)
			continue
		if s.kind=="prism":
			var next_color:=Color("d478ff") if s.phase%2 else Color("32fff1")
			var center:=Vector2(x,y+21)
			if not volume or not s.enabled:
				var backing:=Color(next_color,0.96 if s.enabled else 0.13)
				c.pill(center,Vector2(w,42),backing,12)
				for k in [-1,1]:
					c.draw_dashed_line(center+Vector2(-w*0.49,k*18),center+Vector2(w*0.49,k*18),next_color,3.8,11)
			var mark:=Ink.WHITE if s.enabled else next_color
			for i in [-1,1] if s.phase%2 else [0]:
				var point:=center+Vector2(i*12,0)
				c.draw_line(point-Vector2(0,7),point+Vector2(0,7),Ink.NAVY,9,true)
				c.draw_line(point-Vector2(0,7),point+Vector2(0,7),mark,4.2,true)
			if s.enabled:
				c.glow(center-Vector2(0,14),w*0.7,Color(next_color,0.42),0.18)
			continue
		if s.kind=="pulley":
			var active:=g.switches.has(s.link)
			var focus:=Vector2(x,y+33)
			if not volume:c.pill(focus,Vector2(w,41),Ink.MINT,8)
			var distance:=w*0.46
			c.pill(focus,Vector2(distance,11),Ink.NAVY,6)
			if active:
				c.pill(focus,Vector2(distance-3,7),Ink.MINT,4)
				c.starlet(focus,11,Ink.MILK,c.clock*.37)
			elif s.warning>0.0:
				c.pill(focus,Vector2(maxf(6,s.warning*(distance-4)),7),Ink.HONEY,4)
			else:
				for dx in [-16,0,16]:
					var p:=focus+Vector2(dx,1.3*sin(c.clock*7))
					c.line_strip([p+Vector2(-5,-3),p+Vector2(0,2),p+Vector2(5,-3)],Ink.MILK,3.8)
			continue
		if s.kind == "bridge":
			if volume and s.enabled:continue
			c.pill(Vector2(x,y+11),Vector2(w,24),Color("0d486fb0"),12)
			c.pill(Vector2(x,y+7),Vector2(w,18),Ink.MINT if s.enabled else Color("2f6387a0"),9,Color("ceffff"),2)
			for i in 5:
				var p := Vector2(box.position.x+(i+0.51)*w/5,y+7)
				c.draw_circle(p,3,Ink.WHITE if s.enabled else Ink.NAVY)
			if s.enabled:
				c.glow(Vector2(x,y),w*0.81,Color("49fff864"),0.26)
			continue
		if s.kind in ["cart","lift","recoil","wheel"]:
			var hub:=s.original.position+Vector2(w*0.5,31)-offset
			if s.kind!="wheel":
				var amount:=ceili(s.motion.length()/25.0)
				for k in range(amount+1):
					var p:=hub+s.motion*k/maxf(1,amount)
					if p.distance_to(Vector2(x,y+30))>w/2:
						c.draw_circle(p,4.14,Color("483a568e"))
						c.draw_circle(p,2.4,Ink.MILK)
			if not s.enabled:continue
			if not volume:
				c.pill(Vector2(x,y+14),Vector2(w,33),Ink.HONEY,7,Ink.NAVY,3)
				if s.kind=="wheel":c.draw_line(hub,Vector2(x,y+14),Ink.NAVY,8)
			var p:=Vector2(x,y+33)
			if s.warning>0:
				c.pill(p,Vector2(70,9),Ink.NAVY,4)
				c.pill(p,Vector2(68*maxf(0,1-s.warning),6),Ink.RED,4)
			elif s.kind!="wheel":
				var dir:=s.motion.normalized()
				for d in [-12,0,12]:
					var q:Vector2=p+dir*d
					c.line_strip([q-dir.orthogonal()*6,q+dir*6,q+dir.orthogonal()*6],Ink.MILK,3.8)
			continue
		if not s.enabled and s.kind!="pulse":
			continue
		var variation := world
		var color := Color.WHITE
		var height := clampf(w*0.282,46,87)
		match s.kind:
			"move","raft":
				var origin := s.original.position+Vector2(s.rect.size.x*0.5,26)-offset
				for j in range(-6,7):
					c.draw_circle(origin+s.motion*j/6.0,3.7,Color(0.94,1,1,0.83),true,-1,true)
				var marker := Vector2(x,y+height*0.85)
				c.glow(marker,w*0.44,Color("82ffea9c"),0.38)
			"ice","floe":
				variation = 5
				if s.kind=="floe" and s.warning>0.0:
					c.glow(Vector2(x,y+21),w*0.61,Color(Ink.RED,s.warning),0.19)
				height = 91
			"belt":
				variation = 7
				height = 94
			"sand":
				variation = 2
			"crumble":
				color = Color("fbd0be")
			"cloud":
				variation = 6
			"pulse":
				variation = 3
				color.a = (1-0.47*s.warning) if s.enabled else 0.16
			"spring":
				if volume:
					for dy in [0,14]:
						c.line_strip([Vector2(x-12,y+17+dy),Vector2(x,y+9+dy),Vector2(x+12,y+17+dy)],Ink.WHITE,4.0)
					continue
				c.paint("mechanisms",13,Rect2(x-w*0.41,y-12,w*0.82,102+4*sin(c.clock*6)))
				c.icon("star",Vector2(x,y+10),27)
				continue
		if s.warning>0 and s.enabled:
			box.position.x += 3*s.warning*sin(37*c.clock)
		if not volume or not s.enabled:
			_slab(c,box,variation,height,color,false)
		if s.kind == "belt":
			var dx := signf(s.speed)
			for i in floori(w/38):
				var mid := Vector2(box.position.x+20+fposmod(38*i+g.t*s.speed/60,w-40),y+24)
				c.line_strip([mid+Vector2(-dx*5,-5),mid+Vector2(dx*4,0),mid+Vector2(-dx*5,5)],Ink.NAVY,4.0)
		if s.kind in ["crumble","sand","cloud"]:
			var n:=floori(w/49) if not volume else 0
			for i in n:
				var v:=Vector2(x-w*0.5+27+48*i,y+1)
				c.line_strip([v,v+Vector2(-5,9),v+Vector2(5,14),v+Vector2(-1,height*0.66)],Color("3b1a3b91"),2.6)
			if s.warning>0:
				if volume:_breakaway(c,s,x,y,w)
				var point := Vector2(x,y-15)
				c.pill(point,Vector2(w*0.43,6),Ink.NAVY,4)
				c.pill(point,Vector2(w*0.43*(1-s.warning),5),Ink.RED,4)
		if s.kind=="pulse":
			var phase := float(s.elapsed)/s.period
			var fuel := 1-phase/0.72 if s.enabled else (phase-0.72)/0.28
			c.pill(Vector2(x,y+21),Vector2(64,8),Ink.NAVY,4)
			c.pill(Vector2(x,y+21),Vector2(62*fuel,5),Ink.MINT if s.enabled else Ink.HONEY,3)
		if s.kind in ["move","raft"]:
			var mid := Vector2(x,y+34)
			var dir := s.motion.normalized()
			for signum in [-1,1]:
				var p: Vector2 =mid+dir*11*signum
				c.line_strip([p+dir.orthogonal()*6,p+dir*signum*7,p-dir.orthogonal()*6],Ink.MILK,3.6)

func shadow_box(c: Ink,box: Rect2) -> void:
	c.shadow(Vector2(box.get_center().x,box.end.y),box.size.x*0.83)

func _slab(c: Ink,box: Rect2,id: int,h: float,tint: Color,land: bool) -> void:
	var w := box.size.x
	var rise := float(CAP[id])*h
	var top := box.position-Vector2(0,rise)
	if land:
		var deep := minf(224,w*0.43)
		var inset := w*0.034
		var cliff := Rect2(top+Vector2(inset,h*0.64),Vector2(w-inset*2,deep))
		c.glow(cliff.get_center(),w*0.62,Color(0.06,0.07,0.22,0.39),0.50)
		c.paint("cliffs",id,cliff,Color(0.81,0.78,0.91))
	var extra := minf(11,w*0.025) if land else 4.0
	c.paint("platforms",id,Rect2(top-Vector2(extra,0),Vector2(w+extra*2,h)),tint)
	if id in [3,5,7,8,9] and not low:
		c.glow(box.position+Vector2(w*0.5,0),w*0.52,Color(colors[5],0.18*tint.a),0.16)

func _arch(c: Ink,r: Rect2) -> void:
	var count:=ceili(r.size.y/78)
	var height:=r.size.y/count
	for j in count:
		for i in 2:
			c.paint("mechanisms",3,Rect2(r.position+Vector2(i*r.size.x*0.5,j*height),Vector2(r.size.x*0.5+1,height+1)))
	var p:=Vector2(r.get_center().x,r.end.y-29)
	c.pill(p,Vector2(76,46),Ink.NAVY,22,Ink.HONEY,3)
	for i in [-12,9]:
		c.line_strip([p+Vector2(i-8,-7),p+Vector2(i,6),p+Vector2(i+8,-7)],Ink.HONEY,5)

func _gate(c: Ink,s: Platform,box: Rect2,g: Tour,volume:bool) -> void:
	var base := Vector2(box.get_center().x,box.end.y)
	var tint := Ink.RED if s.enabled else Ink.MINT
	if volume:
		c.pill(base+Vector2(0,9),Vector2(80,6),tint,3)
		var age:=g.t-s.unlocked
		if not s.enabled and age<27:
			var progress:=clampf(age/27.0,0,1.0)
			c.glow(base-Vector2(0,74),170,Color(tint,1.0-progress))
			for j in 9:
				var p:=base-Vector2(sin(j*2.41)*progress*85,104+(j%4)*19-124*progress*progress)
				c.starlet(p,13*(1-progress),Ink.MILK,progress*PI)
	else:
		c.pill(base,Vector2(106,18),Ink.NAVY,8,tint,3)
	if not s.enabled:
		for j in 3:
			c.starlet(base+Vector2(14*j-16,-11-fposmod(c.clock*46+49*j,120)),6,tint)
		return
	var links := s.link.split("+")
	if volume:
		_lamps(c,links,base,g)
		return
	var width := box.size.x
	c.draw_rect(box,Color("be3d578f"))
	c.draw_line(base,base-Vector2(0,box.size.y),Color("feeaffb0"),width*0.6)
	for i in [-1,1]:
		var a := base+Vector2(i*width*0.5,0)
		c.draw_line(a,a-Vector2(0,box.size.y),Ink.NAVY,9)
		c.draw_line(a,a-Vector2(0,box.size.y),tint,5)
	for j in 16:
		var p:=base-Vector2(0,fposmod(36*j+c.clock*42,box.size.y))
		c.line_strip([p-Vector2(14,-6),p-Vector2(0,5),p+Vector2(14,6)],Ink.MILK,4)
	c.draw_circle(base-Vector2(0,108),44,Ink.NAVY,true,-1,true)
	c.icon("lock",base-Vector2(0,108),59)
	_lamps(c,links,base,g)

func _lamps(c:Ink,links:PackedStringArray,base:Vector2,g:Tour)->void:
	for j in links.size():
		var p:=base-Vector2(0,176+27*j)
		c.draw_circle(p,12,Ink.NAVY,true,-1,true)
		c.draw_circle(p,8,Ink.MINT if g.switches.has(links[j]) else Ink.RED,true,-1,true)

func _breakaway(c:Ink,s:Platform,x:float,y:float,w:float)->void:
	var t:=c.clock
	var color:=Color("d66a42") if s.kind=="crumble" else (Ink.HONEY if s.kind=="sand" else Ink.MILK)
	for j in (5 if low else 10):
		var q:=fposmod(t*1.83+j*1.417,1.0)
		var p:=Vector2(x+sin(j*3.79)*w*.45,y+41+q*q*92)
		var r:=s.warning*(1-q)*(6+j%4)
		if r>0.73:
			c.ellipse(p,r,r*(1.0 if s.kind=="cloud" else .62),Color(color,0.9-q*.3),j*3.81+t)

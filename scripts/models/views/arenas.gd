extends "res://scripts/models/views/studio.gd"

## Three depths in a boss arena. The long vista rises in the distance.
## The two walls meet the edges of the combat plane. The signal above
## either wall is a separate pivot with a glow tied to the next volley.
const STEEL:=Color("445482")
const COLA:=Color("542543")
const BLACKBERRY:=Color("331d43")
const JADE:=Color("139879")
const HAZEL:=Color("a64e37")
const GRAPE:=Color("6835be")
const VIOLET:=Color("da75ff")
const BLUE:=Color("1597dc")
const ICE:=Color("affcff")
const DUST:=Color("c28256")
const HOT:=Color("ff5217")
const SILVER:=Color("c2d6fe")
const IVORY:=Color("fffded")

func sculpt()->void:
	match world:
		0:_orchard()
		1:_jungle()
		2:_sahara()
		3:_geodes()
		4:_coral()
		5:_glacier()
		6:_clouds()
		7:_assembly()
		8:_forge()
		9:_orrery()

func plinth(h:float,col:Color,trim:Color)->void:
	block(0,51,0,85,162,94,12,col)
	block(0,h*.5,0,57,h,71,7,col)
	for j in 3:
		block(0,[6,85,h-22][j],0,92-j*8,23,102-j*7,6,trim)
		block(0,[21,72,h-37][j],0,82-j*10,8,98-j*10,2,trim.darkened(.24))
	block(0,h-4,0,91,16,87,5,trim)
	for i in 2:
		var y:=23+(h-47)*i
		plate(0,y,48,9,13,16,INK,9)
		plate(0,y,54,8,10,12,trim,9)

func dial(n:int,r:float,hue:Color,trim:Color)->void:
	for j in n:
		var a:=TAU*j/n
		frame(Vector3.ZERO,Vector3(0,0,a))
		block(0,r,0,r*TAU/n+3,18,24,4,hue)
		if not j%2:
			block(0,r,2,r*TAU/n*.26,25,30,3,trim)
	frame()

func _cap(p:Vector3,w:float,k:float,color:Color)->void:
	var foot:=p+Vector3.UP*k
	sleeve(p,foot,w*.44,w*.22,LINEN,4,10)
	oval(foot,Vector3(w,w*.18,w*.69),PEACH)
	var cap:=foot+Vector3.UP*w*.059
	var ring:=PackedVector3Array()
	var rr:=PackedVector2Array()
	for v in [[-.13,.77],[-.05,.94],[.009,1.], [.128,.94],[.33,.75],[.56,.54],[.68,.22],[.72,0]]:
		ring.append(cap+Vector3.UP*w*v[0])
		rr.append(Vector2(1,.75)*w*v[1])
	c.stroke(ring,rr,color,Vector3.RIGHT,24)
	for j in range(-2,3):
		var a:=j*.59
		var d:=Vector3(sin(a)*.844,.225,cos(a)*.633)
		oval(cap+d*w,Vector3(w*.093,w*.087,w*.066),MILK,Vector3(-.4,a,0),10)
	for s:int in [-1,1]:
		oval(cap+Vector3(s*w*.23,.525*w,.405*w),Vector3(w*.119,w*.094,w*.065),MILK,Vector3(-.54,s*.41,0),10)

func _orchard()->void:
	begin("arena_wall")
	_cap(Vector3(0,-29,0),69,231,RUBY)
	_cap(Vector3(18,0,32),32,82,SUN)
	_cap(Vector3(-29,0,30),34,114,CHERRY)
	for s:int in [-1,1]:
		plumes(Vector3(0,0,16),Vector3(49*s,85,18),18,.43,LIME)
		plumes(Vector3(0,147,0),Vector3(55*s,162,6),17,.52,LEAF)
	c.gloss=.3
	plate(0,136,36,13,27,24,ROOT)
	plate(0,136,45,11,22,24,BRASS)
	badge(Vector3(0,136,49),16,LIGHT)
	begin("arena_vista")
	for s:int in [-1,1]:
		knoll(s*419,165,-76,368,104,[LEAF,PINE,JADE],7)
		_cap(Vector3(s*389,53,0),143,251,CHERRY)
		_cap(Vector3(s*571,72,48),92,122,BRASS)
		_cap(Vector3(s*252,63,29),81,125,PEACH)
		for j in 3:
			_cap(Vector3(s*(652+113*j),24,-60),77+j*20,182-j*43,[RUBY,BEAM,SUN][j])
		plate(s*389,218,49,9,31,34,ROOT,10)
		plate(s*389,218,55,7,24,25,LIGHT,10)
		block(s*389,218,59,5,49,4,2,BEAM)
		block(s*389,218,59,46,5,4,2,BEAM)
	trail(Vector3(-378,314,0),Vector3(378,314,0),92,17,[MILK,SUN,CHERRY],ROOT,1.08)
	begin("arena_dial")
	for j in 14:
		frame(Vector3.ZERO,Vector3(0,0,TAU*j/14))
		dot(0,111,0,27,77,13,SUN if j%2 else LIGHT,.21,10)
	frame()
	plate(0,0,5,34,69,67,BRASS,25)
	for k in 21:
		var a:=float(k)*2.399
		dot(sin(a)*sqrt(k)*13,cos(a)*sqrt(k)*13,23,9,10,6,PEACH,0,8)
	begin("arena_signal")
	for j in 7:
		var p:=Vector3(sin(j*TAU/7)*17,cos(j*TAU/7)*17,0)
		oval(p,Vector3(12,17,8),MILK,Vector3(0,0,-j*TAU/7),9)
	bead(Vector3(0,0,7),16,SUN)
	badge(Vector3(0,0,20),9,LIGHT)


func _jungle()->void:
	begin("arena_wall")
	plinth(224,PINE,JADE)
	for j in 3:
		var y:=60+60*j
		block(0,y,48,64,74,24,7,LEAF if j%2 else LIME)
		block(0,y,59,44,39,12,4,PINE,.78)
		block(0,y,65,21,19,6,2,SUN,.78)
	for s:int in [-1,1]:
		knot([Vector3(s*24,-12,22),Vector3(s*36,87,37),Vector3(s*24,141,55),Vector3(s*45,215,22)],[16,8,11,8],ROOT,1)
		for j in 3:
			var p:=Vector3(0,158+14*j,-9)
			plumes(p,p+Vector3(s*(84-j*17),37+j*11,-11),25,.61,JADE if j==1 else LEAF)
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=s*552
		knot([Vector3(x,-18,-50),Vector3(x-s*118,182,-16),Vector3(x-s*129,312,0),Vector3(x-s*37,507,0),Vector3(x+s*196,695,12)],[148,105,72,109,153],ROOT,.6)
		for j in 4:
			var u:=x-s*(35+j*51)
			var fall:=185+52*sin(j*168.4)
			var p:=Vector3(u,566,0)
			var tip:=Vector3(u+s*58,566-fall,0)
			curve([p,p+Vector3(-19,-87,0),p.lerp(tip,.8),tip],[9,9,7,7],PINE)
			oval(p,Vector3(116+j*14,81+(j%2)*37,89),[LEAF,PINE,JADE,PINE][j])
			for k in 4:
				var at:=tip+Vector3(-36*k*s/4.,k*41,11)
				plumes(at,at+Vector3(47*s,-53,18),17,.6,LIME)
		frame(Vector3(x-s*111,262,91),Vector3(0,s*-.17,s*.085))
		block(0,0,0,178,192,47,19,PINE)
		block(0,21,14,205,144,61,24,LEAF)
		for side:int in [-1,1]:
			block(side*48,28,47,76,45,19,7,ROOT,side*.17)
			plate(side*45,24,61,14,17,18,SUN)
			block(side*29,-44,37,29,55,18,6,LINEN)
		block(0,-5,57,31,45,44,8,LIME)
		frame()
	begin("arena_dial")
	for i in 12:
		frame(Vector3.ZERO,Vector3(0,0,PI*i/6.))
		plumes(Vector3.ZERO,Vector3(21,166,0),35,.61,JADE if i%2 else LIME)
		gem(Vector3(0,124,11),Vector3(8,21,2),SUN)
	frame()
	badge(Vector3.ZERO,64,BRASS)
	begin("arena_signal")
	plumes(Vector3(-16,4,0),Vector3(-44,28,-6),11,.67,LIME)
	plumes(Vector3(16,4,0),Vector3(44,28,-6),11,.67,LIME)
	gem(Vector3.ZERO,Vector3(19,31,3),LIGHT,5)

func _sahara()->void:
	begin("arena_wall")
	plinth(211,DUST,BRASS)
	for j in 3:
		block(0,119+25*j,43,33,12,5,2,BLUE)
		block(0,107+25*j,42,19,10,5,2,SEA)
	for i in 4:
		block(0,194+7*i,0,85+9*i,13,98+8*i,3,SUN if i%2 else INK)
	for s:int in [-1,1]:
		plumes(Vector3(0,204,7),Vector3(66*s,243,18),24,.68,SEA)
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=s*478
		for i in 7:
			var y:=399-i*6
			var x1:=x+s*(145-i*34)
			block(x1,127,0,84,y,101,2,DUST.lightened((i%3)*.06))
		for i in 5:
			block(x+s*39,306+13*i,0,311+i*12,18,115+6*i,3,[BLUE,BRASS,DUST,SEA,SUN][i])
		# Mirrored ibis temple with a large eye under the frieze.
		block(x,203,62,132,137,19,5,LINEN,PI/4)
		plate(x,208,84,38,61,60,BRASS)
		plate(x,208,109,21,44,46,INK)
		plate(x,208,116,24,27,24,TEAL)
		for j in 4:
			var w:=x+s*(213+117*j)
			pile(w,133,4,263,28,35,DUST)
			block(w,254,0,98,33,83,4,LINEN)
			block(w,286,0,122,42,111,7,DUST)
		for j in 2:
			block(s*290,205+43*j,-86,63,346,74,8,DUST)
		frame(Vector3(s*290,423,-86),Vector3(0,PI*.25,0))
		pile(0,0,0,82,2,48,SUN,0,4)
		frame()
	begin("arena_dial")
	dial(28,154,BRASS,LIGHT)
	for i in 18:
		frame(Vector3.ZERO,Vector3(0,0,TAU*i/18))
		block(0,102,0,14,64,12,4,SUN)
		gem(Vector3(0,183,0),Vector3(11,28,1),LIGHT,4)
	frame()
	c.emit=.48
	plate(0,0,3,17,87,86,SUN,32)
	plate(0,0,14,18,70,69,LIGHT,28)
	begin("arena_signal")
	plate(0,0,4,26,27,22,SUN)
	dot(0,0,17,23,16,7,LINEN)
	dot(0,0,22,10,15,7,INK)
	dot(-3,4,28,4,4,4,ICE)


func _geodes()->void:
	begin("arena_wall")
	for i in range(-1,2):
		var dir:=Vector3(.228*i,1.,-.125*i)
		gem(Vector3(i*19,61,i*18),Vector3(32,151-abs(i)*40,4),[GRAPE,VIOLET,BLUE][i+1],6,Vector3(0,0,i*-.23))
		gem(Vector3(i*19,151,i*18)+dir*19,Vector3(21,62,3),ICE,6,Vector3(0,0,i*-.23))
	for i in 4:
		pile(0,18+57*i,0,9,57,51,BLACKBERRY,3,7)
	begin("arena_vista")
	for s:int in [-1,1]:
		var start:=532*s
		for i in 7:
			var u:float=start+(i-3)*79*s
			var h:=173+193*cos(i*2.7)
			gem(Vector3(u,40,9),Vector3(69,231+h*.47,4),[SPACE,BLUE,GRAPE][i%3],6,Vector3(0,0,-.17*s*cos(i*7.26)))
			gem(Vector3(u,570-i*11,-27),Vector3(61,131+h*.41,6),[GRAPE,SPACE,BLUE][i%3],5)
		for j in 3:
			var u:=s*(397+j*108)
			sleeve(Vector3(u,540,81),Vector3(u,319-23*j,81),4,3,INK)
			gem(Vector3(u,319-38*j,81),Vector3(34,63,5),VIOLET,6)
		curve([Vector3(s*368,564,-82),Vector3(s*311,377,-72),Vector3(s*186,305,-61),Vector3(0,268,-60)],[6,9,7,5],BLUE,.87)
	begin("arena_dial")
	for j in 8:
		frame(Vector3.ZERO,Vector3(0,0,j*PI*.25))
		gem(Vector3(0,111,0),Vector3(22,72,5),VIOLET,5)
		gem(Vector3(37,84,11),Vector3(9,43,3),ICE,5,Vector3(0,0,-.52))
	frame()
	plate(0,0,0,22,63,68,GRAPE)
	gem(Vector3(0,0,21),Vector3(30,49,6),ICE)
	begin("arena_signal")
	gem(Vector3.ZERO,Vector3(23,39,4),VIOLET)
	gem(Vector3(0,0,21),Vector3(11,21,2),ICE)

func _coral()->void:
	begin("arena_wall")
	for j in 3:
		var y:=39+j*52
		var hue:Color=[CHERRY,Color("d63579"),Color("fc4661")][j]
		dot(0,y,-11,48,48,32,hue,.18*j)
		for s:int in [-1,1]:
			var p:=Vector3(s*29,y,12)
			var tip:=p+Vector3(s*31,57,9)
			knot([p,p+Vector3(s*28,13,7),tip],[18,13,9],hue)
			bead(tip,11,PEACH)
		dot(0,y,22,21,24,16,IVORY)
		dot(0,y+3,33,12,15,12,MINT)
	sleeve(Vector3(0,128,0),Vector3(0,221,0),26,9,CHERRY)
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=438*s
		for i in 4:
			var v:=x+s*(i-2)*101
			var h:=274+cos(26*i)*113
			var p:=Vector3(v,34,-101)
			knot([p,Vector3(v+s*41,h/3,-103),Vector3(v-s*24,h*.66,-92),Vector3(v+s*21,h,-78)],[53,44,21,1],JADE,.7)
			for j in 3:
				var p1:=p+Vector3(0,h*(.18*j+.33),38)
				plumes(p1,p1+Vector3(s*(79-21*j),87,0),31,.53,TEAL)
		var total:=13
		var path:=PackedVector3Array()
		var rr:=PackedFloat32Array()
		for j in total:
			var a:=float(j)/(total-1)
			var u:=x+cos(PI*a)*159*s
			var v:float=101+297*sin(a*PI)-78*a
			var p:=Vector3(u,v,23)
			path.append(p)
			rr.append(72-59*a)
			if not j%2:
				var suction:=p+Vector3(0,5,71-58*a)
				plate(suction.x,suction.y,suction.z,11,21-11*a,22-12*a,ICE)
				plate(suction.x,suction.y,suction.z+5,9,13-10*a,14-10*a,BLUE)
		knot(path,rr,GRAPE,.92)
	begin("arena_dial")
	for j in 13:
		frame(Vector3.ZERO,Vector3(0,0,TAU*j/13))
		dot(-21,102,0,31,96,9,VIOLET if j%2 else GRAPE,-.46,10)
		dot(-14,92,9,13,96,8,PEACH,-.46,9)
	frame()
	badge(Vector3.ZERO,71,MINT)
	begin("arena_signal")
	for i in 7:
		var a:=(i-3)*.33
		dot(19*sin(a),-20*cos(a),0,11,21,7,PEACH,-a)
	bead(Vector3(0,0,6),22,ICE)
	bead(Vector3(-7,6,23),7,IVORY)


func _glacier()->void:
	begin("arena_wall")
	for i in 4:
		block(0,21+i*56,0,89-i*8,57,89,9,BLUE.lightened(.061*i),sin(i)*.089)
		for s:int in [-1,1]:
			sleeve(Vector3(s*16,i*56+32,45),Vector3(s*10,i*56+17,45),4,5,ICE)
			sleeve(Vector3(s*10,i*56+17,45),Vector3(0,i*56+18,45),5,6,ICE)
	dot(0,215,2,47,17,51,SNOW)
	for j in 4:
		sleeve(Vector3(j*18-26,214,44),Vector3(j*18-26,170-j*3,45),9,.4,SNOW,0,7)
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=548*s
		for i in 4:
			alpine(x+(i-2)*s*156,97+i*34,-125,265-38*i,STEEL,ICE)
		# Glacier arches with a row of icicles over the passage.
		frame(Vector3(471*s,173,2))
		stones(176,63,15,BLUE,92,SILVER)
		frame()
		for j in 9:
			var u:=x+(j-6)*39*s
			var h:=255+92*sin(PI*j/9)
			dot(u,h+32,18,53,14,55,SNOW)
			for k in 3:
				var p:=Vector3(u+(k-1)*12,h-27,39+k*7)
				sleeve(p,p-Vector3(0,42+sin(j*26+k*3)*31,3),11,.71,ICE,0,6)
		for j in 6:
			dot(x+(j-2.5)*93,45,57,111,76-j*4,74,ICE,0,12)
	begin("arena_dial")
	for j in 6:
		frame(Vector3.ZERO,Vector3(0,0,j*PI/3))
		gem(Vector3(0,87,0),Vector3(15,102,3),ICE)
		for s:int in [-1,1]:
			block(s*22,112,3,14,86,18,4,ICE,-.86*s)
			gem(Vector3(s*39,68,4),Vector3(14,39,2),BLUE)
	frame()
	gem(Vector3.ZERO,Vector3(47,64,5),BLUE)
	begin("arena_signal")
	gem(Vector3.ZERO,Vector3(29,31,3),ICE)
	plate(0,0,22,11,14,14,BLUE)
	badge(Vector3(0,0,33),10,SNOW)

func _clouds()->void:
	begin("arena_wall")
	pile(0,89,0,213,26,34,LINEN,4,12)
	for j in 10:
		var a:=j*TAU/10
		pile(29*sin(a),104,30*cos(a),207,6,8,SNOW,2,7)
	for i in 4:
		pile(0,[6,24,181,212][i],0,18,45,49,SUN,3,10)
	for s:int in [-1,1]:
		for i in 4:
			plumes(Vector3(0,65,21),Vector3(s*(65-i*11),131-i*18,17+i*9),14,.6,IVORY)
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=s*511
		for j in 5:
			var u:=x+s*(j-2)*89
			var p:=Vector3(u,122,-81)
			dot(u,115,-109,102,55+j%2*37,106,ICE)
			pile(u,204,-41,209,27,19,LINEN,4,10)
			block(u,298,-39,70,19,72,5,SUN)
			block(u,328,-39,89,48,94,5,MILK)
			for k in 3:
				var offset:=(k-1)*27
				dot(u+offset,336,-27,34,27+19*(k%2),56,SNOW)
		var pin:=Vector3(s*548,419,0)
		dot(pin.x,386,-16,115,41,97,SNOW)
		for i in 6:
			plumes(pin,pin+Vector3(s*(178-i*21),181-i*43,31),34,.62,LINEN if i%2 else IVORY)
		badge(pin,59,SUN)
	begin("arena_dial")
	dial(24,128,MILK,SUN)
	for j in 6:
		frame(Vector3.ZERO,Vector3(0,0,j*PI/3))
		plumes(Vector3(0,0,0),Vector3(36,161,0),29,.5,IVORY)
	frame()
	badge(Vector3.ZERO,42,LIGHT)
	begin("arena_signal")
	gem(Vector3.ZERO,Vector3(18,34,2),SUN)
	for s:int in [-1,1]:
		for i in 3:
			plumes(Vector3(0,-12,0),Vector3(s*(39-i*6),19-i*12,4),11,.39,IVORY)


func _gear(r:float,teeth:int,alloy:Color)->void:
	dial(teeth*2,r,alloy,BRASS)
	for i in teeth:
		frame(Vector3.ZERO,Vector3(0,0,i*TAU/teeth))
		var scale:=r/98.
		block(0,r*1.096,0,19*scale,24*scale,29*scale,2,alloy)
		if i%2:continue
		block(0,r*.5,0,15*scale,r,17*scale,3,alloy)
	frame()
	plate(0,0,0,31,r*.29,r*.31,BRASS)
	plate(0,0,17,14,r*.19,r*.18,STEEL,8)

func _assembly()->void:
	begin("arena_wall")
	for s:int in [-1,1]:
		pile(21*s,103,-7,248,14,14,SILVER,3,12)
		for j in 4:
			pile(21*s,15+j*62,-7,31,23,23,STEEL,4,12)
	for i in 2:
		var y:=23+i*167
		block(0,y,16,101,49,71,8,BLACKBERRY)
		for j in 4:
			block(-34+j*22,y,53,13,39,7,2,SUN,-.39)
	dot(0,221,4,48,13,51,SILVER)
	plate(0,108,32,28,37,35,BRASS)
	plate(0,108,46,16,27,30,SUN)
	for j in 3:
		block(0,93+14*j,57,38,7,5,3,STEEL)
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=s*519
		block(x,98,-29,459,181,157,24,STEEL)
		for j in 4:
			var u:=x+(j-2)*102*s
			var h:=351-absi(j-2)*53
			pile(u,h*.5,-78,h,36,51,STEEL,9,13)
			pile(u,h-42,-78,119,51,51,BRASS,8,13)
			for k in 6:
				pile(u,233-27*k,-78,10,49,49,SILVER,3,11)
		curve([Vector3(s*221,24,0),Vector3(s*253,247,-43),Vector3(s*288,439,-61),Vector3(s*792,534,-72)],[32,33,27,24],STEEL)
		for i in 4:
			var yy:=i*71+55
			block(x,yy,42,258,58,27,8,COLA)
			for k in 5:
				block(x-99+52*k,yy,55,33,41,12,4,SUN if k%2 else PEACH)
		block(x,369,8,221,257,66,21,STEEL)
		plate(x,378,54,24,98,101,BRASS,22)
		plate(x,378,72,21,86,89,BLACKBERRY,22)
		plate(x,378,77,21,64,76,LINEN,20)
	begin("arena_dial")
	_gear(124,18,SUN)
	begin("arena_signal")
	plate(0,0,-12,24,31,28,INK)
	plate(0,0,6,16,27,26,SILVER)
	c.emit=.57
	dot(0,0,16,22,22,23,RUBY)
	dot(-7,7,34,8,7,4,LIGHT)

func _forge()->void:
	begin("arena_wall")
	for i in 5:
		frame(Vector3(0,25+i*41,0),Vector3(0,.82*i,.06*(i%3-1)))
		pile(0,0,0,49,51,53,BLACKBERRY,8,6)
		pile(0,19,0,15,51,51,HOT,0,6)
		pile(0,26,0,7,52,49,SUN,0,7)
	frame()
	for s:int in [-1,1]:
		gem(Vector3(s*33,172,33),Vector3(17,63,3),COLA,5,Vector3(0,0,s*-.34))
		gem(Vector3(s*45,207,36),Vector3(9,42,2),CHERRY,5,Vector3(0,0,s*-.34))
	begin("arena_vista")
	for s:int in [-1,1]:
		var x:=s*453
		for i in 5:
			var u:=x+(i-2)*88*s
			var h:=385-58*absf(i-2)
			pile(u,h*.5,-49,h,41,98,BLACKBERRY,11,6)
			pile(u,h,-49,19,44,52,HOT,0,7)
			block(u+11,h*.52,18,17,h-17,15,3,HOT)
			block(u+8,h*.47,28,6,h*.82,12,3,SUN)
		for i in 3:
			var tip:=Vector3(x+s*(47+74*i),507+i*66,7)
			var p:=Vector3(x,268+i*34,16)
			curve([p,p.lerp(tip,.5)+Vector3(-27*s,16,0),tip],[59,39,1],COLA)
		frame(Vector3(x,219,67))
		for j in 4:
			block(0,j*45,0,127+j*44,41,73,9,BLACKBERRY)
		for side:int in [-1,1]:
			block(side*48,92,42,75,31,19,6,SUN,side*.37)
			block(side*32,-14,43,23,81,18,5,LINEN)
		frame()
	begin("arena_dial")
	for j in 12:
		frame(Vector3.ZERO,Vector3(0,0,TAU*j/12))
		plumes(Vector3.ZERO,Vector3(-56,178,0),51,.19,HOT)
		plumes(Vector3(0,0,8),Vector3(-28,131,8),25,.3,SUN)
	frame()
	plate(0,0,12,22,68,72,COLA)
	begin("arena_signal")
	knot([Vector3(0,-29,0),Vector3(0,-11,0),Vector3(-6,13,0),Vector3(8,41,0)],[9,27,16,.21],HOT)
	gem(Vector3(0,-6,16),Vector3(13,28,2),LIGHT)

func _altar()->void:
	for charge in 2:
		begin("cosmic%d"%charge)
		var gold:=SUN if charge else GRAPE
		var hue:=LIGHT if charge else BLUE
		c.gloss=.48
		block(0,-29,-14,116,43,69,11,BLACKBERRY)
		block(0,-23,-10,156,22,77,9,gold)
		block(0,-13,-6,162,20,78,8,LINEN if charge else SILVER)
		block(0,-5,-4,161,10,78,5,IVORY)
		for s:int in [-1,1]:
			var x:=s*62
			for i in 3:
				block((26+13*i)*s,-26,31,9,17,7,3,INK,-.48*s)
			gem(Vector3(x,-31,17),Vector3(13,25,2),gold,5)
		plate(0,-23,41,21,26,24,gold)
		plate(0,-23,51,13,22,23,INK)
		c.emit=.57
		gem(Vector3(0,-23,59),Vector3(14,18,3),hue)
		pile(0,-47,0,9,51,42,gold,2,12)
		pile(0,-53,0,11,31,25,hue,4,12)
	begin("cosmic_pin")
	c.gloss=.56
	c.emit=.43
	for j in 4:
		frame(Vector3.ZERO,Vector3(0,0,j*PI*.5))
		block(0,33,12,24,4,7,2,SUN)
		bead(Vector3(0,33,12),6,LIGHT)
		gem(Vector3(0,45,11),Vector3(6,11,1),IVORY,5)
	frame()
	plate(0,0,3,8,32,34,SUN,28)
	plate(0,0,7,7,29,30,SPACE,24)
	plate(0,0,13,11,22,24,BRASS,24)
	gem(Vector3(0,0,17),Vector3(18,29,2),LIGHT,5)
	gem(Vector3(0,0,24),Vector3(25,16,2),SUN,5)
	gem(Vector3(0,0,29),Vector3(11,14,2),IVORY,5)

func _orrery()->void:
	_altar()
	begin("arena_wall")
	for j in 3:
		pile(0,25+j*71,0,41,31,43,GRAPE,6,7)
		pile(0,51+j*71,0,13,45,36,SUN,3,7)
		gem(Vector3(0,33+j*71,37),Vector3(14,32,2),VIOLET)
	pile(0,212,0,29,53,31,BLACKBERRY,5,6)
	for s:int in [-1,1]:
		gem(Vector3(s*51,131,-21),Vector3(13,77,2),ICE,7,Vector3(0,0,-s*.19))
	begin("arena_vista")
	for s:int in [-1,1]:
		for i in 3:
			var x:=s*(448+i*159)
			var y:=103+i*79
			frame(Vector3(x,y,-56),Vector3(0,s*-.18,s*(i-1)*.34))
			gem(Vector3.ZERO,Vector3(74,288,6),SPACE,6)
			gem(Vector3(0,41,43),Vector3(41,210,3),GRAPE,5)
			pile(0,247,0,44,39,77,SUN,3,8)
			gem(Vector3(0,267,0),Vector3(23,87,4),ICE)
			frame()
	begin("arena_dial")
	dial(48,191,GRAPE,SILVER)
	dial(27,156,GRAPE,VIOLET)
	for j in 10:
		frame(Vector3.ZERO,Vector3(0,0,TAU*j/10))
		block(0,0,-14,6,338,10,2,ICE,.17)
		gem(Vector3(0,183,16),Vector3(19,31,2),SUN,5)
	frame()
	dot(0,0,7,121,121,62,BLACKBERRY,0,24)
	plate(0,0,62,12,72,77,VIOLET,24)
	dot(0,0,72,66,66,57,INK,0,23)
	begin("arena_signal")
	dial(12,29,SUN,GRAPE)
	gem(Vector3.ZERO,Vector3(18,34,2),ICE)

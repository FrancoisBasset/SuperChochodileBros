extends "res://scripts/models/views/studio.gd"

## Foreground profiles run from -135 to +135, with crests at y=100–130.
## Distinct materials and different heights make the close parallax layer
## legible without borrowing the silhouettes of hazards or platforms.
func sculpt()->void:
	if world>0:
		begin("fringe")
		match world:
			1:fern()
			2:fluted()
			3:vein()
			4:fan()
			5:needles()
			6:mist()
			7:stack()
			8:basalt()
			9:constellation()
	begin("verge")
	match world:
		0:grain()
		1:arum()
		2:oasis()
		3:gleam()
		4:anemone()
		5:spur()
		6:wing()
		7:crossing()
		8:fan_rock()
		9:solar()

func plume(start:Vector3,tip:Vector3,bend:float,r:float,hue:Color)->void:
	var h:=start.distance_to(tip)
	var dir:=start.direction_to(tip).cross(Vector3.BACK)
	var body:=(tip+start)*.5+dir*bend
	c.stroke([start,body.lerp(start,.28),body,body.lerp(tip,.51)+Vector3.BACK*5,tip],
		[Vector2(3,3),Vector2(.74*r,.28*r),Vector2(r,.34*r),Vector2(.75*r,.26*r),Vector2.ZERO],hue,dir,6,[.64,.41,.11,0.,0.])
	knot([start,body+Vector3.BACK*r*.38,tip],[h*.014,r*.088,.07],hue.lightened(.23),.51,Vector3.BACK,4)

func grain()->void:
	for i in 12:
		var x:=-99+i*18
		var m:=cos(i*26.7)
		var q:=Vector3(x,-4,18*m)
		var t:=q+Vector3(26*m+18,59+52*sin(i*3.47)+19,0)
		var r:=8*m
		plume(q,t,r,15.2,Color("236721").lerp(LIME,.37+m*.27))
		if i%2==0:
			var p:=t.lerp(q,.23)+Vector3(17,0,9)
			knot([q,p,p+Vector3(3,22,0)],[3.6,2.1,1.3],STEM)
			dot(p.x+5,p.y+12,p.z,9,21,9,Color("ffb14b"),-.38,8)
const STEM:=Color("689737")

func fern()->void:
	for i in 8:
		var q:=Vector3((i-3.5)*15,-19,21*cos(i*1.7))
		var v:=Vector3((i-3.5)*16+12*sin(i*54),117+34*cos(i*3),0)
		var a:=q+v*.49+Vector3.UP*23
		var tip:=q+v
		curve([q,a,tip],[4.3,2.9,1.9],Color("72a43d"))
		for j in 6:
			var u:=(j+1)*.142
			var p:=q.lerp(a,u*2) if u<.5 else a.lerp(tip,u*2-1)
			var r:=.56+sin(u*PI)*.5
			for s:int in [-1,1]:
				var t:=p+Vector3(s*33+v.x*.18,17+12*cos(j*3),3)*r
				var tone:=Color("036651").lerp(Color("58d73f"),.08+.41*u+.14*cos(i*26))
				oval(p.lerp(t,.51),Vector3(7*r,p.distance_to(t)*.56,5),tone,Vector3(0,0,-Vector2(t.y-p.y,t.x-p.x).angle()),7)

func arum()->void:
	for i in 8:
		var p:=Vector3(-61+16*i,-5,i*6)
		plume(p,p+Vector3(83*sin(i*3.6),69+51*sin(i*64),0),28*sin(i*2.7),25+12*sin(i*21.73),Color("0d9547").lerp(Color("399423"),.47+.4*cos(i*41)))
	var q:=Vector3(37,71,49)
	sleeve(Vector3(0,0,29),q,6,3,LEAF,1,7)
	for k in 6:
		dot(q.x+22*sin(k*1.39),q.y+9*k,51,13,22,11,RUBY.lerp(Color("ff903b"),k*.136),-sin(k*1.39)*.93,8)

func fluted()->void:
	for i in 5:
		var p:=Vector3(-92+39*i,34+23*cos(i*2.8),i*2)
		var n:=22+7*sin(i*43)
		oval(p,Vector3(n,p.y+16,n),Color("4c9d67"),Vector3.ZERO,10,.64)
		for j in 6:
			var a:=j*.59-1.42
			oval(p+Vector3(sin(a)*n,1,cos(a)*n),Vector3(n*.34,p.y+17,n*.39),Color("388e67").lerp(LIME,.34*(1-sin(a))),Vector3.ZERO,8,.74)
		if i%2:
			for j in 4:
				dot(p.x+(j-2)*9,p.y*2+21,p.z,8,11,7,Color("ec3972"),.55*(2-j),7)

func oasis()->void:
	for i in 9:
		var x:=-114+26*i
		oval(Vector3(x,7,6*cos(i)),Vector3(41,32+15*cos(i),42),Color("d4783f").darkened((i%3)*.06),Vector3(0,0,sin(i)*.27),8,.48)
	for i in 9:
		var p:=Vector3(38,19,21)
		plume(p,p+Vector3(113*sin(i*3.51),51+35*cos(i*4.86),34),-11*sin(i*3.51),16,Color("198471").lerp(Color("ecf999"),.47+.38*cos(i*4.11)))

func vein()->void:
	for i in 11:
		var k:=cos(i*4.73)
		var x:=-97+i*19
		var height:=62+54*cos(.013*x)+23*k
		var hue:=Color("462d91").lerp(Color("419dfb"),.46+.33*k)
		gem(Vector3(x,height*.16,17*sin(i*4)),Vector3(23+k*7,height*.71,3.8),hue,6,Vector3(0,.35,k*.5))

func gleam()->void:
	for i in 8:
		var p:=Vector3(25*i-78,42+31*cos(i*1.49),22*cos(i*3))
		var col:=Color("2443a4")
		sleeve(Vector3(p.x*.96,0,0),p,9,5,col,1,7)
		var r:=24+11*cos(i*2.31)
		oval(p,Vector3(r,r*.73,r),Color("2a6fda"),Vector3(.32,0,sin(i)*.49),9)
		for j in 3:
			c.emit=.16
			bead(p+Vector3((j-1)*r*.45,9+4*sin(j*4),r*.84),4.3,Color("6fe8ff"),6)
			c.emit=0

func fan()->void:
	var coral:=Color("d63e64")
	for i in 12:
		var q:=Vector3(-65+12*i,-14,13*sin(i*3))
		var p:=q+Vector3((i-5)*10,31+71*sin(i*PI*.083),16*sin(i*1.846))
		var hue:=coral.lerp(Color("ff9c41"),.49+.44*sin(i*21.37))
		var mid:=q.lerp(p,.5)+Vector3(-13*sin(i*5),0,1)
		curve([q,mid,p],[12,7,5],hue)
		bead(p,5,hue,8)
		for s:int in [-1,1]:
			var end:=p+Vector3(24*s,22*sin(i*1.46+s),17)
			curve([mid,p.lerp(end,.53),end],[7,5,4.7],hue)
			bead(end,4.71,hue,7)

func anemone()->void:
	for i in 10:
		var x:=-129+29*i
		oval(Vector3(x,9,0),Vector3(37,34+12*cos(i*1.5),39),Color("175d8e"),Vector3.ZERO,7,.6)
	for i in 13:
		var x:=-89+11*i
		var h:=61+46*sin(i*1.3)+28
		var hue:=Color("09718c").lerp(Color("53dac6"),.37+.27*sin(i*3.47))
		knot([Vector3(x,-4,33),Vector3(x+7,h*.46,33),Vector3(x-6,h*.79,33),Vector3(x+4,h,34)],[8,14,9,2],hue,.56)

func needles()->void:
	for s:int in [-1,1]:
		var start:=Vector3(113*s,-14,0)
		var end:=Vector3(s*9,108+22*s,11)
		sleeve(start,end,7,4,BEAM)
		for i in 7:
			var p:=start.lerp(end,.14*i)
			for j in 3:
				var q:=p+Vector3((j-1)*35-16*s,39+12*cos(i*5.31),6)
				sleeve(p,q,9,.53,Color("236282").lightened(.061*j),0,7)
			if not i%2:dot(p.x,p.y+14,p.z+14,31,16,19,Color("b1ecff"),-.23*s,9)
			elif s<1:
				for j in 3:bead(p+Vector3(7*sin(j*2.1),7*cos(j*2.1),12),7,CHERRY,7)

func spur()->void:
	for i in 9:
		var s:=1.0+.33*cos(i*1.51)
		var p:=Vector3(26*i-109,24*s,14*sin(i*2.9))
		var rot:=Vector3(.1,cos(i*6)*.36,sin(i*3.27)*.62)
		oval(p,Vector3(28,66,21)*s,Color("5a81c4"),rot,8,.69)
		var q:=p+Basis.from_euler(rot)*Vector3(0,39*s,9)
		oval(q,Vector3(29,38,27)*s,Color("cbe4ff"),rot,9,.72)

func mist()->void:
	for j in 2:
		for i in 7:
			var x:=-122+37*i
			var q:=Vector3(x,31+28*sin(i*.619+j*3),51*j)
			var r:=39+11*cos(i*2.39)
			var hue:=Color("b5abf4") if j else Color("f5d6ef")
			oval(q,Vector3(1,1.31,1)*r,hue,Vector3.ZERO,11)
			if i in [3,5]:gem(q+Vector3(0,r,3),Vector3(8,24,1),SUN,4)

func wing()->void:
	for i in 8:
		var q:=Vector3(23*i-83,4,i*6)
		plume(q,q+Vector3(51,76+62*cos(i*1.34),9),-6,21,Color("ba94ea").lerp(MILK,.55+.39*sin(i*41.7)))
	for i in 3:
		var q:=Vector3(67*i-56,9+i*5,42)
		plate(q.x,q.y,q.z,13,39,39,Color("c785df"),19)
		plate(q.x,q.y,q.z+7,7,31,31,Color("d7acff"),19)
		plate(q.x,q.y,q.z+12,7,26,26,Color("b483e8"),19)

func stack()->void:
	for i in 5:
		var x:=-92+i*51
		var h:=76+43*sin(i*1.73+.24)
		var hue:=Color("42536f").lerp(Color("63788d"),.37+.37*cos(i*1.6))
		pile(x,h/2,0,h,24,24,hue)
		for j in 2:
			pile(x,h-9-33*j,0,14,28,28,ROOT if j else Color("c36744"),1)
		pile(x,h,0,8,27,29,SUN,1)
		pile(x,h+2,0,7,20,20,INK,1)
		block(x,.33*h,24,9,23,4,1,SEA if i%2 else FRESH)

func crossing()->void:
	for i in 6:
		var x:=-125+i*52
		plate(x,11,0,16,19,19,Color("294365"))
		block(x,42,12,104,24,23,3,Color("635170"),-.84)
		block(x,42,-7,104,24,21,3,Color("43475d"),.84)
		plate(x,43,23,12,6,6,Color("f9a24e"),6)
	for i in 2:
		block(3,3+71*i,1,321,16,42,4,Color("473b58"))
		block(3,9+71*i,21,322,6,12,1,Color("845764"))

func basalt()->void:
	for i in 8:
		var x:=-101+29*i
		var h:=81+42*cos(i*4.738)
		var y:=h*.41
		var a:=Vector3(0,i*.16,.39*cos(i*5.21))
		c.cylinder(Vector3(x,y,0),21,33,h,Color("4b2447").lerp(Color("993546"),.52+.4*cos(i*2)),a,1,6)
		var p:=Vector3(x,y,0)+Basis.from_euler(a)*Vector3.UP*(h*.5)
		c.emit=.21
		c.cylinder(p,15,21,4,Color("ff7429"),a,1,6)
		c.emit=0.0

func fan_rock()->void:
	for i in 8:
		var x:=-96+24*i
		var h:=94+34*sin(i*.91)
		gem(Vector3(x,h*.1,-8),Vector3(19,h*.71,3),Color("a03156"),6,Vector3(0,0,(3-i)*.3))
		dot(x,-4,46,33,45+22*sin(i*4.16),34,Color("582845"),-.34,7)

func constellation()->void:
	var path:=PackedVector3Array()
	var rr:=PackedFloat32Array()
	for i in 8:
		var q:=Vector3(35*i-119,67+42*cos(i*1.476),22*sin(i*3))
		path.append(q)
		rr.append(2.4)
		bead(q,9+3*sin(i),Color("7cd8ff"))
		sleeve(q,q-Vector3.UP*138,1,9,Color("554397"),0,6)
		gem(q-Vector3.UP*31,Vector3(11,31,2),Color("d64aee"),6)
	knot(path,rr,Color("83f7ff"),1,Vector3.BACK,5)

func solar()->void:
	for i in 8:
		var p:=Vector3(33*i-107,21+31*cos(i*1.81),17*sin(i*4.7))
		var r:=27+9*sin(i*2.45)
		bead(p,r,Color("724aae").darkened((i%3)*.07),9)
		for j in 3:
			var v:=p+Vector3(sin(j*2.1),cos(j*2.1),1.69)*r*.44
			bead(v,6,Color("585398"),7)

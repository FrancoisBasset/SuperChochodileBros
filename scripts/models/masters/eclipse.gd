extends "res://scripts/models/masters/carver.gd"
## The first jester turns into an electric marionette, then a six-handed
## sunbird. Each phase has a separate skeleton in the same scene.
const NIGHT:=[Color("43096d"),Color("102770"),Color("72062e")]
const CLOAK:=[Color("9e19d6"),Color("22357c"),Color("e71939")]
const GLOW:=[Color("ffe640"),Color("40f9ff"),Color("ff6206")]
const GEM:=[Color("ef54ff"),Color("20a9ff"),Color("fe2616")]
const RUFF:=[Color("ffe2bd"),Color("99c8ff"),Color("ffa7a0")]
const GLOVE:=[Color("ffeaf9"),Color("c4bfff"),Color("ffe2ce")]
var cloth:Color
var shadow:Color
var shine:Color
var trim:Color
var stone:Color

func star(p:Vector3,r:float,hue:Color,angle:=0.0)->void:
	var old:=c.frame
	c.frame=old*Transform3D(Basis(Vector3.BACK,angle),p)
	for i in 4:
		var rot:=Basis(Vector3.BACK,i*PI/2)
		var pin:=rot*Vector3(0,r,0)
		sleeve(Vector3.ZERO,pin,r*0.32,0.12,hue,0,5)
	c.frame=old

func cape(s:int)->void:
	joint("cloak%d"%s,Vector3(13*s,6,-6))
	var u:=float(s)
	var old:=c.frame
	var tip:=Vector3(117*s,-65,4)
	var path:PackedVector3Array=[Vector3.ZERO,Vector3(39*s,-13,1),Vector3(62*s,-38,-4),Vector3(74*s,-75,4),Vector3(89*s,-82,15),tip,tip+Vector3(s*10,8,2)]
	if form==1:
		path[4].y+=7
		path[5].y-=33
		path[6]=Vector3(135*s,-106,12)
	if form==2:
		path[2].x+=s*9
		path[5]=Vector3(120*s,-73,3)
		path[6]=Vector3(149*s,-69,5)
	c.gloss=0.28
	curve(path,[28,44,45,34,25,11,0],trim,0.52,Vector3.BACK,12)
	for i in path.size():path[i].z+=4.5
	curve(path,[26,43,43,32,23,9,0],cloth,0.54,Vector3.BACK,12)
	# Set the appliqués on the convex part of the mantle.
	for j in 3:
		var p:=path[j+1]
		c.emit=0.74
		star(p+Vector3(-3*u,-4,22-j),9-1.6*j,shine,0.66-j*0.21)
		bead(p+Vector3(-u*16,-9,20-j),2.37,trim,8)
		bead(p+Vector3(u*16,-8,20-j),2.48,shine,8)
		c.emit=0
	if form>0:
		for i in 3:
			var pin:=Vector3(s*(28+23*i),-34-i*9,13)
			var end:=pin+Vector3(s*(15+11*i),-91+12*i,-14)
			curve([pin,pin+Vector3(s*4,-36,12),end+Vector3(s*12,32,-8),end],[18,23,9,0],shadow.lerp(cloth,0.3*i),0.49)
			curve([pin,pin+Vector3(0,-39,19),end+Vector3(s*3,34,1),end],[2,4,3,0],shine,0.68,Vector3.BACK,7)
	c.frame=old

func hand(s:int,index:int)->void:
	var p:=Vector3(s*(89+9*index),-9+53*index,47-index*10)
	if form==2:p.y-=28
	joint("arm%d_%d"%[index,s],p)
	c.gloss=0.31
	var fabric:Color=GLOVE[form]
	var cuff:=Vector3(-s*19,-6,-2)
	sleeve(cuff+Vector3(-s*22,-4,-5),cuff,13,16,shadow,2.4)
	sleeve(cuff+Vector3(-s*8,-3,-3),cuff+Vector3(s*6,1,1),20,20,SUN,3.8,14)
	badge(cuff+Vector3(0,0,17),7.4,stone)
	oval(Vector3.ZERO,Vector3(18,16,15),fabric,Vector3.ZERO,12,0.76)
	for i in range(-1,2):
		var mid:=i/2.0
		var pin:=Vector3(s*(10+5.4*mid),3+12*i,1)
		var end:=Vector3(29*s,10+19*i,6)
		var bend:=pin+Vector3(19*s-absf(i)*7*s,4+4*i,4)
		var top:=end+Vector3(-2*s,7,5)
		curve([pin,bend,end,top],[6.68,6.41,5,4.22],fabric,1,Vector3.BACK,9)
		bead(top,4.2,fabric,9)
	curve([Vector3(-3,6,9),Vector3(-7*s,16,13),Vector3(2*s,23,14),Vector3(5*s,29,13)],[8,7.11,5.9,1],fabric,1)
	if form>0 and index>0:
		c.emit=0.75
		star(Vector3(29*s,18,16),8,shine)

func sculpt()->void:
	shadow=NIGHT[form]
	cloth=CLOAK[form]
	shine=GLOW[form]
	stone=GEM[form]
	trim=SUN if form!=1 else Color("ebc8ff")
	joint("body",Vector3(0,116+form*5,0))
	c.gloss=0.43
	oval(Vector3(0,-24,8),Vector3(37,54,34),shadow)
	oval(Vector3(0,-32,23),Vector3(33,38,27),cloth)
	for i in 8:
		var rot:=Basis(Vector3.UP,i*TAU/8)
		c.frame=Transform3D(rot,Vector3(0,-38,15))
		c.box(Vector3(0,0,33),Vector3(17,17,8),3.7,trim if i%2 else stone,Vector3(0,0,PI*0.25),1)
	frame()
	gem(Vector3(0,-74,9),Vector3(12,28,2.7),trim,6)
	for i in 24:
		var a:=i*TAU/24
		var p:=Vector3(51*sin(a),17+3.1*cos(a),41*cos(a))
		bead(p-Vector3(0,5,0),15.2,shadow,12)
		bead(p,15.2,Color(RUFF[form]).lerp(SNOW,i%2*0.31),12)
	for s:int in [-1,1]:
		curve([Vector3.ZERO,Vector3(16*s,-24,42),Vector3(s*33,-54,29),Vector3(s*49,-75,12)],[4,5,4,0],trim)
	c.gloss=0.58
	star(Vector3(0,1,53),34,SUN)
	star(Vector3(0,1,56),26,shine,PI/4)
	gem(Vector3(0,1,64),Vector3(12,21,3.7),stone,6)
	for s:int in [-1,1]:
		cape(s)
		for j in form+1:hand(s,j)
	joint("head",Vector3(0,52,10))
	c.gloss=0.31
	oval(Vector3.ZERO,Vector3(48,46,43),shadow)
	c.gloss=0.023
	oval(Vector3(0,-4,16),Vector3(43,38,38),COAL,Vector3.ZERO,20,0.84)
	for s:int in [-1,1]:
		c.emit=0.93
		if form==0:
			star(Vector3(s*17,-3,51),13,shine)
		else:
			dot(s*17,-5,50,16,5.4,3.75,shine,s*0.62)
			dot(s*17,-6,53,9,3.5,2,SNOW,s*0.59)
			sleeve(Vector3(s*13,-7,54),Vector3(s*10,-24,48),4,0.1,shine,0.22,5)
		c.emit=0
		c.gloss=0.49
		knot([Vector3(0,1,56),Vector3(s*19,16,49),Vector3(s*38,18,26),Vector3(s*42,8,17)],[1.3,4,4,0],trim,1,Vector3.BACK,8)
		if form==2:
			curve([Vector3(34*s,11,0),Vector3(63*s,44,-4),Vector3(55*s,75,-3),Vector3(76*s,94,5)],[18,14,9,0],cloth,1,Vector3.BACK,9)
	crown(Vector3(0,20,6),41,55,0,stone)
	gem(Vector3(0,42,52),Vector3(14,26,2.73),stone)
	for s:int in [-1,1]:
		joint("bell%d"%s,Vector3(31*s,16,0),"head")
		var pin:=Vector3(77*s,-17,2)
		curve([Vector3.ZERO,Vector3(s*31,24,-3),Vector3(s*56,23,1),Vector3(s*73,6,-4),pin],[23,18,13,9,3.78],cloth,1.0,Vector3.BACK,11)
		c.gloss=0.62
		bead(pin,11.3,trim,14)
		if form==1:
			c.emit=0.96
			curve([pin,Vector3(108*s,-27,4),Vector3(102*s,-46,17),Vector3(130*s,-59,24),Vector3(144*s,-76,17)],[1,4,3,3,0],MINT)
		if form==2:
			joint("wing%d"%s,Vector3(35*s,28,-19))
			for j in 6:
				var spread:=float(6-j)
				var end:=Vector3(s*(77+j*10),111.0-j*25,-14)
				var mid:=Vector3(s*(56+8*j),73-j*16,-33)
				curve([Vector3.ZERO,mid*0.57,mid,end],[20+spread,23,25-j,0],shadow.lerp(cloth,0.15*j),0.52,Vector3.BACK,10)
				curve([Vector3(0,0,12),mid*0.57+Vector3(0,4,13),mid+Vector3(0,2,12),end],[3,4.3,3,0],shine,0.72,Vector3.BACK,7)
			sleeve(Vector3(47*s,44,0),Vector3(77*s,113,-14),13,0.5,SUN,0.4,6)


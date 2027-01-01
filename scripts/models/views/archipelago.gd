extends "res://scripts/models/views/studio.gd"

## The explorer's chart is built from ten separate miniature landscapes.
## Each also has a bare stepping island for the local route below it.
const SKY:=Color("47b3fc")
const VARNISH:=Color("bb3d38")
const HALO:=Color("ffcf3d")
const NILE:=Color("39f7e8")
const NIGHT:=Color("2a1c50")
const SILVER:=Color("82d8ff")
const OPAL:=Color("ecd6ff")
const APRICOT:=Color("ffb342")
const MAGMA:=Color("ff3d26")
const TURF:=Color("47ae26")
const VIOLET:=Color("7d57fc")
const DEEP:=Color("522243")
const PINK:=Color("ff759e")
var ink:Array[Color]
var random:=RandomNumberGenerator.new()

func sculpt()->void:
	bridge()
	for j in 10:
		world=j
		ink=Atlas.palette(j)
		random.seed=9182+j*367
		begin("isle%d"%world)
		island(true)
		begin("bank%d"%world)
		island(false)
		begin("crest%d"%world)
		match world:
			0:windmill()
			1:aztec()
			2:oasis()
			3:vein()
			4:coral()
			5:alps()
			6:spires()
			7:clockwork()
			8:caldera()
			9:observatory()
	frame()

func bridge()->void:
	begin("causeway")
	var rope:=Color("6d3b36")
	for side:int in [-1,1]:
		var z:=side*13.0
		var pins:=PackedVector3Array()
		var cord:=PackedVector3Array()
		for i in 9:
			var u:=float(i)*.125
			var p:=Vector3((u-.5)*100,-9*sin(u*PI),z)
			pins.append(p-Vector3(0,5,0))
			cord.append(p+Vector3(0,11,0))
			if i in [0,4,8]:
				pile(p.x,p.y+5,z,22,1.98,2.2,ROOT,0,6)
				bead(p+Vector3.UP*15,2.59,HALO,7)
			if side==1 and i<8:
				block(p.x+6,p.y,0,11.3,4,31,1.1,LINEN.lerp(STONE,.2+.43*(i%2)),(u-.5)*.49)
				for s:int in [-1,1]:bead(Vector3(p.x+6,p.y+2,11*s),1.4,BRASS,6)
		knot(pins,[2,2,2,2,2,2,2,2,2],rope,1,Vector3.UP,7)
		knot(cord,[1,1,1,1,1,1,1,1,1],LINEN,1,Vector3.UP,6)
	begin("blades")
	for i in 4:
		frame(Vector3.ZERO,Vector3(0,0,i*PI*.5))
		block(0,29,1,4,64,5,1,ROOT)
		block(-5,37,2,15,44,5,2,MILK,.08)
		block(-6,51,3,15,8,6,1,RUBY,.08)
		for j in 4:block(-5,21+8*j,5,13,1.8,2,0,BRASS)
	frame()
	badge(Vector3.ZERO,10,RUBY)
	begin("hand")
	block(0,14,0,4,28,5,2,ROOT)
	oval(Vector3(0,20,1),Vector3(3.2,8,2.8),BRASS)
	badge(Vector3.ZERO,5,RUBY)
	begin("beam")
	gem(Vector3.ZERO,Vector3(17,29,2.8),NILE,7)
	begin("journey")
	tile(TEAL)
	begin("blocked")
	tile(Color("57496d"))
	begin("start")
	tile(SUN)
	begin("record")
	tile(CHERRY)

func tile(tone:Color)->void:
	c.gloss=.25
	c.emit=.21
	pile(0,1,0,17,51,42,NIGHT,4,27)
	pile(0,9,0,13,52,54,tone.darkened(.29),3,29)
	pile(0,16,0,15,47,51,tone,4,30)
	pile(0,21,0,7,43,43,MILK,1.7,30)
	pile(0,24,0,6,37,38,tone.lightened(.18),2.6,30)

func island(large:bool)->void:
	var r:=141.0 if large else 89.0
	var top:=ink[0]
	var grass:=ink[1]
	var lo:=ink[2]
	var earth:=ink[3]
	var core:=ink[4]
	var feature:=ink[5]
	var hard:=world in [2,3,7,8,9]
	var segments:=11 if hard else 19
	c.gloss=.08
	pile(0,-r*.43,0,.62*r,.87*r,.21*r,core,9,segments)
	pile(0,-r*.27,0,.41*r,.96*r,.6*r,earth,11,segments)
	for i in 13:
		var a:=i*TAU/13
		var depth:=random.randf_range(.15,.55)
		var x:=cos(a)*r*.68
		var z:=sin(a)*r*.7
		var p:=Vector3(x,-r*.32,z)
		var col:=core.lerp(earth,random.randf_range(.07,.76))
		if hard:
			sleeve(p+Vector3.UP*r*.13,p+Vector3(-x*.43,-depth*r,-z*.43),.255*r,.054*r,col,4.7,5)
		else:oval(p,Vector3(.229,depth,.206)*r,col,Vector3(-.2*sin(a),0,.22*cos(a)),11,.71)
		if i%2:gem(Vector3(x*1.12,-r*.34,z*1.16),Vector3(.051,.089,.009)*r,feature,6)
	pile(0,-.139*r,0,r*.18,r*1.01,r*.97,lo,4.7,segments)
	pile(0,-.066*r,0,r*.166,r*1.027,r*1.047,grass,5.1,segments)
	pile(0,0,0,r*.093,r*.978,r*1.012,top,3.3,segments)
	for i in 17:
		var a:=i*TAU/17
		var p:=Vector3(cos(a)*r,-r*.061,sin(a)*r)
		var h:=cos(i*13.5+world)
		if not hard:
			oval(p,Vector3(.132,.12+h*.036,.13)*r,grass.lerp(top,.23+.094*h),Vector3.ZERO,10)
		else:
			var b:=Vector3(.183,.107+.05*h,.154)*r
			c.box(p,b,2.7,feature if world==7 and i%3==0 else grass,Vector3(0,-a,.14*h),1)
		if i%3 and i%5 and large:
			dot(p.x*.9,r*.059,p.z*.86,7,5,6,lo,0,7)
			bead(Vector3(p.x*.91,r*.083,p.z*.86),5.4,feature,7)
	if not large:
		for i in [-1,1]:
			for j in 4:
				var p:=Vector3(i*(62+sin(j*3.1)*12),11,j*19-33)
				dot(p.x,p.y,p.z,10,9+7*cos(j*61.0+i),9,lo.lerp(grass,.42))
				bead(p+Vector3(4,8,5),4.3,feature,7)
		return
	for i in 4:
		var a:=i*1.516+1.27
		var rad:=r*(1.09+.075*cos(3*i))
		var p:=Vector3(cos(a)*rad,-46+15*cos(i),sin(a)*rad)
		var s:=10+4*cos(world+61*i)
		oval(p,Vector3(s,s*1.26,s),earth,Vector3.ZERO,8,.68)
		if i%2==0:gem(p+Vector3.UP*s*1.33,Vector3(6,14,.91),feature)

func tree(at:Vector3,s:float,hue:Color)->void:
	var v:=at+Vector3.UP*47*s
	sleeve(at,v,9*s,5*s,ROOT,1,9)
	oval(v,Vector3(24,33,26)*s,hue,Vector3.ZERO,12,.81)
	oval(v+Vector3(-10,12,8)*s,Vector3(15,21,17)*s,hue.lightened(.14))
	for i in 3:bead(v+Vector3(-10+i*9,13*cos(i*4.0),21)*s,5*s,RUBY,7)

func palm(at:Vector3,angle:float,k:float)->void:
	var pt:=at+Vector3(angle*16,89,0)*k
	knot([at,at+Vector3(angle*5,38,3)*k,pt],[10*k,7*k,6*k],BEAM,1,Vector3.BACK,9)
	for i in 8:
		var a:=i*TAU/8
		var off:=Vector3(cos(a),0,sin(a))
		var end:=pt+off*k*51-Vector3.UP*k*(9+14*sin(i*7.9))
		knot([pt,pt+off*27*k+Vector3.UP*18*k,end],[4*k,14*k,.45],TURF if i%2 else LIME,.4,Vector3.UP,9)
	for i in 3:bead(pt+Vector3(-9+i*9,-3+5*cos(3*i),9)*k,7*k,BRASS,9)


func windmill()->void:
	pile(0,61,0,124,39,52,MILK,4,20)
	pile(0,84,0,13,48,48,ROOT,2,20)
	pile(0,98,0,23,42,44,APRICOT,5,20)
	pile(0,141,0,68,4,58,RUBY,3,20)
	pile(0,115,0,15,54,55,VARNISH,2,20)
	bead(Vector3(0,173,0),9,SUN)
	for i in 9:
		frame(Vector3.ZERO,Vector3(0,i*TAU/9,0))
		block(0,58,44,19,23,9,3,ROOT)
		block(0,58,47,12,16,8,2,SEA)
		block(0,58,51,3,16,5,1,MILK)
		block(0,46,48,24,5,8,2,STONE)
	frame()
	block(0,19,49,26,34,11,3,ROOT)
	dot(0,35,49,13,14,7,ROOT)
	block(0,19,54,21,32,8,3,RUBY)
	bead(Vector3(5,23,58),3,LIGHT,8)
	for s:int in [-1,1]:
		tree(Vector3(86*s,0,-18),1.37,TURF)
		tree(Vector3(68*s,0,56),.81,LIME)
		for j in 3:
			dot((62+j*12)*s,13,67+13*sin(3*j),21,14,17,LEAF)
			bead(Vector3((68+j*11)*s,26,70+13*sin(3*j)),5,SNOW if j%2 else HALO)

func aztec()->void:
	for i in 6:
		var s:=145.0-i*13
		block(0,13+i*19,0,s,18,s,5,Color("5f8b68").lerp(TEAL,.11*i))
		block(0,19+i*19,0,s+5,7,s+4,2,Color("b1be61"))
		for j in 2:
			block(0,9+i*19+j*9,108-i*10-j*5,42,9,21,1,LINEN)
	block(0,131,0,57,38,57,3,PINE)
	block(0,152,0,76,15,72,5,SUN)
	block(0,163,0,52,10,46,2,LIME)
	badge(Vector3(0,130,30),18,MINT)
	for s:int in [-1,1]:
		palm(Vector3(91*s,-4,-27),s,1.44)
		tree(Vector3(72*s,0,42),.81,LEAF)
		for j in 4:
			dot(s*(45+j*16),19,72-j*11,16,18,19,LEAF.lerp(PINE,j*.23))
			bead(Vector3(s*(45+j*16),34,75-j*11),7,CHERRY,8)

func oasis()->void:
	for j in 2:
		var s:=1.0 if not j else .72
		frame(Vector3(-29+j*92,0,0),Vector3(0,.61-j*.21,0))
		for i in 9:
			var r:=s*(106-11*i)
			pile(0,s*(6+i*17),0,s*21,r-9,r,Color("ffc454") if i%2 else STONE,1.1,4)
		pile(0,s*157,0,25*s,.1,18*s,SUN,1.6,4)
	frame()
	oval(Vector3(46,8,81),Vector3(65,7,35),SEA)
	oval(Vector3(46,9,81),Vector3(57,7,31),NILE)
	palm(Vector3(91,4,44),1.0,.97)
	palm(Vector3(-82,0,36),-1,.88)
	for i in 3:gem(Vector3(-42+12*i,12,85),Vector3(9,39-7*i,1),NILE,6,Vector3(0,0,.47-.35*i))

func vein()->void:
	for i in 12:
		var angle:=i*1.72
		var h:=86-i*4.65
		var p:=Vector3(cos(angle)*10*i,h*.83,sin(angle)*9*i)
		gem(p,Vector3(38-.82*i,h,4),[NILE,VIOLET,Color("ff7bf8"),Color("56abff")][i%4],6,Vector3(sin(angle)*.45*i*.1,angle,-cos(angle)*.52*i*.1))
	for s:int in [-1,1]:
		oval(Vector3(75*s,8,19),Vector3(49,31,44),NIGHT)
		gem(Vector3(95*s,50,37),Vector3(11,38,2),NILE,7)
		for j in 3:
			var k:=11+4*cos(j*2.9)
			pile(68*s+j*s*13,14+4*j,66,33+j*7,4,6,OPAL)
			dot(68*s+j*s*13,31+7*j,66,k,k*.62,k,VIOLET if j%2 else NILE)

func coral()->void:
	oval(Vector3.ZERO,Vector3(123,17,120),Color("1fcdeb"))
	for s:int in [-1,1]:
		for i in 3:
			var p:=Vector3((89-13*i)*s,7,30-24*i)
			var q:=p+Vector3((24-13*i)*s,41+i*21,11)
			knot([p,q-Vector3(0,27,5),q],[10,7,5],PINK,1,Vector3.BACK,10)
			bead(q,6,CHERRY)
			sleeve(q-Vector3(0,22,0),q+Vector3(s*14,-11,6),4,5,CHERRY,1)
			bead(q+Vector3(s*14,-11,6),6,PINK)
		pile(40*s,64,-36,128,14,23,TEAL,3,14)
		pile(40*s,145,-36,48,.5,20,SILVER,2,14)
		pile(40*s,121,-36,11,21,21,MILK)
		bead(Vector3(40*s,165,-36),7,SUN)
	block(0,48,-32,67,86,47,10,Color("3166ae"))
	block(0,98,-32,86,22,55,6,NILE)
	gem(Vector3(0,128,-32),Vector3(15,35,3.8),LIGHT)
	for i in range(-4,5):
		frame(Vector3(0,0,55),Vector3(0,0,.27*i))
		dot(0,45,-abs(i)*3,12,34,16,Color("ff47af").lightened(.09*abs(i)))
	frame()
	dot(0,23,66,65,21,45,Regalia.BERRY)
	Regalia.pearl(c,Vector3(0,48,69),23)

func alps()->void:
	for i in 3:
		var h:=162-34*i
		var x:int=[2,67,-69][i]
		var z:=-27+13*i
		pile(x,.5*h,z,h,5,71,Color("5990de"),4,8)
		pile(x,.735*h,z,h*.64,2,49,MILK,3,8)
		pile(x,h*.83,z+5,h*.48,2,34,SNOW,4,8)
	for side:int in [-1,1]:
		for i in 2:alpine(side*(66+i*29),0,61-15*i,81-15*i,PINE,SNOW)
	block(0,36,65,87,64,62,7,ROOT)
	for i in 3:
		block(25*(i-1),32,98,13,26,7,2,APRICOT)
		block(25*(i-1),33,102,2,27,4,1,MILK)
	for s:int in [-1,1]:
		block(s*24,76,66,67,13,86,4,SNOW,-s*.55)
		block(s*24,67,66,67,9,86,4,BEAM,-s*.55)

func spires()->void:
	for i in 5:
		var x:int=[0,38,-42,79,-82][i]
		var h:=146-19*i
		var z:=-17+i*7
		pile(x,h*.47,z,h,16,24,OPAL,3.1)
		pile(x,h*.84,z,h*.25,16,17,SNOW,2)
		pile(x,h*.95,z,11,22,22,HALO,2)
		pile(x,h+16,z,45,1.5,23,SKY,1)
		bead(Vector3(x,h+41,z),6,HALO)
		block(x,h*.77,z+18,7,17,3,1,VIOLET)
	for i in 12:
		var a:=i*.53
		dot(99*cos(a),8,91*sin(a),42,25+14*sin(i*7.0),41,SNOW if i%3 else OPAL,0,10)
	for s:int in [-1,1]:
		tree(Vector3(s*46,7,62),.97,PINK)
	crown(Vector3(0,46,81),23,32,.16,NILE)


func clockwork()->void:
	var steel:=Color("495272")
	block(0,81,0,89,162,71,7,steel)
	for i in 6:
		block(0,9+i*28,0,97,11,77,5,SUN)
		for s:int in [-1,1]:
			block(s*16,20+i*28,34,11,22,6,2,APRICOT)
	plate(0,112,41,23,48,48,NIGHT,26)
	plate(0,112,52,19,43,43,HALO,26)
	plate(0,112,62,7,37,37,MILK,26)
	for i in 12:
		var a:=i*PI/6
		bead(Vector3(29*cos(a),112+29*sin(a),66),3.7 if i%3==0 else 2.4,BRASS,8)
	for s:int in [-1,1]:
		for i in 2:
			var x:=(61+32*i)*s
			var h:=86+23*sin(21*i+s)
			pile(x,h*.46,0,h,12,23,ROOT,2)
			pile(x,h,0,14,19,19,SUN,3)
			pile(x,h-19,0,10,16,16,CHERRY,2)
		for j in 3:
			dot(84*s+j*3,105+22*j,0,19+j,16,21,Color("ffdb9a").lerp(MILK,.3*j))
		var p:=Vector3(65*s,37,69)
		frame(p,Vector3(0,0,.13*s))
		plate(0,0,0,9,27,27,NIGHT)
		plate(0,0,5,11,24,24,BRASS)
		for j in 9:
			var a:=j*TAU/9.0
			block(26*cos(a),26*sin(a),6,13,9,12,2,HALO,a)
		badge(Vector3(0,0,9),16,NILE)
	frame()

func caldera()->void:
	pile(0,56,0,112,53,112,NIGHT,4,9)
	pile(0,87,0,72,48,86,DEEP,3,9)
	pile(0,116,0,15,51,60,MAGMA,5,12)
	pile(0,126,0,6,44,55,APRICOT,2,12)
	c.emit=.39
	for j in 7:
		var a:=j*TAU/7
		var m:=Vector3(cos(a),0,sin(a))
		knot([Vector3.UP*123+m*44,Vector3.UP*101+m*73,Vector3.UP*66+m*86,Vector3.UP*31+m*101,Vector3.UP*10+m*112],
			[13,10,12,8,7],MAGMA,1,Vector3.UP,7)
		sleeve(Vector3.UP*103+m*28,Vector3.UP*(154+28*sin(j*6.9))+m*67,11,2,SUN)
		bead(Vector3.UP*(160+28*sin(j*6.9))+m*74,9,MAGMA)
		if j%2==0:gem(m*114+Vector3.UP*26,Vector3(19,49,2.4),CHERRY)
	c.emit=0
	for i in 7:
		var a:=TAU*i/7
		dot(28*cos(a),154+12*cos(i*7.7),19*sin(a)-24,31,26,32,DEEP.lerp(Color("96424e"),.2+.22*cos(a)))

func observatory()->void:
	oval(Vector3(0,41,0),Vector3(88,22,86),VIOLET)
	pile(0,27,0,49,72,119,NIGHT,7,12)
	pile(0,23,0,9,88,103,NILE,1,12)
	frame(Vector3(0,119,0),Vector3(.34,-.3,-.24))
	bead(Vector3.ZERO,52,Color("532eb9"),22)
	oval(Vector3(0,11,0),Vector3(52,13,52),Regalia.BERRY)
	oval(Vector3(0,-16,0),Vector3(51,9,51),Regalia.POOL)
	oval(Vector3(-10,29,26),Vector3(16,14,18),VIOLET)
	c.emit=.39
	pile(0,7,0,7.7,99,99,HALO,1,36)
	pile(0,-4,0,6.3,112,112,PINK,1,36)
	c.emit=0
	for i in 7:
		var a:=i*TAU/7
		bead(Vector3(119*sin(a),5,119*cos(a)),11+6*sin(3*i),NILE if i%2 else LIGHT,9)
	frame()
	for i in 5:gem(Vector3((i-2)*39,43+17*sin(i*10),91-8*pow(i-2,2)),Vector3(12,33,1.9),NILE if i%2 else VIOLET,6,Vector3(0,0,-.17*(i-2)))

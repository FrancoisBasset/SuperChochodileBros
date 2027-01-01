extends "res://scripts/models/views/studio.gd"

const DARK:=Color("153960")
const INDIGO:=Color("3567ad")
const AQUA:=Color("21c5ce")
const SAGE:=Color("4281a0")
const REEF:=Color("ea5276")
const BLUSH:=Color("ffb894")
const KELP:=Color("107c7e")
const ROCKS:=[DARK,SAGE,INDIGO]

func sculpt()->void:
	wreck()
	temple()
	medusa()
	nautilus()
	ray()
	kelp()
	spire()

func wreck()->void:
	begin("wreck")
	knoll(83,-38,-61,557,373,ROCKS)
	frame(Vector3(0,0,-13),Vector3(-0.02,0.27,0.29))
	knot([Vector3(0,-153,0),Vector3(0,-112,0),Vector3(0,-37,0),Vector3(0,61,0),Vector3(0,63,0)],[1,251,322,391,1],ROOT,0.37,Vector3.BACK,17)
	for j in 4:
		var r:=float(278+j*42)
		var y:=-78+j*43
		knot([Vector3(0,y-7,0),Vector3(0,y+7,0)],[r,r+8],STONE,0.37,Vector3.BACK,17)
	for j in 7:
		var a:=0.311*(j-3)
		var x:=333*sin(a)
		var z:=124*cos(a)
		plate(x,0,z,29,25,24,SUN,9)
		plate(x,0,z+14,21,19,21,DARK,9)
	for s:int in [-1,1]:
		var x:=s*179
		pile(x,196+s*16,0,323+s*87,8,16,BEAM)
		block(x,298+s*71,0,243,21,19,6,BEAM,0.14*s)
		for j in 5:
			var w:=43*(j-2.0)
			var h:=129+52*sin(j*6.394)
			block(x+w,290+s*71-h/2,21,45,h,14,3,LINEN if j!=3 else TEAL)
			dot(x+w,290+s*71-h/2,34,23,h/2+6,21,LINEN if j!=3 else TEAL,0,8)
		sleeve(Vector3(x,282+53*s,17),Vector3(s*311,58,8),4,5,ROOT,0,6)
		sleeve(Vector3(x,282+53*s,17),Vector3(s*29,58,8),4,5,ROOT,0,6)
	curve([Vector3(179,383,0),Vector3(0,216,-2),Vector3(-179,313,0)],[4,5,4],INK,1,Vector3.BACK,7)
	frame()
	knoll(-117,-119,148,411,348,ROCKS)

func temple()->void:
	begin("sunken")
	knoll(0,-62,-93,488,377,ROCKS)
	frame(Vector3(-65,76,0),Vector3(0,0,0.14))
	stones(172,77,11,SAGE,116,INDIGO)
	for s:int in [-1,1]:
		plate(175*s,-16,66,21,27,34,STONE)
		plate(175*s,-16,86,26,19,27,AQUA)
	for j in 5:
		dot((j-2.0)*33,209-8*abs(j-2),64,26,64,18,AQUA if j%2 else FRESH,0.47*(2-j),9)
	frame()
	for s:int in [-1,1]:
		var x:=s*298
		frame(Vector3(x,12,0),Vector3(0,0,-0.18*s))
		pile(0,9,0,504,59,86,INDIGO,4,9)
		for j in 5:pile(0,249-j*17,0,24,97-j*7,92-j*7,STONE if j==2 else SAGE,3,9)
		for i in 5:
			var u:=(i-2)*0.63
			pile(61*sin(u),59,62*cos(u),257,8,13,DARK,3,6)
	frame()
	knoll(197,-124,112,388,316,ROCKS)

func medusa()->void:
	begin("jelly")
	c.emit=0.41
	dot(0,49,0,107,79,99,REEF,0,17)
	dot(0,67,0,103,71,93,BLUSH,0,13)
	c.emit=0.84
	for j in 12:
		var a:=TAU*j/12.0
		dot(86*cos(a),18+6*sin(3*a),83*sin(a),29,33,26,REEF.lerp(BLUSH,j%2*0.49),0,8)
	for j in 7:
		var x:=(j-3)*26.0
		dot(x,87+21*cos(j*2.9),74*cos(x*.012),11,9,13,MILK,0,8)
	begin("tendrils")
	c.emit=0.53
	for j in 7:
		var x:=(j-3)*25.0
		var b:=153+52*sin(j*1.72)
		var z:=21*sin(2.44*j)
		curve([Vector3(x,0,z),Vector3(x+14,-.38*b,z),Vector3(x-12,-0.68*b,z),Vector3(x+9,-b,z)],[6,9,6,2],BLUSH if j%2 else REEF,0.54,Vector3.BACK,6)
		bead(Vector3(x+9,-b,z),8,FRESH,7)

func nautilus()->void:
	begin("nautilus")
	knoll(-96,15,-42,467,353,ROCKS)
	for j in 9:
		var b:=j*TAU/9
		dot(-114*sin(b),131+111*cos(b),0,67,122,89,REEF if j%2 else BLUSH,b,12)
	plate(0,142,71,61,178,188,BLUSH,28)
	var p:=PackedVector3Array()
	var rr:=PackedFloat32Array()
	for i in 54:
		var a:=i*0.32
		var r:=i*3.23
		p.append(Vector3(r*sin(a),142+r*cos(a),104))
		rr.append(3+i*0.39)
	knot(p,rr,REEF,0.67,Vector3.BACK,8)
	knoll(131,-63,162,362,322,ROCKS)

func ray()->void:
	begin("manta")
	c.gloss=0.175
	oval(Vector3.ZERO,Vector3(144,37,103),INDIGO,Vector3.ZERO,16)
	dot(-32,-12,8,122,31,104,Color("afe9ed"),0,12)
	dot(-41,9,16,104,31,102,DARK,0,12)
	curve([Vector3(64,4,0),Vector3(164,-13,13),Vector3(279,-66,15),Vector3(333,-43,-4)],[29,14,7,0.8],INDIGO)
	for s:int in [-1,1]:
		sleeve(Vector3(-112,3,36*s),Vector3(-183,22,44*s),23,7,INDIGO)
		bead(Vector3(-109,19,s*65),10,INK)
		bead(Vector3(-113,21,s*73),4,MILK,7)
		for k in 6:
			var x:=31*k-97
			dot(x,35-0.002*x*x,39*s,9,4,7,FRESH,0,7)
	begin("flipper")
	knot([Vector3(0,0,-17),Vector3(0,0,59),Vector3(19,18,119),Vector3(66,41,194),Vector3(124,67,262)],[94,86,61,29,0.7],INDIGO,0.19,Vector3.UP,11)
	for p:Vector3 in [Vector3(-23,14,39),Vector3(-37,14,71),Vector3(-22,19,99),Vector3(24,28,119),Vector3(47,37,156)]:
		oval(p,Vector3(11,5,7),AQUA,Vector3.ZERO,7)

func kelp()->void:
	begin("forest")
	knoll(-68,-81,-71,411,394,ROCKS)
	for j in 8:
		var b:=(j-3.5)*73
		var h:=320+97*sin(j*4.68)
		var t:=sin(j*3.91)
		var foot:=Vector3(b,-116,j*13)
		var tendril:=[foot,foot+Vector3(91*t,h*0.32,0),foot+Vector3(-42*t,h*0.64,0),foot+Vector3(17*t,h,0)]
		var hue:=KELP.lerp(AQUA,j*0.046)
		curve(tendril,[24,14,9,3],hue,0.5)
		for i in 3:
			var p:Vector3=tendril[i+1]
			var s:=1.0 if (j+i)%2 else -1.0
			dot(p.x+29*s,p.y+29,p.z,59,18,7,hue.lightened(0.13),0.84*s,9)
			dot(p.x-27*s,p.y+43,p.z,64,13,9,hue,-1.03*s,9)

func spire()->void:
	begin("pharos")
	knoll(0,-9,-41,348,373,ROCKS)
	pile(0,171,-19,372,77,131,Color("a8dcf1"),8,13)
	for j in 3:
		pile(0,91+106*j,-19,55,123-j*15,129-j*15,REEF,2,13)
		plate(0,49+106*j,104-j*16,24,17,19,DARK)
	pile(0,356,-19,31,109,96,INDIGO,4,13)
	pile(0,459,-19,54,24,99,INDIGO,6,13)
	pile(0,491,-19,25,11,21,STONE)
	c.emit=0.89
	dot(0,403,-19,69,55,66,LIGHT,0,13)
	c.emit=0.19
	for s:int in [-1,1]:pile(s*67,403,-19,96,9,12,BEAM,2,7)
	knoll(69,-91,154,344,337,ROCKS)

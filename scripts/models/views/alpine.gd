extends "res://scripts/models/views/studio.gd"

const RIME:=Color("d4f4ff")
const FLAKE:=Color("b8e3ff")
const BLUE:=Color("2965ac")
const GLACIER:=Color("4696d8")
const PLUM:=Color("533765")
const SPRUCE:=Color("187796")
const REEF:=Color("ff8097")
const IVORY:=Color("ffdf73")
const DARK:=Color("24213e")
const SNOWCAP:=[GLACIER,RIME,FLAKE]

func sculpt()->void:
	woods()
	gondolas()
	icefalls()
	castle()
	guardian()
	post()

func woods()->void:
	begin("group")
	knoll(0,-38,-123,523,411,SNOWCAP)
	for j in 9:
		var h:=261+115*sin(2.42*j)
		var x:=(j-4)*82
		alpine(x,6-4*(j-4)*(j-4),49*cos(j),h,SPRUCE if j%2 else BLUE,RIME)
	knoll(-211,-98,126,361,317,SNOWCAP)
	begin("ski")
	knoll(-123,0,-203,517,418,SNOWCAP)
	for j in 4:
		var x:=228+j*61
		alpine(x,11-25*j,-115,251-33*j,SPRUCE,SNOW)
	for j in 5:
		var x:=-338+107*j
		var h:=101+34*j
		block(x,h*0.36,0,20,h*1.56,23,4,BEAM)
		block(x-29,h*0.86,0,14,106,22,4,ROOT,0.64)
	block(-112,171,0,617,35,102,7,ROOT,0.324)
	block(-118,196,0,635,28,144,11,SNOW,0.324)
	block(146,264,0,101,43,122,6,RUBY.lerp(BEAM,0.37))
	block(144,289,0,114,25,133,6,RIME)
	pile(145,343,37,106,5,7,ROOT)
	block(194,382,42,99,47,6,2,RUBY,-0.17)
	block(173,387,46,16,43,6,2,LINEN,-0.17)

func gondolas()->void:
	begin("tower")
	for s:int in [-1,1]:
		block(s*71,-16,0,32,578,31,5,BLUE,-0.055*s)
		for j in 3:
			block(0,164-153*j,0,21,206,16,3,SPRUCE,0.73*s)
		plate(s*84,298,31,24,36,37,PLUM)
		plate(s*84,298,57,31,20,19,BEAM)
	block(0,256,2,253,43,29,5,PLUM)
	block(0,283,3,251,18,38,7,RIME)
	knoll(-17,-62,0,455,317,SNOWCAP)
	begin("wire")
	block(0,0,0,2308,9,13,3,PLUM)
	begin("gondola")
	plate(0,-3,9,21,24,24,BLUE)
	block(0,-41,18,21,84,21,3,BEAM)
	block(0,-163,0,206,169,149,28,RUBY)
	block(0,-135,0,214,77,157,24,PLUM)
	for j in 3:
		block(61*(j-1),-136,78,49,56,9,4,SEA)
		block(61*(j-1)-11,-133,83,9,49,4,2,FLAKE,-0.31)
	block(0,-187,0,212,15,155,4,STONE)
	block(0,-77,0,217,27,156,9,BEAM)
	block(0,-65,0,221,24,164,9,SNOW)
	plate(0,-212,78,14,19,22,IVORY)
	for s:int in [-1,1]:
		block(0,-255,53*s,244,11,14,4,PLUM)
		block(98*s,-248,53,24,11,14,4,PLUM,0.54*s)

func icefalls()->void:
	begin("icefalls")
	for j in 9:
		var w:=77+19*sin(j*27)
		var high:=342+62*sin(j*7.61)
		var x:=(j-4)*71
		var z:=29*sin(j*2.6)
		pile(x,-71,z,high*2+166,w,w*1.24,GLACIER.lerp(SPRUCE,j*0.036),7,8)
		pile(x,high-103,z+28,241,w*0.67,w*0.54,BLUE,5,8)
		pile(x,high+21,z+11,71,w+11,w+14,FLAKE,11,7)
		dot(x,high+61,z+21,w+24,44,w+37,RIME,0,9)
		for k in 3:
			var h:=145+99*sin(k*8.15+j*2)
			pile(x+43*(1-k),high-h*0.5+25,z+81,h,29,0.9,RIME if k==1 else Color("94eaff"),0,6)

func castle()->void:
	begin("chateau")
	knoll(77,0,0,483,351,SNOWCAP)
	for i in 5:
		var x:=(i-2.0)*132
		var y:=313-75*absf(i-2)
		var z:=-156+44*absf(i-2)
		pile(x,11,z,2*y,76,121,GLACIER,3,8)
		pile(x,y-14,z,51,89,82,RIME,9,8)
		pile(x,y+15,z,32,92,107,BLUE,4,8)
		pile(x,y*1.08+69,z,y*0.31+136,0.6,98,FLAKE if i%2 else RIME,0,8)
		pile(x,y*1.25+137,z,51,1.3,11,STONE,1,7)
		bead(Vector3(x,y*1.25+156,z),11,IVORY,7)
		for j in 3:
			var xx:=x+34*(j-1)
			block(xx,y-76,z+71,23,48,21,4,BLUE)
			block(xx,y-75,z+82,13,34,11,4,FRESH)
	frame(Vector3(0,26,95))
	stones(79,35,9,BLUE,83,FLAKE)
	frame()
	knoll(24,-132,148,487,351,SNOWCAP)

func guardian()->void:
	begin("snowcat")
	knoll(-41,-53,0,449,396,SNOWCAP)
	dot(0,53,-53,171,173,161,SNOW,0,17)
	for s:int in [-1,1]:
		frame(Vector3(77*s,295,-66),Vector3(0,0,-0.36*s))
		pile(0,0,0,119,1,66,RIME,2,5)
		pile(0,0,16,97,5,57,Color("ff7c89"),2,5)
		frame()
		dot(s*188,73+33*s,0,68,156,71,FLAKE,0.18*s,10)
		dot(s*193,153+33*s,13,73,91,77,SNOW,-0.14*s,12)
		dot(s*190,175+33*s,83,43,41,17,REEF,0,9)
	dot(0,244,-66,143,128,131,RIME,0,17)
	for s:int in [-1,1]:
		dot(s*59,255,52,17,19,17,DARK,0,8)
		dot(s*31,213,64,39,32,27,SNOW,0,10)
		dot(s*96,218,29,21,11,14,REEF,0,8)
	dot(0,225,84,22,12,17,ROOT,0,9)
	dot(0,149,-15,163,36,147,RUBY,0,17)
	block(81,89,133,54,151,23,11,RUBY,0.29)
	block(95,47,146,52,22,24,7,IVORY,0.29)
	knoll(-34,-108,113,407,391,SNOWCAP)

func post()->void:
	begin("hostel")
	knoll(-8,-33,-104,432,367,SNOWCAP)
	block(0,22,-68,423,229,203,21,BEAM)
	block(0,171,-68,439,132,268,16,RUBY)
	block(0,222,-68,464,61,277,19,RIME)
	for i in 10:
		var x:=float(i-4.5)*39
		var y:=167+23*sin(4.7*i)
		dot(x,y,66,33,247-y,39,SNOW,0,9)
	for i in 5:
		var x:=float(i-2)*79
		block(x,64,41,57,72,17,4,ROOT)
		block(x,64,55,43,61,11,3,IVORY)
		block(x,64,63,7,61,6,2,ROOT)
		block(x,64,63,43,7,6,2,ROOT)
		block(x,29,71,59,12,21,4,SNOW)
	for s:int in [-1,1]:
		block(s*157,273,0,54,118,52,6,ROOT)
		block(s*157,324,0,71,29,73,7,SNOW)
		alpine(s*294,-71,9,279-55*s,SPRUCE,RIME)
	knoll(-71,-122,106,417,371,SNOWCAP)

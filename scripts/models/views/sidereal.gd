extends "res://scripts/models/views/studio.gd"

const BLUE:=Color("328bf9")
const DEEP:=Color("281054")
const SPECTRUM:=Color("6450c9")
const HAZE:=Color("9d69f1")
const CYAN:=Color("35e3ff")
const ORANGE:=Color("ffc469")
const ROSE:=Color("e961ac")
const PEBBLE:=Color("6b5fa9")
const STONE_BLUE:=Color("3c3587")

func sculpt()->void:
	eclipse()
	satellite()
	vessel()
	palace()
	sundial()
	arch()

func orbit(r:float,w:float,hue:Color,u:=TAU,n:=48)->void:
	var path:=PackedVector3Array()
	var rr:=PackedFloat32Array()
	for i in n+1:
		var theta:=i*u/n
		path.append(Vector3(r*sin(theta),0,r*cos(theta)))
		rr.append(w)
	knot(path,rr,hue,0.51,Vector3.UP,7)

func eclipse()->void:
	begin("eclipse")
	c.gloss=0.07
	c.emit=0.9
	plate(0,0,0,34,152,152,ROSE,36)
	bead(Vector3(0,0,1),146,DEEP,31)
	c.emit=0.31
	for j in 23:
		var a:=TAU*j/23
		var b:=32*sin(j*14.64)
		dot(-sin(a)*198,cos(a)*198,0,8,56+b,12,ORANGE.lerp(ROSE,j/23.0),a+0.38,8)
	begin("sheath")
	c.emit=0.51
	orbit(151,21,HAZE)
	orbit(167,6,ORANGE)
	orbit(184,3,CYAN)
	orbit(203,9,SPECTRUM)
	for j in 11:
		var a:=TAU*j/11
		bead(Vector3(186*sin(a),0,186*cos(a)),11,CYAN if j%2 else ROSE,7)

func satellite()->void:
	begin("station")
	pile(0,0,0,321,57,51,PEBBLE,5,11)
	dot(0,-14,0,114,97,131,DEEP,0,15)
	dot(0,-21,0,121,56,112,ROSE,0,18)
	pile(0,66,0,27,99,93,ORANGE,4,11)
	pile(0,108,0,31,76,71,HAZE,4,11)
	pile(0,257,0,209,5,11,PEBBLE,3,7)
	bead(Vector3(0,365,0),21,CYAN)
	c.gloss=0.24
	for s:int in [-1,1]:
		block(s*191,0,0,248,14,26,4,ORANGE)
		for j in 3:
			var x:=s*(149+j*77)
			block(x,0,0,78,172,26,7,ORANGE)
			block(x,0,17,69,154,16,6,STONE_BLUE)
			for i in 4:
				block(x,(i-1.5)*39,26,54,32,8,3,BLUE if s==1 else SPECTRUM)
	begin("meteor")
	c.gloss=0.27
	for i in 14:
		var a:=i*2.347
		var w:=39+12*cos(i*2.34)
		oval(Vector3(61*cos(a),58*sin(a),35*sin(a*2.4)),Vector3(w,w*0.71,w*.93),PEBBLE.lerp(DEEP,i*0.061),Vector3(a,0,a),7,0.63)
		if i%2==0:
			gem(Vector3(55*cos(a),59*sin(a),63),Vector3(12,21,3),ROSE,5,Vector3(a,0,0))

func vessel()->void:
	begin("cruiser")
	dot(0,0,0,276,53,56,PEBBLE,0,16)
	dot(-78,29,0,131,71,77,SPECTRUM,0,16)
	dot(-78,43,0,112,61,73,CYAN,0,14)
	for s:int in [-1,1]:
		knot([Vector3(121,49*s,0),Vector3(181,58*s,0),Vector3(256,126*s,0),Vector3(361,133*s,0)],[42,37,29,0.5],HAZE,0.64)
		dot(188,s*71,16,101,41,61,DEEP,0,13)
		dot(296,s*71,16,61,29,53,ROSE,0,13)
	for j in 8:
		plate((j-4)*43,-11,53,20,16,14,ORANGE)
	c.emit=0.86
	for s:int in [-1,1]:dot(341,s*71,11,58,14,19,CYAN,0,11)
	begin("comet")
	c.emit=.69
	sleeve(Vector3(-16,0,0),Vector3(425,0,0),64,0,SPECTRUM)
	dot(-3,0,0,71,64,69,CYAN,0,15)
	for i in 7:
		var a:=TAU*i/7
		sleeve(Vector3(-3,51*cos(a),51*sin(a)),Vector3(227+124*sin(a),71*cos(a),63*sin(a)),18,0.0,HAZE if i%2 else FRESH,0,7)

func palace()->void:
	begin("void_hall")
	pile(0,0,0,117,302,236,STONE_BLUE,9,13)
	pile(0,-65,0,51,258,231,HAZE,6,11)
	pile(0,-159,0,144,234,1,DEEP,5,13)
	pile(0,54,0,29,321,319,ORANGE,4,14)
	for j in 5:
		var x:=(j-2.0)*111
		var h:=429-103*absf(j-2)
		var z:=71*sin(j*2.81)
		pile(x,h*.5,z,h,59,86,SPECTRUM,6,7)
		pile(x,h-27,z,56,61,81,HAZE,5,7)
		pile(x,h+33,z,76,11,93,DEEP,4,7)
		pile(x,h+117,z,171,0.5,26,ORANGE,0,6)
		for i in 3:
			block(x+28*(i-1),h-83,z+63,19,66,14,3,DEEP)
			block(x+28*(i-1),h-77,z+69,8,46,9,3,CYAN)
		c.emit=0.6
		bead(Vector3(x,h+169,z),11,ROSE,7)
		c.emit=0
	block(0,67,179,174,197,101,11,DEEP)
	block(0,116,237,76,76,23,11,ROSE,PI/4)

func sundial()->void:
	begin("astrolabe")
	orbit(298,14,ORANGE)
	orbit(272,25,PEBBLE)
	orbit(231,9,CYAN,3.98)
	for i in 18:
		frame(Vector3.ZERO,Vector3(0,i*TAU/18.0,0))
		block(0,0,275,19,19,53,4,DEEP)
		block(0,0,313,32,33,33,7,HAZE if i%3 else ROSE,PI/4)
		if i%3==0:gem(Vector3(0,0,361),Vector3(22,46,5),ORANGE,6,Vector3(1.57,0,0))
	frame()
	begin("iris")
	dot(0,0,0,116,116,116,ROSE,0,23)
	dot(0,0,39,89,87,111,DEEP,0,18)
	c.emit=0.7
	dot(0,0,106,38,33,54,ORANGE,0,13)

func arch()->void:
	begin("shards")
	for j in 7:
		var a:=(j-3.0)*0.39
		var p:=Vector3(254*sin(a),161*cos(a),48*sin(a*4.86))
		frame(p,Vector3(0,0,-0.87*a))
		block(0,0,0,103,71,101,7,SPECTRUM)
		block(0,0,0,112,32,126,6,HAZE)
		block(0,0,66,36,36,17,5,ORANGE,PI/4)
		pile(0,71,0,103,1,29,DEEP,1,5)
	frame()
	for s:int in [-1,1]:
		for i in 4:
			var x:=(323-29*sin(2.4*i))*s
			var y:=-191+67*i
			block(x,y,0,114,62,132,7,STONE_BLUE,0.22*sin(i*s))
			block(x,y,51,107,21,53,7,CYAN,-0.06*i)

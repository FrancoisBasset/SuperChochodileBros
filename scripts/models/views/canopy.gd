extends "res://scripts/models/views/studio.gd"

const JADE:=Color("177661")
const FERN:=Color("58bd57")
const BARK:=Color("713338")
const SUNSET:=Color("ff7c32")
const ANCIENT:=Color("76a083")
const KEYS:=Color("eac878")
const GROW:=[JADE,FERN,LEAF]

func sculpt()->void:
	village()
	terraces()
	idol()
	rapids()
	seeds()
	cascade(Color("00bac7"),Color("cafff1"))

func bole(x:float,y:float,z:float,r:float,h:float,leaves:=true)->void:
	var foot:=Vector3(x,y,z)
	var offset:=Vector3(0,h,0)
	var lobe:=Vector3(r*1.12,h*0.49,0)
	knot([foot+Vector3.DOWN*470,foot,foot+lobe,foot+lobe*0.43+offset*0.51,foot+offset],[r*1.61,r,r*0.76,r*0.74,r*0.46],BARK,0.81)
	for s:int in [-1,1]:
		var branch:=Vector3(s*r*2.7,h*(0.78+s*0.147),0)
		knot([foot+lobe*0.6,foot+lobe,foot+branch-Vector3.UP*71,foot+branch],[r*0.81,r*0.67,r*0.48,r*0.38],ROOT)
		if leaves:
			var p:=foot+branch
			oval(p,Vector3(r*2.7,72,r*1.7),PINE,Vector3(0,0,s*0.15),11)
			oval(p+Vector3.UP*43,Vector3(r*2.36,94,r*1.89),JADE,Vector3(0,0,s*0.17),11)
	for j in 3:
		sleeve(foot+Vector3(r*(j-1)*1.6,-135,r),foot+Vector3(r*(j-1)*0.46,h*0.59,r*0.5),r*0.41,r*0.12,BEAM,2,6)
	if leaves:
		for j in 7:
			var p:=foot+offset+Vector3((j-3)*r,62*cos(j*2.816),38*sin(j*4.3))
			oval(p,Vector3(r*1.61,93,r*1.81),[LEAF,FERN,JADE][j%3],Vector3.ZERO,10)

func hut(pos:Vector3,k:float,hue:Color)->void:
	c.frame=Transform3D(Basis(Vector3.UP,0.19).scaled_local(Vector3.ONE*k),pos)
	pile(0,0,0,31,179,161,BEAM,4,16)
	pile(0,12,0,24,167,172,KEYS,2,16)
	pile(0,76,0,137,123,128,STONE,4,14)
	pile(0,119,0,21,139,138,BARK,3,14)
	pile(0,160,0,98,97,171,hue,3,15)
	pile(0,219,0,103,7,137,hue.lightened(0.06),6,15)
	pile(0,254,0,59,3,106,FERN,8,13)
	for s:int in [-1,1]:
		plate(82*s,76,91,21,22,25,BARK,9)
		plate(82*s,76,104,16,15,16,LIGHT,9)
		block(145*s,40,29,9,71,13,3,ROOT)
	block(0,55,126,69,105,19,7,BARK)
	block(0,55,133,54,94,15,4,ROOT)
	block(0,61,143,41,71,12,4,LINEN)
	block(0,62,151,7,79,6,2,BEAM)
	for i in 12:
		var a:=TAU*i/12.0
		dot(sin(a)*139,149,cos(a)*139,34,41,36,hue,-0.75*sin(a),9)
	frame()

func village()->void:
	begin("outpost")
	bole(-167,-150,-104,76,451)
	bole(309,-341,-4,54,343)
	hut(Vector3(-99,134,38),0.97,SUNSET)
	hut(Vector3(289,-52,101),0.63,RUBY)
	var v:=Vector3(256,-21,167)
	trail(Vector3(-26,181,96),v,71,8,[RUBY,SUN,MILK,TEAL],ROOT,0.75)
	for j in 14:
		var t:=j/13.0
		var p:=Vector3(17,114,49).lerp(Vector3(288,-58,113),t)
		p.y-=178*(t-t*t)
		block(p.x,p.y,p.z,27,17,107,4,ROOT,-0.94+t*0.8)
	for s:int in [-1,1]:
		curve([Vector3(-8,152,70+s*61),Vector3(98,33,78+s*61),Vector3(251,-27,131+s*61)],[4,4,4],KEYS)
	knoll(-171,-96,131,387,387,GROW)

func terraces()->void:
	begin("temple")
	knoll(-38,32,-138,538,396,GROW)
	for i in 6:
		var w:=706-77*i
		var y:=i*48
		block(0,y,-96,w,56,247,11,ANCIENT)
		block(0,y+19,-96,w+23,22,262,6,JADE)
		block(0,y+24,49,126,13,53,4,KEYS)
		if i<4:
			for j in 4:
				var pos:=Vector3(w*.5-46-j*35,y+7,37)
				oval(pos,Vector3(33,27,24),FERN if j==0 else LEAF,Vector3.ZERO,9)
			block(-144,y+4,38,44,19,27,3,LEAF)
	block(0,301,-99,203,104,157,12,JADE)
	for s:int in [-1,1]:
		pile(84*s,295,-23,91,24,31,ANCIENT,2,7)
		pile(84*s,331,-23,27,32,31,KEYS,3,7)
	block(0,300,-17,84,86,17,6,PINE)
	block(0,374,-96,281,43,223,12,ANCIENT)
	block(0,397,-96,297,23,227,6,JADE)
	plate(0,382,32,26,38,38,KEYS)
	block(0,382,49,35,35,19,5,SUNSET,PI/4)
	knoll(-321,-49,88,278,382,GROW)

func idol()->void:
	begin("mask")
	knoll(46,-43,-66,498,367,GROW)
	frame(Vector3.ZERO,Vector3(0,0.25,0))
	block(0,111,0,301,378,233,54,ANCIENT)
	block(0,188,107,257,108,33,26,JADE)
	block(0,94,114,246,79,47,19,PINE)
	for s:int in [-1,1]:
		plate(66*s,186,131,32,37,42,KEYS)
		plate(66*s,186,145,22,23,31,PINE)
		plate(66*s,186,157,20,14,18,TEAL)
		block(63*s,230,138,121,39,44,7,ANCIENT,0.25*s)
		plate(s*164,154,56,46,57,51,KEYS)
		block(s*166,153,81,44,44,14,6,FERN,PI/4)
		for j in 2:
			block((19+j*44)*s,111,139,28,44,21,5,MILK)
			block(s*88,69,142,38,34,19,8,LINEN)
	block(0,163,156,58,87,56,18,ANCIENT)
	block(0,287,0,372,45,282,13,JADE)
	for j in 7:
		dot(46*(j-3),321+26*cos(j*2.7),104,59,52,54,[FERN,JADE,LEAF][j%3],0,9)
	frame()
	bole(285,-126,-154,39,543)

func rapids()->void:
	begin("canyon")
	for s:int in [-1,1]:
		var x:=231*s
		block(x,2,0,211,556,192,37,ANCIENT,0.08*s)
		for j in 5:
			block(x,207-j*86,91,243,92,77,16,JADE.lerp(ANCIENT,j*0.19),0.07*s)
		knoll(x+66*s,205,15,188,391,GROW)
		bole(s*351,45,-67,48,339)
	block(0,231,-66,343,37,136,9,LEAF)
	knoll(-251,-128,156,231,342,GROW)
	begin("banyan")
	bole(-34,-226,-104,81,584)
	for j in 7:
		var x:=79*(j-3)
		var dy:=71*sin(j*17.0)
		var h:=59+52*sin(j*2.13)
		curve([Vector3(x,345+dy,0),Vector3(x+51,210+h,8),Vector3(x+12,145+h,20),Vector3(x-38,118+h,43),Vector3(x-77,189+dy,9)],[7,6,5,4,5],PINE,1,Vector3.BACK,7)
		dot(x+17,127+h,14,21,37,18,FERN,0.44,8)

func seeds()->void:
	begin("fruit")
	knoll(0,0,0,416,330,GROW)
	for j in 4:
		var a:=(j-1.42)*-0.421
		frame(Vector3((j-1.5)*93,22,14*j),Vector3(0,0,a))
		pile(0,121,0,272,11,21,LEAF)
		for s:int in [-1,1]:
			dot(s*61,186,0,96,23,39,FERN,0.59*s,9)
			dot(s*48,127,0,87,25,32,JADE,0.26*s,9)
		dot(0,258,0,57,76,55,SUNSET if j%2 else RUBY,0.16,12)
		for i in 3:dot((i-1)*31,311,5,22,53,31,LIME,0.45*(1-i),9)
		for i in 5:bead(Vector3(31*sin(i*3.48),243+31*cos(i*2.75),47),9,KEYS,8)
	frame()

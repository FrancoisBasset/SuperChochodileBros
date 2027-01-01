extends "res://scripts/models/views/studio.gd"

## The windship is the home screen and the last part of the voyage.
## Top of the wooden deck is the origin. Inboard towards the lens.
const PRUSSIAN:=Color("152453")
const VARNISH:=Color("96392c")
const ORANGE:=Color("f6581c")
const TEAL_PAINT:=Color("0abec4")
const PARCHMENT:=Color("ffe89e")
const FOAM:=Color("d4fff8")
const HALO:=Color("ffce32")

func sculpt()->void:
	craft()
	propeller()
	fin()
	garland()

func craft()->void:
	begin("gondola")
	c.gloss=.17
	# Hull, planking and rubbed gold band.
	oval(Vector3(0,-95,0),Vector3(282,105,159),PRUSSIAN,Vector3.ZERO,34,.76)
	oval(Vector3(-7,-80,0),Vector3(303,93,168),VARNISH,Vector3.ZERO,34,.73)
	oval(Vector3(0,-66,0),Vector3(299,74,168),TEAL_PAINT,Vector3.ZERO,36,.69)
	oval(Vector3(0,-101,0),Vector3(286,62,165),Color("097485"),Vector3.ZERO,36,.67)
	c.gloss=.33
	oval(Vector3(-2,-83,0),Vector3(294,48,171),HALO,Vector3.ZERO,38,.68)
	oval(Vector3(0,-75,-1),Vector3(298,44,174),TEAL_PAINT,Vector3.ZERO,38,.68)
	oval(Vector3(-5,-33,0),Vector3(305,40,177),PRUSSIAN,Vector3.ZERO,38,.75)
	oval(Vector3(-5,-26,0),Vector3(315,33,181),SUN,Vector3.ZERO,43,.67)
	oval(Vector3(-5,-15,0),Vector3(310,22,177),VARNISH,Vector3.ZERO,43,.61)
	c.gloss=.07
	for i in range(-4,5):
		block(-5,-6,38*i,608-12*i*i,36,39,7,Color("d27737").lerp(STONE,.5+.25*sin(i)))
	for i in range(-5,6):
		var x:=i*46.0
		var z:=174.0-38*pow(absf(x)/240.0,2.4)
		bead(Vector3(x,-51,z),7.8,HALO,9)
	c.gloss=.29
	for i in range(-2,3):
		var at:=Vector3(i*84,-86,173-10*i*i)
		frame(at,Vector3(-.14,.36*i,0))
		plate(0,0,0,29,38,40,PRUSSIAN,24)
		plate(0,0,8,24,36,36,SUN,24)
		plate(0,0,16,15,32,31,HALO,24)
		plate(0,0,19,15,26,26,PRUSSIAN,24)
		dot(0,0,17,23,23,14,SEA)
		dot(-5,7,23,9,13,9,FOAM,-.14)
		dot(9,8,26,4,4,5,FOAM)
	frame()
	begin("footprint")
	c.emit=.83
	oval(Vector3.ZERO,Vector3(118,5.6,61),Color("ad6031"),Vector3.ZERO,28)
	oval(Vector3(0,1.3,1),Vector3(98,6,47),Color("904729"),Vector3.ZERO,24)
	oval(Vector3(0,2.7,1),Vector3(72,6,41),Color("703337"),Vector3.ZERO,21)
	begin("prow")
	# Long raised prow, propeller bearings and rear stabilizer.
	knot([Vector3(-218,-111,0),Vector3(-270,-72,0),Vector3(-312,-24,0),Vector3(-326,18,0),Vector3(-343,38,0)],
		[25,32,32,18,10],SUN,1.67,Vector3.BACK,15)
	dot(-333,39,0,32,32,32,BRASS)
	badge(Vector3(-333,41,20),37,RUBY)
	for side:int in [-1,1]:
		var z:=side*79.0
		knot([Vector3(191,-15,z),Vector3(258,2,z),Vector3(294,47,z),Vector3(307,139,z)],
			[54,44,28,0],ORANGE,.44,Vector3.BACK,12)
		knot([Vector3(216,-14,z+11),Vector3(264,5,z+11),Vector3(290,35,z+11),Vector3(303,92,z+11)],
			[29,26,19,0],HALO,.4,Vector3.BACK,10)
		pile(235,2,z,39,23,28,ROOT,3,14)
		pile(243,17,z,9,20,20,SUN,2,14)
		dot(239,47,z,27,34,27,PARCHMENT)
	sleeve(Vector3(235,-69,0),Vector3(339,-59,0),53,33,PRUSSIAN,12,17)
	sleeve(Vector3(304,-62,0),Vector3(326,-59,0),53,48,SUN,6,17)
	sleeve(Vector3(310,-60,0),Vector3(357,-57,0),26,22,BEAM,6,16)
	# Deck rails and wing pivots.
	for side:int in [-1,1]:
		for i in 3:
			var x:=side*(121+i*59)
			pile(x,12,-95,103,7,9,BEAM,3,11)
			bead(Vector3(x,61,-95),12,HALO)
		curve([Vector3(side*122,44,-95),Vector3(side*169,53,-94),Vector3(side*242,49,-97)],
			[8,9,8],LINEN,1,Vector3.BACK,11)
		var pin:=Vector3(132,-41,173*side)
		sleeve(pin,pin+Vector3(0,0,22*side),45,39,PRUSSIAN,6,18)
	frame()

func propeller()->void:
	begin("fan")
	c.gloss=.21
	for i in 3:
		frame(Vector3.ZERO,Vector3(TAU*i/3,0,0))
		oval(Vector3(0,71,0),Vector3(9,69,18),PRUSSIAN,Vector3(0,.69,0),14,.69)
		oval(Vector3(0,101,-.8),Vector3(10,31,18.75),HALO,Vector3(0,.69,0),14,.74)
	frame()
	bead(Vector3.ZERO,29,SUN,17)
	dot(20,0,0,26,22,22,RUBY)

func fin()->void:
	begin("wing")
	c.gloss=.23
	# Profile of a wing opening toward the right.
	for j in 3:
		var y:=-34*j
		knot([Vector3(7,0,0),Vector3(46,y-10,15),Vector3(112,y,36),Vector3(172-18*j,y+24,69),Vector3(221-32*j,y+85,107)],
			[19,35,34,25,0],PRUSSIAN,.61,Vector3.BACK,13)
		knot([Vector3(7,0,13),Vector3(46,y-10,31),Vector3(112,y+4,54),Vector3(172-18*j,y+24,83),Vector3(221-32*j,y+88,107)],
			[17,31,31,22,0],FOAM if j==0 else (Color("90daff") if j==1 else Color("5293fb")),.52,Vector3.BACK,13)
	plate(0,0,19,23,46,46,SUN,24)
	plate(0,0,34,17,37,37,HALO,24)
	plate(0,0,43,12,31,31,ORANGE,24)
	badge(Vector3(0,0,51),31,MILK)

func garland()->void:
	begin("bunting")
	trail(Vector3(-417,78,0),Vector3(0,4,0),71,11,[RUBY,LIGHT,TEAL_PAINT,FOAM],PRUSSIAN,1.25)
	trail(Vector3(0,4,0),Vector3(409,78,0),69,11,[RUBY,LIGHT,TEAL_PAINT,FOAM],PRUSSIAN,1.25)

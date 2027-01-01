extends "res://scripts/models/views/studio.gd"

## The passage into each room is framed by a violet crescent. Echo that
## arch on the high colonnade, over the lanterns and around its prize.
const OBSIDIAN:=Color("151334")
const AZURE:=Color("353b83")
const VEIN:=Color("7467cc")
const COPPER:=Color("c58555")
const PEARL:=Color("ffdc86")
const COLD:=Color("cafdff")

func sculpt()->void:
	arch()
	windows()
	winged()
	seal()
	portal()

func arch()->void:
	begin("tablet")
	block(0,-180,0,120,362,113,6,OBSIDIAN)
	for n in 3:
		block(0,-60-n*120,32,115,117,54,10,AZURE)
		block(0,-60-n*120,57,79,79,8,2,OBSIDIAN,PI*.25)
		block(0,-60-n*120,62,69,69,7,3,SPACE,PI*.25)
		gem(Vector3(0,-60-n*120,64),Vector3(16,26,4),VEIN)
	for s in [-1,1]:
		block(s*56,-180,13,11,360,114,4,COPPER)
		block(s*56,-17,13,17,29,127,4,PEARL)
	begin("arcade")
	c.gloss=.066
	stones(238,85,19,AZURE,162,VEIN)
	for j in 17:
		var a:=PI*(j+0.5)/17
		block(cos(a)*196,sin(a)*196,62,38,19,86,4,COPPER if j%2 else PEARL,a-PI*.5)
		block(cos(a)*285,sin(a)*285,49,54,23,113,4,OBSIDIAN,a-PI*.5)
	for side:int in [-1,1]:
		var x:=238*side
		pile(x,-404,11,804,47,63,AZURE,4,12)
		block(x,-391,73,27,684,23,6,OBSIDIAN)
		block(x,-380,78,11,647,19,3,VEIN)
		for y:int in [-24,-98,-485,-574]:
			pile(x,y,0,33,66,74,OBSIDIAN,6,10)
			pile(x,y+13,0,9,68,72,COPPER,2,10)
		block(x,-183,68,72,72,42,7,COPPER,PI/4)
		block(x,-183,89,59,59,27,5,AZURE,PI/4)
		gem(Vector3(x,-183,105),Vector3(19,31,3),MINT,6)
		for j in 3:
			dot(x,-246-j*24,104,5,5,7,COLD,0,7)
		var podium:=Vector3(192*side,-53,16)
		frame(podium)
		c.emit=0.1
		pile(0,0,0,37,29,18,OBSIDIAN,5)
		pile(0,17,0,12,33,27,COPPER)
		c.emit=0.64
		dot(0,40,0,19,28,21,Color("f78831"),0,10)
		dot(4,51,8,12,25,11,PEARL,-0.27,9)
		c.emit=0
		frame()
	begin("lamp")
	pile(0,249,0,464,3,4,COPPER)
	pile(0,21,0,34,8,49,OBSIDIAN)
	pile(0,4,0,12,49,49,PEARL)
	pile(0,-69,0,29,29,6,COPPER)
	c.emit=.84
	dot(0,-29,0,28,44,28,COLD,0,9)
	c.emit=.04
	for s:int in [-1,1]:
		var x:=s*51
		curve([Vector3(s*44,6,0),Vector3(x,-26,5),Vector3(x*.61,-46,5),Vector3(s*23,-63,2)],[6,4,5,7],PEARL)
	gem(Vector3(0,-96,0),Vector3(10,21,2.4),MINT)

func windows()->void:
	begin("rose_window")
	c.gloss=.09
	plate(0,0,-12,21,154,168,OBSIDIAN,36)
	c.emit=.45
	plate(0,0,1,6,145,145,AZURE,32)
	plate(0,0,7,5,132,132,OBSIDIAN,32)
	for i in 12:
		var a:=i*TAU/12
		frame(Vector3(0,0,9),Vector3(0,0,a))
		block(0,94,0,36,36,15,4,VEIN if i%2 else TEAL,PI/4)
		dot(0,66,5,17,27,4,TEAL if i%2 else MINT,0,8)
		dot(0,112,11,6,10,4,COLD,0,7)
		dot(0,138,9,9,8,7,COPPER,0,7)
	frame()
	plate(0,0,20,16,42,50,VEIN,16)
	plate(0,0,32,12,32,32,COLD,16)
	gem(Vector3(1,0,42),Vector3(17,29,3),MINT)
	begin("sunwheel")
	for i in 8:
		frame(Vector3.ZERO,Vector3(0,0,i*PI*.25))
		gem(Vector3(0,134,0),Vector3(19,48,3),PEARL)
		dot(0,182,0,8,8,7,COLD,0,9)
	frame()

func winged()->void:
	for mode in 2:
		var on:=mode==1
		var aqua:=MINT if on else Color("7a89d7")
		var cream:=LIGHT if on else Color("9bb9ed")
		begin("wisp%d"%mode)
		c.emit=.2
		dot(0,-5,0,19,19,17,OBSIDIAN)
		dot(0,-5,1,17,17,17,aqua)
		for s:int in [-1,1]:
			sleeve(Vector3(5*s,16,0),Vector3(12*s,29,0),2,1.3,AZURE,0,6)
			bead(Vector3(12*s,29,0),3.7,cream,8)
		c.emit=0.71 if on else .2
		dot(0,-13,4,15,16,15,cream,0,14)
		dot(0,-16,9,11,11,11,MILK if on else VEIN)
		c.emit=.12
		dot(0,7,7,17,14,16,OBSIDIAN)
		for s:int in [-1,1]:
			dot(s*6,7,22,2.6,4.6,2.7,COLD,0,10)
		begin("wing%d"%mode)
		c.emit=.45
		dot(16,8,-2,11,21,4,aqua,-1.03,9)
		dot(16,9,0,8,18,4,COLD if on else VEIN,-1.03,9)
		dot(11,-6,-2,8,13,4,cream,1,8)

func seal()->void:
	begin("seal")
	for i in 6:
		frame(Vector3.ZERO,Vector3(0,0,i*PI/3))
		block(0,41,0,51,9,14,2,OBSIDIAN)
		block(0,42,3,47,5,15,2,PEARL)
		gem(Vector3(24,41,6),Vector3(9,11,2),Color("e481ff"),6)
	frame()

func portal()->void:
	begin("meridian")
	for i in 12:
		var a:=TAU*i/12.0
		frame(Vector3.ZERO,Vector3(0,0,a))
		block(0,66,8,36,23,24,5,AZURE if i%2 else TEAL)
		block(0,66,21,28,12,8,3,SEA)
		c.emit=.72
		block(0,56,11,34,4,9,2,MINT)
		c.emit=0
		if i%3==0:
			block(0,66,23,27,27,10,5,COPPER,PI/4)
			block(0,66,28,22,22,9,4,PEARL,PI/4)
			gem(Vector3(0,66,37),Vector3(9,14,2),MINT)
		else:bead(Vector3(0,67,26),4,COLD,6)
	frame()
	for s:int in [-1,1]:
		for i in 4:
			var x:=s*(101-i*6)
			var y:=21-13*i
			var d:=.29+.078*(4-i)
			dot(x,y,0,42-i*7,9,11,COLD.lerp(SEA,i*.21),s*d,9)
		block(s*56,-56,2,23,46,24,6,TEAL,s*.36)
	block(0,-75,0,175,18,81,6,AZURE)
	block(0,-69,0,153,16,76,6,COPPER)
	begin("azimuth")
	c.emit=.88
	gem(Vector3.ZERO,Vector3(15,32,1),COLD,6)
	gem(Vector3(0,0,5),Vector3(9,23,1),MINT,6,Vector3(0,0,PI*.5))
	for i in 3:
		frame(Vector3.ZERO,Vector3(0,0,TAU*i/3.0))
		dot(0,39,0,15,4,5,COLD,-.17,8)
		bead(Vector3(0,39,2),8,PEARL,7)
	begin("azur_bank")
	for j in 17:
		frame(Vector3.ZERO,Vector3(0,0,j*TAU/17))
		block(0,317,0,118,27,46,6,AZURE)
		block(0,307,18,42,38,16,6,TEAL,PI/4)
		gem(Vector3(0,307,34),Vector3(13,29,4),COLD,5)
		block(0,344,5,126,17,42,6,COPPER)
		if j%2==0:
			for i in 3:bead(Vector3((i-1)*13,271-9*abs(i-1),0),6-2*abs(i-1),MINT,6)
	begin("azure_pad")
	for i in 3:
		var hue:Color=[TEAL,MINT,COLD][i]
		dot(0,2+i*4,1+i,53-8*i,4,17,hue,0,11)
	c.emit=.65
	for s:int in [-1,1]:
		dot(38*s,12,0,7,10,6,SUN)
		bead(Vector3(38*s,17,1),6,COLD)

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
	begin("pendant")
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

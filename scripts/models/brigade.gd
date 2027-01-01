extends "res://scripts/models/views/studio.gd"

## Field units with independent weapons and animation pivots.
const ARMOR:=Color("2e467d")
const LAPIS:=Color("296ade")
const PEAR:=Color("73eef7")
const RAISIN:=Color("801c44")
const MAROON:=Color("4a1f34")

func sculpt()->void:
	lancer()
	orchard()

func lancer()->void:
	begin("lancer")
	c.gloss=.17
	dot(0,-8,0,29,25,25,MAROON)
	dot(0,-5,9,24,21,24,LINEN)
	dot(0,-25,0,29,8,24,ARMOR)
	block(0,-24,24,12,10,7,2,SUN)
	dot(0,4,0,32,28,27,ROOT)
	for s:int in [-1,1]:
		dot(s*26,15,-9,10,13,9,ROOT,.47*s)
		dot(s*27,18,-5,7,9,7,PEACH,.47*s)
		dot(s*9,-3,19,17,14,9,LINEN,.13*s)
		dot(s*10,-8,21,12,10,9,MILK,-.21*s)
		block(s*26,-16,11,15,24,21,6,LAPIS,s*.15)
		dot(s*29,-20,17,10,8,8,ARMOR)
	dot(0,-5,29,8,6,6,COAL)
	dot(-2,-3,34,2,1.3,1,SNOW)
	eyes(10,6,22,.58,SEA,INK,.39)
	c.gloss=.38
	dot(0,18,0,33,16,30,LAPIS)
	dot(0,15,3,34,6,34,SUN)
	dot(0,18,4,33,4,34,ARMOR)
	dot(0,21,1,7,14,31,PEAR)
	for i in 4:
		dot(0,37+i*1.1,-i*9,8-i*.8,14-i*1.2,9,CHERRY.lightened(i*.08))
	plate(0,20,33,5,6,6,BRASS)
	badge(Vector3(0,21,36),4.6,LIGHT)
	begin("spat")
	dot(0,0,3,12,9,15,ARMOR)
	dot(0,-3,3,13,5,16,MAROON)
	dot(0,0,12,9,6.6,6,BRASS)
	begin("shield_plate")
	c.gloss=.41
	plate(0,0,0,10,26,27,BRASS,8)
	plate(0,0,5,9,26.8,27,SUN,8)
	plate(0,0,9,5,22,22,ARMOR,8)
	plate(0,0,11,4,18,18,LAPIS,8)
	for s:int in [-1,1]:
		block(s*7,3,16,7,23,4,1.6,LIGHT,s*-.72)
		bead(Vector3(22*s,0,13),2.6,SNOW,7)
		bead(Vector3(0,22*s,13),2.6,SNOW,7)
	gem(Vector3(0,-5,18),Vector3(7,11,1),CHERRY)

## The jaws turn around a common hinge. A frozen fruit stays visible
## under the beveled ice cap. Only the player-facing petals are rigid.
func orchard()->void:
	var peel:=Color("ff6931")
	var mint:=Color("69df4d")
	begin("croque")
	c.gloss=.3
	dot(0,4,-2,38,28,30,RAISIN)
	for s:int in [-1,1]:
		dot(s*14,10,-1,24,24,29,peel,.31*s)
		dot(s*19,13,16,16,18,14,CHERRY,.22*s)
		dot(s*30,2,19,9,10,9,PEACH)
		for j in 3:
			dot(s*(22+j*4),18-j*5,28-j*2,2.4-j*.4,2.6-j*.3,1.8,LIGHT)
	dot(0,0,20,37,8,17,SUN)
	dot(0,-2,22,32,5,16,LIGHT)
	for i in 5:
		var j:=i-2
		var z:=32-2.8*j*j
		sleeve(Vector3(j*12,-3,z),Vector3(j*12,-(18 if j%2 else 13),z-1),5.7,.3,MILK,0,8)
	eyes(12,13,26,.76,SEA,MAROON,.36)
	sleeve(Vector3(0,27,-4),Vector3(4,44,-7),6,4,LEAF)
	plumes(Vector3(1,33,-1),Vector3(-29,48,-4),11,4,LIME)
	plumes(Vector3(1,36,-4),Vector3(26,41,-2),9,4,mint)
	begin("pit")
	dot(0,-10,5,33,18,29,RAISIN)
	dot(0,-9,16,34,11,24,CHERRY)
	dot(0,-8,29,15,7,9,Color("fe7194"))
	dot(0,-16,23,36,9,21,SUN)
	dot(0,-20,15,33,12,22,peel)
	for i in 4:
		var j:=i-1.5
		sleeve(Vector3(j*12,-15,38-j*j*3),Vector3(j*12,-6,38-j*j*3),4.6,.25,SNOW,0,8)
	begin("leaf_rotor")
	for i in 3:
		var p:=Vector3(57-9*absf(i-1),31-25*i,1-7*i)
		plumes(Vector3.ZERO,p,13,7,[LIME,mint,LEAF][i])
		sleeve(Vector3(1,-2*i,4-7*i),p*.76+Vector3(0,0,6),2,.5,LIGHT)
	begin("ice_cap")
	c.gloss=.55
	c.emit=.22
	block(0,0,0,91,14,63,6,LAPIS)
	block(0,3,0,93,13,64,6,PEAR)
	block(0,4,0,88,12,62,6,SNOW)
	for s:int in [-1,1]:
		for i in 3:
			gem(Vector3((41-10*i)*s,-5,18+5*i),Vector3(8,21-5*i,7),PEAR if i%2 else FRESH,5,Vector3(0,0,-.24*s))
	for j in 3:gem(Vector3(19*j-19,4,-3),Vector3(12,14,14),FRESH,5)
	begin("snowdrop")
	c.gloss=.37
	c.emit=.19
	for j in 6:
		var dir:=Vector3(sin(j*TAU/6),cos(j*TAU/6),0)
		var pin:=dir*39
		gem(dir*23,Vector3(7,18,2),FRESH,6,Vector3(0,0,-j*TAU/6))
		sleeve(dir*18+Vector3.BACK*6,pin,4,1.1,SEA)
		bead(pin,4.7,SNOW)
		for k:int in [-1,1]:
			var end:=dir*26+Vector3(dir.y,-dir.x,0)*8*k+Vector3.BACK*10
			sleeve(dir*18+Vector3.BACK*10,end,2.1,1.8,SNOW)
			bead(end,2.3,FRESH)
	plate(0,0,-1,12,23,23,LAPIS)
	plate(0,0,5,10,21,21,PEAR)
	plate(0,0,10,10,19,19,SPACE)
	gem(Vector3(0,0,19),Vector3(14,18,2),FRESH,6)
	gem(Vector3(-2,3,26),Vector3(7,11,1),SNOW,6)

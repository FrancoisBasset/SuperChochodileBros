extends "res://scripts/models/views/studio.gd"

## Field units with independent weapons and animation pivots.
const ARMOR:=Color("2e467d")
const LAPIS:=Color("296ade")
const PEAR:=Color("73eef7")
const RAISIN:=Color("801c44")
const MAROON:=Color("4a1f34")

func sculpt()->void:
	lancer()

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

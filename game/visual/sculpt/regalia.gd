class_name Regalia
extends RefCounted

## Colour palette shared by the forges, power-ups and sprite overlays.
const COAL:=Color("152449")
const SEA:=Color("068489")
const TEAL:=Color("17d3bf")
const MINT:=Color("a7ffcf")
const LEMON:=Color("fff5a2")
const METAL:=Color("ffb01c")
const BELT:=Color("ad4631")
const MILK:=Color("fff0d4")
const PEARL:=Color("d8fbff")
const POOL:=Color("27d9ff")
const BERRY:=Color("fc5fb2")
const ABYSS:=Color("323298")
const FACE:=Vector3(PI*.5,0,0)

static func wear(c:Ink,power:int,at:Vector2,angle:float,side:float,unit:float,tint:Color,front:=false)->void:
	if not c.art.textures.has("powers"):return
	var offset:=Vector2(0 if front else -14*side,-38)
	var p:=at+(offset*unit).rotated(angle)
	c.sprite("powers",power-1+(3 if front else 0),p,159*unit,tint,false,angle,Vector2(side,.86))

static func flake(c:Ink,p:Vector2,r:float,hue:Color=Color.WHITE,rot:=0.0)->void:
	for j in 6:
		var a:=Vector2.from_angle(j*TAU/6+rot)*r
		c.draw_line(p,p+a,hue,r*.13,true)
		var b:=p+a*.53
		for k:int in [-1,1]:
			c.draw_line(b,b+a.rotated(.93*k)*.32,hue,r*.1,true)
		c.draw_circle(p+a,r*.11,hue,true,-1,true)

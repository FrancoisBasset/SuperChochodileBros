class_name Regalia
extends RefCounted

## Accessories for temporary powers use the same head, spine and joint
## matrices as the costume. Attach the shared meshes on the first transformation.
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

var style:=0
var helms:={}
var packs:={}
var lamp:MeshInstance3D

func dress(body:Ember,h:Runner)->void:
	var choice:=1 if h.shell else (2 if h.suds else (3 if h.rime else 0))
	if choice and not helms.has(choice):
		helms[choice]=body.part(body.head,"cap%d"%choice)
		if choice==1:lamp=body.part(body.head,"lamp")
		packs[choice]=body.part(body.back,"pack%d"%choice)
	if choice!=style:
		if style:
			helms[style].visible=false
			packs[style].visible=false
		style=choice
		if style:
			helms[style].visible=true
			packs[style].visible=true
	if lamp:lamp.visible=style==1 and h.drilling()
	if body.accessory:body.accessory.visible=style==0
	body.ears.visible=not style and (body.suit<3 or body.suit==5)
	if style:
		var boost:=.08 if h.drilling() else (h.charge*.004 if style==2 else 0.0)
		packs[style].scale=Vector3.ONE*(1.0+boost)
		helms[style].scale=Vector3.ONE*(1.0+boost*.5)

static func flake(c:Ink,p:Vector2,r:float,hue:Color=Color.WHITE,rot:=0.0)->void:
	for j in 6:
		var a:=Vector2.from_angle(j*TAU/6+rot)*r
		c.draw_line(p,p+a,hue,r*.13,true)
		var b:=p+a*.53
		for k:int in [-1,1]:
			c.draw_line(b,b+a.rotated(.93*k)*.32,hue,r*.1,true)
		c.draw_circle(p+a,r*.11,hue,true,-1,true)

class_name Horizon
extends RefCounted

## Distant painted panorama, airborne islands, a band of trees and the near
## silhouettes each follow a different fraction of the camera displacement.
const LIGHTS := [
	Color.WHITE,Color("f7ffff"),Color("fff8e4"),Color("eedcff"),
	Color("e4faff"),Color("fff1d2"),Color("f3fbff"),Color("ffdaca"),
	Color("d2c2f5"),Color("ffdee4")
]
var tint := Color.WHITE
var colors: Array[Color]
var garden: String
var world: int
var start: int

func _init(w: int,id: int) -> void:
	world = w
	colors = Atlas.palette(w)
	start = id
	garden = "garden_"+ArtBank.family(w)
	tint=LIGHTS[id%10]

func background(c: Ink,offset: Vector2,view: Vector2,low: bool,progress: float) -> void:
	var box := Rect2(Vector2.ZERO,view)
	var bias := Vector2(clampf(progress,0,1),0.50+0.15*sin(offset.y*0.0016))
	c.cover(c.art.image_for(world),box,tint,bias,1.13)
	if start%10 >= 7:
		c.draw_texture_rect(c.art.shade,box,false,Color(0.26,0.21,0.54,0.36 if start%10==8 else 0.21))
	var t:=c.clock
	if world in [0,2,5,6,7,9]:
		for i in (3 if low else 6):
			var x := fposmod(497*i+150-offset.x*0.14+t*(4+2*i),view.x+440)-220
			var y := (85+fposmod(213*i+23*start,219))*(view.y/720.0) + 10*sin(i+t*0.26)
			if world in [6,9] and i%2==0:
				c.sprite("islands",(start+i)%10,Vector2(x,y),122+i*13,Color(0.97,0.96,1,0.57))
			else:
				c.glow(Vector2(x,y),170+12*i,Color(1,1,1,0.32),0.19)
	if not low:
		var interval := 398.0
		for i in range(-1,ceili(view.x/interval)+2):
			var idx := i+floori(offset.x*0.35/interval)
			var seed_id := absi(idx+start*10)
			var x := (i*interval)-fposmod(offset.x*0.35,interval)+93*sin(seed_id*25.39)
			var y := view.y*(0.937+0.052*sin(seed_id*2.7))+32*sin(offset.y*0.002)
			var variant := 1 if seed_id%3==2 else 0
			var size := (249+111*absf(sin(seed_id*5.7)))*(view.y/720)
			c.sprite(garden,(world%5)*3+variant,Vector2(x,y),size,Color(0.81,0.90,1,0.42),true,sin(t*0.57+idx)*0.013)
		c.draw_texture_rect(c.art.edge,box,false,Color(colors[6],0.5))
	c.draw_rect(box,Color(colors[6],0.13))
	weather(c,offset,view,low)

func weather(c: Ink,offset: Vector2,view: Vector2,low: bool) -> void:
	var t := c.clock
	var flakes := 70 if world in [3,4,5,6,8,9] else 35
	if low:
		flakes = 18
	for j in flakes:
		var scale := (j%7)*0.105+0.32
		var dy := -16 if world in [0,3,4,8,9] else 47
		var x := fposmod(j*731.3+scale*(32*t-offset.x*0.72)+sin(t+j)*12,view.x+46)-23
		var y := fposmod(382.7*j+scale*(dy*t-offset.y*0.37),view.y+42)-21
		var p := Vector2(x,y)
		var k := 0.65+0.27*sin(t*2.3+j*46.2)
		match world:
			0,2,6,7:
				c.ellipse(p,4*scale,2*scale,Color(Ink.MILK,k*0.83),t*1.12+j)
			1:
				c.ellipse(p,7*scale,2.7*scale,Color(colors[j%2],k*0.85),t*2+j)
			4:
				c.draw_arc(p,7.5*scale,0,TAU,13,Color(0.76,1,1,k*0.6),1.2,true)
				c.draw_circle(p-Vector2(2,3)*scale,1.8*scale,Color(1,1,1,k))
			5:
				c.draw_circle(p,3.8*scale,Color(1,1,1,k),true,-1,true)
			8:
				c.draw_line(p,p+Vector2(-1,6)*scale,Color(colors[0],k),2,true)
				if j%4==0:c.glow(p,15,Color(colors[1],0.41))
			_:
				c.starlet(p,5.5*scale*k,Color(1,1,1,k))

func near(c: Ink,offset: Vector2,view: Vector2) -> void:
	for j in range(ceili(view.x/541)+2):
		var x := fposmod(124+j*541-offset.x*1.21,view.x+400)-200
		c.sprite(garden,(world%5)*3+2,Vector2(x,view.y+68),193,Color(0.52,0.57,0.68,0.76),true,sin(j+c.clock)*0.041)

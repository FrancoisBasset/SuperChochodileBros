class_name Horizon
extends RefCounted

## Distant painted panorama, airborne islands, a band of trees and the near
## silhouettes each follow a different fraction of the camera displacement.
const LIGHTS := [
	Color.WHITE,Color("f7ffff"),Color("fff8e4"),Color("eedcff"),
	Color("e4faff"),Color("fff1d2"),Color("f3fbff"),Color("ffdaca"),
	Color("d2c2f5"),Color("ffdee4")
]
var light:Skylight
var tint := Color.WHITE
var colors: Array[Color]
var garden: String
var world: int
var start: int

func _init(w: int,id: int) -> void:
	world = w
	light=Skylight.new(w,id)
	colors = Atlas.palette(w)
	start = id
	garden = "garden_"+ArtBank.family(w)
	tint=LIGHTS[id%10]

func background(c: Ink,offset: Vector2,view: Vector2,low: bool,progress: float,panorama:=false) -> void:
	var box := Rect2(Vector2.ZERO,view)
	var bias := Vector2(clampf(progress,0,1),0.50+0.15*sin(offset.y*0.0016))
	if not panorama:c.cover(c.art.image_for(world),box,tint,bias,1.13)
	if start%10 >= 7 and not panorama:
		c.draw_texture_rect(c.art.shade,box,false,Color(0.26,0.21,0.54,0.36 if start%10==8 else 0.21))
	var t:=c.clock
	if panorama:_atmosphere(c,offset,view,low)
	if world in [0,2,5,6,7,9]:
		for i in (3 if low else 6):
			var x := fposmod(497*i+150-offset.x*0.14+t*(4+2*i),view.x+440)-220
			var y := (85+fposmod(213*i+23*start,219))*(view.y/720.0) + 10*sin(i+t*0.26)
			if world in [6,9] and i%2==0:
				c.sprite("islands",(start+i)%10,Vector2(x,y),122+i*13,Color(0.97,0.96,1,0.34 if light.dark>0.4 else 0.52))
			else:
				c.glow(Vector2(x,y),170+12*i,Color(1,1,1,0.15 if light.dark>0.4 else 0.28),0.19)
	if not low:
		var interval := 398.0
		for i in range(-1,ceili(view.x/interval)+2):
			var idx := i+floori(offset.x*0.35/interval)
			var seed_id := absi(idx+start*10)
			var x := (i*interval)-fposmod(offset.x*0.35,interval)+93*sin(seed_id*25.39)
			var y := view.y*(0.937+0.052*sin(seed_id*2.7))+32*sin(offset.y*0.002)
			var variant := 1 if seed_id%3==2 else 0
			var size := (249+111*absf(sin(seed_id*5.7)))*(view.y/720)
			c.sprite(garden,(world%5)*3+variant,Vector2(x,y),size,Color(0.69,0.81,1,0.19 if light.dark>0.4 else 0.32),true,sin(t*0.57+idx)*0.013)
		c.draw_texture_rect(c.art.edge,box,false,Color(colors[6],0.5))
	c.draw_rect(box,Color(colors[6],0.056 if panorama else 0.13))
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

func _atmosphere(c:Ink,o:Vector2,v:Vector2,low:bool)->void:
	var t:=c.clock
	var m:=light.mode
	if m in [Skylight.BLUE,Skylight.RIBBONS,Skylight.DUSK] and world not in [1,3,4,8]:
		# The stars are distant enough that neither a jump nor a plunge
		# noticeably shifts the constellations.
		for i in (38 if low else 84):
			var x:=fposmod(i*443.04+71*cos(i*3.74)-o.x*0.025,v.x+42.0)-21
			var y:=fposmod(i*721.43+start*997,v.y*0.44)
			var k:float=0.63+0.29*sin(2*t+i*61.03)
			var p:=Vector2(x,y)
			if not i%11:
				c.glow(p,28,Color("beebff",0.31*k))
				c.starlet(p,7*k,Color(Ink.MILK,k))
			else:
				c.draw_circle(p,k*(1.36+i%3*0.64),Color(1,0.95,0.94,k*(1.0-smoothstep(0.28,0.46,y/v.y))),true,-1,true)
		if world not in [2,9]:
			var moon:=Vector2(v.x*0.78+42*sin(0.00017*o.x),v.y*0.258+13*sin(o.y*0.0007))
			c.glow(moon,138,Color("acbcff74"))
			c.draw_circle(moon,33,Color("d4f5ffdd"),true,-1,true)
			for j in 6:
				c.draw_circle(moon+Vector2(20*cos(j*2.7),19*sin(j*4.32)),3+j%3,Color("91b8e167"),true,-1,true)
	elif light.evening and world not in [2,3,4,8,9]:
		var orb:=Vector2(v.x*0.213+91*cos(o.x*0.00026),v.y*0.362)
		c.glow(orb,205,Color("ffb45468"))
		c.glow(orb,121,Color("fff3a36a"))
		c.draw_circle(orb,40,Color("ffefbca9"),true,-1,true)
	if m in [Skylight.RAIN,Skylight.GALE]:
		for i in (29 if low else 96):
			var f:float=(i%7)*0.103+0.28
			var x:=fposmod(i*662.81-f*(362*t+o.x*.81),v.x+140)-70
			var y:=fposmod(i*271.9+f*(818*t-o.y*.63),v.y+120)-60
			var p:=Vector2(x,y)
			if world==5:
				c.ellipse(p,4*f,2.4*f,Color(Ink.WHITE,0.7*f),0.4)
				c.draw_line(p,p+Vector2(9,-20)*f,Color(Ink.WHITE,0.29*f),2,true)
			elif world==8:
				c.draw_line(p,p+Vector2(-9,21)*f,Color("ffbb68",f*0.7),2.6*f,true)
			else:
				c.draw_line(p,p+Vector2(-14,31)*f,Color("dbfbff",f*0.47),1.98*f,true)
	elif light.dark>0.28 and world not in [5,8,9]:
		for i in (9 if low else 18):
			var x:=fposmod(i*512.6+36*sin(t+i*4.37)-o.x*0.56,v.x+76)-38
			var y:=v.y*(0.62+0.19*sin(t*0.86+i*37))+21*cos(2*t+i*21.35)
			var p:=Vector2(x,y)
			var f:=0.60+0.36*sin(t*1.83+i)
			c.glow(p,28+7*f,Color("75fff5",f*0.46))
			c.draw_circle(p,1.9+f,Color("ecffa2",f),true,-1,true)

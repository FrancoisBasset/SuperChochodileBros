class_name Ribbon
extends RefCounted

## One fixed-length trajectory for the whole effect. Clipping and velocity
## are evaluated in world units so neither camera motion nor frame rate paints it.
const N:=25
const PETAL:=2
const LIGHTNING:=4
const AURORA:=5
const RAINBOW:=6
const FURNACE:=7
const MOON:=8
const NOVA:=9
var style:=0
var path:=PackedVector2Array()

func _init(id:int)->void:
	style=id

func trace(g:Tour)->void:
	if not style:return
	var p:=g.hero.center()
	if g.camera_cut or g.state!=Tour.State.PLAY or (path and path[-1].distance_squared_to(p)>46*46):
		path.clear()
	if g.state!=Tour.State.PLAY:return
	if path.size()>=N:path.remove_at(0)
	path.append(p)

func draw(c:Ink,o:Vector2,low:bool)->void:
	if not style or path.size()<6 or path[0].distance_squared_to(path[-1])<35*35:return
	var span:=path.slice(0,path.size()-1)
	for i in span.size():span[i]-=o
	paint(c,span,style,c.clock,low)

static func preview(c:Ink,mid:Vector2,id:int)->void:
	var line:=PackedVector2Array()
	for i in 19:
		var t:=float(i)/18
		line.append(mid+Vector2(145*(t-0.5),12*sin(t*5.7+0.57*cos(c.clock*2.7))-4))
	if id:
		paint(c,line,id,c.clock,false)
		c.starlet(line[-1],18,Ink.WHITE,c.clock*0.96)
	else:
		for i in range(0,line.size(),2):
			c.draw_circle(line[i],4.0,Color("abc7dc"),true,-1,true)
		c.draw_arc(mid,26,0,TAU,48,Ink.WHITE,4.0,true)
		c.draw_line(mid+Vector2(-19,19),mid+Vector2(19,-19),Ink.WHITE,4,true)

static func paint(c:Ink,span:PackedVector2Array,id:int,time:float,low:bool)->void:
	var palette:Array=Atlas.RIBBONS[id].colors
	var k:=span.size()-1
	var count:=palette.size() if not low else 2
	if id==FURNACE or id==MOON or id==NOVA:
		if not low:c.glow(span[int(k*0.63)],71,Color(palette[1],0.36))
	for j in count:
		var strip:=PackedVector2Array()
		var colors:=PackedColorArray()
		var base:=Color(palette[j])
		var pos:=float(j)-(count-1.0)*0.5
		for i in range(0,k+1,2 if low else 1):
			var t:=float(i)/k
			var normal:=(span[mini(i+1,k)]-span[maxi(0,i-1)]).orthogonal().normalized()
			var w:=pos*(3.25 if count>3 else 4.7)
			var wave:=time*8+i*0.53
			match id:
				1:w+=sin(wave)*0.7
				PETAL:w=cos(wave+j*4.4)*7.0
				3:w=sin(wave+j*3)*11.0
				LIGHTNING:w+=8*cos(i*27+j+floorf(time*14))
				AURORA:w+=5.4*sin(wave+pos*0.75)
				RAINBOW:w+=2.6*cos(time*6+i*0.29)
				FURNACE:w=w+cos(wave+j*3)*6*(1-t)
				MOON:w=sin(wave+j*2.1)*12
				NOVA:w+=cos(wave*1.67+j*0.52)*6
			strip.append(span[i]+normal*w*(0.6+0.55*t))
			colors.append(Color(base,smoothstep(0.0,0.57,t)*(0.65 if id==PETAL else 0.87)))
		var width:=3.9 if count>3 else (2.6 if id in [PETAL,LIGHTNING] else 5.1)
		c.draw_polyline_colors(strip,colors,width,true)
	if low:return
	for i in range(2,k,3):
		var spot:=span[i]
		var phase:=time*5+i*29.45
		var decay:=1.0-float(i)/k
		spot+=Vector2(cos(phase)*5,decay*21*sin(phase))
		var color:=Color(palette[i%count],0.86)
		if id==PETAL:
			c.ellipse(spot,5.9,3.8,color,phase)
			c.ellipse(spot-Vector2(1,1),2.3,1.3,Ink.WHITE,phase)
		elif id==MOON:
			c.draw_arc(spot,4.7+sin(phase),phase,phase+PI*1.46,12,Ink.MILK,1.8,true)
		elif id==FURNACE:
			c.ellipse(spot-Vector2(0,7*decay),5.0,8.0,color,sin(phase)*0.58)
			c.ellipse(spot,2.4,6.4,Ink.HONEY)
		elif id==NOVA or id==1 or id==3:
			c.starlet(spot,5+2.55*sin(phase),Ink.MILK if i%2 else color,phase*0.37)

class_name Skylight
extends RefCounted

## Each chapter has its own time and weather. Haze, the direction of the
## key light, local highlights and the grading of the panorama change together.
enum { DAY, HONEY, BLUE, RAIN, PEACH, GALE, EMBERS, DUSK, ABYSS, RIBBONS, LILAC, MIST }
const WASH := [Vector3(1.0,1.0,1.0),Vector3(0.95,1.0,0.93),Vector3(1.07,0.96,0.83),Vector3(0.98,0.88,1.14),
	Vector3(0.89,0.99,1.14),Vector3(0.92,1.01,1.12),Vector3(1.04,1.03,1.0),Vector3(1.06,0.98,0.83),Vector3(1.13,0.84,0.78),Vector3(1.04,0.87,1.12)]
const SKY:=[
	[DAY,HONEY,PEACH,DAY,BLUE,LILAC,MIST,HONEY,DUSK,PEACH],
	[DAY,HONEY,RAIN,PEACH,LILAC,MIST,ABYSS,GALE,DUSK,HONEY],
	[DAY,HONEY,PEACH,BLUE,HONEY,ABYSS,LILAC,EMBERS,DUSK,HONEY],
	[DAY,BLUE,LILAC,MIST,HONEY,DUSK,ABYSS,LILAC,RIBBONS,BLUE],
	[DAY,HONEY,BLUE,LILAC,ABYSS,MIST,ABYSS,PEACH,BLUE,ABYSS],
	[DAY,PEACH,RIBBONS,BLUE,HONEY,LILAC,MIST,GALE,RIBBONS,BLUE],
	[DAY,LILAC,PEACH,HONEY,GALE,BLUE,MIST,DAY,DUSK,GALE],
	[HONEY,MIST,DAY,LILAC,RAIN,PEACH,ABYSS,DUSK,BLUE,EMBERS],
	[DAY,EMBERS,LILAC,HONEY,ABYSS,DAY,GALE,EMBERS,DUSK,EMBERS],
	[DAY,RIBBONS,HONEY,ABYSS,BLUE,EMBERS,RIBBONS,LILAC,DUSK,DAY]
]
# Lower shadows, midtones, highlights, upper sky, fog, strength, fog density, night, warmth, fill, rim.
const SPECTRUM:=[
	["232753","84bece","fffeec","64caff","b2e8ff",0.0,0.06,0.0,0.0,"ffffff","fff0c1"],
	["492750","ef9456","fffac3","ffad5c","ffeaa9",0.58,0.13,0.02,0.94,"fff2da","ffcf60"],
	["0b1230","20337c","a7c7ff","0b164c","6886d8",0.94,0.13,1.0,0.0,"bed3ff","70f5ff"],
	["191b40","385b8e","a9cadd","40507f","96d6e8",0.72,0.23,0.4,0.0,"c4ddff","94d7ff"],
	["51254b","ea8d7e","ffe0c0","ffb098","ffcc9b",0.67,0.15,0.09,0.51,"ffe3d5","ff9d67"],
	["15152d","3a4677","b989ab","222955","bac3dc",0.8,0.23,0.65,0.0,"c3c4f4","aad6ff"],
	["2b0d32","b83b4f","ffbc67","911d50","e1523b",0.69,0.13,0.31,0.64,"ffd0bc","ff873e"],
	["1a1142","782972","ffbf67","45288c","fe6d81",0.85,0.18,0.76,0.29,"ebc8ff","ffb650"],
	["06152b","143f62","2eccc3","142447","2787ab",0.92,0.16,0.85,0.0,"a8e4f8","39ffcd"],
	["100f41","28427b","72f7ed","121a4a","186abf",0.93,0.11,1.0,0.0,"a9ebff","5ef5ee"],
	["252457","9366be","ffe0e8","996dda","ffd3f2",0.55,0.11,0.21,0.0,"f4e3ff","efa5ff"],
	["3d3662","79b9bf","fffee2","a1d9e8","d0fbff",0.53,0.34,0.05,0.33,"f0fff8","bbfff6"]
]
const PAINT:=preload("res://game/visual/canopy.gdshader")
var filter:=ShaderMaterial.new()
var mode:int
var world:int
var dark:float
var wash:Vector3
var rim:Vector3
var mist:Vector3
var sun:Vector3
var flash:=0.0
var initial:int
var weight:=0.0
var shade:=0.0
var revision:=-1
var passage:Dictionary
var zones:Array=[]
const KEYS:=["shade","mid","light","sky","halo","strength","mist","night","warmth"]

func _init(w:int,id:int)->void:
	initial=SKY[w][id%10]
	world=w
	filter.shader=PAINT
	_set_light(initial,0,false)

# A function of distance, so a return journey, a flag and a ghost all
# see the same weather. No timer to get stuck partway through a dissolve.
func locate(x:float,inside:bool)->void:
	if not inside:
		for zone:Dictionary in zones:
			var distance:=x-float(zone.x)
			if distance<0:break
			if distance>=zone.w:continue
			passage=zone
			var w:=float(zone.w)
			var ramp:=smoothstep(0,minf(1152,w*.43),minf(distance,w-distance))
			_set_light(Route.SKIES.find(zone.sky),roundi(96*ramp),zone.style=="vault")
			return
	passage={}
	_set_light(initial,0,false)

func _set_light(next:int,step:int,vault:bool)->void:
	var stamp:=((initial*12+next)*2+int(vault))*97+step
	if stamp==revision:return
	revision=stamp
	weight=step/96.0
	shade=weight if vault else 0.0
	mode=next
	var src:Array=SPECTRUM[initial]
	var dest:Array=SPECTRUM[next]
	for i in KEYS.size():
		if i<5:
			filter.set_shader_parameter(KEYS[i],Color(src[i]).lerp(Color(dest[i]),weight))
		else:
			filter.set_shader_parameter(KEYS[i],lerpf(src[i],dest[i],weight))
	filter.set_shader_parameter("aurora",lerpf(float(initial==RIBBONS),float(mode==RIBBONS),weight))
	filter.set_shader_parameter("vault",shade)
	filter.set_shader_parameter("bend",lerpf(_heat(initial),_heat(mode),weight))
	dark=lerpf(src[7],dest[7],weight)
	wash=rgb(src[9]).lerp(rgb(dest[9]),weight)
	rim=rgb(src[10]).lerp(rgb(dest[10]),weight)
	mist=rgb(src[4]).lerp(rgb(dest[4]),weight)
	sun=_sun(initial).lerp(_sun(mode),weight).normalized()

func _heat(s:int)->float:
	return 1.0 if world==8 else (0.63 if world==2 and s in [DAY,HONEY] else 0.0)

func _sun(s:int)->Vector3:
	if world==8:return Vector3(-0.69,0.51,0.51)
	if s in [DUSK,PEACH,EMBERS,HONEY]:return Vector3(0.72 if s!=PEACH else -0.72,0.48,0.48)
	if SPECTRUM[s][7]>=0.5:return Vector3(-0.58,0.58,0.56)
	if world in [3,5,9]:return Vector3(-0.45,0.62,0.64)
	return Vector3(-0.49,0.77,0.42)

static func rgb(text:String)->Vector3:
	var tone:=Color(text)
	return Vector3(tone.r,tone.g,tone.b)

func tune(layer:TextureRect,art:ArtBank,cam:Vector2,extent:Vector2,progress:float,t:float,low:bool)->void:
	if layer.material!=filter:
		layer.material=filter
		layer.texture=art.image_for(world)
	layer.size=extent
	var bias:=Vector2(clampf(progress,0,1),0.50+0.15*sin(cam.y*0.0016))
	# Slowly dim the horizon in a squall. No full-screen flashing.
	var storm:=lerpf(float(initial==GALE),float(mode==GALE),weight)
	flash=pow(maxf(0.0,cos(t*0.72)),18)*0.14*storm if storm>0 else 0.0
	filter.set_shader_parameter("flash",flash)
	filter.set_shader_parameter("extent",extent)
	filter.set_shader_parameter("bias",bias)
	filter.set_shader_parameter("phase",t)
	filter.set_shader_parameter("column",cam.x*0.00072)
	filter.set_shader_parameter("cheap",low)

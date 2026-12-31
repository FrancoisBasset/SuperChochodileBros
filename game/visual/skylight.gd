class_name Skylight
extends RefCounted

## Each chapter has its own time and weather. Haze, the direction of the
## key light, local highlights and the grading of the panorama change together.
enum { DAY, HONEY, BLUE, RAIN, PEACH, GALE, EMBERS, DUSK, ABYSS, RIBBONS, LILAC, MIST }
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
var evening:=false

func _init(w:int,id:int)->void:
	mode=SKY[w][id%10]
	world=w
	var spec:Array=SPECTRUM[mode]
	filter.shader=PAINT
	var keys:=["shade","mid","light","sky","halo","strength","mist","night","warmth"]
	for i in keys.size():
		filter.set_shader_parameter(keys[i],Color(spec[i]) if i<5 else spec[i])
	filter.set_shader_parameter("aurora",mode==RIBBONS)
	filter.set_shader_parameter("bend",1.0 if w==8 else (0.63 if w==2 and mode in [DAY,HONEY] else 0.0))
	dark=spec[7]
	wash=rgb(spec[9])
	rim=rgb(spec[10])
	mist=rgb(spec[4])
	evening=mode in [DUSK,PEACH,EMBERS,HONEY]
	sun=Vector3(-0.49,0.77,0.42)
	if w in [3,5,9]:sun=Vector3(-0.45,0.62,0.64)
	if evening:sun=Vector3(0.72 if mode!=PEACH else -0.72,0.48,0.48)
	elif dark>=0.5:sun=Vector3(-0.58,0.58,0.56)
	if w==8:sun=Vector3(-0.69,0.51,0.51)
	sun=sun.normalized()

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
	flash=pow(maxf(0.0,cos(t*0.72)),18)*0.14 if mode==GALE else 0.0
	filter.set_shader_parameter("flash",flash)
	filter.set_shader_parameter("extent",extent)
	filter.set_shader_parameter("bias",bias)
	filter.set_shader_parameter("phase",t)
	filter.set_shader_parameter("column",cam.x*0.00072)
	filter.set_shader_parameter("cheap",low)


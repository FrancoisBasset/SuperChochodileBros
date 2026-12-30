class_name Animator
extends RefCounted

## Feet-relative sprite player. Texture size never changes collision size.
var state := "idle"
var since := 0
var frame := 0

func update(h: Runner, t: int, win := false, fall := false) -> void:
	var selected := _choose(h, win, fall)
	if selected != state or t<since:
		state = selected
		since = t

func _choose(h: Runner, win: bool, fall: bool) -> String:
	if win: return "win"
	if fall or h.hit_stun>0: return "hurt"
	if h.diving: return "dive"
	if h.sliding: return "slide"
	if h.climbing: return "climb"
	if h.attack>12: return "fire"
	if h.swimming: return "swim"
	if h.carrying: return "carry"
	if h.spin: return "roll"
	if not h.ground:
		return "fall" if h.vel.y>40 else "jump"
	if absf(h.vel.x)>244: return "run"
	if absf(h.vel.x)>20: return "walk"
	if h.idle>=630: return "sleep"
	return "idle"

func paint(canvas: Ink, foot: Vector2, t: int, suit: int, face := 1.0, magnify := 1.0, tint := Color.WHITE, extra_angle := 0.0) -> void:
	var bank := canvas.art
	var config := bank.sheet
	var clip: Dictionary = config.clips.get(state,config.clips.idle)
	var age := maxi(t-since,0)
	var number := floori(age*clip.fps/60.0)
	var index: int = number % clip.frames.size() if clip.get("loop",true) else mini(clip.frames.size()-1,number)
	frame = int(clip.frames[index])
	var tile := bank.region_rect(config.atlas,frame)
	var reference := float(config.height)*magnify
	var s := reference/float(config.source_height)
	var correction: Dictionary = config.get("adjust",{}).get(str(frame),{})
	var bob := sin(age*0.085)
	var angle := extra_angle
	var lift := 0.0
	var stretch := 0.0
	match state:
		"idle","sleep":
			stretch = 0.019*bob
		"run":
			lift = -absf(sin(age*PI*0.25))*2.8
			stretch = cos(age*PI*0.25)*0.018
		"walk","carry":
			lift = -absf(sin(age*PI*0.125))*3.6
			angle += sin(age*0.29)*0.03
		"climb":
			angle = sin(age*0.33)*0.085
		"dive":
			angle += 1.23
		"swim":
			angle += sin(age*0.15)*0.14
		"roll":
			angle += clampf(age/16.0,0,1)*TAU
		"win":
			lift = -absf(sin(age*PI/36))*17
			angle = bob*0.06
		"fire":
			angle -= 0.10*maxf(0,1-age/9.0)
	var dst := Vector2(tile.size.x*s*(1-stretch*0.4),tile.size.y*s*(1+stretch)*float(correction.get("scale_y",1)))
	var origin := foot + Vector2(correction.get("dx",0)*face,correction.get("dy",0)+lift)*magnify
	var pivot := origin-Vector2(0,dst.y*0.5)
	var scale := Vector2(face,1)
	var item: String = Atlas.COSTUMES[suit].item
	var color := Color(Atlas.COSTUMES[suit].color)
	if item == "orbit":
		canvas.glow(pivot,dst.y*0.93,Color(color,0.75*tint.a))
	canvas.draw_set_transform(pivot,angle*face,scale)
	canvas.draw_texture_rect_region(bank.textures[config.atlas],Rect2(-dst*0.5,dst),tile,tint)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if suit > 0:
		_costume(canvas,suit,pivot,angle,scale,dst,tint,t,s)
	if state=="sleep":
		canvas.txt("Z",pivot+Vector2(26,-38+bob*4)*magnify,roundi(19*magnify),Color.WHITE,true,4)
		canvas.txt("z",pivot+Vector2(42,-56-bob*3)*magnify,roundi(15*magnify),Color.WHITE,true,4)

func _costume(c: Ink,suit:int,p:Vector2,angle:float,scale:Vector2,d:Vector2,tint:Color,t:int,unit:float) -> void:
	var anchors:Array=c.art.sheet.get("anchors",[])
	var pin: Array=anchors[frame] if frame<anchors.size() else [0.09,0.22]
	# The anchor lies where the yellow crest meets the forehead. Each hat has
	# a distinct offset from that point. Flips and rolls use the sprite pivot.
	var at:=Vector2(float(pin[0]),float(pin[1])-0.5)*d
	var offset:Vector2=[Vector2.ZERO,Vector2(-59,85),Vector2(7,-20),Vector2(-29,-16),
		Vector2(-6,-31),Vector2(-19,-29),Vector2(-1,-30)][suit]
	var widths:=[0,147,123,137,123,155,102]
	var pinch:=clampf(d.y/(unit*193.0),0.52,1.0)
	var pos:=p+(at+offset*unit*Vector2(1,pinch)).rotated(angle)*scale
	var tilt:=0.065*sin(t*0.17) if suit==1 else (-0.1 if suit==6 else 0.0)
	c.sprite("costumes",suit-1,pos,float(widths[suit])*unit,tint,false,(angle+tilt)*scale.x,scale*Vector2(1,pinch))
	if suit==5:
		for i in 3:
			var a:=i*TAU/3+t*0.09
			c.starlet(p+Vector2(cos(a)*0.63,sin(a)*0.38)*d.y,d.y*(0.075+sin(a)*0.02),Color(MINT_GLOW,tint.a),a)

const MINT_GLOW:=Color("d5bdff")

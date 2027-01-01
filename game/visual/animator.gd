class_name Animator
extends RefCounted

## One sheet and one timeline for the runner, the rival and all menu props.
## Angles and offsets are visual only. Facing the player never changes aim.
const MINT_GLOW:=Color("d5bdff")
const FITTING:=["idle","run","win","look","jump","fire","sleep"]
var state:="idle"
var since:=0
var frame:=-1
var grounded:=true
var landed:=-100
var outline:=false
var wash:=Color.WHITE
var bounce:=Vector4.ZERO
var power:=0

func update(h:Runner,t:int,win:=false,fall:=false)->void:
	if t<since:landed=-100
	if h.ground and not grounded and state in ["jump","fall","glide","dive","roll","dash"]:landed=t
	grounded=h.ground!=null
	power=1 if h.shell else (2 if h.suds else (3 if h.rime else 0))
	var selected:=_choose(h,win,fall)
	if selected=="idle" and t-landed<5:selected="land"
	select(selected,t)

func select(action:String,t:int)->void:
	if action!=state or t<since:
		state=action
		since=t

func _choose(h:Runner,win:bool,fall:bool)->String:
	if win:return "win"
	if fall or (h.hit_stun and not h.sliding):return "hurt"
	if h.tumble or h.spin:return "roll"
	if h.diving:return "dive"
	if h.sliding:return "slide"
	if h.dash or h.pollen or h.surge:return "dash"
	var waiting:=h.idle>=Runner.LOOK_TICKS
	if h.swing>=0:return "look" if waiting else "swing"
	if h.climbing:return "look" if waiting and not h.vel.y else "climb"
	if waiting and h.bud>=0:return "look"
	if h.attack>9:return "fire"
	if h.charge>9:return "charge"
	var resting:="look" if waiting else "idle"
	if h.manta>=0:return resting
	if h.planet>=0:return "run" if absf(h.orbit_speed)>81 else resting
	if h.gliding:return "glide"
	if waiting and h.vel.is_zero_approx() and (h.swimming or h.fx.has("space")):return "look"
	if h.swimming:return "swim"
	if not h.ground:return "fall" if h.vel.y>40 else "jump"
	if absf(h.vel.x)>244:return "run"
	if absf(h.vel.x)>20:return "walk"
	if h.carrying and not waiting:return "carry"
	return resting

func illuminate(w:int,sky:Skylight,local:BounceLight)->void:
	var light:Vector3=Skylight.WASH[w].lerp(sky.wash,0.42)
	light=Vector3.ONE.lerp(light,0.44)
	wash=Color(light.x,light.y,light.z)
	if local:bounce=Vector4(local.light.x,local.light.y,local.light.z,local.side)
	else:bounce=Vector4.ZERO

## Draw using the actual feet, including on the far side of a planet.
func runner(c:Ink,h:Runner,foot:Vector2,t:int,suit:int,tint:Color,angle:=0.0)->void:
	var scale:=1.16
	var at:=foot+Vector2(0,3)
	if h.planet>=0:
		angle=h.angle
		at=foot-Vector2(0,Runner.HEIGHT*.5)+Vector2.DOWN.rotated(angle)*(Runner.HEIGHT*.5+3)
	elif h.tumble:
		angle=h.rotation*h.face
		scale=1.02
	elif h.sliding:scale=.97
	elif h.spin:angle=h.face*(17-h.spin)*TAU/17
	elif h.pollen or h.surge or (h.dash and h.fx.has("space")):
		var heading:=h.vel if h.pollen else h.jet
		angle=Vector2(absf(heading.x),heading.y).angle()*h.face
	elif h.bud>=0:
		at.y+=9
	elif h.ground and h.ground.rise:
		angle=atan(h.ground.grade())*.75
	elif h.swing>=0 and state=="swing":
		angle=clampf(-h.vel.x*.00059,-.34,.34)
	elif h.climbing:
		at.x+=clampf(float(h.fx.get("vine",h.pos.x))-h.pos.x,-11.0,11.0)
	paint(c,at,t,suit,h.face,scale,tint,angle,h.planet>=0)

func paint(canvas:Ink,foot:Vector2,t:int,suit:int,face:=1.0,magnify:=1.0,tint:=Color.WHITE,extra_angle:=0.0,rotate_feet:=false)->void:
	var bank:=canvas.art
	var config:=bank.sheet
	var age:=maxi(t-since,0)
	frame=bank.pose(state,age,face)
	var tile:=bank.region_rect(config.atlas,frame)
	var reference:=float(config.height)*magnify
	var correction:Dictionary=config.get("adjust",{}).get(str(frame),{})
	var native:=float(correction.get("facing",1))
	var flip:=1.0 if native==0 else face*native
	var s:=reference*float(correction.get("scale",1))/float(config.source_height)
	var bob:=sin(age*.068)
	var angle:=0.0
	var lift:=0.0
	var stretch:=0.0
	match state:
		"idle","sleep","carry":
			stretch=.012*bob
		"look","greet":
			# One small nod on turning, then stay squarely facing the player.
			stretch=.011*bob-.046*sin(PI*minf(1,age/12.0))
		"run","walk":
			var half_stride:=8.0 if state=="run" else 12.0
			var phase:=(age/half_stride+.25)*PI
			lift=-absf(sin(phase))*(3.6 if state=="run" else 2.2)
			stretch=cos(phase*2)*.012
			angle=sin(phase)*.034
		"jump","fall","glide","dash":
			angle=-.05*cos(age*.12)
			stretch=.028*exp(-age*.16)
		"land":stretch=-.063*sin(age*PI/5)
		"climb":
			angle=sin(age*.18)*.025
			stretch=.012*bob
		"swing":lift=sin(age*.12)*1.6
		"dive":
			angle=1.37*minf(1,(age+2)/6.0)
			lift=-7
		"swim":angle=sin(age*.15)*.14
		"win":
			lift=-absf(sin(age*PI/36))*14
			angle=bob*.055
		"fire":angle=-.09*maxf(0,1-age/9.0)
		"charge":stretch=.012*sin(age*.68)
		"hurt":angle=-.18
		"defeat":stretch=.008*bob
	angle=extra_angle+angle*face
	var dst:=tile.size*s*Vector2(1-stretch*.4,(1+stretch)*float(correction.get("scale_y",1)))
	var offset:=Vector2(correction.get("dx",0)*face,correction.get("dy",0)+lift)*magnify-Vector2(0,dst.y*.5)
	var pivot:=foot+(offset.rotated(extra_angle) if rotate_feet else offset)
	var unit:=reference/229.0
	if suit==5:canvas.glow(pivot,dst.y*.87,Color(Color(Atlas.COSTUMES[suit].color),.68*tint.a))
	if state=="swing":
		var handle:=pivot+Vector2(41*flip,19).rotated(angle)*unit
		canvas.draw_set_transform(handle,angle,Vector2(flip,1))
		canvas.pill(Vector2.ZERO,Vector2(31,130)*unit,Color(Ink.NAVY,tint.a),14*unit)
		canvas.pill(Vector2.ZERO,Vector2(26,124)*unit,Color(Ink.HONEY,tint.a),13*unit)
		canvas.pill(Vector2(-4,0)*unit,Vector2(6,119)*unit,Color(Ink.MILK,tint.a),3*unit)
		canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	var transform:=Vector2(flip,1)
	canvas.draw_set_transform(pivot,angle,transform)
	_tile(canvas,bank.textures[config.atlas],dst,tile,tint,flip,unit)
	canvas.draw_set_transform_matrix(Transform2D.IDENTITY)
	if suit or power:
		_costume(canvas,suit,pivot,angle,flip,dst,tint,t,unit,face)
	if state=="sleep":
		canvas.txt("Z",pivot+Vector2(26,-38+bob*4)*magnify,roundi(19*magnify),Color.WHITE,true,4)
		canvas.txt("z",pivot+Vector2(42,-56-bob*3)*magnify,roundi(15*magnify),Color.WHITE,true,4)

func _tile(c:Ink,texture:Texture2D,d:Vector2,src:Rect2,tint:Color,flip:float,unit:float)->void:
	if outline:
		for dir in [Vector2.LEFT,Vector2.RIGHT,Vector2.UP,Vector2.DOWN]:
			c.draw_texture_rect_region(texture,Rect2(-d*.5+dir*unit*4.2,d),src,Color(.07,.08,.23,.9*tint.a))
	var base:=tint*wash
	if bounce==Vector4.ZERO:
		c.draw_texture_rect_region(texture,Rect2(-d*.5,d),src,base)
		return
	# Interpolated left and right vertex colours preserve the soft edges and
	# the direction of firelight from the live scene without another viewport.
	var hue:=Color(bounce.x,bounce.y,bounce.z,0)
	var a:=base+hue*(.18-.15*bounce.w*flip)
	var b:=base+hue*(.18+.15*bounce.w*flip)
	var sz:=texture.get_size()
	var lo:=src.position/sz
	var hi:=src.end/sz
	var points:=PackedVector2Array([-d*.5,Vector2(d.x,-d.y)*.5,d*.5,Vector2(-d.x,d.y)*.5])
	var uv:=PackedVector2Array([lo,Vector2(hi.x,lo.y),hi,Vector2(lo.x,hi.y)])
	c.draw_polygon(points,PackedColorArray([a,b,b,a]),uv,texture)

func _costume(c:Ink,suit:int,p:Vector2,angle:float,flip:float,d:Vector2,tint:Color,t:int,unit:float,face:float)->void:
	var anchors:Array=c.art.sheet.get("anchors",[])
	var pin:Array=anchors[frame] if frame<anchors.size() else [0.09,0.22]
	var at:=Vector2(float(pin[0])*flip,float(pin[1])-.5)*d
	# Offset in source pixels from the crest, including the native left pose.
	var side:=1.0 if state in ["look","greet","win"] else face
	var offset:Vector2=[Vector2.ZERO,Vector2(-51,87),Vector2(-6,-24),Vector2(-28,-20),
		Vector2(-11,-31),Vector2(-15,-29),Vector2(-8,-25)][suit]
	var widths:=[0,129,129,152,125,155,102]
	var pinch:=clampf(d.y/(unit*201.0),.7,1.0)
	var turn:=Vector2(side,pinch)
	if state in ["look","greet","win"]:
		offset.x=[0,-16,10,-22,0,-8,0][suit]
		if suit==1:offset.y=108
	if state=="climb":offset.x=0
	var pos:=p+(at+offset*unit*turn).rotated(angle)
	if suit==1:turn.y*=.63
	if power:
		Regalia.wear(c,power,p+at.rotated(angle),angle,side,unit,tint,state in ["look","win","greet"])
		return
	var tilt:=.065*sin(t*.17) if suit==1 else (-.1 if suit==6 else .0)
	c.sprite("costumes",suit-1,pos,float(widths[suit])*unit,tint,false,angle+tilt*side,turn)
	if suit==5:
		for i in 3:
			var a:=i*TAU/3+t*.09
			c.starlet(p+Vector2(cos(a)*.63,sin(a)*.38)*d.y,d.y*(.075+sin(a)*.02),Color(MINT_GLOW,tint.a),a)

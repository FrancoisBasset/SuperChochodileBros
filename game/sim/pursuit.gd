class_name Pursuit
extends RefCounted

## A Gobe-pont follows the actual bridge profile. Its bite removes planks
## from the collision grid temporarily. The bridge grows back at the exit
## so that returning for a missed collectible is always possible.
const GRACE:=96
const RADIUS:=114.0
const STUN:=28
var decks:Array[Platform]=[]
var origin:=Vector2.ZERO
var finish:=0.0
var bottom:=0.0
var speed:=0.0
var delay:=0
var key:=""
var launch:=0.0
var t:=0
var off:=0
var chomp:=0
var pause:=0
var catches:=0
var bells:=0
var nose:=Vector2.ZERO
var next:=0
var won:=false
var last:=Vector2.ZERO
var slope:=0.0
var dropping:=0

func _init(f:Dictionary,index:int,stage:Terrain)->void:
	key="hunt#%d"%index
	origin=Route.point(f)
	finish=origin.x+f.w
	bottom=origin.y+f.h
	speed=f.get("speed",301)
	delay=int(f.get("phase",53))
	launch=origin.y+f.get("a",f.h*.5)
	for tile:Platform in stage.all:
		if tile.kind=="rusk" and Route.box(f).has_point(tile.original.get_center()):
			decks.append(tile)
	decks.sort_custom(func(a:Platform,b:Platform):return a.original.position.x<b.original.position.x)
	nose=Vector2(origin.x-218,launch+129)
	last=nose

func check(g:Tour)->void:
	if off:
		if off<GRACE:
			off+=1
			for i in decks.size():
				var tile:=decks[i]
				if off>=15+i*4 or off==GRACE:tile.enabled=true
		return
	var h:=g.hero
	if not t:
		if g.switches.has(key) or g.start.x>=finish:
			off=GRACE
			return
		if h.pos.x<origin.x or h.pos.x>finish or h.pos.y<origin.y-121 or h.pos.y>bottom:return
		g.events.append(["hunt",h.center()])
	t+=1
	chomp=maxi(0,chomp-1)
	pause=maxi(0,pause-1)
	last=nose
	if h.pos.x>=finish:
		stop(g,true)
		return
	if h.pos.x<origin.x-110 or h.pos.y<origin.y-711 or h.pos.y>bottom+174:
		stop(g,false)
		return
	if h.ground and h.ground.kind=="rusk" and h.ground.phase and not h.ground.used and h.ground in decks:
		pause=STUN
		h.ground.used=true
		h.ground.bump=g.t
		bells+=1
		g.events.append(["chill",h.pos])
	var warn:=smoothstep(0,delay,t)
	if t<=delay:
		nose.x=origin.x-218+103*warn
		nose.y=launch+142-258*warn
		return
	if pause:return
	# Catch up to fast players from outside the view. Never accelerate
	# during a close call. The minimum lead stays skill-dependent.
	var gap:=h.pos.x-nose.x
	var sprint:=smoothstep(232,477,gap)*262
	nose.x+=Runner.STEP*(speed+sprint)
	if nose.x>finish-14:
		nose.x=finish-14
		dropping+=1
	var ate_support:=false
	var want:=launch-113.0
	if not decks.is_empty():
		var tile:=decks[mini(next,decks.size()-1)]
		var ground:=tile.rect.position.y
		var dx:=tile.rect.get_center().x-nose.x
		want=ground-87-53*smoothstep(29,183,dx)
		if dx<7 and next<decks.size():
			tile.enabled=false
			if h.ground==tile:
				ate_support=true
				h.ground=null
				h.grace=6
			next+=1
			chomp=16
			g.events.append(["crunch",tile.rect.get_center()])
	# The jaws track the next platform with a small wind-up. The edge of
	# the upper lip is the foremost point of the bite, at nose.x.
	nose.y=move_toward(nose.y,want+cos(t*.079)*16,7.2)
	slope=lerpf(slope,clampf((last.y-nose.y)*.048,-.38,.38),.17)
	var delta:=h.center()-bite()
	if (ate_support or delta.length_squared()<RADIUS*RADIUS) and not h.invul and not h.dash:
		h.hurt(bite(),g.events,g.stage,"hunt")
		# The snout tosses the rider forward for another shot at a landing.
		# Keep the normal damage, shield and recovery window.
		if h.hp>0 and not h.ground and h.hit_stun and not h.sliding:
			h.bounce(680)
			h.hit_stun=6
			h.vel.x=382.0
			h.face=1
		pause=49
		catches+=1
		g.events.append(["gulp",nose])
	if dropping>=14:off=1

func bite()->Vector2:
	return nose-Vector2(97,0)

func stop(g:Tour,escaped:bool)->void:
	off=1
	if escaped:
		won=true
		g.switches[key]=true
		g.events.append(["escape",g.hero.center(),catches])
		if not catches:g.style_points+=650
	else:
		# Retreat and wait to rearm. Bell bonuses remain one-use.
		t=0
		off=0
		for tile in decks:tile.enabled=true
		nose=Vector2(origin.x-218,launch+129)
		pause=0
		dropping=0
		chomp=0
		next=0

class_name Balance
extends RefCounted

## A single signed displacement, in pixels, constrains both platforms.
## Positive means the left pan has gone down. The load is sampled before
## moving the runner, keeping both the foot delta and the sweep in sync.
var left:Platform
var right:Platform
var travel:float
var weight:float
var top:float
var distance:=0.0
var velocity:=0.0
var delay:=0

func _init(a:Platform,b:Platform)->void:
	left=a if a.original.position.x<b.original.position.x else b
	right=b if a==left else a
	travel=left.motion.y
	weight=left.speed
	top=minf(left.original.position.y,right.original.position.y)-travel-98.0

func tick(g:Runner,stage:Terrain,switches:Dictionary,events:Array)->void:
	var load:=0.0
	if g:
		if g.ground==left:load=1.0
		if g.ground==right:load=-1.0
	if load:
		delay=86
		var impulse:=1.68 if g.spring>0 else 1.0
		velocity=move_toward(velocity,load*weight*impulse,934.0*impulse*Runner.STEP)
		if g.spring>0 and velocity*load<weight:velocity=load*weight
	elif delay:
		delay-=1
		velocity=move_toward(velocity,0,1310.0*Runner.STEP)
	else:
		velocity=move_toward(velocity,clampf(-distance*4.2,-weight*0.43,weight*0.43),772*Runner.STEP)
	var predicted:=clampf(distance+velocity*Runner.STEP,-travel,travel)
	# Editing a shaft too close to a roof must never crush the rider.
	if load and (predicted-distance)*load<0.0:
		var step:=Vector2(0,(predicted-distance)*load)
		if stage.head_blocked(g.pos+step,g.height()):
			velocity=0
			predicted=distance
	distance=predicted
	if absf(distance)>=travel:
		velocity=0
		if not switches.has(left.link):
			switches[left.link]=true
			var pan:=left if distance>0 else right
			events.append(["weigh",Vector2(pan.rect.get_center().x,pan.original.position.y+travel)])
	_lift(left,distance)
	_lift(right,-distance)

func _lift(panel:Platform,diff:float)->void:
	var y:=panel.original.position.y+diff
	panel.delta.y=y-panel.rect.position.y
	panel.rect.position.y=y
	panel.warning=clampf(diff/travel,0,1)

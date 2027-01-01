class_name Cadence
extends RefCounted

## Change only the 3D buffers and decorative layers. The HUD, sprites,
## collisions, input and replay clock are independent of this decision.
enum Preset { AUTO, QUALITY, SPEED, BATTERY }
const LABELS:=["Auto","Qualité","Fluide","Éco 30"]
const SCALE:=[1.0,.90,.78]
const WINDOW:=48
var preset:=Preset.AUTO
var tier:=0
var skip:=16
var count:=0
var late:=0
var clear:=0
var last:=0

func configure(value:int)->void:
	if preset==value:return
	preset=value
	tier=2 if value>=Preset.SPEED else 0
	clear=0
	reset()

func reset()->void:
	# Ignore level loads, app suspension and the cost of resizing a viewport.
	skip=16
	last=0
	late=0
	count=0

func update(now:int)->void:
	if preset!=Preset.AUTO:return
	var lapse:=now-last
	last=now
	if lapse<=0 or lapse>400000:return
	if skip:
		skip-=1
		return
	if lapse>21100:late+=1
	count+=1
	if count<WINDOW:return
	# Wait for a sustained slowdown. A single hitch or a focus loss cannot
	# degrade the picture. Stay at this tier for the rest of the level.
	if late>=11 and tier<2:
		tier+=1
		clear=0
		reset()
		return
	clear=mini(clear+1,20) if late<=1 else 0
	count=0
	late=0

func begin_level()->void:
	# Probe the next tier on a scene change, only after 16 stable seconds.
	if preset==Preset.AUTO and clear>=20:tier=maxi(0,tier-1)
	clear=0
	reset()

func target()->int:
	return 30 if preset==Preset.BATTERY else 60

static func buffer(extent:Vector2,quality:int)->Vector2i:
	var factor:float=minf(1.0,1984.0/extent.x)*SCALE[quality]
	return Vector2i((extent*factor).round()).max(Vector2i.ONE*2)

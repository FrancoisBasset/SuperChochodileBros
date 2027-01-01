class_name Constellation
extends RefCounted

## The tenth seal cannot be broken by damage alone. The nine islands
## return in three constellations. Land on the lit dais in the correct
## order. Each trio heals one heart and repositions all three platforms.
const ORDER:=[1,0,2, 1,2,0, 2,0,1]
const SHAPES:=[
	[[-696,199,22,16],[-436,102,0,9],[-152,180,25,11]],
	[[-709,109,14,24],[-487,211,45,21],[-194,129,28,21]],
	[[-646,211,55,22],[-359,143,45,49],[-129,201,23,28]]
]
const WIDTH:=[163,142,125]
const FINISH:=93
const DELAY:=51
var origin:Vector2
var tiles:Array[Platform]=[]
var old:Array[Platform]=[]
var active:=false
var count:=0
var time:=0
var beat:=0
var finale:=0
var last:=Vector2.ZERO
var chime:=0
var part:=0

func _init(at:Vector2,terrain:Terrain)->void:
	origin=at
	for deck:Platform in terrain.all:
		if deck.kind in ["pulse","move","cloud"] and deck.original.get_center().x>at.x-817 and deck.original.get_center().x<at.x+140 and absf(deck.original.position.y-at.y)<362:
			old.append(deck)
	for j in 3:
		var tile:=Platform.new({"type":"constellation","x":at.x-510,"y":at.y-160,"w":WIDTH[0],"h":42},terrain.all.size())
		tile.enabled=false
		terrain.all.append(tile)
		# The dais moves along X when the constellation changes, so keep
		# it in the broad phase for the whole width of the throne room.
		terrain._store(terrain._cells,at.x-973,at.x+185,tile)
		tiles.append(tile)

func begin(p:Vector2,events:Array)->void:
	active=true
	last=p
	events.append(["awaken",p])
	_layout(0)

func goal()->Platform:
	return tiles[ORDER[count]] if active and count<9 else null

func point()->Vector2:
	var s:=goal()
	if not s:return origin-Vector2(45,146)
	return Vector2(s.rect.get_center().x,s.rect.position.y)

func _layout(n:int)->void:
	part=n
	beat=0
	for j in 3:
		tiles[j].original=tiles[j].rect
		tiles[j].enabled=false

func position(j:int)->Vector2:
	var place:Array=SHAPES[part][j]
	var wave:=time*(.023+part*.005)+j*2.39
	var delta:=Vector2(place[0]+sin(wave)*place[2],-place[1]+cos(wave*1.13)*place[3])
	return origin+delta-Vector2(WIDTH[part]*.5,0)

func advance(h:Runner,shots:Array[Shot],events:Array)->void:
	time+=1
	chime=maxi(0,chime-1)
	beat+=1
	for s:Platform in old:s.enabled=false
	for j in 3:
		var tile:=tiles[j]
		var prev:=tile.rect.position
		var u:=smoothstep(6,DELAY,beat)
		tile.rect.position=tile.original.position.lerp(position(j),u)
		tile.rect.size.x=lerpf(tile.original.size.x,WIDTH[part],u)
		tile.enabled=beat>=DELAY and not finale
		tile.delta=tile.rect.position-prev if tile.enabled and beat>DELAY else Vector2.ZERO
	if finale:
		finale+=1
		return
	if beat<DELAY:return
	var period:=93-17*part
	if (beat-DELAY)%period==29:
		var x:=clampf(h.pos.x+h.vel.x*.16,origin.x-790,origin.x+70)
		_meteor(shots,x,0)
		if part:
			var side:=1 if x<origin.x-425 else -1
			_meteor(shots,x+side*243,11)
		if part==2:
			var y:=origin.y-(119 if (beat/period)%2 else 36)
			var bolt:=Shot.new("meteorite",Vector2(origin.x-38,y),Vector2(-283,0),15,215)
			bolt.tint=9
			shots.append(bolt)
		events.append(["warn",Vector2(x,origin.y-451)])

func _meteor(shots:Array[Shot],x:float,lag:int)->void:
	var drop:=Shot.new("eclipse",Vector2(x,origin.y-467),Vector2(0,357+35*part),17,173,39-5*part+lag)
	drop.tint=9
	drop.floor_y=origin.y
	drop.gravity=321
	shots.append(drop)

func contact(h:Runner,shots:Array[Shot],events:Array)->void:
	if finale or beat<DELAY or h.hp<=0 or h.ground!=goal():return
	last=point()
	count+=1
	chime=29
	events.append(["kindle",last,count])
	if count%3==0:
		shots.clear()
		h.hp=mini(Runner.MAX_HP,h.hp+1)
		events.append(["heal",h.center()])
		if count==9:
			finale=1
			h.invul=maxi(FINISH,h.invul)
			events.append(["align",last])
		else:
			_layout(count/3)
			h.bounce(655)
			h.buffer=0

func release()->void:
	active=false
	for s:Platform in tiles:s.enabled=false
	# Pulses and clouds get their scheduled state back on the next tick.
	for s:Platform in old:
		if s.kind=="move":s.enabled=not s.broken

class_name Encore
extends RefCounted

## Each tape is a clean, uninterrupted, complete run. A separate simulation
## plays its exact button mask and original 32-bit stick samples, one per tick.
## It never gets a reference to the real player's mutable terrain or events.
const FORMAT := 2
const SAMPLE := 5
const MAX_TICKS := 108000
const BLOCK := SAMPLE*600
const DIGEST := 32
const MAX_HEADER := 16384
const MAX_SIZE := MAX_TICKS*SAMPLE+MAX_HEADER+2+DIGEST

var file_name:=""
var racing:=false
var recording:=false
var leader:Tour
var best:=0
var length:=0
var data:=PackedByteArray()
var playback:=PackedByteArray()
var splits:={}
var marks:={}
var current:=-1
var split_ticks:=0
var difference:=0
var faster:=false
var failed:=false

static func location(path:String,id:int,expert:bool)->String:
	return path+".%s%02d.race"%["b" if expert else "a",id]

func _init(g:Tour,logbook:Journal)->void:
	if logbook.path.is_empty() or not g.fresh or g.time:return
	racing=g.blaze!=null
	file_name=location(logbook.path,g.id,racing)
	recording=true
	var entry:=logbook.record(g.id,racing)
	if not entry.get("ghost",0):return
	if load_best(g,entry.ghost):
		leader=Tour.new(g.data,{},racing)

static func _digest(bytes:PackedByteArray)->PackedByteArray:
	var context:=HashingContext.new()
	context.start(HashingContext.HASH_SHA256)
	context.update(bytes)
	return context.finish()

func load_best(g:Tour,expected:int)->bool:
	if not FileAccess.file_exists(file_name):return false
	var f:=FileAccess.open(file_name,FileAccess.READ)
	if not f:return false
	var size:=f.get_length()
	if size<=2+DIGEST or size>MAX_SIZE:return false
	var signature:=f.get_buffer(DIGEST)
	var bytes:=f.get_buffer(size-DIGEST)
	f.close()
	if bytes.size()!=size-DIGEST or signature!=_digest(bytes):return false
	var header:=bytes.decode_u16(0)
	if header>MAX_HEADER or header<2 or header+2>=bytes.size():return false
	var json:=JSON.new()
	if json.parse(bytes.slice(2,2+header).get_string_from_utf8())!=OK or not json.data is Dictionary:
		return false
	var m:Dictionary=json.data
	if m.get("format")!=FORMAT or m.get("id")!=g.id or m.get("rev")!=g._version or m.get("trial")!=racing:
		return false
	if racing and m.get("rule")!=Blaze.rules[g.id]:return false
	if not Journal._integer(m.get("time"),MAX_TICKS) or m.time!=expected or m.time<1:return false
	if bytes.size()!=2+header+int(m.time)*SAMPLE or not m.get("splits") is Dictionary:return false
	for key in m.splits:
		if not key.is_valid_int() or int(key)<0 or int(key)>=g.data.items.size():return false
		if g.data.items[int(key)].type!="checkpoint" or not Journal._integer(m.splits[key],expected):return false
	playback=bytes.slice(2+header)
	for n in range(0,playback.size(),SAMPLE):
		var axis:=playback.decode_float(n)
		if not is_finite(axis) or absf(axis)>1 or playback[n+4]>31:
			playback.clear()
			return false
	splits=m.splits
	best=expected
	return true

func frame(g:Tour)->void:
	if not recording:return
	if g.deaths or g.time>MAX_TICKS or g.time!=length+1 or g.state in [Tour.State.LOST,Tour.State.FALL]:
		recording=false
		leader=null
		split_ticks=0
		return
	if leader:
		if length<best:
			leader.step(playback.decode_float(length*SAMPLE),playback[length*SAMPLE+4])
			# Retire incompatible replays (e.g. after changing native physics).
			if (leader.state!=Tour.State.PLAY if length+1<best else leader.state!=Tour.State.WON):
				leader=null
				best=0
				splits.clear()
		elif length>=best+60:
			leader=null
	var offset:=length*SAMPLE
	if offset==data.size():data.resize(offset+BLOCK)
	data.encode_float(offset,g.control.axis)
	data[offset+4]=g.control.held
	length+=1
	split_ticks=maxi(0,split_ticks-1)
	if g.flag!=current and g.flag>=0:
		current=g.flag
		var key:=str(current)
		marks[key]=length
		if splits.has(key):
			split_ticks=138
			difference=length-int(splits[key])

func save_best(g:Tour)->int:
	if not recording or length!=g.time or g.state!=Tour.State.WON or not length or (best and length>=best):return best
	var meta:={"format":FORMAT,"id":g.id,"rev":g._version,"trial":racing,"time":length,"splits":marks}
	if racing:meta.rule=Blaze.rules[g.id]
	var header:=JSON.stringify(meta).to_utf8_buffer()
	if header.size()>MAX_HEADER:return best
	var bytes:=PackedByteArray()
	bytes.resize(2)
	bytes.encode_u16(0,header.size())
	bytes.append_array(header)
	bytes.append_array(data.slice(0,length*SAMPLE))
	var temporary:=file_name+".new"
	var f:=FileAccess.open(temporary,FileAccess.WRITE)
	failed=true
	if not f:return best
	f.store_buffer(_digest(bytes))
	f.store_buffer(bytes)
	f.flush()
	var ok:=f.get_error()==OK
	f.close()
	if not ok or DirAccess.rename_absolute(temporary,file_name)!=OK:return best
	failed=false
	faster=true
	return length

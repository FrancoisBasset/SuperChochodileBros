class_name Soundscape
extends Node

## Two independent crossfades for music and environment. One-shots share a bounded
## pool. Only the two most recent soundtracks are kept during a transition.
const POOL := 12
const EVENTS := {
	"hunt":"roar","chill":"double","crunch":"break","gulp":"roar","escape":"checkpoint",
	"awaken":"seal","kindle":"star","align":"seal",
	"rime":"heal","carom":"double","thaw":"break","freeze":"shard","splinter":"break",
	"brace":"warn","split":"break","charge":"slide","skid":"land",
	"suds":"heal","blow":"splash","foam":"double","armor":"checkpoint","bore":"impact","takeoff":"double","perch":"land","twirl":"slide","thread":"shard","bloom":"double","feed":"shard","resist":"warn","dispel":"checkpoint","wisp":"shard","weigh":"switch","shatter":"break","liberate":"checkpoint","ready":"shard","nova":"impact","ring":"warp","combo":"coin","parry":"strike",
	"petal":"shard","catch":"heal","tumble":"slide","launch":"double","bowl":"strike","burst":"impact","attach":"switch","switch_line":"switch","surge":"splash","feather":"heal","ice":"break","reflect":"shard","flip":"switch","sling":"double","grip":"tap","vault":"double","dash":"slide","prize":"star","kick":"jump",
	"jump":"jump","double":"double","fire":"fire","slide":"slide","dive":"slide","land":"land",
	"coin":"coin","shard":"shard","star":"star","heal":"heal","hurt":"hurt","break":"break",
	"impact":"impact","poof":"poof","switch":"switch","warp":"warp","checkpoint":"checkpoint",
	"roar":"roar","strike":"strike","seal":"seal","win":"win","lost":"lost","splash":"splash",
	"warn":"warn","guardian":"roar","phase":"seal","clang":"warn","secret":"star","key":"shard",
	"orb":"heal","sign":"tap","unlock":"checkpoint","bounce":"jump","chime":"double","spring":"double","life":"star",
	"shield":"heal","magnet":"heal","haste":"heal","fall":"hurt","return":"warp","seed":"poof"
}
const EMPHASIS := {
	"tap":0.55,"fire":0.61,"land":0.4,"coin":0.64,"warn":0.69,"roar":0.75,
	"win":1.1,"star":0.95,"jump":0.69,"break":0.9,"poof":0.67
}
const LIMIT := {"land":0.15,"coin":0.052,"fire":0.084,"poof":0.14,"warn":0.12,"heal":0.19}
var settings:Dictionary
var sounds := {}
var pool:Array[AudioStreamPlayer]=[]
var songs:Array[AudioStreamPlayer]=[]
var beds:Array[AudioStreamPlayer]=[]
var slot:=0
var cue:=-1
var region:=-1
var bookmark:=0.0
var current_song:=0
var current_bed:=0
var cooldown:={}
var ducked:=false
var suspended:=false
var duck:=1.0

func _player() -> AudioStreamPlayer:
	var voice:=AudioStreamPlayer.new()
	voice.volume_linear=0.0
	add_child(voice)
	return voice

func setup(prefs: Dictionary) -> void:
	settings=prefs
	for i in 2:
		songs.append(_player())
		beds.append(_player())
	for i in POOL:
		pool.append(_player())
	for key in EVENTS.values():
		if not sounds.has(key):
			var file:String="res://assets/sounds/"+key+".ogg"
			if ResourceLoader.exists(file):
				sounds[key]=load(file)
	set_scene(0)

func _play_track(player:AudioStreamPlayer,path:String,offset:=0.0) -> void:
	player.stop()
	player.volume_linear=0.0
	player.stream=null
	if path and ResourceLoader.exists(path):
		player.stream=load(path)
		player.play(offset)
		player.stream_paused=suspended

static func theme(world:int,fighting:bool,room:Sanctuary=null)->int:
	if room and room.inside:
		if room.wisps:return 12
		if room.wardens:return 13
		return 14
	if fighting:return 11 if world==9 else 10
	return world

func set_scene(world:int,fighting:=false,room:Sanctuary=null) -> void:
	var track:=theme(world,fighting,room)
	if cue!=track:
		var offset:=0.0
		if cue==world and track>=12:
			bookmark=songs[current_song].get_playback_position()
		elif cue>=12 and track==region:
			offset=bookmark
			bookmark=0.0
		else:
			bookmark=0.0
		cue=track
		current_song=1-current_song
		var path:="res://assets/music/%d.ogg"%track
		var voice:=songs[current_song]
		# A player can turn back before the first crossfade has finished.
		if not voice.stream or voice.stream.resource_path!=path or not voice.playing:
			_play_track(voice,path,offset)
	if region!=world:
		region=world
		current_bed=1-current_bed
		_play_track(beds[current_bed],"res://assets/sounds/amb%d.ogg"%world)

func suspend(value:bool) -> void:
	suspended=value
	for voice in pool+songs+beds:
		if voice.playing or voice.stream_paused:
			voice.stream_paused=value

func _mix(pair:Array[AudioStreamPlayer],active:int,volume:float,step:float) -> void:
	for i in 2:
		var player:=pair[i]
		var target:=volume if active==i else 0.0
		if not player.stream:continue
		player.volume_linear=move_toward(player.volume_linear,target,step)
		if active!=i and player.volume_linear<0.0005:
			player.stop()
			player.stream=null

func _process(dt:float) -> void:
	if suspended or not settings:return
	duck=move_toward(duck,0.42 if ducked else 1.0,dt*2.4)
	_mix(songs,current_song,settings.music*0.0065*duck,dt*0.87)
	_mix(beds,current_bed,settings.sound*0.0038*duck,dt*0.51)
	for key in cooldown.keys():
		cooldown[key]-=dt
		if cooldown[key]<=0:cooldown.erase(key)
	if not settings.sound:
		for voice in pool:
			if voice.playing:voice.stop()

func effect(name:String,pitch:=1.0,level:=1.0) -> void:
	if suspended or not settings.sound or not sounds.has(name) or cooldown.has(name):
		return
	var voice:=pool[slot]
	slot=(slot+1)%POOL
	voice.stop()
	voice.stream=sounds[name]
	voice.volume_linear=settings.sound*0.0063*level*float(EMPHASIS.get(name,0.84))
	voice.pitch_scale=pitch
	voice.play()
	cooldown[name]=LIMIT.get(name,0.043)

func react(g:Tour,pad:Controls) -> void:
	for e in g.events:
		var kind:String=e[0]
		pad.rumble(kind,settings.rumble)
		if not EVENTS.has(kind):continue
		var distance:=absf(e[1].x-g.hero.pos.x)
		if distance>980:continue
		var pitch:=1.0
		match kind:
			"kindle":pitch=[.78,.93,1.04,1.17,1.23,1.39,1.56,1.75,1.95][e[2]-1]
			"wisp":pitch=[0.78,0.93,1.04,1.17,1.39,1.56,1.75,1.95][mini(7,int(e[2])-1)]
			"coin":pitch+=0.038*(g.coins%6)
			"star":pitch+=0.045*Journal.count(g.stars)
			"roar","guardian":pitch=1.04-0.032*g.world
			"fall","phase","align","seed","hunt","crunch":pitch=0.78
			"spring","bounce":pitch=1.18
			"blow":pitch=1.68
			"foam":pitch=1.55 if e[2] else 1.23
			"chime","carom":pitch=[0.89,1.0,1.12,1.33,1.49][mini(4,maxi(0,g.combo-1))]
		effect(EVENTS[kind],pitch,clampf(1.0-(distance-410)/760,0.18,1))

func silence() -> void:
	for voice in pool+songs+beds:
		voice.stop()
		voice.stream=null
	sounds.clear()

func _exit_tree() -> void:
	silence()

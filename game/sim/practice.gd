class_name Practice
extends RefCounted

## Short input scores, measured in fixed physics ticks. A demonstration
## drives the same Tour as a player. Only the displayed pace changes.
const J:=Drive.JUMP
const F:=Drive.FIRE
const A:=Drive.USE
const D:=Drive.DOWN
const U:=Drive.UP
# Title, instructions, manual page, target events, input durations, directions and masks.
const CARDS:=[
	["Double saut","Maintiens Saut. Relâche au sommet, puis saute encore.",0,["double"],[[20,0,J],[5,0,0],[24,0,J]]],
	["Glissade","Avance vers le gong. Utilise Bas pour passer sous la voûte et le frapper.",1,["slide","switch"],[[10,1,0],[33,1,D]]],
	["Plongeon","Saute au-dessus des piquants. Appuie sur Bas pour les écraser.",1,["dive","poof"],[[24,1,J],[13,1,D]]],
	["Tir oblique","Tiens Haut et tire avec Feu pour atteindre le bloc suspendu.",1,["fire","break"],[[4,0,U],[23,0,F|U]]],
	["Ruée","Avance en sautant. Appuie sur Action en plein vol pour traverser l’anneau.",2,["dash","ring"],[[12,1,J],[22,1,A]]],
	["Super saut","Saute sur place, puis plonge avec Bas. Saute à nouveau juste à l’impact.",2,["impact","vault"],[[13,0,J],[9,0,D],[1,0,0],[30,0,J]]],
	["Saut mural","Pousse vers le mur turquoise pendant le saut. Relâche Saut puis saute contre la paroi.",2,["kick"],[[23,1,J],[3,1,0],[23,1,J]]],
	["Ambre","Garde Feu enfoncé jusqu’à l’éclat, puis relâche pour briser la paroi.",3,["nova","shatter"],[[42,0,F],[31,0,0]]],
	["Orbe","Prends l’orbe avec Action. Avance jusqu’au socle et appuie à nouveau sur Action.",5,["orb","switch"],[[7,0,A],[54,1,0],[9,0,A]]],
	["Roulon","Glisse vers la petite boule violette. Elle doit frapper la cible.",6,["kick","strike"],[[26,1,D],[30,0,0]]],
	["Lob","Charge Feu, puis relâche. Le Roulon passe au-dessus du garde et atteint la cible.",6,["nova","strike"],[[37,0,F],[42,0,0]]],
	["Tambour ailé","Saute sur le tambour bleu. Garde Saut enfoncé pendant le rebond.",6,["chime"],[[55,0,J]]],
	["Pavois","Relâche un tir chargé face au bouclier avant la charge du Pavois.",7,["split"],[[34,0,F],[31,0,0]]],
	["Bulle","Charge Feu. Relâche, puis saute en avançant sur la bulle pour rebondir.",8,["blow","foam"],[[39,0,F],[2,0,0],[44,1,J],[18,1,0]]],
	["Croquepom","Gèle la créature avec Feu. Saute vers elle, puis lâche la direction pour retomber dessus.",9,["carom"],[[3,0,0],[24,0,F],[29,1,F|J],[25,0,J]]],
	["Tatou","Prends le casque. Maintiens Action et Droite pour rouler à travers les deux parois.",10,["bore","bore"],[[4,0,0],[58,1,A]]],
	["Gobe-pont","Fonce avant la morsure. Saute sur la dalle dorée pour étourdir le Gobe-pont.",11,["hunt","chill"],[[23,1,0],[48,1,J]]],
	["Floraison","Charge Feu, puis relâche face au bourgeon mauve pour l’ouvrir.",12,["nova","bloom"],[[42,0,F],[44,0,0]]],
	["Lotus","Tombe dans le lotus. Attends que la flèche vise le haut, puis presse Saut.",12,["catch","sling"],[[43,1,0],[36,0,0],[29,0,J]]],
	["Zéphyr","Avance pour décoller. En vol, presse Action pour passer l’arche en vrille.",13,["takeoff","twirl"],[[93,1,0],[21,1,A]]],
	["Liane","Saute pour attraper la liane. Pendant l’élan vers la droite, saute encore.",14,["grip","sling"],[[8,0,J],[14,0,0],[22,1,J]]],
	["Propulsion","Nage à droite, puis utilise Action pour fendre le courant.",15,["surge"],[[31,1,0],[21,1,A]]],
	["Rails doubles","Avance pour monter sur les rails. Utilise Saut pour changer de voie, puis Bas pour revenir.",15,["switch_line","switch_line"],[[32,1,0],[32,0,J],[9,0,0],[26,0,D]]],
	["Petite planète","Avance sur la planète, laisse-la t’entraîner et presse Saut pour quitter son orbite.",16,["attach","sling"],[[43,1,0],[25,1,J]]]
]
static var all:=(1<<CARDS.size())-1
var lesson:=0
var world:=0
var demo:=true
var attempt:Tour
var ticks:=0
var progress:=0
var hold:=0
var earned:=false
var sample:=Vector2.ZERO
var position:=0
var frame:=0
var pace:=0
var waiting:=false
var passed:=false
var missed:=false
var label:String:
	get:return CARDS[lesson][0]
var hint:String:
	get:return CARDS[lesson][1]
var target:Array:
	get:return CARDS[lesson][3]
var steps:Array:
	get:return CARDS[lesson][4]

static func for_page(n:int)->int:
	for i in CARDS.size():
		if CARDS[i][2]==n:return i
	return 0

static func count(mask:int)->int:
	var total:=0
	for i in CARDS.size():total+=int(bool(mask&(1<<i)))
	return total

func _init(index:int,w:int)->void:
	world=w
	restart(index,true)

func restart(index:int,watch:bool)->void:
	lesson=posmod(index,CARDS.size())
	demo=watch
	frame=0
	position=0
	pace=0
	progress=0
	ticks=0
	hold=0
	earned=false
	passed=false
	missed=false
	waiting=not demo
	sample=Vector2.ZERO
	attempt=Tour.new(grounds(lesson,world))

func score(t:int)->Vector2:
	for span in steps:
		if t<span[0]:return Vector2(span[1],span[2])
		t-=int(span[0])
	return Vector2.ZERO

func highlighted(key:String)->bool:
	if not demo:return false
	if key=="left":return sample.x<0
	if key=="right":return sample.x>0
	return (int(sample.y)&int(Controls.ACTIONS.get(key,0)))!=0

## The parent takes care of restarting or leaving a page. Updating the
## paused run, its replay, or its save point from this method is impossible.
func tick(input:Vector2)->bool:
	if hold:
		hold-=1
		return false
	if missed or passed:return false
	ticks+=1
	if demo:
		pace=1-pace
		if ticks<34 or pace:return false
		sample=score(frame)
	else:
		if waiting and input==Vector2.ZERO and not (frame==0 and lesson in [13,14,15]):
			attempt.hero.count_idle(false)
			return false
		if input!=Vector2.ZERO:waiting=false
		sample=input
	frame+=1
	attempt.step(sample.x,int(sample.y))
	for event in attempt.events:
		if progress<target.size() and event[0]==target[progress]:progress+=1
	if progress==target.size() and not earned and _fulfilled():
		earned=true
		position=frame
	if earned:
		if frame-position>=(34 if lesson in [0,5] else 17) or attempt.state!=Tour.State.PLAY:
			passed=true
			hold=58 if demo else 0
	elif attempt.state!=Tour.State.PLAY or attempt.hero.hits or frame>=(258 if demo else 900):
		missed=true
		hold=67
	return true

func _fulfilled()->bool:
	match lesson:
		11:return attempt.hero.vel.y<= -914
		19:return not attempt.hero.hits and attempt.hero.pos.x>=891.0 and attempt.hero.twirl>0
		21:return attempt.hero.pos.x>337
		_:return true

static func grounds(i:int,w:int)->Dictionary:
	var d:={"id":w*10+i%9,"name":CARDS[i][0],"hint":CARDS[i][1],"par":60,
		"start":{"x":120,"y":500},"goal":{"x":1860,"y":500},
		"surfaces":[{"type":"land","x":-22,"y":500,"w":2180,"h":400}],"items":[],"fields":[],"enemies":[]}
	var floor_tile:Dictionary=d.surfaces[0]
	match i:
		0:
			d.items=[{"type":"coin","x":120,"y":357},{"type":"coin","x":120,"y":289},{"type":"star","x":120,"y":219,"value":0}]
		1:
			d.surfaces.append({"type":"ceiling","x":222,"y":338,"w":187,"h":122})
			d.items=[{"type":"gong","x":307,"y":481,"link":"G"}]
			d.surfaces.append({"type":"gate","x":527,"y":89,"w":51,"h":411,"link":"G"})
		2:
			d.enemies=[{"type":"walk","skin":2,"x":249,"y":500,"travel":1}]
		3:
			d.surfaces.append({"type":"glass","x":295,"y":231,"w":76,"h":79})
		4:
			d.items=[{"type":"ring","x":316,"y":365}]
			d.fields=[{"type":"spark","x":248,"y":244,"w":33,"h":256}]
		5:
			d.items=[{"type":"coin","x":120,"y":346},{"type":"coin","x":120,"y":187},{"type":"star","x":120,"y":142,"value":0}]
		6:
			d.surfaces.append({"type":"wall","x":232,"y":192,"w":76,"h":308})
		7:
			d.surfaces.append({"type":"amber","x":409,"y":266,"w":69,"h":234})
		8:
			d.items=[{"type":"orb","x":120,"y":458,"link":"G"},{"type":"socket","x":435,"y":460,"link":"G"}]
			d.surfaces.append({"type":"gate","x":568,"y":92,"w":59,"h":408,"link":"G"})
		9,10:
			d.enemies=[{"type":"roller","x":231,"y":500,"travel":1},{"type":"guard","x":421,"y":500,"travel":1,"skin":2}]
			d.items=[{"type":"target","x":642 if i==9 else 515,"y":464 if i==9 else 365,"link":"B"}]
			d.surfaces.append({"type":"gate","x":712,"y":40,"w":40,"h":460,"link":"B"})
		11:
			d.enemies=[{"type":"beat","x":120,"y":470,"travel":1,"link":"tambour"}]
			d.surfaces.append({"type":"bridge","x":412,"y":364,"w":158,"h":55,"link":"tambour"})
		12:
			d.enemies=[{"type":"lancer","link":"A","x":433,"y":500,"travel":134}]
			d.surfaces.append({"type":"gate","x":654,"y":62,"w":43,"h":438,"link":"A"})
		13:
			d.items=[{"type":"bubble","x":120,"y":443,"value":812}]
		14:
			d.items=[{"type":"snowdrop","x":137,"y":475,"value":812}]
			d.enemies=[{"type":"chomper","x":321,"y":475,"travel":12,"dy":13,"period":163,"link":"Givre"}]
		15:
			d.items=[{"type":"armadillo","x":120,"y":444,"value":760}]
			for x in [400,594]:d.surfaces.append({"type":"shale","x":x,"y":325,"w":64,"h":175})
		16:
			d.fields=[{"type":"hunt","x":250,"y":50,"w":852,"h":812,"a":450,"phase":42,"speed":291}]
			floor_tile.w=359
			d.surfaces.append({"type":"rusk","x":447,"y":454,"w":239,"h":48,"phase":1})
			d.surfaces.append({"type":"land","x":829,"y":500,"w":1327,"h":400})
		17:
			d.surfaces.append({"type":"sunbud","x":368,"y":398,"w":199,"h":60,"period":126,"phase":1})
		18:
			floor_tile.w=202
			d.fields=[{"type":"lotus","x":227,"y":528,"w":152,"h":152,"travel":20,"a":-44,"period":190,"speed":967}]
			d.surfaces.append({"type":"land","x":712,"y":500,"w":1440,"h":400})
		19:
			floor_tile.w=380
			d.fields=[{"type":"airway","x":312,"y":103,"w":1140,"h":566,"speed":390,"a":397,"b":397},
				{"type":"archway","x":816,"y":187,"w":54,"h":176}]
			d.surfaces.append({"type":"land","x":1430,"y":500,"w":720,"h":400})
		20:
			d.fields=[{"type":"swing","x":84,"y":88,"w":72,"h":335,"travel":42,"period":220}]
		21:
			d.fields=[{"type":"water","x":0,"y":206,"w":1130,"h":377},{"type":"cross","x":196,"y":285,"w":123,"h":227,"force":-349}]
		22:
			d.fields=[{"type":"rail","x":228,"y":302,"h":198,"w":1440,"speed":540}]
		23:
			floor_tile.w=192
			d.fields=[{"type":"planet","x":147,"y":606,"w":220,"h":220,"speed":351}]
			d.surfaces.append({"type":"land","x":790,"y":500,"w":1360,"h":400})
	return d

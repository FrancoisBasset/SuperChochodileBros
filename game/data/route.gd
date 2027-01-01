class_name Route
extends RefCounted

## Campaign data is pure JSON. No script is ever loaded from an edited level.
const SURFACES := ["land","ledge","move","ice","belt","sand","crumble","pulse","spring","stone","ceiling","gate","crate","glass","crust","melt","raft","cloud","bridge","wheel","lift","recoil","cart","wall","amber","cache","slope","prism","floe","basalt","pulley","sunbud","shale","rusk"]
const ITEMS := ["coin","shard","star","secret","life","shield","magnet","haste","checkpoint","key","lever","orb","socket","torch","plate","portal","beacon","sign","flower","heal","warp","switch","rune","gong","ring","mirror","feather","target","wisp","armadillo","bubble","snowdrop"]
const FIELDS := ["spikes","lava","jet","saw","wind","water","vine","mist","gravity","current","laser","storm","geyser","thorn","veil","frost","well","steam","meteor","chain","vent","spark","tide","swing","boulder","lagoon","bubbles","cross","icicle","rail","press","eruption","planet","nebula","lotus","sanctuary","airway","archway","hunt","shortcut"]
const STYLES := ["walk","fly","guard","hop","shoot","dash","orbit","dive","float","bastion","sniper","hound","shield","beat","roller","lancer","chomper"]
const SKIES := ["day","honey","blue","rain","peach","gale","embers","dusk","abyss","ribbons","lilac","mist"]
const CATALOG := "res://levels/atlas.json"

static func load_file(file: String) -> Dictionary:
	if not FileAccess.file_exists(file):
		return {}
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(file)) != OK or not json.data is Dictionary:
		return {}
	return json.data

static func file_name(id: int) -> String:
	return "res://levels/%02d/%02d.json" % [floori(id/10.0)+1, id%10+1]

static func read(id: int) -> Dictionary:
	return load_file(file_name(id))

static func point(obj: Dictionary) -> Vector2:
	return Vector2(obj.x, obj.y)

static func box(obj: Dictionary) -> Rect2:
	return Rect2(obj.x, obj.y, obj.w, obj.h)

static func bullseye(obj:Dictionary,t:int)->Vector2:
	var offset:=Vector2(obj.get("dx",0),obj.get("dy",0))
	return point(obj)+offset*sin(TAU*(t+obj.get("phase",0))/maxf(obj.get("period",180),1))

static func validate(d: Dictionary, campaign := true) -> PackedStringArray:
	var errors := PackedStringArray()
	if not d.has_all(["id","name","hint","start","goal","surfaces","items","fields","enemies","par"]):
		errors.append("Données de niveau incomplètes")
		return errors
	if not _number(d.id) or d.id!=int(d.id) or d.id < 0 or d.id >= 100 or not _number(d.par) or d.par <= 0:
		errors.append("Identifiant ou temps cible invalide")
		return errors
	if not d.name is String or d.name.strip_edges().is_empty() or not d.hint is String:
		errors.append("Nom ou indice invalide")
	var rev:Variant=d.get("rev",1)
	if not _number(rev) or rev<1 or rev!=int(rev):
		errors.append("Révision de niveau invalide")
	for key in ["start","goal","boss"]:
		if key == "boss" and not d.has(key):
			continue
		if not _position(d[key]):
			errors.append("Position invalide pour " + key)
	if not errors.is_empty():
		return errors
	if d.goal.x <= d.start.x or d.goal.x <= 0:
		errors.append("L’arrivée doit se trouver après le départ")
	if campaign and (int(d.id) % 10 == 9) != d.has("boss"):
		errors.append("Gardien attendu uniquement au dixième niveau")
	var end:=0.0
	if not d.get("scenery",[]) is Array:
		errors.append("Liste de paysages invalide")
	else:
		for zone in d.get("scenery",[]):
			if not zone is Dictionary or not _number(zone.get("x")) or not _number(zone.get("w")) or zone.x<end or zone.w<1200 or zone.x+zone.w>d.goal.x:
				errors.append("Distance de paysage invalide ou chevauchement")
				break
			if zone.get("style") not in ["vault","wild"] or zone.get("sky") not in SKIES:
				errors.append("Décor ou ambiance inconnus")
				break
			end=zone.x+zone.w
	var stars := {}
	var star_count:=0
	var orbs:={}
	var sockets:={}
	var dependencies:=[]
	var edges:={}
	var secrets := 0
	var checkpoints := 0
	var rollers:=false
	var targets:=false
	var pulleys:={}
	var room:Dictionary={}
	var flights:=[]
	var hoops:=[]
	var channels := {}
	var gates := []
	for key in ["surfaces","items","fields","enemies"]:
		if not d[key] is Array or d[key].size() > 2000:
			errors.append("Liste invalide pour " + key)
			continue
		for obj in d[key]:
			if not _position(obj) or not obj.get("type") is String:
				errors.append("Objet invalide dans " + key)
				continue
			for prop in ["w","h","dx","dy","period","phase","force","travel","speed","a","b","skin","value","to_x","to_y"]:
				if obj.has(prop) and not _number(obj[prop]):
					errors.append("Valeur invalide pour " + prop)
					return errors
			if obj.get("period", 60) < 1 or obj.get("period",60)!=int(obj.get("period",60)):
				errors.append("Période entière positive attendue")
			if not obj.get("link","") is String or not obj.get("text","") is String or not obj.get("requires","") is String:
				errors.append("Texte invalide")
				return errors
			if key in ["surfaces","fields"] and (obj.get("w",0) <= 0 or obj.get("h",0) <= 0):
				errors.append("Dimensions invalides pour " + obj.type)
				continue
			match key:
				"surfaces":
					if not SURFACES.has(obj.type):
						errors.append("Plateforme inconnue " + obj.type)
					if obj.type=="rusk" and (not (obj.get("phase",0)==0 or obj.get("phase",0)==1) or obj.w<86 or obj.w>287):
						errors.append("Passerelle • largeur 86 à 287 et phase 0 ou 1")
					if obj.type=="shale" and (minf(obj.w,obj.h)<33 or maxf(obj.w,obj.h)>496):
						errors.append("Schiste • dimensions entre 33 et 496")
					if obj.type=="slope" and (absf(obj.get("dy",0))>0.72*obj.w or not obj.get("dy",0)):
						errors.append("Pente manquante ou trop raide")
					if obj.type=="sunbud" and (obj.w<124 or obj.w>291 or not (obj.get("phase",0)==0 or obj.get("phase",0)==1) or obj.get("period",210)<51 or obj.get("period",210)>720):
						errors.append("Fleur de feu • largeur 124 à 291, période 51 à 720, phase 0 ou 1")
					if obj.type=="pulley":
						var line:String=obj.get("link","")
						if line.strip_edges().is_empty() or "+" in line:
							errors.append("Identifiant de poulie absent ou invalide")
						if obj.w<86 or obj.w>349 or obj.get("dy",0)<55 or obj.dy>410 or obj.get("dx",0) or obj.get("speed",135)<61 or obj.get("speed",135)>420:
							errors.append("Poulie hors limites")
						if not pulleys.has(line):pulleys[line]=[]
						pulleys[line].append(obj)
						channels[line]=true
					if obj.type in ["gate","bridge"]:
						gates.append(obj.get("link",""))
				"items":
					if not ITEMS.has(obj.type):
						errors.append("Objet inconnu " + obj.type)
					if obj.type == "star":
						star_count+=1
						if not obj.has("value") or obj.value!=int(obj.value) or int(obj.value) not in [0,1,2]:
							errors.append("Numéro d’étoile attendu entre 0 et 2")
						else:
							stars[int(obj.value)] = true
					if obj.type in ["armadillo","bubble","snowdrop"] and (obj.get("value",480)<120 or obj.get("value",480)>1500):
						errors.append("Transformation • durée entre 120 et 1 500 images")
					if obj.type=="rune" and not obj.has("value"):
						errors.append("Numéro de rune manquant")
					if obj.type in ["orb","key","lever","socket","torch","plate","switch","rune","gong","target"] and obj.get("link","").strip_edges().is_empty():
						errors.append("Circuit manquant pour "+obj.type)
					if obj.type=="wisp" and (obj.get("link","").is_empty() or obj.get("value",0)<1 or obj.value!=int(obj.value)):
						errors.append("Numéro ou circuit manquant pour la luciole")
					if obj.type=="target":targets=true
					if obj.type=="orb":orbs[obj.get("link","")]=true
					if obj.type=="socket":sockets[obj.get("link","")]=true
					if obj.get("requires",""):
						if obj.type in ["secret","life"]:
							dependencies.append(obj.requires)
						elif not obj.type in ["lever","rune","torch","plate","gong","key","switch"]:
							errors.append("Prérequis de circuit non pris en charge pour "+obj.type)
						else:
							dependencies.append(obj.requires)
							edges[obj.get("link","")]=obj.requires
					if obj.type == "secret":
						secrets += 1
					if obj.type == "checkpoint":
						checkpoints += 1
					if obj.type in ["key","lever","socket","torch","plate","switch","rune","gong","target"]:
						channels[obj.get("link","")] = true
					if obj.type in ["portal","warp"] and not obj.has_all(["to_x","to_y"]):
						errors.append("Destination absente")
				"fields":
					if obj.type in ["water","current","lagoon"] and (obj.get("w",0) < 120 or obj.get("h",0)<60):
						errors.append("Bassin trop petit")
					if obj.type=="hunt" and (obj.w<650 or obj.h<360 or obj.get("speed",301)<123 or obj.get("speed",301)>530 or obj.get("phase",53)<26 or obj.get("phase",53)>160 or obj.get("a",obj.h*.5)<46 or obj.get("a",obj.h*.5)>obj.h-15):
						errors.append("Poursuite • tracé, temps de départ ou vitesse hors limites")
					if obj.type=="airway":
						flights.append(obj)
						if obj.w<720 or obj.h<382 or obj.h>735 or obj.get("speed",430)<277 or obj.get("speed",430)>735:
							errors.append("Couloir de vol trop court, trop étroit ou vitesse hors limites")
						for pad in ["a","b"]:
							if obj.get(pad,obj.h*.5)<Zephyr.PAD+Zephyr.SADDLE+7 or obj.get(pad,obj.h*.5)>obj.h-48:
								errors.append("Place les deux quais dans le couloir de vol")
					if obj.type=="archway":
						hoops.append(obj)
						if obj.w<30 or obj.w>118 or obj.h<134 or obj.h>475:
							errors.append("Arche de vol • largeur 30 à 118 et hauteur 134 à 475")
					if obj.type=="shortcut":
						var to:float=obj.get("value",-1)
						if room or obj.get("link","").strip_edges().is_empty() or obj.w<720 or obj.h<600 or obj.get("period",0)<120:
							errors.append("Passage azur • vérifie le circuit, les dimensions et la durée")
						elif not valid_exit(int(d.id),to) or not obj.has_all(["to_x","to_y"]) or not box(obj).has_point(Vector2(obj.to_x,obj.to_y)):
							errors.append("L’arche doit être dans le passage et mener plus loin dans le même monde")
						else:room=obj
					if obj.type=="sanctuary":
						if room or obj.get("link","").strip_edges().is_empty() or "+" in obj.get("link",""):
							errors.append("Un seul sanctuaire avec un identifiant unique est autorisé")
						elif obj.w<423 or obj.h<526 or obj.get("period",540)<120:
							errors.append("Salle trop petite ou durée inférieure à deux secondes")
						else:
							room=obj
							channels[room.link]=true
							if room.get("requires",""):
								for condition in room.requires.split("+"):
									dependencies.append(condition)
									if condition==room.link:errors.append("Le sanctuaire dépend de lui-même")
					if obj.type=="lotus":
						if obj.w!=obj.h or obj.w<112 or obj.w>216 or obj.get("period",216)<64:
							errors.append("Un lotus nécessite un diamètre de 112 à 216 et une période d’au moins 64")
						if obj.get("link",""):channels[obj.link]=true
					if obj.type=="planet" and (obj.w!=obj.h or obj.w<150 or obj.w>476):
						errors.append("Une planète doit être ronde, de diamètre 150 à 476")
					if obj.type=="rail" and (obj.w < 480 or obj.h<132 or obj.h>298):
						errors.append("Rails trop courts ou voies trop proches (480 × 132 à 298)")
					if not FIELDS.has(obj.type):
						errors.append("Zone inconnue " + obj.type)
				"enemies":
					if obj.type=="roller":rollers=true
					if obj.type=="chomper" and (absf(obj.get("dy",19))>112 or obj.get("period",182)<88 or obj.get("travel",80)<0 or obj.get("travel",80)>122):
						errors.append("Croquepom • course de 0 à 122, amplitude ≤ 112, période ≥ 88")
					if obj.type in ["beat","lancer","chomper"] and obj.get("link",""):channels[obj.link]=true
					if obj.type=="lancer" and (obj.get("travel",80)<68 or obj.get("travel",80)>358):
						errors.append("Pavois • charge entre 68 et 358")
					var skin:float=obj.get("skin",0)
					if not STYLES.has(obj.type) or skin<0 or skin>2 or skin!=int(skin):
						errors.append("Ennemi inconnu")
	for line in pulleys:
		var pair:Array=pulleys[line]
		if pair.size()!=2:
			errors.append("Associe deux plateaux à la poulie "+line)
			continue
		var a:Dictionary=pair[0]
		var b:Dictionary=pair[1]
		if a.get("dy",0)!=b.get("dy",0) or a.get("speed",135)!=b.get("speed",135):
			errors.append("Les deux plateaux doivent partager vitesse et course")
		if minf(a.x+a.w,b.x+b.w)>=maxf(a.x,b.x):
			errors.append("Sépare les deux plateaux de la poulie "+line)
	if errors.is_empty():
		for hoop:Dictionary in hoops:
			var lane:Dictionary={}
			for zone:Dictionary in flights:
				if box(zone).encloses(box(hoop).grow_individual(absf(hoop.get("dx",0)),absf(hoop.get("dy",0)),absf(hoop.get("dx",0)),absf(hoop.get("dy",0)))):lane=zone
			if not lane:errors.append("Place l’arche dans un couloir de vol")
		for lane:Dictionary in flights:
			for s:Dictionary in d.surfaces:
				if s.type in ["ceiling","gate","wall","stone","amber","cache","crate","glass","melt","crust","shale"] and box(s).intersects(box(lane).grow_individual(18,9,18,0)):
					errors.append("Libère le passage de Zéphyr")
					break
		_check_room(d,room,errors)
	if targets and not rollers:errors.append("Ajoute un Roulon pour viser la cible")
	for line in gates:
		for link in line.split("+"):
			if link.is_empty() or not channels.has(link):
				errors.append("Circuit incomplet " + link)
	if orbs!=sockets:errors.append("Associe chaque orbe à un socle du même circuit")
	for key in dependencies:
		if not channels.has(key):errors.append("Prérequis de circuit absent "+key)
	var checked:={}
	for origin in edges:
		var chain:={}
		var next:String=origin
		while edges.has(next) and not checked.has(next):
			if chain.has(next):
				errors.append("Boucle de circuits "+next)
				break
			chain[next]=true
			next=edges[next]
		checked.merge(chain)
	if campaign:
		if not stars.has_all([0,1,2]) or stars.size() != 3 or star_count != 3:
			errors.append("Trois étoiles distinctes sont requises")
		if secrets != 1 or checkpoints < 1:
			errors.append("Relique ou point de sauvegarde manquant")
	return errors

static func _position(v: Variant) -> bool:
	return v is Dictionary and _number(v.get("x")) and _number(v.get("y"))

static func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(v) and absf(v) <= 100000.0

static func prizes(d:Dictionary)->int:
	var count:=0
	for s in d.surfaces:
		if s.type=="cache" and s.get("link","") not in ["heart","shield"]:count+=5
	return count

static func valid_exit(id:int,to:Variant)->bool:
	return _number(to) and to==int(to) and to>=id+2 and int(to)/10==id/10

static func summary(d: Dictionary) -> Dictionary:
	var coins:=prizes(d)
	var shards:=0
	for item in d.items:
		if item.type=="coin":coins+=1
		if item.type=="shard":shards+=1
	var summary:={"name":d.name,"par":int(d.par),"hint":d.hint,"length":roundi(d.goal.x),"coins":coins,"shards":shards}
	for spec in d.fields:
		if spec.type=="shortcut":summary.shortcut=int(spec.value)
	return summary

static func _check_room(d:Dictionary,room:Dictionary,errors:PackedStringArray)->void:
	var area:=box(room) if room else Rect2()
	var special:bool=room.get("type","")=="shortcut"
	var enters:=false
	var leaves:=false
	var numbers:={}
	var enemies:=0
	var prize:=false
	for entry in d.items:
		var within:=area.has_point(point(entry))
		if entry.type=="wisp":
			if not within or entry.link!=room.link or numbers.has(int(entry.value)):
				errors.append("Luciole hors du sanctuaire, circuit différent ou numéro en double")
			numbers[int(entry.value)]=true
		if not room:continue
		if entry.type=="checkpoint" and within:errors.append("Place le drapeau hors du sanctuaire")
		if entry.type in ["warp","portal"]:
			var dest:=area.has_point(Vector2(entry.to_x,entry.to_y))
			if special and dest and not within and (entry.type!="warp" or entry.get("link","")!=room.link):
				errors.append("Accède au passage azur par un portail du même circuit")
			enters=enters or (dest and not within)
			leaves=leaves or (within and not dest)
		if entry.type=="secret" and within and entry.get("requires","")==room.link:prize=true
	if not room:return
	if special:
		var pads:={}
		for tile in d.surfaces:
			if tile.get("link","")!=room.link or not area.has_point(point(tile)):continue
			var n:float=tile.get("value",-1)
			if n<1 or n!=int(n) or pads.has(int(n)) or tile.type not in ["ledge","move","crumble","floe","ice","cloud","wheel","belt","pulse","lift","basalt","sand","raft"]:
				errors.append("Balise invalide • vérifie le support et son numéro")
			pads[int(n)]=true
		for i in pads.size():
			if not pads.has(i+1):errors.append("Numérote les balises depuis 1")
		if not (enters and leaves and pads.size()>=2):errors.append("Passage azur incomplet • entrée, retour et deux balises nécessaires")
		if d.has("boss") or numbers:errors.append("Le passage azur ne peut pas contenir un gardien ou des lucioles")
		return
	for actor in d.enemies:
		if actor.get("link","")==room.link and actor.type not in ["beat","roller"]:
			enemies+=1
			if not area.has_point(point(actor)):errors.append("Garde hors du sanctuaire")
	for i in numbers.size():
		if not numbers.has(i+1):
			errors.append("Numérote les lucioles de 1 à %d"%numbers.size())
			break
	if not (enters and leaves and prize):
		errors.append("Sanctuaire incomplet • entrée, sortie ou relique à lier")
	if not (numbers or enemies or room.get("requires","")):
		errors.append("Sanctuaire incomplet • définis un objectif")

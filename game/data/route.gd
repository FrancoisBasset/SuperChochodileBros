class_name Route
extends RefCounted

## Campaign data is pure JSON. No script is ever loaded from an edited level.
const SURFACES := ["land","ledge","move","ice","belt","sand","crumble","pulse","spring","stone","ceiling","gate","crate","glass","crust","melt","raft","cloud","bridge"]
const ITEMS := ["coin","shard","star","secret","life","shield","magnet","haste","checkpoint","key","lever","orb","socket","torch","plate","portal","beacon","sign","flower","heal","warp","switch","rune","gong"]
const FIELDS := ["spikes","lava","jet","saw","wind","water","vine","mist","gravity","current","laser","storm","geyser","thorn","veil","frost","well","steam","meteor"]
const STYLES := ["walk","fly","guard","hop","shoot","dash","orbit","dive","float"]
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

static func validate(d: Dictionary, campaign := true) -> PackedStringArray:
	var errors := PackedStringArray()
	if not d.has_all(["id","name","hint","start","goal","surfaces","items","fields","enemies","par"]):
		errors.append("Données de niveau incomplètes")
		return errors
	if not _number(d.id) or d.id < 0 or d.id >= 100 or not _number(d.par) or d.par <= 0:
		errors.append("Identifiant ou temps cible invalide")
		return errors
	if not d.name is String or d.name.strip_edges().is_empty() or not d.hint is String:
		errors.append("Nom ou indice invalide")
	for key in ["start","goal","boss"]:
		if key == "boss" and not d.has(key):
			continue
		if not _position(d[key]):
			errors.append("Position invalide pour " + key)
	if not errors.is_empty():
		return errors
	if d.goal.x <= d.start.x:
		errors.append("L’arrivée doit se trouver après le départ")
	if campaign and (int(d.id) % 10 == 9) != d.has("boss"):
		errors.append("Gardien attendu uniquement au dixième niveau")
	var stars := {}
	var secrets := 0
	var checkpoints := 0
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
			if obj.get("period", 60) < 1:
				errors.append("Période nulle")
			if not obj.get("link","") is String or not obj.get("text","") is String:
				errors.append("Texte invalide")
			if key in ["surfaces","fields"] and (obj.get("w",0) <= 0 or obj.get("h",0) <= 0):
				errors.append("Dimensions invalides pour " + obj.type)
			match key:
				"surfaces":
					if not SURFACES.has(obj.type):
						errors.append("Plateforme inconnue " + obj.type)
					if obj.type in ["gate","bridge"]:
						gates.append(obj.get("link",""))
				"items":
					if not ITEMS.has(obj.type):
						errors.append("Objet inconnu " + obj.type)
					if obj.type == "star":
						stars[int(obj.get("value",0))] = true
					if obj.type == "secret":
						secrets += 1
					if obj.type == "checkpoint":
						checkpoints += 1
					if obj.type in ["key","lever","socket","torch","plate","switch","rune","gong"]:
						channels[obj.get("link","")] = true
					if obj.type in ["portal","warp"] and not obj.has_all(["to_x","to_y"]):
						errors.append("Destination absente")
				"fields":
					if not FIELDS.has(obj.type):
						errors.append("Zone inconnue " + obj.type)
				"enemies":
					if not STYLES.has(obj.type) or not int(obj.get("skin",0)) in [0,1,2]:
						errors.append("Ennemi inconnu")
	for line in gates:
		for link in line.split("+"):
			if link.is_empty() or not channels.has(link):
				errors.append("Circuit incomplet " + link)
	if campaign:
		if not stars.has_all([0,1,2]) or stars.size() != 3 or d.items.filter(func(i): return i.type == "star").size() != 3:
			errors.append("Trois étoiles distinctes sont requises")
		if secrets != 1 or checkpoints < 1:
			errors.append("Relique ou point de sauvegarde manquant")
	return errors

static func _position(v: Variant) -> bool:
	return v is Dictionary and _number(v.get("x")) and _number(v.get("y"))

static func _number(v: Variant) -> bool:
	return (v is int or v is float) and is_finite(v) and absf(v) <= 100000.0

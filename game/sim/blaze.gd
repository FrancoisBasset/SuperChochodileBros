class_name Blaze
extends RefCounted

## Time trials share the campaign's exact terrain and input sample rate. The
## clock, technique counters and completion rules never depend on the view.
const FILE := "res://levels/brasier.json"
const TECHNIQUES := {
	"chill":["Cloches dorées","Saute sur les passerelles dorées avant que le Gobe-pont ne les dévore. Chaque cloche l’étourdit un instant."],
	"carom":["Fruits givrés","Prends le flocon et maintiens Feu. Rebondis sur chaque Croquepom après l’avoir gelé."],
	"split":["Écus brisés","Garde Feu enfoncé, puis relâche face à un Pavois avant sa charge. Chaque Pavois ne compte qu’une fois."],
	"combo":["Enchaînement","Enchaîne les prouesses à moins de 2,25 s d’intervalle. Touche des ennemis, brise l’ambre ou rebondis sur les murs."],
	"perfect":["Sans dégâts","Termine le parcours sans perdre un seul cœur. Un bouclier te laisse le droit à l’erreur."],
	"vault":["Super saut","Plonge avec Bas en plein vol. Au moment où tu touches le sol, saute pour repartir bien plus haut."],
	"shards":["Fragments","Trouve tous les fragments de cristal du niveau. Cherche aussi en hauteur et dans les passages dérobés."],
	"slide":["Glissade","Appuie sur Bas ou Action en courant pour te glisser au ras du sol."],
	"kick":["Sauts muraux","Accroche un mur strié dans les airs puis appuie sur Saut pour rebondir vers le mur opposé."],
	"secret":["Trésors","Rapporte la relique secrète et les trois étoiles. La brume violette cache souvent un passage."],
	"ring":["Anneaux","Traverse les anneaux en plein vol pour te propulser. Ils rechargent aussi ta ruée."],
	"drum":["Tambours","Fais sonner les tambours ailés en leur sautant sur le dos. Seule la première note de chacun compte."],
	"sling":["Éjections","Élance-toi d’une liane mobile avec Saut. Attends la fin du balancement pour gagner de la vitesse."],
	"coins":["Pièces","Ramasse assez de pièces avant la sortie. Les caches dorées peuvent t’en donner cinq chacune."],
	"foes":["Ennemis","Élimine les gardes du parcours. Un Roulon ou une flamme chargée permet de frapper plusieurs cibles."],
	"dash":["Ruées","En l’air, appuie sur Action, loin des mécanismes. Touche le sol ou un anneau pour recharger ta ruée."],
	"nova":["Feux chargés","Maintiens Feu jusqu’au flash puis relâche pour tirer. Prépare le prochain tir pendant les attaques du gardien."],
	"flip":["Prismes","Fais apparaître des dalles de cristal. Chaque saut inverse la couleur active des prismes proches."],
	"reflect":["Reflets","Fais ricocher tes flammes sur les miroirs. Un même miroir peut renvoyer plusieurs tirs."],
	"amber":["Ambre","Brise une paroi d’ambre avec une ruée en plein vol ou en relâchant un tir chargé."],
	"surge":["Propulsions","Sous l’eau, vise puis appuie sur Action pour traverser le courant à pleine vitesse."],
	"parry":["Parade","Traverse un projectile en ruée ou percute un ennemi sans armure avec ta propulsion sous-marine."],
	"foam":["Rebonds","Avec la couronne de nacre, maintiens Feu puis relâche et saute sur la bulle. Reprends appui avant le prochain rebond."],
	"bore":["Blocs de schiste","Attrape le casque turquoise. Plonge sur le puits, puis maintiens Action pour traverser les parois en roulade."],
	"thread":["Cibles azur","En vol avec Zéphyr, passe au centre des arches sans vrille. La flèche bleue disparaît à chaque réussite."],
	"bloom":["Floraisons","Ouvre les fleurs avec Feu. Les bourgeons mauves demandent un tir chargé. Chaque fleur compte une seule fois."],
	"rail":["Aiguillages","Change de voie sur les rails doubles. Le signal lumineux t’indique quand préparer le prochain saut."]
}
const EVENT := {"drum":"chime","amber":"shatter","rail":"switch_line"}
const REASONS := {"timeout":"Temps écoulé", "hit":"Un cœur perdu", "goal":"Objectif manqué", "fall":"Fin de la course"}
static var rules: Array = JSON.parse_string(FileAccess.get_file_as_string(FILE))

var goal: String
var need: int
var limit: int
var remaining: int
var progress := 0
var credit := 0
var penalty := 0
var failure := ""
var flash := 0
var delta := 0
var cosmic := false
var watched: String

static func valid(rule: Variant) -> bool:
	return rule is Dictionary and rule.get("goal") is String and TECHNIQUES.has(rule.goal) and Journal._integer(rule.get("need"),500) and rule.need>0 and Journal._integer(rule.get("time"),999) and rule.time>0

func _init(id:int) -> void:
	var rule: Dictionary=rules[id]
	goal=rule.goal
	need=4 if goal=="secret" else int(rule.need)
	limit=int(rule.time)*60
	remaining=limit
	cosmic=id>=90
	watched=EVENT.get(goal,goal)

func title() -> String:
	return TECHNIQUES[goal][0]

func hint() -> String:
	if cosmic and goal=="sling":
		return "Atterris sur une petite planète. Appuie sur Saut pour quitter son orbite dans l’axe de tes pieds."
	return TECHNIQUES[goal][1]

func objective() -> String:
	if goal=="perfect":return title()
	if goal=="secret":return "3 étoiles + 1 relique"
	return title()+"   ×%d"%need

func status() -> String:
	if goal=="perfect":return title()
	return "%s   %d/%d"%[title(),mini(progress,need),need]

func done() -> bool:
	return progress>=need and not failure

func tick(game:Tour) -> void:
	flash=maxi(0,flash-1)
	var old:=credit-penalty
	for event in game.events:
		if event[0]=="life":credit+=120
		# A Roulon shares its launch sound with wall kicks and slides.
		if event[0]=="split" and not event[2]:continue
		if watched==event[0] and not (event.size()>3 and event[3] is String and event[3]=="roller"):
			progress+=1
	penalty=game.hero.hits*60
	if credit-penalty!=old:
		flash=48
		delta=(credit-penalty-old)/60
	remaining=maxi(0,limit+credit-penalty-game.time)
	match goal:
		"perfect":
			progress=int(game.hero.hits==0)
			if not progress:failure="hit"
		"secret":progress=Journal.count(game.stars)+int(game.secret)
		"combo":progress=game.peak
		"coins":progress=game.coins
		"shards":progress=game.shards
		"foes":progress=game.defeated
	if not remaining and not failure:failure="timeout"

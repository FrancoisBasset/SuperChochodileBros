class_name Atlas
extends RefCounted

## Everything indexed by world uses zero-based indices. Display numbers start at 1.
const WORLDS := [
	"La prairie ensoleillée", "La jungle luxuriante", "Le désert mystérieux",
	"Les cavernes de cristal", "Le royaume aquatique", "Les montagnes enneigées",
	"Les îles célestes", "La cité mécanique", "Les terres volcaniques",
	"La dimension cosmique"
]
const SHORT := ["Prairie", "Jungle", "Désert", "Cavernes", "Royaume", "Montagnes", "Îles", "Cité", "Volcans", "Cosmos"]
const BOSSES := [
	"Le Seigneur Champignon", "Le Roi des Lianes", "Le Golem des Sables",
	"Le Gardien des Cristaux", "Le Kraken des Profondeurs", "Le Titan de Glace",
	"Le Dragon des Nuages", "Le Colosse mécanique", "Le Gardien du Magma",
	"Le Maître du Chaos"
]
const SEALS := ["Floraison", "Canopée", "Solstice", "Prisme", "Écume", "Givre", "Zéphyr", "Étincelle", "Fournaise", "Infini"]
const SEAL_NAMES := [
	"Sceau de la Floraison", "Sceau de la Canopée", "Sceau du Solstice", "Sceau du Prisme", "Sceau de l’Écume",
	"Sceau du Givre", "Sceau du Zéphyr", "Sceau de l’Étincelle", "Sceau de la Fournaise", "Sceau de l’Infini"
]
const RELICS := [
	"trèfle", "orchidée", "scarabée", "géode", "perle", "flocon", "plume", "rouage", "braise", "comète"
]
const INTRO := [
	"Une pluie d’étoiles a brisé la constellation des Brasiers. Retrouve le premier sceau au cœur de la prairie.",
	"La jungle s’est refermée sur les sentiers. Les lianes te mèneront jusqu’à la cime.",
	"Les dunes cachent des portes de pierre. Suis les lueurs du soleil couchant.",
	"Un écho réveille les prismes. Dans la roche, même les ponts respirent.",
	"Le courant emporte les étoiles sous les vagues. Plonge entre les coraux.",
	"Au-delà du col, le vent a figé les torrents. Garde ton élan sur la glace.",
	"Les îles dérivent au-dessus des nuages. Laisse les bourrasques te porter.",
	"L’horloge de la cité a perdu le rythme. Rends leur étincelle aux machines.",
	"La montagne gronde. Entre deux éruptions, trouve un chemin vers le cratère.",
	"Neuf sceaux brillent à nouveau. Le dernier vacille aux frontières du temps."
]
const FOES := [
	["Pistil", "Bourdoux", "Piquenotte"], ["Tam-tam", "Plumousse", "Roncépine"],
	["Dunard", "Scarabée d’or", "Cactiboule"], ["Géodule", "Luciole de verre", "Druse"],
	["Pinçou", "Raie lune", "Oursin"], ["Yétillon", "Harfang", "Grelot"],
	["Cotonneux", "Ventilou", "Fulgurite"], ["Écrou", "Hélibot", "Mâchoire"],
	["Braisou", "Flambivole", "Basalte"], ["Éclipse", "Nébuleuse", "Antimatière"]
]
# Sunlit cap, turf, underside, highlight rock, deep rock, luminous accent, far mist.
const COLORS := [
	["e2ff72","8bdc43","459342","c08042","713d39","ffdd48","7ad7ec"],
	["ccff5e","41cb73","126552","754437","382c43","ffd249","409b9e"],
	["fff2a1","ffc45e","d87b38","cf6940","833c3b","35ede1","ffc888"],
	["a9fff5","6ec5ec","5852b0","5445a9","2b205a","ff80f9","755aa6"],
	["adfff1","2bddc3","0a8796","397da6","203e76","ffbb79","44cbda"],
	["ffffff","b4eeff","6badee","7d92bb","45457c","87faff","93d6ff"],
	["fffbd4","fbdefd","ac8add","9968c6","50336e","ffec82","dd9def"],
	["ffe991","efa64b","a16539","596678","272743","56ffeb","84a0b1"],
	["ffcd57","f96b35","913649","783957","321b42","ff872b","cc535f"],
	["fff5ff","c998ff","735de2","5043a3","221b58","69fffc","9063e5"]
]
const COSTUMES := [
	{"name":"Chochodile","what":"stars","need":0,"color":"ff593c","item":""},
	{"name":"Éclaireur","what":"stars","need":5,"color":"67df99","item":"scarf"},
	{"name":"Soleil","what":"shards","need":16,"color":"ffc544","item":"visor"},
	{"name":"Corsaire","what":"secrets","need":5,"color":"82b2ff","item":"band"},
	{"name":"Boréal","what":"stars","need":75,"color":"65ecff","item":"hood"},
	{"name":"Lunaire","what":"seals","need":10,"color":"c8acff","item":"orbit"},
	{"name":"Couronné","what":"stars","need":300,"color":"ffce52","item":"crown"}
]
const RIBBONS := [
	{"name":"Sans traînée","what":"shards","need":0,"colors":["ecffff","bdeaff","92caff"]},
	{"name":"Comète","what":"shards","need":8,"colors":["dcffff","30e7ff","0286ff"]},
	{"name":"Sakura","what":"shards","need":38,"colors":["fff2c0","ffb2da","ff4164"]},
	{"name":"Luciole","what":"shards","need":97,"colors":["ffe499","b3ff4f","00d98e"]},
	{"name":"Électrique","what":"shards","need":220,"colors":["fff479","58dcff","9342ff"]},
	{"name":"Aurore","what":"shards","need":455,"colors":["fff7ac","51ffc7","997cff"]},
	{"name":"Arc-en-ciel","what":"shards","need":686,"colors":["ff4034","ffcb32","44ea91","3fcfff","b56bff"]},
	{"name":"Fournaise","what":"trials","need":5,"colors":["fffcba","ff951d","fa1942"]},
	{"name":"Éclipse","what":"trials","need":30,"colors":["fff3a7","ff66e8","7736ff"]},
	{"name":"Supernova","what":"trials","need":100,"colors":["ffffff","ffd44c","ff6433","f73092","a64fde"]}
]
const MEASURES := {"trials":"Brasiers","stars":"étoiles","shards":"fragments","secrets":"reliques","seals":"sceaux"}

static func palette(world: int) -> Array[Color]:
	var colors: Array[Color] = []
	for c in COLORS[world]:
		colors.append(Color(c))
	return colors

static func label(id: int) -> String:
	return "%d-%d" % [1 + floori(id / 10.0), id % 10 + 1]

static func clock(ticks: int, hundredths := false) -> String:
	var minutes := floori(ticks / 3600.0)
	var suffix := ".%02d" % floori(ticks % 60 * 100.0 / 60) if hundredths else ""
	return "%d:%02d" % [minutes, floori(ticks / 60.0) % 60] + suffix

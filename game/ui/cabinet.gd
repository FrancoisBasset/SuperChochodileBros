class_name Cabinet
extends RefCounted

const MANUAL := [
	["Le premier pas","Course et saut",[
		["Se déplacer","Gauche ou Droite","Flèches • Q/D ou A/D • Stick"],
		["Marcher","Petites pressions","Maj + direction • Stick léger"],
		["Sauter","Saut • Maintenir pour monter","Espace • A"],
		["Double saut","Saut en l’air","Relâche puis saute encore"],
		["Grimper ou nager","Haut et Bas","Flèches • Z/S ou W/S • Stick"]
	]],
	["Étincelles","Techniques de combat",[
		["Lancer une flamme","Feu • Haut pour viser en biais","F ou X • X ou RB"],
		["Glisser","Bas ou Action au sol","Bas • S • LB • E ou Y"],
		["Plonger","Bas en l’air","Bas • S • LB"],
		["Rebondir","Atterris sur une créature","Plonge sur les piquants"],
		["Vaincre un gardien","Survis à ses attaques","Vise le sceau doré"]
	]],
	["Élan","Techniques de déplacement",[
		["Ruée","Action en l’air • E ou Y","Une fois avant de retoucher terre"],
		["Anneau bleu","Traverse-le en vol","Rend un saut et une ruée"],
		["Super saut","Plonge puis saute à l’impact","Monte au-dessus des corniches"],
		["Saut mural","Pousse vers la paroi turquoise","Saute pour repartir en face"],
		["Rebond haut","Garde Saut sur une créature","Ton second saut reste disponible"]
	]],
	["Brasier","Maîtrise des flammes",[
		["Feu chargé","Maintiens Feu une demi-seconde","Relâche à l’éclat pour tirer"],
		["Armure dorée","Vise avec une flamme chargée","Ou plonge sur le casque"],
		["Mur d’ambre","Brise-le avec une ruée","Le feu chargé marche aussi"],
		["Parade","File vers un petit projectile","Une ruée le renvoie au boss"],
		["Enchaînement","Combine les gestes sans tarder","Les points se cumulent"]
	]],
	["Traversées","Objets et pièges",[
		["Caisse dorée","Frappe sa base en sautant","Pièces, cœur ou bouclier"],
		["Nacelle","Guette sa montée sur la roue","Saute avant qu’elle redescende"],
		["Chariot","Monte dessus pour le lancer","Il revient après son trajet"],
		["Voile rouge","Reste en ruée pour le traverser","Évite les jets de lave"],
		["Soufflerie","Monte quand la barre est verte","Prépare ton saut sur le côté"]
	]],
	["Exploration","Mécanismes et secrets",[
		["Interagir","Action à proximité","E ou C • Y"],
		["Déposer un orbe","Action près du socle","Traverse en le portant"],
		["Déverrouiller","Active leviers et runes","Allume les vasques avec Feu"],
		["Dalle ou gong","Plonge sur la dalle","Glisse vers le gong"],
		["Passage secret","Cherche la brume brillante","Explore les portails violets"]
	]],
	["Dextérité","Duos et enchaînements",[
		["Pouce sur Feu","Glisse vers Saut ou Action","Le feu continue à charger"],
		["Double saut chargé","Reviens sur Feu puis sur Saut","Lève le pouce pour tirer"],
		["Roulon","Glisse ou file sur lui en ruée","Il roule droit vers la cible"],
		["Lob","Plonge ou utilise Feu chargé","Le Roulon franchit un mur"],
		["Tambour ailé","Prends appui sur son dos","Plonge pour un rebond géant"]
	]],
	["Écus","Les Pavois",[
		["Cri de guerre","La flèche indique la charge","Il ne peut plus changer de sens"],
		["Bouclier bleu","Il repousse glissades et ruées","Un tir chargé brise sa garde"],
		["Contre-attaque","Vise son dos ou attends le freinage","Une flamme suffit alors"],
		["Prendre de la hauteur","Saute sur son casque à plume","Garde Saut pour rebondir"],
		["Clé dorée","Vaincs les Pavois marqués","La porte du passage s’ouvre"]
	]],
	["Bulle","La couronne de nacre",[
		["Viser","Maintiens Feu face au vide","La bulle indique le point de rebond"],
		["Créer une bulle","Relâche Feu puis saute dessus","Un tir bref garde ta flamme"],
		["Rebond géant","Juste avant de toucher la bulle","Appuie sur Bas pour plonger"],
		["Encore plus haut","Au sommet du rebond","Utilise ton double saut"],
		["Recharge","Pose les pieds sur une plateforme","Ta prochaine bulle est prête"]
	]],
	["Givre","Les Croquepoms",[
		["Flocon","Ramasse la couronne de givre","Son socle la régénère"],
		["Geler","Maintiens Feu face à la plante","Les tirs la visent en plein saut"],
		["Ressort","Atterris sur la coque gelée","Maintiens Saut pour monter"],
		["Ricochet","Le rebond fait fondre la coque","Plonge pour bondir plus haut"],
		["Armure","Un ennemi gelé est vulnérable","Percute-le pour le briser"]
	]],
	["Tatou","La carapace du Tatou",[
		["Casque turquoise","Attrape le médaillon","Le pouvoir dure quelques secondes"],
		["Roulade","Maintiens Action au sol","Freine avec la direction opposée"],
		["Plonger","Appuie sur Bas en plein saut","Perce le sol à chevrons turquoise"],
		["Couloirs","Roule ou fonce en ruée","Traverse les parois de schiste"],
		["Besoin de temps ?","Retourne au médaillon","Il revient avant la fin du pouvoir"]
	]],
	["Poursuite","Échapper au Gobe-pont",[
		["Cri de départ","Saute d’une passerelle à l’autre","Le Gobe-pont mange les planches"],
		["Cloche dorée","Atterris sur une dalle dorée","La bête s’arrête un instant"],
		["Longues portées","Donne une impulsion en ruée","Utilise-la après ton double saut"],
		["Morsure","Reprends la main dans les airs","Tu peux encore sauter"],
		["En lieu sûr","Les passerelles reviennent","Retourne chercher les pièces"]
	]],
	["Floraison","Fleurs et poulies",[
		["Bourgeon rouge","Utilise Feu face à la fleur","Saute sur les pétales ouverts"],
		["Bourgeon mauve","Maintiens Feu puis relâche","Le tir chargé double la durée"],
		["Dernières secondes","La fleur tremble et se ferme","Rallume-la avec un tir"],
		["Lotus","Laisse la fleur t’attraper","Saut te lance dans la direction indiquée"],
		["Poulie","Reste sur un plateau ou plonge","L’autre côté monte en même temps"]
	]],
	["Zéphyr","Chevaucher la raie du ciel",[
		["Décoller","Approche du fanal ailé","Zéphyr avance de lui-même"],
		["Prendre de la hauteur","Maintiens Saut ou Haut","Relâche pour descendre"],
		["Accélérer","Droite • Bas pour piquer","Gauche pour revenir en arrière"],
		["Vrille","Action protège un court instant","Attends la recharge pour relancer"],
		["Cible azur","Passe au centre sans vrille","Prolonge ton enchaînement"]
	]],
	["Reflets","Lianes, cristal et glace",[
		["Liane mobile","Saute pour la saisir en vol","Repars au sommet de l’arc"],
		["Lâcher la liane","Bas pour te laisser tomber","Évite de plonger trop tôt"],
		["Prismes","Un saut inverse les couleurs","Regarde la prochaine dalle"],
		["Miroir","Une flamme dévie à angle droit","Vise la vasque par ricochet"],
		["Stalactite","Repère la glace qui tremble","Feu la brise avant la chute"]
	]],
	["Courants","Eau, ciel et machines",[
		["Propulsion","Sous l’eau, vise puis Action","L’anneau indique la recharge"],
		["Plume","Garde Saut en redescendant","Plane jusqu’à l’atterrissage"],
		["Rails doubles","Saut pour changer de voie","Haut et Bas visent une voie"],
		["Presse","Un signal annonce la descente","Patiente entre deux machines"],
		["Garde","Un tir faible peut le faire riposter","Glisse sous son projectile"]
	]],
	["Orbites","Du volcan au cosmos",[
		["Basalte","Saute sur la dalle chaude","Prépare ta sortie en plein vol"],
		["Coulée","Elle monte dès ton passage","Ne reviens pas sur tes pas"],
		["Petite planète","Approche-toi pour la parcourir","Saut te projette vers l’extérieur"],
		["Nébuleuse","Flotte avec Haut, Bas et Saut","Oriente ta ruée en diagonale"],
		["Sceau blindé","Prépare Feu avant l’ouverture","Tire chargé ou renvoie un tir"]
	]],
	["Brasier","Les défis Brasier",[
		["Choisir un défi","Brasier sur la carte des niveaux","Chaque parcours a un objectif"],
		["Une seule chance","Les drapeaux rendent un cœur","Une chute arrête le chrono"],
		["Gagner du temps","Une vie donne deux secondes","Même avec 50 pièces"],
		["Perdre du temps","Un coup coûte une seconde","Sans dégâts interdit les coups"],
		["Records distincts","Une victoire ouvre la suite","La collection reste en aventure"]
	]],
	["Reliques","Les sanctuaires",[
		["Portail violet","Action pour entrer ou sortir","Chaque côté offre une sortie"],
		["Lucioles","Touche-les dans l’ordre","Suis le numéro en turquoise"],
		["Gardes","Bats tous les gardes de la salle","Surveille ceux qui ripostent"],
		["Mécanismes","Relie les orbes et les socles","Suis les numéros sur les runes"],
		["Relique libérée","Récupère-la avant de repartir","La vie dorée est aussi accessible"]
	]],
	["Record","Courir contre son fantôme",[
		["Faire une trace","Termine le niveau sans mourir","Pars du début du niveau"],
		["Rejouer","Ton record apparaît en bleu","Il ne touche aucun objet"],
		["Drapeau","Temps vert si tu es en avance","Orange si tu as du retard"],
		["Après une chute","Le fantôme attend le départ","Les autres records restent"],
		["Réglages","Masque le fantôme ou les écarts","Le chrono continue de tourner"]
	]],
	["Constellation","Progression et sauvegarde",[
		["Drapeau vert","Reviens ici après une chute","Sauvegarde sur l’appareil"],
		["Étoiles et reliques","Termine le niveau pour valider","Rejoue pour compléter"],
		["50 pièces","Une vie supplémentaire","Le compteur repart au départ"],
		["Mode pause","Pause en haut à droite","Échap • P • Start"],
		["Dans les menus","Flèches puis touche Entrée","A pour choisir • B pour revenir"]
	]]
]
const ARTISTS := [
	["Projet","François Basset"],
	["Chochodile","Adaptation de la planche fournie"],
	["Illustrations","Créées pour le jeu avec OpenAI Images"],
	["Musiques","Quinze compositions originales avec Sound"],
	["Typographies","Fredoka et Nunito  •  SIL OFL 1.1"],
	["Moteur natif","Godot 4.7.2  •  Licence MIT"]
]
const SCORE_TITLES := ["Niveaux","Étoiles","Sceaux","Reliques","Fragments","Pièces"]
const SUITS := ["stars","shards","secrets","seals"]

static func settings(c: Interface) -> void:
	if c.paused_from:
		c.draw_rect(c.box,Color("141932b0"))
	else:c.sky()
	c.header("Paramètres")
	var mid:=c.center+Vector2(0,39)
	c.card(mid,Vector2(995,555))
	var prefs:=c.journal.prefs
	for i in 2:
		var y:=mid.y-216+74*i
		var field: String=["music","sound"][i]
		var name: String=["Musique","Effets et ambiance"][i]
		var val:int=prefs[field]
		var pos:=Vector2(mid.x-423,y)
		c.txt(name,pos,25,Ink.MILK,true,0,Ink.DARK,237,1)
		var bar:=Vector2(mid.x+100,y)
		var amt:=val/100.0
		var width:=435
		c.circle_button("less/"+field,bar-Vector2(271,0),25,"minus",Interface.SURF)
		c.circle_button("more/"+field,bar+Vector2(273,0),25,"plus",Interface.SURF)
		var key:="volume_"+field
		c.register(key,Rect2(bar-Vector2(width/2.0,28),Vector2(width,56)),i==0)
		c.pill(bar,Vector2(width,16),Ink.DARK,8)
		if val>0:c.pill(bar+Vector2((amt-1)*width/2.0,0),Vector2(width*amt,15),Interface.TEAL,7)
		var point:=bar+Vector2((amt-0.5)*width,0)
		c.draw_circle(point,19,Ink.HONEY if c.hot(key) else Ink.MILK,true,-1,true)
		c.draw_circle(point,9,Interface.SKY_BLUE,true,-1,true)
		c.txt("%d%%"%val,mid+Vector2(439,y-mid.y),21,Ink.SKY,false)
	c.draw_line(mid+Vector2(-442,-97),mid+Vector2(442,-97),Color("668ab4"),1.8,true)
	var toggles:=[["rumble","Vibrations"],["shake","Secousses"],["power","Économie (30 i/s)"],["hints","Astuces"],["lefty","Mode gaucher"],["touch","Commandes tactiles"],["model","Héros en 3D"],["guide","Point de chute"],["mirror","Fantôme du record"],["splits","Écarts aux drapeaux"]]
	for i in toggles.size():
		var pair:Array=toggles[i]
		var key:String=pair[0]
		var p:=mid+Vector2(-224+448*(i%2),-56+65*(i/2))
		var name:="toggle/"+key
		c.register(name,Rect2(p-Vector2(210,30),Vector2(420,60)))
		c.pill(p,Vector2(418,60),Interface.SURF.lightened(0.13) if c.hot(name) else Interface.SURF,19,Ink.HONEY if c.hot(name) else Ink.NAVY,2)
		c.txt(pair[1],p-Vector2(188,1),22,Ink.MILK,false,0,Ink.DARK,248,1)
		if key=="touch":
			c.txt(["Auto","Oui","Non"][int(prefs.touch)],p+Vector2(138,0),24,Ink.HONEY)
		else:
			var button:=p+Vector2(146,0)
			c.pill(button,Vector2(74,38),Interface.TEAL if prefs[key] else Ink.DARK,19)
			c.draw_circle(button+Vector2(17 if prefs[key] else -17,0),14,Ink.WHITE,true,-1,true)
	c.txt("Modifications enregistrées automatiquement",mid+Vector2(0,248),18,Interface.MUTED,false)

static func guide(c: Interface) -> void:
	if c.paused_from:c.draw_rect(c.box,Color("141932ba"))
	else:c.sky()
	var sheet: Array=MANUAL[c.page]
	c.header(sheet[1],"GUIDE    •    %d / %d"%[c.page+1,MANUAL.size()])
	var p:=c.center
	c.card(p,Vector2(1102,429))
	for i in 5:
		var row:Array=sheet[2][i]
		var row_at:=p+Vector2(0,(i-2)*78)
		if i%2==0:c.pill(row_at,Vector2(1056,69),Interface.SURF,19)
		c.txt(row[0],row_at-Vector2(493,0),24,Ink.HONEY,true,0,Ink.NAVY,260,1)
		c.txt(row[1],row_at-Vector2(43,0),21,Ink.WHITE,false,0,Ink.NAVY,351)
		c.txt(row[2],row_at+Vector2(319,0),21,Interface.ICE,false,0,Ink.NAVY,350)
	c.pager(MANUAL.size(),264)
	c.txt("Clavier et manette  •  Les boutons tactiles peuvent être déplacés en mode gaucher.",c.center+Vector2(0,313),17,Ink.MILK,false,4,Ink.NAVY,980)

static func collection(c: Interface) -> void:
	c.sky()
	c.header("Collection")
	var mid:=c.center
	var j:=c.journal
	for i in 5:
		c.button("page/%d"%i,mid+Vector2((i-2)*216,-208),198,55,["Costumes","Reliques","Sceaux","Bestiaire","Traînées"][i],Interface.GOLD if i==c.page else Interface.SURF,["bag","star","crown","compass","shard"][i],i==c.page and i!=0,22)
	if c.page==0:
		_suits(c)
	elif c.page==3:
		Bestiary.draw(c)
	elif c.page==4:
		_ribbons(c)
	else:
		var seals:=c.page==2
		for i in 10:
			var s:=j.record(i*10+9)
			var count:=0
			for level in 10:
				count+=int(bool(j.record(i*10+level).secret))
			var open: bool=s.time>0 if seals else count>0
			var p:=mid+Vector2((i%5-2)*216,(i/5)*218-42)
			var label:String=Atlas.SEALS[i] if seals else Atlas.RELICS[i].capitalize()
			var unlocked: String="Obtenu" if s.time else "À conquérir"
			c.card(p,Vector2(187,181),Interface.PLATE,24)
			c.sprite("treasures",10+i,p-Vector2(0,29),81,Ink.WHITE if open else Color("556088"))
			if not open:c.icon("lock",p-Vector2(0,29),39)
			if open and seals:c.icon("crown",p+Vector2(33,-58),41)
			c.txt(label,p+Vector2(0,33),24,Ink.MILK,true,0,Ink.NAVY,171)
			c.txt(unlocked if seals else "%d / 10"%count,p+Vector2(0,65),19,Ink.HONEY if open else Interface.MUTED,false)
		var total: int=j.stats.seals if seals else j.stats.secrets
		c.txt("%d sur %d • %s"%( [total,10 if seals else 100,"Vaincs les gardiens pour reformer la constellation." if seals else "Il existe une relique cachée dans chaque niveau."] ),mid+Vector2(0,310),18,Ink.WHITE,false,4)

static func _ribbons(c:Interface)->void:
	for i in Atlas.RIBBONS.size():
		var entry:Dictionary=Atlas.RIBBONS[i]
		var key:="ribbon/%d"%i
		var owned:=c.journal.owns_ribbon(i)
		var selected:=i==c.journal.ribbon
		var p:=c.center+Vector2((i%5-2)*216,(i/5)*218-42)
		c.register(key,Rect2(p-Vector2(102,99),Vector2(204,199)),selected)
		c.card(p,Vector2(196,188),Interface.SURF if c.hot(key) else Interface.PLATE,28)
		if c.hot(key) or selected:
			c.pill(p,Vector2(202,194),Color.TRANSPARENT,30,Ink.WHITE if c.hot(key) else Ink.HONEY,4)
		Ribbon.preview(c,p-Vector2(0,32),i)
		var mark:=p+Vector2(75,-73)
		if not owned:c.icon("lock",mark,32)
		elif selected:
			c.draw_circle(mark,16,Ink.MINT,true,-1,true)
			Glyph.draw(c,"check",mark,18,Ink.NAVY)
		c.txt(entry.name,p+Vector2(0,26),24,Ink.WHITE,true,0,Ink.DARK,181)
		if not owned:
			c.icon("shard" if entry.what=="shards" else "fire",p+Vector2(-46,62),31)
			c.txt("%d / %d"%[c.journal.stats[entry.what],entry.need],p+Vector2(17,61),18,Interface.ICE)
		else:
			c.txt("Équipée" if selected else ("Équiper" if i else "Retirer"),p+Vector2(0,61),20,Ink.HONEY if selected else Ink.MINT,false)
	if c.notice_for<=0:
		c.txt("Gagne des fragments dans l’aventure et des flammes en réussissant les défis Brasier.",c.center+Vector2(0,312),18,Ink.MILK,false,4)

static func _suits(c:Interface)->void:
	var over:=c.fitting_at
	var preview:Dictionary=Atlas.COSTUMES[c.fitting]
	var ready:=c.scene and c.scene.place=="collection" and c.scene.leaf==0
	c.card(over,Vector2(409,422),Color("1a355bee"),36)
	c.glow(over-Vector2(0,39),219,Color(Color(preview.color),.51))
	c.shadow(over+Vector2(0,101),166)
	if ready:
		c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	else:
		c.costume_view.paint(c,over+Vector2(0,84),roundi(c.clock*60),c.fitting,1.0,2.4)
	c.txt(preview.name,over+Vector2(0,151),34,Ink.WHITE,true,4)
	c.txt("Équipé" if c.fitting==c.journal.costume else ("Disponible" if c.journal.owns(c.fitting) else "Aperçu"),over+Vector2(0,184),19,Ink.MINT)
	c.circle_button("pose",over+Vector2(169,171),26,"reload",Interface.SURF)
	for i in Atlas.COSTUMES.size():
		var entry:Dictionary=Atlas.COSTUMES[i]
		var owned:=c.journal.owns(i)
		var selected:=i==c.journal.costume
		var place:=i if i<4 else i-4
		var p:=c.center+Vector2(211+(place-(1.5 if i<4 else 1.0))*173,-54 if i<4 else 169)
		var name:="suit/%d"%i
		c.register(name,Rect2(p-Vector2(83,103),Vector2(166,206)),selected)
		var base:=Interface.SURF if c.hot(name) or i==c.fitting else Interface.PLATE
		c.card(p,Vector2(153,195),base,26)
		if i==c.fitting or c.hot(name):
			c.pill(p,Vector2(155,197),Color.TRANSPARENT,26,Interface.GOLD if not c.hot(name) else Ink.WHITE,4)
		var head:=p-Vector2(0,36)
		var color:=Color(entry.color)
		c.draw_circle(head,51,color.darkened(.47),true,-1,true)
		c.draw_circle(head-Vector2(0,3),49,color,true,-1,true)
		c.draw_arc(head-Vector2(0,3),46,-2.61,-1.47,20,Color("ffffff96"),4,true)
		c.sprite("portraits",i,head,102)
		var a:=p+Vector2(54,-75)
		if selected:
			c.draw_circle(a,18,Interface.TEAL,true,-1,true)
			Glyph.draw(c,"check",a,18)
		elif not owned:c.icon("lock",a,32)
		c.txt(entry.name,p+Vector2(0,35),24,Ink.MILK,true,0,Ink.NAVY,140)
		var label:="Équipé" if selected else ("Équiper" if owned else "%d %s"%[entry.need,Atlas.MEASURES[entry.what]])
		c.txt(label,p+Vector2(0,69),18,Ink.HONEY if selected else (Ink.MINT if owned else Interface.MUTED),false,0,Ink.NAVY,141)
	if c.notice_for<=0:
		c.txt("Fais glisser Chochodile pour le tourner. La flèche ronde change sa pose.",c.center+Vector2(0,312),19,Ink.WHITE,false,5)

static func statistics(c: Interface) -> void:
	c.sky()
	c.header("Carnet de voyage","Statistiques et records")
	var p:=c.center+Vector2(0,25)
	var j:=c.journal
	var lines:=[str(j.levels.size())+" / 100",str(j.stats.stars)+" / 300",str(j.stats.seals)+" / 10",str(j.stats.secrets)+" / 100",str(j.stats.shards),str(j.stats.coins)]
	var symbols:=["compass","star","crown","bag","shard","coin"]
	for i in 6:
		var pos:=p+Vector2((i%3-1)*346,(i/3)*147-159)
		c.card(pos,Vector2(313,122),Interface.PLATE,25)
		c.icon(symbols[i],pos+Vector2(-96,1),71)
		c.txt(SCORE_TITLES[i],pos+Vector2(40,-22),21,Interface.ICE,false)
		c.txt(lines[i],pos+Vector2(40,18),33,Ink.MILK)
	c.card(p+Vector2(0,158),Vector2(1011,161),Interface.PLATE,24)
	var labels:=["Score aventure","Victoires","Vies perdues","Temps de jeu","Brasier","Enchaînement"]
	var numbers:=[str(j.stats.score),str(j.wins),str(j.deaths),Atlas.clock(j.played),str(j.stats.trials)+" / 100","×"+str(j.stats.peak)]
	for i in 6:
		var at:=p+Vector2((i-2.5)*165,133)
		c.txt(numbers[i],at,31,Ink.HONEY,true,0,Ink.NAVY,150)
		c.txt(labels[i],at+Vector2(0,45),20,Ink.WHITE,false)
	c.txt("Les totaux de pièces et de fragments additionnent tes meilleurs résultats par niveau.",p+Vector2(0,282),18,Ink.MILK,false,4)

static func credits(c: Interface) -> void:
	c.sky()
	c.header("Crédits","Super Chochodile Bros   •   "+str(ProjectSettings.get_setting("application/config/version")))
	var p:=c.center
	c.card(p+Vector2(0,14),Vector2(958,442))
	for i in ARTISTS.size():
		var row:Array=ARTISTS[i]
		var y:=p.y-152+65*i
		c.txt(row[0],Vector2(p.x-112,y),23,Ink.HONEY,true,0,Ink.NAVY,316,-1)
		c.txt(row[1],Vector2(p.x-66,y),22,Ink.WHITE,false,0,Ink.NAVY,510,1)
	c.txt("Jeu de fans indépendant • Sans affiliation officielle.",p+Vector2(0,271),20,Ink.MILK,false,5)
	c.txt("Godot Engine © 2014–2026 Godot Engine contributors • godotengine.org/license",p+Vector2(0,307),16,Interface.ICE,false,4)

static func epilogue(c: Interface) -> void:
	c.sky()
	var p:=c.center
	var ready:=c.scene and c.scene.place=="epilogue"
	c.glow(p,568,Color("ffe67861"))
	for i in 10:
		var angle:=i*TAU/10-PI/2+c.clock*0.026
		var a:=p+Vector2(cos(angle)*484,sin(angle)*265)
		var b:=p+Vector2(cos(angle+TAU/10)*484,sin(angle+TAU/10)*265)
		c.draw_line(a,b,Color("ffefb59a"),3.2,true)
	if ready:c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	for i in 10:
		var angle:=i*TAU/10-PI/2+c.clock*0.026
		var a:=p+Vector2(cos(angle)*484,sin(angle)*265)
		if ready:a+=Vector2(0,32)
		c.glow(a,68,Ink.HONEY)
		c.sprite("treasures",10+i,a,50 if ready else 76)
	c.costume_view.state="win"
	if not ready:c.costume_view.paint(c,p-Vector2(0,47),int(c.clock*60),c.journal.costume,1.0,1.6)
	c.txt("La constellation renaît !",p+Vector2(0,9),48,Ink.MILK,true,8)
	c.txt("Dix sceaux brillent dans le ciel. Merci, Chochodile !",p+Vector2(0,71),24,Ink.WHITE,false,5)
	c.button("home",p+Vector2(0,161),312,68,"Menu principal",Interface.GOLD,"home",true,26)

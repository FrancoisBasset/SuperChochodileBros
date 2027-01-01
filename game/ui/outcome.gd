class_name Outcome
extends RefCounted

## No contact is inferred from proximity. A shield or an invulnerability
## frame must never replace the cause of the last heart actually lost.
static func hint(g:Tour)->String:
	var h:=g.hero
	if g.blaze:
		if g.blaze.failure=="goal":return g.blaze.hint()
		if g.blaze.failure=="timeout":return "Chaque vie ramassée te donne 2 s. Évite les coups, chacun te coûte 1 s."
	if g.boss and g.boss.active and not g.boss.dead:
		if g.boss.aligning():return "Atterris sur les neuf plateformes dorées dans l’ordre. Chaque trio te rend un cœur."
		if g.boss.locked():return Ritual.CLUE[g.boss.ward.kind]
		return Guardian.MOTION[g.world]
	if h.hp>0 and (not g.blaze or g.blaze.failure!="hit"):
		for q in g.hunts:
			if q.t and h.pos.x>=q.origin.x and h.pos.x<q.finish:return "Fonce sur les cloches dorées. Elles immobilisent le Gobe-pont quelques instants."
		if h.swimming:return "Vise le bord vers le haut et appuie sur Action pour sortir de l’eau."
		if h.fx.has("space"):return "Oriente ta ruée avec une direction et Action pour rejoindre la prochaine planète."
		if h.dashes:return "Il te restait une ruée. En l’air, appuie sur Action pour gagner de la distance."
		return "Garde ton second saut pour le début de la descente. Enchaîne avec une ruée."
	match h.last_contact:
		"archway":return "Avec Zéphyr, appuie sur Action juste avant l’arche. La vrille protège des pointes."
		"hunt":return "Reste sur les ponts dorés. Une cloche touchée étourdit le Gobe-pont."
		"boulder":return "Lance-toi dès que le rocher tremble. Passe sous les plafonds avec Bas en courant."
		"icicle":return "Surveille les stalactites. Provoque leur chute en avançant, puis fais un pas en arrière."
		"lava","tide","eruption":return "Prends de la hauteur dès que la lave monte. Garde ton double saut pour la dernière marche."
		"press":return "Attends que la presse se relève. Sur les rails, saute pour changer de voie."
		"spikes","thorn":return "Survole les pointes avec Action en l’air. Une ruée se recharge dès que tu te poses."
		"jet","laser","storm","geyser","steam","meteor":return "Le clignotement annonce le danger. Attends que l’attaque se termine avant de passer."
		"chain","saw":return "Observe une rotation complète et pars juste derrière la lame."
		"spark":return "Traverse les étincelles en ruée. Appuie sur Action juste avant le contact en plein vol."
		"lancer":return "Charge Feu jusqu’au flash. Le tir chargé brise le bouclier du Pavois."
		"chomper":return "Prends le flocon et gèle le Croquepom avec Feu avant de lui sauter dessus."
		"shot":return "Face à un petit projectile, saute et appuie sur Action pour le parer."
		"blast":return "Sors de la zone lumineuse avant l’impact. Les grandes attaques traversent la ruée."
		"shield","bastion","guard":return "Brise la garde avec Feu chargé ou plonge avec Bas en plein saut."
		_:return "Touche les ennemis à distance avec Feu. Maintiens puis relâche pour une attaque plus puissante."

static func _stage(c:Interface,won:bool)->void:
	var p:=c.center
	var at:=p+Vector2(-296,-46)
	var shade:=Color("0c1e49b9") if won else Color("100f37bf")
	c.draw_rect(c.box,shade)
	c.draw_texture_rect(c.art.edge,c.box,false,Color("141334e2"))
	if won:
		c.motes()
		var tint:=Color("ffb136") if not c.game.blaze else Color("ff5046")
		c.glow(at,421,Color(tint,.65))
		for i in 13:
			var a:=i*TAU/13+c.clock*.125
			var points:=PackedVector2Array([at,at+Vector2.from_angle(a)*398,at+Vector2.from_angle(a+.26)*390])
			c.draw_polygon(points,PackedColorArray([Color(tint,.38),Color(tint,0),Color(tint,0)]))
	else:c.glow(at,380,Color("51afff73"))
	var ready:=c.scene and c.scene.place==c.screen
	if ready:c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	if not ready or not c.journal.prefs.model:
		if not ready:c.sprite("islands",c.world,at+Vector2(0,182),218)
		c.sprite(c.art.sheet.atlas,c.art.pose("win" if won else "hurt",int(c.screen_time*60)),at,211)
	if won and not c.journal.prefs.power:
		var palette:=[Ink.MINT,Ink.HONEY,Ink.MILK,Ink.RED,Ink.SKY]
		for i in 46:
			var point:=Vector2(fposmod(819*i+37*cos(c.clock*3+i),c.box.size.x),fposmod(133*i+155*c.clock,c.box.size.y))
			var v:=Vector2.from_angle(i*8+c.clock*(2+i%4))*6
			c.draw_line(point-v,point+v,palette[i%5],5,true)
	c.txt(Atlas.label(c.game.id)+"   •   "+c.game.data.name,p+Vector2(0,-267),31,Ink.WHITE,true,7,Ink.DARK,900)

static func _stamp(c:Interface,at:Vector2,text:String,col:Color)->void:
	c.pill(at,Vector2(447,52),Color("14274ef9"),27,col,2)
	c.txt(text,at-Vector2(0,1),22,col,true,0,Ink.DARK,410)

static func victory(c:Interface)->void:
	var age:=c.screen_time-Interface.CELEBRATE
	if age<0:return
	var p:=c.center
	var r:=c.result
	var g:=c.game
	var boss:=g.id%10==9
	var final:=g.id==99
	_stage(c,true)
	var at:=p+Vector2(225,-19+119*pow(maxf(0,1.0-age*5),3))
	var size:=Vector2(616,407)
	c.card(at,size,Color("341c4af4") if g.blaze else Interface.PLATE)
	var title:="Aube retrouvée !" if final else ("Sceau retrouvé !" if boss else "Niveau réussi !")
	if g.blaze:title="Brasier maîtrisé !"
	if g.shortcut>=0:title="Sortie secrète !"
	c.txt(title,at-Vector2(0,155),53,Ink.MILK,true,6,Ink.NAVY,565)
	if g.blaze:
		c.icon("fire",at-Vector2(168,72),91)
		c.txt(g.blaze.status(),at+Vector2(47,-90),31,Ink.MINT,true,0,Ink.DARK,340)
		c.txt(Atlas.clock(g.blaze.remaining,true)+" restantes",at+Vector2(47,-49),22,Ink.MILK,false)
	else:
		for i in 3:
			var t:=clampf((age-.11*i)*5.5,0,1)
			var pos:=at+Vector2(99*(i-1),-70+(0 if i==1 else 14))
			var hot:=bool(r.stars&(1<<i))
			var factor:=1.0+.45*sin(t*PI)
			if hot and t>0:
				c.glow(pos,99*factor,Color("ffc01a6e"))
				c.icon("star",pos,80*factor,Ink.WHITE,(i-1)*.19+(1-t)*.69)
				c.starlet(pos+Vector2.from_angle(c.clock+i*2)*33,8,Ink.MILK,c.clock)
			else:c.icon("star",pos,74,Color("6478ad9e"))
	var totals:Dictionary=Route.summary(g.data) if c.preview_only else c.routes[g.id]
	var done:bool=not g.blaze and r.shards>=totals.shards and r.stars==7 and r.secret
	c.badge(at+Vector2(-167,29),"coin","%d/%d"%[r.coins,totals.coins],163,49,Ink.DARK)
	c.badge(at+Vector2(-5,29),"shard","%d/%d"%[r.shards,totals.shards],124,49,Ink.DARK)
	c.sprite("treasures",10+g.world,at+Vector2(98,29),50,Ink.WHITE if r.secret else Interface.MUTED.darkened(.44))
	c.txt("Relique" if r.secret else "Cachée",at+Vector2(188,28),22,Ink.MINT if r.secret else Interface.MUTED)
	c.draw_line(at+Vector2(-268,76),at+Vector2(268,76),Color("8ce4ff78"),2,true)
	var faster:bool=not c.previous.time or c.previous.time>r.time
	var higher:bool=c.previous.score<r.score
	var data:=[Atlas.clock(r.time,true),"%d pts"%r.score,"×%d"%r.peak]
	var labels:=["Chrono","Score","Enchaînement"]
	var flags:=[faster,higher,int(c.previous.get("peak",0))<r.peak]
	for i in 3:
		var a:=at+Vector2((i-1)*181,114)
		if i:c.draw_line(a+Vector2(-90,-19),a+Vector2(-90,54),Color("8ce4ff49"),2,true)
		c.txt(data[i],a,30,Ink.HONEY if flags[i] else Ink.MILK,true,0,Ink.DARK,175)
		c.txt(labels[i],a+Vector2(0,40),20,Ink.MILK,false)
	var text:="Nouveau record !" if faster or higher else "Record   %d pts"%c.previous.score
	if done:text="Tous les trésors !" if r.coins>=totals.coins else "Étoiles, fragments et relique !"
	if c.field and c.field.race and c.field.race.faster:text="Nouveau fantôme   •   "+data[0]
	if boss:text=Atlas.SEAL_NAMES[g.world]+" obtenu"
	if g.blaze:text=("Record   •   " if faster or higher else "")+"%d / 100 Brasiers"%c.journal.stats.trials
	if c.new_costume>=0:text="Costume débloqué   •   "+Atlas.COSTUMES[c.new_costume].name
	if c.new_ribbon>=0:text="Tenue et traînée débloquées !" if c.new_costume>=0 else "Traînée débloquée   •   "+Atlas.RIBBONS[c.new_ribbon].name
	if g.shortcut>=0:text="Passage azur   •   "+Atlas.label(g.shortcut)+"   •   +3 200 pts"
	if c.preview_only:text="Essai terminé • progression inchangée"
	_stamp(c,p+Vector2(-296,169),text,Ink.MINT)
	var next_label:="Épilogue" if final else ("Monde suivant" if boss else "Suivant")
	if final and g.blaze:next_label="Carte"
	if g.shortcut>=0:next_label="Vers le "+Atlas.label(g.shortcut)
	if c.preview_only:next_label="Retour atelier"
	c.button("map",p+Vector2(-317,263),222,65,"Atelier" if c.preview_only else "Carte",Interface.SKY_BLUE,"compass",false,26)
	c.button("retry",p+Vector2(-49,263),253,65,"Rejouer",Interface.SURF,"reload",false,27)
	c.button("next",p+Vector2(270,263),316,78,next_label,Interface.GOLD,"next",true,31)

static func lost(c:Interface)->void:
	var p:=c.center
	var g:=c.game
	var b:=g.blaze
	_stage(c,false)
	var at:=p+Vector2(225,-19)
	c.card(at,Vector2(616,407),Color("341c4af4") if b else Interface.PLATE)
	var title:String=Blaze.REASONS.get(b.failure,"Fin du défi") if b else "Plus de vies"
	c.txt(title,at-Vector2(0,142),52,Ink.MILK,true,6,Ink.NAVY,558)
	var progress:=clampi(floori(100.0*(g.hero.pos.x-g.stage.start.x)/maxf(1,g.stage.goal.x-g.stage.start.x)),0,99)
	var label:="%s    •    %d %% du parcours"%[Atlas.clock(g.time,true),progress]
	if b:label=b.status()+"    •    "+Atlas.clock(g.time,true)
	elif g.boss and g.boss.active:label=Atlas.BOSSES[g.world]+"   •   %d PV"%g.boss.hp
	c.txt(label,at-Vector2(0,71),27,Ink.HONEY,true,0,Ink.NAVY,533)
	c.pill(at+Vector2(0,65),Vector2(535,187),Color("101c3db2"),26)
	c.txt("Au prochain essai",at+Vector2(0,7),27,Ink.MINT)
	c.para(hint(g),at+Vector2(0,83),452,23,Ink.MILK,1.2)
	_stamp(c,p+Vector2(-296,169),"Une seule vie    •    "+Atlas.clock(b.limit) if b else "Ton carnet reste intact",Ink.SKY)
	c.button("map",p+Vector2(-185,263),234,65,"Atelier" if c.preview_only else "Carte",Interface.SURF,"compass",false,26)
	c.button("retry",p+Vector2(121,263),312,77,"Réessayer",Interface.GOLD,"reload",true,32)

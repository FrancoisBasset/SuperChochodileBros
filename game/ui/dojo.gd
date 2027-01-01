class_name Dojo
extends RefCounted

static func draw(c:Interface)->void:
	var school:=c.practice
	if not school or not c.field or not c.field.visible:
		c.draw_rect(c.box,Ink.DARK)
		c.txt("Préparation du terrain…",c.center,31)
		return
	var x:=c.center.x
	var y:=c.safe.position.y+48
	var foot:=Vector2(x,c.safe.end.y-73)
	var mid:=Vector2(x,y)
	var demo:=school.demo
	var win:=not demo and school.passed
	var total:=Practice.CARDS.size()
	c.circle_button("back",Vector2(c.safe.position.x+54,y),30,"back")
	c.button("try" if demo else "watch",Vector2(c.safe.end.x-170,y),298,66,"À toi de jouer" if demo else "Voir le geste",Interface.GOLD if demo else Interface.SURF,"play" if demo else "reload",not win,27)
	var anchor:=mid-Vector2(71 if demo or win else 55,0)
	var sector:="%02d / %02d    •    "%[school.lesson+1,total]
	if demo:sector+="Démonstration   × 0,5"
	else:sector+="Entraînement"
	c.pill(anchor+Vector2(0,4),Vector2(503,88),Color("0d2349df"),31,Color("e9f4ffc8"),2)
	c.txt(sector,anchor-Vector2(0,16),21,Ink.HONEY,false)
	c.txt(school.label,anchor+Vector2(0,20),37,Ink.WHITE,true,4,Ink.NAVY,457)
	if c.journal.practice&(1<<school.lesson):
		c.draw_circle(anchor+Vector2(211,6),24,Interface.TEAL,true,-1,true)
		Glyph.draw(c,"check",anchor+Vector2(211,6),24)
	if demo or win:
		c.circle_button("lessons",Vector2(c.safe.position.x+139,y),28,"list")
		c.circle_button("lesson_left",anchor-Vector2(293,0),28,"left")
		c.circle_button("lesson_right",anchor+Vector2(293,0),28,"right")
	if win:
		c.draw_texture_rect(c.art.shade,c.box,false,Color("141334b2"))
		c.motes()
		var p:=c.center
		c.card(p,Vector2(673,245),Color("142958f4"))
		c.icon("prize",p-Vector2(0,102),116)
		c.txt("Geste réussi !",p-Vector2(0,22),43,Ink.HONEY)
		c.button("again",p+Vector2(-156,55),215,58,"Refaire",Interface.SURF,"reload",false,23)
		c.button("lesson_next",p+Vector2(116,54),289,66,"Geste suivant" if school.lesson+1<total else "Retour au guide",Interface.GOLD,"next",true,23)
		c.txt("%d / %d gestes réussis"%[Practice.count(c.journal.practice),total],foot,27,Ink.MILK,true,6)
		return
	if demo or c.pad.visible:PadSkin.paint(c)
	var panel:=Vector2(clampf(c.safe.size.x-667,544,750),132)
	c.pill(foot,panel,Color("0c2047e8"),25,Ink.SKY,2)
	c.para(school.hint,foot+Vector2(0,22),panel.x-43,21,Ink.MILK,1.15)
	var state:=foot-Vector2(0,35)
	if demo:
		var names:=PackedStringArray()
		for k in Controls.NAMES:
			if school.highlighted(k):names.append(Controls.NAMES[k])
		var line:=" + ".join(names)
		if not line:line="Relâche" if school.frame else "Observe les boutons"
		if school.passed:line="Geste terminé"
		c.txt(line,state,26,Ink.HONEY)
	else:
		var caption:="À toi !" if school.waiting else "Essai libre"
		if school.missed:caption="Encore un essai…"
		elif school.earned:caption="Bien joué !"
		elif school.progress:caption="Continue !"
		c.txt(caption,state,25,Ink.MINT)
		c.circle_button("again",Vector2(c.safe.position.x+144,y),28,"reload")
		if not c.pad.visible:
			var instructions:="Tab pour revoir le geste   •   Entrée pour recommencer"
			if c.pad.joystick>=0:instructions="Select pour revoir le geste   •   B pour revenir"
			c.txt(instructions,foot-Vector2(0,91),18,Ink.WHITE,false,5)


static func lessons(c:Interface)->void:
	var n:=c.practice.lesson
	c.draw_rect(c.box,Color("111837c7"))
	c.header("Les gestes de Chochodile","Entraînement    •    %d / %d"%[Practice.count(c.journal.practice),Practice.CARDS.size()])
	var pos:=c.center+Vector2(0,19)
	c.card(pos,Vector2(1140,518))
	for i in Practice.CARDS.size():
		var at:=pos+Vector2((i/6-1.5)*277,(i%6-2.5)*81)
		var completed:=bool(c.journal.practice&(1<<i))
		var key:="lesson/%d"%i
		c.register(key,Rect2(at-Vector2(132,37),Vector2(264,74)),n==i)
		var tint:=Color("0f6474") if completed else Interface.SURF
		c.pill(at+Vector2(0,5),Vector2(262,65),Ink.DARK,22)
		c.pill(at,Vector2(262,65),tint.lightened(.13) if c.hot(key) else tint,22,Ink.HONEY if c.hot(key) else (Ink.MINT if completed else Ink.SKY),4 if c.hot(key) else 2)
		var mark:=at-Vector2(99,0)
		c.draw_circle(mark,20,Interface.TEAL if completed else Ink.DARK,true,-1,true)
		if completed:Glyph.draw(c,"check",mark,22)
		else:c.txt("%02d"%(i+1),mark,19,Ink.HONEY)
		c.txt(Practice.CARDS[i][0],at-Vector2(68,1),22,Ink.WHITE,true,0,Ink.DARK,189,1)
	c.txt("Choisis un geste pour le voir au ralenti, puis essaie-le sans perdre de vie.",c.center+Vector2(0,311),21,Ink.MILK,false,4)

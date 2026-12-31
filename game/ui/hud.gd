class_name HUD
extends RefCounted

static func play(c: Interface) -> void:
	var g:=c.game
	var h:=g.hero
	var y:=c.safe.position.y+43
	var x:=c.safe.position.x+22
	var w:=c.safe.size.x
	var j:=c.journal
	var boss:=g.boss!=null and g.boss.active and not g.boss.dead
	var show_controls:=c.pad.visible
	var base:=Color("152849de")
	var mid:=x+111
	c.pill(Vector2(mid,y),Vector2(224,63),base,32,Color("d8ffff92"),2)
	c.draw_circle(Vector2(x+29,y),32,Ink.NAVY,true,-1,true)
	c.draw_circle(Vector2(x+29,y),28,Interface.GOLD,true,-1,true)
	c.sprite(c.art.sheet.atlas,c.art.pose("idle"),Vector2(x+25,y-4),52)
	c.pill(Vector2(x+44,y+19),Vector2(34,27),Ink.NAVY,13)
	c.txt(str(h.lives),Vector2(x+44,y+18),21,Ink.MILK)
	for i in Runner.MAX_HP:
		var tint:=Ink.WHITE if i<h.hp else Color("767187a5")
		c.icon("heart",Vector2(x+83+38*i,y),37,tint)
	c.badge(Vector2(x+286,y),"coin",str(g.coins),103,51,base)
	c.badge(Vector2(x+395,y),"shard",str(g.shards),98,51,base)
	var right := c.safe.end.x-21
	c.circle_button("pause",Vector2(right-27,y),32,"pause",base,true)
	c.pill(Vector2(right-169,y),Vector2(192,56),base,28,Color("d8ffff92"),2)
	c.stars(Vector2(right-190,y),g.stars,39)
	c.sprite("treasures",g.world+10,Vector2(right-103,y),40,Ink.WHITE if g.secret else Color("767d989d"))
	var xcenter:=c.center.x+68
	if not boss:
		var stamp:=Atlas.label(g.id)+"    •    "+Atlas.clock(g.time)
		var prog:=clampf((h.pos.x-g.stage.start.x)/(g.stage.goal.x-g.stage.start.x),0.0,1.0)
		var wide:=minf(284,w-844)
		c.pill(Vector2(xcenter,y),Vector2(wide,52),base,24)
		c.txt(stamp,Vector2(xcenter,y-7),21,Ink.MILK)
		c.pill(Vector2(xcenter,y+12),Vector2(wide-47,6),Color("98a9c49e"),3)
		c.pill(Vector2(xcenter+(prog-1)*(wide-47)*0.5,y+12),Vector2((wide-47)*prog,6),Interface.GOLD,3)
		c.draw_circle(Vector2(xcenter+(prog-0.5)*(wide-47),y+12),6,Ink.WHITE,true,-1,true)
	else:
		_boss(c,xcenter,y)
	var col:=0
	for entry in ["shield","magnet","haste"]:
		var left: int=h.get(entry)
		if left>0:
			c.badge(Vector2(x+46+100*col,y+67),entry,str(ceili(left/60.0))+" s",92,41)
			col+=1
	if g.message_time>0 and (j.prefs.hints or g.message.contains("Relique") or g.message.contains("Sceau")):
		_hint(c,g.message,160 if boss else 125,Ink.WHITE)
	elif g.t<205 and not boss and j.prefs.hints:
		var title: String=c.routes[g.id].name
		if c.preview_only:title=g.data.name
		_hint(c,title,128,Ink.MILK,true)
		if g.id!=0 and not c.preview_only:
			c.txt(g.data.hint,Vector2(c.center.x,c.safe.position.y+175),21,Ink.WHITE,false,5,Ink.NAVY,w-270)
	elif g.boss and g.boss.active and g.boss.age<186 and j.prefs.hints:
		_hint(c,Guardian.MOTION[g.world],156,Ink.MILK)
	if g.prompt:
		var what:=g.prompt.replace("Action • ","")
		var pos:=Vector2(c.center.x,c.safe.end.y-84)
		var use:="Action" if show_controls else ("Y" if c.pad.joystick>=0 else "E")
		var label:=use+"   •   "+what if g.prompt.begins_with("Action") else what
		var amount:=minf(w-698,c.text_width(label,21,false)+64)
		c.pill(pos,Vector2(amount,50),Ink.DARK,23,Ink.HONEY,2)
		c.txt(label,pos,21,Ink.HONEY,false,0,Ink.DARK,amount-24)
	elif g.id==0 and g.hero.pos.x<710 and j.prefs.hints and not show_controls:
		var keyhelp:="Stick gauche   •   A   Saut   •   X   Flamme   •   Y   Action" if c.pad.joystick>=0 else "Flèches    •    Espace   Saut    •    F   Flamme    •    E   Action"
		c.pill(Vector2(c.center.x,c.safe.end.y-40),Vector2(611,49),base,24)
		c.txt(keyhelp,Vector2(c.center.x,c.safe.end.y-40),20,Ink.WHITE,false,0,Ink.DARK,575)
	if c.preview_only:
		c.txt("ESSAI DE L’ÉDITEUR",Vector2(c.center.x,c.safe.end.y-18),17,Ink.HONEY,true,4)
	if show_controls:
		_touch(c)
	if g.state==Tour.State.FALL:
		c.draw_rect(c.box,Color(Ink.DARK,0.93*clampf(1-g.pending/39.0,0,1)))
		var label:="Retour au drapeau" if g.flag>=0 else "Nouvel essai"
		if h.lives>0:
			c.txt(label,c.center,40,Ink.MILK,true,6)

static func _hint(c: Interface,label: String,dy: float,color: Color,title := false) -> void:
	var y:=c.safe.position.y+dy
	var amount:=minf(c.safe.size.x-290,c.text_width(label,27 if title else 21,title)+64)
	c.pill(Vector2(c.center.x,y),Vector2(amount,52),Color("131e3dda"),24)
	c.txt(label,Vector2(c.center.x,y-1),27 if title else 21,color,title,0,Ink.DARK,amount-24)

static func _touch(c: Interface) -> void:
	var actor:=c.game.hero.center()-c.field.camera.offset if c.field else Vector2(-1000,-1000)
	for name in c.pad.coords:
		if name=="use" and not c.pad.accessible:continue
		var p:Vector2=c.pad.coords[name]
		var radius:float=c.pad.zones[name]
		var color: Color = {"jump":Color("21cbb3e6"),"fire":Color("f55534ec"),"use":Color("ffbe33f7")}.get(name,Color("0c204c96"))
		var held:=c.pad.has(name)
		var r := radius*(0.84 if held else 0.94)
		var middle:=p+(Vector2(0,5) if held else Vector2.ZERO)
		# A stroke leaves the centre translucent. The hero remains visible
		# behind the controls when retreating to the edge of a boss arena.
		var opacity:=clampf((middle.distance_to(actor)-r-12)/67.0,0.22,1.0)
		var shade:=color.lightened(0.34) if held else color
		shade.a*=opacity*(0.78 if not held else 0.91)
		c.draw_arc(middle+Vector2(0,5),r-1,0,TAU,55,Color(Ink.DARK,0.44*opacity),7,true)
		c.draw_circle(middle,r,shade,true,-1,true)
		c.draw_arc(middle,r,0,TAU,58,Color(Ink.WHITE,0.90*opacity),3.2,true)
		if name=="fire":
			c.icon("fire",middle,r*1.35,Color(Ink.WHITE,opacity))
		else:
			Glyph.draw(c,name,middle,r*0.94,Color(Ink.NAVY if name=="use" else Ink.WHITE,opacity))
		if name in ["jump","use","fire"] and c.game.t<350 and c.journal.prefs.hints:
			if opacity>0.85:c.txt(Controls.NAMES[name],middle-Vector2(0,r+18),19,Ink.WHITE,true,4)

static func _boss(c: Interface,x: float,y: float) -> void:
	var b:=c.game.boss
	var size:=minf(416,c.safe.size.x-834)
	var bar_width:=size-48
	c.pill(Vector2(x,y+15),Vector2(size,89),Interface.PLATE,28,Color("f5ac60"),2)
	c.txt(Atlas.BOSSES[b.world],Vector2(x,y-5),23,Ink.MILK,true,0,Ink.NAVY,size-31)
	var fill:=float(b.hp)/b.max_hp
	c.pill(Vector2(x,y+24),Vector2(bar_width,15),Ink.DARK,7)
	c.pill(Vector2(x+(fill-1)*bar_width*0.5,y+24),Vector2(bar_width*fill,13),Interface.CORAL if b.open else Color("999cda"),6)
	for i in [1,2]:
		var f: float=x+bar_width*(i/3.0-0.5)
		c.draw_line(Vector2(f,y+16),Vector2(f,y+32),Ink.NAVY,4)
	var state:="Sceau ouvert" if b.open else "Protection"
	if b.tough():state="Feu chargé" if b.open else "Charge Feu"
	if b.transition:state="Transformation"
	c.txt("PHASE %d    •    %s"%[b.phase+1,state],Vector2(x,y+43),15,Ink.HONEY if b.open else Ink.SKY,false)

static func pause(c: Interface) -> void:
	c.draw_rect(c.box,Color("0f183caa"))
	var mid:=c.center
	c.card(mid,Vector2(624,556))
	c.txt("En pause",mid-Vector2(0,207),54,Ink.MILK)
	c.txt(Atlas.label(c.game.id)+"   •   "+c.game.data.name,mid-Vector2(0,150),24,Ink.SKY,false,0,Ink.DARK,553)
	c.button("resume",mid+Vector2(0,-68),398,73,"Reprendre",Interface.GOLD,"play",true,33)
	c.button("retry",mid+Vector2(-129,31),232,61,"Recommencer",Interface.CORAL,"reload",false,22)
	c.button("map",mid+Vector2(129,31),232,61,"Retour atelier" if c.preview_only else "Niveaux",Interface.SKY_BLUE,"compass",false,24)
	c.button("guide",mid+Vector2(-129,119),232,61,"Commandes",Interface.SURF,"help",false,22)
	c.button("settings",mid+Vector2(129,119),232,61,"Réglages",Interface.SURF,"settings",false,22)
	var label:="Essai sans sauvegarde" if c.preview_only else ("Dernier drapeau enregistré" if c.game.flag>=0 else "Aucun drapeau atteint")
	c.txt(label,mid+Vector2(0,214),20,Interface.MUTED,false)

static func victory(c: Interface) -> void:
	# Let the victory animation and the shower of sparks play before the tally.
	var opening:=clampf((c.screen_time-Interface.CELEBRATE)*4.5,0,1)
	if opening<=0:return
	c.draw_rect(c.box,Color("0b1539",opening*0.62))
	c.motes()
	var mid:=c.center+Vector2(0,218*pow(1.0-opening,3))
	var r:=c.result
	var bonus:=c.game.id%10==9
	var final:=c.game.id==99
	c.card(mid+Vector2(0,10),Vector2(790,572))
	c.glow(mid-Vector2(0,160),357,Color("ffb01c34"),0.38)
	var title:="Aube retrouvée !" if final else ("Sceau retrouvé !" if bonus else "Niveau réussi !")
	c.txt(title,mid+Vector2(0,-229),54,Ink.MILK,true,6)
	var mask:=0
	for i in 3:
		if c.screen_time>Interface.CELEBRATE+0.12*(i+1):mask |= r.stars & (1<<i)
	c.stars(mid+Vector2(0,-132),mask,92,true)
	c.txt(c.game.data.name,mid+Vector2(0,-45),29,Ink.WHITE,true,0,Ink.DARK,741)
	c.badge(mid+Vector2(-211,18),"coin",str(int(r.coins)),130,46,Ink.DARK)
	c.badge(mid+Vector2(-65,18),"shard",str(int(r.shards)),130,46,Ink.DARK)
	c.sprite("treasures",10+c.game.world,mid+Vector2(61,18),49,Ink.WHITE if r.secret else Interface.MUTED.darkened(0.61))
	var tally:="Relique retrouvée" if r.secret else "Relique cachée"
	c.txt(tally,mid+Vector2(190,18),20,Ink.MINT if r.secret else Interface.MUTED,false)
	var best: bool=c.previous.time==0 or c.previous.time>r.time or c.previous.score<r.score
	c.txt("%s     •     %d pts"%[Atlas.clock(int(r.time),true),r.score],mid+Vector2(0,74),33,Ink.HONEY)
	var text:="Nouveau record !" if best else "Record   %d pts"%c.previous.score
	if bonus:text="Sceau de "+Atlas.SEALS[c.world]+" obtenu"
	if c.new_costume>=0:text="Costume débloqué   •   "+Atlas.COSTUMES[c.new_costume].name
	if c.preview_only:text="Essai terminé • progression inchangée"
	c.txt(text,mid+Vector2(0,128),23,Ink.MINT,false)
	var next_label:="Épilogue" if final else ("Monde suivant" if bonus else "Suivant")
	if c.preview_only:next_label="Retour atelier"
	c.button("map",mid+Vector2(-260,214),164,63,"Atelier" if c.preview_only else "Carte",Interface.SKY_BLUE,"compass",false,23)
	c.button("retry",mid+Vector2(-58,214),194,63,"Rejouer",Interface.SURF,"reload",false,23)
	c.button("next",mid+Vector2(192,214),257,72,next_label,Interface.GOLD,"next",true,27)

static func lost(c: Interface) -> void:
	c.draw_rect(c.box,Color("121639ba"))
	var mid:=c.center
	c.card(mid,Vector2(702,482))
	c.sprite(c.art.sheet.atlas,c.art.pose("hurt"),mid+Vector2(0,-177),137)
	c.txt("Plus de vies",mid+Vector2(0,-59),55,Ink.MILK)
	c.txt(Atlas.label(c.game.id)+"   •   "+c.game.data.name,mid+Vector2(0,2),26,Interface.ICE,false)
	c.para("Les records et collections des niveaux terminés sont conservés.",mid+Vector2(0,72),529,21,Interface.MUTED)
	c.button("map",mid+Vector2(-157,159),217,67,"Atelier" if c.preview_only else "Carte",Interface.SURF,"compass",false,25)
	c.button("retry",mid+Vector2(123,159),295,74,"Réessayer",Interface.GOLD,"reload",true,31)

class_name HUD
extends RefCounted

static func play(c: Interface) -> void:
	var g:=c.game
	var h:=g.hero
	var y:=c.safe.position.y+39
	var x:=c.safe.position.x+9
	var right:=c.safe.end.x-11
	var boss:=g.boss!=null and g.boss.active and not g.boss.dead
	_vitals(c,Vector2(x,y))
	_collectibles(c,Vector2(right-242,y))
	_stop(c,Vector2(right-32,y))
	var center:=clampf(c.center.x+34,x+531,right-439)
	if g.in_room():_sanctuary(c,Vector2(center,y))
	elif boss:
		_boss(c,center,y)
	elif not g.blaze:
		_progress(c,Vector2(center,y))
	if g.blaze:_trial(c,Vector2(center,y),boss or g.in_room())
	if c.field and c.field.race and c.field.race.split_ticks and c.journal.prefs.splits:
		var race:=c.field.race
		var point:=Vector2(center,y+(122 if boss and g.blaze else (92 if boss else 63)))
		var label:=("%+.2f s"%(race.difference/60.0)).replace(".",",")
		if not race.difference:label="À égalité"
		c.pill(point,Vector2(134,35),Color("111b39ef"),17)
		c.txt(label,point,22,Ink.MINT if race.difference<=0 else Color("ffac73"))
	var col:=0
	for entry in ["shield","magnet","haste","shell","suds","rime"]:
		var left: int=h.get(entry)
		if left>0:
			var at:=Vector2(x+35+91*col,y+63)
			if entry=="rime":
				c.draw_circle(at,20,Regalia.ABYSS,true,-1,true)
				Regalia.flake(c,at,15)
			elif entry=="shell":
				c.draw_circle(at,20,Regalia.COAL,true,-1,true)
				c.draw_arc(at,18,0,TAU,35,Regalia.METAL,3,true)
				c.ellipse(at,13,11,Regalia.TEAL)
				c.ellipse(at+Vector2(0,4),11,7,Regalia.MILK)
				c.pill(at-Vector2(0,2),Vector2(29,6),Regalia.SEA,3)
				c.draw_circle(at-Vector2(0,8),5,Regalia.METAL,true,-1,true)
				c.draw_circle(at-Vector2(0,8),3,Ink.WHITE,true,-1,true)
				for s:int in [-1,1]:c.ellipse(at+Vector2(s*5,4),1.9,3.8,Ink.NAVY)
			elif entry=="suds":
				c.draw_circle(at,20,Regalia.ABYSS,true,-1,true)
				Lustre.bead(c,at,18)
			else:c.icon(entry,at,42)
			c.txt("%d s"%ceili(left/60.0),at+Vector2(25,-3),19,Ink.WHITE,true,4,Ink.NAVY,59,1)
			col+=1
	if g.combo>1 and g.combo_left>0:
		var at:=Vector2(right-128,y+60)
		var pulse:=smoothstep(122,135,g.combo_left)
		c.txt("Enchaînement ×%d"%g.combo,at,roundi(20+3*pulse),Ink.HONEY,true,5,Ink.NAVY,218)
		c.pill(at+Vector2(0,19),Vector2(168,8),Ink.NAVY,4)
		var width:=g.combo_left*164.0/135
		c.pill(at+Vector2((width-164)*0.5,19),Vector2(width,4),Ink.HONEY,2)
	_advice(c,boss)
	if c.preview_only:
		c.txt("ESSAI DE L’ÉDITEUR",Vector2(c.center.x,c.safe.end.y-14),16,Ink.HONEY,true,4)
	if c.pad.visible:PadSkin.paint(c)
	if g.state==Tour.State.FALL:
		c.draw_rect(c.box,Color(Ink.DARK,0.93*clampf(1-g.pending/39.0,0,1)))
		var label:="Retour au drapeau" if g.flag>=0 else "Nouvel essai"
		if h.lives>0:c.txt(label,c.center,40,Ink.MILK,true,6)

static func _vitals(c:Interface,p:Vector2)->void:
	var h:=c.game.hero
	var head:=p+Vector2(35,0)
	c.draw_circle(head+Vector2(0,2),34,Ink.NAVY,true,-1,true)
	c.draw_circle(head,31,Ink.MILK,true,-1,true)
	c.draw_circle(head,28,Color("ffbf30"),true,-1,true)
	if c.art.textures.has("portraits"):
		c.sprite("portraits",c.journal.costume,head,61)
	else:
		c.sprite(c.art.sheet.atlas,c.art.pose("idle"),head,48)
	c.txt("×%d"%h.lives,head+Vector2(16,23),22,Ink.WHITE,true,5,Ink.NAVY,59)
	for i in Runner.MAX_HP:
		var point:=p+Vector2(92+33*i,-3)
		var low:=h.hp==1 and i==0
		c.icon("heart",point+Vector2(0,2),41,Color(Ink.NAVY,0.84))
		c.icon("heart",point,36+4*sin(c.clock*9) if low else 36,Ink.WHITE if i<h.hp else Color("94adcb97"))
	for coin in [true,false]:
		var at:=p+Vector2(241 if coin else 336,-2)
		var icon:="coin" if coin else "shard"
		c.icon(icon,at+Vector2(-1,2),45,Color(Ink.NAVY,0.83))
		c.icon(icon,at,40)
		c.txt(str(c.game.coins if coin else c.game.shards),at+Vector2(23,-1),27,Ink.MILK,true,5,Ink.NAVY,56,1)

static func _stop(c:Interface,p:Vector2)->void:
	var held:=c.register("pause",Rect2(p-Vector2(40,40),Vector2(80,80)),true)
	c.draw_circle(p+Vector2(0,4),32,Ink.NAVY,true,-1,true)
	if held:p.y+=3
	c.draw_circle(p,31,Ink.MILK,true,-1,true)
	c.draw_circle(p,28,Color("ff9634"),true,-1,true)
	c.draw_circle(p-Vector2(0,2),26,Interface.GOLD.lightened(0.18) if c.hot("pause") else Interface.GOLD,true,-1,true)
	c.draw_arc(p,23,3.8,4.76,14,Color("fff097"),3,true)
	Glyph.draw(c,"pause",p-Vector2(0,1),26,Ink.NAVY)

static func _collectibles(c:Interface,p:Vector2)->void:
	for i in 3:
		var point:=p+Vector2(i*43,-2)
		var hot:=bool(c.game.stars & (1<<i))
		if hot:
			c.glow(point,48,Color("ffae1a94"))
			c.icon("star",point+Vector2(0,2),46,Ink.NAVY)
			c.icon("star",point,43)
		else:
			var polygon:=PackedVector2Array()
			for k in 10:
				polygon.append(point+Vector2.from_angle(k*PI/5-PI*0.5)*(19.5 if k%2==0 else 10.8))
			c.draw_colored_polygon(polygon,Color("18284db3"))
			polygon.append(polygon[0])
			c.draw_polyline(polygon,Color("fffbecdd"),2.4,true)
	p+=Vector2(137,-1)
	c.draw_circle(p+Vector2(0,1),22,Color("172548a7"),true,-1,true)
	c.draw_arc(p,21,0,TAU,33,Ink.HONEY if c.game.secret else Ink.MILK,2.4,true)
	c.sprite("treasures",c.game.world+10,p,38,Ink.WHITE if c.game.secret else Color("d3def0b0"))

static func _progress(c:Interface,p:Vector2)->void:
	var g:=c.game
	var length:=maxf(1.0,g.stage.goal.x-g.stage.start.x)
	var fraction:=clampf((g.hero.pos.x-g.stage.start.x)/length,0.0,1.0)
	var w:=clampf(c.safe.size.x-865,176,276)
	var mid:=p+Vector2(0,20)
	var bar:=mid-Vector2(w*0.5,0)
	c.pill(mid,Vector2(w+9,11),Color("142448d9"),6)
	var current:=bar+Vector2(w*fraction,0)
	if fraction>0:c.pill((bar+current)*0.5,Vector2(w*fraction,6),Interface.GOLD,3)
	for x in g.stage.flags:
		var at:=bar+Vector2(w*(x-g.stage.start.x)/length,0)
		var tint:=Ink.MINT if x<=g.start.x else Ink.MILK
		c.draw_circle(at,6,Ink.NAVY,true,-1,true)
		c.draw_circle(at,3.7,tint,true,-1,true)
	c.draw_circle(current,9,Ink.NAVY,true,-1,true)
	c.draw_circle(current,6,Ink.HONEY,true,-1,true)
	c.draw_circle(current-Vector2(1,1.5),3.7,Ink.WHITE,true,-1,true)
	c.txt(Atlas.label(g.id),p+Vector2(-54,-7),26,Ink.HONEY,true,5,Ink.NAVY,80)
	var watch:=p+Vector2(15,-5)
	c.draw_circle(watch,13,Ink.NAVY,true,-1,true)
	c.draw_circle(watch,9,Ink.MILK,true,-1,true)
	c.pill(watch-Vector2(0,13),Vector2(10,6),Ink.NAVY,2)
	c.line_strip([watch+Vector2(0,-6),watch,watch+Vector2(4,2)],Ink.NAVY,2.2)
	c.txt(Atlas.clock(g.time),p+Vector2(36,-7),25,Ink.MILK,true,5,Ink.NAVY,90,1)

static func _trial(c:Interface,p:Vector2,boss:bool)->void:
	var b:=c.game.blaze
	var urgent:=b.remaining<=600
	var color:=Color("ffb297") if urgent else Ink.HONEY
	var amount:=Atlas.clock(b.remaining+59) if not urgent else "%.1f s"%(ceili(b.remaining/6.0)/10.0)
	var w:=clampf(c.safe.size.x-929,269,342)
	var success:=b.done() and b.goal!="perfect"
	var offset:=Vector2(0,82 if boss else 0)
	var watch:=p+offset
	c.pill(watch,Vector2(w,42 if boss else 68),Color("741e3af0") if urgent else Color("271c41e3"),20,Ink.HONEY,2)
	var at:=watch+Vector2(-w*0.5+22,0)
	c.icon("fire",at,42 if boss else 54,Ink.WHITE,0.1*sin(c.clock*3))
	if boss:
		c.txt(amount,at+Vector2(63,-1),24,color,true,0,Ink.NAVY,77)
		c.txt(b.status(),watch+Vector2(57,-1),20,Ink.MINT if success else Ink.MILK,true,0,Ink.NAVY,w-139)
	else:
		c.txt(amount,watch+Vector2(0,-14),30,color)
		c.txt(b.status(),watch+Vector2(4,14),21,Ink.MINT if success else Ink.MILK,true,0,Ink.NAVY,w-72)
		if success:Glyph.draw(c,"check",watch+Vector2(w*0.5-27,0),25,Ink.MINT)
	if b.flash:
		c.txt(("+%d s" if b.delta>0 else "%d s")%b.delta,watch+Vector2(-w*0.26,65-b.flash*0.38),26,Ink.MINT if b.delta>0 else Color("ff8b79"),true,6)

static func _sanctuary(c:Interface,p:Vector2)->void:
	var hall:=c.game.sanctuary
	var max_width:=clampf(c.safe.size.x-865,176,363)
	var heading:=hall.name
	var text:=hall.goal()
	var scale_factor:=1.0+sin(PI*hall.sparked/14.0)*.05
	var color:=Color("391e40ea") if hall.remaining and hall.remaining<144 else Color("161d3ee6")
	c.pill(p,Vector2(max_width+27,67),color,30)
	if hall.cleared:
		c.draw_arc(p+Vector2(max_width*.49,0),17,0,TAU,33,Ink.MINT,3,true)
		Glyph.draw(c,"check",p+Vector2(max_width*.49,0),24,Ink.MINT)
	var tint:=Ink.MINT if hall.solved else Ink.HONEY
	if not hall.solved:text+="   %d/%d"%[hall.done,hall.total]
	if hall.remaining:
		if hall.remaining<144:tint=Color("ff8563")
		text+="    •    %.1f s"%(ceilf(hall.remaining/6.0)/10.0)
	c.txt(heading,p-Vector2(0,14),24,Ink.MILK,true,5,Ink.NAVY,max_width)
	c.txt(text.replace(".",","),p+Vector2(0,15),roundi(23*scale_factor),tint,true,5,Ink.NAVY,max_width-5)
	if hall.remaining:
		var ratio:=float(hall.remaining)/hall.window
		var field:=p+Vector2(0,35)
		c.pill(field,Vector2(max_width+6,10),Ink.DARK,5)
		c.pill(field-Vector2((1-ratio)*max_width*0.5,0),Vector2(max_width*ratio,5),tint,3)
	if not hall.solved and hall.progress<hall.wisps.size() and c.field:
		var target:=Route.point(c.game.data.items[hall.wisps[hall.progress]])-c.field.camera.offset
		var frame:=c.safe.grow_individual(-38,-114,-38,-53)
		if frame.has_point(target):return
		# Keep the compass clear of the thumbs, including on the left-handed layout.
		var at:=target.clamp(frame.position,frame.end)
		if c.pad.visible:at.y=minf(at.y,c.safe.end.y-316)
		var heading_to:=at.direction_to(target)
		c.draw_circle(at,20,Ink.DARK,true,-1,true)
		c.draw_arc(at,18,0,TAU,33,Ink.MINT,3,true)
		var tip:=at+heading_to*(32+sin(c.clock*7)*4)
		var side:=heading_to.orthogonal()*7
		c.draw_colored_polygon(PackedVector2Array([tip+heading_to*8,tip-heading_to*6+side,tip-heading_to*6-side]),Ink.MINT)
		c.txt(str(hall.progress+1),at,22,Ink.MINT)

static func _advice(c:Interface,boss:bool)->void:
	var g:=c.game
	var hints:bool=c.journal.prefs.hints
	var gamepad:=c.pad.joystick>=0
	var touch:=c.pad.visible
	var w:=minf(c.safe.size.x-(677 if touch else 100),814.0)
	var pos:=Vector2(c.center.x,c.safe.end.y-(65 if c.preview_only else 42))
	var title:=""
	var text:=""
	var life:=100
	var call:=g.prompt.begins_with("Action")
	if call and not g.message_time:
		var action:="Action" if touch else ("Y" if gamepad else "E")
		text=action+"   •   "+g.prompt.trim_prefix("Action • ")
	elif g.message_time>0 and (hints or g.message.contains("Relique") or g.message.contains("Sceau") or g.near>=0):
		text=g.message
		life=g.message_time
		call=false
	elif g.prompt:
		text=g.prompt
	elif hints and boss and g.boss.age<224:
		text=Guardian.MOTION[g.world]
		life=224-g.boss.age
	elif hints and g.t<152 and not boss:
		title=g.data.name
		text=g.data.hint
		life=152-g.t
	if g.hero.bud>=0:
		text="Saut • Suis la flèche    /    Bas • Lâche prise"
		if not touch:text=text.replace("Saut","A" if gamepad else "Espace")
		life=100
		title=""
		call=true
	if boss and g.boss.locked():
		call=true
		title=""
		text=Ritual.CLUE[g.boss.ward.kind] if hints else ""
		if not touch:
			text=text.replace("Action","Y" if gamepad else "E").replace("Feu","X" if gamepad else "F")
		life=100
		if g.boss.ward.kind=="fuse" and g.boss.ward.age%243>113:
			text="Le magma monte ! Prends de la hauteur."
			call=false
	if boss and g.boss.aligning():
		call=true
		title=""
		var sky:=g.boss.sky
		if sky.finale:text="Les neuf sceaux sont réunis !"
		elif sky.beat<Constellation.DELAY:text="Constellation   •   "+["La couronne","Les ailes","L’éclipse"][sky.part]
		elif hints:
			text=["Atterris sur la dalle dorée pour rallumer un sceau.","Vise la dalle dorée et évite les pluies d’étoiles.","Ruée en plein vol pour esquiver les météores."][sky.part]
		else:text=""
		life=100
	if hints and g.id==0 and not touch and g.hero.pos.x<730 and not call:
		text="Stick gauche   •   A   Saut   •   X   Flamme   •   Y   Action" if gamepad else "Flèches    •    Espace   Saut    •    F   Flamme    •    E   Action"
		life=100
	if not text and not title:return
	var actor:=g.hero.center()-c.field.camera.offset if c.field else Vector2(-1000,-1000)
	var fade:=smoothstep(0,14,life)
	var width:=minf(w,maxf(c.text_width(text,21,call)+50,c.text_width(title,27)+40))
	var lines:=1 if c.text_width(text,21,call)<width-21 else 2
	var height:=48.0 if lines==1 else 74.0
	if lines>1:pos.y-=11
	pos.y+=19*(1-fade)
	if absf(actor.x-pos.x)<width*0.52 and actor.y>pos.y-height*0.5-92:
		pos.y=c.safe.position.y+(177 if boss else 140)
		title=""
	if title:
		c.txt(title,pos-Vector2(0,height*0.5+23),27,Color(Ink.MILK,fade),true,5,Color(Ink.NAVY,fade),width)
	if not text:return
	var size:=Vector2(width,height)
	c.pill(pos+Vector2(0,3),size,Color(Ink.DARK,0.54*fade),21)
	c.pill(pos,size,Color(Interface.GOLD if call else Ink.MILK,0.93*fade),21,Color(Ink.NAVY,0.77*fade),2)
	if lines==1:c.txt(text,pos-Vector2(0,1),21,Color(Ink.NAVY,fade),call,0,Ink.DARK,width-26)
	else:
		var cut:=text.find(" ",text.length()/2)
		var prev:=text.rfind(" ",text.length()/2)
		if prev>=0 and (cut<0 or text.length()-prev<cut):cut=prev
		if cut<0:cut=text.length()/2
		c.txt(text.left(cut),pos-Vector2(0,14),20,Color(Ink.NAVY,fade),false,0,Ink.DARK,width-26)
		c.txt(text.substr(cut).strip_edges(),pos+Vector2(0,11),20,Color(Ink.NAVY,fade),false,0,Ink.DARK,width-26)

static func _boss(c:Interface,x:float,y:float)->void:
	var b:=c.game.boss
	var size:=clampf(c.safe.size.x-884,269,382)
	var bar_width:=size-34
	var mid:=Vector2(x,y+15)
	c.pill(mid,Vector2(size,92),Color("151e40ea"),21,Color("ffd885"),2)
	c.txt(Atlas.BOSSES[b.world],Vector2(x,y-10),23,Ink.MILK,true,0,Ink.NAVY,size-31)
	var fill:=float(b.hp)/b.max_hp
	if b.aligning():fill=b.sky.count/9.
	var center:=Vector2(x,y+18)
	var color:=Color("ff6439") if b.open else Color("8c93f0")
	if b.aligning():color=Arena.tint(b)
	c.pill(center,Vector2(bar_width+4,18),Ink.DARK,9)
	if fill>0.0:
		var at:=center+Vector2((fill-1)*bar_width*0.5,0)
		c.pill(at,Vector2(bar_width*fill,14),color,7)
		c.pill(at-Vector2(0,3),Vector2(bar_width*fill-4,5),color.lightened(0.39),3)
	for i in [1,2]:
		var f:float=x+bar_width*(i/3.0-0.5)
		c.draw_line(Vector2(f,y+10),Vector2(f,y+26),Ink.DARK,3)
	var state:="Sceau ouvert" if b.open else "Protection"
	if b.tough():state="Feu chargé" if b.open else "Charge Feu"
	if b.transition:state="Transformation"
	if b.locked():state="%s   %d/%d"%[Ritual.LABEL[b.ward.kind],b.ward.index+1,b.ward.route.size()]
	var info:="PHASE %d    •    %s"%[b.phase+1,state]
	if b.aligning():info="CONSTELLATION    •    %d/9"%b.sky.count
	c.txt(info,Vector2(x,y+40),17,Ink.HONEY if b.open or b.aligning() else Ink.SKY,false,0,Ink.DARK,size-15)

static func pause(c:Interface)->void:
	c.draw_rect(c.box,Color("101b40b2"))
	var mid:=c.center
	var g:=c.game
	var left:=mid-Vector2(216,0)
	var right:=mid+Vector2(366,0)
	c.card(left,Vector2(718,560))
	c.card(right,Vector2(413,560),Color("2e1f4bf4") if g.blaze else Interface.PLATE)
	c.txt(Atlas.label(g.id)+"   •   "+g.data.name,left-Vector2(0,231),36,Ink.MILK,true,4,Ink.NAVY,644)
	c.survey.paint(c,left)
	c.txt("Brasier" if g.blaze else "En pause",right-Vector2(0,226),47,Ink.MILK)
	var label:="Essai sans sauvegarde" if c.preview_only else ("Drapeau enregistré" if g.flag>=0 else "Aucun drapeau atteint")
	if g.blaze:label=g.blaze.status()+"    •    "+Atlas.clock(g.blaze.remaining,true)
	c.txt(label,right-Vector2(0,170),22,Ink.MINT,false,0,Ink.DARK,378)
	c.button("resume",right+Vector2(0,-95),336,73,"Reprendre",Interface.GOLD,"play",true,33)
	c.button("guide",right+Vector2(0,-1),315,61,"Commandes",Interface.SURF,"help",false,26)
	c.button("settings",right+Vector2(0,84),315,61,"Réglages",Interface.SURF,"settings",false,26)
	c.button("retry",right+Vector2(0,169),315,61,"Recommencer",Interface.CORAL,"reload",false,25)
	c.button("map",right+Vector2(0,240),303,48,"Retour atelier" if c.preview_only else "Choix du niveau",Interface.SKY_BLUE,"compass",false,21)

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
	if c.game.blaze:title="Brasier maîtrisé !"
	c.txt(title,mid+Vector2(0,-229),54,Ink.MILK,true,6)
	var mask:=0
	for i in 3:
		if c.screen_time>Interface.CELEBRATE+0.12*(i+1):mask |= r.stars & (1<<i)
	if c.game.blaze:
		c.icon("fire",mid+Vector2(0,-143),108)
		c.txt(c.game.blaze.status(),mid+Vector2(0,-72),28,Ink.MINT)
	else:c.stars(mid+Vector2(0,-132),mask,92,true)
	c.txt(c.game.data.name,mid+Vector2(0,-33 if c.game.blaze else -45),29,Ink.WHITE,true,0,Ink.DARK,741)
	c.badge(mid+Vector2(-211,18),"coin",str(int(r.coins)),130,46,Ink.DARK)
	c.badge(mid+Vector2(-65,18),"shard",str(int(r.shards)),130,46,Ink.DARK)
	c.sprite("treasures",10+c.game.world,mid+Vector2(61,18),49,Ink.WHITE if r.secret else Interface.MUTED.darkened(0.61))
	var tally:="Relique retrouvée" if r.secret else "Relique cachée"
	c.txt(tally,mid+Vector2(190,18),20,Ink.MINT if r.secret else Interface.MUTED,false)
	var best: bool=c.previous.time==0 or c.previous.time>r.time or c.previous.score<r.score
	c.txt("%s     •     %d pts"%[Atlas.clock(int(r.time),true),r.score],mid+Vector2(0,74),33,Ink.HONEY)
	var text:="Nouveau record !" if best else "Record   %d pts"%c.previous.score
	if bonus:text=Atlas.SEAL_NAMES[c.world]+" obtenu"
	if c.game.blaze:
		text=("Nouveau record !" if best else "Défi accompli")+"    •    %d / 100 Brasiers"%c.journal.stats.trials
	if c.field and c.field.race and c.field.race.faster and not bonus:
		text="Nouveau fantôme   •   "+Atlas.clock(r.time,true)
		if c.game.blaze:text+="    •    %d / 100 Brasiers"%c.journal.stats.trials
	if c.new_costume>=0:text="Costume débloqué   •   "+Atlas.COSTUMES[c.new_costume].name
	if c.new_ribbon>=0:
		text=("Tenue et traînée débloquées !" if c.new_costume>=0 else "Traînée débloquée   •   "+Atlas.RIBBONS[c.new_ribbon].name)
	if c.preview_only:text="Essai terminé • progression inchangée"
	c.txt(text,mid+Vector2(0,128),23,Ink.MINT,false)
	var next_label:="Épilogue" if final else ("Monde suivant" if bonus else "Suivant")
	if final and c.game.blaze:next_label="Carte"
	if c.preview_only:next_label="Retour atelier"
	c.button("map",mid+Vector2(-260,214),164,63,"Atelier" if c.preview_only else "Carte",Interface.SKY_BLUE,"compass",false,23)
	c.button("retry",mid+Vector2(-58,214),194,63,"Rejouer",Interface.SURF,"reload",false,23)
	c.button("next",mid+Vector2(192,214),257,72,next_label,Interface.GOLD,"next",true,27)

static func lost(c: Interface) -> void:
	c.draw_rect(c.box,Color("121639ba"))
	var mid:=c.center
	c.card(mid,Vector2(702,482))
	c.sprite(c.art.sheet.atlas,c.art.pose("hurt"),mid+Vector2(0,-177),137)
	var b:=c.game.blaze
	var title:String=Blaze.REASONS.get(b.failure,"Fin du défi") if b else "Plus de vies"
	c.txt(title,mid+Vector2(0,-59),55,Ink.MILK,true,0,Ink.NAVY,640)
	c.txt(Atlas.label(c.game.id)+"   •   "+c.game.data.name,mid+Vector2(0,2),26,Interface.ICE,false)
	if b:
		c.txt(b.status()+"    •    "+Atlas.clock(c.game.time,true),mid+Vector2(0,54),24,Ink.HONEY)
		c.txt("Une seule vie    •    Objectif en "+Atlas.clock(b.limit),mid+Vector2(0,89),20,Ink.MILK,false)
	else:c.para("Les records et collections des niveaux terminés sont conservés.",mid+Vector2(0,72),529,21,Interface.MUTED)
	c.button("map",mid+Vector2(-157,159),217,67,"Atelier" if c.preview_only else "Carte",Interface.SURF,"compass",false,25)
	c.button("retry",mid+Vector2(123,159),295,74,"Réessayer",Interface.GOLD,"reload",true,31)

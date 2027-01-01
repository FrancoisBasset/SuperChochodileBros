class_name Bestiary
extends RefCounted

## Each world reveals its three species when first entered. The guardian has
## a separate discovery condition so the last arena can still be a surprise.
const NOTES := [
	["Surprends-le en glissant ou saute sur sa tête.","Attends qu’il descende pour rebondir plus haut.","Ses piquants arrêtent le saut. Plonge ou charge Feu."],
	["Il bondit entre les racines. Glisse quand il se pose.","Un signal annonce son piqué. Change de direction.","Écarte-toi dès qu’il prépare ses graines."],
	["Il traverse les dunes. Surveille son élan avant de sauter.","Suis sa courbe pour rebondir en plein vol.","Depuis une autre dalle, vise avec une flamme chargée."],
	["Il patrouille près des prismes. Une glissade suffit.","Son éclat révèle sa trajectoire autour des cristaux.","Plonge pour briser sa carapace en un seul coup."],
	["Attends de retrouver le rivage pour glisser vers lui.","Elle ajuste ses tirs à ta position. Change de profondeur.","Garde tes distances et charge Feu contre ses pointes."],
	["Sur la glace, freine avant de rebondir sur sa tête.","Laisse-le finir son piqué, puis profite de son retour.","Une flamme chargée perce son armure de givre."],
	["Utilise son rebond pour garder ton second saut.","Dès le signal, laisse le vent te porter hors de sa ligne de tir.","Vise sa base depuis un nuage ou plonge entre ses épines."],
	["Sa patrouille longe les convoyeurs. Glisse sur le tapis.","Sa trajectoire ondule. Attends-le en haut de ton saut.","Son blindage résiste au premier tir. Maintiens Feu."],
	["Il fonce dès le signal. Saute avant sa charge.","Évite son piqué en passant sous ses ailes.","Reste en mouvement entre deux flammes."],
	["Les puits de gravité facilitent les rebonds sur sa tête.","Surveille les sphères qu’elle lance dans ta direction.","Une attaque plongeante traverse sa double protection."]
]

static func draw(c:Interface) -> void:
	var w:=c.world
	var open:=c.journal.open(w*10)
	var boss_open:=c.journal.open(w*10+9)
	var mid:=c.center
	var bar:=mid-Vector2(0,115)
	c.pill(bar,Vector2(598,53),Interface.PLATE,26)
	c.txt("%02d    •    %s"%[w+1,Atlas.WORLDS[w]],bar,26,Ink.MILK,true,0,Ink.NAVY,510)
	c.circle_button("prev_fauna",bar-Vector2(331,0),27,"left")
	c.circle_button("next_fauna",bar+Vector2(331,0),27,"right")
	var family:="fauna_"+ArtBank.family(w)
	var ready:=c.scene and c.scene.place=="collection" and c.scene.leaf==3 and c.scene.world==w
	for i in 4:
		var boss:=i==3
		var revealed:=boss_open if boss else open
		var p:=mid+Vector2((i-1.5)*277,102)
		c.card(p,Vector2(253,316),Color("363466f2") if boss else Interface.PLATE,26)
		var center:=p-Vector2(0,72)
		var key:=ArtBank.boss_family(w) if boss else family
		var frame:=w%6 if boss else w%5*3+i
		var wave:=sin(c.clock*2.7+i)
		var size:=144 if boss else 122
		if c.art.textures.has(key):
			c.glow(center,103,Color("ffd67674") if boss else Color("49c1ff64"))
			c.shadow(center+Vector2(0,56),78 if boss else 60)
			if not (ready and revealed and (not boss or c.art.textures.has("lord%d"%w))):c.sprite(key,frame,center+Vector2(0,wave*4),size,Ink.WHITE if revealed else Color("0d193c"),false,wave*0.042)
		else:
			c.starlet(center,25,Interface.MUTED,c.clock)
		if not revealed:c.icon("lock",center,43)
		var who:String=Atlas.BOSSES[w] if boss else Atlas.FOES[w][i]
		c.txt(who if revealed else ("Gardien" if boss else "Inconnu"),p+Vector2(0,17),26,Ink.HONEY if boss else Ink.MILK,true,0,Ink.NAVY,224)
		var hint:String=Guardian.MOTION[w] if boss else NOTES[w][i]
		if not revealed:hint="Atteins le niveau %s."%Atlas.label(w*10+(9 if boss else 0))
		c.para(hint,p+Vector2(0,90),219,18,Interface.ICE)
	if ready:c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	var seals:=int(c.journal.stats.seals)
	var known:=0
	for region in 10:known+=int(c.journal.open(region*10))*3
	c.txt("%d créatures découvertes     •     %d gardien%s vaincu%s"%[known,seals,"s" if seals>1 else "","s" if seals>1 else ""],mid+Vector2(0,305),19,Ink.MILK,false,4)

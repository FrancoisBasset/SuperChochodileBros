extends "res://scripts/models/views/studio.gd"

## Rounded fruit trees with a split trunk, folded leaves and an occasional
## bird house tucked into a fork. Both silhouettes are visible from the path.
const SPRING:=[Color("101f47"),Color("14694c"),Color("48922a"),Color("86cc24"),Color("c5ee23")]
const BLOSSOM:=[Color("303255"),Color("763c73"),Color("ce3d6c"),Color("ff809e"),Color("ffddc6")]

func sculpt()->void:
	for id in 2:
		tree(id)
		shrub(id)
	fringe()

func leaf(p:Vector3,to:Vector3,r:float,hue:Color)->void:
	var direction:=p.direction_to(to)
	var perp:=direction.cross(Vector3.BACK).normalized()
	var tip:=p.lerp(to,0.65)+Vector3.BACK*r*0.68
	c.stroke([p,p.lerp(tip,.53),tip,to],[Vector2.ZERO,Vector2(r,r*.25),Vector2(.94*r,.31*r),Vector2.ZERO],hue,perp,6,[0.58,0.18,.0,.0])

func apple(p:Vector3,k:float,a:float)->void:
	c.gloss=.25
	c.shade=0.0
	for i:int in [-1,1]:
		oval(p+Vector3(3.21*i,.7,0)*k,Vector3(8.7,11,10)*k,Color("ff3321").lerp(Color("ff8140"),float(1-i)*.29),Vector3(-.25,0,-.32*i),10)
	var top:=p+Vector3(4*sin(a),15,3)*k
	sleeve(p,top,1.8*k,1.32*k,ROOT,0,6)
	leaf(top,top+Vector3((-17.0 if cos(a)<0 else 17.0),5,0)*k,6.4*k,Color("248a22"))
	c.emit=.45
	oval(p+Vector3(-5,5,8)*k,Vector3(2.4,3.8,1.1)*k,Color("fff1c2"),Vector3(0,0,-.45),7)
	c.emit=0.0
	c.gloss=.044

func bough(p:Vector3,r:float,palette:Array,n:int,nested:=false)->void:
	var size:=Vector3(1,.79,.92)*r
	c.contacts=[Vector4(p.x,p.y-r,p.z+r*.49,r*1.14)]
	oval(p,size,palette[2],Vector3(-.21,0,.2*sin(n)),15)
	c.contacts=[]
	for i in 12:
		var y:=sin(i*2.39+n)*.58
		var q:=p+Vector3(cos(i*2.39+n)*.63,y,.27+.14*sin(i*1.46))*r
		var tone:Color=palette[2].lerp(palette[1],-y*1.4) if y<0 else palette[2].lerp(palette[3],y*1.73)
		var k:=r*(.43+.094*cos(i*67.32))
		oval(q,Vector3(1,.93,1)*k,tone,Vector3.ZERO,10)
	for i in (9 if nested else 21):
		var a:=i*2.39996+n
		var u:=-.79+1.54*fposmod(i*2.418+.64*n,1)
		var v:=-.19+.44*fposmod(i*3.181,1)+.62*sin(a)
		var q:=p+Vector3(u,v,.9*sqrt(maxf(.22,1.11-u*u-v*v)))*r
		var amount:=clampf(2.97+v+cos(i*4.1)*.52,1.03,3.99)
		var tone:Color=palette[int(amount)].lerp(palette[int(amount)+1],fposmod(amount,1))
		leaf(q,q+Vector3(.38*sin(a),.38*cos(a),.156)*r,.087*r,tone)
		if i%4==0:
			leaf(q,q+Vector3(.38*cos(a),-.29*sin(a),.165)*r,.092*r,tone.lightened(.11))
	if not nested:
		for i in 3:
			var a:=2.17*i+.59*n
			var x:=cos(a)
			var q:=p+Vector3(.69*x,-.39+.32*sin(a),sqrt(1.0-x*x*.48)*.96)*r
			if palette==SPRING:
				apple(q,.9+.14*sin(i+n*1.37),a)
			else:
				for j in 5:
					var f:=TAU*j/5.0
					dot(q.x+sin(f)*9,q.y+cos(f)*9,q.z,5.6,8.2,3.6,SNOW,-f,7)
				bead(q+Vector3(0,0,5),6,SUN,7)

func tree(id:int)->void:
	begin("grove%d"%id)
	var bark:=Color("975032")
	var path:=PackedVector3Array([Vector3(0,-24,0),Vector3(-5,5,0),Vector3(1,33,1),Vector3(-12,63,0),Vector3(-9,92,-2),Vector3(5,134,-5),Vector3(-11,187,-1)])
	c.gloss=.034
	curve(path,[28,20,16,14,16,14,6],bark,.91,Vector3.BACK,13)
	for s:int in [-1,1]:
		var start:=4 if s==1 else 3
		curve([path[start-1],path[start],Vector3(-7+s*44,90+11*s,1),Vector3(-7+s*65,118+10*s,4),Vector3(s*70,157+10*s,1)],[9,9,10,8,2],bark)
		curve([Vector3(-3,33,0),Vector3(s*18,9,0),Vector3(s*36,3,7),Vector3(s*58,-5,9)],[7,10,6,.1],bark)
	for i in 4:
		var col:=bark.lightened(0.083) if i%2 else bark.darkened(.13)
		var src:=path.slice(1,6)
		for j in src.size():
			var a:=(i-1.6)*.57+.14*sin(j+i)
			src[j]+=Vector3(sin(a),0,cos(a))*[18.4,14.4,13.2,15,12.3][j]
		curve(src,[.1,2.4,1.9,1.55,.1],col,1.0,Vector3.RIGHT,5)
	plate(-2,37,15,5,5.3,4.7,ROOT)
	plate(-2,37,18,3,3.8,3.1,BEAM)
	var palette:=BLOSSOM if id else SPRING
	if id==1:
		# A hollow with a little brass perch.
		sleeve(Vector3(29,114,21),Vector3(29,68,21),1.6,1.6,ROOT)
		block(29,56,21,29,34,32,5,PALE)
		plate(29,59,38,5,8,8,ROOT)
		plate(29,53,44,12,2,2,BRASS)
		for s:int in [-1,1]:block(29+s*10,74,22,29,6,47,2,RUBY,-.58*s)
	bough(Vector3(-65,125+19*id,6),59,palette,2)
	bough(Vector3(59,139-9*id,5),61,palette,6)
	bough(Vector3(-6,184+24*id,18),79 if not id else 70,palette,4)

func shrub(id:int)->void:
	begin("bush%d"%id)
	for i in 3:
		bough(Vector3(54*(i-1),24+17*(i%2),31*cos(i*3.1)),46 if i!=1 else 54,SPRING,4+i*3+id,true)
		var q:=Vector3(-55+i*53,43+14*(i%2),65)
		if (i+id)%2:
			for j in 3:bead(q+Vector3(7*sin(j*2.08),6*cos(j*2.08),-9+j),6.2,Color("d8183a"),8)

const PALE:=Color("ffe07b")
func fringe()->void:
	begin("fringe")
	for i in 15:
		var x:=-119+i*17
		var m:=.72+.35*cos(i*1.63)
		var h:=61+21*cos(i*3.33)+(94-absf(x))*.59
		var q:=Vector3(x,h*.27,17*sin(i*1.469))
		var hue:=Color("095349").lerp(Color("49b31f"),m*.91)
		dot(x,h*.11,0,27,42,19,hue,.34*cos(i*1.62),8)
		leaf(q,q+Vector3(17*cos(i*76)+x*.34,h,14),24*m+6,hue)
		if i%2:
			var start:=q+Vector3(0,0,39)
			leaf(start,start+Vector3(44*cos(i*2.3),h*.66,11),19,hue.darkened(.23))
	for i in 3:
		var q:=Vector3(-68+51*i,64+29*cos(i*2.3),71)
		for j in 5:
			var a:=j*TAU/5.0
			dot(q.x+14*sin(a),q.y+14*cos(a),q.z,9,13,5,MILK if i!=1 else Color("fc7a6c"),-a,7)
		bead(q+Vector3(0,0,7),8,SUN,7)

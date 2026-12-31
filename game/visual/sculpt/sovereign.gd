class_name Sovereign
extends RefCounted

## Each attack is timed by Guardian.step(). The rendering can drop frames
## or pause without changing a wind-up or the exposure of the weak point.
var pose:Array[Transform3D]=[]
var pose_id:Guardian
var turn:=-0.52
var tick:=-1
var local:Transform3D
var age:=0.0
var breathe:=0.0
var raise:=0.0
var thrust:=0.0
var tilt:=0.0
var release:=0.0
var leap:=0.0
var impact:=0.0
var pain:=0.0
var phase:=0.0
var death:=0.0
var open:=0.0
var attack:=""
var alarm:=0.0
var world:=0
var forms:=0
var windup:=0.0
const YAW:=[0.49,0.54,0.50,0.68,0.42,0.55,0.72,0.53,0.72,0.32]
const SCALE:=[0.99,1.,1.,1.,1.,1.,0.92,1.,0.93,0.93]

func _phase(b:Guardian,clock:int)->void:
	world=b.world
	forms=b.phase if world==9 else 0
	age=clock*0.069
	var target:float=YAW[world]*b.facing
	if pose_id!=b or tick<0 or absi(tick-clock)>10:
		pose_id=b
		turn=target
	else:
		turn=move_toward(turn,target,0.116*maxi(0,clock-tick))
	tick=clock
	phase=float(b.phase)
	attack=b.action
	breathe=sin(age)
	tilt=b.tilt
	pain=smoothstep(0,19,b.stagger)
	alarm=sin(clampf(b.transition/67.0,0,1)*PI)
	death=clampf(b.tail/89.0,0.0,1.0)
	var u:=float(b.timer)
	windup=1.0-smoothstep(0,36,u)+smoothstep(36,59,u)
	raise=smoothstep(0,34,u)*(1-smoothstep(34,43,u))
	thrust=smoothstep(33,43,u)*(1-smoothstep(43,72,u))
	if b.phase>0:thrust+=smoothstep(70,78,u)*(1-smoothstep(78,93,u))
	if b.phase==2 and world>=7:thrust+=smoothstep(94,100,u)*(1-smoothstep(100,115,u))
	release=cos(age*0.78)*0.25
	leap=clampf((b.floor_y-b.pos.y)/158,0,1.24)
	impact=0
	if attack in ["pounce","stomp","crater"]:
		impact=1-smoothstep(0,13,absf(u-36-b.duration()*0.48))
	open=smoothstep(0,15,u-b.opening_tick()) if b.open else 0

func draw(canvas:Diorama,library:Sculpture,b:Guardian,at:Vector2,magnify:=1.0,preview:=false)->void:
	if b.dead and b.tail>=89:return
	_phase(b,canvas.ticks)
	var joints:Array=library.forms[forms]
	if pose.size()!=joints.size():pose.resize(joints.size())
	var rattle:=pain*sin(age*7.9)*5
	var yaw:=turn+0.067*cos(age*0.58)+death*5.91
	var squeeze:=b.pulse+0.074*thrust+0.068*leap-0.18*impact+0.08*alarm
	var adjust:float=SCALE[world]*magnify*(1.0+alarm*0.067)*(1.0-pow(death,1.51))
	var scale:=Vector3(1-squeeze*0.61,1+squeeze,1-squeeze*0.51)*adjust
	var roll:float=-tilt+pain*b.facing*0.24+death*1.14
	var pivot:=Vector3(0,96,0)
	var basis:=Basis(Vector3.RIGHT,-Diorama.ANGLE+0.113)*Basis(Vector3.BACK,roll)*Basis(Vector3.UP,yaw)
	var lift:=0.0
	if world in [2,3,4,6,9]:lift=4+3.99*breathe
	if world==6:lift+=19.0
	if death>0:lift+=sin(death*PI)*102+death*144
	var center:=canvas.project(at.x+rattle,at.y-lift*magnify,453)
	var base:=Transform3D(basis.scaled_local(scale),center+(pivot*adjust-basis*pivot*adjust))
	var mat:=Diorama.HURT if (b.stagger>12 or b.dead and b.tail%16<6) and not preview else Diorama.BEAST
	for i in joints.size():
		var descriptor:Array=joints[i]
		var key:String=descriptor[0]
		var father:int=descriptor[1]
		var p:Vector3=descriptor[2]
		local=Transform3D(Basis.IDENTITY,p)
		var side:float=-1.0 if key.ends_with("-1") else 1.0
		match world:
			0:_orchard(key,side)
			1:_canopy(key,side)
			2:_pharaoh(key,side)
			3:_geode(key,side)
			4:_depths(key,side)
			5:_blizzard(key,side)
			6:_cirrus(key,side)
			7:_clock(key,side)
			8:_forge(key,side)
			9:_eclipse(key,side)
		if death>0 and i>0:
			local.origin+=p.normalized()*death*42.0
		pose[i]=(base if father<0 else pose[father])*local
		var part:=canvas.spawn(library.meshes[str(forms)+key],mat)
		part.transform=pose[i]

func rotate(x:float,y:=0.0,z:=0.0)->void:
	local.basis=Basis.from_euler(Vector3(x,y,z))

func _orchard(k:String,s:float)->void:
	if k=="body":
		local.origin.y+=3*breathe-6.7*raise
		rotate(0.06*thrust-0.07*alarm,-0.13*raise+0.054*thrust+0.03*cos(age))
	elif k=="head":
		rotate(0.054*breathe+0.083*raise-0.21*(thrust+pain+alarm),0.17*cos(age*0.42))
	elif k=="cap":
		rotate(0.042*breathe-0.18*alarm+0.04*raise,0.13*cos(age*0.61),0.06+0.11*cos(age))
		local.origin.y+=2.9*cos(age)-4*raise+7*thrust
	elif k.begins_with("whisker"):
		rotate(0.049*release,0.036*cos(age),s*(0.118*sin(age+0.72)+0.26*thrust))
	elif k.begins_with("arm"):
		rotate((-0.15 if s>0 else 0.075)-0.25*alarm-0.07*cos(age+s)+0.21*raise-0.04*leap,0.13*s,s*(0.18*breathe+0.7*alarm+0.94*raise-0.31*thrust))
	elif k=="staff":
		rotate(-0.15+0.36*thrust,0.09*cos(age),0.22+0.13*breathe+0.85*raise+0.55*thrust)
	elif k.begins_with("boot"):
		rotate(-0.4*leap,s*0.17,s*0.29*leap)
		local.origin.y+=-3*breathe+6.7*raise+19*leap


func _canopy(k:String,s:float)->void:
	var beat:=sin(age*1.7)
	var roar:=alarm+thrust
	var hold:=1.0 if attack=="roots" else -0.5
	if k=="body":
		rotate(0.09*beat+0.19*raise-0.15*roar+0.15*leap,0.07*breathe-0.23*raise,0.045*beat)
		local.origin.y+=3.8*beat-9*raise
	elif k=="head":
		rotate(-0.09+0.095*breathe-0.29*roar+0.1*raise,0.14*cos(age*0.7))
		local.origin.z+=9*raise
	elif k=="jaw":
		var mouth:=0.31+maxf(-0.3,roar*0.8+0.15*cos(age*1.81)-raise*0.32)
		local.origin.y-=14*mouth
		rotate(0.32*mouth)
	elif k.begins_with("arm"):
		rotate(0.07*breathe-raise*(0.78+hold*0.41)-0.35*alarm+0.23*thrust,0.15*cos(age+s),s*(0.04*breathe+0.12*alarm+0.39*leap-0.16*open))
	elif k.begins_with("knuckle"):
		rotate(0.15+0.16*beat+0.43*raise,0.21*s*thrust,-s*0.19*thrust)
	elif k.begins_with("hind"):
		local.origin.y+=-4*beat+6*raise+leap*(13+5*s)
		rotate(-0.48*leap,s*0.19)

func _pharaoh(k:String,s:float)->void:
	var roll:=absf(tilt)/TAU*0.5
	var curl:=smoothstep(0.0,0.21,roll)
	var drop:=sin(age*0.71+s)
	if k=="body":
		rotate(0.059*raise+0.086*curl,0.11*breathe)
		local.origin.y+=3.8*breathe-12*curl
	elif k=="head":
		rotate(0.11*cos(age*0.68)-0.25*alarm,0.18*breathe)
		local.origin.y+=6.7*cos(age)-19*curl
	elif k=="belt":
		rotate(0,0.54*drop)
		local.origin.y+=2.9*drop
	elif k.begins_with("step"):
		rotate(0.9*curl-0.04*drop,s*0.24)
		local.origin.y+=6.9*drop+49*curl
		local.origin.x+=s*9*raise
	elif k.begins_with("fist"):
		var strike:=sin(age*2.2)*thrust
		rotate(0.16*breathe-0.52*raise+0.4*thrust,-s*0.35*raise,-s*curl*0.48)
		local.origin+=Vector3(s*(10*drop-37*curl+4.4*alarm),10*drop+46*raise+13*curl-17*thrust+s*15*strike,38*curl+39*thrust)
	elif k.begins_with("knee") or k.begins_with("shoulder"):
		local.origin.y+=5*drop+7*raise
		local.origin.x*=1-0.18*curl
		rotate(drop*0.07,0.15*cos(age),s*cos(age*0.81)*0.14)
	else:
		var a:=age*0.52+s*1.3+(PI if k.begins_with("orbit0") else 0.0)
		rotate(a,age*s,0.36*drop)
		local.origin=Vector3(s*(147+8*phase)+22*cos(a),local.origin.y-24+27*breathe,87*sin(a))*(1-0.29*curl)

func _geode(k:String,s:float)->void:
	var pulse:=sin(age*1.41+0.7*s)
	var split:=clampf(0.16*breathe+0.66*raise+0.47*thrust+0.52*open+alarm,0,1.23)
	if k=="body":
		rotate(0.11*raise,-0.13*release+0.06*cos(age))
		local.origin.y-=5*raise
	elif k=="head":
		rotate(0.08*breathe-0.18*raise+0.18*thrust+0.13*open,-0.14*cos(age*0.62))
	elif k.begins_with("shell"):
		rotate(-0.73*split,0.22*s*split,s*0.48*split)
		local.origin.x+=s*14.6*split
	elif k.begins_with("claw"):
		var slash:=thrust*(1.0 if attack=="prism" else 0.6)
		rotate(0.09*pulse-0.59*raise+0.37*slash-0.13*alarm,-0.15*s*slash,s*(0.23*raise+0.1*alarm+0.056*pulse-0.15*slash))
		local.origin.z+=24*slash
	else:
		var step:=sin(age*2.7)*(1 if k.begins_with("leg0") else -1)
		rotate(0.23*s*step,s*0.06,0.09*step)
		local.origin.y+=absf(step)*7

func _depths(k:String,s:float)->void:
	var t:=age*1.45+s*0.87
	var reach:=1.0 if attack=="arms" else 0.63
	if k=="body":
		rotate(0.1*breathe-0.18*raise+0.16*thrust,0.075*cos(age))
		local.origin.y+=3.8*cos(age)-6*raise
	elif k=="head":
		rotate(0.06*cos(age*1.51)-0.07*alarm,-0.11*cos(age))
		local.origin.z+=24*thrust
		local.basis=local.basis.scaled_local(Vector3(1+0.06*raise,1-0.13*thrust+0.061*raise,1+0.08*raise))
	elif k.begins_with("crown"):
		rotate(0.37*sin(t),-0.38*s,s*(0.36*raise+0.28*cos(t)-0.46*thrust))
	elif k.begins_with("fin"):
		rotate(0.33*sin(t+0.72),s*0.13,s*(0.26*raise+0.38*cos(t+1.6)+0.4*thrust))
	elif k.begins_with("side"):
		rotate(0.13*cos(t),-0.12*s,s*(raise*0.89*reach+0.113*sin(t+1.1)+alarm*0.77))
	else:
		rotate(-0.26*raise,0.17*s*sin(t),s*(0.08+0.14*cos(t)+0.86*raise*reach+0.14*thrust))
		local.origin.z+=4*thrust

func _blizzard(k:String,s:float)->void:
	var charging:=0.0
	if attack=="dash":charging=clampf(leap*11.0,0.0,1.0)
	var strut:=sin(age*4.4)*charging*s
	if k=="body":
		rotate(0.09+0.11*raise+0.34*charging-0.28*alarm,-0.16*breathe+strut*0.09)
		local.origin.y-=5.9*raise+11.0*charging+2.1*cos(age)
	elif k=="head":
		rotate(-0.13+0.063*breathe-0.21*(thrust+alarm)-0.25*charging,0.068*cos(age))
		local.origin.y-=5.4*raise
	elif k.begins_with("foot"):
		rotate(0.72*strut,0.28*s,-0.11*s*raise)
		local.origin.y+=3*raise+charging*absf(strut)*12.8
	elif k.begins_with("shoulder"):
		var lift:float=1.8 if attack=="hail" else (0.32 if attack=="dash" else 1.02)
		rotate(-0.1-0.08*breathe-lift*raise+0.66*strut-0.93*alarm-0.61*charging+0.13*thrust,s*(0.27*raise-0.18),s*(0.24*raise+0.56*alarm+0.1*thrust))
		local.origin.y+=23*raise+8*alarm+6*charging
		local.origin.x+=s*9.1*raise
	else:
		rotate(0.063*cos(age)-0.49*raise-0.23*thrust,-s*0.46,s*0.15*cos(age*1.08))

func _cirrus(k:String,s:float)->void:
	var r:=sin(age*1.72+s*0.22)
	var breath:=1.0 if attack=="breath" else 0.4
	if k=="body":
		rotate(0.079*breathe-0.18*raise+0.12*thrust,0.086*cos(age))
		local.origin.y+=5*breathe
	elif k=="tail":
		rotate(0.22*release,0.3*breathe,0.164*cos(age)+0.13+0.19*leap)
	elif k=="tip":
		rotate(0.24*cos(age+1.6),0.17*cos(age*1.2),0.54*sin(age+0.3)-0.23)
	elif k.begins_with("wing"):
		rotate(-0.2*r,s*0.28,s*(-0.31+0.55*r+0.14*raise-0.24*thrust+0.44*alarm))
	elif k=="head":
		rotate(0.14*breathe-0.13*raise+0.17*thrust,-0.13*cos(age*0.61))
		local.origin.z+=24*thrust*breath
	elif k=="jaw":
		var gape:=0.64*thrust+0.093*raise+0.27*alarm+0.11*cos(age+0.54)
		rotate(gape)
		local.origin.y-=9*gape
	elif k.begins_with("wisp"):
		rotate(0.14*r,0.11*cos(age),s*(0.19*sin(age*1.87)-0.38+0.14*thrust))
	else:
		rotate(0.18*r-0.73*raise,s*0.12,s*(0.28*raise+0.27*alarm-0.24*thrust))

func _clock(k:String,s:float)->void:
	var t:=age*1.1
	var step:=sin(t+s*PI/2)
	if k=="body":
		rotate(0.06*raise-0.08*thrust,-0.13*breathe)
		local.origin.y+=3.8*absf(step)-5*raise
	elif k=="head":
		rotate(-0.09*raise+0.12*alarm,0.28*cos(age*0.56))
		local.origin.y+=3*cos(age*1.65)+6.4*raise+9.1*thrust
	elif k.begins_with("needle"):
		rotate(0,0,s*(1.07+0.22*sin(age*1.27))*windup)
	elif k.begins_with("gear"):
		rotate(0,0,s*(age*0.64+2.4*raise))
	elif k.begins_with("joint"):
		var punch:=1.0 if attack=="piston" else 0.41
		rotate((-0.41-0.58*punch)*raise-0.86*alarm-0.13*step,0.26*s*thrust,s*(0.23*raise+0.21*alarm))
	elif k.begins_with("fist"):
		rotate(-0.47-0.24*raise-0.14*thrust,0.23*s,0.05*breathe)
		local.origin.y-=22*thrust
	elif k.begins_with("shoe"):
		rotate(0.16*step,s*0.13)
		local.origin.y+=maxf(0,step*9)
	else:
		var number:=int(k.trim_prefix("steam"))
		var p:=fmod(t*0.27+number/6.0,1.0)
		var fade:=0.001+smoothstep(0,0.23,p)*(1-smoothstep(0.52,1.0,p))
		local.basis=Basis.IDENTITY.scaled(Vector3.ONE*fade)
		local.origin+=Vector3(77*p,47*sqrt(p)+sin(11*p+age)*5,-30*p)

func _forge(k:String,s:float)->void:
	var kick:=sin(age*3.1)
	if k=="body":
		rotate(0.17*raise+0.07*thrust-0.18*leap,0.087*cos(age))
		local.origin.y-=5.9*raise+2.1*cos(age)
	elif k=="head":
		rotate(0.1+0.081*kick-0.25*alarm+0.22*raise-0.37*thrust,-0.096*cos(age))
		local.origin.y+=6.4*thrust+5*alarm
		local.origin.z+=9*raise
	elif k=="flame":
		rotate(0.12*kick-0.13*thrust,age*0.7)
		local.basis=local.basis.scaled_local(Vector3(1+0.24*breathe,1.13+0.26*kick+0.41*raise,1.18+0.1*cos(age)))
	elif k=="jaw":
		rotate(0.09+0.12*raise+0.61*thrust+0.14*kick)
		local.origin.y-=9*thrust
	elif k=="tail":
		rotate(0.36+0.16*breathe,0.49*sin(age*1.52),0.18*breathe)
	else:
		var front:=k.begins_with("leg1")
		var lift:=1.0 if front else -1.0
		rotate(0.13*kick*lift*s-0.43*leap*lift,-0.09*s,-0.13*s*leap)
		local.origin.y+=leap*10+raise*(5.9+lift*9.5)+maxf(0,4.1*s*kick*lift)

func _eclipse(k:String,s:float)->void:
	var a:=age*(1.0+0.06*phase)
	var pulse:=sin(a*1.15+s*0.72)
	if k=="body":
		rotate(0.06+0.091*breathe-0.1*alarm+0.17*thrust,0.16*cos(age*0.8),0.05*cos(age))
		local.origin.y+=8.7*breathe+4*alarm-11*raise
	elif k=="head":
		rotate(0.16*cos(age+0.76)-0.25*alarm+0.24*raise,-0.17*cos(age*0.7),0.15*sin(age*0.76))
		local.origin.y+=4.4*cos(age+0.1)-5.8*raise
	elif k.begins_with("cloak"):
		rotate(0.19*pulse,-s*(0.14*cos(age*1.54)+0.26),s*(0.19*pulse+0.43*raise-0.16*thrust+0.18*alarm))
	elif k.begins_with("arm"):
		var i:=int(k.substr(3,1))
		var spell:=a*1.23-i*1.78+s*0.98
		var point:=0.9 if attack=="vortex" or attack=="nova" else 0.19
		var fan:=1.0-i*0.44
		local.origin+=Vector3(s*(6.71*cos(spell)+9*raise+7*alarm),11*sin(spell)+28*raise+5*alarm,30*thrust*point+14*cos(spell))
		rotate(0.23*sin(spell),-s*thrust*point*fan,s*(0.71*raise+0.19*breathe-0.24*thrust-0.33+0.22*i))
	elif k.begins_with("bell"):
		rotate(0.24*sin(a*1.41),0.094*s,s*(0.23*pulse-0.15*raise+0.32*thrust))
	elif k.begins_with("wing"):
		rotate(0.21*pulse,s*(0.49*breathe+0.18),s*(0.18+0.24*raise+0.29*alarm+0.21*pulse))

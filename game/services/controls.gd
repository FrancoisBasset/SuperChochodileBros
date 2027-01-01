class_name Controls
extends RefCounted

## Independent pointer ownership. A jump or an interaction shorter than one physics tick
## is latched for the next sample. Swiping between directions never releases another finger.
const TOUCH_JUMP := "jump"
const TOUCH_FIRE := "fire"
const TOUCH_ACTION := "use"
const ACTIONS := {"jump":Drive.JUMP,"fire":Drive.FIRE,"use":Drive.USE,"down":Drive.DOWN,"up":Drive.UP,"left":0,"right":0,
	"fire_jump":Drive.FIRE|Drive.JUMP,"fire_use":Drive.FIRE|Drive.USE}
const DIR := ["left","right","up","down"]
const KEYS := {
	KEY_LEFT:"left",KEY_RIGHT:"right",KEY_UP:"up",KEY_DOWN:"down",
	KEY_Q:"left",KEY_A:"left",KEY_D:"right",KEY_Z:"up",KEY_W:"up",KEY_S:"down",
	KEY_SPACE:"jump",KEY_X:"fire",KEY_F:"fire",KEY_E:"use",KEY_C:"use",KEY_SHIFT:"walk",
	KEY_ENTER:"enter",KEY_KP_ENTER:"enter",KEY_ESCAPE:"back",KEY_P:"pause",KEY_TAB:"guide",KEY_BACKSPACE:"back"
}
const JOY := {
	JOY_BUTTON_A:"jump",JOY_BUTTON_B:"back",JOY_BUTTON_X:"fire",JOY_BUTTON_Y:"use",
	JOY_BUTTON_LEFT_SHOULDER:"down",JOY_BUTTON_RIGHT_SHOULDER:"fire",
	JOY_BUTTON_START:"pause",JOY_BUTTON_BACK:"guide",JOY_BUTTON_DPAD_RIGHT:"right",
	JOY_BUTTON_DPAD_LEFT:"left",JOY_BUTTON_DPAD_UP:"up",JOY_BUTTON_DPAD_DOWN:"down"
}
const NAMES := {"jump":"Saut","fire":"Feu","use":"Action","down":"Bas","up":"Haut","left":"Gauche","right":"Droite"}
var pointers := {}
var buttons := {}
var pressed := {}
var stick := Vector2.ZERO
var joystick := -1
var last_finger := false
var latched := 0
var _activity_latch:=false
var active_sample:=false
var axis_latch := 0.0
var tracked_mouse := false
var coords := {}
var zones := {}
var visible := false
var accessible := false
var short_press := ""

func clear() -> void:
	pointers.clear()
	pressed.clear()
	buttons.clear()
	stick=Vector2.ZERO
	latched=0
	_activity_latch=false
	active_sample=false
	axis_latch=0
	tracked_mouse=false
	short_press=""

func layout(safe: Rect2,prefs: Dictionary,has_action: bool) -> void:
	visible = prefs.touch==1 or (prefs.touch==0 and (OS.has_feature("mobile") or last_finger or DisplayServer.is_touchscreen_available()))
	accessible=has_action or has("use")
	var left:=safe.position.x
	var right:=safe.end.x
	var y:=safe.end.y
	coords = {
		"left":Vector2(left+79,y-107),"right":Vector2(left+250,y-107),
		"up":Vector2(left+165,y-188),"down":Vector2(left+165,y-65),
		"jump":Vector2(right-115,y-139),"fire":Vector2(right-266,y-96),"use":Vector2(right-252,y-237)
	}
	zones = {"left":58.0,"right":58.0,"up":47.0,"down":46.0,"jump":76.0,"fire":61.0,"use":49.0}
	if prefs.lefty:
		for key in coords:
			coords[key].x=right+left-coords[key].x
		var tmp: Vector2 = coords.left
		coords.left=coords.right
		coords.right=tmp

func find(point: Vector2,retain := "") -> String:
	if not visible:
		return ""
	# Rolling one thumb from the flame keeps it depressed while another
	# action is triggered. Roll back to rearm the jump without releasing fire.
	if retain.begins_with("fire"):
		for other in ["jump","use"]:
			if other=="use" and not accessible:continue
			var margin:=17 if retain=="fire_"+other else 7
			if point.distance_to(coords[other])<=zones[other]+margin:
				return "fire_"+other
		if point.distance_to(coords.fire)<zones.fire+53:return "fire"
	elif retain and retain not in DIR and point.distance_to(coords[retain]) < zones[retain]+48:
		return retain
	var best: String = ""
	var nearest := INF
	for key in zones:
		if key=="use" and not accessible:
			continue
		var d:=point.distance_to(coords[key])
		if d<float(zones[key])+14 and d<nearest:
			nearest=d
			best=key
	return best

func finger(id: int,p: Vector2,down: bool,drag := false) -> bool:
	var owned: bool=pointers.has(id)
	if not down:
		pointers.erase(id)
		return owned
	if drag and not owned:
		return false
	var old: String=pointers.get(id,"")
	var key:=find(p,old)
	if not key and not owned:
		return false
	var keycode: String=key
	if owned and drag and old in ["left","right"] and key in ["down","up"]:
		# A shallow diagonal remains a direction. A deliberate vertical swipe can still trigger a dive.
		if absf(p.y-coords[old].y)<35:
			keycode=old
	pointers[id]=keycode
	if keycode!=old and keycode:
		_latch(keycode)
	return true

func _latch(name: String) -> void:
	_activity_latch=true
	latched |= int(ACTIONS.get(name,0))
	if name=="left":axis_latch=-1.0
	if name=="right":axis_latch=1.0

func handle(event: InputEvent) -> String:
	var name: String
	var tag: String
	var down: bool
	if event is InputEventKey:
		if event.echo:return ""
		var key: int=event.keycode
		name=KEYS.get(key,KEYS.get(event.physical_keycode,""))
		tag="k"+str(key)
		down=event.pressed
		last_finger=false
	elif event is InputEventJoypadButton:
		name=JOY.get(event.button_index,"")
		tag="p%d:%d"%[event.device,event.button_index]
		down=event.pressed
		last_finger=false
		joystick=event.device
	elif event is InputEventJoypadMotion:
		return _analog(event)
	else:
		return ""
	if not name:return ""
	if down:
		pressed[tag]=name
		_latch(name)
		return name
	pressed.erase(tag)
	return ""

func _analog(event: InputEventJoypadMotion) -> String:
	if not event.axis in [JOY_AXIS_LEFT_X,JOY_AXIS_LEFT_Y]:
		return ""
	var old:=stick
	var v:=event.axis_value
	if absf(v)<0.20:
		v=0.0
	else:
		joystick=event.device
		last_finger=false
		_activity_latch=true
	if event.axis==JOY_AXIS_LEFT_X:
		stick.x=v
		if old.x<=0.55 and v>0.55:return "right"
		if old.x>=-0.55 and v < -0.55:return "left"
	else:
		stick.y=v
		if old.y<=0.62 and v>0.62:return "down"
		if old.y>=-0.62 and v < -0.62:return "up"
	return ""

func has(name: String) -> bool:
	if pressed.values().has(name):return true
	for held in pointers.values():
		if held==name:return true
		if held=="fire_jump" and (name=="fire" or name=="jump"):return true
		if held=="fire_use" and (name=="fire" or name=="use"):return true
	return false

func sample() -> Vector2:
	var axis := float(int(has("right"))-int(has("left")))
	if axis==0.0:
		axis=stick.x if stick.x else axis_latch
	if has("walk"):axis*=0.48
	var key:=latched
	for id in pressed.values():
		key |= int(ACTIONS.get(id,0))
	for id in pointers.values():
		key |= int(ACTIONS.get(id,0))
	if stick.y< -0.62:key|=Drive.UP
	if stick.y>0.62:key|=Drive.DOWN
	# Opposing inputs, a brief press of Shift, or a stick just beyond the
	# dead zone all count as activity even if the replay mask is neutral.
	active_sample=_activity_latch or not pressed.is_empty() or stick!=Vector2.ZERO or key!=0 or axis!=0.0 or has("left") or has("right")
	_activity_latch=false
	axis_latch=0.0
	latched=0
	return Vector2(axis,key)

func rumble(kind: String,enabled: bool) -> void:
	if not enabled:return
	var ms: int={"hunt":54,"chill":27,"kindle":24,"align":79,"dash":18,"ready":23,"vault":22,"parry":31,"hurt":75,"star":28,"impact":34,"seal":130,"switch":16,"checkpoint":24,"fall":83,"strike":28}.get(kind,0)
	if not ms:return
	if OS.has_feature("mobile"):
		Input.vibrate_handheld(ms)
	if joystick>=0 and Input.get_connected_joypads().has(joystick):
		Input.start_joy_vibration(joystick,0.44,0.21,ms/1000.0)

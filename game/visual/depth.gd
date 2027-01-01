class_name Depth
extends ColorRect

const LIGHT := preload("res://game/visual/depth.gdshader")
var shader := ShaderMaterial.new()

func _init() -> void:
	shader.shader = LIGHT
	material = shader
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func update(c: Ink, view: Vector2, camera: Vector2, glow_at: Vector2, power: bool, world: int,light:Skylight,hero:Vector2) -> void:
	size = view
	if power:
		visible = false
		return
	visible = true
	var noon:=0.0 if world in [3,7,8,9] else (1.0-smoothstep(.28,.91,light.dark))*(1.0-light.shade*.65)
	shader.set_shader_parameter("focus",hero/view)
	shader.set_shader_parameter("phase",c.clock)
	shader.set_shader_parameter("aspect",view.x/view.y)
	shader.set_shader_parameter("energy",lerpf(.064,.13,noon))
	shader.set_shader_parameter("source",Vector2(0.13+0.14*sin(camera.x*0.00042),-0.18))
	shader.set_shader_parameter("sunlight",Color(light.rim.x,light.rim.y,light.rim.z))
	shader.set_shader_parameter("shafts",noon)
	shader.set_shader_parameter("parallax",fmod(camera.x,48000)*0.000028)
	shader.set_shader_parameter("flare",glow_at/view)

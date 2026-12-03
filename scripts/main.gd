extends Node3D

const WorldBuilder := preload("res://scripts/world_builder.gd")
const PlayerScript := preload("res://scripts/player.gd")
const TouchControlsScript := preload("res://scripts/touch_controls.gd")

var _msg_label: Label
var _fps_label: Label
var _msg_time := 0.0

func _ready() -> void:
	_setup_environment()
	var world = WorldBuilder.new()
	add_child(world)
	world.build()
	var player = PlayerScript.new()
	player.position = WorldBuilder.SPAWN
	add_child(player)
	_setup_hud(player)
	_show_msg("اقترب من الباب واضغط «تفاعل» للخروج", 7.0)

func _setup_environment() -> void:
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.05, 0.06, 0.09)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.35, 0.4, 0.52)
	env.ambient_light_energy = 0.9
	env.fog_enabled = true
	env.fog_light_color = Color(0.1, 0.12, 0.16)
	env.fog_density = 0.022
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)
	var sun := DirectionalLight3D.new()
	sun.light_color = Color(0.6, 0.7, 1.0)
	sun.light_energy = 0.7
	sun.rotation_degrees = Vector3(-55, 30, 0)
	sun.shadow_enabled = false
	add_child(sun)

func _setup_hud(player) -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var controls = TouchControlsScript.new()
	layer.add_child(controls)
	player.controls = controls
	player.message.connect(_show_msg)

	_msg_label = Label.new()
	_msg_label.set_anchors_and_offsets_preset(Control.PRESET_TOP_WIDE)
	_msg_label.offset_top = 36
	_msg_label.offset_bottom = 90
	_msg_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_msg_label.add_theme_font_size_override("font_size", 28)
	_msg_label.add_theme_color_override("font_outline_color", Color.BLACK)
	_msg_label.add_theme_constant_override("outline_size", 8)
	_msg_label.visible = false
	layer.add_child(_msg_label)

	_fps_label = Label.new()
	_fps_label.position = Vector2(12, 8)
	_fps_label.add_theme_font_size_override("font_size", 16)
	_fps_label.add_theme_color_override("font_color", Color(1, 1, 1, 0.5))
	layer.add_child(_fps_label)

func _show_msg(text: String, duration: float = 2.5) -> void:
	_msg_label.text = text
	_msg_label.visible = true
	_msg_time = duration

func _process(delta: float) -> void:
	if _fps_label:
		_fps_label.text = "FPS: %d" % Engine.get_frames_per_second()
	if _msg_time > 0.0:
		_msg_time -= delta
		if _msg_time <= 0.0 and _msg_label:
			_msg_label.visible = false

extends Control

const JOY_RADIUS := 90.0
const DEADZONE := 0.15

var move_vec := Vector2.ZERO
var look_delta := Vector2.ZERO
var run_on := false
var jump_pressed := false
var interact_pressed := false
var attack_pressed := false

var _joy_id := -1
var _joy_center := Vector2.ZERO
var _joy_pos := Vector2.ZERO
var _look_id := -1
var _btn_touch := {}

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_preset(Control.PRESET_FULL_RECT)
	resized.connect(queue_redraw)

func _layout() -> Dictionary:
	var w := size.x
	var h := size.y
	return {
		"attack": [Vector2(w - 120, h - 120), 56.0, "هجوم"],
		"jump": [Vector2(w - 250, h - 85), 44.0, "قفز"],
		"interact": [Vector2(w - 95, h - 255), 44.0, "تفاعل"],
		"run": [Vector2(w - 235, h - 205), 40.0, "جري"],
	}

func _hit_button(p: Vector2) -> String:
	var lay := _layout()
	for k in lay:
		var d: Array = lay[k]
		if p.distance_to(d[0]) <= float(d[1]) + 10.0:
			return k
	return ""

func _press(b: String) -> void:
	match b:
		"jump":
			jump_pressed = true
		"interact":
			interact_pressed = true
		"attack":
			attack_pressed = true
		"run":
			run_on = not run_on

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var p: Vector2 = event.position
		if event.pressed:
			var b := _hit_button(p)
			if b != "":
				_btn_touch[event.index] = b
				_press(b)
			elif p.x < size.x * 0.5:
				if _joy_id == -1:
					_joy_id = event.index
					_joy_center = p
					_joy_pos = p
			elif _look_id == -1:
				_look_id = event.index
		else:
			if event.index == _joy_id:
				_joy_id = -1
				move_vec = Vector2.ZERO
			elif event.index == _look_id:
				_look_id = -1
			elif _btn_touch.has(event.index):
				_btn_touch.erase(event.index)
		queue_redraw()
	elif event is InputEventScreenDrag:
		if event.index == _joy_id:
			_joy_pos = event.position
			var m: Vector2 = (_joy_pos - _joy_center).limit_length(JOY_RADIUS) / JOY_RADIUS
			move_vec = Vector2.ZERO if m.length() < DEADZONE else m
			queue_redraw()
		elif event.index == _look_id:
			look_delta += event.relative

func _draw() -> void:
	var font := ThemeDB.fallback_font
	var lay := _layout()
	for k in lay:
		var d: Array = lay[k]
		var active: bool = _btn_touch.values().has(k) or (k == "run" and run_on)
		var a := 0.3 if active else 0.12
		draw_circle(d[0], d[1], Color(1, 1, 1, a))
		draw_arc(d[0], d[1], 0.0, TAU, 40, Color(1, 1, 1, 0.5), 2.0)
		draw_string(font, d[0] + Vector2(-float(d[1]), 8.0), d[2],
			HORIZONTAL_ALIGNMENT_CENTER, float(d[1]) * 2.0, 22, Color(1, 1, 1, 0.9))
	var c := _joy_center
	var knob := _joy_pos
	if _joy_id == -1:
		c = Vector2(150, size.y - 130)
		knob = c
	knob = c + (knob - c).limit_length(JOY_RADIUS)
	draw_circle(c, JOY_RADIUS, Color(1, 1, 1, 0.1))
	draw_arc(c, JOY_RADIUS, 0.0, TAU, 48, Color(1, 1, 1, 0.4), 2.0)
	draw_circle(knob, 36.0, Color(1, 1, 1, 0.3))

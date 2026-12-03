extends CharacterBody3D

signal message(text: String)

const WALK_SPEED := 3.2
const RUN_SPEED := 6.2
const JUMP_VELOCITY := 5.2
const GRAVITY := 14.0
const LOOK_SENS := 0.005
const ATTACK_TIME := 0.35

var controls = null
var cam_yaw := PI
var cam_pitch := -0.3

var _cam_rig: Node3D
var _pitch_node: Node3D
var _model: Node3D
var _legs: Array[Node3D] = []
var _arms: Array[Node3D] = []
var _walk_t := 0.0
var _attack_t := 0.0
var _spawn := Vector3.ZERO
var _want_jump := false

func _ready() -> void:
	_spawn = position
	collision_layer = 2
	collision_mask = 1
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.7
	cs.shape = cap
	cs.position = Vector3(0, 0.85, 0)
	add_child(cs)
	_build_model()
	_build_camera()

func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, col: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	var m := StandardMaterial3D.new()
	m.albedo_color = col
	m.roughness = 1.0
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi

func _limb(parent: Node3D, pivot_pos: Vector3, size: Vector3, col: Color) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_pos
	parent.add_child(pivot)
	var bm := BoxMesh.new()
	bm.size = size
	_mesh(pivot, bm, Vector3(0, -size.y / 2.0, 0), col)
	return pivot

func _build_model() -> void:
	_model = Node3D.new()
	add_child(_model)
	var jacket := Color(0.2, 0.28, 0.3)
	var pants := Color(0.15, 0.15, 0.18)
	var skin := Color(0.8, 0.65, 0.5)
	var torso := CapsuleMesh.new()
	torso.radius = 0.24
	torso.height = 0.75
	_mesh(_model, torso, Vector3(0, 1.15, 0), jacket)
	var head := SphereMesh.new()
	head.radius = 0.17
	head.height = 0.34
	_mesh(_model, head, Vector3(0, 1.62, 0), skin)
	var nose := BoxMesh.new()
	nose.size = Vector3(0.06, 0.06, 0.08)
	_mesh(_model, nose, Vector3(0, 1.6, -0.18), skin.darkened(0.2))
	_legs.append(_limb(_model, Vector3(-0.12, 0.78, 0), Vector3(0.17, 0.78, 0.2), pants))
	_legs.append(_limb(_model, Vector3(0.12, 0.78, 0), Vector3(0.17, 0.78, 0.2), pants))
	_arms.append(_limb(_model, Vector3(-0.33, 1.42, 0), Vector3(0.12, 0.6, 0.12), jacket))
	_arms.append(_limb(_model, Vector3(0.33, 1.42, 0), Vector3(0.12, 0.6, 0.12), jacket))

func _build_camera() -> void:
	_cam_rig = Node3D.new()
	_cam_rig.top_level = true
	add_child(_cam_rig)
	_cam_rig.global_position = global_position + Vector3(0, 1.4, 0)
	_pitch_node = Node3D.new()
	_cam_rig.add_child(_pitch_node)
	var arm := SpringArm3D.new()
	arm.spring_length = 4.6
	arm.collision_mask = 1
	arm.margin = 0.2
	var sph := SphereShape3D.new()
	sph.radius = 0.25
	arm.shape = sph
	_pitch_node.add_child(arm)
	var cam := Camera3D.new()
	cam.fov = 70.0
	cam.near = 0.1
	cam.far = 140.0
	arm.add_child(cam)
	cam.make_current()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_SPACE:
			_want_jump = true
		elif event.physical_keycode == KEY_E:
			_interact()
		elif event.physical_keycode == KEY_F:
			_attack()

func _interact() -> void:
	var best: Node3D = null
	var best_d := 3.2
	for n in get_tree().get_nodes_in_group("interactable"):
		var node := n as Node3D
		if node == null:
			continue
		var d := global_position.distance_to(node.global_position)
		if d < best_d:
			best_d = d
			best = node
	if best:
		message.emit(best.interact())
	else:
		message.emit("لا يوجد شيء للتفاعل معه هنا")

func _attack() -> void:
	if _attack_t <= 0.0:
		_attack_t = ATTACK_TIME

func _physics_process(delta: float) -> void:
	var mv := Vector2.ZERO
	var running := false
	if controls:
		mv = controls.move_vec
		running = controls.run_on
		cam_yaw -= controls.look_delta.x * LOOK_SENS
		cam_pitch = clampf(cam_pitch - controls.look_delta.y * LOOK_SENS, -1.2, 0.35)
		controls.look_delta = Vector2.ZERO
		if controls.jump_pressed:
			controls.jump_pressed = false
			_want_jump = true
		if controls.interact_pressed:
			controls.interact_pressed = false
			_interact()
		if controls.attack_pressed:
			controls.attack_pressed = false
			_attack()
	var kb := Vector2(
		float(Input.is_physical_key_pressed(KEY_D)) - float(Input.is_physical_key_pressed(KEY_A)),
		float(Input.is_physical_key_pressed(KEY_S)) - float(Input.is_physical_key_pressed(KEY_W)))
	if kb != Vector2.ZERO:
		mv = kb.normalized()
		running = running or Input.is_physical_key_pressed(KEY_SHIFT)

	var dir := Basis(Vector3.UP, cam_yaw) * Vector3(mv.x, 0.0, mv.y)
	var speed := RUN_SPEED if running else WALK_SPEED
	var target := dir * speed
	velocity.x = move_toward(velocity.x, target.x, 40.0 * delta)
	velocity.z = move_toward(velocity.z, target.z, 40.0 * delta)
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	elif _want_jump:
		velocity.y = JUMP_VELOCITY
	_want_jump = false
	move_and_slide()

	if position.y < -20.0:
		position = _spawn
		velocity = Vector3.ZERO

	if mv.length() > 0.1:
		var ang := atan2(-dir.x, -dir.z)
		_model.rotation.y = lerp_angle(_model.rotation.y, ang, 1.0 - exp(-14.0 * delta))

	_animate(delta, Vector2(velocity.x, velocity.z).length(), running)

	_cam_rig.global_position = _cam_rig.global_position.lerp(
		global_position + Vector3(0, 1.4, 0), 1.0 - exp(-14.0 * delta))
	_cam_rig.rotation.y = cam_yaw
	_pitch_node.rotation.x = cam_pitch

func _animate(delta: float, hspeed: float, running: bool) -> void:
	if hspeed > 0.2 and is_on_floor():
		_walk_t += delta * (9.0 if running else 6.0)
	var k := clampf(hspeed / WALK_SPEED, 0.0, 1.3)
	if not is_on_floor():
		k = 0.4
	var swing := sin(_walk_t) * 0.7 * k
	_legs[0].rotation.x = swing
	_legs[1].rotation.x = -swing
	_arms[0].rotation.x = -swing * 0.8
	_arms[1].rotation.x = swing * 0.8
	if _attack_t > 0.0:
		_attack_t -= delta
		var p := 1.0 - maxf(_attack_t, 0.0) / ATTACK_TIME
		_arms[1].rotation.x = sin(p * PI) * 2.2

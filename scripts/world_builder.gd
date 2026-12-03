extends Node3D

const SPAWN := Vector3(-30, 0.6, -15)
const DoorScript := preload("res://scripts/door.gd")

var _mats := {}
var _rng := RandomNumberGenerator.new()
var _trunk_mesh: CylinderMesh
var _leaf_mesh: CylinderMesh
var _trunk_shape: CylinderShape3D

func mat(c: Color) -> StandardMaterial3D:
	if not _mats.has(c):
		var m := StandardMaterial3D.new()
		m.albedo_color = c
		m.roughness = 1.0
		_mats[c] = m
	return _mats[c]

func box(parent: Node, pos: Vector3, size: Vector3, c: Color, collide: bool = true, rot_y: float = 0.0) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = pos
	body.rotation.y = rot_y
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat(c)
	body.add_child(mi)
	if collide:
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
	parent.add_child(body)
	return body

func _invisible_wall(pos: Vector3, size: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	body.add_child(cs)
	add_child(body)

func _label(parent: Node, text: String, pos: Vector3) -> void:
	var l := Label3D.new()
	l.text = text
	l.position = pos
	l.font_size = 128
	l.pixel_size = 0.012
	l.shaded = false
	l.modulate = Color(0.85, 0.85, 0.8)
	l.outline_size = 16
	parent.add_child(l)

func building(center: Vector3, size: Vector3, c: Color, label: String, rot_y: float = 0.0) -> Node3D:
	var root := Node3D.new()
	root.position = center
	root.rotation.y = rot_y
	add_child(root)
	var w := size.x
	var h := size.y
	var d := size.z
	var t := 0.4
	var dw := 2.0
	var dh := 2.6
	var side := (w - dw) / 2.0
	box(root, Vector3(0, h / 2.0, -d / 2.0), Vector3(w, h, t), c)
	box(root, Vector3(-w / 2.0, h / 2.0, 0), Vector3(t, h, d), c)
	box(root, Vector3(w / 2.0, h / 2.0, 0), Vector3(t, h, d), c)
	box(root, Vector3(-w / 2.0 + side / 2.0, h / 2.0, d / 2.0), Vector3(side, h, t), c)
	box(root, Vector3(w / 2.0 - side / 2.0, h / 2.0, d / 2.0), Vector3(side, h, t), c)
	box(root, Vector3(0, dh + (h - dh) / 2.0, d / 2.0), Vector3(dw, h - dh, t), c)
	box(root, Vector3(0, h + 0.15, 0), Vector3(w + 0.4, 0.3, d + 0.4), c.darkened(0.4))
	box(root, Vector3(0, 0.05, 0), Vector3(w - 0.4, 0.1, d - 0.4), c.darkened(0.6), false)
	# windows on the front face
	var n := int(w / 4.0)
	for i in range(n):
		var x := -w / 2.0 + (i + 0.5) * (w / n)
		if absf(x) < dw:
			continue
		for j in range(maxi(1, int((h - 2.0) / 3.5))):
			box(root, Vector3(x, 2.4 + j * 3.2, d / 2.0 + 0.22), Vector3(1.4, 1.2, 0.05), Color(0.03, 0.04, 0.06), false)
	# door
	var dr := StaticBody3D.new()
	dr.set_script(DoorScript)
	dr.position = Vector3(-dw / 2.0, 0, d / 2.0)
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(dw, dh, 0.12)
	mi.mesh = bm
	mi.material_override = mat(Color(0.25, 0.17, 0.1))
	mi.position = Vector3(dw / 2.0, dh / 2.0, 0)
	dr.add_child(mi)
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = bm.size
	cs.shape = sh
	cs.position = mi.position
	dr.add_child(cs)
	dr.add_to_group("interactable")
	root.add_child(dr)
	# interior light
	var li := OmniLight3D.new()
	li.position = Vector3(0, h - 1.0, 0)
	li.omni_range = maxf(w, d)
	li.light_energy = 0.7
	li.light_color = Color(0.9, 0.8, 0.6)
	root.add_child(li)
	if label != "":
		_label(root, label, Vector3(0, h + 1.3, d / 2.0 + 0.3))
	return root

func wreck(pos: Vector3, rot: float) -> void:
	var cols := [Color(0.35, 0.12, 0.1), Color(0.2, 0.25, 0.3), Color(0.3, 0.3, 0.28), Color(0.25, 0.2, 0.1)]
	var col: Color = cols[_rng.randi() % cols.size()]
	var root := Node3D.new()
	root.position = pos
	root.rotation.y = rot
	add_child(root)
	box(root, Vector3(0, 0.55, 0), Vector3(4.2, 0.9, 1.9), col)
	box(root, Vector3(-0.2, 1.25, 0), Vector3(2.2, 0.7, 1.7), col.darkened(0.3), false)

func fence(center: Vector3, length: float, along_x: bool) -> void:
	var s := Vector3(length, 3.0, 0.2) if along_x else Vector3(0.2, 3.0, length)
	box(self, center + Vector3(0, 1.5, 0), s, Color(0.3, 0.3, 0.32))

func tree(pos: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = pos
	var tm := MeshInstance3D.new()
	tm.mesh = _trunk_mesh
	tm.material_override = mat(Color(0.2, 0.13, 0.08))
	tm.position = Vector3(0, 1.5, 0)
	body.add_child(tm)
	var cs := CollisionShape3D.new()
	cs.shape = _trunk_shape
	cs.position = Vector3(0, 1.5, 0)
	body.add_child(cs)
	var lm := MeshInstance3D.new()
	lm.mesh = _leaf_mesh
	lm.material_override = mat(Color(0.07, 0.17, 0.09))
	lm.position = Vector3(0, 4.6, 0)
	body.add_child(lm)
	add_child(body)

func build() -> void:
	_rng.seed = 1337
	_trunk_mesh = CylinderMesh.new()
	_trunk_mesh.top_radius = 0.22
	_trunk_mesh.bottom_radius = 0.3
	_trunk_mesh.height = 3.0
	_trunk_mesh.radial_segments = 6
	_leaf_mesh = CylinderMesh.new()
	_leaf_mesh.top_radius = 0.0
	_leaf_mesh.bottom_radius = 1.7
	_leaf_mesh.height = 4.0
	_leaf_mesh.radial_segments = 7
	_trunk_shape = CylinderShape3D.new()
	_trunk_shape.radius = 0.3
	_trunk_shape.height = 3.0

	# ground + boundaries
	box(self, Vector3(0, -0.5, 0), Vector3(170, 1, 170), Color(0.12, 0.13, 0.11))
	_invisible_wall(Vector3(0, 5, -80), Vector3(170, 10, 1))
	_invisible_wall(Vector3(0, 5, 80), Vector3(170, 10, 1))
	_invisible_wall(Vector3(-80, 5, 0), Vector3(1, 10, 170))
	_invisible_wall(Vector3(80, 5, 0), Vector3(1, 10, 170))

	# roads
	var road := Color(0.08, 0.08, 0.09)
	var line := Color(0.5, 0.45, 0.2)
	box(self, Vector3(0, 0.02, 0), Vector3(160, 0.04, 10), road, false)
	box(self, Vector3(0, 0.02, 16), Vector3(10, 0.04, 128), road, false)
	for i in range(-18, 19):
		if absf(i * 4.0) > 6.0:
			box(self, Vector3(i * 4.0, 0.05, 0), Vector3(2.0, 0.02, 0.2), line, false)
	for i in range(-11, 38):
		if absf(i * 4.0) > 6.0:
			box(self, Vector3(0, 0.05, i * 4.0), Vector3(0.2, 0.02, 2.0), line, false)

	# north side (front faces +z)
	building(Vector3(-30, 0, -16), Vector3(24, 8, 18), Color(0.55, 0.57, 0.58), "مستشفى")
	building(Vector3(-58, 0, -13), Vector3(16, 6, 12), Color(0.4, 0.45, 0.42), "مستودع طبي")
	building(Vector3(22, 0, -14), Vector3(14, 10, 12), Color(0.45, 0.35, 0.3), "")
	building(Vector3(42, 0, -14), Vector3(14, 14, 12), Color(0.38, 0.38, 0.42), "")
	# south side (rotated so the front faces -z)
	building(Vector3(-28, 0, 15), Vector3(22, 5, 14), Color(0.5, 0.42, 0.3), "سوبر ماركت", PI)
	building(Vector3(28, 0, 15), Vector3(18, 6, 12), Color(0.25, 0.3, 0.45), "مركز الشرطة", PI)
	building(Vector3(50, 0, 16), Vector3(12, 12, 10), Color(0.42, 0.34, 0.34), "", PI)
	building(Vector3(-62, 0, 16), Vector3(10, 4, 7), Color(0.55, 0.5, 0.3), "محطة وقود", PI)

	# gas station canopy + pumps
	box(self, Vector3(-62, 4.6, 9.5), Vector3(14, 0.4, 6), Color(0.6, 0.15, 0.12))
	for px in [-68.5, -55.5]:
		for pz in [7.0, 12.0]:
			box(self, Vector3(px, 2.3, pz), Vector3(0.5, 4.6, 0.5), Color(0.5, 0.5, 0.5))
	for px in [-65.0, -59.0]:
		box(self, Vector3(px, 0.7, 9.5), Vector3(0.8, 1.4, 0.6), Color(0.7, 0.2, 0.15))

	# military base (north)
	var fc := Color(0.3, 0.3, 0.32)
	fence(Vector3(-12, 0, -48), 16.0, true)
	fence(Vector3(12, 0, -48), 16.0, true)
	fence(Vector3(0, 0, -76), 40.0, true)
	fence(Vector3(-20, 0, -62), 28.0, false)
	fence(Vector3(20, 0, -62), 28.0, false)
	building(Vector3(-10, 0, -62), Vector3(12, 5, 9), Color(0.25, 0.3, 0.22), "")
	building(Vector3(10, 0, -62), Vector3(12, 5, 9), Color(0.25, 0.3, 0.22), "")
	_label(self, "قاعدة عسكرية", Vector3(0, 5.5, -48))

	# wrecked cars and barricades
	var cars := [
		[Vector3(-14, 0, -1.8), 0.3], [Vector3(12, 0, 2.0), PI - 0.2], [Vector3(-40, 0, 1.5), 0.1],
		[Vector3(2, 0, -20), PI / 2.0 + 0.2], [Vector3(-2, 0, 25), 1.3], [Vector3(3, 0, 45), 1.6],
		[Vector3(35, 0, -2), -0.15], [Vector3(-55, 0, -2), 0.2], [Vector3(0, 0, -35), 1.2],
		[Vector3(-1, 0, 60), 1.5]]
	for c in cars:
		wreck(c[0], c[1])
	for i in range(8):
		var bx := _rng.randf_range(-70.0, 70.0)
		if absf(bx) < 8.0:
			bx += 16.0
		box(self, Vector3(bx, 0.45, _rng.randf_range(-3.5, 3.5)), Vector3(1.2, 0.9, 0.5), Color(0.35, 0.35, 0.33), true, _rng.randf_range(0.0, PI))

	# forest
	var placed := 0
	var tries := 0
	while placed < 70 and tries < 600:
		tries += 1
		var x := _rng.randf_range(-76.0, 76.0)
		var z := _rng.randf_range(-76.0, 76.0)
		var in_east := x > 58.0
		var in_south := z > 34.0
		if not (in_east or in_south):
			continue
		if absf(x) < 8.0 and z > -50.0:
			continue
		tree(Vector3(x, 0, z))
		placed += 1

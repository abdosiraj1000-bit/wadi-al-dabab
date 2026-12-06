class_name Hero
extends Node3D

signal attacked
signal stepped

# A jointed, hand-rigged traveller animated in code (no external assets).

var hips: Node3D
var torso: Node3D
var head: Node3D
var arm_l: Node3D
var arm_r: Node3D
var elbow_l: Node3D
var elbow_r: Node3D
var leg_l: Node3D
var leg_r: Node3D
var knee_l: Node3D
var knee_r: Node3D
var cape: Node3D
var sword: Node3D
var trail: MeshInstance3D

var _phase := 0.0
var _move_amount := 0.0
var _target_move := 0.0
var _attack_t := -1.0
var _t := 0.0
var _last_step := 0.0
var _trail_t := 0.0


func build() -> void:
	var cloth := Mats.lit(Color(0.94, 0.95, 0.98), 0.75)
	var blue := Mats.lit(Color(0.18, 0.32, 0.68), 0.65)
	var dark_blue := Mats.lit(Color(0.10, 0.16, 0.36), 0.7)
	var gold := Mats.lit(Color(0.93, 0.78, 0.40), 0.3, 0.9)
	var skin := Mats.lit(Color(0.86, 0.68, 0.55), 0.75)
	var hair := Mats.lit(Color(0.16, 0.15, 0.22), 0.6)
	var leather := Mats.lit(Color(0.34, 0.24, 0.18), 0.85)
	var steel := Mats.lit(Color(0.82, 0.85, 0.92), 0.25, 0.9)

	scale = Vector3(1.2, 1.2, 1.2)
	hips = Node3D.new()
	hips.position = Vector3(0, 0.92, 0)
	add_child(hips)
	Mats.box(hips, Vector3(0.34, 0.2, 0.24), dark_blue, Vector3.ZERO)
	Mats.box(hips, Vector3(0.36, 0.07, 0.26), gold, Vector3(0, 0.1, 0))
	Mats.cyl(hips, 0.19, 0.34, 0.46, dark_blue, Vector3(0, -0.26, 0), Vector3.ZERO, 12)
	Mats.cyl(hips, 0.34, 0.35, 0.05, gold, Vector3(0, -0.49, 0), Vector3.ZERO, 12)

	torso = Node3D.new()
	torso.position = Vector3(0, 0.12, 0)
	hips.add_child(torso)
	Mats.box(torso, Vector3(0.38, 0.3, 0.24), cloth, Vector3(0, 0.26, 0))
	Mats.box(torso, Vector3(0.3, 0.18, 0.22), blue, Vector3(0, 0.06, 0))
	Mats.cyl(torso, 0.2, 0.3, 0.34, dark_blue, Vector3(0, -0.12, 0), Vector3.ZERO, 12)
	Mats.cyl(torso, 0.3, 0.32, 0.05, gold, Vector3(0, -0.28, 0), Vector3.ZERO, 12)
	Mats.box(torso, Vector3(0.2, 0.2, 0.05), blue, Vector3(0, 0.24, -0.14))
	Mats.box(torso, Vector3(0.09, 0.09, 0.06), gold, Vector3(0, 0.26, -0.16))
	Mats.box(torso, Vector3(0.44, 0.08, 0.27), gold, Vector3(0, 0.02, 0))
	Mats.box(torso, Vector3(0.3, 0.07, 0.24), blue, Vector3(0, 0.44, 0))
	Mats.box(torso, Vector3(0.13, 0.46, 0.05), blue, Vector3(-0.18, -0.22, -0.09), Vector3(8, 0, 7))
	Mats.box(torso, Vector3(0.13, 0.46, 0.05), blue, Vector3(0.18, -0.22, -0.09), Vector3(8, 0, -7))
	Mats.sphere(torso, 0.12, gold, Vector3(-0.23, 0.4, 0), Vector3(1.1, 0.8, 1.1), 10, 5)
	Mats.sphere(torso, 0.12, gold, Vector3(0.23, 0.4, 0), Vector3(1.1, 0.8, 1.1), 10, 5)
	Mats.box(torso, Vector3(0.08, 0.42, 0.02), blue, Vector3(-0.1, 0.22, -0.14), Vector3(0, 0, 18))

	head = Node3D.new()
	head.position = Vector3(0, 0.46, 0)
	torso.add_child(head)
	Mats.cyl(head, 0.055, 0.065, 0.09, skin, Vector3(0, 0.02, 0), Vector3.ZERO, 8)
	Mats.sphere(head, 0.16, skin, Vector3(0, 0.17, 0), Vector3(1.0, 1.1, 1.0), 16, 10)
	Mats.sphere(head, 0.178, hair, Vector3(0, 0.21, 0.02), Vector3(1.05, 0.95, 1.05), 16, 10)
	Mats.box(head, Vector3(0.33, 0.11, 0.12), hair, Vector3(0, 0.29, -0.1))
	Mats.cone(head, 0.06, 0.22, hair, Vector3(-0.1, 0.33, -0.09), Vector3(-24, 0, 18))
	Mats.cone(head, 0.055, 0.2, hair, Vector3(0.02, 0.35, -0.1), Vector3(-18, 0, -6))
	Mats.cone(head, 0.05, 0.18, hair, Vector3(0.12, 0.33, -0.08), Vector3(-26, 0, -22))
	Mats.cyl(head, 0.05, 0.09, 0.34, hair, Vector3(0, 0.13, 0.17), Vector3(18, 0, 0), 8)
	Mats.sphere(head, 0.018, Mats.lit(Color(0.12, 0.16, 0.28), 0.3), Vector3(-0.05, 0.17, -0.13), Vector3.ONE, 6, 3)
	Mats.sphere(head, 0.018, Mats.lit(Color(0.12, 0.16, 0.28), 0.3), Vector3(0.05, 0.17, -0.13), Vector3.ONE, 6, 3)
	var circlet := TorusMesh.new()
	circlet.inner_radius = 0.13
	circlet.outer_radius = 0.155
	circlet.rings = 20
	circlet.ring_segments = 5
	Mats.add(head, circlet, gold, Vector3(0, 0.26, 0), Vector3(90, 0, 0))

	arm_l = _make_arm(torso, Vector3(-0.25, 0.38, 0), cloth, blue, skin, false)
	arm_r = _make_arm(torso, Vector3(0.25, 0.38, 0), cloth, blue, skin, true)

	leg_l = _make_leg(hips, Vector3(-0.11, -0.1, 0), blue, leather)
	leg_r = _make_leg(hips, Vector3(0.11, -0.1, 0), blue, leather)

	cape = Node3D.new()
	cape.position = Vector3(0, 0.44, 0.19)
	torso.add_child(cape)
	var cape_mat := Mats.lit(Color(0.22, 0.42, 0.78), 0.8)
	cape_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var plane := QuadMesh.new()
	plane.size = Vector2(0.62, 1.0)
	Mats.add(cape, plane, cape_mat, Vector3(0, -0.43, 0.02))

	# sword held in the right hand
	sword = Node3D.new()
	sword.position = Vector3(0, -0.3, 0.02)
	sword.rotation_degrees = Vector3(12, 0, 0)
	elbow_r.add_child(sword)
	Mats.cyl(sword, 0.022, 0.022, 0.16, leather, Vector3(0, -0.02, 0), Vector3.ZERO, 6)
	Mats.box(sword, Vector3(0.17, 0.035, 0.04), gold, Vector3(0, 0.07, 0))
	Mats.box(sword, Vector3(0.05, 0.62, 0.014), steel, Vector3(0, -0.34, 0))
	Mats.box(sword, Vector3(0.05, 0.08, 0.015), Mats.glow(Color(0.6, 0.85, 1.0), 1.2), Vector3(0, -0.66, 0))

	trail = MeshInstance3D.new()
	var trail_mesh := QuadMesh.new()
	trail_mesh.size = Vector2(1.5, 0.55)
	trail.mesh = trail_mesh
	var tm := StandardMaterial3D.new()
	tm.albedo_color = Color(0.65, 0.85, 1.0, 0.5)
	tm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	tm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	tm.cull_mode = BaseMaterial3D.CULL_DISABLED
	trail.material_override = tm
	trail.position = Vector3(0.3, 1.0, -0.55)
	trail.rotation_degrees = Vector3(20, -30, 25)
	trail.visible = false
	add_child(trail)


func _make_arm(parent: Node3D, pos: Vector3, cloth: Material, accent: Material,
		skin: Material, right: bool) -> Node3D:
	var shoulder := Node3D.new()
	shoulder.position = pos
	parent.add_child(shoulder)
	Mats.cyl(shoulder, 0.062, 0.075, 0.28, cloth, Vector3(0, -0.14, 0), Vector3.ZERO, 10)
	Mats.box(shoulder, Vector3(0.13, 0.08, 0.13), accent, Vector3(0, -0.02, 0))
	var elbow := Node3D.new()
	elbow.position = Vector3(0, -0.28, 0)
	shoulder.add_child(elbow)
	Mats.cyl(elbow, 0.05, 0.062, 0.26, cloth, Vector3(0, -0.13, 0), Vector3.ZERO, 10)
	Mats.sphere(elbow, 0.055, skin, Vector3(0, -0.29, 0), Vector3.ONE, 8, 4)
	if right:
		elbow_r = elbow
	else:
		elbow_l = elbow
	return shoulder


func _make_leg(parent: Node3D, pos: Vector3, cloth: Material, boot: Material) -> Node3D:
	var hip := Node3D.new()
	hip.position = pos
	parent.add_child(hip)
	Mats.cyl(hip, 0.085, 0.1, 0.36, cloth, Vector3(0, -0.18, 0), Vector3.ZERO, 10)
	var knee := Node3D.new()
	knee.position = Vector3(0, -0.36, 0)
	hip.add_child(knee)
	Mats.cyl(knee, 0.065, 0.085, 0.34, cloth, Vector3(0, -0.17, 0), Vector3.ZERO, 10)
	Mats.box(knee, Vector3(0.13, 0.12, 0.24), boot, Vector3(0, -0.38, -0.04))
	if pos.x < 0:
		knee_l = knee
	else:
		knee_r = knee
	return hip


func set_move(dir: Vector3, speed: float) -> void:
	_target_move = clampf(speed / 4.0, 0.0, 2.0)
	if dir.length() > 0.05:
		var target_yaw := atan2(dir.x, dir.z)
		rotation.y = lerp_angle(rotation.y, target_yaw, 0.18)


func attack() -> void:
	if _attack_t >= 0.0:
		return
	_attack_t = 0.0
	_trail_t = 0.0
	attacked.emit()


func is_attacking() -> bool:
	return _attack_t >= 0.0


func _process(delta: float) -> void:
	_t += delta
	_move_amount = lerpf(_move_amount, _target_move, delta * 8.0)
	var m := clampf(_move_amount, 0.0, 2.0)
	_phase += delta * (5.0 + 3.0 * m) * m
	var s := sin(_phase)
	var c := cos(_phase)

	# legs
	leg_l.rotation.x = s * 0.55 * m
	leg_r.rotation.x = -s * 0.55 * m
	knee_l.rotation.x = maxf(0.0, -s) * 0.9 * m
	knee_r.rotation.x = maxf(0.0, s) * 0.9 * m

	# arms counter-swing, with a light idle sway
	arm_l.rotation.x = -s * 0.5 * m + sin(_t * 1.4) * 0.05
	arm_r.rotation.x = s * 0.5 * m + sin(_t * 1.4 + 1.0) * 0.05
	arm_l.rotation.z = 0.08 + m * 0.05
	arm_r.rotation.z = -0.08 - m * 0.05
	elbow_l.rotation.x = -0.25 - maxf(0.0, s) * 0.4 * m
	elbow_r.rotation.x = -0.3 - maxf(0.0, -s) * 0.4 * m

	# body bob and lean
	hips.position.y = 0.92 + absf(c) * 0.045 * m + sin(_t * 1.8) * 0.008
	torso.rotation.x = m * 0.1
	torso.rotation.z = sin(_phase) * 0.04 * m
	head.rotation.x = -m * 0.06 + sin(_t * 0.9) * 0.02
	cape.rotation.x = -0.25 - m * 0.35 + sin(_t * 2.2) * 0.06

	# footsteps
	if m > 0.2 and absf(s) > 0.92 and _t - _last_step > 0.18:
		_last_step = _t
		stepped.emit()

	if _attack_t >= 0.0:
		_attack_t += delta
		var a := _attack_t
		if a < 0.16:
			var k := a / 0.16
			arm_r.rotation.x = lerpf(0.0, 1.7, k)
			arm_r.rotation.z = lerpf(-0.08, -0.9, k)
			torso.rotation.y = lerpf(0.0, 0.35, k)
		elif a < 0.34:
			var k2 := (a - 0.16) / 0.18
			arm_r.rotation.x = lerpf(1.7, -1.9, k2)
			arm_r.rotation.z = lerpf(-0.9, 0.2, k2)
			torso.rotation.y = lerpf(0.35, -0.45, k2)
			elbow_r.rotation.x = -0.1
			trail.visible = k2 > 0.25 and k2 < 0.85
		else:
			var k3 := clampf((a - 0.34) / 0.2, 0.0, 1.0)
			arm_r.rotation.x = lerpf(-1.9, 0.0, k3)
			arm_r.rotation.z = lerpf(0.2, -0.08, k3)
			torso.rotation.y = lerpf(-0.45, 0.0, k3)
			trail.visible = false
		if a >= 0.55:
			_attack_t = -1.0
			trail.visible = false
			torso.rotation.y = 0.0

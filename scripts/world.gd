class_name World
extends Node3D

# The island of Wadi al-Dabab: a bright stone sanctuary on a floating rock.

var motes: Array[Node3D] = []
var wisps: Array[Node3D] = []
var guardian: Node3D
var guardian_light: OmniLight3D
var tree_canopy: Array[MeshInstance3D] = []
var canopy_mat: StandardMaterial3D
var mote_container: Node3D
var petal_particles: CPUParticles3D
var env: Environment
var sun: DirectionalLight3D
var lake_mat: StandardMaterial3D
var sky_mat: ProceduralSkyMaterial
var ambience: Array[MeshInstance3D] = []
var rng := RandomNumberGenerator.new()

var _t: float = 0.0


func build() -> void:
	rng.seed = 20261206
	_build_sky_and_light()
	_build_island()
	_build_plaza()
	_build_braziers()
	_build_columns()
	_build_tree()
	_build_lake()
	_build_dressing()
	_build_clouds_and_distance()
	_build_guardian()
	mote_container = Node3D.new()
	mote_container.name = "Motes"
	add_child(mote_container)


# ---------------------------------------------------------------- environment
func _build_sky_and_light() -> void:
	sky_mat = ProceduralSkyMaterial.new()
	sky_mat.sky_top_color = Color(0.06, 0.26, 0.66)
	sky_mat.sky_horizon_color = Color(0.82, 0.91, 1.0)
	sky_mat.sky_curve = 0.3
	sky_mat.ground_horizon_color = Color(0.70, 0.80, 0.76)
	sky_mat.ground_bottom_color = Color(0.18, 0.28, 0.24)
	sky_mat.sun_angle_max = 24.0
	sky_mat.sun_curve = 0.08
	var sky := Sky.new()
	sky.sky_material = sky_mat

	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_sky_contribution = 0.55
	env.ambient_light_energy = 0.45
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.14
	env.adjustment_contrast = 1.16
	env.adjustment_brightness = 0.98
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.tonemap_white = 4.5
	env.fog_enabled = true
	env.fog_light_color = Color(0.80, 0.89, 0.98)
	env.fog_density = 0.0032
	env.fog_sky_affect = 0.25
	env.fog_sun_scatter = 0.18
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_bloom = 0.12
	env.glow_hdr_threshold = 1.15
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48.0, -38.0, 0.0)
	sun.light_color = Color(1.0, 0.93, 0.80)
	sun.light_energy = 1.45
	sun.shadow_enabled = true
	sun.shadow_blur = 1.6
	sun.directional_shadow_max_distance = 70.0
	add_child(sun)


# -------------------------------------------------------------------- island
func _build_island() -> void:
	var grass := Mats.lit(Color(0.30, 0.50, 0.23), 0.95)
	var grass_dark := Mats.lit(Color(0.20, 0.36, 0.18), 0.95)
	var rock := Mats.lit(Color(0.37, 0.35, 0.34), 0.95)
	var rock_deep := Mats.lit(Color(0.29, 0.28, 0.30), 0.95)

	Mats.cyl(self, 40.0, 40.0, 6.0, grass, Vector3(0, -3.0, 0), Vector3.ZERO, 64)
	Mats.cyl(self, 40.1, 33.0, 20.0, rock, Vector3(0, -16.0, 0), Vector3.ZERO, 64)
	Mats.cyl(self, 33.0, 9.0, 30.0, rock_deep, Vector3(0, -41.0, 0), Vector3.ZERO, 32)

	# soft rolling hills around the rim
	var hills := [
		Vector3(30, 0, -6), Vector3(-27, 0, 12), Vector3(18, 0, 30),
		Vector3(-32, 0, -18), Vector3(6, 0, -33), Vector3(-12, 0, 33),
	]
	for h in hills:
		Mats.sphere(self, 8.0, grass_dark, Vector3(h.x, -2.6, h.z), Vector3(1.0, 0.42, 1.0), 20, 10)
	for h in hills:
		Mats.sphere(self, 5.0, grass, Vector3(h.x * 0.85, -1.4, h.z * 0.85), Vector3(1.0, 0.3, 1.0), 16, 8)

	# scattered boulders at the rim
	for i in 14:
		var a := rng.randf() * TAU
		var r := 33.0 + rng.randf() * 6.0
		var s := 0.7 + rng.randf() * 1.6
		Mats.sphere(self, s, rock, Vector3(cos(a) * r, s * 0.35, sin(a) * r),
			Vector3(1.0, 0.7, 1.0), 10, 6)


func _build_plaza() -> void:
	var marble := Mats.lit(Color(0.88, 0.86, 0.81), 0.55, 0.04)
	var marble_warm := Mats.lit(Color(0.83, 0.79, 0.71), 0.6)
	var gold := Mats.lit(Color(0.92, 0.78, 0.42), 0.28, 0.85)

	Mats.cyl(self, 13.0, 13.4, 0.6, marble_warm, Vector3(0, 0.3, 0), Vector3.ZERO, 64)
	Mats.cyl(self, 12.4, 12.4, 0.62, marble, Vector3(0, 0.36, 0), Vector3.ZERO, 64)
	var ring := TorusMesh.new()
	ring.inner_radius = 12.0
	ring.outer_radius = 12.6
	ring.rings = 64
	ring.ring_segments = 8
	Mats.add(self, ring, gold, Vector3(0, 0.68, 0))
	var ring2 := TorusMesh.new()
	ring2.inner_radius = 7.4
	ring2.outer_radius = 7.7
	ring2.rings = 48
	ring2.ring_segments = 6
	Mats.add(self, ring2, gold, Vector3(0, 0.68, 0))

	# concentric inlay rings so the floor is not one flat white sheet
	var tone_a := Mats.lit(Color(0.80, 0.78, 0.72), 0.6)
	var tone_b := Mats.lit(Color(0.90, 0.88, 0.83), 0.5)
	Mats.cyl(self, 9.2, 9.2, 0.05, tone_a, Vector3(0, 0.68, 0), Vector3.ZERO, 48)
	Mats.cyl(self, 6.2, 6.2, 0.06, tone_b, Vector3(0, 0.69, 0), Vector3.ZERO, 40)
	Mats.cyl(self, 3.2, 3.2, 0.07, tone_a, Vector3(0, 0.70, 0), Vector3.ZERO, 32)

	# south steps up to the plaza
	for i in 3:
		Mats.box(self, Vector3(9.0 - i * 1.6, 0.22, 1.4), marble_warm,
			Vector3(0, 0.11 + i * 0.2, 15.4 - i * 1.3))


func _build_columns() -> void:
	var marble := Mats.lit(Color(0.90, 0.89, 0.85), 0.5, 0.04)
	var gold := Mats.lit(Color(0.92, 0.78, 0.42), 0.3, 0.85)
	for i in 12:
		var a := TAU * float(i) / 12.0 - PI * 0.5
		if i == 6:
			continue  # gap: the south entrance
		var broken := (i == 2 or i == 9)
		var h := 3.4 if broken else 7.4
		var pos := Vector3(cos(a) * 16.0, 0.6, sin(a) * 16.0)
		Mats.box(self, Vector3(2.0, 0.5, 2.0), marble, pos + Vector3(0, 0.25, 0), Vector3(0, -rad_to_deg(a), 0))
		Mats.cyl(self, 0.52, 0.64, h, marble, pos + Vector3(0, 0.5 + h * 0.5, 0), Vector3.ZERO, 16)
		if not broken:
			Mats.box(self, Vector3(1.9, 0.55, 1.9), marble, pos + Vector3(0, 0.5 + h + 0.27, 0))
			if i % 3 == 1:
				var bmat := StandardMaterial3D.new()
				bmat.albedo_color = Color(0.62, 0.16, 0.22)
				bmat.cull_mode = BaseMaterial3D.CULL_DISABLED
				bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
				var bplane := QuadMesh.new()
				bplane.size = Vector2(1.15, 3.4)
				Mats.add(self, bplane, bmat, pos + Vector3(0, 5.6, 0), Vector3(0, -rad_to_deg(a), 0))
			var cap := TorusMesh.new()
			cap.inner_radius = 0.55
			cap.outer_radius = 0.95
			cap.rings = 20
			cap.ring_segments = 6
			Mats.add(self, cap, gold, pos + Vector3(0, 0.5 + h + 0.58, 0))
		else:
			Mats.sphere(self, 0.62, marble, pos + Vector3(0, 0.5 + h, 0), Vector3(1.0, 0.35, 1.0), 12, 6)
		# arch linking this column to the next
		if i % 2 == 0 and i != 6:
			var a2 := TAU * float(i + 1) / 12.0 - PI * 0.5
			if i + 1 == 6:
				continue
			var p2 := Vector3(cos(a2) * 16.0, 0.6, sin(a2) * 16.0)
			var mid := (pos + p2) * 0.5
			var chord := pos.distance_to(p2)
			var d := p2 - pos
			var yaw := rad_to_deg(atan2(d.x, d.z)) - 90.0
			Mats.box(self, Vector3(chord + 0.7, 0.64, 1.15), marble, mid + Vector3(0, 8.55, 0),
				Vector3(0, yaw, 0))


func _build_tree() -> void:
	var bark := Mats.lit(Color(0.36, 0.26, 0.20), 0.9)
	canopy_mat = Mats.lit(Color(0.42, 0.72, 0.38), 0.8)
	canopy_mat.emission_enabled = true
	canopy_mat.emission = Color(0.55, 0.85, 0.45)
	canopy_mat.emission_energy_multiplier = 0.15
	var leaf_dark := Mats.lit(Color(0.29, 0.56, 0.32), 0.85)

	var tree := Node3D.new()
	tree.name = "SacredTree"
	tree.position = Vector3(0, 0, -6.0)
	add_child(tree)
	Mats.cyl(tree, 0.5, 1.05, 5.8, bark, Vector3(0, 2.9, 0), Vector3.ZERO, 14)
	for i in 4:
		var a := TAU * float(i) / 4.0 + 0.4
		Mats.cyl(tree, 0.2, 0.5, 2.4, bark,
			Vector3(cos(a) * 0.8, 0.8, sin(a) * 0.8), Vector3(rad_to_deg(0.6), rad_to_deg(a), 0), 10)

	var blobs := [
		[Vector3(0, 7.4, 0), 4.6], [Vector3(3.4, 6.6, 1.4), 3.2],
		[Vector3(-3.1, 6.9, -1.1), 3.3], [Vector3(1.2, 9.0, -2.4), 2.8],
		[Vector3(-1.6, 8.6, 2.6), 2.6], [Vector3(0.4, 10.2, 0.2), 2.2],
	]
	for i in blobs.size():
		var p: Vector3 = blobs[i][0]
		var r: float = blobs[i][1]
		var mat := canopy_mat if i % 2 == 0 else leaf_dark
		tree_canopy.append(Mats.sphere(tree, r, mat, p, Vector3(1.0, 0.82, 1.0), 20, 12))

	# glowing seeds hanging in the canopy
	for i in 10:
		var a := rng.randf() * TAU
		var r := 2.2 + rng.randf() * 3.0
		Mats.sphere(tree, 0.2, Mats.glow(Color(1.0, 0.80, 0.38), 1.8),
			Vector3(cos(a) * r, 5.4 + rng.randf() * 3.2, sin(a) * r), Vector3.ONE, 8, 4)

	var light := OmniLight3D.new()
	light.position = Vector3(0, 6.6, 0)
	light.light_color = Color(1.0, 0.88, 0.62)
	light.light_energy = 1.8
	light.omni_range = 22.0
	tree.add_child(light)

	petal_particles = CPUParticles3D.new()
	petal_particles.amount = 40
	petal_particles.lifetime = 7.0
	petal_particles.emitting = true
	petal_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	petal_particles.emission_sphere_radius = 4.0
	petal_particles.position = Vector3(0, 7.0, 0)
	petal_particles.direction = Vector3(0, -1, 0)
	petal_particles.spread = 40.0
	petal_particles.gravity = Vector3(0, -0.5, 0)
	petal_particles.initial_velocity_min = 0.2
	petal_particles.initial_velocity_max = 0.8
	petal_particles.scale_amount_min = 0.06
	petal_particles.scale_amount_max = 0.14
	petal_particles.color = Color(1.0, 0.9, 0.6, 0.9)
	var pm := SphereMesh.new()
	pm.radius = 0.5
	pm.height = 1.0
	pm.radial_segments = 6
	pm.rings = 3
	petal_particles.mesh = pm
	petal_particles.material_override = Mats.glow(Color(1.0, 0.9, 0.6), 2.5)
	tree.add_child(petal_particles)


func _build_lake() -> void:
	var stone := Mats.lit(Color(0.82, 0.80, 0.76), 0.7)
	lake_mat = StandardMaterial3D.new()
	lake_mat.albedo_color = Color(0.35, 0.62, 0.78, 0.78)
	lake_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	lake_mat.roughness = 0.08
	lake_mat.metallic = 0.25
	lake_mat.emission_enabled = true
	lake_mat.emission = Color(0.25, 0.45, 0.6)
	lake_mat.emission_energy_multiplier = 0.25

	var c := Vector3(25.0, 0.0, 8.0)
	Mats.cyl(self, 9.6, 9.2, 0.5, stone, c + Vector3(0, 0.05, 0), Vector3.ZERO, 40)
	var water := Mats.cyl(self, 8.8, 8.8, 0.35, lake_mat, c + Vector3(0, 0.22, 0), Vector3.ZERO, 40)
	water.name = "Water"
	for i in 10:
		var a := TAU * float(i) / 10.0
		Mats.sphere(self, 0.55 + rng.randf() * 0.5, stone,
			c + Vector3(cos(a) * 9.4, 0.35, sin(a) * 9.4), Vector3(1.0, 0.6, 1.0), 8, 5)


func _build_dressing() -> void:
	# grass clumps
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	var blade := CylinderMesh.new()
	blade.top_radius = 0.0
	blade.bottom_radius = 0.05
	blade.height = 0.34
	blade.radial_segments = 4
	blade.rings = 1
	mm.mesh = blade
	mm.use_colors = true
	var xforms: Array[Transform3D] = []
	while xforms.size() < 2600:
		var a := rng.randf() * TAU
		var r := 13.4 + rng.randf() * 24.0
		var p := Vector3(cos(a) * r, 0.28, sin(a) * r)
		if p.distance_to(Vector3(25.0, 0, 8.0)) < 10.5:
			continue
		var s := 0.7 + rng.randf() * 1.5
		var b := Basis().scaled(Vector3(s, s * (0.7 + rng.randf() * 0.8), s))
		b = b.rotated(Vector3.UP, rng.randf() * TAU)
		xforms.append(Transform3D(b, p))
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
		var tint := 0.78 + rng.randf() * 0.32
		mm.set_instance_color(i, Color(tint * 0.95, tint, tint * 0.75))
	var mmi := MultiMeshInstance3D.new()
	mmi.multimesh = mm
	var gmat := Mats.lit(Color(0.42, 0.64, 0.34), 0.95)
	gmat.vertex_color_use_as_albedo = true
	mmi.material_override = gmat
	mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mmi)

	# flowers
	var flower_colors := [Color(0.98, 0.72, 0.80), Color(1.0, 0.97, 0.92), Color(1.0, 0.85, 0.45)]
	for i in 140:
		var a := rng.randf() * TAU
		var r := 14.0 + rng.randf() * 22.0
		var p := Vector3(cos(a) * r, 0.3 + rng.randf() * 0.25, sin(a) * r)
		if p.distance_to(Vector3(25.0, 0, 8.0)) < 10.5:
			continue
		Mats.sphere(self, 0.1 + rng.randf() * 0.07, Mats.lit(flower_colors[i % 3], 0.8), p,
			Vector3(1.0, 0.7, 1.0), 6, 3)

	# trees on the island
	for i in 7:
		var a := TAU * float(i) / 7.0 + 0.7
		var r := 24.0 + rng.randf() * 8.0
		_make_tree(Vector3(cos(a) * r, 0, sin(a) * r), 0.8 + rng.randf() * 0.5)

	# drifting light motes for atmosphere
	for i in 26:
		var a := rng.randf() * TAU
		var r := 8.0 + rng.randf() * 24.0
		var m := Mats.sphere(self, 0.09, Mats.glow(Color(1.0, 0.95, 0.7), 2.2),
			Vector3(cos(a) * r, 1.0 + rng.randf() * 6.0, sin(a) * r), Vector3.ONE, 6, 3)
		m.set_meta("base_y", m.position.y)
		m.set_meta("phase", rng.randf() * TAU)
		ambience.append(m)


func _make_tree(p: Vector3, s: float) -> void:
	var t := Node3D.new()
	t.position = p
	t.scale = Vector3(s, s, s)
	add_child(t)
	var bark := Mats.lit(Color(0.38, 0.28, 0.22), 0.9)
	var leaf := Mats.lit(Color(0.34, 0.62, 0.36), 0.85)
	var leaf2 := Mats.lit(Color(0.46, 0.74, 0.42), 0.8)
	Mats.cyl(t, 0.22, 0.42, 3.6, bark, Vector3(0, 1.8, 0), Vector3.ZERO, 8)
	Mats.sphere(t, 2.0, leaf, Vector3(0, 4.2, 0), Vector3(1.0, 0.85, 1.0), 16, 8)
	Mats.sphere(t, 1.4, leaf2, Vector3(0.9, 5.0, 0.4), Vector3.ONE, 12, 6)
	Mats.sphere(t, 1.2, leaf2, Vector3(-0.8, 4.8, -0.5), Vector3.ONE, 12, 6)


func _build_clouds_and_distance() -> void:
	var cloud_mat := Mats.soft(Color(1.0, 1.0, 1.0), 0.92)
	var spots := [
		Vector3(-38, 26, -62), Vector3(30, 21, -78), Vector3(66, 30, -20),
		Vector3(-70, 28, -10), Vector3(8, 34, 72), Vector3(-22, 18, -104),
		Vector3(84, 24, -48), Vector3(-96, 22, -34), Vector3(16, 16, -52),
	]
	for s in spots:
		var cluster := Node3D.new()
		cluster.position = s
		add_child(cluster)
		for k in 5:
			var off := Vector3(rng.randf_range(-7, 7), rng.randf_range(-1.5, 1.5), rng.randf_range(-5, 5))
			Mats.sphere(cluster, rng.randf_range(5.5, 10.0), cloud_mat, off,
				Vector3(1.0, 0.5, 1.0), 14, 8)

	# a sun disc and high thin clouds so the sky is not empty
	var sun_quad := QuadMesh.new()
	sun_quad.size = Vector2(150, 150)
	var sun_mat := StandardMaterial3D.new()
	sun_mat.albedo_color = Color(1.0, 0.95, 0.80, 0.55)
	sun_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	sun_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	sun_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	sun_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	var sun_mi := MeshInstance3D.new()
	sun_mi.mesh = sun_quad
	sun_mi.material_override = sun_mat
	sun_mi.position = Vector3(-260, 150, -330)
	sun_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sun_mi)

	for p in [Vector3(-20, 58, -40), Vector3(45, 64, 30), Vector3(-70, 52, 20), Vector3(20, 70, 90)]:
		var high := Node3D.new()
		high.position = p
		add_child(high)
		for k in 4:
			Mats.sphere(high, rng.randf_range(9.0, 15.0), cloud_mat,
				Vector3(rng.randf_range(-12, 12), rng.randf_range(-2, 2), rng.randf_range(-8, 8)),
				Vector3(1.0, 0.28, 1.0), 12, 6)

	# far floating islands
	var rock := Mats.lit(Color(0.42, 0.40, 0.44), 0.95)
	var grass := Mats.lit(Color(0.40, 0.62, 0.40), 0.95)
	var islands := [Vector3(-110, 18, -60), Vector3(120, 26, 40), Vector3(30, 8, -150)]
	for p in islands:
		var isl := Node3D.new()
		isl.position = p
		add_child(isl)
		Mats.cyl(isl, 14.0, 3.0, 16.0, rock, Vector3(0, -6.0, 0), Vector3.ZERO, 20)
		Mats.cyl(isl, 14.4, 14.0, 1.6, grass, Vector3(0, 1.6, 0), Vector3.ZERO, 20)
		Mats.cyl(isl, 0.7, 1.0, 6.0, rock, Vector3(2.0, 5.0, 0), Vector3.ZERO, 8)
		Mats.sphere(isl, 3.2, grass, Vector3(2.0, 8.6, 0), Vector3(1.0, 0.9, 1.0), 12, 6)

	# distant mountains
	var mtn := Mats.lit(Color(0.46, 0.58, 0.72), 1.0)
	for i in 7:
		var a := TAU * float(i) / 7.0 + 0.3
		var r := 250.0 + rng.randf() * 80.0
		Mats.cone(self, 70.0 + rng.randf() * 40.0, 130.0 + rng.randf() * 70.0, mtn,
			Vector3(cos(a) * r, 20.0, sin(a) * r))


func _build_guardian() -> void:
	guardian = Node3D.new()
	guardian.name = "Guardian"
	guardian.position = Vector3(0, 2.9, -1.5)
	guardian.visible = false
	add_child(guardian)

	var robe := StandardMaterial3D.new()
	robe.albedo_color = Color(0.55, 0.82, 0.95, 0.72)
	robe.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	robe.emission_enabled = true
	robe.emission = Color(0.35, 0.65, 0.85)
	robe.emission_energy_multiplier = 0.6
	robe.cull_mode = BaseMaterial3D.CULL_DISABLED
	Mats.cone(guardian, 1.15, 2.4, robe, Vector3(0, 0, 0))
	Mats.sphere(guardian, 0.42, Mats.lit(Color(0.93, 0.95, 0.98), 0.4), Vector3(0, 1.35, 0),
		Vector3(1.0, 1.25, 0.85), 14, 8)
	Mats.sphere(guardian, 0.16, Mats.glow(Color(0.55, 0.95, 1.0), 3.0), Vector3(0, 1.35, -0.3), Vector3.ONE, 10, 5)
	Mats.sphere(guardian, 0.2, Mats.glow(Color(0.6, 0.95, 1.0), 2.5), Vector3(-0.55, 0.55, 0.1), Vector3.ONE, 8, 4)
	Mats.sphere(guardian, 0.2, Mats.glow(Color(0.6, 0.95, 1.0), 2.5), Vector3(0.55, 0.55, 0.1), Vector3.ONE, 8, 4)
	var halo := TorusMesh.new()
	halo.inner_radius = 0.55
	halo.outer_radius = 0.68
	halo.rings = 24
	halo.ring_segments = 6
	Mats.add(guardian, halo, Mats.glow(Color(1.0, 0.85, 0.45), 2.0), Vector3(0, 1.35, 0.45),
		Vector3(90, 0, 0))

	guardian_light = OmniLight3D.new()
	guardian_light.position = Vector3(0, 1.0, 0)
	guardian_light.light_color = Color(0.6, 0.9, 1.0)
	guardian_light.light_energy = 2.2
	guardian_light.omni_range = 12.0
	guardian.add_child(guardian_light)


# ------------------------------------------------------------------ gameplay
func spawn_mote(pos: Vector3) -> Node3D:
	var m := Node3D.new()
	m.position = Vector3(pos.x, 1.2, pos.z)
	mote_container.add_child(m)
	Mats.sphere(m, 0.26, Mats.glow(Color(1.0, 0.9, 0.55), 3.5), Vector3.ZERO, Vector3.ONE, 12, 6)
	Mats.sphere(m, 0.5, Mats.soft(Color(1.0, 0.95, 0.7), 0.28), Vector3.ZERO, Vector3.ONE, 12, 6)
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.9, 0.6)
	l.light_energy = 1.4
	l.omni_range = 5.0
	m.add_child(l)
	m.set_meta("phase", rng.randf() * TAU)
	motes.append(m)
	return m


func spawn_wisp(pos: Vector3) -> Node3D:
	var w := Node3D.new()
	w.position = Vector3(pos.x, 1.6, pos.z)
	add_child(w)
	var core := Mats.sphere(w, 0.42, Mats.glow(Color(0.52, 0.40, 0.85), 3.2), Vector3.ZERO, Vector3.ONE, 12, 6)
	var aura := Mats.sphere(w, 1.0, Mats.soft(Color(0.38, 0.28, 0.62), 0.42), Vector3.ZERO, Vector3.ONE, 12, 6)
	var ring := TorusMesh.new()
	ring.inner_radius = 0.62
	ring.outer_radius = 0.78
	ring.rings = 20
	ring.ring_segments = 6
	Mats.add(w, ring, Mats.glow(Color(0.75, 0.62, 1.0), 2.0), Vector3(0, 0.2, 0), Vector3(78, 0, 0))
	Mats.sphere(w, 0.12, Mats.glow(Color(0.95, 0.85, 1.0), 3.0), Vector3(0.22, 0.18, -0.25), Vector3.ONE, 8, 4)
	Mats.sphere(w, 0.12, Mats.glow(Color(0.95, 0.85, 1.0), 3.0), Vector3(-0.22, 0.18, -0.25), Vector3.ONE, 8, 4)
	var l := OmniLight3D.new()
	l.light_color = Color(0.65, 0.55, 0.95)
	l.light_energy = 1.2
	l.omni_range = 6.0
	w.add_child(l)
	w.set_meta("hp", 2)
	w.set_meta("phase", rng.randf() * TAU)
	w.set_meta("core", core)
	w.set_meta("aura", aura)
	wisps.append(w)
	return w


func update_wisps(delta: float, hero_pos: Vector3) -> void:
	for w in wisps:
		if not is_instance_valid(w):
			continue
		var phase: float = w.get_meta("phase", 0.0)
		w.set_meta("phase", phase + delta)
		var to_hero := hero_pos - w.position
		to_hero.y = 0.0
		var dist := to_hero.length()
		if dist > 2.2 and dist < 16.0:
			w.position += to_hero.normalized() * delta * 1.5
		w.position.y = 1.55 + sin(phase * 1.6) * 0.25
		w.rotation.y += delta * 0.6
		w.rotation.z = sin(phase * 0.9) * 0.12


func damage_wisp(w: Node3D) -> bool:
	if not is_instance_valid(w):
		return true
	var hp: int = int(w.get_meta("hp", 1)) - 1
	w.set_meta("hp", hp)
	var core: MeshInstance3D = w.get_meta("core")
	if hp <= 0:
		wisps.erase(w)
		w.queue_free()
		return true
	if core != null:
		var tw := create_tween()
		tw.tween_property(w, "scale", Vector3(0.7, 0.7, 0.7), 0.06)
		tw.tween_property(w, "scale", Vector3.ONE, 0.12)
		core.scale = Vector3(1.4, 1.4, 1.4)
	return false


func collect_mote(m: Node3D) -> void:
	if not is_instance_valid(m):
		return
	motes.erase(m)
	m.queue_free()


func guardian_show() -> void:
	guardian.visible = true
	guardian.scale = Vector3(0.25, 0.25, 0.25)
	var tw := create_tween()
	tw.tween_property(guardian, "scale", Vector3(1.45, 1.45, 1.45), 0.9).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


func bloom_tree(on: bool) -> void:
	if canopy_mat == null:
		return
	canopy_mat.emission_energy_multiplier = 1.6 if on else 0.15
	canopy_mat.emission = Color(1.0, 0.85, 0.5) if on else Color(0.55, 0.85, 0.45)
	canopy_mat.albedo_color = Color(0.62, 0.86, 0.52) if on else Color(0.42, 0.72, 0.38)
	if petal_particles != null:
		petal_particles.amount = 110 if on else 40


func set_mood(mood: int) -> void:
	match mood:
		0:  # bright open day
			sky_mat.sky_top_color = Color(0.10, 0.38, 0.78)
			sky_mat.sky_horizon_color = Color(0.88, 0.95, 1.0)
			sky_mat.ground_horizon_color = Color(0.74, 0.84, 0.80)
			env.fog_light_color = Color(0.84, 0.92, 1.0)
			env.fog_density = 0.0028
			env.ambient_light_energy = 0.55
			sun.light_color = Color(1.0, 0.97, 0.90)
			sun.light_energy = 1.7
			guardian_light.light_color = Color(0.6, 0.9, 1.0)
		1:  # deep twilight
			sky_mat.sky_top_color = Color(0.13, 0.09, 0.34)
			sky_mat.sky_horizon_color = Color(0.72, 0.52, 0.82)
			sky_mat.ground_horizon_color = Color(0.35, 0.26, 0.48)
			env.fog_light_color = Color(0.52, 0.40, 0.72)
			env.fog_density = 0.013
			env.ambient_light_energy = 0.35
			sun.light_color = Color(0.86, 0.72, 1.0)
			sun.light_energy = 0.75
			guardian_light.light_color = Color(0.9, 0.55, 1.0)
		2:  # golden dawn
			sky_mat.sky_top_color = Color(0.26, 0.46, 0.82)
			sky_mat.sky_horizon_color = Color(1.0, 0.86, 0.62)
			sky_mat.ground_horizon_color = Color(0.96, 0.80, 0.60)
			env.fog_light_color = Color(1.0, 0.88, 0.68)
			env.fog_density = 0.0032
			env.ambient_light_energy = 0.8
			sun.light_color = Color(1.0, 0.82, 0.56)
			sun.light_energy = 2.0
			guardian_light.light_color = Color(1.0, 0.88, 0.60)
		3:  # cold empty grey
			sky_mat.sky_top_color = Color(0.42, 0.48, 0.56)
			sky_mat.sky_horizon_color = Color(0.78, 0.82, 0.86)
			sky_mat.ground_horizon_color = Color(0.62, 0.64, 0.66)
			env.fog_light_color = Color(0.70, 0.74, 0.78)
			env.fog_density = 0.008
			env.ambient_light_energy = 0.5
			sun.light_color = Color(0.86, 0.88, 0.92)
			sun.light_energy = 0.9
			guardian_light.light_color = Color(0.75, 0.80, 0.85)


func _process(delta: float) -> void:
	_t += delta
	if guardian != null and guardian.visible:
		guardian.position.y = 2.9 + sin(_t * 1.3) * 0.2
		guardian.rotation.y = sin(_t * 0.5) * 0.25
	for m in motes:
		if is_instance_valid(m):
			var p: float = m.get_meta("phase", 0.0)
			m.position.y = 1.2 + sin(_t * 2.0 + p) * 0.18
			m.rotation.y += delta * 1.5
	for a in ambience:
		if is_instance_valid(a):
			var p2: float = a.get_meta("phase", 0.0)
			a.position.y = float(a.get_meta("base_y", 1.0)) + sin(_t * 0.8 + p2) * 0.35
	if lake_mat != null:
		lake_mat.roughness = 0.08 + sin(_t * 0.7) * 0.02


func _build_braziers() -> void:
	var stone := Mats.lit(Color(0.86, 0.84, 0.79), 0.6)
	for x in [-5.4, 5.4]:
		var p := Vector3(x, 0.0, 13.2)
		Mats.cyl(self, 0.5, 0.72, 1.1, stone, p + Vector3(0, 0.55, 0), Vector3.ZERO, 12)
		Mats.sphere(self, 0.32, Mats.glow(Color(1.0, 0.62, 0.25), 3.0), p + Vector3(0, 1.2, 0),
			Vector3(1.0, 1.6, 1.0), 10, 6)
		var l := OmniLight3D.new()
		l.position = p + Vector3(0, 1.7, 0)
		l.light_color = Color(1.0, 0.68, 0.36)
		l.light_energy = 1.6
		l.omni_range = 10.0
		add_child(l)
		var cp := CPUParticles3D.new()
		cp.amount = 12
		cp.lifetime = 1.1
		cp.emitting = true
		cp.position = p + Vector3(0, 1.3, 0)
		cp.direction = Vector3(0, 1, 0)
		cp.spread = 22.0
		cp.gravity = Vector3(0, 1.6, 0)
		cp.initial_velocity_min = 0.35
		cp.initial_velocity_max = 0.9
		cp.scale_amount_min = 0.05
		cp.scale_amount_max = 0.11
		var m := SphereMesh.new()
		m.radius = 0.5
		m.height = 1.0
		m.radial_segments = 6
		m.rings = 3
		cp.mesh = m
		cp.material_override = Mats.glow(Color(1.0, 0.7, 0.3), 3.0)
		add_child(cp)

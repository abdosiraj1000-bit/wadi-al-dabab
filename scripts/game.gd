extends Node3D

# Wadi al-Dabab: one small island, one quest, four endings.

var world: World
var hero: Hero
var cam: Camera3D
var hud: HUD
var sfx: Sfx

var state := "title"
var motes_collected := 0
const TOTAL_MOTES := 3
var wisps_left := 3
var guardian_awake := false
var cam_pos := Vector3.ZERO
var cam_look := Vector3.ZERO
var near_guardian := false
var shots_mode := false
var _busy := false


func _ready() -> void:
	world = World.new()
	world.name = "World"
	add_child(world)
	world.build()

	hero = Hero.new()
	hero.name = "Hero"
	hero.position = Vector3(0, 0, 18)
	hero.rotation.y = PI
	add_child(hero)
	hero.build()
	hero.attacked.connect(_on_hero_attacked)
	hero.stepped.connect(_on_step)

	cam = Camera3D.new()
	cam.fov = 58.0
	cam.near = 0.1
	cam.far = 700.0
	add_child(cam)
	cam_pos = hero.position + Vector3(0, 2.95, 5.0)
	cam_look = hero.position + Vector3(0, 1.45, 0)
	cam.global_position = cam_pos
	cam.look_at(cam_look, Vector3.UP)

	hud = HUD.new()
	hud.name = "HUD"
	add_child(hud)
	hud.build()
	hud.start_pressed.connect(_start_quest)
	hud.attack_pressed.connect(_on_attack)
	hud.interact_pressed.connect(_on_interact)
	hud.restart_pressed.connect(_restart)
	hud.mute_toggled.connect(_toggle_mute)
	hud.set_objective("اقترب من أرواح الضباب")
	hud.set_motes(0, TOTAL_MOTES)
	hud.show_title()

	sfx = Sfx.new()
	add_child(sfx)
	sfx.build()

	_spawn_wisps()
	var dbg := _debug_param()
	if dbg != "":
		_debug_jump(dbg)
	if "--shots" in OS.get_cmdline_user_args():
		shots_mode = true
		_capture_sequence()


func _spawn_wisps() -> void:
	var spots := [Vector3(-9.0, 0, 4.0), Vector3(9.5, 0, 1.0), Vector3(0.0, 0, -9.5)]
	for p in spots:
		world.spawn_wisp(p)


# ------------------------------------------------------------------- running
func _process(delta: float) -> void:
	if state == "play" and not hud.is_modal() and not _busy:
		var mv := hud.move_vector()
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
			mv.x -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
			mv.x += 1.0
		if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
			mv.y -= 1.0
		if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
			mv.y += 1.0
		if mv.length() > 1.0:
			mv = mv.normalized()
		var dir := Vector3(mv.x, 0, mv.y)
		var speed := dir.length() * 4.6
		if dir.length() > 0.05:
			hero.position += dir * 4.6 * delta
			var r := Vector2(hero.position.x, hero.position.z).length()
			if r > 36.0:
				hero.position.x *= 36.0 / r
				hero.position.z *= 36.0 / r
		hero.position.y = _ground_y(hero.position)
		hero.set_move(dir, speed)
		_check_motes()
		_check_guardian_range()
	else:
		hero.set_move(Vector3.ZERO, 0.0)

	world.update_wisps(delta, hero.position)
	_update_camera(delta)


func _ground_y(p: Vector3) -> float:
	var r := Vector2(p.x, p.z).length()
	if r < 12.6:
		return 0.66
	if r < 13.6:
		return 0.66 * (1.0 - (r - 12.6) / 1.0) + 0.02
	return 0.02


func _update_camera(delta: float) -> void:
	var fwd := Vector3(sin(hero.rotation.y), 0, cos(hero.rotation.y))
	var target := hero.position + Vector3(0, 2.95, 0) - fwd * 5.0
	var look := hero.position + Vector3(0, 1.65, 0) + fwd * 3.0
	cam_pos = cam_pos.lerp(target, clampf(delta * 4.5, 0.0, 1.0))
	cam_look = cam_look.lerp(look, clampf(delta * 5.5, 0.0, 1.0))
	cam.global_position = cam_pos
	if cam_pos.distance_to(cam_look) > 0.2:
		cam.look_at(cam_look, Vector3.UP)


# ------------------------------------------------------------------- quest
func _start_quest() -> void:
	if state != "title":
		return
	hud.hide_title()
	state = "play"
	print("QUEST start")
	sfx.play("ui")
	hud.toast("اصرف أرواح الضباب الثلاث")
	hud.set_objective("اصرف أرواح الضباب الثلاث")


func _on_attack() -> void:
	if state != "play" or hud.is_modal():
		return
	hero.attack()
	await get_tree().create_timer(0.2).timeout
	var hit := false
	for w in world.wisps.duplicate():
		if is_instance_valid(w) and w.position.distance_to(hero.position) < 3.0:
			hit = true
			var killed: bool = world.damage_wisp(w)
			sfx.play("hit")
			if killed:
				wisps_left -= 1
				world.spawn_mote(w.position)
				hud.toast("تبدّدت روح — بذرة نور سقطت")
				print("QUEST wisp cleared, left=", wisps_left)
				if wisps_left <= 0:
					hud.set_objective("اجمع بذور النور الثلاث")
		if hit:
			break


func _check_motes() -> void:
	for m in world.motes.duplicate():
		if is_instance_valid(m) and m.position.distance_to(hero.position + Vector3(0, 1.0, 0)) < 2.2:
			world.collect_mote(m)
			motes_collected += 1
			print("QUEST seed=", motes_collected)
			sfx.play("chime")
			hud.set_motes(motes_collected, TOTAL_MOTES)
			if motes_collected < TOTAL_MOTES:
				hud.toast("بذرة نور %d/%d" % [motes_collected, TOTAL_MOTES])
			if motes_collected >= TOTAL_MOTES and not guardian_awake:
				_guardian_arrives()


func _check_guardian_range() -> void:
	if not guardian_awake:
		near_guardian = false
		hud.hide_interact()
		return
	var d := hero.position.distance_to(world.guardian.position)
	if d < 5.0:
		if not near_guardian:
			near_guardian = true
			hud.show_interact("تحدّث")
	else:
		if near_guardian:
			near_guardian = false
			hud.hide_interact()


func _on_interact() -> void:
	if state != "play" or not near_guardian or _busy:
		return
	_busy = true
	state = "talk"
	hud.hide_interact()
	sfx.play("ui")
	await _run_dialogue()
	_busy = false
	state = "play"
	_check_guardian_range()


func _guardian_arrives() -> void:
	guardian_awake = true
	state = "cutscene"
	print("QUEST guardian awake")
	world.guardian_show()
	sfx.play("appear")
	hud.set_objective("تحدّث إلى حارس الضباب")
	hud.toast("ظهر حارس الضباب")
	await get_tree().create_timer(1.4).timeout
	_busy = true
	await _run_dialogue()
	_busy = false
	if state == "cutscene":
		state = "play"
		_check_guardian_range()


func _on_hero_attacked() -> void:
	sfx.play("slash")


func _on_step() -> void:
	if state == "play":
		sfx.play("step")


func _toggle_mute() -> void:
	sfx.toggle_mute()


func _restart() -> void:
	get_tree().reload_current_scene()


# ------------------------------------------------------------------ story
const ENDINGS := [
	{"title": "فجر الوادي", "body": "غرستَ البذور في جذور الشجرة، فأضاء وادي الضباب من جديد. لم يذهب الحارس: صار حارساً لشجرةٍ مزهرة، والضباب الذي كان يخيف الناس صار ندىً على الأوراق.", "mood": 2, "bloom": true, "stays": true},
	{"title": "حارس بلا وادٍ", "body": "أزهرت الشجرة، وانقشع الضباب إلى الأبد. وقف الحارس لحظةً ينظر إلى النور الجديد، ثم تلاشى. الوادي أجمل مما كان، وأهدأ مما ينبغي.", "mood": 0, "bloom": true, "stays": false},
	{"title": "ضباب أبدي", "body": "أخذ الحارس البذور وضمّها إلى صدره، فازداد الضباب كثافةً حتى صار الوادي كلّه حلماً أزرق. بقيتَ فيه، لا ليلٌ ولا نهار، وحارسٌ لا ينام.", "mood": 1, "bloom": false, "stays": true},
	{"title": "صمت", "body": "أخذتَ البذور من يد الحارس، فانطفأ ضوؤه وذاب في الضباب. ذبلت الشجرة، وسكن الوادي صمتاً بارداً. لم يبقَ شيءٌ يذكرك بما كان هنا.", "mood": 3, "bloom": false, "stays": false},
]


func _run_dialogue() -> void:
	await hud.say("حارس الضباب",
		"قِف يا ابنَ الأرض. ثلاثُ بذورٍ من نور الوادي في يدك، وليست لك.")
	print("QUEST dialogue opened")
	var c1: int = await hud.ask("حارس الضباب", "ماذا تفعل بها؟",
		["أزرعها في الشجرة", "أعطيها للحارس"])
	sfx.play("ui")
	print("QUEST choice1=", c1)
	if c1 == 0:
		await hud.say("حارس الضباب",
			"الشجرة نائمةٌ منذ قرون. لو أيقظتَها تبدّد ضبابي، وذهبتُ معه إلى لا مكان.")
		var c2: int = await hud.ask("حارس الضباب", "فماذا تختار؟",
			["ازرع البذور واتركه يحرس", "ازرعها وحرّر الوادي منه"])
		sfx.play("ui")
		await _ending_index(0 if c2 == 0 else 1)
	else:
		await hud.say("حارس الضباب",
			"حسنٌ. سأحرسها ما دام في الوادي ضباب. لكن الشجرة ستبقى نائمة، والوادي في عتمته.")
		var c3: int = await hud.ask("حارس الضباب", "أتقبل أن يبقى الوادي في ضبابه؟",
			["أقبل، خذ البذور", "لا، أعدها إليّ"])
		sfx.play("ui")
		await _ending_index(2 if c3 == 0 else 3)


func _ending_index(i: int) -> void:
	var e: Dictionary = ENDINGS[i]
	await _ending(str(e["title"]), str(e["body"]), int(e["mood"]), bool(e["bloom"]), bool(e["stays"]))


func _ending(title: String, body: String, mood: int, bloom: bool, guardian_stays: bool) -> void:
	state = "ending"
	print("QUEST ending: ", title)
	hud.hide_interact()
	world.set_mood(mood)
	world.bloom_tree(bloom)
	if not guardian_stays and world.guardian != null:
		var tw := create_tween()
		tw.tween_property(world.guardian, "scale", Vector3(0.01, 0.01, 0.01), 1.6)
		tw.tween_callback(func() -> void: world.guardian.visible = false)
	sfx.play("ending")
	await get_tree().create_timer(1.8).timeout
	hud.show_ending(title, body + "\n\nأعد اللعب لتجرّب نهاية أخرى.")


# ------------------------------------------------------- capture for review
func _capture_sequence() -> void:
	await get_tree().create_timer(1.6).timeout
	await _shot("01_title")
	_start_quest()
	await get_tree().create_timer(1.4).timeout
	await _shot("02_world")
	hero.position = Vector3(0, 0.66, 6.5)
	hero.rotation.y = PI
	cam_pos = hero.position + Vector3(0, 3.35, 5.0)
	await get_tree().create_timer(1.2).timeout
	await _shot("03_plaza")
	hero.position = Vector3(-6.0, 0.66, 3.0)
	hero.rotation.y = PI * 0.7
	await get_tree().create_timer(1.0).timeout
	await _shot("04_columns")
	# force the guardian beat and its dialogue for review
	for i in 3:
		world.spawn_mote(hero.position + Vector3(0.6 * i, 0, 0.4))
	await get_tree().create_timer(0.6).timeout
	_check_motes()
	await get_tree().create_timer(2.2).timeout
	await _shot("05_guardian")
	await get_tree().create_timer(1.5).timeout
	await _shot("06_dialogue")
	get_tree().quit()


func _shot(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	img.save_png("/tmp/gd/shots/%s.png" % name)
	print("SHOT ", name)


func _debug_param() -> String:
	if not OS.has_feature("web"):
		return ""
	var q: Variant = JavaScriptBridge.eval("window.location.search", true)
	if q == null:
		return ""
	var text := str(q)
	for key in ["end1", "end2", "end3", "end4", "world"]:
		if text.contains("debug=" + key):
			return key
	return ""


func _debug_jump(kind: String) -> void:
	hud.hide_title()
	state = "play"
	hero.position = Vector3(0, 0.66, 8.5)
	hero.rotation.y = PI
	cam_pos = hero.position + Vector3(0, 2.95, 5.0)
	if kind == "world":
		hud.set_objective("اصرف أرواح الضباب الثلاث")
		return
	if kind == "dlg":
		motes_collected = TOTAL_MOTES
		hud.set_motes(motes_collected, TOTAL_MOTES)
		_guardian_arrives()
		return
	var idx := int(kind.substr(3)) - 1
	state = "ending"
	world.set_mood(int(ENDINGS[idx]["mood"]))
	world.bloom_tree(bool(ENDINGS[idx]["bloom"]))
	if not bool(ENDINGS[idx]["stays"]):
		world.guardian.visible = false
	hud.show_ending(str(ENDINGS[idx]["title"]), str(ENDINGS[idx]["body"]))

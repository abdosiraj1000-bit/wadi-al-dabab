class_name HUD
extends CanvasLayer

signal start_pressed
signal attack_pressed
signal interact_pressed
signal choice_made(index: int)
signal restart_pressed
signal mute_toggled

const GOLD := Color(0.93, 0.80, 0.49)
const INK := Color(0.96, 0.94, 0.88)
const PANEL_BG := Color(0.07, 0.10, 0.18, 0.82)

var font_regular: Font
var font_bold: Font

var root: Control
var title_screen: Control
var hud_root: Control
var objective_label: Label
var motes_label: Label
var dialogue: PanelContainer
var speaker_label: Label
var body_label: Label
var choices_box: VBoxContainer
var ending_screen: Control
var ending_title: Label
var ending_body: Label
var toast_label: Label
var interact_button: TouchButton
var attack_button: TouchButton
var mute_button: TouchButton

var joystick: Control
var joy_origin := Vector2.ZERO
var joy_vec := Vector2.ZERO
var joy_active := false
var joy_index := -1
var joy_radius := 96.0

var _type_speed := 45.0
var _typing := false
var _touch_buttons: Array[TouchButton] = []
var _pending_choice := -1
var _mouse_down := false


class TouchButton:
	extends Control
	var hud: HUD
	var caption := ""
	var circle := true
	var radius := 52.0
	var accent := false
	var font_size := 26
	var label: Label
	var finger := -1
	var down := false
	var sb: StyleBoxFlat

	func setup(h: HUD, text: String, r: float, is_accent: bool) -> void:
		hud = h
		caption = text
		radius = r
		accent = is_accent
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		sb = StyleBoxFlat.new()
		sb.bg_color = Color(0.10, 0.14, 0.24, 0.82)
		sb.border_color = HUD.GOLD if accent else Color(0.72, 0.80, 0.92, 0.7)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(22)
		label = Label.new()
		label.text = text
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if hud.font_bold != null:
			label.add_theme_font_override("font", hud.font_bold)
		label.add_theme_font_size_override("font_size", font_size)
		label.add_theme_color_override("font_color", HUD.INK)
		label.text_direction = Control.TEXT_DIRECTION_RTL
		add_child(label)
		label.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	func contains(p: Vector2) -> bool:
		if not visible:
			return false
		if not circle:
			return get_global_rect().grow(6.0).has_point(p)
		return p.distance_to(get_global_rect().get_center()) <= radius + 12.0

	func set_down(v: bool) -> void:
		down = v
		queue_redraw()

	func _draw() -> void:
		if not circle:
			sb.bg_color = Color(0.24, 0.34, 0.52, 0.92) if down else Color(0.09, 0.13, 0.22, 0.86)
			draw_style_box(sb, Rect2(Vector2.ZERO, size))
			return
		var c := size * 0.5
		var base := Color(0.10, 0.14, 0.24, 0.72)
		var ring := HUD.GOLD if accent else Color(0.72, 0.80, 0.92, 0.75)
		if down:
			base = Color(0.24, 0.34, 0.52, 0.9)
		draw_circle(c, radius, base)
		draw_arc(c, radius - 2.0, 0.0, TAU, 40, ring, 3.0 if accent else 2.0, true)


func build() -> void:
	layer = 10
	font_regular = load("res://fonts/Amiri-Regular.ttf")
	font_bold = load("res://fonts/Amiri-Bold.ttf")
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	_build_hud()
	_build_title()
	_build_dialogue()
	_build_ending()
	_build_toast()
	set_process_input(true)


func _panel(bg: Color, border: Color, radius: int = 16) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(radius)
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 14
	sb.content_margin_bottom = 14
	return sb


func _make_label(text: String, size: int, bold: bool = false, color: Color = INK) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	var f := font_bold if bold else font_regular
	if f != null:
		l.add_theme_font_override("font", f)
	l.text_direction = Control.TEXT_DIRECTION_RTL
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	return l


func _build_hud() -> void:
	hud_root = Control.new()
	hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud_root)

	var obj_panel := PanelContainer.new()
	obj_panel.add_theme_stylebox_override("panel", _panel(PANEL_BG, Color(GOLD.r, GOLD.g, GOLD.b, 0.55)))
	obj_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	obj_panel.position = Vector2(-370, 18)
	obj_panel.custom_minimum_size = Vector2(350, 0)
	obj_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_root.add_child(obj_panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 4)
	obj_panel.add_child(v)
	var head := _make_label("المهمة", 20, true, GOLD)
	v.add_child(head)
	objective_label = _make_label("", 22)
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(objective_label)
	motes_label = _make_label("", 20, false, Color(0.99, 0.92, 0.70))
	v.add_child(motes_label)

	# joystick zone: left half of the screen
	joystick = Control.new()
	joystick.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	joystick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	joystick.draw.connect(_draw_joystick)
	hud_root.add_child(joystick)

	attack_button = TouchButton.new()
	attack_button.setup(self, "ضربة", 58.0, true)
	attack_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	attack_button.position = Vector2(-176, -166)
	attack_button.size = Vector2(116, 116)
	hud_root.add_child(attack_button)
	_touch_buttons.append(attack_button)
	attack_button.set_meta("role", "attack")

	interact_button = TouchButton.new()
	interact_button.setup(self, "تفاعل", 48.0, false)
	interact_button.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
	interact_button.position = Vector2(-160, -296)
	interact_button.size = Vector2(96, 96)
	interact_button.visible = false
	hud_root.add_child(interact_button)
	_touch_buttons.append(interact_button)
	interact_button.set_meta("role", "interact")

	mute_button = TouchButton.new()
	mute_button.setup(self, "♪", 26.0, false)
	mute_button.font_size = 22
	mute_button.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	mute_button.position = Vector2(18, 18)
	mute_button.size = Vector2(52, 52)
	hud_root.add_child(mute_button)
	_touch_buttons.append(mute_button)
	mute_button.set_meta("role", "mute")


func _build_title() -> void:
	title_screen = Control.new()
	title_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.add_child(title_screen)
	var bg := ColorRect.new()
	bg.color = Color(0.03, 0.05, 0.10, 0.72)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	title_screen.add_child(bg)
	var center := VBoxContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 10)
	center.custom_minimum_size = Vector2(700, 0)
	center.position = Vector2(-350, -170)
	title_screen.add_child(center)
	var t := _make_label("وادي الضباب", 84, true, GOLD)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(t)
	var sub := _make_label("حكاية البذور الثلاث", 34, false, INK)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(sub)
	var hint := _make_label("عالم صغير، مهمة واحدة، ونهايات تتغيّر باختياراتك.", 22, false, Color(0.82, 0.86, 0.95))
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(hint)
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 26)
	center.add_child(spacer)
	var start := TouchButton.new()
	start.setup(self, "ابدأ الرحلة", 44.0, true)
	start.circle = false
	start.font_size = 34
	start.label.add_theme_font_size_override("font_size", 34)
	start.custom_minimum_size = Vector2(340, 92)
	start.size = Vector2(340, 92)
	center.add_child(start)
	_touch_buttons.append(start)
	start.set_meta("role", "start")
	var hint2 := _make_label("اسحب بإصبعك في النصف الأيسر للحركة", 20, false, Color(0.72, 0.78, 0.9))
	hint2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(hint2)


func _build_dialogue() -> void:
	dialogue = PanelContainer.new()
	dialogue.add_theme_stylebox_override("panel", _panel(Color(0.05, 0.07, 0.13, 0.9), Color(GOLD.r, GOLD.g, GOLD.b, 0.7), 18))
	dialogue.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	dialogue.offset_left = 130
	dialogue.offset_right = -130
	dialogue.offset_top = -252
	dialogue.offset_bottom = -24
	dialogue.visible = false
	root.add_child(dialogue)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	dialogue.add_child(v)
	speaker_label = _make_label("", 24, true, GOLD)
	v.add_child(speaker_label)
	body_label = _make_label("", 24)
	body_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	body_label.custom_minimum_size = Vector2(0, 70)
	body_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	v.add_child(body_label)
	choices_box = VBoxContainer.new()
	choices_box.add_theme_constant_override("separation", 8)
	v.add_child(choices_box)


func _build_ending() -> void:
	ending_screen = Control.new()
	ending_screen.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ending_screen.visible = false
	root.add_child(ending_screen)
	var bg := ColorRect.new()
	bg.color = Color(0.04, 0.06, 0.12, 0.5)
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ending_screen.add_child(bg)
	var card := PanelContainer.new()
	card.add_theme_stylebox_override("panel", _panel(Color(0.04, 0.06, 0.12, 0.84), Color(GOLD.r, GOLD.g, GOLD.b, 0.45), 24))
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.custom_minimum_size = Vector2(820, 0)
	card.position = Vector2(-410, -205)
	ending_screen.add_child(card)
	var center := VBoxContainer.new()
	center.alignment = BoxContainer.ALIGNMENT_CENTER
	center.add_theme_constant_override("separation", 20)
	center.custom_minimum_size = Vector2(760, 0)
	card.add_child(center)
	var tag := _make_label("النهاية", 22, false, Color(0.93, 0.80, 0.49))
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(tag)
	ending_title = _make_label("", 58, true, GOLD)
	ending_title.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.95))
	ending_title.add_theme_constant_override("outline_size", 8)
	ending_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center.add_child(ending_title)
	ending_body = _make_label("", 26, false, Color(0.97, 0.95, 0.90))
	ending_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	ending_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	ending_body.custom_minimum_size = Vector2(720, 0)
	ending_body.add_theme_constant_override("line_spacing", 8)
	ending_body.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.06, 0.95))
	ending_body.add_theme_constant_override("outline_size", 7)
	center.add_child(ending_body)
	var again := TouchButton.new()
	again.setup(self, "من جديد", 40.0, true)
	again.circle = false
	again.font_size = 30
	again.label.add_theme_font_size_override("font_size", 30)
	again.custom_minimum_size = Vector2(280, 84)
	again.size = Vector2(280, 84)
	center.add_child(again)
	_touch_buttons.append(again)
	again.set_meta("role", "restart")


func _build_toast() -> void:
	toast_label = _make_label("", 26, true, Color(1.0, 0.97, 0.86))
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_color_override("font_outline_color", Color(0.04, 0.06, 0.12, 0.95))
	toast_label.add_theme_constant_override("outline_size", 8)
	toast_label.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	toast_label.position = Vector2(-280, 150)
	toast_label.custom_minimum_size = Vector2(560, 0)
	toast_label.modulate.a = 0.0
	root.add_child(toast_label)


# --------------------------------------------------------------------- input
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		if event.pressed:
			_press(event.position, event.index)
		else:
			_release(event.index)
	elif event is InputEventScreenDrag:
		_drag(event.position, event.index)
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_mouse_down = _press(event.position, 1000)
		else:
			_release(1000)
			_mouse_down = false
	elif event is InputEventMouseMotion and _mouse_down:
		_drag(event.position, 1000)


func _press(pos: Vector2, id: int) -> bool:
	for i in range(_touch_buttons.size() - 1, -1, -1):
		var b: TouchButton = _touch_buttons[i]
		if b.finger != -1 or not b.contains(pos):
			continue
		b.finger = id
		b.set_down(true)
		_fire(b)
		return true
	if not joy_active and not is_modal() and pos.x < root.size.x * 0.58 and pos.y > 60.0:
		joy_active = true
		joy_index = id
		joy_origin = pos
		joy_vec = Vector2.ZERO
		joystick.queue_redraw()
		return true
	return false


func _drag(pos: Vector2, id: int) -> void:
	if joy_active and id == joy_index:
		var d := pos - joy_origin
		if d.length() > joy_radius:
			d = d.normalized() * joy_radius
		joy_vec = d / joy_radius
		joystick.queue_redraw()
		return
	for b in _touch_buttons:
		if b.finger == id and not b.contains(pos):
			b.finger = -1
			b.set_down(false)


func _release(id: int) -> void:
	for b in _touch_buttons:
		if b.finger == id:
			b.finger = -1
			b.set_down(false)
	if joy_index == id:
		joy_active = false
		joy_index = -1
		joy_vec = Vector2.ZERO
		joystick.queue_redraw()


func _fire(b: TouchButton) -> void:
	var role: String = b.get_meta("role", "")
	match role:
		"start":
			start_pressed.emit()
		"restart":
			restart_pressed.emit()
		"attack":
			attack_pressed.emit()
		"interact":
			interact_pressed.emit()
		"mute":
			mute_toggled.emit()
		"choice":
			_pending_choice = int(b.get_meta("index", 0))
			choice_made.emit(_pending_choice)


func move_vector() -> Vector2:
	if not joy_active:
		return Vector2.ZERO
	return joy_vec


func _draw_joystick() -> void:
	if not joy_active:
		return
	joystick.draw_circle(joy_origin, joy_radius, Color(0.10, 0.14, 0.24, 0.35))
	joystick.draw_arc(joy_origin, joy_radius, 0.0, TAU, 48, Color(0.93, 0.80, 0.49, 0.45), 2.0, true)
	joystick.draw_circle(joy_origin + joy_vec * joy_radius * 0.72, joy_radius * 0.42,
		Color(0.93, 0.80, 0.49, 0.55))


# ----------------------------------------------------------------------- api
func is_modal() -> bool:
	return dialogue.visible or ending_screen.visible or title_screen.visible


func show_title() -> void:
	title_screen.visible = true
	hud_root.visible = false


func hide_title() -> void:
	title_screen.visible = false
	hud_root.visible = true


func set_objective(text: String) -> void:
	objective_label.text = text


func set_motes(n: int, total: int) -> void:
	motes_label.text = "بذور النور: %d/%d" % [n, total]


func show_interact(caption: String = "تفاعل") -> void:
	interact_button.caption = caption
	if interact_button.label != null:
		interact_button.label.text = caption
	interact_button.visible = true


func hide_interact() -> void:
	interact_button.visible = false


func say(speaker: String, text: String) -> void:
	attack_button.visible = false
	interact_button.visible = false
	speaker_label.text = speaker
	body_label.text = text
	body_label.visible_characters = 0
	_typing = true
	dialogue.offset_top = -252
	body_label.custom_minimum_size = Vector2(0, 70)
	dialogue.visible = true
	await _wait_typing()
	dialogue.visible = false


func ask(speaker: String, text: String, options: Array) -> int:
	attack_button.visible = false
	interact_button.visible = false
	speaker_label.text = speaker
	body_label.text = text
	body_label.visible_characters = -1
	_typing = false
	dialogue.offset_top = -336
	body_label.custom_minimum_size = Vector2(0, 52)
	for c in choices_box.get_children():
		c.queue_free()
	var made := []
	for i in options.size():
		var b := TouchButton.new()
		b.setup(self, str(options[i]), 0.0, false)
		b.font_size = 22
		b.circle = false
		b.custom_minimum_size = Vector2(0, 50)
		b.size = Vector2(900, 58)
		b.mouse_filter = Control.MOUSE_FILTER_IGNORE
		b.set_meta("role", "choice")
		b.set_meta("index", i)
		choices_box.add_child(b)
		_touch_buttons.append(b)
		made.append(b)
	dialogue.visible = true
	var idx: int = await choice_made
	for b in made:
		_touch_buttons.erase(b)
		b.queue_free()
	choices_box.visible = false
	dialogue.visible = false
	attack_button.visible = true
	return idx


func _wait_typing() -> void:
	while _typing:
		await get_tree().process_frame


func toast(text: String) -> void:
	toast_label.text = text
	toast_label.modulate.a = 1.0
	var tw := create_tween()
	tw.tween_interval(1.2)
	tw.tween_property(toast_label, "modulate:a", 0.0, 0.7)


func show_ending(title: String, body: String) -> void:
	ending_title.text = title
	ending_body.text = body
	ending_screen.visible = true
	hud_root.visible = false
	hide_interact()


func hide_ending() -> void:
	ending_screen.visible = false
	hud_root.visible = true


func _process(delta: float) -> void:
	if _typing:
		body_label.visible_characters += int(_type_speed * delta) + 1
		if body_label.visible_characters >= body_label.text.length():
			body_label.visible_characters = -1
			_typing = false

extends CanvasLayer

@onready var game: GameManager = get_parent().get_node("GameManager")
@onready var player: PlayerController = get_parent().get_node("Player")
@onready var vehicle: VehicleController = get_parent().get_node("Vehicle")
var root: Control
var overlay: ColorRect
var screen_stack: Control
var hud: Control
var move_pad: Control
var drive_pad: Control
var speed_label: Label
var enter_button: Button
var move_vector := Vector2.ZERO
var throttle := 0.0
var steer := 0.0
var brake := false
var settings_panel: PanelContainer
var map_panel: PanelContainer
var muted := false
var settings_return_to_menu := false
var quality_level := 1

const INK := Color("#202522")
const PAPER := Color("#f3f1eb")
const MUTED := Color("#777d76")
const ACCENT := Color("#c18b52")
const MODE_DRIVING := 1

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var prefs: Dictionary = game.save_backend.load_settings()
	muted = bool(prefs.get("muted", false))
	quality_level = int(prefs.get("quality", 1))
	AudioServer.set_bus_mute(0, muted)
	_build_interface()
	_set_quality(quality_level, false)
	game.mode_changed.connect(_refresh_hud)
	game.pause_changed.connect(_on_pause_changed)
	_refresh_hud(game.current_mode)
	_show_menu()

func _process(_delta: float) -> void:
	if game.current_screen != "game": return
	if game.current_mode == MODE_DRIVING:
		if is_instance_valid(move_pad): move_pad.visible = false
		if is_instance_valid(drive_pad): drive_pad.visible = true
		speed_label.text = "%03d  KM/H" % vehicle.get_speed_kmh()
		enter_button.text = "EXIT VEHICLE"
		enter_button.visible = true
	else:
		if is_instance_valid(move_pad): move_pad.visible = true
		if is_instance_valid(drive_pad): drive_pad.visible = false
		speed_label.text = "ON FOOT  ·  %d CR" % game.cash
		enter_button.text = "ENTER VEHICLE"
		enter_button.visible = player.global_position.distance_to(vehicle.global_position) <= 5.0
	player.touch_move = move_vector
	vehicle.touch_throttle = throttle
	vehicle.touch_steer = steer
	vehicle.touch_brake = brake

func _build_interface() -> void:
	root = Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	hud = Control.new()
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(hud)
	var top := _panel(hud, Vector2(28, 24), Vector2(340, 76), Color(0.96, 0.95, 0.91, 0.92))
	speed_label = _label("ON FOOT", 20, INK)
	speed_label.position = Vector2(20, 12)
	speed_label.size = Vector2(300, 48)
	top.add_child(speed_label)
	var pause_btn := _button("Ⅱ", Vector2(0, 24), Vector2(84, 72), true)
	pause_btn.anchor_left = 1
	pause_btn.anchor_right = 1
	pause_btn.offset_left = -112
	pause_btn.offset_right = -28
	pause_btn.pressed.connect(_show_pause)
	hud.add_child(pause_btn)
	var map_btn := _button("MAP", Vector2(0, 108), Vector2(84, 54), false)
	map_btn.anchor_left = 1
	map_btn.anchor_right = 1
	map_btn.offset_left = -112
	map_btn.offset_right = -28
	map_btn.pressed.connect(_show_map)
	hud.add_child(map_btn)
	enter_button = _button("ENTER VEHICLE", Vector2(0, 0), Vector2(190, 62), true)
	enter_button.anchor_left = 1
	enter_button.anchor_top = 1
	enter_button.anchor_right = 1
	enter_button.anchor_bottom = 1
	enter_button.offset_left = -226
	enter_button.offset_top = -112
	enter_button.offset_right = -28
	enter_button.offset_bottom = -42
	enter_button.pressed.connect(game.toggle_vehicle)
	hud.add_child(enter_button)
	_build_touch_controls()
	drive_pad.visible = false
	overlay = ColorRect.new()
	overlay.color = Color(0.06, 0.08, 0.07, 0.62)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	root.add_child(overlay)
	screen_stack = Control.new()
	screen_stack.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	screen_stack.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(screen_stack)

func _build_touch_controls() -> void:
	var left := _panel(hud, Vector2(28, 0), Vector2(190, 190), Color(0.1, 0.12, 0.11, 0.12))
	move_pad = left
	left.anchor_top = 1
	left.anchor_bottom = 1
	left.offset_top = -220
	left.offset_bottom = -28
	for spec in [["▲", Vector2(66, 4), Vector2(58, 54), Vector2(0, -1)], ["▼", Vector2(66, 126), Vector2(58, 54), Vector2(0, 1)], ["◀", Vector2(4, 65), Vector2(58, 54), Vector2(-1, 0)], ["▶", Vector2(128, 65), Vector2(58, 54), Vector2(1, 0)]]:
		var b := _button(spec[0], spec[1], spec[2], false)
		left.add_child(b)
		b.button_down.connect(_set_move_vector.bind(spec[3]))
		b.button_up.connect(_set_move_vector.bind(Vector2.ZERO))
	var drive := _panel(hud, Vector2(0, 0), Vector2(190, 190), Color(0.1, 0.12, 0.11, 0.12))
	drive_pad = drive
	drive.anchor_left = 1
	drive.anchor_top = 1
	drive.anchor_right = 1
	drive.anchor_bottom = 1
	drive.offset_left = -218
	drive.offset_top = -220
	drive.offset_right = -28
	drive.offset_bottom = -28
	var gas := _button("ACCEL", Vector2(104, 8), Vector2(76, 76), true)
	drive.add_child(gas)
	gas.button_down.connect(func(): throttle = 1.0)
	gas.button_up.connect(func(): throttle = 0.0)
	var reverse := _button("REV", Vector2(104, 96), Vector2(76, 76), false)
	drive.add_child(reverse)
	reverse.button_down.connect(func(): throttle = -0.55)
	reverse.button_up.connect(func(): throttle = 0.0)
	var l := _button("◀", Vector2(8, 48), Vector2(42, 64), false)
	drive.add_child(l)
	l.button_down.connect(func(): steer = 1.0)
	l.button_up.connect(func(): steer = 0.0)
	var r := _button("▶", Vector2(56, 48), Vector2(42, 64), false)
	drive.add_child(r)
	r.button_down.connect(func(): steer = -1.0)
	r.button_up.connect(func(): steer = 0.0)
	var br := _button("BRAKE", Vector2(8, 122), Vector2(90, 54), false)
	drive.add_child(br)
	br.button_down.connect(func(): brake = true)
	br.button_up.connect(func(): brake = false)

func _set_move_vector(value: Vector2) -> void:
	move_vector = value

func _show_menu() -> void:
	settings_return_to_menu = true
	if game.current_mode == MODE_DRIVING:
		game.toggle_vehicle()
	game.current_screen = "menu"
	game.set_paused(true)
	_show_card("WALKDRIVE", "A CITY TO MAKE YOUR OWN", [ ["START DRIVING", Callable(self, "_start_game")], ["SETTINGS", Callable(self, "_show_settings")], ["QUIT", Callable(self, "_quit_game")] ], "Explore · Drive · Discover")

func _show_pause() -> void:
	settings_return_to_menu = false
	game.set_paused(true)
	_show_card("PAUSED", "TAKE A BREATHER", [["RESUME", Callable(self, "_resume_game")], ["MAP", Callable(self, "_show_map")], ["SETTINGS", Callable(self, "_show_settings")], ["MAIN MENU", Callable(self, "_show_menu")]], "Progress saves automatically")


func _start_game() -> void:
	game.start_game()
	_hide_overlay()

func _resume_game() -> void:
	_hide_overlay()
	game.set_paused(false)

func _quit_game() -> void:
	get_tree().quit()

func _toggle_audio() -> void:
	muted = not muted
	AudioServer.set_bus_mute(0, muted)
	game.save_backend.save_settings(muted, quality_level)
	_show_settings()

func _back_from_settings() -> void:
	if settings_return_to_menu:
		_show_menu()
	else:
		_show_pause()

func _show_settings() -> void:
	_show_card("SETTINGS", "MAKE IT YOURS", [["AUDIO  ·  " + ("OFF" if muted else "ON"), Callable(self, "_toggle_audio")], ["LOW GRAPHICS", func(): _set_quality(0)], ["BALANCED GRAPHICS", func(): _set_quality(1)], ["HIGH GRAPHICS", func(): _set_quality(2)], ["BACK", Callable(self, "_back_from_settings")]], "Quality presets apply immediately")

func _set_quality(level: int, refresh: bool = true) -> void:
	quality_level = clampi(level, 0, 2)
	var scale: float = [0.75, 1.0, 1.15][quality_level]
	get_viewport().scaling_3d_scale = scale
	game.save_backend.save_settings(muted, quality_level)
	if refresh: _show_settings()

func _show_map() -> void:
	game.set_paused(true)
	_show_card("CITY MAP", "YOU ARE HERE  ·  CENTRAL DISTRICT", [["BACK", func(): _show_pause()]], "Road network · Traffic routes · Vehicle location")
	var map := ColorRect.new()
	map.color = Color("#d9d4c8")
	var viewport_size := get_viewport().get_visible_rect().size
	map.position = Vector2(viewport_size.x - 370, viewport_size.y * 0.5 - 95)
	map.size = Vector2(330, 190)
	screen_stack.add_child(map)
	for i in range(5):
		var road := ColorRect.new()
		road.color = Color("#777d78")
		road.position = Vector2(0, 28 + i * 34)
		road.size = Vector2(330, 8)
		map.add_child(road)
	var marker := ColorRect.new()
	marker.color = ACCENT
	marker.position = Vector2(157, 88)
	marker.size = Vector2(16, 16)
	map.add_child(marker)

func _show_card(title_text: String, subtitle: String, actions: Array, footer: String) -> void:
	for child in screen_stack.get_children(): child.queue_free()
	overlay.visible = true
	var card := PanelContainer.new()
	card.custom_minimum_size = Vector2(390, 0)
	card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	card.position = Vector2(-195, -240)
	card.add_theme_stylebox_override("panel", _style(PAPER, 22, Color(1, 1, 1, 0.8)))
	screen_stack.add_child(card)
	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 25)
	margin.add_theme_constant_override("margin_right", 25)
	margin.add_theme_constant_override("margin_top", 25)
	margin.add_theme_constant_override("margin_bottom", 25)
	card.add_child(margin)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 13)
	margin.add_child(col)
	var eyebrow := _label("WALKDRIVE  /  CITY SERIES", 11, ACCENT)
	col.add_child(eyebrow)
	var heading := _label(title_text, 31, INK)
	col.add_child(heading)
	var sub := _label(subtitle, 13, MUTED)
	col.add_child(sub)
	var line := HSeparator.new()
	col.add_child(line)
	for action in actions:
		var btn := Button.new()
		btn.text = action[0]
		btn.custom_minimum_size = Vector2(0, 52)
		btn.add_theme_font_size_override("font_size", 15)
		btn.add_theme_color_override("font_color", INK)
		btn.add_theme_stylebox_override("normal", _style(Color("#e5e1d7"), 12))
		btn.add_theme_stylebox_override("hover", _style(Color("#d8d1c4"), 12))
		btn.add_theme_stylebox_override("pressed", _style(Color("#c9bda9"), 12))
		btn.pressed.connect(action[1])
		col.add_child(btn)
	var foot := _label(footer, 11, MUTED)
	foot.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	col.add_child(foot)
	card.size = Vector2(390, margin.get_combined_minimum_size().y)
	card.position = Vector2(-195, -card.size.y * 0.5)
	card.pivot_offset = card.size * 0.5
	card.scale = Vector2(0.96, 0.96)
	card.modulate.a = 0.0
	var intro := create_tween()
	intro.set_parallel(true)
	intro.tween_property(card, "modulate:a", 1.0, 0.22)
	intro.tween_property(card, "scale", Vector2.ONE, 0.26).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _hide_overlay() -> void:
	overlay.visible = false
	for child in screen_stack.get_children(): child.queue_free()

func _on_pause_changed(paused: bool) -> void:
	if not paused and game.current_screen == "game": _hide_overlay()

func _refresh_hud(_mode: int) -> void:
	if is_instance_valid(enter_button): enter_button.visible = game.current_mode == MODE_DRIVING

func _panel(parent: Control, pos: Vector2, size: Vector2, color: Color) -> PanelContainer:
	var p := PanelContainer.new()
	p.position = pos
	p.size = size
	p.add_theme_stylebox_override("panel", _style(color, 18))
	parent.add_child(p)
	return p

func _button(text_value: String, pos: Vector2, size: Vector2, primary: bool) -> Button:
	var b := Button.new()
	b.text = text_value
	b.position = pos
	b.size = size
	b.add_theme_font_size_override("font_size", 13)
	b.add_theme_color_override("font_color", PAPER if primary else INK)
	b.add_theme_stylebox_override("normal", _style(ACCENT if primary else Color(0.94, 0.93, 0.89, 0.94), 16))
	b.add_theme_stylebox_override("hover", _style(ACCENT.lightened(0.1) if primary else Color("#dedbd2"), 16))
	b.add_theme_stylebox_override("pressed", _style(ACCENT.darkened(0.12), 16))
	return b

func _label(value: String, size: int, color: Color) -> Label:
	var l := Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	return l

func _style(color: Color, radius: int, border: Color = Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.corner_radius_top_left = radius
	s.corner_radius_top_right = radius
	s.corner_radius_bottom_left = radius
	s.corner_radius_bottom_right = radius
	s.border_width_left = 1 if border.a > 0 else 0
	s.border_width_top = 1 if border.a > 0 else 0
	s.border_width_right = 1 if border.a > 0 else 0
	s.border_width_bottom = 1 if border.a > 0 else 0
	s.border_color = border
	return s

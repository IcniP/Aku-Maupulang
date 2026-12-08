extends Control
# Main Menu: gaya guide modern bersih tanpa hiasan dengan palet khas Siger Lampung & Batik.
# Latar belakang foto galeri museum yang diblur halus + tombol Play (Normal / Hard 10 menit), Pengaturan, dan Keluar.

const MENU_BG_TEXTURE: Texture2D = preload("res://Assets/bg menu/bgmenu.jpg")

const BLUR_SHADER_CODE := """
shader_type canvas_item;
uniform float blur_radius : hint_range(0.0, 20.0) = 6.5;
uniform float darken : hint_range(0.0, 1.0) = 0.42;
uniform float vignette_strength : hint_range(0.0, 1.0) = 0.42;

void fragment() {
	vec2 px = TEXTURE_PIXEL_SIZE * blur_radius;
	vec4 sum = texture(TEXTURE, UV) * 0.16;
	// 2 cincin Gaussian halus (16 sampel) agar blur lembut tanpa perlu mipmap
	for (int i = 0; i < 8; i++) {
		float a = float(i) * 0.78539816;
		vec2 dir = vec2(cos(a), sin(a));
		sum += texture(TEXTURE, clamp(UV + dir * px * 0.55, vec2(0.0), vec2(1.0))) * 0.065;
		sum += texture(TEXTURE, clamp(UV + dir * px, vec2(0.0), vec2(1.0))) * 0.04;
	}
	vec2 centered = UV - vec2(0.5);
	float vig = 1.0 - smoothstep(0.25, 0.85, length(centered)) * vignette_strength;
	vec3 warm_tint = sum.rgb * (1.0 - darken) * vig;
	COLOR = vec4(warm_tint, 1.0);
}
"""

var menu_card: PanelContainer
var mode_panel: PanelContainer
var settings_panel: SettingsPanel
var btn_play: Button
var btn_normal: Button
var btn_hard: Button
var btn_mode_back: Button
var btn_settings: Button
var btn_quit: Button

var _main_cards: Array[Button] = []
var _mode_cards: Array[Button] = []
var _card_meta := {}  # Button -> {main_lbl, sub_lbl, accent, light_box, dark_box, press_box}

func _ready() -> void:
	get_tree().paused = false
	theme = UITheme.get_theme()
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

	# Latar belakang foto galeri museum dengan efek blur & ambience hangat
	var bg_tex := TextureRect.new()
	bg_tex.name = "MenuBgBlur"
	bg_tex.texture = MENU_BG_TEXTURE
	bg_tex.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	bg_tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	bg_tex.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	bg_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = BLUR_SHADER_CODE
	var mat := ShaderMaterial.new()
	mat.shader = sh
	bg_tex.material = mat
	add_child(bg_tex)

	# Lapisan scrim gelap tipis agar kontras panel UI tetap tajam
	var scrim := ColorRect.new()
	scrim.color = Color(0.06, 0.045, 0.032, 0.24)
	scrim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(scrim)

	var frame := PanelContainer.new()
	frame.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	frame.offset_left = 18
	frame.offset_top = 18
	frame.offset_right = -18
	frame.offset_bottom = -18
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_theme_stylebox_override("panel", UITheme.make_box(Color.TRANSPARENT, Color(0.835, 0.643, 0.216, 0.30), 1, 6, 0, 0))
	add_child(frame)

	_build_main_card()
	_build_mode_panel()

	settings_panel = SettingsPanel.new()
	settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	settings_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	settings_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	settings_panel.visible = false
	settings_panel.closed.connect(_show_main)
	add_child(settings_panel)

func _build_main_card() -> void:
	menu_card = PanelContainer.new()
	menu_card.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	menu_card.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_card.grow_vertical = Control.GROW_DIRECTION_BOTH
	menu_card.custom_minimum_size = Vector2(500, 0)
	UITheme.style_parchment_panel(menu_card, 22, 18)
	add_child(menu_card)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	menu_card.add_child(col)

	# Bar header atas gelap (Eboni Soga + Emas Siger)
	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	col.add_child(header_bar)

	var h_col := VBoxContainer.new()
	h_col.add_theme_constant_override("separation", 4)
	header_bar.add_child(h_col)

	var badge := UITheme.make_body("MUSEUM NUSANTARA  •  BUDAYA LAMPUNG & BATIK", 11, true, true, false)
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	badge.add_theme_color_override("font_color", UITheme.BORDER_GOLD)
	h_col.add_child(badge)

	var title := UITheme.make_title("AKU MAU PULANG", 30, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	h_col.add_child(title)

	var subtitle := UITheme.make_body("Pecahkan teka-teki di 4 ruangan budaya untuk membuka jalan pulang.", 13, false, false)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(subtitle)

	# Kartu tombol bergaya daftar guide: highlight hitam mengikuti kursor / pilihan aktif
	btn_play = _make_card_button(
		"Play",
		"Mulai petualangan dan pilih mode permainan",
		UITheme.BORDER_GOLD,
		_main_cards,
		_open_mode_select
	)
	col.add_child(btn_play)

	btn_settings = _make_card_button(
		"Pengaturan",
		"Atur ukuran layar, fullscreen, dan volume suara",
		UITheme.BORDER_GOLD,
		_main_cards,
		_open_settings
	)
	col.add_child(btn_settings)

	col.add_child(UITheme.make_divider(false))

	var footer_row := HBoxContainer.new()
	footer_row.add_theme_constant_override("separation", 10)
	col.add_child(footer_row)

	var controls_hint := UITheme.make_body("WASD Jalan  •  E Interaksi  •  H Petunjuk", 12, true, false, false)
	controls_hint.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	controls_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	footer_row.add_child(controls_hint)

	btn_quit = Button.new()
	btn_quit.text = "Keluar"
	btn_quit.custom_minimum_size = Vector2(110, 36)
	UITheme.style_button(btn_quit, "secondary")
	btn_quit.mouse_entered.connect(func() -> void: _set_active_card(_main_cards, null))
	btn_quit.pressed.connect(func() -> void: get_tree().quit())
	footer_row.add_child(btn_quit)

	_set_active_card(_main_cards, btn_play)

func _build_mode_panel() -> void:
	mode_panel = PanelContainer.new()
	mode_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	mode_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	mode_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	mode_panel.custom_minimum_size = Vector2(500, 0)
	mode_panel.visible = false
	UITheme.style_parchment_panel(mode_panel, 22, 18)
	add_child(mode_panel)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 12)
	mode_panel.add_child(col)

	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	col.add_child(header_bar)

	var title := UITheme.make_title("Pilih Mode Permainan", 22, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_bar.add_child(title)

	var sub := UITheme.make_body("Pilih tingkat kesulitan sebelum memulai dari Level 1 hingga Level 4.", 13, true, false)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(sub)

	btn_normal = _make_card_button(
		"Normal",
		"Bermain santai tanpa batas waktu",
		UITheme.BORDER_GOLD,
		_mode_cards,
		func() -> void: GameManager.start_game(GameManager.Mode.NORMAL)
	)
	col.add_child(btn_normal)

	btn_hard = _make_card_button(
		"Hard Mode  •  10 Menit",
		"Selesaikan semua 4 level dalam 10 menit atau tertangkap",
		UITheme.ACCENT_DANGER_HOVER,
		_mode_cards,
		func() -> void: GameManager.start_game(GameManager.Mode.HARD)
	)
	col.add_child(btn_hard)

	col.add_child(UITheme.make_divider(false))

	btn_mode_back = Button.new()
	btn_mode_back.text = "Kembali"
	btn_mode_back.custom_minimum_size.y = 38
	UITheme.style_button(btn_mode_back, "secondary")
	btn_mode_back.mouse_entered.connect(func() -> void: _set_active_card(_mode_cards, null))
	btn_mode_back.focus_entered.connect(func() -> void: _set_active_card(_mode_cards, null))
	btn_mode_back.pressed.connect(_show_main)
	col.add_child(btn_mode_back)

	_set_active_card(_mode_cards, btn_normal)
	btn_play.grab_focus.call_deferred()

# Kartu-tombol modern beraksen garis kiri: default terang Kain Mori, otomatis berubah menjadi
# highlight gelap Eboni Soga + Emas Siger saat di-hover kursor atau dipilih.
func _make_card_button(label_text: String, desc_text: String, accent: Color, group: Array[Button], action: Callable) -> Button:
	var btn := Button.new()
	btn.custom_minimum_size = Vector2(0, 62)
	btn.focus_mode = Control.FOCUS_ALL
	btn.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var light_box := UITheme.make_accent_box(UITheme.CARD_INNER, accent, UITheme.BORDER_SOFT, 5, 4, 16, 10)
	var dark_box := UITheme.make_accent_box(UITheme.BG_MENU, accent, accent, 5, 4, 16, 10)
	var press_box := UITheme.make_accent_box(Color(0.09, 0.075, 0.065, 1.0), UITheme.TEXT_GOLD, accent, 5, 4, 16, 10)
	btn.pressed.connect(action)

	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 18)
	margin.add_theme_constant_override("margin_right", 16)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn.add_child(margin)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_theme_constant_override("separation", 2)
	margin.add_child(box)

	var main_lbl := Label.new()
	main_lbl.text = label_text
	main_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	main_lbl.add_theme_font_size_override("font_size", 17)
	main_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(main_lbl)

	var sub_lbl := Label.new()
	sub_lbl.text = desc_text
	sub_lbl.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	sub_lbl.add_theme_font_size_override("font_size", 12)
	sub_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.add_child(sub_lbl)

	_card_meta[btn] = {
		"main_lbl": main_lbl,
		"sub_lbl": sub_lbl,
		"accent": accent,
		"light_box": light_box,
		"dark_box": dark_box,
		"press_box": press_box,
	}
	group.append(btn)
	btn.mouse_entered.connect(func() -> void: _set_active_card(group, btn))
	btn.focus_entered.connect(func() -> void: _set_active_card(group, btn))
	_apply_card_visual(btn, false)
	return btn

func _set_active_card(group: Array[Button], active_btn: Button) -> void:
	for b in group:
		_apply_card_visual(b, b == active_btn)

func _apply_card_visual(btn: Button, is_active: bool) -> void:
	if not _card_meta.has(btn):
		return
	var meta: Dictionary = _card_meta[btn]
	var main_lbl: Label = meta["main_lbl"]
	var sub_lbl: Label = meta["sub_lbl"]
	var box_style: StyleBox = meta["dark_box"] if is_active else meta["light_box"]
	btn.add_theme_stylebox_override("normal", box_style)
	btn.add_theme_stylebox_override("hover", meta["dark_box"])
	btn.add_theme_stylebox_override("focus", meta["dark_box"])
	btn.add_theme_stylebox_override("pressed", meta["press_box"])
	main_lbl.add_theme_color_override("font_color", UITheme.TEXT_GOLD if is_active else UITheme.TEXT_DARK)
	sub_lbl.add_theme_color_override("font_color", UITheme.TEXT_LIGHT_MUTED if is_active else UITheme.TEXT_MUTED)

func _open_mode_select() -> void:
	menu_card.visible = false
	settings_panel.visible = false
	mode_panel.visible = true
	_set_active_card(_mode_cards, btn_normal)
	btn_normal.grab_focus.call_deferred()

func _open_settings() -> void:
	menu_card.visible = false
	mode_panel.visible = false
	settings_panel.sync_from_manager()
	settings_panel.visible = true
	settings_panel.focus_default()

func _show_main() -> void:
	mode_panel.visible = false
	settings_panel.visible = false
	menu_card.visible = true
	_set_active_card(_main_cards, btn_play)
	btn_play.grab_focus.call_deferred()

func _unhandled_input(event: InputEvent) -> void:
	if (settings_panel.visible or mode_panel.visible) and event.is_action_pressed("ui_cancel"):
		_show_main()
		get_viewport().set_input_as_handled()

class_name SettingsPanel
extends PanelContainer
# Panel pengaturan bersama (dipakai di Main Menu dan Pause Menu):
# ukuran layar, mode layar penuh, serta volume SFX & Musik (BGM) terpisah.

signal closed

var resolution_option: OptionButton
var fullscreen_check: CheckButton
var sfx_slider: HSlider
var sfx_value_label: Label
var music_slider: HSlider
var music_value_label: Label
var back_button: Button

func _ready() -> void:
	UITheme.style_parchment_panel(self, 22, 18)
	custom_minimum_size = Vector2(480, 0)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	add_child(root)

	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	root.add_child(header_bar)

	var title := UITheme.make_title("Pengaturan", 20, true)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_bar.add_child(title)

	# Kartu tampilan layar
	var disp_card := PanelContainer.new()
	UITheme.style_inner_box(disp_card, 12, false)
	root.add_child(disp_card)

	var disp_col := VBoxContainer.new()
	disp_col.add_theme_constant_override("separation", 10)
	disp_card.add_child(disp_col)

	disp_col.add_child(UITheme.make_title("Ukuran Layar (Windowed)", 14, false, false))
	resolution_option = OptionButton.new()
	resolution_option.focus_mode = Control.FOCUS_ALL
	resolution_option.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	for i in GameManager.RESOLUTIONS.size():
		var r: Vector2i = GameManager.RESOLUTIONS[i]
		var label := "%d × %d" % [r.x, r.y]
		if r == Vector2i(1280, 720):
			label += "  (HD)"
		elif r == Vector2i(1920, 1080):
			label += "  (Full HD)"
		resolution_option.add_item(label, i)
	resolution_option.item_selected.connect(_on_resolution_selected)
	disp_col.add_child(resolution_option)

	var fs_row := HBoxContainer.new()
	fs_row.add_theme_constant_override("separation", 12)
	disp_col.add_child(fs_row)
	var fs_label := UITheme.make_body("Mode Layar Penuh (Fullscreen)", 14, false, false, false)
	fs_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	fs_row.add_child(fs_label)
	fullscreen_check = CheckButton.new()
	fullscreen_check.focus_mode = Control.FOCUS_ALL
	fullscreen_check.toggled.connect(_on_fullscreen_toggled)
	fs_row.add_child(fullscreen_check)

	# Kartu volume audio (SFX & Musik terpisah)
	var vol_card := PanelContainer.new()
	UITheme.style_inner_box(vol_card, 12, false)
	root.add_child(vol_card)

	var vol_box := VBoxContainer.new()
	vol_box.add_theme_constant_override("separation", 8)
	vol_card.add_child(vol_box)

	# 1) Volume SFX
	var sfx_header := HBoxContainer.new()
	vol_box.add_child(sfx_header)
	var sfx_lbl := UITheme.make_title("Volume SFX (Langkah, Pintu, Menang/Kalah)", 13, false, false)
	sfx_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	sfx_header.add_child(sfx_lbl)
	sfx_value_label = UITheme.make_title("80%", 13, false, false)
	sfx_value_label.add_theme_color_override("font_color", UITheme.ACCENT_PRIMARY)
	sfx_header.add_child(sfx_value_label)

	sfx_slider = HSlider.new()
	sfx_slider.min_value = 0.0
	sfx_slider.max_value = 100.0
	sfx_slider.step = 5.0
	sfx_slider.focus_mode = Control.FOCUS_ALL
	sfx_slider.value_changed.connect(_on_sfx_changed)
	vol_box.add_child(sfx_slider)

	vol_box.add_child(UITheme.make_divider(false))

	# 2) Volume Musik (BGM)
	var music_header := HBoxContainer.new()
	vol_box.add_child(music_header)
	var music_lbl := UITheme.make_title("Volume Musik (Background Music)", 13, false, false)
	music_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	music_header.add_child(music_lbl)
	music_value_label = UITheme.make_title("65%", 13, false, false)
	music_value_label.add_theme_color_override("font_color", UITheme.ACCENT_PRIMARY)
	music_header.add_child(music_value_label)

	music_slider = HSlider.new()
	music_slider.min_value = 0.0
	music_slider.max_value = 100.0
	music_slider.step = 5.0
	music_slider.focus_mode = Control.FOCUS_ALL
	music_slider.value_changed.connect(_on_music_changed)
	vol_box.add_child(music_slider)

	back_button = Button.new()
	back_button.text = "Simpan & Kembali"
	back_button.custom_minimum_size.y = 40
	UITheme.style_button(back_button, "primary")
	back_button.pressed.connect(func() -> void: closed.emit())
	root.add_child(back_button)

	sync_from_manager()

func focus_default() -> void:
	if resolution_option != null and not resolution_option.disabled:
		resolution_option.grab_focus.call_deferred()
	elif fullscreen_check != null:
		fullscreen_check.grab_focus.call_deferred()
	elif back_button != null:
		back_button.grab_focus.call_deferred()

func sync_from_manager() -> void:
	resolution_option.select(clampi(GameManager.resolution_index, 0, GameManager.RESOLUTIONS.size() - 1))
	fullscreen_check.set_pressed_no_signal(GameManager.fullscreen)
	resolution_option.disabled = GameManager.fullscreen
	var sfx_pct := roundi(GameManager.sfx_volume * 100.0)
	sfx_slider.set_value_no_signal(sfx_pct)
	sfx_value_label.text = "%d%%" % sfx_pct
	var music_pct := roundi(GameManager.music_volume * 100.0)
	music_slider.set_value_no_signal(music_pct)
	music_value_label.text = "%d%%" % music_pct

func _on_resolution_selected(idx: int) -> void:
	GameManager.set_resolution(idx)
	sync_from_manager()

func _on_fullscreen_toggled(enabled: bool) -> void:
	GameManager.set_fullscreen(enabled)
	sync_from_manager()

func _on_sfx_changed(val: float) -> void:
	GameManager.set_sfx_volume(val / 100.0)
	sfx_value_label.text = "%d%%" % roundi(val)

func _on_music_changed(val: float) -> void:
	GameManager.set_music_volume(val / 100.0)
	music_value_label.text = "%d%%" % roundi(val)

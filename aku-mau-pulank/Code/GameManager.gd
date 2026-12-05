extends CanvasLayer
# Autoload "GameManager": mode Normal/Hard (timer 10 menit), pengaturan layar & volume,
# HUD level/timer, menu jeda (Esc), layar Kalah (waktu habis), dan layar Menang.

enum Mode { NORMAL, HARD }

const HARD_TIME_LIMIT := 600.0  # 10 menit
var game_over_return_delay := 3.4  # jeda agar audio gameover.mp3 selesai sebelum kembali ke Main Menu
const SETTINGS_PATH := "user://settings.cfg"
const MAIN_MENU_SCENE := "res://Scene/main_menu.tscn"
const LEVEL_1_SCENE := "res://Scene/game.tscn"
const SFX_GAMEOVER: AudioStream = preload("res://Assets/audio/gameover.mp3")
const SFX_GAMEWIN: AudioStream = preload("res://Assets/audio/Gamewin.mp3")
const LEVEL_BG_TEXTURE: Texture2D = preload("res://Assets/Map/background/O5NY920.jpg")
const RESOLUTIONS: Array[Vector2i] = [
	Vector2i(960, 540),
	Vector2i(1280, 720),
	Vector2i(1600, 900),
	Vector2i(1920, 1080),
]

const LEVEL_LABELS := {
	"Game": "Level 1  •  Galeri Batik",
	"Level2": "Level 2  •  Ruang Aksara",
	"Level3": "Level 3  •  Ruang Pameran",
	"Level4": "Level 4  •  Ruang Sejarah",
}

const LEVEL_HINTS := {
	"Game": {
		"title": "Petunjuk  •  Level 1: Galeri Batik",
		"banner": "Cari 2 batik dari daerah yang diminta di Meja Penyerahan untuk membuka pintu. Tekan [H] atau klik tombol Petunjuk kapan saja.",
		"goal": "Membuka pintu ke Level 2 dengan menyerahkan 2 batik khas dari daerah yang diminta ke Meja Penyerahan.",
		"steps": [
			"Dekati [b]Meja Penyerahan[/b] lalu tekan [b]E[/b] untuk melihat daerah asal dan ciri-ciri 2 batik yang dibutuhkan.",
			"Periksa [b]lemari-lemari[/b] di ruangan (tekan [b]E[/b]) untuk mengambil kain batik ke ransel (maksimal 3 slot).",
			"Tekan [b]I[/b] untuk membuka ransel (atau [b]1–3[/b] untuk memilih slot), lalu amati gambar dan baca deskripsi tiap batik untuk mencocokkannya dengan ciri di meja.",
			"Kembali ke [b]Meja Penyerahan (E)[/b], lalu [b]seret (drag)[/b] kedua batik yang sesuai ke kotak penyerahan. Klik kotak yang terisi bila ingin mengambilnya kembali.",
			"Setelah kedua batik benar, pintu keluar akan terbuka — dekati pintu untuk lanjut ke Level 2.",
		],
		"tip": "Tips: Kamu tidak perlu menebak acak — cocokkan petunjuk motif di meja dengan gambar & deskripsi di ransel [I].",
	},
	"Level2": {
		"title": "Petunjuk  •  Level 2: Ruang Aksara",
		"banner": "Pelajari cerita beraksara di papan ruangan, lalu lengkapi soal di pintu keluar. Tekan [H] atau klik tombol Petunjuk kapan saja.",
		"goal": "Membuka pintu ke Level 3 dengan menjawab soal kalimat beraksara Lampung di Pintu Soal.",
		"steps": [
			"Dekati [b]papan cerita[/b] yang ada di ruangan lalu tekan [b]E[/b] untuk membacanya.",
			"Perhatikan baris [b]aksara[/b] dan teks [b]huruf latin[/b] tepat di bawahnya — setiap kata beraksara berpasangan dengan kata latin di bawahnya.",
			"Dekati [b]Pintu Soal[/b] lalu tekan [b]E[/b] untuk melihat kalimat soal yang memiliki bagian kosong ([b]....[/b]).",
			"Bandingkan bentuk aksara sebelum dan sesudah bagian kosong dengan papan cerita untuk mengetahui kata apa yang hilang.",
			"Ketik kata yang hilang pada setiap kolom soal lalu tekan [b]Jawab Semua[/b]. Jika benar, pintu akan terbuka!",
		],
		"tip": "Tips: Kamu bisa membuka papan cerita dan pintu soal berulang kali untuk membandingkan bentuk aksaranya dengan teliti.",
	},
	"Level3": {
		"title": "Petunjuk  •  Level 3: Ruang Pameran",
		"banner": "Label karya pameran error dan kata-katanya berubah warna! Cari kertas kode dan baca semua label untuk menemukan 3 digit kode pintu. Tekan [H] untuk panduan.",
		"goal": "Menemukan 3 angka kode rahasia untuk dimasukkan ke Panel Kode di samping pintu keluar.",
		"steps": [
			"Cari [b]3 Kertas Kode[/b] yang tersebar di sudut ruangan, lantai, atau terselip di dalam label karya (tekan [b]E[/b] untuk mengambil; jika terselip di label, klik [b]Ambil kertas terselip[/b]).",
			"Tiap kertas kode memberi tahu [b]urutan digit (1, 2, atau 3)[/b] dan [b]warna kata[/b] yang harus dihitung.",
			"Baca [b]semua 7 label karya[/b] (patung dan lukisan, tekan [b]E[/b]). Perhatikan kata-kata yang berwarna selain hitam.",
			"Tekan [b]N[/b] kapan saja untuk membuka [b]Catatan[/b] — kertas kode yang ditemukan serta jumlah kata berwarna per label otomatis tercatat di sana.",
			"[b]Jumlahkan[/b] banyak kata sesuai warna pada tiap kertas kode dari [b]semua label[/b] untuk mendapat masing-masing digit, lalu masukkan ke [b]Panel Kode (E)[/b] di samping pintu.",
		],
		"tip": "Tips: Ada juga kertas catatan teknisi di sekitar ruangan yang menjelaskan contoh cara membaca kotak kode & kamus warna.",
	},
	"Level4": {
		"title": "Petunjuk  •  Level 4: Ruang Sejarah",
		"banner": "Kertas deskripsi sejarah berceceran di ruangan! Ambil kertas deskripsi lalu pasangkan dengan lukisan sejarah yang tepat. Tekan [H] untuk panduan.",
		"goal": "Mencocokkan semua lukisan sejarah dengan kertas deskripsi yang sesuai agar pintu keluar terbuka.",
		"steps": [
			"Jelajahi ruangan dan ambil semua [b]kertas deskripsi[/b] yang tersebar di lantai maupun sudut ruangan (dekati lalu tekan [b]E[/b]).",
			"Tekan [b]N[/b] kapan saja untuk membaca daftar kertas deskripsi yang sedang kamu bawa.",
			"Dekati [b]lukisan sejarah[/b] di ruangan lalu tekan [b]E[/b] untuk membuka dan mengamati gambarnya.",
			"Pilih kertas deskripsi yang paling sesuai dengan gambar lukisan tersebut dari daftar di bawah gambar, lalu klik [b]Pasangkan Deskripsi Ini[/b].",
			"Cocokkan seluruh lukisan sejarah hingga tuntas agar pintu keluar terbuka dan kamu bisa pulang!",
		],
		"tip": "Tips: Perhatikan detail tokoh, benda, atau peristiwa pada gambar lukisan lalu cari kata kunci yang cocok di kertas deskripsi.",
	},
}

var mode: Mode = Mode.NORMAL
var is_run_active := false
var time_remaining: float = HARD_TIME_LIMIT
var elapsed_time: float = 0.0
var is_game_over := false
var is_victory := false
var is_paused_menu := false
var is_hint_open := false
var _hint_was_paused := false
var _current_scene_name := ""

# Pengaturan
var resolution_index: int = 1  # default 1280x720
var fullscreen: bool = false
var master_volume: float = 0.8

var _last_scene: Node
var _in_gameplay := false

# Background statis & Audio SFX
var _bg_layer: CanvasLayer
var _bg_rect: TextureRect
var _sfx_player: AudioStreamPlayer

# HUD
var _hud_root: Control
var _level_label: Label
var _mode_label: Label
var _hint_btn: Button
var _timer_panel: PanelContainer
var _timer_label: Label
var _intro_banner: PanelContainer
var _intro_banner_label: Label
var _intro_banner_tween: Tween

# Overlays (Pause / Settings / Hint / Game Over / Victory)
var _backdrop: ColorRect
var _hint_panel: PanelContainer
var _hint_title: Label
var _hint_goal: RichTextLabel
var _hint_steps: RichTextLabel
var _hint_tip: Label
var _pause_panel: PanelContainer
var _pause_info_label: Label
var _settings_panel: SettingsPanel
var _end_panel: PanelContainer
var _end_title: Label
var _end_subtitle: Label
var _end_stats: Label
var _end_retry_btn: Button

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	load_settings()
	apply_settings()
	_build_background()
	_build_audio()
	_build_hud()
	_build_overlays()
	if get_tree().has_signal("scene_changed"):
		get_tree().connect("scene_changed", func() -> void: _sync_scene(get_tree().current_scene))
	get_tree().root.child_entered_tree.connect(func(_n: Node) -> void: _sync_scene.call_deferred(get_tree().current_scene))
	_sync_scene(get_tree().current_scene)

func _process(delta: float) -> void:
	var cs := get_tree().current_scene
	if cs != _last_scene:
		_sync_scene(cs)

	if _in_gameplay and is_run_active and not is_paused_menu and not is_game_over and not is_victory:
		elapsed_time += delta
		if mode == Mode.HARD:
			time_remaining = maxf(0.0, time_remaining - delta)
			_update_timer_ui()
			if time_remaining <= 0.0:
				trigger_game_over()

# ---------------------------------------------------------------- Alur permainan

func start_game(selected_mode: Mode) -> void:
	mode = selected_mode
	is_run_active = true
	time_remaining = HARD_TIME_LIMIT
	elapsed_time = 0.0
	is_game_over = false
	is_victory = false
	stop_sfx()
	_hide_all_overlays()
	Inventory.clear()
	get_tree().paused = false
	_update_timer_ui()
	get_tree().change_scene_to_file(LEVEL_1_SCENE)

func return_to_main_menu() -> void:
	is_run_active = false
	is_game_over = false
	is_victory = false
	stop_sfx()
	_hide_all_overlays()
	Inventory.clear()
	InventoryUI.close()
	StoryUI.close()
	get_tree().paused = false
	get_tree().change_scene_to_file(MAIN_MENU_SCENE)

func complete_game() -> void:
	if is_victory or is_game_over:
		return
	is_victory = true
	is_run_active = false
	_hide_all_overlays()
	_end_title.text = "Selamat! Kamu Berhasil Pulang!"
	_end_title.add_theme_color_override("font_color", UITheme.TEXT_GOLD)
	_end_subtitle.text = "Semua 4 ruangan museum telah berhasil kamu pecahkan."
	var mode_text := "Hard (10 Menit)" if mode == Mode.HARD else "Normal"
	var stats := "Mode: %s\nWaktu tempuh: %s" % [mode_text, format_time(elapsed_time)]
	if mode == Mode.HARD:
		stats += "\nSisa waktu: %s" % format_time(time_remaining)
	_end_stats.text = stats
	_end_retry_btn.visible = true
	_end_retry_btn.text = "Main Lagi"
	_backdrop.visible = true
	_end_panel.visible = true
	play_sfx(SFX_GAMEWIN)
	get_tree().paused = true

func trigger_game_over() -> void:
	if is_game_over or is_victory:
		return
	is_game_over = true
	is_run_active = false
	_hide_all_overlays()
	InventoryUI.close()
	StoryUI.close()
	_close_level_uis()
	_end_title.text = "Yah tertangkap"
	_end_title.add_theme_color_override("font_color", UITheme.TEXT_DANGER)
	_end_subtitle.text = "Waktu 10 menit habis sebelum semua level selesai. Kembali ke Menu Utama..."
	_end_stats.text = "Mode: Hard (10 Menit)\nTerhenti di: %s" % _level_label.text
	_end_retry_btn.visible = false
	_backdrop.visible = true
	_end_panel.visible = true
	play_sfx(SFX_GAMEOVER)
	get_tree().paused = true
	_auto_return_to_menu()

func _auto_return_to_menu() -> void:
	await get_tree().create_timer(game_over_return_delay, true).timeout
	if is_game_over:
		return_to_main_menu()

# ---------------------------------------------------------------- Petunjuk (Hint) per Level

func toggle_hint() -> void:
	if is_hint_open:
		close_hint()
	else:
		open_hint()

func open_hint() -> void:
	if is_hint_open or not _in_gameplay or is_game_over or is_victory or is_paused_menu:
		return
	if not LEVEL_HINTS.has(_current_scene_name):
		return
	var data: Dictionary = LEVEL_HINTS[_current_scene_name]
	_hint_title.text = String(data["title"])
	_hint_goal.text = "[b]Tujuan:[/b]  %s" % String(data["goal"])
	var lines: PackedStringArray = []
	var steps: Array = data["steps"]
	for i in steps.size():
		lines.append("[b]%d.[/b] %s" % [i + 1, String(steps[i])])
	_hint_steps.text = "\n".join(lines)
	_hint_tip.text = String(data["tip"])
	hide_intro_banner()
	_hint_was_paused = get_tree().paused
	is_hint_open = true
	_backdrop.visible = true
	_hint_panel.visible = true
	get_tree().paused = true

func close_hint() -> void:
	if not is_hint_open:
		return
	is_hint_open = false
	_backdrop.visible = false
	_hint_panel.visible = false
	get_tree().paused = _hint_was_paused

func show_intro_banner(scene_name: String) -> void:
	if _intro_banner == null or not LEVEL_HINTS.has(scene_name):
		return
	if _intro_banner_tween != null and _intro_banner_tween.is_valid():
		_intro_banner_tween.kill()
	_intro_banner_label.text = String(LEVEL_HINTS[scene_name]["banner"])
	_intro_banner.modulate.a = 1.0
	_intro_banner.visible = true
	_intro_banner_tween = create_tween()
	_intro_banner_tween.tween_interval(6.5)
	_intro_banner_tween.tween_property(_intro_banner, "modulate:a", 0.0, 1.0)
	_intro_banner_tween.tween_callback(_intro_banner.hide)

func hide_intro_banner() -> void:
	if _intro_banner_tween != null and _intro_banner_tween.is_valid():
		_intro_banner_tween.kill()
	if _intro_banner != null:
		_intro_banner.visible = false

# ---------------------------------------------------------------- Pause (Esc)

func open_pause() -> void:
	if not _in_gameplay or is_game_over or is_victory:
		return
	if is_hint_open:
		close_hint()
	hide_intro_banner()
	is_paused_menu = true
	_pause_info_label.text = "%s  •  Mode %s" % [
		_level_label.text,
		"Hard (%s)" % format_time(time_remaining) if (is_run_active and mode == Mode.HARD) else "Normal"
	]
	_backdrop.visible = true
	_pause_panel.visible = true
	_settings_panel.visible = false
	get_tree().paused = true

func close_pause() -> void:
	if not is_paused_menu:
		return
	is_paused_menu = false
	_backdrop.visible = false
	_pause_panel.visible = false
	_settings_panel.visible = false
	get_tree().paused = false

func _open_pause_settings() -> void:
	_pause_panel.visible = false
	_settings_panel.sync_from_manager()
	_settings_panel.visible = true

func _close_pause_settings() -> void:
	_settings_panel.visible = false
	_pause_panel.visible = true

func _input(event: InputEvent) -> void:
	if not is_hint_open:
		return
	if event.is_action_pressed("ui_cancel"):
		close_hint()
		get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_H:
		close_hint()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode == KEY_H:
		if _in_gameplay and not is_game_over and not is_victory and not is_paused_menu and not is_hint_open:
			var focused := get_viewport().gui_get_focus_owner()
			if not (focused is LineEdit) and not (focused is TextEdit):
				open_hint()
				get_viewport().set_input_as_handled()
				return
	if not event.is_action_pressed("ui_cancel"):
		return
	if _settings_panel.visible and is_paused_menu:
		_close_pause_settings()
		get_viewport().set_input_as_handled()
		return
	if is_paused_menu:
		close_pause()
		get_viewport().set_input_as_handled()
		return
	if not _in_gameplay or is_game_over or is_victory:
		return
	if _is_other_ui_open() or get_tree().paused:
		return
	open_pause()
	get_viewport().set_input_as_handled()

func _is_other_ui_open() -> bool:
	if InventoryUI.panel != null and InventoryUI.panel.visible:
		return true
	if StoryUI.panel != null and StoryUI.panel.visible:
		return true
	for n in get_tree().get_nodes_in_group("level3_ui"):
		if n.has_method("sedang_terbuka") and n.sedang_terbuka():
			return true
	for n in get_tree().get_nodes_in_group("sejarah_ui"):
		if n.has_method("sedang_terbuka") and n.sedang_terbuka():
			return true
	return false

func _close_level_uis() -> void:
	for n in get_tree().get_nodes_in_group("level3_ui"):
		if n.has_method("tutup"):
			n.tutup()
	for n in get_tree().get_nodes_in_group("sejarah_ui"):
		if n.has_method("tutup"):
			n.tutup()

# ---------------------------------------------------------------- Pengaturan Layar & Volume

func set_resolution(idx: int) -> void:
	resolution_index = clampi(idx, 0, RESOLUTIONS.size() - 1)
	apply_settings()
	save_settings()

func set_fullscreen(enabled: bool) -> void:
	fullscreen = enabled
	apply_settings()
	save_settings()

func set_volume(linear_value: float) -> void:
	master_volume = clampf(linear_value, 0.0, 1.0)
	_apply_audio()
	save_settings()

func apply_settings() -> void:
	_apply_audio()
	_apply_display()

func _apply_audio() -> void:
	var bus := AudioServer.get_bus_index("Master")
	if bus < 0:
		return
	if master_volume <= 0.001:
		AudioServer.set_bus_mute(bus, true)
		AudioServer.set_bus_volume_db(bus, -80.0)
	else:
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, linear_to_db(master_volume))

func _apply_display() -> void:
	if DisplayServer.get_name() == "headless":
		return
	if fullscreen:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
		var target: Vector2i = RESOLUTIONS[clampi(resolution_index, 0, RESOLUTIONS.size() - 1)]
		DisplayServer.window_set_size(target)
		var screen := DisplayServer.window_get_current_screen()
		var usable := DisplayServer.screen_get_usable_rect(screen)
		@warning_ignore("integer_division")
		var pos := usable.position + (usable.size - target) / 2
		DisplayServer.window_set_position(pos)

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("display", "resolution_index", resolution_index)
	cfg.set_value("display", "fullscreen", fullscreen)
	cfg.set_value("audio", "master_volume", master_volume)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	resolution_index = clampi(int(cfg.get_value("display", "resolution_index", 1)), 0, RESOLUTIONS.size() - 1)
	fullscreen = bool(cfg.get_value("display", "fullscreen", false))
	master_volume = clampf(float(cfg.get_value("audio", "master_volume", 0.8)), 0.0, 1.0)

static func format_time(seconds: float) -> String:
	var total := ceili(maxf(0.0, seconds))
	@warning_ignore("integer_division")
	var mins := total / 60
	var secs := total % 60
	return "%02d:%02d" % [mins, secs]

# ---------------------------------------------------------------- Sinkronisasi scene & UI

func _sync_scene(scene: Node) -> void:
	var prev_scene := _last_scene
	_last_scene = scene
	var scene_name: String = String(scene.name) if scene != null else ""
	_current_scene_name = scene_name
	_in_gameplay = LEVEL_LABELS.has(scene_name)
	_hud_root.visible = _in_gameplay
	if _bg_layer != null:
		_bg_layer.visible = _in_gameplay
	if is_hint_open:
		is_hint_open = false
		_hint_panel.visible = false
		_backdrop.visible = false
		get_tree().paused = false
	if _in_gameplay:
		_level_label.text = LEVEL_LABELS[scene_name]
		_mode_label.text = "[Esc] Jeda"
		_timer_panel.visible = is_run_active and mode == Mode.HARD
		_update_timer_ui()
		InventoryUI.set_hotbar_visible(scene_name == "Game")
		if scene != prev_scene:
			show_intro_banner(scene_name)
	else:
		hide_intro_banner()
		InventoryUI.set_hotbar_visible(false)

func _update_timer_ui() -> void:
	if _timer_label == null:
		return
	_timer_label.text = "WAKTU  %s" % format_time(time_remaining)
	if time_remaining <= 60.0:
		_timer_label.add_theme_color_override("font_color", UITheme.TEXT_DANGER)
		UITheme.style_hud_pill(_timer_panel, UITheme.TEXT_DANGER)
	elif time_remaining <= 120.0:
		_timer_label.add_theme_color_override("font_color", UITheme.TEXT_WARN)
		UITheme.style_hud_pill(_timer_panel, UITheme.TEXT_WARN)
	else:
		_timer_label.add_theme_color_override("font_color", UITheme.TEXT_GOLD)
		UITheme.style_hud_pill(_timer_panel, UITheme.BORDER_GOLD)

func _hide_all_overlays() -> void:
	is_paused_menu = false
	is_hint_open = false
	_backdrop.visible = false
	_hint_panel.visible = false
	_pause_panel.visible = false
	_settings_panel.visible = false
	_end_panel.visible = false
	hide_intro_banner()

# ---------------------------------------------------------------- Pembangun UI

func _build_background() -> void:
	_bg_layer = CanvasLayer.new()
	_bg_layer.name = "StaticLevelBackground"
	_bg_layer.layer = -100   # di belakang seluruh world 2D, tetap diam saat Camera2D bergerak
	_bg_layer.visible = false
	add_child(_bg_layer)

	_bg_rect = TextureRect.new()
	_bg_rect.texture = LEVEL_BG_TEXTURE
	_bg_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_bg_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_bg_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_bg_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_bg_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_layer.add_child(_bg_rect)

func _build_audio() -> void:
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "GameSfxAudio"
	_sfx_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_sfx_player)

func play_sfx(stream: AudioStream) -> void:
	if _sfx_player == null or stream == null:
		return
	_sfx_player.stop()
	_sfx_player.stream = stream
	_sfx_player.play()

func stop_sfx() -> void:
	if _sfx_player != null:
		_sfx_player.stop()

func _build_hud() -> void:
	_hud_root = Control.new()
	_hud_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.visible = false
	add_child(_hud_root)

	# Kiri atas: pil info level + tombol indikator Petunjuk [H]
	var top_left_row := HBoxContainer.new()
	top_left_row.position = Vector2(16, 16)
	top_left_row.add_theme_constant_override("separation", 10)
	top_left_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(top_left_row)

	var left_pill := PanelContainer.new()
	UITheme.style_hud_pill(left_pill)
	left_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_left_row.add_child(left_pill)

	var left_row := HBoxContainer.new()
	left_row.add_theme_constant_override("separation", 14)
	left_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	left_pill.add_child(left_row)

	_level_label = UITheme.make_title("Level 1", 15, true, false)
	left_row.add_child(_level_label)

	_mode_label = UITheme.make_body("[Esc] Jeda", 13, true, true, false)
	left_row.add_child(_mode_label)

	_hint_btn = Button.new()
	_hint_btn.text = "?  Petunjuk [H]"
	_hint_btn.tooltip_text = "Buka petunjuk cara menyelesaikan level ini (tekan H)"
	_hint_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_hint_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_button(_hint_btn, "primary")
	_hint_btn.pressed.connect(toggle_hint)
	top_left_row.add_child(_hint_btn)

	# Kanan atas: Timer Mode Hard
	_timer_panel = PanelContainer.new()
	UITheme.style_hud_pill(_timer_panel)
	_timer_panel.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_timer_panel.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_timer_panel.offset_right = -16
	_timer_panel.offset_top = 16
	_timer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_panel.visible = false
	_hud_root.add_child(_timer_panel)

	_timer_label = UITheme.make_title("WAKTU  10:00", 18, true, false)
	_timer_panel.add_child(_timer_label)

	# Banner petunjuk singkat di awal setiap level (memudar otomatis)
	_intro_banner = PanelContainer.new()
	_intro_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.style_dark_panel(_intro_banner, 18, 12)
	_intro_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_intro_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_intro_banner.grow_vertical = Control.GROW_DIRECTION_END
	_intro_banner.offset_top = 74
	_intro_banner.offset_bottom = 74
	_intro_banner.visible = false
	_hud_root.add_child(_intro_banner)

	_intro_banner_label = UITheme.make_body("", 14, false, true)
	_intro_banner_label.custom_minimum_size.x = 560
	_intro_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_banner.add_child(_intro_banner_label)

func _build_overlays() -> void:
	_backdrop = UITheme.make_backdrop()
	add_child(_backdrop)

	# --- Panel Petunjuk (Hint) ---
	_hint_panel = PanelContainer.new()
	_hint_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_hint_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hint_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_hint_panel.visible = false
	UITheme.style_parchment_panel(_hint_panel, 24, 18)
	add_child(_hint_panel)

	var h_col := VBoxContainer.new()
	h_col.add_theme_constant_override("separation", 10)
	h_col.custom_minimum_size.x = 600
	_hint_panel.add_child(h_col)

	var h_head := HBoxContainer.new()
	h_col.add_child(h_head)
	_hint_title = UITheme.make_title("Petunjuk Level", 20, false, false)
	_hint_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_head.add_child(_hint_title)
	var h_close_hint := UITheme.make_body("H / Esc untuk menutup", 12, true, false, false)
	h_close_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h_head.add_child(h_close_hint)
	h_col.add_child(UITheme.make_divider(false))

	var goal_card := PanelContainer.new()
	UITheme.style_inner_box(goal_card, 10, false)
	h_col.add_child(goal_card)
	_hint_goal = RichTextLabel.new()
	_hint_goal.bbcode_enabled = true
	_hint_goal.fit_content = true
	_hint_goal.scroll_active = false
	_hint_goal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hint_goal.custom_minimum_size.x = 576
	_hint_goal.add_theme_font_size_override("normal_font_size", 14)
	_hint_goal.add_theme_font_size_override("bold_font_size", 14)
	_hint_goal.add_theme_color_override("default_color", UITheme.TEXT_DARK)
	goal_card.add_child(_hint_goal)

	var steps_heading := UITheme.make_title("Cara Menyelesaikan:", 15, false, false)
	h_col.add_child(steps_heading)

	var steps_card := PanelContainer.new()
	steps_card.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.99, 0.975, 0.94, 1.0), UITheme.BORDER_SOFT, 1, 10, 14, 12))
	h_col.add_child(steps_card)
	_hint_steps = RichTextLabel.new()
	_hint_steps.bbcode_enabled = true
	_hint_steps.fit_content = true
	_hint_steps.scroll_active = false
	_hint_steps.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hint_steps.custom_minimum_size.x = 572
	_hint_steps.add_theme_font_size_override("normal_font_size", 14)
	_hint_steps.add_theme_font_size_override("bold_font_size", 14)
	_hint_steps.add_theme_color_override("default_color", UITheme.TEXT_DARK)
	steps_card.add_child(_hint_steps)

	_hint_tip = UITheme.make_body("", 13, true, false)
	_hint_tip.custom_minimum_size.x = 590
	h_col.add_child(_hint_tip)

	var h_ok := Button.new()
	h_ok.text = "Mengerti"
	h_ok.custom_minimum_size.y = 38
	UITheme.style_button(h_ok, "primary")
	h_ok.pressed.connect(close_hint)
	h_col.add_child(h_ok)

	# --- Panel Pause ---
	_pause_panel = PanelContainer.new()
	_pause_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_pause_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_pause_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_pause_panel.custom_minimum_size = Vector2(360, 0)
	_pause_panel.visible = false
	UITheme.style_dark_panel(_pause_panel, 28, 24)
	add_child(_pause_panel)

	var p_col := VBoxContainer.new()
	p_col.add_theme_constant_override("separation", 12)
	_pause_panel.add_child(p_col)

	var p_title := UITheme.make_title("Permainan Dijeda", 24, true)
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_col.add_child(p_title)

	_pause_info_label = UITheme.make_body("", 13, true, true)
	_pause_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_col.add_child(_pause_info_label)
	p_col.add_child(UITheme.make_divider(true))

	var btn_resume := Button.new()
	btn_resume.text = "Lanjutkan"
	UITheme.style_button(btn_resume, "primary")
	btn_resume.pressed.connect(close_pause)
	p_col.add_child(btn_resume)

	var btn_restart := Button.new()
	btn_restart.text = "Ulangi dari Level 1"
	UITheme.style_button(btn_restart, "secondary")
	btn_restart.pressed.connect(func() -> void: start_game(mode))
	p_col.add_child(btn_restart)

	var btn_settings := Button.new()
	btn_settings.text = "Pengaturan"
	UITheme.style_button(btn_settings, "secondary")
	btn_settings.pressed.connect(_open_pause_settings)
	p_col.add_child(btn_settings)

	var btn_menu := Button.new()
	btn_menu.text = "Kembali ke Menu Utama"
	UITheme.style_button(btn_menu, "danger")
	btn_menu.pressed.connect(return_to_main_menu)
	p_col.add_child(btn_menu)

	# --- Panel Settings (dalam Pause) ---
	_settings_panel = SettingsPanel.new()
	_settings_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_settings_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_settings_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_settings_panel.visible = false
	_settings_panel.closed.connect(_close_pause_settings)
	add_child(_settings_panel)

	# --- Panel End (Victory / Game Over) ---
	_end_panel = PanelContainer.new()
	_end_panel.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	_end_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_end_panel.grow_vertical = Control.GROW_DIRECTION_BOTH
	_end_panel.custom_minimum_size = Vector2(440, 0)
	_end_panel.visible = false
	UITheme.style_dark_panel(_end_panel, 30, 26)
	add_child(_end_panel)

	var e_col := VBoxContainer.new()
	e_col.add_theme_constant_override("separation", 14)
	_end_panel.add_child(e_col)

	_end_title = UITheme.make_title("", 26, true)
	_end_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e_col.add_child(_end_title)

	_end_subtitle = UITheme.make_body("", 15, false, true)
	_end_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	e_col.add_child(_end_subtitle)

	var stats_box := PanelContainer.new()
	UITheme.style_inner_box(stats_box, 14, true)
	e_col.add_child(stats_box)
	_end_stats = UITheme.make_body("", 15, false, true)
	_end_stats.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_box.add_child(_end_stats)

	var e_btns := HBoxContainer.new()
	e_btns.add_theme_constant_override("separation", 12)
	e_col.add_child(e_btns)

	_end_retry_btn = Button.new()
	_end_retry_btn.text = "Main Lagi"
	_end_retry_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(_end_retry_btn, "primary")
	_end_retry_btn.pressed.connect(func() -> void: start_game(mode))
	e_btns.add_child(_end_retry_btn)

	var e_menu_btn := Button.new()
	e_menu_btn.text = "Menu Utama"
	e_menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(e_menu_btn, "secondary")
	e_menu_btn.pressed.connect(return_to_main_menu)
	e_btns.add_child(e_menu_btn)

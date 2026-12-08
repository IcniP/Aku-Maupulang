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
const SFX_DOOR_CLICK: AudioStream = preload("res://Assets/audio/Click sound.mp3")
const LEVEL_BG_TEXTURE: Texture2D = preload("res://Assets/Map/background/O5NY920.jpg")
const BUS_SFX := &"SFX"
const BUS_MUSIC := &"Music"
const BGM_FOLDER := "res://Assets/bgaudio"
const MAIN_MENU_BGM_FILE := "daylight diner.mp3"

enum BgmMode { NONE, MENU, GAMEPLAY }

const PROLOGUE_SLIDES: Array[Dictionary] = [
	{
		"heading": "TAHUN 2067",
		"body": "Benda-benda bersejarah Indonesia kini telah menjadi artefak yang sangat langka dan bernilai tinggi.",
	},
	{
		"heading": "PENYUSUPAN DI MUSEUM NUSANTARA",
		"body": "Sebagai seorang pencuri yang mengincar harta langka tersebut, kamu menyusup ke dalam museum bertema sejarah Indonesia.",
	},
	{
		"heading": "JEBAKAN AKTIF",
		"body": "Namun tepat saat kamu mencoba mengambil benda pameran, seluruh pintu museum tiba-tiba terkunci rapat!",
	},
	{
		"heading": "MISI KABUR",
		"body": "Satu-satunya jalan keluar adalah memecahkan teka-teki di setiap ruangan budaya.\nKamu harus segera kabur dari museum ini!",
	},
]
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
		"banner": "Ambil kertas deskripsi, pasang ke lukisan sejarah, lalu periksa jumlah benarnya di Panel Cek Jawaban di samping pintu (butuh 6/6 benar). Tekan [H] untuk panduan.",
		"goal": "Memasangkan seluruh 6 lukisan sejarah dengan deskripsi yang benar dan memverifikasinya (6/6 benar) di Panel Cek Jawaban di samping pintu keluar.",
		"steps": [
			"Jelajahi ruangan dan ambil semua [b]kertas deskripsi[/b] yang tersebar di lantai maupun sudut ruangan (dekati lalu tekan [b]E[/b]).",
			"Tekan [b]N[/b] kapan saja untuk membaca ulang daftar kertas deskripsi yang sedang kamu bawa.",
			"Dekati [b]lukisan sejarah[/b] lalu tekan [b]E[/b] untuk melihat gambarnya, kemudian pasangkan kertas deskripsi yang kamu anggap cocok. [i](Tidak langsung diberi tahu benar atau salah.)[/i]",
			"Deskripsi yang sudah dipasang selalu bisa kamu [b]Ambil Kembali[/b] kapan saja untuk ditukar ke lukisan lain.",
			"Dekati [b]Panel Cek Jawaban[/b] di samping pintu keluar lalu tekan [b]E[/b] untuk mengetahui berapa pasangan yang benar dari 6. Capai [b]6/6 Benar[/b] untuk membuka pintu keluar!",
		],
		"tip": "Tips: Manfaatkan angka hasil cek (misalnya 4/6 benar) untuk menukar pasangan yang masih kamu ragukan secara bertahap.",
	},
}

const LEVEL_KEYBINDS := {
	"Game": [
		["WASD", "Jalan"],
		["E", "Interaksi"],
		["I", "Buka Ransel"],
		["1-3", "Pilih Slot"],
		["H", "Petunjuk"],
		["Esc", "Jeda"],
	],
	"Level2": [
		["WASD", "Jalan"],
		["E", "Interaksi / Baca"],
		["H", "Petunjuk"],
		["Esc", "Jeda"],
	],
	"Level3": [
		["WASD", "Jalan"],
		["E", "Interaksi / Baca"],
		["N", "Baca Catatan"],
		["H", "Petunjuk"],
		["Esc", "Jeda"],
	],
	"Level4": [
		["WASD", "Jalan"],
		["E", "Interaksi / Baca"],
		["N", "Baca Kertas"],
		["H", "Petunjuk"],
		["Esc", "Jeda"],
	],
}

const LEVEL_KEYBINDS_GAMEPAD := {
	"Game": [
		["L-Stick", "Jalan"],
		["A", "Interaksi"],
		["X", "Buka Ransel"],
		["LB/RB", "Pilih Slot"],
		["Y", "Petunjuk"],
		["Start", "Jeda"],
	],
	"Level2": [
		["L-Stick", "Jalan"],
		["A", "Interaksi / Baca"],
		["Y", "Petunjuk"],
		["Start", "Jeda"],
	],
	"Level3": [
		["L-Stick", "Jalan"],
		["A", "Interaksi / Baca"],
		["X", "Baca Catatan"],
		["Y", "Petunjuk"],
		["Start", "Jeda"],
	],
	"Level4": [
		["L-Stick", "Jalan"],
		["A", "Interaksi / Baca"],
		["X", "Baca Kertas"],
		["Y", "Petunjuk"],
		["Start", "Jeda"],
	],
}

signal input_mode_changed(is_gamepad: bool)

var using_gamepad := false
var mode: Mode = Mode.NORMAL
var is_run_active := false
var time_remaining: float = HARD_TIME_LIMIT
var elapsed_time: float = 0.0
var is_game_over := false
var is_victory := false
var is_paused_menu := false
var is_hint_open := false
var is_prologue_active := false
var _hint_was_paused := false
var _current_scene_name := ""

# Pengaturan
var resolution_index: int = 1  # default 1280x720
var fullscreen: bool = false
var sfx_volume: float = 0.8
var music_volume: float = 0.65

var _last_scene: Node
var _in_gameplay := false

# Background statis & Audio (SFX + BGM Main Menu khusus + BGM random gameplay)
var _bg_layer: CanvasLayer
var _bg_rect: TextureRect
var _sfx_player: AudioStreamPlayer
var _bgm_player: AudioStreamPlayer
var _menu_bgm: AudioStream
var _bgm_tracks: Array[AudioStream] = []
var _bgm_queue: Array[int] = []
var _bgm_last_idx: int = -1
var _bgm_mode: BgmMode = BgmMode.NONE

# Prolog layar hitam fade-in / fade-out
var _prologue_root: ColorRect
var _prologue_box: VBoxContainer
var _prologue_heading: Label
var _prologue_body: Label
var _prologue_tween: Tween
var _prologue_slide_idx: int = 0
var _prologue_finishing := false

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
var _keybind_panel: PanelContainer
var _keybind_grid: GridContainer

# Overlays (Pause / Settings / Hint / Game Over / Victory)
var _backdrop: ColorRect
var _hint_panel: PanelContainer
var _hint_title: Label
var _hint_close_hint: Label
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
var _prologue_skip_hint: Label

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_setup_controller_actions()
	_ensure_audio_buses()
	load_settings()
	apply_settings()
	_build_background()
	_build_audio()
	_build_hud()
	_build_overlays()
	_build_prologue()
	if get_tree().has_signal("scene_changed"):
		get_tree().connect("scene_changed", func() -> void: _sync_scene(get_tree().current_scene))
	get_tree().root.child_entered_tree.connect(func(_n: Node) -> void: _sync_scene.call_deferred(get_tree().current_scene))
	_sync_scene(get_tree().current_scene)

func _setup_controller_actions() -> void:
	# Daftarkan dukungan gamepad (Xbox / PlayStation / Generic SDL) ke seluruh aksi gerak & interaksi.
	_add_joy_axis("left", JOY_AXIS_LEFT_X, -1.0)
	_add_joy_axis("right", JOY_AXIS_LEFT_X, 1.0)
	_add_joy_axis("top", JOY_AXIS_LEFT_Y, -1.0)
	_add_joy_axis("bottom", JOY_AXIS_LEFT_Y, 1.0)
	_add_joy_btn("left", JOY_BUTTON_DPAD_LEFT)
	_add_joy_btn("right", JOY_BUTTON_DPAD_RIGHT)
	_add_joy_btn("top", JOY_BUTTON_DPAD_UP)
	_add_joy_btn("bottom", JOY_BUTTON_DPAD_DOWN)
	_add_key("left", KEY_LEFT)
	_add_key("right", KEY_RIGHT)
	_add_key("top", KEY_UP)
	_add_key("bottom", KEY_DOWN)
	_add_joy_btn("interact", JOY_BUTTON_A)

	# Aksi terpadu untuk keyboard + controller
	_ensure_action("game_pause", KEY_ESCAPE, JOY_BUTTON_START)
	_ensure_action("game_hint", KEY_H, JOY_BUTTON_Y)
	_ensure_action("game_bag", KEY_I, JOY_BUTTON_X)
	_ensure_action("game_notes", KEY_N, JOY_BUTTON_X)
	_ensure_action("slot_prev", KEY_NONE, JOY_BUTTON_LEFT_SHOULDER)
	_ensure_action("slot_next", KEY_NONE, JOY_BUTTON_RIGHT_SHOULDER)

func _ensure_action(action_name: String, keycode: Key, joy_btn: JoyButton) -> void:
	if not InputMap.has_action(action_name):
		InputMap.add_action(action_name)
	if keycode != KEY_NONE:
		_add_key(action_name, keycode)
	if joy_btn != JOY_BUTTON_INVALID:
		_add_joy_btn(action_name, joy_btn)

func _add_key(action_name: String, keycode: Key) -> void:
	if not InputMap.has_action(action_name):
		return
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventKey and (ev.physical_keycode == keycode or ev.keycode == keycode):
			return
	var k := InputEventKey.new()
	k.physical_keycode = keycode
	InputMap.action_add_event(action_name, k)

func _add_joy_btn(action_name: String, btn: JoyButton) -> void:
	if not InputMap.has_action(action_name):
		return
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventJoypadButton and ev.button_index == btn:
			return
	var jb := InputEventJoypadButton.new()
	jb.button_index = btn
	InputMap.action_add_event(action_name, jb)

func _add_joy_axis(action_name: String, axis: JoyAxis, axis_val: float) -> void:
	if not InputMap.has_action(action_name):
		return
	for ev in InputMap.action_get_events(action_name):
		if ev is InputEventJoypadMotion and ev.axis == axis and signf(ev.axis_value) == signf(axis_val):
			return
	var jm := InputEventJoypadMotion.new()
	jm.axis = axis
	jm.axis_value = axis_val
	InputMap.action_add_event(action_name, jm)

func _set_using_gamepad(flag: bool) -> void:
	if using_gamepad == flag:
		return
	using_gamepad = flag
	_refresh_input_hints()
	input_mode_changed.emit(flag)

func _refresh_input_hints() -> void:
	if _mode_label != null:
		_mode_label.text = "[Start] Jeda" if using_gamepad else "[Esc] Jeda"
	if _hint_btn != null:
		_hint_btn.text = "?  Petunjuk [Y]" if using_gamepad else "?  Petunjuk [H]"
	if _hint_close_hint != null:
		_hint_close_hint.text = "Y / B untuk menutup" if using_gamepad else "H / Esc untuk menutup"
	if _prologue_skip_hint != null:
		_prologue_skip_hint.text = "[A] Lanjut   •   [B / Start] Lewati" if using_gamepad else "[Spasi / Klik] Lanjut   •   [Esc] Lewati"
	if _current_scene_name != "":
		_update_keybinds(_current_scene_name)

func _process(delta: float) -> void:
	var cs := get_tree().current_scene
	if cs != _last_scene:
		_sync_scene(cs)

	if _in_gameplay and is_run_active and not is_prologue_active and not is_paused_menu and not is_game_over and not is_victory:
		elapsed_time += delta
		if mode == Mode.HARD:
			time_remaining = maxf(0.0, time_remaining - delta)
			_update_timer_ui()
			if time_remaining <= 0.0:
				trigger_game_over()

# ---------------------------------------------------------------- Alur permainan

func start_game(selected_mode: Mode, show_prologue: bool = true) -> void:
	mode = selected_mode
	is_run_active = true
	time_remaining = HARD_TIME_LIMIT
	elapsed_time = 0.0
	is_game_over = false
	is_victory = false
	stop_sfx()
	_hide_all_overlays()
	Inventory.clear()
	InventoryUI.close()
	StoryUI.close()
	get_tree().paused = false
	_update_timer_ui()
	if show_prologue:
		stop_bgm()
		_start_prologue()
	else:
		start_gameplay_bgm()
		get_tree().change_scene_to_file(LEVEL_1_SCENE)

func return_to_main_menu() -> void:
	_cancel_prologue()
	is_run_active = false
	is_game_over = false
	is_victory = false
	stop_sfx()
	_hide_all_overlays()
	Inventory.clear()
	InventoryUI.close()
	StoryUI.close()
	get_tree().paused = false
	play_menu_bgm()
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
	pause_bgm()
	play_sfx(SFX_GAMEWIN)
	get_tree().paused = true
	_end_retry_btn.grab_focus.call_deferred()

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
	pause_bgm()
	play_sfx(SFX_GAMEOVER)
	get_tree().paused = true
	UITheme.focus_first_in(_end_panel)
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
	UITheme.focus_first_in(_hint_panel)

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
	UITheme.focus_first_in(_pause_panel)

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
	_settings_panel.focus_default()

func _close_pause_settings() -> void:
	_settings_panel.visible = false
	_pause_panel.visible = true
	UITheme.focus_first_in(_pause_panel)

func _input(event: InputEvent) -> void:
	if event is InputEventJoypadButton and event.pressed:
		_set_using_gamepad(true)
	elif event is InputEventJoypadMotion and absf(event.axis_value) > 0.35:
		_set_using_gamepad(true)
	elif (event is InputEventKey and event.pressed) or (event is InputEventMouseButton and event.pressed):
		_set_using_gamepad(false)

	if is_prologue_active:
		if event.is_action_pressed("ui_cancel") or event.is_action_pressed("game_pause"):
			_finish_prologue()
			get_viewport().set_input_as_handled()
		elif event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
			_advance_prologue_slide()
			get_viewport().set_input_as_handled()
		return
	if not is_hint_open:
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("game_hint"):
		close_hint()
		get_viewport().set_input_as_handled()

func _unhandled_input(event: InputEvent) -> void:
	if is_prologue_active:
		return
	if event.is_action_pressed("game_hint"):
		if _in_gameplay and not is_game_over and not is_victory and not is_paused_menu and not is_hint_open:
			var focused := get_viewport().gui_get_focus_owner()
			var is_typing := (focused is LineEdit) or (focused is TextEdit)
			if not is_typing or event is InputEventJoypadButton:
				open_hint()
				get_viewport().set_input_as_handled()
				return
	var is_cancel := event.is_action_pressed("ui_cancel")
	var is_pause_btn := event.is_action_pressed("game_pause")
	if not is_cancel and not is_pause_btn:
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
	# Di controller, tombol Start membuka pause; tombol B tidak membuka pause saat jalan biasa
	if event is InputEventJoypadButton and not is_pause_btn:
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

func set_sfx_volume(linear_value: float) -> void:
	sfx_volume = clampf(linear_value, 0.0, 1.0)
	_apply_audio()
	save_settings()

func set_music_volume(linear_value: float) -> void:
	music_volume = clampf(linear_value, 0.0, 1.0)
	_apply_audio()
	save_settings()

func set_volume(linear_value: float) -> void:
	set_sfx_volume(linear_value)

func apply_settings() -> void:
	_apply_audio()
	_apply_display()

func _ensure_audio_buses() -> void:
	for bus_name in [BUS_SFX, BUS_MUSIC]:
		if AudioServer.get_bus_index(bus_name) < 0:
			AudioServer.add_bus()
			var idx := AudioServer.bus_count - 1
			AudioServer.set_bus_name(idx, bus_name)
			AudioServer.set_bus_send(idx, &"Master")

func _set_bus_linear_volume(bus_name: StringName, linear_val: float) -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus < 0:
		return
	if linear_val <= 0.001:
		AudioServer.set_bus_mute(bus, true)
		AudioServer.set_bus_volume_db(bus, -80.0)
	else:
		AudioServer.set_bus_mute(bus, false)
		AudioServer.set_bus_volume_db(bus, linear_to_db(linear_val))

func _apply_audio() -> void:
	_ensure_audio_buses()
	_set_bus_linear_volume(BUS_SFX, sfx_volume)
	_set_bus_linear_volume(BUS_MUSIC, music_volume)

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
	cfg.set_value("audio", "sfx_volume", sfx_volume)
	cfg.set_value("audio", "music_volume", music_volume)
	cfg.save(SETTINGS_PATH)

func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	resolution_index = clampi(int(cfg.get_value("display", "resolution_index", 1)), 0, RESOLUTIONS.size() - 1)
	fullscreen = bool(cfg.get_value("display", "fullscreen", false))
	var legacy_vol := float(cfg.get_value("audio", "master_volume", 0.8))
	sfx_volume = clampf(float(cfg.get_value("audio", "sfx_volume", legacy_vol)), 0.0, 1.0)
	music_volume = clampf(float(cfg.get_value("audio", "music_volume", 0.65)), 0.0, 1.0)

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
	if is_prologue_active:
		_hud_root.visible = false
		if _bg_layer != null:
			_bg_layer.visible = _in_gameplay
		InventoryUI.set_hotbar_visible(false)
		return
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
		_update_keybinds(scene_name)
		InventoryUI.set_hotbar_visible(scene_name == "Game")
		if _bgm_mode != BgmMode.GAMEPLAY and not is_victory and not is_game_over:
			start_gameplay_bgm()
		if scene != prev_scene:
			show_intro_banner(scene_name)
	else:
		hide_intro_banner()
		InventoryUI.set_hotbar_visible(false)
		if scene_name == "MainMenu" or scene_name == "Control":
			play_menu_bgm()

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
	_ensure_audio_buses()
	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.name = "GameSfxAudio"
	_sfx_player.bus = BUS_SFX
	_sfx_player.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_sfx_player)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.name = "BgmPlaylistAudio"
	_bgm_player.bus = BUS_MUSIC
	_bgm_player.process_mode = Node.PROCESS_MODE_ALWAYS
	_bgm_player.finished.connect(_on_bgm_finished)
	add_child(_bgm_player)
	_load_bgm_folder()

# Muat otomatis semua audio (.mp3/.ogg/.wav) yang ada di BGM_FOLDER (mendukung .import/.remap saat export .exe).
# Daylight Diner khusus untuk Main Menu saja dan dikeluarkan dari rotasi acak saat gameplay.
func _load_bgm_folder() -> void:
	_menu_bgm = null
	_bgm_tracks.clear()
	_bgm_queue.clear()
	_bgm_last_idx = -1
	var dir := DirAccess.open(BGM_FOLDER)
	if dir == null:
		push_warning("Folder BGM tidak ditemukan: " + BGM_FOLDER)
		return
	var unik := {}
	for f in dir.get_files():
		var nama := f.trim_suffix(".import").trim_suffix(".remap")
		var lower := nama.to_lower()
		if lower.ends_with(".mp3") or lower.ends_with(".ogg") or lower.ends_with(".wav"):
			unik[nama] = true
	var daftar: Array = unik.keys()
	daftar.sort()
	for nama in daftar:
		var stream := load(BGM_FOLDER.path_join(nama)) as AudioStream
		if stream == null:
			continue
		if String(nama).to_lower() == MAIN_MENU_BGM_FILE:
			if stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = true
			elif stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = true
			_menu_bgm = stream
		else:
			if stream is AudioStreamMP3:
				(stream as AudioStreamMP3).loop = false
			elif stream is AudioStreamOggVorbis:
				(stream as AudioStreamOggVorbis).loop = false
			_bgm_tracks.append(stream)

func play_menu_bgm() -> void:
	if _bgm_player == null or _menu_bgm == null:
		return
	if _bgm_mode == BgmMode.MENU and _bgm_player.playing and not _bgm_player.stream_paused:
		return
	_bgm_mode = BgmMode.MENU
	_bgm_player.stop()
	_bgm_player.stream = _menu_bgm
	_bgm_player.stream_paused = false
	_bgm_player.play()

func start_gameplay_bgm() -> void:
	if _bgm_player == null or _bgm_tracks.is_empty():
		return
	_bgm_mode = BgmMode.GAMEPLAY
	_play_next_random_bgm()

func stop_bgm() -> void:
	_bgm_mode = BgmMode.NONE
	if _bgm_player != null:
		_bgm_player.stop()

func _refill_bgm_queue() -> void:
	_bgm_queue.clear()
	for i in _bgm_tracks.size():
		_bgm_queue.append(i)
	_bgm_queue.shuffle()
	# Hindari memutar lagu yang sama dua kali berturut-turut saat antrian baru diacak ulang
	if _bgm_queue.size() > 1 and _bgm_queue[0] == _bgm_last_idx:
		var swap_i := randi_range(1, _bgm_queue.size() - 1)
		var tmp := _bgm_queue[0]
		_bgm_queue[0] = _bgm_queue[swap_i]
		_bgm_queue[swap_i] = tmp

func _play_next_random_bgm() -> void:
	if _bgm_player == null or _bgm_tracks.is_empty():
		return
	if _bgm_queue.is_empty():
		_refill_bgm_queue()
	var idx: int = _bgm_queue.pop_front()
	_bgm_last_idx = idx
	_bgm_player.stream = _bgm_tracks[idx]
	_bgm_player.stream_paused = false
	_bgm_player.play()

func _on_bgm_finished() -> void:
	if is_victory or is_game_over or is_prologue_active:
		return
	if _bgm_mode == BgmMode.MENU:
		if _menu_bgm != null:
			_bgm_player.stream = _menu_bgm
			_bgm_player.play()
	elif _bgm_mode == BgmMode.GAMEPLAY:
		_play_next_random_bgm()

func pause_bgm() -> void:
	if _bgm_player != null:
		_bgm_player.stream_paused = true

func resume_bgm() -> void:
	if _bgm_player == null:
		return
	_bgm_player.stream_paused = false
	if not _bgm_player.playing:
		if _bgm_mode == BgmMode.MENU:
			play_menu_bgm()
		elif _bgm_mode == BgmMode.GAMEPLAY:
			_play_next_random_bgm()

func play_door_unlock_sfx() -> void:
	play_sfx(SFX_DOOR_CLICK)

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
	_hint_btn.tooltip_text = "Buka petunjuk cara menyelesaikan level ini (tekan H / Y)"
	_hint_btn.mouse_filter = Control.MOUSE_FILTER_STOP
	_hint_btn.add_theme_font_size_override("font_size", 14)
	UITheme.style_button(_hint_btn, "primary")
	_hint_btn.focus_mode = Control.FOCUS_NONE
	_hint_btn.pressed.connect(toggle_hint)
	top_left_row.add_child(_hint_btn)

	# Kanan atas: Timer Mode Hard (dibungkus MarginContainer agar selalu pas di tepi kanan atas pada semua resolusi)
	var top_right_margin := MarginContainer.new()
	top_right_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	top_right_margin.add_theme_constant_override("margin_top", 16)
	top_right_margin.add_theme_constant_override("margin_right", 16)
	top_right_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(top_right_margin)

	_timer_panel = PanelContainer.new()
	UITheme.style_hud_pill(_timer_panel)
	_timer_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_timer_panel.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_timer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_timer_panel.visible = false
	top_right_margin.add_child(_timer_panel)

	_timer_label = UITheme.make_title("WAKTU  10:00", 18, true, false)
	_timer_panel.add_child(_timer_label)

	# Banner petunjuk singkat di awal setiap level (memudar otomatis)
	var banner_margin := MarginContainer.new()
	banner_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	banner_margin.add_theme_constant_override("margin_top", 72)
	banner_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(banner_margin)

	_intro_banner = PanelContainer.new()
	_intro_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_banner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_intro_banner.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	UITheme.style_dark_panel(_intro_banner, 18, 12)
	_intro_banner.visible = false
	banner_margin.add_child(_intro_banner)

	_intro_banner_label = UITheme.make_body("", 14, false, true)
	_intro_banner_label.custom_minimum_size.x = 560
	_intro_banner_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_intro_banner_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_intro_banner.add_child(_intro_banner_label)

	# Kanan bawah: Indikator Keybind per level (dibungkus MarginContainer agar TIDAK PERNAH terpotong di resolusi mana pun)
	var bottom_right_margin := MarginContainer.new()
	bottom_right_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bottom_right_margin.add_theme_constant_override("margin_right", 16)
	bottom_right_margin.add_theme_constant_override("margin_bottom", 16)
	bottom_right_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_root.add_child(bottom_right_margin)

	_keybind_panel = PanelContainer.new()
	UITheme.style_hud_pill(_keybind_panel)
	_keybind_panel.size_flags_horizontal = Control.SIZE_SHRINK_END
	_keybind_panel.size_flags_vertical = Control.SIZE_SHRINK_END
	_keybind_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bottom_right_margin.add_child(_keybind_panel)

	var kb_col := VBoxContainer.new()
	kb_col.add_theme_constant_override("separation", 5)
	kb_col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_keybind_panel.add_child(kb_col)

	var kb_title := UITheme.make_title("KONTROL", 11, true, false)
	kb_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kb_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kb_col.add_child(kb_title)

	_keybind_grid = GridContainer.new()
	_keybind_grid.columns = 2
	_keybind_grid.add_theme_constant_override("h_separation", 8)
	_keybind_grid.add_theme_constant_override("v_separation", 4)
	_keybind_grid.mouse_filter = Control.MOUSE_FILTER_IGNORE
	kb_col.add_child(_keybind_grid)

func _update_keybinds(scene_name: String) -> void:
	if _keybind_grid == null:
		return
	for c in _keybind_grid.get_children():
		_keybind_grid.remove_child(c)
		c.queue_free()
	var table := LEVEL_KEYBINDS_GAMEPAD if using_gamepad else LEVEL_KEYBINDS
	var entries: Array = table.get(scene_name, [])
	_keybind_panel.visible = not entries.is_empty()
	for pair in entries:
		var badge := PanelContainer.new()
		badge.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.24, 0.18, 0.13, 1.0), UITheme.BORDER_GOLD, 1, 5, 6, 1))
		var key_lbl := UITheme.make_title(String(pair[0]), 11, true, false)
		key_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		key_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		badge.add_child(key_lbl)
		_keybind_grid.add_child(badge)

		var desc_lbl := UITheme.make_body(String(pair[1]), 12, false, true, false)
		desc_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		desc_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_keybind_grid.add_child(desc_lbl)

func _build_overlays() -> void:
	_backdrop = UITheme.make_backdrop()
	add_child(_backdrop)

	var overlay_center := CenterContainer.new()
	overlay_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay_center)

	# --- Panel Petunjuk (Hint) ---
	_hint_panel = PanelContainer.new()
	_hint_panel.visible = false
	UITheme.style_parchment_panel(_hint_panel, 22, 16)
	overlay_center.add_child(_hint_panel)

	var h_col := VBoxContainer.new()
	h_col.add_theme_constant_override("separation", 10)
	h_col.custom_minimum_size.x = 600
	_hint_panel.add_child(h_col)

	var h_head_bar := PanelContainer.new()
	UITheme.style_header_bar(h_head_bar)
	h_col.add_child(h_head_bar)

	var h_head := HBoxContainer.new()
	h_head_bar.add_child(h_head)
	_hint_title = UITheme.make_title("Petunjuk Level", 18, true, false)
	_hint_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h_head.add_child(_hint_title)
	_hint_close_hint = UITheme.make_body("H / Esc untuk menutup", 12, true, true, false)
	_hint_close_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	h_head.add_child(_hint_close_hint)

	var goal_card := PanelContainer.new()
	UITheme.style_inner_box(goal_card, 10, false)
	h_col.add_child(goal_card)
	_hint_goal = RichTextLabel.new()
	_hint_goal.bbcode_enabled = true
	_hint_goal.fit_content = true
	_hint_goal.scroll_active = false
	_hint_goal.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hint_goal.custom_minimum_size.x = 572
	_hint_goal.add_theme_font_size_override("normal_font_size", 14)
	_hint_goal.add_theme_font_size_override("bold_font_size", 14)
	_hint_goal.add_theme_color_override("default_color", UITheme.TEXT_DARK)
	goal_card.add_child(_hint_goal)

	var steps_bar := PanelContainer.new()
	UITheme.style_header_bar(steps_bar, true)
	h_col.add_child(steps_bar)
	var steps_heading := UITheme.make_title("Cara Menyelesaikan", 13, false, false)
	steps_heading.add_theme_color_override("font_color", UITheme.TEXT_LIGHT)
	steps_bar.add_child(steps_heading)

	var steps_card := PanelContainer.new()
	UITheme.style_inner_box(steps_card, 12, false)
	h_col.add_child(steps_card)
	_hint_steps = RichTextLabel.new()
	_hint_steps.bbcode_enabled = true
	_hint_steps.fit_content = true
	_hint_steps.scroll_active = false
	_hint_steps.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	_hint_steps.custom_minimum_size.x = 570
	_hint_steps.add_theme_font_size_override("normal_font_size", 13)
	_hint_steps.add_theme_font_size_override("bold_font_size", 13)
	_hint_steps.add_theme_color_override("default_color", UITheme.TEXT_DARK)
	steps_card.add_child(_hint_steps)

	_hint_tip = UITheme.make_body("", 12, true, false)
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
	_pause_panel.custom_minimum_size = Vector2(380, 0)
	_pause_panel.visible = false
	UITheme.style_parchment_panel(_pause_panel, 22, 18)
	overlay_center.add_child(_pause_panel)

	var p_col := VBoxContainer.new()
	p_col.add_theme_constant_override("separation", 10)
	_pause_panel.add_child(p_col)

	var p_head_bar := PanelContainer.new()
	UITheme.style_header_bar(p_head_bar)
	p_col.add_child(p_head_bar)
	var p_head_col := VBoxContainer.new()
	p_head_col.add_theme_constant_override("separation", 2)
	p_head_bar.add_child(p_head_col)
	var p_title := UITheme.make_title("Permainan Dijeda", 20, true)
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_head_col.add_child(p_title)
	_pause_info_label = UITheme.make_body("", 12, true, true)
	_pause_info_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	p_head_col.add_child(_pause_info_label)

	var btn_resume := Button.new()
	btn_resume.text = "Lanjutkan"
	btn_resume.custom_minimum_size.y = 40
	UITheme.style_button(btn_resume, "primary")
	btn_resume.pressed.connect(close_pause)
	p_col.add_child(btn_resume)

	var btn_restart := Button.new()
	btn_restart.text = "Ulangi dari Level 1"
	btn_restart.custom_minimum_size.y = 38
	UITheme.style_button(btn_restart, "secondary")
	btn_restart.pressed.connect(func() -> void: start_game(mode, false))
	p_col.add_child(btn_restart)

	var btn_settings := Button.new()
	btn_settings.text = "Pengaturan"
	btn_settings.custom_minimum_size.y = 38
	UITheme.style_button(btn_settings, "secondary")
	btn_settings.pressed.connect(_open_pause_settings)
	p_col.add_child(btn_settings)

	var btn_menu := Button.new()
	btn_menu.text = "Kembali ke Menu Utama"
	btn_menu.custom_minimum_size.y = 38
	UITheme.style_button(btn_menu, "danger")
	btn_menu.pressed.connect(return_to_main_menu)
	p_col.add_child(btn_menu)

	# --- Panel Settings (dalam Pause) ---
	_settings_panel = SettingsPanel.new()
	_settings_panel.visible = false
	_settings_panel.closed.connect(_close_pause_settings)
	overlay_center.add_child(_settings_panel)

	# --- Panel End (Victory / Game Over) ---
	_end_panel = PanelContainer.new()
	_end_panel.custom_minimum_size = Vector2(440, 0)
	_end_panel.visible = false
	UITheme.style_dark_panel(_end_panel, 30, 26)
	overlay_center.add_child(_end_panel)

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
	_end_retry_btn.pressed.connect(func() -> void: start_game(mode, false))
	e_btns.add_child(_end_retry_btn)

	var e_menu_btn := Button.new()
	e_menu_btn.text = "Menu Utama"
	e_menu_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	UITheme.style_button(e_menu_btn, "secondary")
	e_menu_btn.pressed.connect(return_to_main_menu)
	e_btns.add_child(e_menu_btn)

# ---------------------------------------------------------------- Prolog Awal Permainan

func _build_prologue() -> void:
	_prologue_root = ColorRect.new()
	_prologue_root.name = "PrologueOverlay"
	_prologue_root.theme = UITheme.get_theme()
	_prologue_root.color = Color(0.02, 0.018, 0.015, 1.0)
	_prologue_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_prologue_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_prologue_root.visible = false
	add_child(_prologue_root)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prologue_root.add_child(center)

	_prologue_box = VBoxContainer.new()
	_prologue_box.custom_minimum_size.x = 760
	_prologue_box.add_theme_constant_override("separation", 14)
	_prologue_box.alignment = BoxContainer.ALIGNMENT_CENTER
	_prologue_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(_prologue_box)

	_prologue_heading = UITheme.make_title("", 15, true, false)
	_prologue_heading.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prologue_heading.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prologue_box.add_child(_prologue_heading)

	var line_holder := CenterContainer.new()
	line_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prologue_box.add_child(line_holder)
	var gold_line := ColorRect.new()
	gold_line.color = UITheme.BORDER_GOLD
	gold_line.custom_minimum_size = Vector2(96, 2)
	gold_line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	line_holder.add_child(gold_line)

	_prologue_body = UITheme.make_body("", 22, false, true, true)
	_prologue_body.custom_minimum_size.x = 760
	_prologue_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_prologue_body.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prologue_box.add_child(_prologue_body)

	var hint_margin := MarginContainer.new()
	hint_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hint_margin.add_theme_constant_override("margin_right", 24)
	hint_margin.add_theme_constant_override("margin_bottom", 20)
	hint_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_prologue_root.add_child(hint_margin)

	_prologue_skip_hint = UITheme.make_body("[Spasi / Klik] Lanjut   •   [Esc] Lewati", 12, true, true, false)
	_prologue_skip_hint.size_flags_horizontal = Control.SIZE_SHRINK_END
	_prologue_skip_hint.size_flags_vertical = Control.SIZE_SHRINK_END
	_prologue_skip_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hint_margin.add_child(_prologue_skip_hint)

func _start_prologue() -> void:
	_cancel_prologue()
	is_prologue_active = true
	_prologue_finishing = false
	_prologue_slide_idx = 0
	_hud_root.visible = false
	InventoryUI.set_hotbar_visible(false)
	_prologue_root.modulate.a = 1.0
	_prologue_root.visible = true
	_prologue_box.modulate.a = 0.0
	_play_prologue_slide(0)

func _play_prologue_slide(idx: int) -> void:
	if not is_prologue_active or _prologue_finishing:
		return
	if idx >= PROLOGUE_SLIDES.size():
		_finish_prologue()
		return
	_prologue_slide_idx = idx
	var slide: Dictionary = PROLOGUE_SLIDES[idx]
	_prologue_heading.text = String(slide["heading"])
	_prologue_body.text = String(slide["body"])
	_prologue_box.modulate.a = 0.0
	if _prologue_tween != null and _prologue_tween.is_valid():
		_prologue_tween.kill()
	_prologue_tween = create_tween()
	_prologue_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_prologue_tween.tween_property(_prologue_box, "modulate:a", 1.0, 0.85)
	_prologue_tween.tween_interval(3.0)
	_prologue_tween.tween_property(_prologue_box, "modulate:a", 0.0, 0.75)
	_prologue_tween.tween_callback(func() -> void: _play_prologue_slide(idx + 1))

func _advance_prologue_slide() -> void:
	if not is_prologue_active or _prologue_finishing:
		return
	if _prologue_tween != null and _prologue_tween.is_valid():
		_prologue_tween.kill()
	if _prologue_slide_idx + 1 >= PROLOGUE_SLIDES.size():
		_finish_prologue()
	else:
		_play_prologue_slide(_prologue_slide_idx + 1)

func _finish_prologue() -> void:
	if not is_prologue_active or _prologue_finishing:
		return
	_prologue_finishing = true
	if _prologue_tween != null and _prologue_tween.is_valid():
		_prologue_tween.kill()
	_prologue_box.modulate.a = 0.0
	get_tree().change_scene_to_file(LEVEL_1_SCENE)
	await get_tree().process_frame
	await get_tree().process_frame
	if not is_prologue_active:
		return
	is_prologue_active = false
	_prologue_finishing = false
	_sync_scene(get_tree().current_scene)
	start_gameplay_bgm()
	if _in_gameplay:
		show_intro_banner(_current_scene_name)
	_prologue_tween = create_tween()
	_prologue_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_prologue_tween.tween_property(_prologue_root, "modulate:a", 0.0, 0.6)
	_prologue_tween.tween_callback(_prologue_root.hide)

func _cancel_prologue() -> void:
	if _prologue_tween != null and _prologue_tween.is_valid():
		_prologue_tween.kill()
	is_prologue_active = false
	_prologue_finishing = false
	if _prologue_root != null:
		_prologue_root.visible = false
		_prologue_root.modulate.a = 1.0

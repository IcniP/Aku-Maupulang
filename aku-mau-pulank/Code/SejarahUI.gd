class_name SejarahUI
extends CanvasLayer
# UI Level 4: mencocokkan gambar karya sejarah dengan kertas deskripsi yang tergeletak di lantai.
# Panel karya (gambar + pilih deskripsi dari tangan), panel kertas di tangan (tombol N), HUD progres, dan banner misi.

signal closed
signal semua_cocok

const LEBAR_PANEL := 600
const AKSI_TUMPUKAN := "tumpukan_potongan"   # tombol N

var total_karya := 0

var _backdrop: ColorRect
var _aktif: Control
var _panel_karya: PanelContainer
var _judul_panel_karya: Label
var _gambar_karya: TextureRect
var _box_cocok: PanelContainer
var _teks_cocok: RichTextLabel
var _box_pilih: VBoxContainer
var _daftar_deskripsi: ItemList
var _preview_deskripsi: RichTextLabel
var _tombol_pasang: Button
var _status_karya: Label
var _panel_tumpukan: PanelContainer
var _teks_tumpukan: RichTextLabel
var _hud_pill: PanelContainer
var _hud: Label
var _banner: PanelContainer

var _karya_aktif: SejarahKarya
var _di_tangan: Array[SejarahKaryaData] = []
var _cocok_ids := {}
var _total_diambil := 0

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("sejarah_ui")
	_daftarkan_aksi()
	_backdrop = UITheme.make_backdrop()
	add_child(_backdrop)
	_bangun_panel_karya()
	_bangun_tumpukan()
	_bangun_hud()
	_bangun_banner()
	_segarkan_hud()

func _daftarkan_aksi() -> void:
	if not InputMap.has_action(AKSI_TUMPUKAN):
		InputMap.add_action(AKSI_TUMPUKAN)
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_N
		InputMap.action_add_event(AKSI_TUMPUKAN, ev)

# ---------------------------------------------------------------- pembangun UI

func _panel_putih() -> PanelContainer:
	var p := PanelContainer.new()
	p.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	p.grow_vertical = Control.GROW_DIRECTION_BOTH
	p.visible = false
	UITheme.style_parchment_panel(p, 24, 20)
	add_child(p)
	return p

func _teks_hitam(tinggi_min: float = 0.0) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.custom_minimum_size = Vector2(LEBAR_PANEL - 24, tinggi_min)
	r.add_theme_color_override("default_color", UITheme.TEXT_DARK)
	return r

func _tombol(teks: String, aksi: Callable, variant: String = "secondary") -> Button:
	var b := Button.new()
	b.text = teks
	UITheme.style_button(b, variant)
	b.pressed.connect(aksi)
	return b

func _bangun_panel_karya() -> void:
	_panel_karya = _panel_putih()
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 10)
	kolom.custom_minimum_size.x = LEBAR_PANEL
	_panel_karya.add_child(kolom)

	var header := HBoxContainer.new()
	kolom.add_child(header)
	_judul_panel_karya = UITheme.make_title("Cocokkan Gambar & Deskripsi", 20, false, false)
	_judul_panel_karya.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_judul_panel_karya)
	var esc_hint := UITheme.make_body("Esc untuk menutup", 13, true, false, false)
	esc_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(esc_hint)
	kolom.add_child(UITheme.make_divider(false))

	# Bingkai gambar karya
	var img_frame := PanelContainer.new()
	img_frame.add_theme_stylebox_override("panel", UITheme.make_box(Color.WHITE, UITheme.BORDER_SOFT, 1, 10, 10, 10))
	kolom.add_child(img_frame)
	_gambar_karya = TextureRect.new()
	_gambar_karya.custom_minimum_size = Vector2(LEBAR_PANEL - 24, 205)
	_gambar_karya.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gambar_karya.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_gambar_karya.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	img_frame.add_child(_gambar_karya)

	# Slot deskripsi (kosong sebelum cocok, terisi hijau saat sudah cocok)
	_box_cocok = PanelContainer.new()
	UITheme.style_inner_box(_box_cocok, 12, false)
	kolom.add_child(_box_cocok)
	_teks_cocok = _teks_hitam()
	_box_cocok.add_child(_teks_cocok)

	# Bagian memilih deskripsi dari kertas yang sudah diambil
	_box_pilih = VBoxContainer.new()
	_box_pilih.add_theme_constant_override("separation", 8)
	kolom.add_child(_box_pilih)

	var lbl_pilih := UITheme.make_body("Pilih kertas deskripsi yang sesuai dengan gambar di atas:", 14, true, false)
	_box_pilih.add_child(lbl_pilih)

	_daftar_deskripsi = ItemList.new()
	_daftar_deskripsi.custom_minimum_size = Vector2(LEBAR_PANEL, 115)
	_daftar_deskripsi.max_text_lines = 2
	_daftar_deskripsi.focus_mode = Control.FOCUS_NONE
	_daftar_deskripsi.item_selected.connect(_saat_deskripsi_dipilih)
	_box_pilih.add_child(_daftar_deskripsi)

	var prev_card := PanelContainer.new()
	UITheme.style_inner_box(prev_card, 10, false)
	_box_pilih.add_child(prev_card)
	_preview_deskripsi = _teks_hitam(44)
	prev_card.add_child(_preview_deskripsi)

	_tombol_pasang = _tombol("Pasangkan Deskripsi Ini", _pasang_deskripsi, "primary")
	_tombol_pasang.custom_minimum_size.y = 42
	_box_pilih.add_child(_tombol_pasang)

	_status_karya = UITheme.make_body("", 14, true, false)
	_status_karya.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	kolom.add_child(_status_karya)

	kolom.add_child(_tombol("Tutup", tutup, "secondary"))

func _bangun_tumpukan() -> void:
	_panel_tumpukan = _panel_putih()
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 12)
	kolom.custom_minimum_size.x = LEBAR_PANEL
	_panel_tumpukan.add_child(kolom)

	var header := HBoxContainer.new()
	kolom.add_child(header)
	var judul := UITheme.make_title("Kertas Deskripsi di Tangan", 21, false, false)
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(judul)
	var hint := UITheme.make_body("N / Esc untuk menutup", 13, true, false, false)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(hint)
	kolom.add_child(UITheme.make_divider(false))

	var kartu := PanelContainer.new()
	UITheme.style_inner_box(kartu, 14, false)
	kolom.add_child(kartu)
	_teks_tumpukan = _teks_hitam()
	kartu.add_child(_teks_tumpukan)

	kolom.add_child(_tombol("Tutup", tutup, "secondary"))

func _bangun_hud() -> void:
	_hud_pill = PanelContainer.new()
	UITheme.style_hud_pill(_hud_pill)
	_hud_pill.set_anchors_and_offsets_preset(Control.PRESET_TOP_RIGHT)
	_hud_pill.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_hud_pill.offset_right = -16
	_hud_pill.offset_top = 64
	_hud_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_hud_pill)
	_hud = UITheme.make_body("", 14, false, true, false)
	_hud_pill.add_child(_hud)

func _bangun_banner() -> void:
	_banner = PanelContainer.new()
	_banner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	UITheme.style_dark_panel(_banner, 18, 14)
	_banner.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_banner.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_banner.grow_vertical = Control.GROW_DIRECTION_END
	_banner.offset_top = 112
	_banner.offset_bottom = 112
	var isi := UITheme.make_body(
		"Kertas deskripsi sejarah berceceran di lantai! Ambil kertas deskripsi lalu cocokkan dengan gambar karya yang tepat (tekan N untuk melihat kertas di tangan).",
		15, false, true
	)
	isi.custom_minimum_size.x = 560
	isi.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner.add_child(isi)
	add_child(_banner)
	var tween := create_tween()
	tween.tween_interval(6.5)
	tween.tween_property(_banner, "modulate:a", 0.0, 1.0)
	tween.tween_callback(_banner.hide)

# ---------------------------------------------------------------- API untuk objek & manager

func tambah_deskripsi(d: SejarahKaryaData) -> void:
	if d == null or _cocok_ids.has(d.id) or _di_tangan.has(d):
		return
	_di_tangan.append(d)
	_total_diambil += 1
	_segarkan_hud()
	InventoryUI.show_message("Mengambil kertas deskripsi (%d/%d) — tekan N untuk membaca" % [_total_diambil, total_karya])

func buka_karya(karya: SejarahKarya) -> void:
	_karya_aktif = karya
	_gambar_karya.texture = karya.data.texture
	_status_karya.text = ""
	_segarkan_panel_karya()
	_tampilkan(_panel_karya)

func buka_tumpukan() -> void:
	_segarkan_tumpukan()
	_tampilkan(_panel_tumpukan)

func tutup() -> void:
	if _aktif == null:
		return
	_backdrop.visible = false
	_aktif.visible = false
	_aktif = null
	_karya_aktif = null
	get_tree().paused = false
	closed.emit()

func sedang_terbuka() -> bool:
	return _aktif != null

func jumlah_cocok() -> int:
	return _cocok_ids.size()

func jumlah_di_tangan() -> int:
	return _di_tangan.size()

# ---------------------------------------------------------------- internal

func _tampilkan(panel: Control) -> void:
	if _banner != null:
		_banner.hide()
	if _aktif != null:
		_aktif.visible = false
	_aktif = panel
	_backdrop.visible = true
	panel.visible = true
	get_tree().paused = true

func _segarkan_panel_karya() -> void:
	if _karya_aktif == null:
		return
	var d := _karya_aktif.data
	if _karya_aktif.cocok:
		_judul_panel_karya.text = d.judul
		_box_cocok.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.87, 0.95, 0.89, 1.0), UITheme.ACCENT_SUCCESS, 2, 10, 14, 12))
		_box_cocok.visible = true
		_box_pilih.visible = false
		_teks_cocok.text = "[b][color=#1D6B3A]✓ Deskripsi Cocok![/color]  %s[/b]\n[i]%s[/i]\n\n%s" % [_esc(d.judul), _esc(d.era), d.teks_label]
		return

	_judul_panel_karya.text = "Lukisan Sejarah"
	_box_cocok.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.CARD_INNER, UITheme.BORDER_SOFT, 1, 10, 12, 10))
	_box_cocok.visible = true
	_teks_cocok.text = "[b]Deskripsi:[/b]  [i][color=#6B5A48](kosong — pasangkan kertas deskripsi yang cocok di bawah)[/color][/i]"
	_box_pilih.visible = true
	_daftar_deskripsi.clear()
	_preview_deskripsi.text = ""

	if _di_tangan.is_empty():
		_preview_deskripsi.text = "[i]Belum ada kertas deskripsi di tangan. Ambil kertas yang tergeletak di lantai terlebih dahulu![/i]"
		_tombol_pasang.disabled = true
		return

	for i in _di_tangan.size():
		var item := _di_tangan[i]
		var idx := _daftar_deskripsi.add_item("%d. %s" % [i + 1, item.teks_label])
		_daftar_deskripsi.set_item_metadata(idx, item)
	_daftar_deskripsi.select(0)
	_saat_deskripsi_dipilih(0)
	_tombol_pasang.disabled = false

func _saat_deskripsi_dipilih(idx: int) -> void:
	var item := _daftar_deskripsi.get_item_metadata(idx) as SejarahKaryaData
	if item != null:
		_preview_deskripsi.text = "[b]Deskripsi terpilih:[/b]\n%s" % item.teks_label

func _pasang_deskripsi() -> void:
	if _karya_aktif == null or _karya_aktif.cocok:
		return
	var sel := _daftar_deskripsi.get_selected_items()
	if sel.is_empty():
		return
	var pilihan := _daftar_deskripsi.get_item_metadata(sel[0]) as SejarahKaryaData
	if pilihan == null:
		return
	if coba_cocokkan(_karya_aktif, pilihan):
		if jumlah_cocok() >= total_karya:
			tutup()
		else:
			_segarkan_panel_karya()
	else:
		_status_karya.text = "Belum cocok dengan gambar ini! Coba pilih deskripsi lain."
		_status_karya.add_theme_color_override("font_color", UITheme.ACCENT_DANGER)
		InventoryUI.show_message("Belum cocok! Coba deskripsi lain.")

func coba_cocokkan(karya: SejarahKarya, deskripsi: SejarahKaryaData) -> bool:
	if karya == null or deskripsi == null or karya.cocok:
		return false
	if karya.data.id != deskripsi.id:
		return false
	karya.tandai_cocok()
	_cocok_ids[karya.data.id] = true
	_di_tangan.erase(deskripsi)
	_segarkan_hud()
	if jumlah_cocok() >= total_karya:
		InventoryUI.show_message("Semua gambar dan deskripsi cocok! Pintu terbuka!")
		semua_cocok.emit()
	else:
		InventoryUI.show_message("Cocok! (%d/%d selesai)" % [jumlah_cocok(), total_karya])
	return true

func _segarkan_tumpukan() -> void:
	var s := "Progres cocok: [b]%d/%d[/b]    •    Kertas di tangan: [b]%d[/b]\n\n" % [
		jumlah_cocok(), total_karya, _di_tangan.size()]
	if _di_tangan.is_empty():
		if jumlah_cocok() >= total_karya:
			s += "Semua karya sudah dicocokkan! Menuju pintu keluar."
		else:
			s += "Belum ada kertas deskripsi di tangan. Cari kertas yang tergeletak di lantai!"
	else:
		for i in _di_tangan.size():
			s += "[b]%d.[/b] %s\n\n" % [i + 1, _di_tangan[i].teks_label]
	_teks_tumpukan.text = s

func _segarkan_hud() -> void:
	if _hud != null:
		_hud.text = "Cocok: %d/%d   •   Kertas: %d/%d" % [jumlah_cocok(), total_karya, _total_diambil, total_karya]

func _esc(teks: String) -> String:
	return teks.replace("[", "[lb]")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and _aktif != null:
		tutup()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed(AKSI_TUMPUKAN):
		if _aktif == _panel_tumpukan:
			tutup()
			get_viewport().set_input_as_handled()
		elif _aktif == null and not get_tree().paused:
			buka_tumpukan()
			get_viewport().set_input_as_handled()

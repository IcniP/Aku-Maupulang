class_name SejarahUI
extends CanvasLayer
# UI Level 4: memasang kertas deskripsi ke lukisan sejarah tanpa langsung memberi tahu benar/salah,
# deskripsi yang terpasang selalu bisa diambil lagi, lalu memeriksa jumlah benar (tanpa rincian)
# di objek Cek Jawaban di samping pintu keluar (butuh 6/6 benar untuk membuka pintu).

signal closed
signal semua_cocok

const LEBAR_PANEL := 600
const AKSI_TUMPUKAN := "tumpukan_potongan"   # tombol N

var total_karya := 0
var daftar_karya: Array[SejarahKarya] = []

var _backdrop: ColorRect
var _center_host: CenterContainer
var _aktif: Control
var _panel_karya: PanelContainer
var _judul_panel_karya: Label
var _gambar_karya: TextureRect
var _box_terpasang: PanelContainer
var _teks_terpasang: RichTextLabel
var _tombol_ambil_kembali: Button
var _box_pilih: VBoxContainer
var _daftar_deskripsi: ItemList
var _preview_deskripsi: RichTextLabel
var _tombol_pasang: Button
var _status_karya: Label
var _panel_tumpukan: PanelContainer
var _teks_tumpukan: RichTextLabel
var _panel_cek: PanelContainer
var _cek_skor_label: Label
var _cek_detail_label: RichTextLabel
var _hud_pill: PanelContainer
var _hud: Label

var _karya_aktif: SejarahKarya
var _di_tangan: Array[SejarahKaryaData] = []
var _total_diambil := 0
var _selesai := false

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_to_group("sejarah_ui")
	_daftarkan_aksi()
	_backdrop = UITheme.make_backdrop()
	add_child(_backdrop)
	_center_host = CenterContainer.new()
	_center_host.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_center_host.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_center_host)
	_bangun_panel_karya()
	_bangun_tumpukan()
	_bangun_panel_cek()
	_bangun_hud()
	_segarkan_hud()

func _daftarkan_aksi() -> void:
	if not InputMap.has_action(AKSI_TUMPUKAN):
		InputMap.add_action(AKSI_TUMPUKAN)
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_N
		InputMap.action_add_event(AKSI_TUMPUKAN, ev)
	var has_joy := false
	for ev in InputMap.action_get_events(AKSI_TUMPUKAN):
		if ev is InputEventJoypadButton and ev.button_index == JOY_BUTTON_X:
			has_joy = true
			break
	if not has_joy:
		var jb := InputEventJoypadButton.new()
		jb.button_index = JOY_BUTTON_X
		InputMap.action_add_event(AKSI_TUMPUKAN, jb)

func _process(delta: float) -> void:
	if _aktif == _panel_tumpukan and _teks_tumpukan != null:
		var ry := Input.get_joy_axis(0, JOY_AXIS_RIGHT_Y)
		if absf(ry) > 0.25:
			var sb := _teks_tumpukan.get_v_scroll_bar()
			if sb != null:
				sb.value += ry * 420.0 * delta

# ---------------------------------------------------------------- pembangun UI

func _panel_putih() -> PanelContainer:
	var p := PanelContainer.new()
	p.visible = false
	UITheme.style_parchment_panel(p, 18, 12)
	_center_host.add_child(p)
	return p

func _teks_hitam(tinggi_min: float = 0.0, lebar: float = LEBAR_PANEL - 24.0) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = true
	r.scroll_active = false
	r.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	r.custom_minimum_size = Vector2(lebar, tinggi_min)
	r.add_theme_font_size_override("normal_font_size", 14)
	r.add_theme_font_size_override("bold_font_size", 14)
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
	kolom.add_theme_constant_override("separation", 6)
	kolom.custom_minimum_size.x = LEBAR_PANEL
	_panel_karya.add_child(kolom)

	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	kolom.add_child(header_bar)
	var header := HBoxContainer.new()
	header_bar.add_child(header)
	_judul_panel_karya = UITheme.make_title("Lukisan Sejarah", 17, true, false)
	_judul_panel_karya.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(_judul_panel_karya)
	var esc_hint := UITheme.make_body("Esc untuk menutup", 12, true, true, false)
	esc_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(esc_hint)

	# Bingkai gambar karya (proporsional agar seluruh panel selalu pas di tengah layar 1152x648)
	var img_frame := PanelContainer.new()
	img_frame.add_theme_stylebox_override("panel", UITheme.make_box(Color.WHITE, UITheme.BORDER_SOFT, 1, 6, 6, 6))
	kolom.add_child(img_frame)
	_gambar_karya = TextureRect.new()
	_gambar_karya.custom_minimum_size = Vector2(LEBAR_PANEL - 16, 150)
	_gambar_karya.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_gambar_karya.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	_gambar_karya.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	img_frame.add_child(_gambar_karya)

	# Slot deskripsi yang terpasang di lukisan (netral, tidak memberi tahu benar/salah)
	_box_terpasang = PanelContainer.new()
	UITheme.style_inner_box(_box_terpasang, 8, false)
	kolom.add_child(_box_terpasang)
	var box_col := VBoxContainer.new()
	box_col.add_theme_constant_override("separation", 6)
	_box_terpasang.add_child(box_col)
	_teks_terpasang = _teks_hitam()
	box_col.add_child(_teks_terpasang)

	_tombol_ambil_kembali = _tombol("Ambil Kembali Deskripsi", _ambil_kembali_deskripsi, "danger")
	_tombol_ambil_kembali.custom_minimum_size.y = 34
	_tombol_ambil_kembali.visible = false
	box_col.add_child(_tombol_ambil_kembali)

	# Bagian memilih deskripsi dari kertas yang ada di tangan
	_box_pilih = VBoxContainer.new()
	_box_pilih.add_theme_constant_override("separation", 5)
	kolom.add_child(_box_pilih)

	var lbl_pilih := UITheme.make_body("Pilih kertas deskripsi untuk dipasang ke lukisan ini:", 12, true, false)
	lbl_pilih.custom_minimum_size.x = LEBAR_PANEL
	_box_pilih.add_child(lbl_pilih)

	_daftar_deskripsi = ItemList.new()
	_daftar_deskripsi.custom_minimum_size = Vector2(LEBAR_PANEL, 86)
	_daftar_deskripsi.max_text_lines = 2
	_daftar_deskripsi.focus_mode = Control.FOCUS_ALL
	_daftar_deskripsi.item_selected.connect(_saat_deskripsi_dipilih)
	_daftar_deskripsi.item_activated.connect(func(_idx: int) -> void: _pasang_deskripsi())
	_box_pilih.add_child(_daftar_deskripsi)

	var prev_card := PanelContainer.new()
	UITheme.style_inner_box(prev_card, 8, false)
	_box_pilih.add_child(prev_card)
	_preview_deskripsi = _teks_hitam(34)
	prev_card.add_child(_preview_deskripsi)

	_tombol_pasang = _tombol("Pasangkan Deskripsi Ini", _pasang_deskripsi, "primary")
	_tombol_pasang.custom_minimum_size.y = 36
	_box_pilih.add_child(_tombol_pasang)

	_status_karya = UITheme.make_body("", 12, true, false)
	_status_karya.custom_minimum_size.x = LEBAR_PANEL
	_status_karya.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_status_karya.visible = false
	kolom.add_child(_status_karya)

	var btn_tutup := _tombol("Tutup", tutup, "secondary")
	btn_tutup.custom_minimum_size.y = 34
	kolom.add_child(btn_tutup)

func _bangun_tumpukan() -> void:
	_panel_tumpukan = _panel_putih()
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 10)
	kolom.custom_minimum_size.x = LEBAR_PANEL
	_panel_tumpukan.add_child(kolom)

	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	kolom.add_child(header_bar)
	var header := HBoxContainer.new()
	header_bar.add_child(header)
	var judul := UITheme.make_title("Kertas Deskripsi di Tangan", 18, true, false)
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(judul)
	var hint := UITheme.make_body("N / Esc untuk menutup", 12, true, true, false)
	hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(hint)

	var kartu := PanelContainer.new()
	UITheme.style_inner_box(kartu, 12, false)
	kolom.add_child(kartu)
	_teks_tumpukan = _teks_hitam()
	kartu.add_child(_teks_tumpukan)

	kolom.add_child(_tombol("Tutup", tutup, "secondary"))

func _bangun_panel_cek() -> void:
	_panel_cek = _panel_putih()
	var kolom := VBoxContainer.new()
	kolom.add_theme_constant_override("separation", 12)
	kolom.custom_minimum_size.x = 460
	_panel_cek.add_child(kolom)

	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	kolom.add_child(header_bar)
	var header := HBoxContainer.new()
	header_bar.add_child(header)
	var judul := UITheme.make_title("Pengecekan Jawaban", 18, true, false)
	judul.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(judul)
	var esc_hint := UITheme.make_body("Esc untuk menutup", 12, true, true, false)
	esc_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(esc_hint)

	var skor_card := PanelContainer.new()
	UITheme.style_inner_box(skor_card, 16, false)
	kolom.add_child(skor_card)

	_cek_skor_label = UITheme.make_title("Benar: 0 / 6", 26, false)
	_cek_skor_label.custom_minimum_size.x = 420
	_cek_skor_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	skor_card.add_child(_cek_skor_label)

	_cek_detail_label = _teks_hitam(0.0, 440.0)
	kolom.add_child(_cek_detail_label)

	var btn_ok := _tombol("Mengerti", tutup, "primary")
	btn_ok.custom_minimum_size.y = 40
	kolom.add_child(btn_ok)

func _bangun_hud() -> void:
	var hud_margin := MarginContainer.new()
	hud_margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud_margin.add_theme_constant_override("margin_top", 64)
	hud_margin.add_theme_constant_override("margin_right", 16)
	hud_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hud_margin)

	_hud_pill = PanelContainer.new()
	UITheme.style_hud_pill(_hud_pill)
	_hud_pill.size_flags_horizontal = Control.SIZE_SHRINK_END
	_hud_pill.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	_hud_pill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud_margin.add_child(_hud_pill)
	_hud = UITheme.make_body("", 14, false, true, false)
	_hud_pill.add_child(_hud)

# ---------------------------------------------------------------- API untuk objek & manager

func tambah_deskripsi(d: SejarahKaryaData) -> void:
	if d == null or _di_tangan.has(d):
		return
	for k in daftar_karya:
		if k.terpasang == d:
			return
	_di_tangan.append(d)
	_total_diambil += 1
	_segarkan_hud()
	InventoryUI.show_message("Mengambil kertas deskripsi (%d/%d) — tekan N untuk membaca" % [_total_diambil, total_karya])

func buka_karya(karya: SejarahKarya) -> void:
	_karya_aktif = karya
	_gambar_karya.texture = karya.data.texture
	_status_karya.text = ""
	_status_karya.visible = false
	_segarkan_panel_karya()
	_tampilkan(_panel_karya)

func buka_tumpukan() -> void:
	_segarkan_tumpukan()
	_tampilkan(_panel_tumpukan)

# Dipanggil oleh objek CekJawaban di samping pintu keluar.
# Hanya memberi tahu jumlah benar dari total (mis. 3/6), tidak memberi tahu mana yang benar/salah.
func buka_cek_jawaban(cek_node: SejarahCekJawaban = null) -> Dictionary:
	var hasil_cek := evaluasi_jawaban()
	var terisi: int = hasil_cek["terisi"]
	var benar: int = hasil_cek["benar"]
	var total: int = hasil_cek["total"]

	_cek_skor_label.text = "Benar:  %d / %d" % [benar, total]
	if benar >= total and total > 0:
		_cek_skor_label.add_theme_color_override("font_color", UITheme.ACCENT_SUCCESS)
		_cek_detail_label.text = "[b]Semua pasangan lukisan dan deskripsi tepat![/b]\nPintu keluar telah terbuka. Silakan menuju pintu untuk pulang!"
		if not _selesai:
			_selesai = true
			for k in daftar_karya:
				k.tandai_cocok()
			if cek_node != null:
				cek_node.sudah_selesai = true
			_segarkan_hud()
			InventoryUI.show_message("6/%d Benar! Pintu keluar terbuka!" % total)
			semua_cocok.emit()
	else:
		_cek_skor_label.add_theme_color_override("font_color", UITheme.ACCENT_PRIMARY)
		var info := "Deskripsi terpasang: [b]%d / %d[/b]\n" % [terisi, total]
		if terisi < total:
			info += "Masih ada [b]%d[/b] lukisan yang belum diisi deskripsi.\n\n" % (total - terisi)
		else:
			info += "\n"
		info += "Untuk membuka pintu keluar, semua [b]%d / %d[/b] lukisan harus memiliki deskripsi yang benar.\n\n[i]Sistem tidak memberi tahu lukisan mana yang benar atau salah. Periksa kembali tiap lukisan, ambil deskripsi yang dirasa kurang tepat, lalu tukar dan cek lagi.[/i]" % [total, total]
		_cek_detail_label.text = info
		InventoryUI.show_message("Hasil cek: %d / %d benar" % [benar, total])

	_tampilkan(_panel_cek)
	return hasil_cek

func evaluasi_jawaban() -> Dictionary:
	var terisi := 0
	var benar := 0
	var total := maxi(total_karya, daftar_karya.size())
	for k in daftar_karya:
		if k.terpasang != null:
			terisi += 1
			if k.is_benar():
				benar += 1
	return {"terisi": terisi, "benar": benar, "total": total}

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

func jumlah_terpasang() -> int:
	var n := 0
	for k in daftar_karya:
		if k.terpasang != null:
			n += 1
	return n

func jumlah_cocok() -> int:
	var n := 0
	for k in daftar_karya:
		if k.is_benar():
			n += 1
	return n

func jumlah_di_tangan() -> int:
	return _di_tangan.size()

# ---------------------------------------------------------------- internal

func _tampilkan(panel: Control) -> void:
	GameManager.hide_intro_banner()
	if _aktif != null:
		_aktif.visible = false
	_aktif = panel
	_backdrop.visible = true
	panel.visible = true
	get_tree().paused = true
	UITheme.focus_first_in(panel)

func _segarkan_panel_karya() -> void:
	if _karya_aktif == null:
		return
	var d := _karya_aktif.data
	if _karya_aktif.terkunci:
		_judul_panel_karya.text = d.judul
		_box_terpasang.add_theme_stylebox_override("panel", UITheme.make_box(Color(0.87, 0.95, 0.89, 1.0), UITheme.ACCENT_SUCCESS, 2, 10, 12, 10))
		_teks_terpasang.text = "[b][color=#1D6B3A]✓ Benar![/color]  %s[/b]\n[i]%s[/i]\n\n%s" % [_esc(d.judul), _esc(d.era), d.teks_label]
		_tombol_ambil_kembali.visible = false
		_box_pilih.visible = false
		return

	_judul_panel_karya.text = "Lukisan Sejarah"
	_box_terpasang.add_theme_stylebox_override("panel", UITheme.make_box(UITheme.CARD_INNER, UITheme.BORDER_SOFT, 1, 10, 12, 10))

	if _karya_aktif.terpasang != null:
		_teks_terpasang.text = "[b]Deskripsi Terpasang:[/b]\n%s\n\n[i][color=#6B5A48]Status kebenaran diperiksa di Panel Cek Jawaban di samping pintu keluar.[/color][/i]" % _karya_aktif.terpasang.teks_label
		_tombol_ambil_kembali.visible = true
		_box_pilih.visible = false
		return

	_teks_terpasang.text = "[b]Deskripsi:[/b]  [i][color=#6B5A48](kosong — pilih kertas deskripsi di bawah untuk dipasang)[/color][/i]"
	_tombol_ambil_kembali.visible = false
	_box_pilih.visible = true
	_daftar_deskripsi.clear()
	_preview_deskripsi.text = ""

	if _di_tangan.is_empty():
		_preview_deskripsi.text = "[i]Tidak ada kertas deskripsi di tangan. Ambil kertas di ruangan atau lepas deskripsi dari lukisan lain.[/i]"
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
	if _karya_aktif == null or _karya_aktif.terkunci or _karya_aktif.terpasang != null:
		return
	var sel := _daftar_deskripsi.get_selected_items()
	if sel.is_empty():
		return
	var pilihan := _daftar_deskripsi.get_item_metadata(sel[0]) as SejarahKaryaData
	if pilihan == null:
		return
	pasang_ke_karya(_karya_aktif, pilihan)
	_status_karya.text = "Deskripsi dipasang ke lukisan ini. Periksa kebenarannya di Panel Cek Jawaban."
	_status_karya.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	_status_karya.visible = true
	_segarkan_panel_karya()
	UITheme.focus_first_in(_panel_karya)

func pasang_ke_karya(karya: SejarahKarya, deskripsi: SejarahKaryaData) -> bool:
	if karya == null or deskripsi == null or karya.terkunci or karya.terpasang != null:
		return false
	karya.pasang_deskripsi(deskripsi)
	_di_tangan.erase(deskripsi)
	_segarkan_hud()
	InventoryUI.show_message("Deskripsi dipasang (%d/%d lukisan terisi)" % [jumlah_terpasang(), total_karya])
	return true

func _ambil_kembali_deskripsi() -> void:
	if _karya_aktif == null or _karya_aktif.terkunci or _karya_aktif.terpasang == null:
		return
	ambil_dari_karya(_karya_aktif)
	_status_karya.text = "Deskripsi diambil kembali ke tangan."
	_status_karya.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
	_status_karya.visible = true
	_segarkan_panel_karya()
	UITheme.focus_first_in(_panel_karya)

func ambil_dari_karya(karya: SejarahKarya) -> bool:
	if karya == null or karya.terkunci or karya.terpasang == null:
		return false
	var lepas := karya.lepas_deskripsi()
	if lepas != null and not _di_tangan.has(lepas):
		_di_tangan.append(lepas)
	_segarkan_hud()
	InventoryUI.show_message("Deskripsi diambil kembali ke tangan")
	return true

func _segarkan_tumpukan() -> void:
	var s := "Lukisan terisi: [b]%d/%d[/b]    •    Kertas di tangan: [b]%d[/b]\n\n" % [
		jumlah_terpasang(), total_karya, _di_tangan.size()]
	if _di_tangan.is_empty():
		if _selesai:
			s += "Semua pasangan sudah 6/6 benar! Menuju pintu keluar."
		elif jumlah_terpasang() >= total_karya:
			s += "Semua lukisan sudah diisi deskripsi! Kunjungi Panel Cek Jawaban di samping pintu keluar untuk memeriksa."
		else:
			s += "Belum ada kertas deskripsi di tangan. Cari kertas yang tergeletak di lantai!"
	else:
		for i in _di_tangan.size():
			s += "[b]%d.[/b] %s\n\n" % [i + 1, _di_tangan[i].teks_label]
	_teks_tumpukan.text = s

func _segarkan_hud() -> void:
	if _hud != null:
		if _selesai:
			_hud.text = "Benar: %d/%d   •   Pintu Terbuka!" % [total_karya, total_karya]
		else:
			_hud.text = "Terpasang: %d/%d   •   Kertas: %d/%d" % [jumlah_terpasang(), total_karya, _total_diambil, total_karya]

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

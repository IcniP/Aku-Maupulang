extends Node2D
# Dipasang di root Scene/level3.tscn. Tipis: memuat karya, memanggil Level3Generator,
# lalu membangun SEMUA objek dinamis lewat kode (karya, kertas, panel kode, pintu, UI).
# Tidak ada langkah manual di editor: buka Scene/level3.tscn lalu tekan F6.

signal level_selesai

# --- Pengaturan umum ---
@export var debug_seed: int = 0                    # 0 = acak; isi angka untuk permainan yang sama
@export var allow_zero: bool = true                # false = tiap warna minimal 1 kata
@export var next_scene: PackedScene                # boleh kosong (Level 4 belum ada)
@export_dir var folder_karya: String = "res://Exhibits"

# --- Slot DINDING (lukisan): garis lurus di dinding atas ---
@export var garis_dinding_y: float = Level3Data.GARIS_DINDING_Y
@export var garis_dinding_x: Vector2 = Level3Data.RENTANG_X_DINDING
@export var jumlah_slot_dinding: int = Level3Data.JUMLAH_SLOT_DINDING

# --- Slot LANTAI (patung): grid di dalam area_lantai ---
@export var area_lantai: Rect2 = Level3Data.AREA_LANTAI
@export var kolom_lantai: int = Level3Data.KOLOM_LANTAI
@export var baris_lantai: int = Level3Data.BARIS_LANTAI

# --- Titik kertas ---
@export var area_kertas_lantai: Rect2 = Level3Data.AREA_KERTAS_LANTAI
@export var kolom_kertas_lantai: int = Level3Data.KOLOM_KERTAS_LANTAI
@export var baris_kertas_lantai: int = Level3Data.BARIS_KERTAS_LANTAI
@export var titik_pojok: Array[Vector2] = Level3Data.TITIK_POJOK
@export var area_ruang: Rect2 = Level3Data.AREA_RUANG

# --- Pintu & panel ---
@export var posisi_pintu: Vector2 = Level3Data.POSISI_PINTU
@export var posisi_panel: Vector2 = Level3Data.POSISI_PANEL

var hasil: Level3Generator.Hasil
var ui: Level3UI
var pintu: Node2D
var panel_kode: PanelKode

var _keluar_aktif := false
var _sedang_pindah := false
var _jeda_toast := false

var _slot_lantai_scene := PackedVector2Array()
var _slot_dinding_scene := PackedVector2Array()
var _titik_pojok_scene := PackedVector2Array()
var _titik_kertas_lantai_scene := PackedVector2Array()
var _titik_dinding_samping_scene := PackedVector2Array()
var _titik_dinding_atas_scene := PackedVector2Array()
var _placeholder_luar: Array[Node] = []

@onready var _ysort: Node2D = $"Y-Sort"
@onready var _pemain: Node2D = $"Y-Sort/Player"

func _ready() -> void:
	_kumpulkan_slot_scene()
	_buang_pratinjau_editor()
	var pintu_ada := PintuKeluar.cari_pintu(self)
	if pintu_ada != null:
		posisi_pintu = pintu_ada.global_position
	var panel_ada := find_child("PanelKode", true, false) as PanelKode
	if panel_ada != null:
		posisi_panel = panel_ada.global_position
	_sesuaikan_area_ruang()
	var konf := _buat_konfigurasi(_muat_karya())
	hasil = Level3Generator.buat(konf)
	if not hasil.valid():
		push_warning("Level 3 tidak valid: " + ", ".join(hasil.galat))
		assert(false, "Level 3 gagal divalidasi: " + ", ".join(hasil.galat))
		return
	_bangun_ui()
	_bangun_pintu_dan_panel()
	_bangun_clue()
	_bangun_karya()
	_bangun_kertas()
	_cetak_debug()

# Baca posisi patung, lukisan, kertas kode, dan kertas clue yang sudah ditempatkan di scene editor
# (baik di dalam PratinjauEditor maupun langsung di bawah Level3/Y-Sort), sehingga posisi saat runtime
# selalu mengikuti penataan di scene.
func _kumpulkan_slot_scene() -> void:
	_slot_lantai_scene.clear()
	_slot_dinding_scene.clear()
	_titik_pojok_scene.clear()
	_titik_kertas_lantai_scene.clear()
	_titik_dinding_samping_scene.clear()
	_titik_dinding_atas_scene.clear()
	_placeholder_luar.clear()

	var wadah: Array[Node] = []
	var pratinjau := get_node_or_null("PratinjauEditor")
	if pratinjau != null:
		var pratinjau_panel := pratinjau.get_node_or_null("PanelKode") as Node2D
		if pratinjau_panel != null:
			posisi_panel = pratinjau_panel.global_position
		wadah.append(pratinjau)
	wadah.append(self)
	if _ysort != null:
		wadah.append(_ysort)

	for parent_node in wadah:
		var dari_pratinjau := (parent_node == pratinjau)
		for child in parent_node.get_children():
			if not (child is Node2D):
				continue
			var n2d := child as Node2D
			var sp := n2d.scene_file_path
			var nm := String(n2d.name)
			var terpakai := true
			if sp.ends_with("karya_patung.tscn") or nm.begins_with("Patung"):
				_tambah_titik_unik(_slot_lantai_scene, n2d.global_position)
			elif sp.ends_with("karya_lukisan.tscn") or nm.begins_with("Lukisan"):
				_tambah_titik_unik(_slot_dinding_scene, n2d.global_position)
			elif sp.ends_with("kertas_kode.tscn") or nm.begins_with("KertasKode"):
				_tambah_titik_unik(_titik_pojok_scene, n2d.global_position)
			elif sp.ends_with("kertas_clue_lantai.tscn") or nm.begins_with("ClueLantai"):
				_tambah_titik_unik(_titik_kertas_lantai_scene, n2d.global_position)
			elif sp.ends_with("kertas_clue_dinding_atas.tscn") or nm.begins_with("ClueDindingAtas"):
				_tambah_titik_unik(_titik_dinding_atas_scene, n2d.global_position)
			elif sp.ends_with("kertas_clue_dinding_samping.tscn") or nm.begins_with("ClueDinding"):
				_tambah_titik_unik(_titik_dinding_samping_scene, n2d.global_position)
			else:
				terpakai = false
			if terpakai and not dari_pratinjau:
				_placeholder_luar.append(n2d)

func _tambah_titik_unik(daftar: PackedVector2Array, pos: Vector2) -> void:
	for p in daftar:
		if p.is_equal_approx(pos):
			return
	daftar.append(pos)

# Sesuaikan batas ruangan otomatis dengan TileMapLayer & posisi kertas yang ditaruh di editor.
func _sesuaikan_area_ruang() -> void:
	var tm := get_node_or_null("TileMapLayer") as TileMapLayer
	if tm != null and tm.tile_set != null:
		var used := tm.get_used_rect()
		if used.size.x > 0 and used.size.y > 0:
			var ts := Vector2(tm.tile_set.tile_size)
			var rect := Rect2(tm.to_global(Vector2(used.position) * ts), Vector2(used.size) * ts)
			area_ruang = rect.grow(-4.0)
	for daftar in [_titik_pojok_scene, _titik_kertas_lantai_scene, _titik_dinding_samping_scene]:
		for p in daftar:
			if not area_ruang.has_point(p):
				area_ruang = area_ruang.expand(p).grow(2.0)

# level3.tscn memuat objek slot di node "PratinjauEditor". Posisinya dibaca di _kumpulkan_slot_scene(),
# lalu objek contoh dihapus agar objek sungguhan yang di-generate menempati titik-titik tersebut.
func _buang_pratinjau_editor() -> void:
	var pratinjau := get_node_or_null("PratinjauEditor")
	if pratinjau != null:
		remove_child(pratinjau)
		pratinjau.free()
	for n in _placeholder_luar:
		if is_instance_valid(n):
			if n.get_parent() != null:
				n.get_parent().remove_child(n)
			n.free()
	_placeholder_luar.clear()

# Muat SEMUA .tres di folder_karya (tangani akhiran .remap pada build ekspor).
func _muat_karya() -> Array[ExhibitData]:
	var out: Array[ExhibitData] = []
	var dir := DirAccess.open(folder_karya)
	if dir == null:
		push_warning("Folder karya tidak bisa dibuka: " + folder_karya)
		return out
	var nama_unik := {}
	for f in dir.get_files():
		var nama := f.trim_suffix(".remap")
		if nama.ends_with(".tres") or nama.ends_with(".res"):
			nama_unik[nama] = true
	var urut: Array = nama_unik.keys()
	urut.sort()   # urutan tetap supaya debug_seed konsisten
	for nama in urut:
		var res := load(folder_karya.path_join(nama))
		if res is ExhibitData:
			out.append(res)
		else:
			push_warning("Bukan ExhibitData, dilewati: " + nama)
	return out

func _buat_konfigurasi(pool: Array[ExhibitData]) -> Level3Generator.Konfigurasi:
	var k := Level3Generator.Konfigurasi.new()
	k.pool = pool
	k.allow_zero = allow_zero
	k.seed_awal = debug_seed
	k.area_ruang = area_ruang
	var pakai_slot_scene := not _slot_dinding_scene.is_empty() or not _slot_lantai_scene.is_empty() \
		or not _titik_pojok_scene.is_empty() or not _titik_kertas_lantai_scene.is_empty() \
		or not _titik_dinding_samping_scene.is_empty() or not _titik_dinding_atas_scene.is_empty()
	k.slot_dinding = _slot_dinding_scene if not _slot_dinding_scene.is_empty() \
		else Level3Generator.slot_garis(garis_dinding_y, garis_dinding_x, jumlah_slot_dinding)
	k.slot_lantai = _slot_lantai_scene if not _slot_lantai_scene.is_empty() \
		else Level3Generator.slot_grid(area_lantai, kolom_lantai, baris_lantai)
	k.titik_pojok = _titik_pojok_scene if not _titik_pojok_scene.is_empty() \
		else PackedVector2Array(titik_pojok)
	if not _titik_kertas_lantai_scene.is_empty() or not _titik_pojok_scene.is_empty():
		var lantai_gabung := _titik_kertas_lantai_scene.duplicate()
		for p in _titik_pojok_scene:
			_tambah_titik_unik(lantai_gabung, p)
		k.titik_kertas_lantai = lantai_gabung
	else:
		k.titik_kertas_lantai = Level3Generator.slot_grid(area_kertas_lantai, kolom_kertas_lantai, baris_kertas_lantai)
	k.titik_dinding_samping = _titik_dinding_samping_scene if not _titik_dinding_samping_scene.is_empty() \
		else PackedVector2Array(Level3Data.TITIK_DINDING_SAMPING)
	k.titik_dinding_atas = _titik_dinding_atas_scene
	k.izinkan_fallback_dinding_atas = not pakai_slot_scene
	if pakai_slot_scene:
		k.radius_slot = 18.0
		k.radius_kertas = 24.0
	k.titik_terlarang = PackedVector2Array([_pemain.position, posisi_pintu, posisi_panel])
	return k

func _bangun_ui() -> void:
	ui = Level3UI.new()
	ui.name = "Level3UI"
	ui.total_karya = hasil.karya.size()
	add_child(ui)

func _bangun_pintu_dan_panel() -> void:
	pintu = PintuKeluar.cari_pintu(self)
	if pintu == null:
		pintu = PanelKode.buat_pintu(posisi_pintu)
		_ysort.add_child(pintu)
	var lbl := pintu.get_node_or_null("Tulisan") as Label
	if lbl != null:
		lbl.text = "PINTU - Level 4"
	panel_kode = find_child("PanelKode", true, false) as PanelKode
	if panel_kode != null:
		panel_kode.pasang(hasil.kode, pintu, ui)
	else:
		panel_kode = PanelKode.buat(posisi_panel, hasil.kode, pintu, ui)
		_ysort.add_child(panel_kode)
	panel_kode.level_selesai.connect(_on_level_selesai)

# Kertas CLUE: informasi yang tersebar (lantai, dinding atas/kiri/kanan). Yang terselip di lukisan dipasang di _bangun_karya.
func _bangun_clue() -> void:
	for c in hasil.clue:
		if c.tipe != Level3Generator.TipeClue.TERSELIP:
			_ysort.add_child(KertasClue.buat(c, ui))

func _bangun_karya() -> void:
	for k in hasil.karya:
		var node := KaryaPameran.buat(k.data, k.posisi, k.bbcode, ui)
		if k.indeks_kertas >= 0:
			node.kertas = hasil.kertas[k.indeks_kertas]
		if k.indeks_clue >= 0:
			node.clue = hasil.clue[k.indeks_clue]
		_ysort.add_child(node)

func _bangun_kertas() -> void:
	for kr in hasil.kertas:
		if kr.tipe != Level3Generator.TipeKertas.TERSELIP:
			_ysort.add_child(KertasPetunjuk.buat(kr, ui))

# Kode benar: pintu sudah dibuka oleh panel. Sediakan pemicu di ambang pintu.
func _on_level_selesai() -> void:
	level_selesai.emit()
	if _keluar_aktif:
		return
	_keluar_aktif = true
	if pintu != null:
		var lbl := pintu.get_node_or_null("Tulisan") as Label
		if lbl != null:
			lbl.text = "LANJUT -> Level 4 (E)"
		var interaksi := pintu.get_node_or_null("Interaksi")
		if interaksi != null and interaksi.has_method("buka"):
			interaksi.buka(pindah_level, "Masuk ke Level 4")
	var pemicu := PintuKeluar.buat_pemicu_keluar(posisi_pintu, "", _on_masuk_pintu, false)
	add_child(pemicu)

func _on_masuk_pintu(body: Node2D) -> void:
	if not (body is Player):
		return
	pindah_level()

# Pindah ke next_scene; bila kosong cukup tampilkan toast (tidak crash).
func pindah_level() -> void:
	if _sedang_pindah:
		return
	if next_scene == null:
		if not _jeda_toast:
			_jeda_toast = true
			InventoryUI.show_message("Level berikutnya belum tersedia")
			get_tree().create_timer(2.5).timeout.connect(func() -> void: _jeda_toast = false)
		return
	_sedang_pindah = true
	get_tree().change_scene_to_packed.call_deferred(next_scene)

# Kode jawaban hanya dicetak pada build debug (Output editor).
func _cetak_debug() -> void:
	if not OS.is_debug_build():
		return
	print("[Level3] seed=%d (percobaan %d)  KODE JAWABAN = %s" % [hasil.seed_dipakai, hasil.percobaan, "-".join(PackedStringArray(hasil.kode.map(func(d: int) -> String: return str(d))))])
	print("[Level3] jumlah kata per warna: ", hasil.jumlah_warna)
	for kr in hasil.kertas:
		var tipe: String = Level3Generator.TipeKertas.keys()[kr.tipe]
		var lokasi := "karya " + String(hasil.karya[kr.indeks_karya].data.id) if kr.tipe == Level3Generator.TipeKertas.TERSELIP else str(kr.posisi)
		print("[Level3] kertas '%s' (%s) di %s" % [kr.teks, tipe, lokasi])
	for c in hasil.clue:
		var tipe_clue: String = Level3Generator.TipeClue.keys()[c.tipe]
		var lokasi_clue := "lukisan " + String(hasil.karya[c.indeks_karya].data.id) if c.tipe == Level3Generator.TipeClue.TERSELIP else str(c.posisi)
		print("[Level3] kertas clue '%s' (%s) di %s" % [Level3Clue.judul_clue(c.indeks_teks), tipe_clue, lokasi_clue])

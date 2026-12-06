extends Node2D
# Dipasang di root Scene/level4.tscn.
# Mode permainan Level 4: mencocokkan gambar karya sejarah dengan kertas deskripsi yang tergeletak di lantai.
# Hanya memuat karya di Exhibits_L4 yang memiliki aset gambar (texture != null).

signal level_selesai

class Hasil extends RefCounted:
	var karya: Array[SejarahKaryaData] = []
	func valid() -> bool:
		return not karya.is_empty()

# --- Pengaturan umum ---
@export var debug_seed: int = 0
@export var next_scene: PackedScene
@export_dir var folder_karya: String = "res://Exhibits_L4"

# --- Slot DINDING (lukisan) & LANTAI (miniatur) ---
@export var garis_dinding_y: float = SejarahData.GARIS_DINDING_Y
@export var garis_dinding_x: Vector2 = SejarahData.RENTANG_X_DINDING
@export var jumlah_slot_dinding: int = SejarahData.JUMLAH_SLOT_DINDING
@export var area_lantai: Rect2 = SejarahData.AREA_LANTAI
@export var kolom_lantai: int = SejarahData.KOLOM_LANTAI
@export var baris_lantai: int = SejarahData.BARIS_LANTAI

# --- Pintu keluar ---
@export var posisi_pintu: Vector2 = SejarahData.POSISI_PINTU

var hasil: Hasil
var ui: SejarahUI
var pintu: Node2D
var cek_jawaban: SejarahCekJawaban
var daftar_karya: Array[SejarahKarya] = []
var daftar_kertas: Array[SejarahKertasDeskripsi] = []

var _keluar_aktif := false
var _sedang_pindah := false
var _jeda_toast := false

var _slot_lukisan_scene: Array[Vector2] = []
var _slot_deskripsi_scene: Array[Vector2] = []
var _placeholder_luar: Array[Node] = []

@onready var _ysort: Node2D = $"Y-Sort"
@onready var _pemain: Node2D = $"Y-Sort/Player"

func _ready() -> void:
	_kumpulkan_slot_scene()
	_buang_pratinjau_editor()
	var pintu_ada := PintuKeluar.cari_pintu(self)
	if pintu_ada != null:
		posisi_pintu = pintu_ada.global_position
	var pool := _muat_karya()
	hasil = Hasil.new()
	hasil.karya = pool
	assert(hasil.valid(), "Tidak ada karya ber-aset gambar di %s" % folder_karya)

	_bangun_ui(pool.size())
	_siapkan_pintu()
	_bangun_karya_dan_kertas(pool)
	ui.daftar_karya = daftar_karya
	_siapkan_cek_jawaban()

# Baca posisi lukisan & kertas deskripsi yang ditempatkan di scene editor (di PratinjauEditor
# maupun langsung di bawah Level4/Y-Sort) agar posisi saat runtime selalu mengikuti penataan di scene.
func _kumpulkan_slot_scene() -> void:
	_slot_lukisan_scene.clear()
	_slot_deskripsi_scene.clear()
	_placeholder_luar.clear()

	var wadah: Array[Node] = []
	var pratinjau := get_node_or_null("PratinjauEditor")
	if pratinjau != null:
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
			if sp.ends_with("karya_lukisan_sejarah.tscn") or nm.begins_with("Lukisan"):
				_tambah_titik_unik(_slot_lukisan_scene, n2d.global_position)
			elif sp.ends_with("kertas_deskripsi.tscn") or nm.begins_with("Deskripsi"):
				_tambah_titik_unik(_slot_deskripsi_scene, n2d.global_position)
			else:
				terpakai = false
			if terpakai and not dari_pratinjau:
				_placeholder_luar.append(n2d)

func _tambah_titik_unik(daftar: Array[Vector2], pos: Vector2) -> void:
	for p in daftar:
		if p.is_equal_approx(pos):
			return
	daftar.append(pos)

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

# Muat semua .tres di folder_karya yang memiliki aset gambar (texture != null).
func _muat_karya() -> Array[SejarahKaryaData]:
	var out: Array[SejarahKaryaData] = []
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
	urut.sort()
	for nama in urut:
		var res := load(folder_karya.path_join(nama))
		if res is SejarahKaryaData and res.texture != null:
			out.append(res)
	return out

func _bangun_ui(total: int) -> void:
	ui = SejarahUI.new()
	ui.name = "SejarahUI"
	ui.total_karya = total
	ui.semua_cocok.connect(_on_level_selesai)
	add_child(ui)

func _siapkan_pintu() -> void:
	pintu = PintuKeluar.cari_pintu(self)
	if pintu == null:
		pintu = PintuKeluar.buat_pintu_terkunci(posisi_pintu, "PINTU KELUAR")
		_ysort.add_child(pintu)

func _siapkan_cek_jawaban() -> void:
	cek_jawaban = find_child("CekJawaban", true, false) as SejarahCekJawaban
	if cek_jawaban != null:
		cek_jawaban.pasang(ui)
	else:
		cek_jawaban = SejarahCekJawaban.buat(posisi_pintu + Vector2(36, 12), ui)
		_ysort.add_child(cek_jawaban)

func _bangun_karya_dan_kertas(pool: Array[SejarahKaryaData]) -> void:
	var rng := RandomNumberGenerator.new()
	if debug_seed != 0:
		rng.seed = debug_seed
	else:
		rng.randomize()

	# Pakai posisi Lukisan dari scene editor bila tersedia; fallback ke garis dinding & grid lantai
	var slot_lukisan: Array[Vector2] = []
	if not _slot_lukisan_scene.is_empty():
		slot_lukisan = _acak_posisi(PackedVector2Array(_slot_lukisan_scene), rng)
	else:
		slot_lukisan = _acak_posisi(SejarahGenerator.slot_garis(garis_dinding_y, Vector2(-168.0, 56.0), 6), rng).filter(
			func(p: Vector2) -> bool: return p.distance_to(posisi_pintu) >= 42.0
		)
	if slot_lukisan.size() < pool.size():
		var cadangan_lantai := _acak_posisi(SejarahGenerator.slot_grid(area_lantai, kolom_lantai, baris_lantai), rng).filter(
			func(p: Vector2) -> bool: return p.distance_to(posisi_pintu) >= 40.0 and p.distance_to(_pemain.position) >= 34.0
		)
		for p in cadangan_lantai:
			slot_lukisan.append(p)

	var posisi_terpakai: Array[Vector2] = [_pemain.position, posisi_pintu]
	for i in pool.size():
		var d := pool[i]
		var pos: Vector2 = slot_lukisan[i % slot_lukisan.size()]
		var node := SejarahKarya.buat(d, pos, ui)
		_ysort.add_child(node)
		daftar_karya.append(node)
		posisi_terpakai.append(pos)

	var deskripsi_acak := pool.duplicate()
	for i in range(deskripsi_acak.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp = deskripsi_acak[i]
		deskripsi_acak[i] = deskripsi_acak[j]
		deskripsi_acak[j] = tmp

	# Pakai posisi kertas Deskripsi dari scene editor bila tersedia; fallback ke grid ruangan
	if _slot_deskripsi_scene.size() >= deskripsi_acak.size():
		var slot_kertas := _acak_posisi(PackedVector2Array(_slot_deskripsi_scene), rng)
		for i in deskripsi_acak.size():
			var kertas := SejarahKertasDeskripsi.buat(deskripsi_acak[i], slot_kertas[i], ui)
			_ysort.add_child(kertas)
			daftar_kertas.append(kertas)
	else:
		var kandidat: Array[Vector2] = _acak_posisi(PackedVector2Array(_slot_deskripsi_scene), rng)
		for p in SejarahGenerator.slot_grid(Rect2(-150, -68, 300, 124), 5, 3):
			kandidat.append(p)
		for p in SejarahData.TITIK_POJOK:
			kandidat.append(p)
		kandidat = _acak_posisi(PackedVector2Array(kandidat), rng)
		var posisi_kertas_dipakai: Array[Vector2] = []
		for d in deskripsi_acak:
			var titik := _pilih_titik_kertas(kandidat, posisi_terpakai, posisi_kertas_dipakai)
			posisi_kertas_dipakai.append(titik)
			var kertas := SejarahKertasDeskripsi.buat(d, titik, ui)
			_ysort.add_child(kertas)
			daftar_kertas.append(kertas)

func _acak_posisi(daftar: PackedVector2Array, rng: RandomNumberGenerator) -> Array[Vector2]:
	var arr: Array[Vector2] = []
	for p in daftar:
		arr.append(p)
	for i in range(arr.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var tmp := arr[i]
		arr[i] = arr[j]
		arr[j] = tmp
	return arr

func _pilih_titik_kertas(kandidat: Array[Vector2], terlarang: Array[Vector2], terpakai: Array[Vector2]) -> Vector2:
	for min_jarak in [36.0, 26.0, 16.0, 0.0]:
		for p in kandidat:
			if terpakai.has(p):
				continue
			var aman := true
			for t in terlarang:
				if p.distance_to(t) < min_jarak:
					aman = false
					break
			if aman:
				for k in terpakai:
					if p.distance_to(k) < min_jarak:
						aman = false
						break
			if aman:
				return p
	return Vector2(-120, 48)

func _on_level_selesai() -> void:
	level_selesai.emit()
	if _keluar_aktif:
		return
	_keluar_aktif = true
	GameManager.play_door_unlock_sfx()
	if pintu != null:
		var col := pintu.get_node_or_null("Pintu/CollisionShape2D") as CollisionShape2D
		if col != null:
			col.set_deferred("disabled", true)
		var lbl := pintu.get_node_or_null("Tulisan") as Label
		if lbl != null:
			lbl.text = "KELUAR -> Pulang! (E)"
		var interaksi := pintu.get_node_or_null("Interaksi")
		if interaksi != null and interaksi.has_method("buka"):
			interaksi.buka(pindah_level, "Keluar dari Museum")
	var pemicu := PintuKeluar.buat_pemicu_keluar(posisi_pintu, "", _on_masuk_pintu, false)
	add_child(pemicu)

func _on_masuk_pintu(body: Node2D) -> void:
	if not (body is Player):
		return
	pindah_level()

func pindah_level() -> void:
	if _sedang_pindah:
		return
	_sedang_pindah = true
	if next_scene != null:
		get_tree().change_scene_to_packed.call_deferred(next_scene)
		return
	# Level 4 adalah ruangan terakhir: masuk ke pintu keluar selalu memicu kemenangan
	GameManager.complete_game()

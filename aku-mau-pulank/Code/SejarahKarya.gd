class_name SejarahKarya
extends Interactable
# Lukisan sejarah Level 4 (scene: Scene/karya_lukisan_sejarah.tscn).
# Di ruangan tetap memakai Sprite2D placeholder dari scene (bisa diganti di editor).
# Gambar asli (data.texture) hanya tampil di UI saat lukisan dibuka dengan tombol E.

const SCENE_LUKISAN := "res://Scene/karya_lukisan_sejarah.tscn"

var data: SejarahKaryaData
var ui: SejarahUI
var terpasang: SejarahKaryaData = null
var cocok := false
var terkunci := false
var _penanda: Label

static func buat(d: SejarahKaryaData, pos: Vector2, panel_ui: SejarahUI) -> SejarahKarya:
	var n := (load(SCENE_LUKISAN) as PackedScene).instantiate() as SejarahKarya
	n.data = d
	n.position = pos
	n.ui = panel_ui
	n.name = "Lukisan_%s" % d.id
	n._siapkan()
	return n

func _ready() -> void:
	add_to_group("sejarah_karya")

func _siapkan() -> void:
	collision_layer = 2   # layer interaksi (dibaca Area2D "interacting" milik pemain, mask 2)
	collision_mask = 0
	interact_name = "Lihat Lukisan"
	_penanda = get_node_or_null("Penanda") as Label

func interact() -> void:
	if ui == null or data == null:
		return
	ui.buka_karya(self)
	await ui.closed

# Memasang deskripsi ke lukisan secara netral (tidak memberi tahu benar/salah).
func pasang_deskripsi(d: SejarahKaryaData) -> void:
	terpasang = d
	interact_name = "Lihat Lukisan (Terisi)"
	if _penanda != null:
		_penanda.text = "•"
		_penanda.modulate = Color(1.0, 0.85, 0.35, 1.0)
		_penanda.visible = true

# Mengambil kembali deskripsi dari lukisan (boleh dilakukan baik benar maupun salah, selama belum terkunci).
func lepas_deskripsi() -> SejarahKaryaData:
	var lama := terpasang
	terpasang = null
	interact_name = "Lihat Lukisan"
	if _penanda != null:
		_penanda.visible = false
	return lama

func is_benar() -> bool:
	return terpasang != null and data != null and terpasang.id == data.id

# Dipanggil hanya saat seluruh 6/6 pasangan sudah diverifikasi benar di objek Cek Jawaban.
func tandai_cocok() -> void:
	cocok = true
	terkunci = true
	interact_name = "Lihat Lukisan (Benar)"
	if _penanda != null:
		_penanda.text = "v"
		_penanda.modulate = Color.WHITE
		_penanda.visible = true

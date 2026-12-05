class_name SejarahMesin
extends Interactable
# Mesin BENAR / SALAH / TIDAK ADA di samping pintu + logika pintu. Tampilan mesin adalah SCENE: Scene/mesin.tscn
# (ganti gambar di node "Gambar"). Pintu placeholder tetap dibuat kode (buat_pintu), sama seperti Level 3.

signal level_selesai

const SCENE := "res://Scene/mesin.tscn"
const SCENE_PINTU := "res://Scene/pintu_keluar.tscn"

var logika: SejarahMesinLogika
var pintu: Node2D                       # node pintu (punya anak "Pintu/CollisionShape2D")
var ui: SejarahUI
var tampilkan_jumlah_salah := false     # diisi manager dari @export
var terbuka := false
var _bentuk: CollisionShape2D

# Pintu dari scene Scene/pintu_keluar.tscn (Sprite2D placeholder memakai object.png).
static func buat_pintu(pos: Vector2) -> Node2D:
	var n := (load(SCENE_PINTU) as PackedScene).instantiate() as Node2D
	n.name = "PintuKeluar"
	n.position = pos
	return n

static func buat(pos: Vector2, logika_mesin: SejarahMesinLogika, pintu_node: Node2D, panel_ui: SejarahUI) -> SejarahMesin:
	var n := (load(SCENE) as PackedScene).instantiate() as SejarahMesin
	n.name = "Mesin"
	n.position = pos
	n.logika = logika_mesin
	n.pintu = pintu_node
	n.ui = panel_ui
	n.collision_layer = 2   # layer interaksi (dibaca Area2D "interacting" milik pemain, mask 2)
	n.collision_mask = 0
	n.interact_name = "Gunakan mesin"
	return n

func _ready() -> void:
	add_to_group("sejarah_mesin")
	_bentuk = get_node_or_null("Jangkauan") as CollisionShape2D

# Tulisan placeholder berkontras (putih + outline hitam), dipakai tulisan pada pintu.
static func tulisan(teks: String, pos: Vector2, lebar: float) -> Label:
	var l := Label.new()
	l.text = teks
	l.position = pos
	l.size = Vector2(lebar * 4.0, 96.0)
	l.scale = Vector2(0.25, 0.25)
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 5
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", Color.WHITE)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	return l

func interact() -> void:
	if terbuka or ui == null or logika == null:
		return
	if not logika.kardus_diambil:
		InventoryUI.show_message("Belum ada potongan kertas. Ambil dari kardus dulu.")
		return
	ui.buka_mesin()
	await ui.closed

# Dipanggil UI setelah potongan terakhir dimasukkan dan "Memeriksa..." selesai.
func selesai_memasukkan() -> bool:
	var hasil := logika.periksa()
	if hasil["lolos"]:
		_buka_pintu()
		return true
	logika.keluarkan_semua()
	var pesan := "Ada yang tidak sesuai! Semua kertas dikeluarkan."
	if tampilkan_jumlah_salah:
		pesan += " (%d keliru)" % hasil["salah"]
	InventoryUI.show_message(pesan)
	return false

func _buka_pintu() -> void:
	terbuka = true
	is_interactable = false
	if pintu != null:
		var col := pintu.get_node_or_null("Pintu/CollisionShape2D") as CollisionShape2D
		if col != null:
			col.set_deferred("disabled", true)
	if _bentuk != null:
		_bentuk.set_deferred("disabled", true)   # keluar dari daftar interaksi pemain
	InventoryUI.show_message("Pintu terbuka!")
	level_selesai.emit()

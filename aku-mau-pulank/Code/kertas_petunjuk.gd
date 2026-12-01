class_name KertasPetunjuk
extends Interactable
# Kertas KODE di pojok/lantai. Tampilannya adalah SCENE: Scene/kertas_kode.tscn (ganti gambar di node "Gambar").
# Diambil dengan E, disimpan ke Catatan (bukan slot Inventory). Dipasang di titik acak oleh level3_manager.gd.

const SCENE := "res://Scene/kertas_kode.tscn"

var data: Level3Generator.Kertas
var ui: Level3UI
var diambil := false
var _bentuk: CollisionShape2D
var _tampilan: Node2D   # wadah visual: melayang pelan dan berkilau supaya mudah ditemukan

static func buat(k: Level3Generator.Kertas, panel_ui: Level3UI) -> KertasPetunjuk:
	var n := (load(SCENE) as PackedScene).instantiate() as KertasPetunjuk
	n.data = k
	n.ui = panel_ui
	n.position = k.posisi
	n.name = "Kertas_%d" % k.posisi_angka
	n.collision_layer = 2   # layer interaksi
	n.collision_mask = 0
	n.interact_name = "Ambil kertas"
	return n

func _ready() -> void:
	add_to_group("kertas_petunjuk")
	_bentuk = get_node_or_null("Jangkauan") as CollisionShape2D
	_tampilan = get_node_or_null("Tampilan") as Node2D
	if _tampilan != null and data != null:   # contoh di editor (tanpa data) tidak perlu animasi
		var tween := create_tween().set_loops()   # kilau kuning pelan + melayang 1,5 px
		tween.set_parallel(true)
		tween.tween_property(_tampilan, "modulate", Color(1.0, 1.0, 0.55), 0.8)
		tween.tween_property(_tampilan, "position:y", -1.5, 0.8)
		tween.chain().tween_property(_tampilan, "modulate", Color.WHITE, 0.8)
		tween.tween_property(_tampilan, "position:y", 1.5, 0.8)

func interact() -> void:
	if diambil or ui == null:
		return
	diambil = true
	is_interactable = false
	ui.tambah_catatan(data)
	hide()
	if _bentuk != null:
		_bentuk.set_deferred("disabled", true)   # keluar dari daftar interaksi pemain (area_exited)

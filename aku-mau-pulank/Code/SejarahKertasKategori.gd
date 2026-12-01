class_name SejarahKertasKategori
extends Interactable
# Kertas catatan kategori di sebelah mesin. Tampilannya adalah SCENE: Scene/kertas_kategori.tscn
# (ganti gambar di node "Gambar"). Dibaca dengan E ("Baca catatan").

const SCENE := "res://Scene/kertas_kategori.tscn"

var ui: SejarahUI

static func buat(pos: Vector2, panel_ui: SejarahUI) -> SejarahKertasKategori:
	var n := (load(SCENE) as PackedScene).instantiate() as SejarahKertasKategori
	n.position = pos
	n.ui = panel_ui
	n.name = "KertasKategori"
	n.collision_layer = 2   # layer interaksi
	n.collision_mask = 0
	n.interact_name = "Baca catatan"
	return n

func _ready() -> void:
	add_to_group("sejarah_kertas_kategori")

func interact() -> void:
	if ui == null:
		return
	ui.buka_kategori()
	await ui.closed

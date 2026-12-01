class_name SejarahKarya
extends Interactable
# Karya pameran sejarah (miniatur/lukisan hologram). Tampilannya adalah SCENE:
# Scene/karya_miniatur.tscn dan Scene/karya_lukisan_sejarah.tscn (ganti gambar di node "Gambar").
# Kode hanya memasang scene itu di slot acak lewat SejarahKarya.buat() (dipanggil level4_manager.gd).
# MINIATUR: berdiri di lantai, ada StaticBody2D "Badan". LUKISAN: menempel di dinding, TANPA StaticBody2D.

const SCENE_MINIATUR := "res://Scene/karya_miniatur.tscn"
const SCENE_LUKISAN := "res://Scene/karya_lukisan_sejarah.tscn"

var data: SejarahKaryaData
var ui: SejarahUI
var _penanda: Label

static func buat(d: SejarahKaryaData, pos: Vector2, panel_ui: SejarahUI) -> SejarahKarya:
	var path := SCENE_MINIATUR if d.tipe == SejarahKaryaData.Tipe.MINIATUR else SCENE_LUKISAN
	var n := (load(path) as PackedScene).instantiate() as SejarahKarya
	n.data = d
	n.position = pos
	n.ui = panel_ui
	n.name = "Karya_%s" % d.id
	n._siapkan()
	return n

func _ready() -> void:
	add_to_group("sejarah_karya")

# Pengaturan yang bergantung pada data karya; bentuk dan gambar datang dari scene.
func _siapkan() -> void:
	collision_layer = 2   # layer interaksi (dibaca Area2D "interacting" milik pemain, mask 2)
	collision_mask = 0
	interact_name = "Periksa Miniatur" if data.tipe == SejarahKaryaData.Tipe.MINIATUR else "Periksa Lukisan"
	_penanda = get_node_or_null("Penanda") as Label
	if data.texture != null:
		_pakai_texture_karya()

# Bila file .tres karya punya texture sendiri, gambar scene diganti dengan tinggi tampilan yang sama.
func _pakai_texture_karya() -> void:
	var gambar := get_node_or_null("Gambar") as Sprite2D
	if gambar == null:
		return
	var tinggi := 28.0 if data.tipe == SejarahKaryaData.Tipe.MINIATUR else 16.0
	if gambar.texture != null:
		tinggi = float(gambar.texture.get_height()) * gambar.scale.y
	gambar.texture = data.texture
	var skala := tinggi / maxf(float(data.texture.get_height()), 1.0)
	gambar.scale = Vector2(skala, skala)
	if data.tipe == SejarahKaryaData.Tipe.MINIATUR:
		gambar.position = Vector2(0, -tinggi * 0.5)   # kaki gambar tetap di titik (0,0)

func interact() -> void:
	if ui == null or data == null:
		return
	ui.buka_label(self)
	await ui.closed

func tandai_dibaca() -> void:
	if _penanda != null:
		_penanda.visible = true

class_name KaryaPameran
extends Interactable
# Karya pameran (patung/lukisan). Tampilannya adalah SCENE: Scene/karya_patung.tscn dan Scene/karya_lukisan.tscn
# (bisa dibuka dan diubah di editor, mis. mengganti gambar node "Gambar"). Kode hanya memasang scene itu
# di slot acak lewat KaryaPameran.buat().
# PATUNG: berdiri di lantai, ada StaticBody2D "Badan". LUKISAN: menempel di dinding, TANPA StaticBody2D.

const SCENE_PATUNG := "res://Scene/karya_patung.tscn"
const SCENE_LUKISAN := "res://Scene/karya_lukisan.tscn"

var data: ExhibitData
var bbcode := ""                       # deskripsi dengan kata berwarna (dari generator)
var kertas: Level3Generator.Kertas     # kertas kode terselip di karya ini (boleh null)
var kertas_diambil := false
var clue: Level3Generator.ClueKertas   # kertas clue terselip di lukisan ini (boleh null); bisa dibaca berulang
var ui: Level3UI
var _penanda: Label

static func buat(d: ExhibitData, pos: Vector2, bb: String, panel_ui: Level3UI) -> KaryaPameran:
	var path := SCENE_PATUNG if d.tipe == ExhibitData.Tipe.PATUNG else SCENE_LUKISAN
	var n := (load(path) as PackedScene).instantiate() as KaryaPameran
	n.data = d
	n.position = pos
	n.bbcode = bb
	n.ui = panel_ui
	n.name = "Karya_%s" % d.id
	n._siapkan()
	return n

func _ready() -> void:
	add_to_group("karya_pameran")

# Pengaturan yang bergantung pada data karya; bentuk dan gambar datang dari scene.
func _siapkan() -> void:
	collision_layer = 2   # layer interaksi (dibaca Area2D "interacting" milik pemain, mask 2)
	collision_mask = 0
	interact_name = "Periksa Patung" if data.tipe == ExhibitData.Tipe.PATUNG else "Periksa Lukisan"
	_penanda = get_node_or_null("Penanda") as Label
	if data.texture != null:
		_pakai_texture_karya()

# Bila file .tres karya punya texture sendiri, gambar scene diganti dengan tinggi tampilan yang sama.
func _pakai_texture_karya() -> void:
	var gambar := get_node_or_null("Gambar") as Sprite2D
	if gambar == null:
		return
	var tinggi := 28.0 if data.tipe == ExhibitData.Tipe.PATUNG else 16.0
	if gambar.texture != null:
		tinggi = float(gambar.texture.get_height()) * gambar.scale.y
	gambar.texture = data.texture
	var skala := tinggi / maxf(float(data.texture.get_height()), 1.0)
	gambar.scale = Vector2(skala, skala)
	if data.tipe == ExhibitData.Tipe.PATUNG:
		gambar.position = Vector2(0, -tinggi * 0.5)   # kaki gambar tetap di titik (0,0)

func interact() -> void:
	if ui == null or data == null:
		return
	ui.buka_label(self)
	await ui.closed

func tandai_dibaca() -> void:
	if _penanda != null:
		_penanda.visible = true

# Dipanggil tombol "Ambil kertas terselip" di panel label.
func ambil_kertas() -> void:
	if kertas == null or kertas_diambil:
		return
	kertas_diambil = true
	ui.tambah_catatan(kertas)

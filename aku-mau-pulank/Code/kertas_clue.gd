class_name KertasClue
extends Interactable
# Kertas CLUE: kertas informasi yang tersebar di lantai atau menempel di dinding atas/kiri/kanan.
# Tampilannya adalah SCENE (ganti gambar di node "Gambar"):
#   Scene/kertas_clue_lantai.tscn, kertas_clue_dinding_atas.tscn, kertas_clue_dinding_samping.tscn
# Berbeda dengan KertasPetunjuk (kertas kode): kertas ini TIDAK diambil dan tidak hilang,
# jadi pemain bisa membacanya lagi kapan saja. Dipasang di titik acak oleh level3_manager.gd.
# (Clue yang terselip di lukisan ditangani KaryaPameran + Level3UI.)

const SCENE_LANTAI := "res://Scene/kertas_clue_lantai.tscn"
const SCENE_DINDING_ATAS := "res://Scene/kertas_clue_dinding_atas.tscn"
const SCENE_DINDING_SAMPING := "res://Scene/kertas_clue_dinding_samping.tscn"

var data: Level3Generator.ClueKertas
var ui: Level3UI
var _tampilan: Node2D

static func buat(c: Level3Generator.ClueKertas, panel_ui: Level3UI) -> KertasClue:
	var path := SCENE_LANTAI
	if c.tipe == Level3Generator.TipeClue.DINDING_ATAS:
		path = SCENE_DINDING_ATAS
	elif c.tipe == Level3Generator.TipeClue.DINDING_SAMPING:
		path = SCENE_DINDING_SAMPING
	var n := (load(path) as PackedScene).instantiate() as KertasClue
	n.data = c
	n.ui = panel_ui
	n.position = c.posisi
	n.name = "Clue_%d" % c.indeks_teks
	n.collision_layer = 2   # layer interaksi (dibaca Area2D "interacting" milik pemain, mask 2)
	n.collision_mask = 0
	n.interact_name = "Baca kertas"
	return n

func _ready() -> void:
	add_to_group("kertas_clue")
	_tampilan = get_node_or_null("Tampilan") as Node2D
	if _tampilan != null and data != null:   # contoh di editor (tanpa data) tidak perlu animasi
		var tween := create_tween().set_loops()   # kilau biru muda pelan supaya mudah ditemukan
		tween.tween_property(_tampilan, "modulate", Color(0.7, 0.85, 1.0), 0.9)
		tween.tween_property(_tampilan, "modulate", Color.WHITE, 0.9)

func interact() -> void:
	if ui == null or data == null:
		return
	ui.buka_clue(data.indeks_teks, false)
	await ui.closed

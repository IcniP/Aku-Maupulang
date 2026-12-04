class_name SejarahKertasDeskripsi
extends Interactable
# Kertas deskripsi sejarah yang tergeletak di lantai Level 4 (scene: Scene/kertas_deskripsi.tscn).
# Diambil dengan E lalu dicocokkan ke karya (miniatur/lukisan) yang gambarnya sesuai.

const SCENE := "res://Scene/kertas_deskripsi.tscn"

var data: SejarahKaryaData
var ui: SejarahUI
var diambil := false
var _bentuk: CollisionShape2D
var _tampilan: Node2D

static func buat(d: SejarahKaryaData, pos: Vector2, panel_ui: SejarahUI) -> SejarahKertasDeskripsi:
	var n := (load(SCENE) as PackedScene).instantiate() as SejarahKertasDeskripsi
	n.data = d
	n.ui = panel_ui
	n.position = pos
	n.name = "Deskripsi_%s" % d.id
	n.collision_layer = 2
	n.collision_mask = 0
	n.interact_name = "Ambil kertas deskripsi"
	return n

func _ready() -> void:
	add_to_group("sejarah_kertas_deskripsi")
	_bentuk = get_node_or_null("Jangkauan") as CollisionShape2D
	_tampilan = get_node_or_null("Tampilan") as Node2D
	if _tampilan != null and data != null:
		var tween := create_tween().set_loops()
		tween.set_parallel(true)
		tween.tween_property(_tampilan, "modulate", Color(1.0, 0.96, 0.68), 0.85)
		tween.tween_property(_tampilan, "position:y", -1.5, 0.85)
		tween.chain().tween_property(_tampilan, "modulate", Color.WHITE, 0.85)
		tween.tween_property(_tampilan, "position:y", 1.5, 0.85)

func interact() -> void:
	if diambil or ui == null or data == null:
		return
	diambil = true
	is_interactable = false
	ui.tambah_deskripsi(data)
	hide()
	if _bentuk != null:
		_bentuk.set_deferred("disabled", true)

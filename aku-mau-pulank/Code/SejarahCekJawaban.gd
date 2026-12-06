class_name SejarahCekJawaban
extends Interactable
# Panel "Cek Jawaban" di samping pintu keluar Level 4 (Scene/cek_jawaban.tscn).
# Memeriksa berapa banyak pasangan lukisan-deskripsi yang benar (tanpa memberi tahu mana yang benar/salah).
# Pintu keluar terbuka jika semua (6/6) benar. Label (jika ada) hanya muncul saat pemain di area panel.

const SCENE := "res://Scene/cek_jawaban.tscn"

var ui: SejarahUI
var sudah_selesai := false
var _tulisan: Label

static func buat(pos: Vector2, panel_ui: SejarahUI) -> SejarahCekJawaban:
	var n := (load(SCENE) as PackedScene).instantiate() as SejarahCekJawaban
	n.name = "CekJawaban"
	n.position = pos
	n.pasang(panel_ui)
	return n

func pasang(panel_ui: SejarahUI) -> void:
	ui = panel_ui
	collision_layer = 2
	collision_mask = 1
	interact_name = "Panel Cek Jawaban"

func _ready() -> void:
	add_to_group("sejarah_cek")
	collision_layer = 2
	collision_mask = 1
	interact_name = "Panel Cek Jawaban"
	_tulisan = get_node_or_null("Tulisan") as Label
	if _tulisan != null:
		_tulisan.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

func _on_body_entered(body: Node2D) -> void:
	if body is Player and _tulisan != null:
		_tulisan.visible = true

func _on_body_exited(body: Node2D) -> void:
	if body is Player and _tulisan != null:
		_tulisan.visible = false

func interact() -> void:
	if ui == null:
		return
	ui.buka_cek_jawaban(self)
	await ui.closed

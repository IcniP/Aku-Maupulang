class_name PanelKode
extends Interactable
# Panel kode di samping pintu keluar + logika pintu.
# Tampilannya adalah SCENE: Scene/panel_kode.tscn (panel) dan Scene/pintu_keluar.tscn (pintu).

signal level_selesai

const SCENE := "res://Scene/panel_kode.tscn"
const SCENE_PINTU := "res://Scene/pintu_keluar.tscn"

var kode: Array[int] = []   # kode jawaban (dari generator)
var pintu: Node2D           # node pintu (punya anak "Pintu/CollisionShape2D")
var ui: Level3UI
var terbuka := false
var _bentuk: CollisionShape2D

# Pintu dari scene Scene/pintu_keluar.tscn (Sprite2D placeholder memakai object.png).
static func buat_pintu(pos: Vector2) -> Node2D:
	var n := (load(SCENE_PINTU) as PackedScene).instantiate() as Node2D
	n.name = "PintuKeluar"
	n.position = pos
	return n

static func buat(pos: Vector2, kode_benar: Array[int], pintu_node: Node2D, panel_ui: Level3UI) -> PanelKode:
	var n := (load(SCENE) as PackedScene).instantiate() as PanelKode
	n.name = "PanelKode"
	n.position = pos
	n.kode = kode_benar
	n.pintu = pintu_node
	n.ui = panel_ui
	n.collision_layer = 2
	n.collision_mask = 0
	n.interact_name = "Masukkan kode"
	return n

func _ready() -> void:
	add_to_group("panel_kode")
	_bentuk = get_node_or_null("Jangkauan") as CollisionShape2D

func interact() -> void:
	if terbuka or ui == null:
		return
	ui.buka_kode(self)
	await ui.closed

# Dipanggil UI. true = kode benar (pintu langsung dibuka).
func coba_kode(teks: String) -> bool:
	if terbuka:
		return true
	if teks.length() != kode.size():
		return false
	for i in kode.size():
		if teks[i] != str(kode[i]):
			return false
	_buka_pintu()
	return true

func _buka_pintu() -> void:
	terbuka = true
	is_interactable = false
	if pintu != null:
		pintu.get_node("Pintu/CollisionShape2D").set_deferred("disabled", true)
		pintu.hide()
	if _bentuk != null:
		_bentuk.set_deferred("disabled", true)   # keluar dari daftar interaksi pemain
	InventoryUI.show_message("Pintu terbuka!")
	level_selesai.emit()

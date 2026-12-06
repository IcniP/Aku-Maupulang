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
	n.pasang(kode_benar, pintu_node, panel_ui)
	return n

func pasang(kode_benar: Array[int], pintu_node: Node2D, panel_ui: Level3UI) -> void:
	kode = kode_benar
	pintu = pintu_node
	ui = panel_ui
	collision_layer = 2
	collision_mask = 0
	interact_name = "Masukkan kode"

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
		var col := pintu.get_node_or_null("Pintu/CollisionShape2D") as CollisionShape2D
		if col != null:
			col.set_deferred("disabled", true)
	if _bentuk != null:
		_bentuk.set_deferred("disabled", true)   # keluar dari daftar interaksi pemain
	GameManager.play_door_unlock_sfx()
	InventoryUI.show_message("Pintu terbuka!")
	level_selesai.emit()

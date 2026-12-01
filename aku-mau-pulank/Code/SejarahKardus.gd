class_name SejarahKardus
extends Interactable
# Kardus berisi potongan kertas. Tampilannya adalah SCENE: Scene/kardus.tscn (ganti gambar di node "Gambar").
# Interaksi pertama: semua potongan masuk ke tumpukan pemain (bukan Inventory), lalu kardus menjadi "Kardus kosong".

const SCENE := "res://Scene/kardus.tscn"

var logika: SejarahMesinLogika
var _gambar: CanvasItem

static func buat(pos: Vector2, logika_mesin: SejarahMesinLogika) -> SejarahKardus:
	var n := (load(SCENE) as PackedScene).instantiate() as SejarahKardus
	n.position = pos
	n.logika = logika_mesin
	n.name = "Kardus"
	n.collision_layer = 2   # layer interaksi
	n.collision_mask = 0
	n.interact_name = "Ambil potongan kertas"
	return n

func _ready() -> void:
	add_to_group("sejarah_kardus")
	_gambar = get_node_or_null("Gambar") as CanvasItem

func interact() -> void:
	if logika == null:
		return
	if logika.ambil_dari_kardus():
		InventoryUI.show_message("Kamu mengambil %d potongan kertas" % logika.jumlah_total())
		interact_name = "Kardus kosong"
		if _gambar != null:
			_gambar.modulate = Color(0.7, 0.7, 0.7)   # kardus tampak kosong/redup
	else:
		InventoryUI.show_message("Kardus ini sudah kosong")

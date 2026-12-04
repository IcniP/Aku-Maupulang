class_name PintuInteraksi
extends Interactable
# Hitbox kedua pada Scene/pintu_keluar.tscn untuk mendeteksi player di range interaksi
# (baik menekan E maupun melangkah masuk saat pintu sudah terbuka).

signal pemain_masuk(body: Node2D)

var terbuka := false
var _aksi_masuk: Callable

func _ready() -> void:
	collision_layer = 2   # terdeteksi oleh Area2D "interacting" milik Player (mask 2)
	collision_mask = 1    # mendeteksi body Player saat memasuki area pintu
	interact_name = "Pintu terkunci"
	body_entered.connect(_on_body_entered)

func buka(aksi_masuk: Callable = Callable(), nama_interaksi: String = "Masuk ke level berikutnya") -> void:
	terbuka = true
	_aksi_masuk = aksi_masuk
	interact_name = nama_interaksi

func interact() -> void:
	if not terbuka:
		InventoryUI.show_message("Pintu masih terkunci!")
		return
	if _aksi_masuk.is_valid():
		_aksi_masuk.call()

func _on_body_entered(body: Node2D) -> void:
	if not (body is Player):
		return
	if terbuka:
		pemain_masuk.emit(body)
		if _aksi_masuk.is_valid():
			_aksi_masuk.call()

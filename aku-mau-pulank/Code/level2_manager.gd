extends Node2D
# Dipasang di root scene level 2 (Scene/level2.tscn).
# Memilih opsi cerita acak (berbasis gambar atau teks) lalu membagikan cerita ke papan,
# soal ke pintu, dan memasang hitbox pintu ke Level 3.

signal level_selesai

@export var next_scene: PackedScene = preload("res://Scene/level3.tscn")
@export var puzzles: Array[AksaraPuzzle] = [
	preload("res://Puzzles/cerita_1_kota_bumi.tres"),
	preload("res://Puzzles/cerita_2_kura_kura_pemarah.tres"),
	preload("res://Puzzles/cerita_3_gajah_sombong.tres"),
]

var active_puzzle: AksaraPuzzle
var posisi_pintu: Vector2 = Vector2(48, -50)
var _keluar_aktif := false
var _sedang_pindah := false
var _jeda_toast := false

func _ready() -> void:
	active_puzzle = puzzles.pick_random()
	assert(active_puzzle.is_solvable(), "Puzzle %s tidak bisa diselesaikan" % active_puzzle.script_name)
	var papan := get_tree().get_nodes_in_group("papan")
	# cerita yang memuat kata soal / gambar didahulukan, supaya tetap lolos bila papan < jumlah cerita
	var rest: Array = active_puzzle.boards.filter(func(b): return not active_puzzle.uses_question(b))
	rest.shuffle()
	var boards: Array = active_puzzle.boards.filter(func(b): return active_puzzle.uses_question(b)) + rest
	if papan.size() < boards.size():
		push_warning("Papan (%d) kurang dari jumlah cerita (%d)" % [papan.size(), boards.size()])
	boards.resize(mini(boards.size(), papan.size()))
	boards.shuffle()
	papan.shuffle()
	for n in papan.size():
		papan[n].puzzle = active_puzzle
		if n < boards.size():
			papan[n].board = boards[n]
		else:
			papan[n].board = null
			papan[n].is_interactable = false
			var col_i := papan[n].get_node_or_null("CollisionShape2D") as CollisionShape2D
			if col_i != null:
				col_i.set_deferred("disabled", true)
			var parent_node := papan[n].get_parent()
			if parent_node != null:
				var body_col := parent_node.get_node_or_null("StaticBody2D/CollisionShape2D") as CollisionShape2D
				if body_col != null:
					body_col.set_deferred("disabled", true)
				parent_node.hide()

	for d in get_tree().get_nodes_in_group("pintu_soal"):
		d.puzzle = active_puzzle
		posisi_pintu = d.get_parent().position
		d.opened.connect(_on_pintu_dibuka.bind(d))
		if d.has_signal("entered_open_door"):
			d.entered_open_door.connect(pindah_level)

func _on_pintu_dibuka(door_node) -> void:
	if _keluar_aktif:
		return
	_keluar_aktif = true
	posisi_pintu = door_node.get_parent().position
	level_selesai.emit()
	var pemicu := PintuKeluar.buat_pemicu_keluar(posisi_pintu, "", _on_masuk_pintu, false)
	add_child(pemicu)

func _on_masuk_pintu(body: Node2D) -> void:
	if not (body is Player):
		return
	pindah_level()

func pindah_level() -> void:
	if _sedang_pindah:
		return
	if next_scene == null:
		if not _jeda_toast:
			_jeda_toast = true
			InventoryUI.show_message("Level berikutnya belum tersedia")
			get_tree().create_timer(2.5).timeout.connect(func() -> void: _jeda_toast = false)
		return
	_sedang_pindah = true
	get_tree().change_scene_to_packed.call_deferred(next_scene)

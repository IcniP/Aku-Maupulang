extends Interactable

signal opened
signal entered_open_door

var puzzle: AksaraPuzzle
var is_open := false
var saved_answers: PackedStringArray = PackedStringArray()
var saved_single_answer: String = ""
var _tulisan: Label

func _ready() -> void:
	add_to_group("pintu_soal")
	collision_layer = 2
	collision_mask = 1
	interact_name = "Periksa pintu"
	var parent_door := get_parent()
	if parent_door != null:
		_tulisan = parent_door.get_node_or_null("Label") as Label
		if _tulisan == null:
			_tulisan = parent_door.get_node_or_null("Tulisan") as Label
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
	if is_open:
		entered_open_door.emit()
		return
	if puzzle == null:
		return
	StoryUI.open_door(puzzle, self)
	await StoryUI.closed

func try_answer(text: String) -> bool:
	return try_answers(PackedStringArray([text]))

func try_answers(user_answers: PackedStringArray) -> bool:
	if puzzle == null or not puzzle.check_answers(user_answers):
		return false
	is_open = true
	interact_name = "Masuk ke Level 3"
	var parent_door := get_parent()
	if parent_door != null:
		var body_col := parent_door.get_node_or_null("Pintu/CollisionShape2D") as CollisionShape2D
		if body_col != null:
			body_col.set_deferred("disabled", true)
		var lbl := parent_door.get_node_or_null("Label") as Label
		if lbl == null:
			lbl = parent_door.get_node_or_null("Tulisan") as Label
		if lbl != null:
			lbl.text = "LANJUT -> Level 3 (E)"
	GameManager.play_door_unlock_sfx()
	InventoryUI.show_message("Pintu terbuka!")
	opened.emit()
	return true

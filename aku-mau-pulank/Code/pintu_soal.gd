extends Interactable

signal opened
signal entered_open_door

var puzzle: AksaraPuzzle
var is_open := false

func _ready() -> void:
	add_to_group("pintu_soal")
	interact_name = "Periksa pintu"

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
	InventoryUI.show_message("Pintu terbuka!")
	opened.emit()
	return true

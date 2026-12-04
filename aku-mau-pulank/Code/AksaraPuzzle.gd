class_name AksaraPuzzle
extends Resource

@export var script_name: String
@export_file("*.ttf", "*.otf", "*.woff2") var font_path: String
@export var boards: Array                        # isi: StoryBoard
@export var question_images: Array[Texture2D] = []   # soal berbasis gambar (bisa lebih dari 1 soal)
@export var question_answers: PackedStringArray = [] # jawaban per soal gambar, huruf kecil
@export var question_words: PackedStringArray        # soal teks aksara (mode lama)
@export var answers: PackedStringArray               # jawaban mode teks, huruf kecil

func get_font() -> Font:
	return load(font_path) if font_path != "" and ResourceLoader.exists(font_path) else null

func is_image_mode() -> bool:
	return not question_images.is_empty()

func question_count() -> int:
	return question_images.size() if is_image_mode() else 1

func uses_question(board: StoryBoard) -> bool:
	if board == null:
		return false
	if board.image != null:
		return true
	for w in question_words:
		if board.words.has(w):
			return true
	return false

func check_answers(user_answers: PackedStringArray) -> bool:
	if is_image_mode():
		if user_answers.size() != question_answers.size():
			return false
		for i in question_answers.size():
			var expected := question_answers[i].strip_edges().to_lower()
			var got := user_answers[i].strip_edges().to_lower()
			if expected.is_empty() or got != expected:
				return false
		return true
	if user_answers.is_empty():
		return false
	return answers.has(user_answers[0].strip_edges().to_lower())

# Validasi puzzle dapat diselesaikan.
func is_solvable() -> bool:
	if is_image_mode():
		if boards.is_empty() or question_images.size() != question_answers.size():
			return false
		for img in question_images:
			if img == null:
				return false
		for ans in question_answers:
			if ans.strip_edges().is_empty():
				return false
		return true
	if answers.is_empty():
		return false
	for w in question_words:
		if not boards.any(func(b): return b.words.has(w)):
			return false
	return true

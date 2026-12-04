class_name StoryBoard
extends Resource

@export var title: String
@export var image: Texture2D             # bila diisi, StoryUI menampilkan gambar saja
@export var words: PackedStringArray     # kata-kata kalimat dalam aksara, berurutan (opsional bila pakai image)
@export var meanings: PackedStringArray  # arti tiap kata (Indonesia), sejajar dengan words
@export var translation: String          # arti kalimat utuh

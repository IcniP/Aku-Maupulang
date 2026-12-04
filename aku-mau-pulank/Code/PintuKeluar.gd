class_name PintuKeluar
extends RefCounted
# Helper bersama untuk object pintu tunggal (Scene/pintu_keluar.tscn) yang memiliki dua hitbox:
# 1. Pintu/CollisionShape2D (StaticBody2D collision fisik)
# 2. Interaksi/CollisionShape2D (Area2D deteksi range interaksi player)

const SCENE_PINTU := "res://Scene/pintu_keluar.tscn"

static func cari_pintu(root: Node) -> Node2D:
	if root == null:
		return null
	return root.find_child("PintuKeluar", true, false) as Node2D

static func buat_pintu_terkunci(pos: Vector2, label_teks: String) -> Node2D:
	var n := (load(SCENE_PINTU) as PackedScene).instantiate() as Node2D
	n.name = "PintuKeluar"
	n.position = pos
	var lbl := n.get_node_or_null("Tulisan") as Label
	if lbl != null:
		lbl.text = label_teks
	return n

# Pemicu keluar tanpa sprite pintu kedua (hanya hitbox ambang + label opsional bila pintu disembunyikan).
static func buat_pemicu_keluar(pos: Vector2, label_teks: String, on_body_entered: Callable, tampilkan_label: bool = true) -> Area2D:
	var pemicu := Area2D.new()
	pemicu.name = "PemicuKeluar"
	pemicu.collision_layer = 0
	pemicu.collision_mask = 1   # layer pemain
	pemicu.position = pos

	var bentuk := CollisionShape2D.new()
	var kotak := RectangleShape2D.new()
	kotak.size = Vector2(28, 28)
	bentuk.shape = kotak
	pemicu.add_child(bentuk)

	if tampilkan_label and not label_teks.is_empty():
		pemicu.add_child(buat_label_dunia(label_teks, Vector2(-36, -32), 72, Color(0.98, 0.92, 0.65, 1.0)))

	pemicu.body_entered.connect(on_body_entered)
	return pemicu

static func buat_label_dunia(teks: String, pos: Vector2, lebar: float, warna: Color = Color.WHITE) -> Label:
	var l := Label.new()
	l.text = teks
	l.position = pos
	l.size = Vector2(lebar * 4.0, 96.0)
	l.scale = Vector2(0.25, 0.25)
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.z_index = 5
	l.add_theme_font_size_override("font_size", 28)
	l.add_theme_color_override("font_color", warna)
	l.add_theme_color_override("font_outline_color", Color.BLACK)
	l.add_theme_constant_override("outline_size", 8)
	return l

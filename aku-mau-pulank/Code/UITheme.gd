class_name UITheme
extends RefCounted
# Tema UI terpadu bergaya modern-editorial bersih (terinspirasi guide panel modern, tanpa hiasan berlebih)
# dengan palet warna khas Siger Lampung & Batik Nusantara:
#   - Eboni Soga (hitam-coklat hangat untuk frame & tab aktif)
#   - Kain Mori Gading (putih-gading bersih untuk bidang baca & kartu)
#   - Emas Siger Lampung (aksen garis kiri, judul, dan tombol utama)
#   - Merah Tapis Lampung (aksen peringatan / mode hard / hapus)

# --- Palet Inti Siger Lampung & Batik ---
const BG_DARK := Color(0.115, 0.098, 0.086, 0.95)       # Eboni soga (HUD & bar atas)
const BG_MENU := Color(0.135, 0.114, 0.098, 0.98)       # Panel gelap & item aktif
const BG_DIM := Color(0.05, 0.04, 0.035, 0.72)          # Backdrop modal
const CARD_BG := Color(0.925, 0.914, 0.886, 0.99)       # Kain mori gading (kanvas modal)
const CARD_INNER := Color(0.984, 0.978, 0.964, 1.0)     # Putih gading bersih (kartu dalam)
const CARD_HOVER := Color(0.953, 0.933, 0.890, 1.0)     # Hover kartu lembut

const BORDER_GOLD := Color(0.835, 0.643, 0.216, 1.0)    # Emas Siger Lampung
const SIGER_GOLD_BAR := Color(0.675, 0.545, 0.285, 1.0) # Bar emas hangat (header bagian)
const BORDER_WOOD := Color(0.185, 0.155, 0.132, 1.0)    # Frame luar gelap tajam
const BORDER_SOFT := Color(0.815, 0.785, 0.725, 1.0)    # Garis tipis halus antar kartu

const ACCENT_PRIMARY := Color(0.785, 0.585, 0.175, 1.0)         # Emas Siger tombol utama
const ACCENT_PRIMARY_HOVER := Color(0.870, 0.675, 0.245, 1.0)
const ACCENT_PRIMARY_PRESSED := Color(0.650, 0.470, 0.125, 1.0)

const ACCENT_SECONDARY := Color(0.984, 0.978, 0.964, 1.0)       # Pil putih-gading bersih
const ACCENT_SECONDARY_HOVER := Color(0.945, 0.915, 0.850, 1.0)
const ACCENT_SECONDARY_PRESSED := Color(0.890, 0.845, 0.755, 1.0)

const ACCENT_DARK_BTN := Color(0.175, 0.148, 0.126, 1.0)        # Pil gelap untuk panel gelap
const ACCENT_DARK_BTN_HOVER := Color(0.245, 0.205, 0.170, 1.0)
const ACCENT_DARK_BTN_PRESSED := Color(0.125, 0.105, 0.090, 1.0)

const ACCENT_SUCCESS := Color(0.165, 0.490, 0.305, 1.0)
const ACCENT_SUCCESS_HOVER := Color(0.220, 0.590, 0.375, 1.0)
const ACCENT_SUCCESS_PRESSED := Color(0.125, 0.390, 0.240, 1.0)

const ACCENT_DANGER := Color(0.575, 0.135, 0.135, 1.0)          # Merah Tapis Lampung
const ACCENT_DANGER_HOVER := Color(0.685, 0.185, 0.185, 1.0)
const ACCENT_DANGER_PRESSED := Color(0.450, 0.095, 0.095, 1.0)

const TEXT_DARK := Color(0.125, 0.105, 0.090, 1.0)      # Tinta gelap kontras tinggi
const TEXT_MUTED := Color(0.420, 0.380, 0.330, 1.0)     # Abu-coklat tenang
const TEXT_LIGHT := Color(0.972, 0.958, 0.925, 1.0)     # Gading terang
const TEXT_LIGHT_MUTED := Color(0.755, 0.720, 0.655, 1.0)
const TEXT_GOLD := Color(0.915, 0.760, 0.360, 1.0)      # Emas Siger terang di atas gelap
const TEXT_WARN := Color(0.950, 0.690, 0.240, 1.0)
const TEXT_DANGER := Color(0.940, 0.350, 0.310, 1.0)

const FONT_PATH := "res://Assets/Font/Minecraft.ttf"

static var _cached_theme: Theme
static var _cached_font: Font
static var _cached_bold_font: Font
static var _cached_italic_font: Font

static func _make_font_variation(embolden: float = 0.0, skew_x: float = 0.0) -> Font:
	if not ResourceLoader.exists(FONT_PATH):
		return null
	var base := load(FONT_PATH) as Font
	if base == null:
		return null
	var fv := FontVariation.new()
	fv.base_font = base
	fv.variation_embolden = embolden
	if skew_x != 0.0:
		fv.variation_transform = Transform2D(Vector2(1.0, 0.0), Vector2(skew_x, 1.0), Vector2.ZERO)
	if ThemeDB.fallback_font != null:
		fv.fallbacks = [ThemeDB.fallback_font]
	return fv

static func get_font() -> Font:
	if _cached_font == null:
		_cached_font = _make_font_variation(0.0, 0.0)
	return _cached_font

static func get_bold_font() -> Font:
	if _cached_bold_font == null:
		_cached_bold_font = _make_font_variation(0.45, 0.0)
	return _cached_bold_font

static func get_italic_font() -> Font:
	if _cached_italic_font == null:
		_cached_italic_font = _make_font_variation(0.0, 0.2)
	return _cached_italic_font

static func make_box(
	bg: Color,
	border: Color = Color.TRANSPARENT,
	border_w: int = 0,
	radius: int = 4,
	pad_x: int = 14,
	pad_y: int = 10,
	shadow: int = 0
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	if border_w > 0:
		s.set_border_width_all(border_w)
		s.border_color = border
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	if shadow > 0:
		s.shadow_size = shadow
		s.shadow_color = Color(0, 0, 0, 0.30)
		s.shadow_offset = Vector2(0, 4)
	return s

# Kartu khas dengan aksen garis vertikal kiri (seperti panel guide modern dalam warna Emas Siger).
static func make_accent_box(
	bg: Color,
	left_accent: Color,
	soft_border: Color,
	left_w: int = 4,
	radius: int = 3,
	pad_x: int = 14,
	pad_y: int = 10,
	shadow: int = 0
) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = bg
	s.border_width_left = left_w
	s.border_width_top = 1
	s.border_width_right = 1
	s.border_width_bottom = 1
	s.border_color = soft_border
	# Godot 4 StyleBoxFlat memakai satu border_color, jadi gunakan left_accent agar aksen kiri kuat
	s.border_color = left_accent
	s.border_width_top = 0
	s.border_width_right = 0
	s.border_width_bottom = 1
	s.set_corner_radius_all(radius)
	s.content_margin_left = pad_x
	s.content_margin_right = pad_x
	s.content_margin_top = pad_y
	s.content_margin_bottom = pad_y
	if shadow > 0:
		s.shadow_size = shadow
		s.shadow_color = Color(0, 0, 0, 0.24)
		s.shadow_offset = Vector2(0, 3)
	return s

static func get_theme() -> Theme:
	if _cached_theme != null:
		return _cached_theme
	var t := Theme.new()
	var font := get_font()
	if font != null:
		t.default_font = font
		t.set_font("normal_font", "RichTextLabel", font)
		t.set_font("bold_font", "RichTextLabel", get_bold_font())
		t.set_font("italics_font", "RichTextLabel", get_italic_font())
		t.set_font("bold_italics_font", "RichTextLabel", get_bold_font())
	t.default_font_size = 14

	# Default Button (pil gading bersih)
	t.set_stylebox("normal", "Button", make_box(ACCENT_SECONDARY, BORDER_SOFT, 1, 18, 16, 8))
	t.set_stylebox("hover", "Button", make_box(ACCENT_SECONDARY_HOVER, BORDER_GOLD, 1, 18, 16, 8))
	t.set_stylebox("pressed", "Button", make_box(ACCENT_SECONDARY_PRESSED, BORDER_GOLD, 1, 18, 16, 8))
	t.set_stylebox("focus", "Button", make_box(ACCENT_SECONDARY_HOVER, BORDER_GOLD, 2, 18, 16, 8))
	t.set_stylebox("disabled", "Button", make_box(Color(0.88, 0.86, 0.82, 0.75), BORDER_SOFT, 1, 18, 16, 8))
	t.set_color("font_color", "Button", TEXT_DARK)
	t.set_color("font_hover_color", "Button", TEXT_DARK)
	t.set_color("font_pressed_color", "Button", TEXT_DARK)
	t.set_color("font_disabled_color", "Button", TEXT_MUTED)

	# LineEdit (bersih dengan aksen bawah/border emas saat fokus)
	t.set_stylebox("normal", "LineEdit", make_box(Color.WHITE, BORDER_SOFT, 1, 4, 12, 8))
	t.set_stylebox("focus", "LineEdit", make_box(Color.WHITE, BORDER_GOLD, 2, 4, 12, 8))
	t.set_color("font_color", "LineEdit", TEXT_DARK)
	t.set_color("font_placeholder_color", "LineEdit", TEXT_MUTED)
	t.set_color("caret_color", "LineEdit", ACCENT_PRIMARY)

	# PanelContainer default
	t.set_stylebox("panel", "PanelContainer", make_box(CARD_BG, BORDER_WOOD, 3, 8, 20, 16, 12))

	# HSeparator (garis halus)
	var sep := StyleBoxLine.new()
	sep.color = Color(0.55, 0.49, 0.40, 0.30)
	sep.thickness = 1
	t.set_stylebox("separator", "HSeparator", sep)

	# HSlider (bar tipis modern dengan warna Emas Siger)
	t.set_stylebox("slider", "HSlider", make_box(Color(0.24, 0.20, 0.17, 1.0), Color(0.45, 0.38, 0.28, 0.6), 1, 4, 4, 4))
	t.set_stylebox("grabber_area", "HSlider", make_box(BORDER_GOLD, BORDER_GOLD, 0, 4, 4, 4))
	t.set_stylebox("grabber_area_highlight", "HSlider", make_box(TEXT_GOLD, TEXT_GOLD, 0, 4, 4, 4))

	# ItemList (item tak terpilih = putih bersih; terpilih = Eboni Soga + garis kiri Emas Siger!)
	t.set_stylebox("panel", "ItemList", make_box(CARD_INNER, BORDER_SOFT, 1, 4, 6, 6))
	var sel_box := StyleBoxFlat.new()
	sel_box.bg_color = BG_MENU
	sel_box.border_width_left = 4
	sel_box.border_color = BORDER_GOLD
	sel_box.set_corner_radius_all(3)
	sel_box.content_margin_left = 10
	sel_box.content_margin_right = 8
	sel_box.content_margin_top = 6
	sel_box.content_margin_bottom = 6
	t.set_stylebox("selected", "ItemList", sel_box)
	t.set_stylebox("selected_focus", "ItemList", sel_box)
	t.set_color("font_color", "ItemList", TEXT_DARK)
	t.set_color("font_selected_color", "ItemList", TEXT_GOLD)

	# OptionButton / PopupMenu
	t.set_stylebox("panel", "PopupMenu", make_box(BG_MENU, BORDER_GOLD, 1, 4, 6, 6, 8))
	t.set_stylebox("hover", "PopupMenu", make_box(Color(0.26, 0.21, 0.16, 1.0), BORDER_GOLD, 0, 3, 8, 6))
	t.set_color("font_color", "PopupMenu", TEXT_LIGHT)
	t.set_color("font_hover_color", "PopupMenu", TEXT_GOLD)

	# CheckButton focus highlight untuk navigasi controller
	t.set_stylebox("focus", "CheckButton", make_box(Color(0.835, 0.643, 0.216, 0.16), BORDER_GOLD, 2, 6, 6, 4))
	t.set_stylebox("focus", "OptionButton", make_box(ACCENT_SECONDARY_HOVER, BORDER_GOLD, 2, 18, 16, 8))
	t.set_stylebox("focus", "ItemList", make_box(CARD_INNER, BORDER_GOLD, 2, 4, 6, 6))

	_cached_theme = t
	return t

# Panel modal terang: bidang kain mori gading dibingkai frame gelap tegas Eboni Soga.
static func style_parchment_panel(p: PanelContainer, pad_x: int = 20, pad_y: int = 16) -> void:
	p.theme = get_theme()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var box := StyleBoxFlat.new()
	box.bg_color = CARD_BG
	box.border_width_left = 3
	box.border_width_right = 3
	box.border_width_bottom = 3
	box.border_width_top = 5
	box.border_color = BORDER_WOOD
	box.set_corner_radius_all(8)
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	box.shadow_size = 16
	box.shadow_color = Color(0, 0, 0, 0.42)
	box.shadow_offset = Vector2(0, 6)
	p.add_theme_stylebox_override("panel", box)

# Panel gelap: Eboni Soga dengan garis atas Emas Siger tegas (Pause, Settings, Victory/Game Over).
static func style_dark_panel(p: PanelContainer, pad_x: int = 24, pad_y: int = 20) -> void:
	p.theme = get_theme()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var box := StyleBoxFlat.new()
	box.bg_color = BG_MENU
	box.border_width_left = 1
	box.border_width_right = 1
	box.border_width_bottom = 1
	box.border_width_top = 4
	box.border_color = BORDER_GOLD
	box.set_corner_radius_all(6)
	box.content_margin_left = pad_x
	box.content_margin_right = pad_x
	box.content_margin_top = pad_y
	box.content_margin_bottom = pad_y
	box.shadow_size = 16
	box.shadow_color = Color(0, 0, 0, 0.45)
	box.shadow_offset = Vector2(0, 6)
	p.add_theme_stylebox_override("panel", box)

# HUD bar modern: Eboni Soga tajam dengan aksen garis kiri Emas Siger.
static func style_hud_pill(p: PanelContainer, border: Color = BORDER_GOLD) -> void:
	p.theme = get_theme()
	p.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	var box := StyleBoxFlat.new()
	box.bg_color = BG_DARK
	box.border_width_left = 4
	box.border_width_top = 1
	box.border_width_right = 1
	box.border_width_bottom = 1
	box.border_color = border
	box.set_corner_radius_all(4)
	box.content_margin_left = 12
	box.content_margin_right = 14
	box.content_margin_top = 7
	box.content_margin_bottom = 7
	box.shadow_size = 6
	box.shadow_color = Color(0, 0, 0, 0.30)
	box.shadow_offset = Vector2(0, 3)
	p.add_theme_stylebox_override("panel", box)

# Kartu dalam bersih: putih gading (atau arang gelap) dengan aksen garis kiri Emas Siger.
static func style_inner_box(p: PanelContainer, pad: int = 12, dark: bool = false, accent: Color = BORDER_GOLD) -> void:
	var bg := Color(0.185, 0.155, 0.130, 0.96) if dark else CARD_INNER
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_width_left = 4
	box.border_width_top = 0
	box.border_width_right = 0
	box.border_width_bottom = 1
	box.border_color = accent
	box.set_corner_radius_all(3)
	box.content_margin_left = pad + 2
	box.content_margin_right = pad
	box.content_margin_top = pad
	box.content_margin_bottom = pad
	p.add_theme_stylebox_override("panel", box)

# Bar header gelap Eboni Soga + garis bawah Emas Siger untuk bagian atas modal.
static func style_header_bar(p: PanelContainer, gold_bar: bool = false) -> void:
	var box := StyleBoxFlat.new()
	box.bg_color = SIGER_GOLD_BAR if gold_bar else BG_MENU
	box.border_width_left = 4 if gold_bar else 0
	box.border_width_bottom = 2 if not gold_bar else 0
	box.border_color = BORDER_GOLD
	box.set_corner_radius_all(4)
	box.content_margin_left = 14
	box.content_margin_right = 14
	box.content_margin_top = 8
	box.content_margin_bottom = 8
	p.add_theme_stylebox_override("panel", box)

static func style_button(b: Button, variant: String = "secondary") -> void:
	b.focus_mode = Control.FOCUS_ALL
	b.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	match variant:
		"primary":
			# Pil Emas Siger tegas dengan teks gelap tajam
			b.add_theme_stylebox_override("normal", make_box(ACCENT_PRIMARY, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("hover", make_box(ACCENT_PRIMARY_HOVER, TEXT_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("focus", make_box(ACCENT_PRIMARY_HOVER, Color.WHITE, 3, 18, 18, 9))
			b.add_theme_stylebox_override("pressed", make_box(ACCENT_PRIMARY_PRESSED, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("disabled", make_box(Color(0.75, 0.72, 0.66, 0.65), BORDER_SOFT, 1, 18, 18, 9))
			b.add_theme_color_override("font_color", TEXT_DARK)
			b.add_theme_color_override("font_hover_color", TEXT_DARK)
			b.add_theme_color_override("font_focus_color", TEXT_DARK)
			b.add_theme_color_override("font_pressed_color", TEXT_DARK)
			b.add_theme_color_override("font_disabled_color", TEXT_MUTED)
		"dark":
			# Pil Eboni Soga dengan teks Emas Siger (gaya tombol/tab aktif)
			b.add_theme_stylebox_override("normal", make_box(ACCENT_DARK_BTN, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("hover", make_box(ACCENT_DARK_BTN_HOVER, TEXT_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("focus", make_box(ACCENT_DARK_BTN_HOVER, TEXT_GOLD, 3, 18, 18, 9))
			b.add_theme_stylebox_override("pressed", make_box(ACCENT_DARK_BTN_PRESSED, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("disabled", make_box(Color(0.25, 0.22, 0.19, 0.6), BORDER_SOFT, 1, 18, 18, 9))
			b.add_theme_color_override("font_color", TEXT_GOLD)
			b.add_theme_color_override("font_hover_color", Color.WHITE)
			b.add_theme_color_override("font_focus_color", Color.WHITE)
			b.add_theme_color_override("font_pressed_color", TEXT_GOLD)
			b.add_theme_color_override("font_disabled_color", TEXT_LIGHT_MUTED)
		"success":
			b.add_theme_stylebox_override("normal", make_box(ACCENT_SUCCESS, Color(0.45, 0.78, 0.56, 1.0), 1, 18, 18, 9))
			b.add_theme_stylebox_override("hover", make_box(ACCENT_SUCCESS_HOVER, Color(0.60, 0.88, 0.68, 1.0), 1, 18, 18, 9))
			b.add_theme_stylebox_override("focus", make_box(ACCENT_SUCCESS_HOVER, TEXT_GOLD, 3, 18, 18, 9))
			b.add_theme_stylebox_override("pressed", make_box(ACCENT_SUCCESS_PRESSED, Color(0.45, 0.78, 0.56, 1.0), 1, 18, 18, 9))
			b.add_theme_color_override("font_color", TEXT_LIGHT)
			b.add_theme_color_override("font_hover_color", Color.WHITE)
			b.add_theme_color_override("font_focus_color", Color.WHITE)
			b.add_theme_color_override("font_pressed_color", TEXT_GOLD)
		"danger":
			# Pil Merah Tapis Lampung bertepi Emas Siger
			b.add_theme_stylebox_override("normal", make_box(ACCENT_DANGER, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("hover", make_box(ACCENT_DANGER_HOVER, TEXT_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("focus", make_box(ACCENT_DANGER_HOVER, Color.WHITE, 3, 18, 18, 9))
			b.add_theme_stylebox_override("pressed", make_box(ACCENT_DANGER_PRESSED, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("disabled", make_box(Color(0.45, 0.30, 0.30, 0.55), BORDER_SOFT, 1, 18, 18, 9))
			b.add_theme_color_override("font_color", TEXT_LIGHT)
			b.add_theme_color_override("font_hover_color", Color.WHITE)
			b.add_theme_color_override("font_focus_color", Color.WHITE)
			b.add_theme_color_override("font_pressed_color", TEXT_GOLD)
		"slot":
			b.add_theme_stylebox_override("normal", make_box(Color(0.16, 0.135, 0.115, 0.95), Color(0.42, 0.35, 0.25, 0.9), 1, 4, 6, 6))
			b.add_theme_stylebox_override("hover", make_box(Color(0.22, 0.185, 0.150, 0.98), BORDER_GOLD, 2, 4, 6, 6))
			b.add_theme_stylebox_override("focus", make_box(Color(0.24, 0.195, 0.145, 1.0), TEXT_GOLD, 3, 4, 6, 6))
			b.add_theme_stylebox_override("pressed", make_box(Color(0.26, 0.21, 0.14, 1.0), TEXT_GOLD, 3, 4, 6, 6))
			b.add_theme_stylebox_override("disabled", make_box(Color(0.18, 0.24, 0.18, 0.92), ACCENT_SUCCESS, 2, 4, 6, 6))
			b.add_theme_color_override("font_color", TEXT_LIGHT)
			b.add_theme_color_override("font_hover_color", TEXT_GOLD)
			b.add_theme_color_override("font_focus_color", TEXT_GOLD)
			b.add_theme_color_override("font_pressed_color", TEXT_GOLD)
		"dropzone":
			var dz_n := make_box(CARD_INNER, BORDER_GOLD, 2, 4, 8, 8)
			dz_n.border_width_left = 4
			var dz_h := make_box(CARD_HOVER, ACCENT_PRIMARY_HOVER, 2, 4, 8, 8)
			dz_h.border_width_left = 4
			var dz_f := make_box(CARD_HOVER, TEXT_GOLD, 3, 4, 8, 8)
			dz_f.border_width_left = 5
			var dz_d := make_box(Color(0.88, 0.95, 0.90, 1.0), ACCENT_SUCCESS, 2, 4, 8, 8)
			dz_d.border_width_left = 4
			b.add_theme_stylebox_override("normal", dz_n)
			b.add_theme_stylebox_override("hover", dz_h)
			b.add_theme_stylebox_override("focus", dz_f)
			b.add_theme_stylebox_override("pressed", dz_h)
			b.add_theme_stylebox_override("disabled", dz_d)
			b.add_theme_color_override("font_color", TEXT_DARK)
			b.add_theme_color_override("font_hover_color", TEXT_DARK)
			b.add_theme_color_override("font_focus_color", TEXT_DARK)
			b.add_theme_color_override("font_disabled_color", ACCENT_SUCCESS)
		_:
			# "secondary": Pil putih-gading bersih; saat di-hover/fokus berubah ke highlight Eboni Soga + teks Emas Siger
			b.add_theme_stylebox_override("normal", make_box(ACCENT_SECONDARY, Color(0.74, 0.69, 0.60, 1.0), 1, 18, 18, 9))
			b.add_theme_stylebox_override("hover", make_box(BG_MENU, BORDER_GOLD, 1, 18, 18, 9))
			b.add_theme_stylebox_override("focus", make_box(BG_MENU, TEXT_GOLD, 2, 18, 18, 9))
			b.add_theme_stylebox_override("pressed", make_box(Color(0.09, 0.075, 0.065, 1.0), TEXT_GOLD, 2, 18, 18, 9))
			b.add_theme_stylebox_override("disabled", make_box(Color(0.88, 0.86, 0.82, 0.7), BORDER_SOFT, 1, 18, 18, 9))
			b.add_theme_color_override("font_color", TEXT_DARK)
			b.add_theme_color_override("font_hover_color", TEXT_GOLD)
			b.add_theme_color_override("font_focus_color", TEXT_GOLD)
			b.add_theme_color_override("font_pressed_color", TEXT_GOLD)
			b.add_theme_color_override("font_disabled_color", TEXT_MUTED)

static func focus_first_in(root: Node) -> void:
	if root == null:
		return
	var target := _find_first_focusable(root)
	if target != null:
		target.grab_focus.call_deferred()

static func _find_first_focusable(node: Node) -> Control:
	for child in node.get_children():
		if child is Control:
			var c := child as Control
			if not c.visible:
				continue
			if c.focus_mode != Control.FOCUS_NONE:
				if c is BaseButton and (c as BaseButton).disabled:
					pass
				else:
					return c
		var found := _find_first_focusable(child)
		if found != null:
			return found
	return null

static func make_backdrop() -> ColorRect:
	var r := ColorRect.new()
	r.color = BG_DIM
	r.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	r.mouse_filter = Control.MOUSE_FILTER_STOP
	r.visible = false
	return r

static func make_title(text: String, size: int = 20, dark_bg: bool = false, allow_wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if allow_wrap else TextServer.AUTOWRAP_OFF
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", TEXT_GOLD if dark_bg else TEXT_DARK)
	return l

static func make_body(text: String, size: int = 14, muted: bool = false, dark_bg: bool = false, allow_wrap: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART if allow_wrap else TextServer.AUTOWRAP_OFF
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.add_theme_font_size_override("font_size", size)
	if dark_bg:
		l.add_theme_color_override("font_color", TEXT_LIGHT_MUTED if muted else TEXT_LIGHT)
	else:
		l.add_theme_color_override("font_color", TEXT_MUTED if muted else TEXT_DARK)
	return l

static func make_divider(dark_bg: bool = false) -> HSeparator:
	var s := HSeparator.new()
	var line := StyleBoxLine.new()
	line.color = Color(0.835, 0.643, 0.216, 0.28) if dark_bg else Color(0.55, 0.49, 0.40, 0.28)
	line.thickness = 1
	s.add_theme_stylebox_override("separator", line)
	return s

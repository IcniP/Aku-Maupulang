extends CanvasLayer
# Autoload "StoryUI": panel papan cerita (gambar/aksara) dan panel soal di pintu (gambar/teks).

signal closed

var panel: PanelContainer
var title_label: Label
var aksara_card: PanelContainer
var aksara_label: Label
var board_image_card: PanelContainer
var board_image_rect: TextureRect
var explain_box: VBoxContainer
var grid: GridContainer
var translation_label: Label
var door_box: HBoxContainer
var answer_edit: LineEdit
var image_questions_box: VBoxContainer
var image_answer_edits: Array[LineEdit] = []
var status_label: Label
var door   # pintu_soal yang sedang dibuka

var _backdrop: ColorRect
var _active_puzzle: AksaraPuzzle
var _close_btn: Button
var _vkb_box: VBoxContainer
var _vkb_toggle_btn: Button
var _active_edit: LineEdit
var _vkb_first_btn: Button

func _ready() -> void:
	layer = 50
	process_mode = Node.PROCESS_MODE_ALWAYS

	_backdrop = UITheme.make_backdrop()
	add_child(_backdrop)

	var modal_center := CenterContainer.new()
	modal_center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	modal_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(modal_center)

	panel = PanelContainer.new()
	panel.visible = false
	UITheme.style_parchment_panel(panel, 24, 18)
	modal_center.add_child(panel)

	var root := VBoxContainer.new()
	root.add_theme_constant_override("separation", 12)
	root.custom_minimum_size.x = 640
	panel.add_child(root)

	var header_bar := PanelContainer.new()
	UITheme.style_header_bar(header_bar)
	root.add_child(header_bar)
	var header := HBoxContainer.new()
	header_bar.add_child(header)
	title_label = UITheme.make_title("", 18, true, false)
	title_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title_label)
	var esc_hint := UITheme.make_body("Esc untuk menutup", 12, true, true, false)
	esc_hint.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	header.add_child(esc_hint)

	# --- Kartu gambar papan cerita (mode gambar) ---
	board_image_card = PanelContainer.new()
	board_image_card.add_theme_stylebox_override("panel", UITheme.make_box(Color.WHITE, UITheme.BORDER_SOFT, 1, 10, 10, 10))
	board_image_card.visible = false
	root.add_child(board_image_card)
	board_image_rect = TextureRect.new()
	board_image_rect.custom_minimum_size = Vector2(720, 380)
	board_image_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	board_image_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	board_image_rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	board_image_card.add_child(board_image_rect)

	# --- Kartu teks aksara (mode teks lama) ---
	aksara_card = PanelContainer.new()
	UITheme.style_inner_box(aksara_card, 16, false)
	root.add_child(aksara_card)
	aksara_label = _label("", 34)
	aksara_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	aksara_card.add_child(aksara_label)

	explain_box = VBoxContainer.new()
	explain_box.add_theme_constant_override("separation", 10)
	root.add_child(explain_box)
	var exp_title := UITheme.make_title("Penjelasan Kata", 16, false)
	explain_box.add_child(exp_title)

	var grid_card := PanelContainer.new()
	UITheme.style_inner_box(grid_card, 12, false)
	explain_box.add_child(grid_card)
	grid = GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 18)
	grid.add_theme_constant_override("v_separation", 6)
	grid_card.add_child(grid)

	translation_label = UITheme.make_body("", 15, false, false)
	explain_box.add_child(translation_label)

	# --- Soal pintu mode gambar (mendukung beberapa soal gambar) ---
	image_questions_box = VBoxContainer.new()
	image_questions_box.add_theme_constant_override("separation", 12)
	image_questions_box.visible = false
	root.add_child(image_questions_box)

	# --- Soal pintu mode teks lama ---
	door_box = HBoxContainer.new()
	door_box.add_theme_constant_override("separation", 10)
	root.add_child(door_box)
	answer_edit = LineEdit.new()
	answer_edit.placeholder_text = "Ketik jawabanmu..."
	answer_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	answer_edit.custom_minimum_size.y = 42
	answer_edit.text_changed.connect(func(_t: String) -> void: _save_draft())
	answer_edit.text_submitted.connect(func(_t): _submit())
	door_box.add_child(answer_edit)
	var send := Button.new()
	send.text = "Jawab"
	send.custom_minimum_size = Vector2(110, 42)
	UITheme.style_button(send, "primary")
	send.pressed.connect(_submit)
	door_box.add_child(send)

	status_label = UITheme.make_body("", 14, true, false)
	root.add_child(status_label)

	_close_btn = Button.new()
	_close_btn.text = "Tutup"
	UITheme.style_button(_close_btn, "secondary")
	_close_btn.pressed.connect(close)
	root.add_child(_close_btn)

	# --- Papan Huruf Virtual untuk Controller (muncul otomatis saat memakai gamepad atau lewat tombol) ---
	_vkb_box = VBoxContainer.new()
	_vkb_box.add_theme_constant_override("separation", 4)
	_vkb_box.visible = false
	root.add_child(_vkb_box)
	_build_virtual_keyboard()

func _build_virtual_keyboard() -> void:
	var rows: PackedStringArray = ["QWERTYUIOP", "ASDFGHJKL", "ZXCVBNM"]
	_vkb_first_btn = null
	for r_str: String in rows:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", 4)
		_vkb_box.add_child(row)
		for ch: String in r_str:
			var kb := Button.new()
			kb.text = ch
			kb.custom_minimum_size = Vector2(46, 32)
			UITheme.style_button(kb, "dark")
			var letter: String = ch.to_lower()
			kb.pressed.connect(func() -> void: _vkb_insert(letter))
			row.add_child(kb)
			if _vkb_first_btn == null:
				_vkb_first_btn = kb
	var ctrl_row := HBoxContainer.new()
	ctrl_row.alignment = BoxContainer.ALIGNMENT_CENTER
	ctrl_row.add_theme_constant_override("separation", 6)
	_vkb_box.add_child(ctrl_row)

	var btn_bs := Button.new()
	btn_bs.text = "Hapus 1 Huruf"
	btn_bs.custom_minimum_size = Vector2(130, 32)
	UITheme.style_button(btn_bs, "danger")
	btn_bs.pressed.connect(_vkb_backspace)
	ctrl_row.add_child(btn_bs)

	var btn_clr := Button.new()
	btn_clr.text = "Kosongkan"
	btn_clr.custom_minimum_size = Vector2(110, 32)
	UITheme.style_button(btn_clr, "secondary")
	btn_clr.pressed.connect(_vkb_clear)
	ctrl_row.add_child(btn_clr)

	var btn_next := Button.new()
	btn_next.text = "Pindah Soal"
	btn_next.custom_minimum_size = Vector2(115, 32)
	UITheme.style_button(btn_next, "secondary")
	btn_next.pressed.connect(_vkb_next_field)
	ctrl_row.add_child(btn_next)

	var btn_ok := Button.new()
	btn_ok.text = "Jawab Semua"
	btn_ok.custom_minimum_size = Vector2(135, 32)
	UITheme.style_button(btn_ok, "primary")
	btn_ok.pressed.connect(_submit)
	ctrl_row.add_child(btn_ok)

func _vkb_target() -> LineEdit:
	if _active_edit != null and is_instance_valid(_active_edit) and _active_edit.is_visible_in_tree():
		return _active_edit
	if _active_puzzle != null and _active_puzzle.is_image_mode() and not image_answer_edits.is_empty():
		_active_edit = image_answer_edits[0]
		return _active_edit
	_active_edit = answer_edit
	return _active_edit

func _vkb_insert(ch: String) -> void:
	var target := _vkb_target()
	if target == null:
		return
	target.text += ch
	target.caret_column = target.text.length()
	_save_draft()

func _vkb_backspace() -> void:
	var target := _vkb_target()
	if target == null or target.text.is_empty():
		return
	target.text = target.text.substr(0, target.text.length() - 1)
	target.caret_column = target.text.length()
	_save_draft()

func _vkb_clear() -> void:
	var target := _vkb_target()
	if target == null:
		return
	target.text = ""
	_save_draft()

func _vkb_next_field() -> void:
	if image_answer_edits.size() <= 1:
		return
	var cur := image_answer_edits.find(_vkb_target())
	var nxt := (cur + 1) % image_answer_edits.size()
	_active_edit = image_answer_edits[nxt]
	status_label.text = "Sedang mengisi: Soal %d" % (nxt + 1)
	status_label.add_theme_color_override("font_color", UITheme.ACCENT_PRIMARY)

func _label(text: String, size: int, font: Font = null) -> Label:
	var l := Label.new()
	l.text = text
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", UITheme.TEXT_DARK)
	if font:
		l.add_theme_font_override("font", font)
	return l

func _set_aksara(text: String, font: Font) -> void:
	aksara_label.text = text
	if font:
		aksara_label.add_theme_font_override("font", font)
	else:
		aksara_label.remove_theme_font_override("font")

func open_board(board: StoryBoard, font: Font) -> void:
	door = null
	_active_puzzle = null
	title_label.text = board.title
	image_questions_box.visible = false
	door_box.visible = false
	_vkb_box.visible = false
	status_label.text = ""

	if board.image != null:
		board_image_rect.texture = board.image
		board_image_card.visible = true
		aksara_card.visible = false
		explain_box.visible = false
	else:
		board_image_card.visible = false
		aksara_card.visible = true
		_set_aksara(" ".join(board.words), font)
		for c in grid.get_children():
			c.queue_free()
		for i in mini(board.words.size(), board.meanings.size()):
			var w_lbl := _label(board.words[i], 26, font)
			w_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			grid.add_child(w_lbl)
			var m_lbl := _label("=  " + board.meanings[i], 15)
			m_lbl.autowrap_mode = TextServer.AUTOWRAP_OFF
			m_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			grid.add_child(m_lbl)
		translation_label.text = "Arti kalimat: " + board.translation
		explain_box.visible = true
	_show()
	_close_btn.grab_focus.call_deferred()

func open_door(puzzle: AksaraPuzzle, d) -> void:
	door = d
	_active_puzzle = puzzle
	title_label.text = "Soal di Pintu — %s" % puzzle.script_name
	board_image_card.visible = false
	explain_box.visible = false

	if puzzle.is_image_mode():
		aksara_card.visible = false
		door_box.visible = false
		_build_image_questions(puzzle, d)
		image_questions_box.visible = true
		status_label.text = "Lengkapi semua jawaban sesuai papan cerita, lalu tekan Jawab. (Ketikan tersimpan otomatis saat ditutup)"
		status_label.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		_show()
		_vkb_box.visible = GameManager.using_gamepad
		if not image_answer_edits.is_empty():
			var focus_idx := 0
			for i in image_answer_edits.size():
				if image_answer_edits[i].text.strip_edges().is_empty():
					focus_idx = i
					break
			_active_edit = image_answer_edits[focus_idx]
			if GameManager.using_gamepad and _vkb_first_btn != null:
				status_label.text = "Sedang mengisi: Soal %d  (gunakan D-Pad + A pada papan huruf)" % (focus_idx + 1)
				_vkb_first_btn.grab_focus.call_deferred()
			else:
				image_answer_edits[focus_idx].grab_focus.call_deferred()
				image_answer_edits[focus_idx].caret_column = image_answer_edits[focus_idx].text.length()
	else:
		image_questions_box.visible = false
		aksara_card.visible = true
		_set_aksara(" ".join(puzzle.question_words), puzzle.get_font())
		door_box.visible = true
		answer_edit.text = String(d.saved_single_answer) if (d != null and "saved_single_answer" in d) else ""
		_active_edit = answer_edit
		status_label.text = "Cocokkan tiap kata dengan papan cerita, artikan soalnya, lalu jawab."
		status_label.add_theme_color_override("font_color", UITheme.TEXT_MUTED)
		_show()
		_vkb_box.visible = GameManager.using_gamepad
		if GameManager.using_gamepad and _vkb_first_btn != null:
			_vkb_first_btn.grab_focus.call_deferred()
		else:
			answer_edit.grab_focus.call_deferred()
			answer_edit.caret_column = answer_edit.text.length()

func _build_image_questions(puzzle: AksaraPuzzle, d = null) -> void:
	for c in image_questions_box.get_children():
		c.queue_free()
	image_answer_edits.clear()

	var saved: PackedStringArray = d.saved_answers if (d != null and "saved_answers" in d) else PackedStringArray()
	var total := puzzle.question_images.size()
	for i in total:
		var card := PanelContainer.new()
		UITheme.style_inner_box(card, 12, false)
		image_questions_box.add_child(card)

		var col := VBoxContainer.new()
		col.add_theme_constant_override("separation", 8)
		card.add_child(col)

		var q_lbl := UITheme.make_title("Soal %d" % (i + 1), 15, false, false)
		col.add_child(q_lbl)

		var img_frame := PanelContainer.new()
		img_frame.add_theme_stylebox_override("panel", UITheme.make_box(Color.WHITE, UITheme.BORDER_SOFT, 1, 8, 8, 8))
		col.add_child(img_frame)

		var rect := TextureRect.new()
		rect.texture = puzzle.question_images[i]
		rect.custom_minimum_size = Vector2(640, 58)
		rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		rect.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		img_frame.add_child(rect)

		var edit := LineEdit.new()
		edit.placeholder_text = "Ketik jawaban soal %d..." % (i + 1)
		edit.custom_minimum_size.y = 40
		if i < saved.size():
			edit.text = saved[i]
		var idx_capture := i
		edit.focus_entered.connect(func() -> void:
			_active_edit = edit
			if GameManager.using_gamepad:
				_vkb_box.visible = true
				status_label.text = "Sedang mengisi: Soal %d" % (idx_capture + 1)
		)
		edit.text_changed.connect(func(_t: String) -> void: _save_draft())
		var next_idx := i + 1
		edit.text_submitted.connect(func(_t: String) -> void:
			if next_idx < image_answer_edits.size():
				image_answer_edits[next_idx].grab_focus()
			else:
				_submit()
		)
		col.add_child(edit)
		image_answer_edits.append(edit)

	var btn_row := HBoxContainer.new()
	btn_row.add_theme_constant_override("separation", 10)
	image_questions_box.add_child(btn_row)

	_vkb_toggle_btn = Button.new()
	_vkb_toggle_btn.text = "Papan Huruf (Controller)"
	_vkb_toggle_btn.custom_minimum_size.y = 42
	UITheme.style_button(_vkb_toggle_btn, "secondary")
	_vkb_toggle_btn.pressed.connect(func() -> void:
		_vkb_box.visible = not _vkb_box.visible
		if _vkb_box.visible and _vkb_first_btn != null:
			_vkb_first_btn.grab_focus.call_deferred()
	)
	btn_row.add_child(_vkb_toggle_btn)

	var submit_btn := Button.new()
	submit_btn.text = "Jawab Semua"
	submit_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	submit_btn.custom_minimum_size.y = 42
	UITheme.style_button(submit_btn, "primary")
	submit_btn.pressed.connect(_submit)
	btn_row.add_child(submit_btn)

func _save_draft() -> void:
	if door == null or _active_puzzle == null:
		return
	if _active_puzzle.is_image_mode():
		if "saved_answers" in door:
			var vals := PackedStringArray()
			for e in image_answer_edits:
				vals.append(e.text)
			door.saved_answers = vals
	else:
		if "saved_single_answer" in door:
			door.saved_single_answer = answer_edit.text

func _show() -> void:
	GameManager.hide_intro_banner()
	_backdrop.visible = true
	panel.visible = true
	get_tree().paused = true

func close() -> void:
	if not panel.visible:
		return
	_save_draft()
	_vkb_box.visible = false
	_backdrop.visible = false
	panel.visible = false
	door = null
	_active_puzzle = null
	get_tree().paused = false
	closed.emit()

func _submit() -> void:
	if door == null:
		return
	var ok := false
	if _active_puzzle != null and _active_puzzle.is_image_mode():
		var vals := PackedStringArray()
		for e in image_answer_edits:
			vals.append(e.text)
		ok = door.try_answers(vals)
	else:
		ok = door.try_answer(answer_edit.text)
	if ok:
		close()
	else:
		status_label.text = "Jawaban belum tepat. Periksa lagi papan cerita."
		status_label.add_theme_color_override("font_color", UITheme.ACCENT_DANGER)

func _unhandled_input(event: InputEvent) -> void:
	if panel.visible and event.is_action_pressed("ui_cancel"):
		close()
		get_viewport().set_input_as_handled()

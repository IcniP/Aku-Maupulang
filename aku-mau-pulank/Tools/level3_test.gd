extends Node
# Skrip uji Level 3. Dijalankan sebagai scene (supaya autoload Inventory/InventoryUI/StoryUI ada).
# Dari folder projek (setelah projek pernah dibuka/di-import):
#   godot --headless --path . res://Tools/level3_test.tscn
# Bagian A: generator untuk 100 seed (allow_zero true & false).
# Bagian B: simulasi permainan di Scene/level3.tscn (interaksi E, UI, panel kode, pintu).

var _gagal := 0

func _ready() -> void:
	var pool := _muat_pool()
	print("=== Pool: %d karya ===" % pool.size())
	_uji_pool(pool)
	_uji_generator(pool, true)
	_uji_generator(pool, false)
	_uji_clue(pool)
	await _uji_scene_objek(pool)
	await _uji_scene()
	await _uji_clue_scene(pool)
	print("\n=== SELESAI: %s ===" % ("SEMUA LULUS" if _gagal == 0 else "%d PEMERIKSAAN GAGAL" % _gagal))
	get_tree().quit(0 if _gagal == 0 else 1)

func _cek(kondisi: bool, pesan: String) -> void:
	if kondisi:
		print("  [ok]   ", pesan)
	else:
		_gagal += 1
		print("  [GAGAL] ", pesan)

func _muat_pool() -> Array[ExhibitData]:
	var out: Array[ExhibitData] = []
	var dir := DirAccess.open("res://Exhibits")
	var nama_unik := {}
	for f in dir.get_files():
		var nama := f.trim_suffix(".remap")
		if nama.ends_with(".tres"):
			nama_unik[nama] = true
	var urut: Array = nama_unik.keys()
	urut.sort()
	for nama in urut:
		var res := load("res://Exhibits/" + nama)
		if res is ExhibitData:
			out.append(res)
	return out

# ------------------------------------------------------------------ Bagian 0: isi pool

func _uji_pool(pool: Array[ExhibitData]) -> void:
	print("\n=== 0. Isi pool Exhibits/ ===")
	var n_patung := 0
	var n_lukisan := 0
	var id_unik := {}
	var kata_ok := true
	var warna_ok := true
	var min_layak := 999
	var kata_re := RegEx.new()
	kata_re.compile("[A-Za-z]+(?:-[A-Za-z]+)*")
	for e in pool:
		if e.tipe == ExhibitData.Tipe.PATUNG:
			n_patung += 1
		else:
			n_lukisan += 1
		id_unik[e.id] = true
		var jumlah_kata := e.deskripsi.split(" ", false).size()
		var layak := 0
		for m: RegExMatch in kata_re.search_all(e.deskripsi):
			if m.get_string().replace("-", "").length() >= Level3Data.MIN_PANJANG_KATA:
				layak += 1
		min_layak = mini(min_layak, layak)
		if jumlah_kata < 40 or jumlah_kata > 60:
			kata_ok = false
		if layak < Level3Data.MAKS_PER_WARNA + 1 or e.deskripsi.contains("[") or e.judul == "" or e.daerah == "":
			warna_ok = false
		print("  %-34s %-7s %2d kata, %2d kata layak warna" % [e.judul, "patung" if e.tipe == ExhibitData.Tipe.PATUNG else "lukisan", jumlah_kata, layak])
	_cek(n_patung == 10 and n_lukisan == 7, "pool lengkap: %d patung + %d lukisan" % [n_patung, n_lukisan])
	_cek(id_unik.size() == pool.size(), "id semua karya unik")
	_cek(kata_ok, "semua deskripsi 40-60 kata")
	_cek(warna_ok, "tiap label punya >= %d kata (>= 3 huruf) untuk diwarnai, tanpa '[' dan field terisi (min %d)" % [Level3Data.MAKS_PER_WARNA + 1, min_layak])

# ------------------------------------------------------------------ Bagian A

func _uji_generator(pool: Array[ExhibitData], allow_zero: bool) -> void:
	print("\n=== A. Generator, 100 seed, allow_zero=%s ===" % allow_zero)
	var gagal_seed: Array[int] = []
	var butuh_ulang: Array[int] = []
	var kode_unik := {}
	var min_hitung := 99
	var maks_hitung := -1
	var ada_nol := 0
	var tipe_kertas := [0, 0, 0]
	for s in range(1, 101):
		var konf := Level3Generator.konfigurasi_standar(pool, allow_zero, s)
		var h := Level3Generator.buat(konf)
		var hitung := ""
		for w in Level3Data.nama_warna():
			hitung += " %s=%d" % [w.substr(0, 3), h.jumlah_warna.get(w, -1)]
			min_hitung = mini(min_hitung, int(h.jumlah_warna.get(w, 99)))
			maks_hitung = maxi(maks_hitung, int(h.jumlah_warna.get(w, -1)))
		# validasi ulang di luar generator, dari data akhir
		var galat := Level3Generator.validasi(konf, h)
		var ok := h.valid() and galat.is_empty()
		print("seed %3d | kode %s |%s | percobaan %d | %s" % [s, h.kode_teks(), hitung, h.percobaan, "LOLOS" if ok else "GAGAL " + ", ".join(h.galat)])
		if not ok:
			gagal_seed.append(s)
		if h.percobaan > 1:
			butuh_ulang.append(s)
		kode_unik[h.kode_teks()] = true
		if h.kode.has(0):
			ada_nol += 1
		for kr in h.kertas:
			tipe_kertas[kr.tipe] += 1
	print("--- ringkasan ---")
	print("seed gagal setelah %d percobaan: %s" % [Level3Data.MAKS_PERCOBAAN, str(gagal_seed) if not gagal_seed.is_empty() else "tidak ada"])
	print("seed yang butuh acak ulang: %s" % (str(butuh_ulang) if not butuh_ulang.is_empty() else "tidak ada"))
	print("kode berbeda: %d dari 100 | seed dengan angka 0 pada kode: %d" % [kode_unik.size(), ada_nol])
	print("jumlah per warna: min %d, maks %d" % [min_hitung, maks_hitung])
	print("tipe kertas (pojok/lantai/terselip): %s" % str(tipe_kertas))
	_cek(gagal_seed.is_empty(), "100 seed lolos validasi (allow_zero=%s)" % allow_zero)
	_cek(maks_hitung <= Level3Data.MAKS_PER_WARNA, "tidak ada warna > %d" % Level3Data.MAKS_PER_WARNA)
	_cek(min_hitung >= (0 if allow_zero else 1), "batas bawah warna sesuai allow_zero")

	# seed yang sama harus menghasilkan permainan yang sama
	var a := Level3Generator.buat(Level3Generator.konfigurasi_standar(pool, allow_zero, 42))
	var b := Level3Generator.buat(Level3Generator.konfigurasi_standar(pool, allow_zero, 42))
	_cek(a.kode == b.kode and a.karya[0].bbcode == b.karya[0].bbcode, "seed sama -> hasil sama")

# ------------------------------------------------------------------ Bagian B

func _tunggu(n: int = 2) -> void:
	for _i in n:
		await get_tree().physics_frame
	await get_tree().process_frame

func _tekan(aksi: String) -> void:
	# tunggu satu frame: Area "interacting" mengurutkan daftar objek terdekat di _process, jadi daftar sudah terurut
	await get_tree().process_frame
	var ev := InputEventAction.new()
	ev.action = aksi
	ev.pressed = true
	Input.parse_input_event(ev)
	await _tunggu()

func _uji_scene() -> void:
	print("\n=== B. Simulasi permainan di Scene/level3.tscn ===")
	var lvl: Node = load("res://Scene/level3.tscn").instantiate()
	add_child(lvl)
	lvl.next_scene = null   # di game asli next_scene = Level 4; dikosongkan hanya untuk menguji toast "belum tersedia"
	await _tunggu(3)
	var hasil: Level3Generator.Hasil = lvl.hasil
	var ui: Level3UI = lvl.ui
	var pemain: Player = lvl.get_node("Y-Sort/Player")
	var interacting: Node = pemain.get_node("interacting")
	_cek(hasil != null and hasil.valid(), "level3.tscn memuat dan hasil generator valid")
	_cek(ui != null, "Level3UI dibuat lewat kode")
	print("  kode jawaban permainan ini: %s" % hasil.kode_teks())

	var karya_nodes := get_tree().get_nodes_in_group("karya_pameran")
	var kertas_nodes := get_tree().get_nodes_in_group("kertas_petunjuk")
	var panel_nodes := get_tree().get_nodes_in_group("panel_kode")
	var n_terselip := 0
	for k in hasil.kertas:
		if k.tipe == Level3Generator.TipeKertas.TERSELIP:
			n_terselip += 1
	_cek(karya_nodes.size() == 7, "7 karya muncul (4 patung + 3 lukisan)")
	_cek(kertas_nodes.size() == Level3Data.CODE_LENGTH - n_terselip, "kertas pojok/lantai muncul sebagai objek (%d)" % kertas_nodes.size())
	_cek(panel_nodes.size() == 1, "1 panel kode")

	var layer_ok := true
	for n in karya_nodes + kertas_nodes + panel_nodes:
		if n.collision_layer != 2 or n.collision_mask != 0:
			layer_ok = false
	_cek(layer_ok, "semua Interactable di collision layer 2")

	# patung punya StaticBody2D, lukisan tidak
	var badan_ok := true
	for n in karya_nodes:
		var punya := false
		for c in n.get_children():
			if c is StaticBody2D:
				punya = true
		if (n.data.tipe == ExhibitData.Tipe.PATUNG) != punya:
			badan_ok = false
	_cek(badan_ok, "patung punya StaticBody2D, lukisan tidak")

	# patung benar-benar menghalangi (query fisika)
	var ruang := pemain.get_world_2d().direct_space_state
	var patung_menghalangi := true
	for n in karya_nodes:
		if n.data.tipe == ExhibitData.Tipe.PATUNG:
			var q := PhysicsPointQueryParameters2D.new()
			q.position = n.global_position + Vector2(0, -3)
			q.collide_with_bodies = true
			if ruang.intersect_point(q).is_empty():
				patung_menghalangi = false
	_cek(patung_menghalangi, "titik di dasar patung terdeteksi sebagai benda padat")

	# tombol N tidak bentrok dengan aksi lain
	var bentrok := false
	for aksi in InputMap.get_actions():
		if aksi == "catatan":
			continue
		for ev in InputMap.action_get_events(aksi):
			if ev is InputEventKey and ev.physical_keycode == KEY_N:
				bentrok = true
	_cek(InputMap.has_action("catatan") and not bentrok, "aksi 'catatan' (N) terdaftar lewat kode dan tidak bentrok")

	# --- interaksi tiap karya (posisi berdiri nyata, E sungguhan) ---
	for n in karya_nodes:
		var berdiri: Vector2 = n.global_position + (Vector2(0, -88 - n.global_position.y) if n.data.tipe == ExhibitData.Tipe.LUKISAN else Vector2(0, 14))
		pemain.global_position = berdiri
		await _tunggu(3)
		var terdekat: Node = null
		for a in interacting.current_interaction:
			if terdekat == null or a.global_position.distance_to(berdiri) < terdekat.global_position.distance_to(berdiri):
				terdekat = a
		_cek(interacting.current_interaction.has(n), "%s: terjangkau dari posisi berdiri (%s)" % [n.data.judul, n.interact_name])
		if terdekat != n:
			print("    (catatan: yang terdekat = %s)" % terdekat.name)
		var sebelum := ui.jumlah_catatan()
		await _tekan("interact")
		_cek(ui.sedang_terbuka() and get_tree().paused, "%s: E membuka panel label dan game pause" % n.data.judul)
		_cek(ui._teks_label.text.contains(n.data.judul) and ui._teks_label.get_parsed_text().contains(n.data.judul), "%s: label menampilkan judul" % n.data.judul)
		if n.kertas != null:
			_cek(ui._tombol_kertas.visible, "%s: tombol 'Ambil kertas terselip' muncul" % n.data.judul)
			ui._tombol_kertas.pressed.emit()
			await _tunggu()
			_cek(ui.jumlah_catatan() == sebelum + 1, "%s: kertas terselip masuk Catatan" % n.data.judul)
		else:
			_cek(not ui._tombol_kertas.visible, "%s: tidak ada tombol kertas" % n.data.judul)
		await _tekan("ui_cancel")
		_cek(not ui.sedang_terbuka() and not get_tree().paused, "%s: ui_cancel menutup panel dan melepas pause" % n.data.judul)
		await _tunggu()

	# --- kertas di lantai/pojok ---
	for n in kertas_nodes:
		pemain.global_position = n.global_position
		await _tunggu(3)
		var sebelum := ui.jumlah_catatan()
		await _tekan("interact")
		_cek(ui.jumlah_catatan() == sebelum + 1 and not n.visible, "kertas '%s' diambil dengan E dan hilang dari lantai" % n.data.teks)
		await _tunggu(3)
		_cek(not interacting.current_interaction.has(n), "kertas yang diambil keluar dari daftar interaksi")

	# --- Catatan (N) ---
	_cek(ui.jumlah_catatan() == Level3Data.CODE_LENGTH, "semua %d kertas terkumpul di Catatan" % Level3Data.CODE_LENGTH)
	await _tekan("catatan")
	_cek(ui.sedang_terbuka() and ui._panel_catatan.visible, "N membuka Catatan")
	for kr in hasil.kertas:
		var teks_cat := ui._teks_catatan.get_parsed_text()
		_cek(teks_cat.contains(kr.warna.to_upper()) and teks_cat.contains("Digit %d" % (kr.posisi_angka + 1)), "Catatan memuat kertas '%s' sebagai kotak (Digit %d = %s)" % [kr.teks, kr.posisi_angka + 1, kr.warna.to_upper()])
	await _tekan("catatan")
	_cek(not ui.sedang_terbuka() and not get_tree().paused, "N lagi menutup Catatan")

	# --- panel kode dan pintu ---
	var panel: PanelKode = panel_nodes[0]
	var pintu: Node2D = lvl.pintu
	pemain.global_position = panel.global_position + Vector2(0, -18)
	await _tunggu(3)
	_cek(interacting.current_interaction.has(panel), "panel kode terjangkau (%s)" % panel.interact_name)
	await _tekan("interact")
	_cek(ui.sedang_terbuka() and ui._panel_kode.visible, "E membuka panel kode")
	var salah := ""
	for d in hasil.kode:
		salah += str((d + 1) % 10)
	ui._edit_kode.text = salah
	ui._kirim_kode()
	await _tunggu()
	_cek(ui.sedang_terbuka() and not panel.terbuka, "kode salah (%s): pintu tetap tertutup, panel tetap terbuka" % salah)
	ui._edit_kode.text = hasil.kode_teks()
	ui._kirim_kode()
	await _tunggu(3)
	_cek(panel.terbuka and not ui.sedang_terbuka() and not get_tree().paused, "kode benar (%s): pintu terbuka, panel menutup" % hasil.kode_teks())
	_cek(pintu.get_node("Pintu/CollisionShape2D").disabled and not pintu.visible, "collision pintu nonaktif dan pintu disembunyikan")
	_cek(lvl.get_node_or_null("PemicuKeluar") != null, "pemicu keluar dibuat di ambang pintu")

	# melangkah ke pintu tanpa next_scene: tidak crash, muncul toast
	pemain.global_position = lvl.posisi_pintu + Vector2(0, -30)
	await _tunggu(2)
	pemain.global_position = lvl.posisi_pintu
	await _tunggu(4)
	_cek(get_tree().root.get_node("InventoryUI").toast_label.text == "Level berikutnya belum tersedia", "next_scene kosong: toast 'Level berikutnya belum tersedia', tidak crash")
	lvl.queue_free()
	await _tunggu()

# ------------------------------------------------------------------ C: clue (logika murni)

func _uji_clue(pool: Array[ExhibitData]) -> void:
	print("\n=== C. Clue Level 3 (Level3Clue + penempatan kertas clue, logika murni) ===")
	var konf := Level3Generator.konfigurasi_standar(pool, true, 5)
	var h := Level3Generator.buat(konf)
	var semua := {}
	for k in h.karya:
		semua[k.data.id] = {"judul": k.data.judul, "jumlah": Level3Clue.ringkas_label(k.bbcode)}
	var tot := Level3Clue.total_sebagian(semua)
	var cocok := true
	for w in Level3Data.nama_warna():
		if tot[w] != h.jumlah_warna[w]:
			cocok = false
	_cek(cocok, "hitungan otomatis per label, dijumlahkan, sama dengan jumlah per warna dari generator")
	var kotak_ok := true
	var lb := RichTextLabel.new()
	lb.bbcode_enabled = true
	add_child(lb)
	for kr in h.kertas:
		var s := Level3Clue.kotak_kertas(kr)
		lb.text = s
		var polos := lb.get_parsed_text()
		if s.count("[lb]") != Level3Data.CODE_LENGTH or polos.count("?") != Level3Data.CODE_LENGTH - 1 or not polos.contains(kr.warna.to_upper()):
			kotak_ok = false
		var bagian := polos.split("  ", false)
		if bagian.size() != Level3Data.CODE_LENGTH or not bagian[kr.posisi_angka].contains(kr.warna.to_upper()):
			kotak_ok = false
	_cek(kotak_ok, "kertas kode tampil sebagai kotak: warna tepat di digit yang ditanyakan, sisanya '?'")
	lb.text = Level3Clue.baris_label("Judul [uji]", {"merah": 2, "biru": 1})
	_cek(lb.get_parsed_text() == "Judul [uji]: merah 2, biru 1", "baris label per warna: '%s'" % lb.get_parsed_text())

	# isi kertas clue
	_cek(Level3Data.CLUE_KERTAS.size() >= Level3Data.JUMLAH_CLUE, "teks clue cukup: %d teks untuk %d kertas" % [Level3Data.CLUE_KERTAS.size(), Level3Data.JUMLAH_CLUE])
	var isi_ok := true
	var judul_unik := {}
	for i in Level3Data.JUMLAH_CLUE:
		var isi := Level3Clue.isi_clue(i)
		lb.text = isi
		judul_unik[Level3Clue.judul_clue(i)] = true
		if isi.contains("{") or lb.get_parsed_text().strip_edges() == "":
			isi_ok = false
	_cek(isi_ok and judul_unik.size() == Level3Data.JUMLAH_CLUE, "tiap kertas clue punya judul berbeda dan penanda {CONTOH}/{KAMUS} sudah terganti")
	lb.text = Level3Clue.isi_clue(1)
	_cek(lb.get_parsed_text().contains("[ KUNING ]  [ ? ]  [ ? ]") and lb.get_parsed_text().contains("digit ke-1"), "clue 'Cara Membaca Kertas Kode' memuat contoh kotak [ KUNING ] [ ? ] [ ? ]")
	lb.text = Level3Clue.isi_clue(3)
	var kamus_ok := true
	for w in Level3Data.nama_warna():
		if not lb.get_parsed_text().contains(w.to_upper()):
			kamus_ok = false
	_cek(kamus_ok, "clue 'Kamus Warna' memuat keenam warna")
	lb.text = Level3Clue.isi_clue(4)
	_cek(lb.get_parsed_text().contains("tidak bisa diambil"), "clue terakhir menjelaskan bahwa kertas clue tidak bisa diambil")
	lb.free()

	# sebaran lokasi kertas clue di 200 seed
	var jenis := [0, 0, 0, 0]
	var gagal := 0
	var dinding_bawah := 0
	for s in range(1, 201):
		var hh := Level3Generator.buat(Level3Generator.konfigurasi_standar(pool, true, s))
		if not hh.valid() or hh.clue.size() != Level3Data.JUMLAH_CLUE:
			gagal += 1
			continue
		var teks_ids := {}
		for c in hh.clue:
			jenis[c.tipe] += 1
			teks_ids[c.indeks_teks] = true
			if c.tipe != Level3Generator.TipeClue.LANTAI and c.tipe != Level3Generator.TipeClue.TERSELIP and c.posisi.y > 70.0:
				dinding_bawah += 1
		if teks_ids.size() != Level3Data.JUMLAH_CLUE:
			gagal += 1
	print("  sebaran clue di 200 seed (lantai / dinding atas / dinding samping / terselip di lukisan): %s" % str(jenis))
	_cek(gagal == 0, "200 seed: tiap permainan punya %d kertas clue dengan teks berbeda dan lolos validasi" % Level3Data.JUMLAH_CLUE)
	_cek(jenis[0] > 0 and jenis[1] > 0 and jenis[2] > 0 and jenis[3] > 0, "keempat jenis lokasi clue muncul (lantai, dinding atas, dinding samping, terselip di lukisan)")
	_cek(dinding_bawah == 0, "tidak ada kertas clue yang menempel di dinding bawah")

# Cari seed yang menghasilkan keempat jenis lokasi clue, supaya uji scene deterministik.
func _cari_seed_lengkap(pool: Array[ExhibitData]) -> int:
	for s in range(1, 500):
		var hh := Level3Generator.buat(Level3Generator.konfigurasi_standar(pool, true, s))
		if not hh.valid():
			continue
		var ada := [false, false, false, false]
		for c in hh.clue:
			ada[c.tipe] = true
		if ada[0] and ada[1] and ada[2] and ada[3]:
			return s
	return 0

# ------------------------------------------------------------------ C2: clue di scene

func _uji_clue_scene(pool: Array[ExhibitData]) -> void:
	print("\n=== C2. Kertas clue di Scene/level3.tscn (baca berulang, tidak hilang, Catatan otomatis, HUD, banner) ===")
	var seed_lengkap := _cari_seed_lengkap(pool)
	_cek(seed_lengkap != 0, "ada seed dengan keempat jenis lokasi clue (seed %d)" % seed_lengkap)
	var lvl: Node = load("res://Scene/level3.tscn").instantiate()
	lvl.debug_seed = seed_lengkap
	add_child(lvl)
	lvl.next_scene = null
	await _tunggu(3)
	var hasil: Level3Generator.Hasil = lvl.hasil
	var ui: Level3UI = lvl.ui
	var pemain: Player = lvl.get_node("Y-Sort/Player")
	var interacting: Node = pemain.get_node("interacting")
	_cek(hasil != null and hasil.valid() and hasil.seed_dasar == seed_lengkap, "level dimuat dengan debug_seed %d" % seed_lengkap)
	_cek(get_tree().get_nodes_in_group("papan_petunjuk").is_empty(), "papan petunjuk lama sudah tidak ada")
	var clue_nodes := get_tree().get_nodes_in_group("kertas_clue")
	var n_terselip := 0
	for c in hasil.clue:
		if c.tipe == Level3Generator.TipeClue.TERSELIP:
			n_terselip += 1
	_cek(clue_nodes.size() == Level3Data.JUMLAH_CLUE - n_terselip and n_terselip >= 1, "kertas clue di ruangan: %d + %d terselip di lukisan = %d" % [clue_nodes.size(), n_terselip, Level3Data.JUMLAH_CLUE])
	var layer_ok := true
	var posisi_ok := true
	for n in clue_nodes:
		if n.collision_layer != 2 or n.collision_mask != 0 or n.interact_name != "Baca kertas":
			layer_ok = false
		if n.data.tipe == Level3Generator.TipeClue.DINDING_ATAS and not is_equal_approx(n.position.y, Level3Data.GARIS_DINDING_Y):
			posisi_ok = false
		if n.data.tipe == Level3Generator.TipeClue.DINDING_SAMPING and absf(n.position.x) != 186.0:
			posisi_ok = false
	_cek(layer_ok, "kertas clue: Interactable di layer 2, interact_name 'Baca kertas'")
	_cek(posisi_ok, "kertas clue dinding atas tepat di garis dinding, dinding samping di sisi kiri/kanan")
	_cek(ui._hud.text == "Label dibaca: 0/7   Kertas kode: 0/3   Clue dibaca: 0/5", "penghitung progres awal: '%s'" % ui._hud.text)
	_cek(ui._banner.visible and ui._banner.modulate.a > 0.9 and Level3Data.TEKS_BANNER.contains("kertas petunjuk"), "banner misi tampil dan menyebut kertas petunjuk")

	# baca tiap kertas clue di ruangan dua kali: tidak hilang
	var dibaca_judul := {}
	for n in clue_nodes:
		var berdiri: Vector2 = n.global_position + Vector2(0, 6)
		if n.data.tipe == Level3Generator.TipeClue.DINDING_ATAS:
			berdiri = Vector2(n.global_position.x, -80)
		elif n.data.tipe == Level3Generator.TipeClue.DINDING_SAMPING:
			berdiri = Vector2(n.global_position.x - signf(n.global_position.x) * 2.0, n.global_position.y + 6)
		pemain.global_position = berdiri
		await _tunggu(3)
		_cek(interacting.current_interaction.has(n), "clue '%s' (%s) terjangkau dari lantai" % [Level3Clue.judul_clue(n.data.indeks_teks), Level3Generator.TipeClue.keys()[n.data.tipe]])
		for ulang in 2:
			await _tekan("interact")
			var judul_panel := ui._judul_clue.text
			_cek(ui.sedang_terbuka() and ui._panel_clue.visible and get_tree().paused and judul_panel == Level3Clue.judul_clue(n.data.indeks_teks) and not ui._tombol_kembali.visible, "  bacaan ke-%d: panel kertas clue '%s' terbuka (tanpa tombol kembali)" % [ulang + 1, judul_panel])
			await _tekan("ui_cancel")
			await _tunggu(2)
			_cek(not ui.sedang_terbuka() and not get_tree().paused and n.visible and is_instance_valid(n) and interacting.current_interaction.has(n), "  setelah ditutup, kertas clue tetap di tempatnya dan bisa dibaca lagi")
		dibaca_judul[n.data.indeks_teks] = true
	_cek(ui.jumlah_clue_dibaca() == clue_nodes.size() and ui._hud.text.contains("Clue dibaca: %d/5" % clue_nodes.size()), "HUD menghitung clue dibaca: '%s'" % ui._hud.text)

	# clue terselip di lukisan: dari label, bisa kembali ke label, tidak hilang
	var karya_nodes := get_tree().get_nodes_in_group("karya_pameran")
	for n in karya_nodes:
		var berdiri2: Vector2 = n.global_position + (Vector2(0, -88 - n.global_position.y) if n.data.tipe == ExhibitData.Tipe.LUKISAN else Vector2(0, 14))
		pemain.global_position = berdiri2
		await _tunggu(3)
		await _tekan("interact")
		var punya: bool = n.clue != null
		_cek(ui._tombol_clue.visible == punya, "%s: tombol 'Baca kertas terselip' %s" % [n.data.judul, "muncul (ada clue terselip)" if punya else "tidak muncul (memang tidak ada)"])
		if punya:
			for ulang in 2:
				ui._tombol_clue.pressed.emit()
				await _tunggu()
				_cek(ui._panel_clue.visible and not ui._panel_label.visible and ui._tombol_kembali.visible and ui._judul_clue.text == Level3Clue.judul_clue(n.clue.indeks_teks), "  bacaan ke-%d: kertas terselip '%s' terbuka dengan tombol 'Kembali ke label'" % [ulang + 1, ui._judul_clue.text])
				ui._tombol_kembali.pressed.emit()
				await _tunggu()
				_cek(ui._panel_label.visible and not ui._panel_clue.visible and ui.sedang_terbuka(), "  'Kembali ke label' menampilkan lagi label %s" % n.data.judul)
		await _tekan("ui_cancel")
		await _tunggu()
	_cek(ui.jumlah_clue_dibaca() == Level3Data.JUMLAH_CLUE and ui._hud.text.contains("Clue dibaca: 5/5"), "semua 5 kertas clue sudah dibaca: '%s'" % ui._hud.text)
	_cek(ui.jumlah_dibaca() == 7 and ui._hud.text.begins_with("Label dibaca: 7/7"), "ketujuh label ikut terbaca saat memeriksa lukisan/patung")

	# Catatan otomatis dan kertas kode
	await _tekan("catatan")
	var cat7 := ui._teks_catatan.get_parsed_text()
	var semua_baris := true
	for k in hasil.karya:
		if not cat7.contains(k.data.judul):
			semua_baris = false
	_cek(semua_baris and not cat7.contains("(hitungan belum lengkap)"), "Catatan memuat hitungan ketujuh label")
	_cek(not cat7.contains("TOTAL") and not cat7.contains(hasil.kode_teks()), "Catatan tidak menjumlahkan total dan tidak membocorkan kode")
	await _tekan("catatan")
	for kr in hasil.kertas:
		ui.tambah_catatan(kr)
	_cek(ui._hud.text.contains("Kertas kode: 3/3"), "HUD setelah 3 kertas kode: '%s'" % ui._hud.text)
	await _tekan("catatan")
	var cat3 := ui._teks_catatan.get_parsed_text()
	_cek(cat3.contains("KERTAS KODE") and cat3.contains("[ ? ]") and cat3.contains("Digit 1 = jumlah kata") and cat3.contains("KAMUS WARNA"), "Catatan: kertas kode berbentuk kotak, 'Digit N = jumlah kata WARNA', kamus warna")
	await _tekan("catatan")
	pemain.global_position = lvl.panel_kode.global_position + Vector2(0, -6)
	await _tunggu(3)
	await _tekan("interact")
	_cek(ui._isi_kode.text.contains("Kertas ditemukan: 3/3"), "panel kode menampilkan 'Kertas ditemukan: 3/3'")
	await _tekan("ui_cancel")
	await _tunggu()

	# banner memudar sendiri
	await get_tree().create_timer(Level3Data.DURASI_BANNER + 1.6, true).timeout
	_cek(not ui._banner.visible, "banner misi memudar dan hilang sendiri setelah %d detik" % int(Level3Data.DURASI_BANNER))
	lvl.queue_free()
	await _tunggu()

# ------------------------------------------------------------------ D: objek Level 3 sebagai scene (untuk Farisi)

const SCENE_OBJEK := {
	"res://Scene/karya_patung.tscn": "patung",
	"res://Scene/karya_lukisan.tscn": "lukisan",
	"res://Scene/kertas_kode.tscn": "kertas",
	"res://Scene/kertas_clue_lantai.tscn": "kertas",
	"res://Scene/kertas_clue_dinding_atas.tscn": "kertas",
	"res://Scene/kertas_clue_dinding_samping.tscn": "kertas",
}

func _uji_scene_objek(pool: Array[ExhibitData]) -> void:
	print("\n=== D. Objek Level 3 sebagai scene (Scene/karya_*.tscn, Scene/kertas_*.tscn) ===")
	var semua_ok := true
	for path in SCENE_OBJEK:
		var paket := load(path) as PackedScene
		if paket == null:
			_cek(false, "scene ada dan bisa dimuat: %s" % path)
			semua_ok = false
			continue
		var n := paket.instantiate()
		var gambar := n.get_node_or_null("Gambar")
		if gambar == null:
			gambar = n.get_node_or_null("Tampilan/Gambar")
		var ok: bool = gambar is Sprite2D and (gambar as Sprite2D).texture != null and n.get_node_or_null("Jangkauan") is CollisionShape2D \
				and n is Interactable and n.collision_layer == 2 and n.collision_mask == 0
		var jenis: String = SCENE_OBJEK[path]
		var punya_badan := false
		for c in n.get_children():
			if c is StaticBody2D:
				punya_badan = true
		if jenis == "patung":
			ok = ok and punya_badan and n.get_node_or_null("Badan/Tabrakan") is CollisionShape2D
		else:
			ok = ok and not punya_badan   # lukisan menempel di dinding; kertas tidak menghalangi
		if not ok:
			semua_ok = false
			print("  [masalah] ", path)
		n.free()
	_cek(semua_ok, "6 scene objek: ada node 'Gambar' bertekstur placeholder, 'Jangkauan', layer interaksi 2; hanya patung punya 'Badan' (StaticBody2D)")
	var file_png_ok := true
	for nama in ["patung", "lukisan", "kertas_kode", "kertas_clue_lantai", "kertas_clue_dinding_atas", "kertas_clue_dinding_samping"]:
		if not ResourceLoader.exists("res://Assets/Level3/%s.png" % nama):
			file_png_ok = false
	_cek(file_png_ok, "keenam PNG placeholder ada di Assets/Level3/ (Farisi tinggal menimpa file yang sama)")
	var tinggi_patung := (load("res://Assets/Level3/patung.png") as Texture2D).get_height()
	_cek(tinggi_patung == 32 and (load("res://Assets/Level3/patung.png") as Texture2D).get_width() == 16, "placeholder patung berukuran 16x32 (ukuran lemari Level 1)")

	# gambar per karya (.tres) tetap bisa menimpa gambar scene, dengan tinggi tampilan sama
	var img := Image.create(32, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color.RED)
	var tex := ImageTexture.create_from_image(img)
	var d_patung := ExhibitData.new()
	d_patung.id = &"uji_patung"
	d_patung.tipe = ExhibitData.Tipe.PATUNG
	d_patung.judul = "Uji"
	d_patung.texture = tex
	var kp := KaryaPameran.buat(d_patung, Vector2(10, 20), "", null)
	var g := kp.get_node("Gambar") as Sprite2D
	_cek(g.texture == tex and is_equal_approx(g.texture.get_height() * g.scale.y, 32.0) and is_equal_approx(g.position.y, -16.0), "texture karya menimpa gambar patung: tinggi tampilan tetap 32 px, kaki di titik (0,0)")
	_cek(kp.position == Vector2(10, 20) and kp.interact_name == "Periksa Patung" and kp.get_node_or_null("Badan") != null, "patung dari scene: posisi, interact_name, dan Badan benar")
	kp.free()
	var d_luk := ExhibitData.new()
	d_luk.id = &"uji_lukisan"
	d_luk.tipe = ExhibitData.Tipe.LUKISAN
	d_luk.judul = "Uji"
	d_luk.texture = tex
	var kl := KaryaPameran.buat(d_luk, Vector2.ZERO, "", null)
	var gl := kl.get_node("Gambar") as Sprite2D
	_cek(is_equal_approx(gl.texture.get_height() * gl.scale.y, 16.0) and kl.interact_name == "Periksa Lukisan" and kl.get_node_or_null("Badan") == null, "lukisan dari scene: tinggi tampilan 16 px, tanpa StaticBody2D")
	kl.free()

	# objek contoh di editor: ada saat scene dimuat, dibuang otomatis saat game jalan
	var paket_level := load("res://Scene/level3.tscn") as PackedScene
	var lvl := paket_level.instantiate()
	var pratinjau := lvl.get_node_or_null("PratinjauEditor")
	var n_patung := 0
	var n_lukisan := 0
	var n_kertas := 0
	var posisi_ok := true
	if pratinjau != null:
		var slot_lantai := Level3Generator.slot_grid(Level3Data.AREA_LANTAI, Level3Data.KOLOM_LANTAI, Level3Data.BARIS_LANTAI)
		var slot_dinding := Level3Generator.slot_garis(Level3Data.GARIS_DINDING_Y, Level3Data.RENTANG_X_DINDING, Level3Data.JUMLAH_SLOT_DINDING)
		for c in pratinjau.get_children():
			if c.scene_file_path.ends_with("karya_patung.tscn"):
				n_patung += 1
				var ada := false
				for s in slot_lantai:
					if (c as Node2D).position.distance_to(s) < 0.01:
						ada = true
				posisi_ok = posisi_ok and ada
			elif c.scene_file_path.ends_with("karya_lukisan.tscn"):
				n_lukisan += 1
				var ada2 := false
				for s in slot_dinding:
					if (c as Node2D).position.distance_to(s) < 0.01:
						ada2 = true
				posisi_ok = posisi_ok and ada2
			elif c.scene_file_path.contains("kertas_"):
				n_kertas += 1
	_cek(pratinjau != null and n_patung == 8 and n_lukisan == 6 and n_kertas == 7, "level3.tscn memuat objek contoh untuk editor: %d patung (semua slot lantai), %d lukisan (semua slot dinding), %d kertas" % [n_patung, n_lukisan, n_kertas])
	_cek(posisi_ok, "posisi objek contoh tepat di slot lantai/dinding yang dipakai generator")
	add_child(lvl)
	lvl.next_scene = null
	await _tunggu(3)
	_cek(lvl.get_node_or_null("PratinjauEditor") == null, "saat game jalan, objek contoh dihapus otomatis")
	_cek(get_tree().get_nodes_in_group("karya_pameran").size() == 7 and get_tree().get_nodes_in_group("kertas_clue").size() + get_tree().get_nodes_in_group("kertas_petunjuk").size() >= 3, "hanya objek acak yang tersisa: 7 karya dan kertas dari generator (bukan %d contoh)" % (n_patung + n_lukisan + n_kertas))
	var dari_scene := true
	for n in get_tree().get_nodes_in_group("karya_pameran"):
		if not (n.scene_file_path.ends_with("karya_patung.tscn") or n.scene_file_path.ends_with("karya_lukisan.tscn")):
			dari_scene = false
	for n in get_tree().get_nodes_in_group("kertas_petunjuk") + get_tree().get_nodes_in_group("kertas_clue"):
		if not n.scene_file_path.contains("kertas_"):
			dari_scene = false
	_cek(dari_scene, "semua objek acak di level berasal dari scene (karya_*.tscn / kertas_*.tscn), bukan dirakit dari kode")
	lvl.queue_free()
	await _tunggu()

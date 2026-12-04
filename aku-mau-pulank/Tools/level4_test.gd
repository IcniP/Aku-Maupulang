extends Node
# Skrip uji Level 4 (mode matching gambar dengan kertas deskripsi yang tergeletak di lantai).
# Jalankan:
#   godot --headless --path . res://Tools/level4_test.tscn

var _gagal := 0
var _selesai := false

func _cek(kondisi: bool, pesan: String) -> void:
	if kondisi:
		print("  [ok]   ", pesan)
	else:
		_gagal += 1
		print("  [GAGAL] ", pesan)

func _tunggu(n: int = 3) -> void:
	for _i in n:
		await get_tree().physics_frame
	await get_tree().process_frame

func _ready() -> void:
	await _uji_level4()
	print("\n=== SELESAI: %s ===" % ("SEMUA LULUS" if _gagal == 0 else "%d PEMERIKSAAN GAGAL" % _gagal))
	get_tree().quit(0 if _gagal == 0 else 1)

func _uji_level4() -> void:
	print("=== Uji Level 4: Matching Gambar & Deskripsi ===")
	var lvl := (load("res://Scene/level4.tscn") as PackedScene).instantiate()
	lvl.level_selesai.connect(func() -> void: _selesai = true)
	add_child(lvl)
	await _tunggu(3)

	_cek(lvl.hasil != null and lvl.hasil.valid(), "Level 4 berhasil memuat karya ber-aset gambar")
	_cek(lvl.daftar_karya.size() == 6, "Ada tepat 6 karya ber-aset di Level 4 (%d)" % lvl.daftar_karya.size())
	_cek(lvl.daftar_kertas.size() == 6, "Ada 6 kertas deskripsi tergeletak di lantai (%d)" % lvl.daftar_kertas.size())
	for k in lvl.daftar_karya:
		_cek(k.data.texture != null, "Karya %s memiliki texture gambar" % k.data.id)
		_cek((k.get_node("Gambar") as Sprite2D).texture != k.data.texture, "Lukisan %s di ruangan tetap memakai placeholder scene (bukan gambar asli)" % k.data.id)
		_cek(k.position.distance_to(lvl.posisi_pintu) >= 35.0, "Karya %s tidak menimpa pintu keluar" % k.data.id)

	var ui: SejarahUI = lvl.ui
	# Ambil semua 6 kertas deskripsi dari lantai
	for kr in lvl.daftar_kertas:
		kr.interact()
	_cek(ui.jumlah_di_tangan() == 6, "6 kertas deskripsi berhasil diambil ke tangan")

	# Uji pasang deskripsi salah -> ditolak
	var k0: SejarahKarya = lvl.daftar_karya[0]
	var d_salah: SejarahKaryaData = lvl.daftar_karya[1].data
	_cek(not ui.coba_cocokkan(k0, d_salah), "Deskripsi yang salah ditolak")
	_cek(not k0.cocok and ui.jumlah_cocok() == 0, "Status karya tetap belum cocok")

	# Uji buka UI karya + pasang deskripsi benar satu per satu
	for k in lvl.daftar_karya:
		ui.buka_karya(k)
		_cek(ui._gambar_karya.texture == k.data.texture, "UI menampilkan gambar %s" % k.data.id)
		_cek(ui.coba_cocokkan(k, k.data), "Deskripsi benar cocok untuk %s" % k.data.id)
		ui.tutup()

	await _tunggu(3)
	_cek(ui.jumlah_cocok() == 6 and _selesai, "Semua 6 karya cocok -> level selesai & pintu terbuka")
	_cek(lvl.get_node_or_null("PemicuKeluar") != null, "PemicuKeluar dibuat di ambang pintu")
	_cek(lvl.pintu.get_node("Pintu/CollisionShape2D").disabled, "Collision pintu nonaktif saat terbuka")
	lvl.queue_free()
	await _tunggu()

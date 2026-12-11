extends Control

var snow: Array[Dictionary] = []
var buildings: Array[Dictionary] = []
var t_anim: float = 0.0

var main_box: VBoxContainer
var sub_panel: PanelContainer
var header_label: Label
var settings_box: VBoxContainer
var devs_box: VBoxContainer
var rainbow_letters: Array[Label] = []
var sound_btn: Button
var radio_btn: Button
const GITHUB_API_LATEST := "https://api.github.com/repos/ORBITUMS/WastedWagon/releases/latest"
const GITHUB_RELEASES_FALLBACK := "https://github.com/ORBITUMS/WastedWagon/releases/latest"

var update_http: HTTPRequest
var update_btn: Button
var update_download_url: String = ""

const RADIO_NAMES: Array[String] = ["ВЫКЛ", "1: КЛАССИКА", "2: ФОНК", "3: HOTLINE 1", "4: HOTLINE 2", "5: HOTLINE 3"]

func _ready() -> void:
	SoundFX.update_engine(0.0, false)
	SoundFX.set_radio(0)

	var x: float = 0.0
	while x < 480.0:
		var bw: float = randf_range(18.0, 34.0)
		var bh: float = randf_range(30.0, 95.0)
		var wins: Array[Vector2] = []
		var wy: float = 6.0
		while wy < bh - 8.0:
			var wx: float = 4.0
			while wx < bw - 5.0:
				if randf() < 0.35:
					wins.append(Vector2(wx, wy))
				wx += 6.0
			wy += 8.0
		buildings.append({"x": x, "w": bw, "h": bh, "wins": wins})
		x += bw + 2.0

	for i in range(95):
		snow.append({
			"x": randf() * 480.0,
			"y": randf() * 270.0,
			"s": 1.0 if randf() < 0.6 else 2.0,
			"vy": randf_range(22.0, 62.0),
			"vx": randf_range(-14.0, 8.0)
		})

	# Главные кнопки меню
	main_box = VBoxContainer.new()
	main_box.position = Vector2(158, 96)
	main_box.size = Vector2(164, 152)
	main_box.add_theme_constant_override("separation", 9)
	add_child(main_box)

	_make_game_btn(main_box, "ИГРАТЬ", func():
		SoundFX.play(SoundFX.snd_click)
		get_tree().change_scene_to_file("res://scenes/loading_screen.tscn")
	, Color(0.76, 0.20, 0.16), 30)
	_make_game_btn(main_box, "НАСТРОЙКИ", _open_settings, Color(0.20, 0.24, 0.34), 27)
	_make_game_btn(main_box, "РАЗРАБЫ", _open_devs, Color(0.20, 0.24, 0.34), 27)
	_make_game_btn(main_box, "ВЫХОД", func(): get_tree().quit(), Color(0.15, 0.16, 0.21), 27)

	# Модальное окно настроек / разрабов
	sub_panel = PanelContainer.new()
	sub_panel.position = Vector2(96, 86)
	sub_panel.size = Vector2(288, 166)
	sub_panel.visible = false
	var pstyle := StyleBoxFlat.new()
	pstyle.bg_color = Color(0.08, 0.09, 0.14, 0.96)
	pstyle.border_color = Color(0.38, 0.44, 0.58, 0.9)
	pstyle.border_width_top = 2
	pstyle.border_width_bottom = 4
	pstyle.border_width_left = 2
	pstyle.border_width_right = 2
	pstyle.set_corner_radius_all(8)
	pstyle.shadow_color = Color(0.0, 0.0, 0.0, 0.72)
	pstyle.shadow_size = 10
	pstyle.shadow_offset = Vector2(0, 5)
	pstyle.set_content_margin_all(12)
	sub_panel.add_theme_stylebox_override("panel", pstyle)
	add_child(sub_panel)

	var root_vbox := VBoxContainer.new()
	root_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	root_vbox.add_theme_constant_override("separation", 8)
	sub_panel.add_child(root_vbox)

	header_label = Label.new()
	header_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_label.add_theme_font_size_override("font_size", 14)
	header_label.add_theme_color_override("font_color", Color(0.96, 0.97, 1.0))
	header_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	header_label.add_theme_constant_override("shadow_offset_y", 2)
	root_vbox.add_child(header_label)

	var sep := ColorRect.new()
	sep.color = Color(0.36, 0.42, 0.56, 0.5)
	sep.custom_minimum_size = Vector2(0, 1)
	root_vbox.add_child(sep)

	# Блок настроек
	settings_box = VBoxContainer.new()
	settings_box.alignment = BoxContainer.ALIGNMENT_CENTER
	settings_box.add_theme_constant_override("separation", 8)
	root_vbox.add_child(settings_box)

	sound_btn = _make_game_btn(settings_box, "", _toggle_sound, Color(0.18, 0.46, 0.28), 28)
	radio_btn = _make_game_btn(settings_box, "", _cycle_default_radio, Color(0.28, 0.24, 0.52), 28)

	# Блок разрабов (переливающийся радужный XD450 + бета-тестеры)
	devs_box = VBoxContainer.new()
	devs_box.alignment = BoxContainer.ALIGNMENT_CENTER
	devs_box.add_theme_constant_override("separation", 6)
	devs_box.visible = false
	root_vbox.add_child(devs_box)

	var rainbow_row := HBoxContainer.new()
	rainbow_row.alignment = BoxContainer.ALIGNMENT_CENTER
	rainbow_row.add_theme_constant_override("separation", 1)
	devs_box.add_child(rainbow_row)

	var dev_name := "XD450"
	for i in range(dev_name.length()):
		var ch_lbl := Label.new()
		ch_lbl.text = dev_name[i]
		ch_lbl.add_theme_font_size_override("font_size", 24)
		ch_lbl.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.85))
		ch_lbl.add_theme_constant_override("shadow_offset_x", 2)
		ch_lbl.add_theme_constant_override("shadow_offset_y", 2)
		rainbow_row.add_child(ch_lbl)
		rainbow_letters.append(ch_lbl)

	var testers_title := Label.new()
	testers_title.text = "БЕТА-ТЕСТЕРЫ:"
	testers_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	testers_title.add_theme_font_size_override("font_size", 9)
	testers_title.add_theme_color_override("font_color", Color(0.72, 0.78, 0.88))
	devs_box.add_child(testers_title)

	var testers_lbl := Label.new()
	testers_lbl.text = "чихуахуа, утка 1, утка 2"
	testers_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	testers_lbl.add_theme_font_size_override("font_size", 11)
	testers_lbl.add_theme_color_override("font_color", Color(0.96, 0.94, 0.88))
	devs_box.add_child(testers_lbl)

	# Кнопка «НАЗАД»
	_make_game_btn(root_vbox, "НАЗАД", func():
		SoundFX.play(SoundFX.snd_click)
		sub_panel.visible = false
		main_box.visible = true
	, Color(0.32, 0.22, 0.24), 26)

	# Кнопка обновления (появится сама, если на GitHub вышла новая версия)
	update_btn = _make_game_btn(self, "ОБНОВИТЬ", _on_update_pressed, Color(0.16, 0.56, 0.28), 24)
	update_btn.position = Vector2(316, 236)
	update_btn.size = Vector2(152, 24)
	update_btn.visible = false

	_check_github_updates()

func _make_game_btn(parent: Node, text: String, callback: Callable, col: Color, height: int = 28) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(160, height)
	b.add_theme_font_size_override("font_size", 12)
	b.add_theme_color_override("font_color", Color(0.98, 0.98, 1.0))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.96, 0.80))
	b.add_theme_color_override("font_pressed_color", Color(0.85, 0.85, 0.90))
	b.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.75))
	b.add_theme_constant_override("shadow_offset_y", 2)
	b.focus_mode = Control.FOCUS_NONE

	# Объёмный 3D-стиль (верхний блик + глубокая нижняя фаска + тень)
	var st := StyleBoxFlat.new()
	st.bg_color = col
	st.border_color = col.darkened(0.42)
	st.border_width_top = 2
	st.border_width_bottom = 4
	st.border_width_left = 1
	st.border_width_right = 1
	st.set_corner_radius_all(5)
	st.shadow_color = Color(0.0, 0.0, 0.0, 0.58)
	st.shadow_size = 4
	st.shadow_offset = Vector2(0, 3)
	st.content_margin_top = 2
	st.content_margin_bottom = 4

	var st_h := st.duplicate()
	st_h.bg_color = col.lightened(0.14)
	st_h.border_color = Color(0.95, 0.82, 0.35, 0.85)

	var st_p := st.duplicate()
	st_p.bg_color = col.darkened(0.12)
	st_p.border_width_bottom = 2
	st_p.border_width_top = 3
	st_p.shadow_size = 1
	st_p.shadow_offset = Vector2(0, 1)
	st_p.content_margin_top = 4
	st_p.content_margin_bottom = 2

	b.add_theme_stylebox_override("normal", st)
	b.add_theme_stylebox_override("hover", st_h)
	b.add_theme_stylebox_override("pressed", st_p)
	b.pressed.connect(callback)
	parent.add_child(b)
	return b

func _process(delta: float) -> void:
	t_anim += delta
	for f: Dictionary in snow:
		var fy: float = float(f["y"]) + float(f["vy"]) * delta
		var fx: float = float(f["x"]) + float(f["vx"]) * delta
		if fy > 270.0:
			fy = -2.0
			fx = randf() * 480.0
		if fx < 0.0: fx = 480.0
		if fx > 480.0: fx = 0.0
		f["y"] = fy
		f["x"] = fx

	# Постоянное радужное переливание для XD450
	if devs_box.visible:
		for i in range(rainbow_letters.size()):
			var hue: float = fmod(t_anim * 0.55 + float(i) * 0.14, 1.0)
			rainbow_letters[i].add_theme_color_override("font_color", Color.from_hsv(hue, 0.85, 1.0))

	queue_redraw()

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.03, 0.04, 0.09))
	draw_rect(Rect2(0, 130, 480, 75), Color(0.06, 0.07, 0.14))
	for b: Dictionary in buildings:
		var bx: float = b["x"]
		var bw: float = b["w"]
		var bh: float = b["h"]
		draw_rect(Rect2(bx, 205.0 - bh, bw, bh), Color(0.06, 0.07, 0.12))
		var wins: Array = b["wins"]
		for wpos_var in wins:
			var wpos: Vector2 = wpos_var
			draw_rect(Rect2(bx + wpos.x, 205.0 - bh + wpos.y, 2, 3), Color(0.95, 0.82, 0.4, 0.65))
	draw_rect(Rect2(0, 205, 480, 65), Color(0.09, 0.10, 0.14))
	draw_colored_polygon(PackedVector2Array([
		Vector2(215, 205), Vector2(265, 205), Vector2(440, 270), Vector2(40, 270)
	]), Color(0.07, 0.07, 0.09))
	draw_line(Vector2(240, 205), Vector2(240, 270), Color(0.95, 0.78, 0.2, 0.7), 2.0)

	for f: Dictionary in snow:
		draw_rect(Rect2(float(f["x"]), float(f["y"]), float(f["s"]), float(f["s"])), Color(0.92, 0.96, 1.0, 0.85))

	# Логотип без жёлтого прямоугольника и без подзаголовка
	var font := ThemeDB.fallback_font
	var bob: float = sin(t_anim * 2.2) * 2.0
	var title := "WASTED WAGON"
	draw_string(font, Vector2(96, 62 + bob), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.0, 0.0, 0.0, 0.75))
	draw_string(font, Vector2(94, 60 + bob), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.55, 0.10, 0.10))
	draw_string(font, Vector2(92, 58 + bob), title, HORIZONTAL_ALIGNMENT_LEFT, -1, 34, Color(0.98, 0.84, 0.28))

	if GameState.best_distance > 0.0:
		draw_string(font, Vector2(12, 260), "РЕКОРД: %d м" % int(GameState.best_distance), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.8, 0.85, 0.95))

func _open_settings() -> void:
	SoundFX.play(SoundFX.snd_click)
	main_box.visible = false
	sub_panel.visible = true
	header_label.text = "НАСТРОЙКИ"
	settings_box.visible = true
	devs_box.visible = false
	_update_settings_labels()

func _open_devs() -> void:
	SoundFX.play(SoundFX.snd_click)
	main_box.visible = false
	sub_panel.visible = true
	header_label.text = "РАЗРАБЫ"
	settings_box.visible = false
	devs_box.visible = true

func _toggle_sound() -> void:
	GameState.sound_enabled = !GameState.sound_enabled
	SoundFX.play(SoundFX.snd_click)
	_update_settings_labels()

func _cycle_default_radio() -> void:
	GameState.default_radio_station = (GameState.default_radio_station + 1) % 6
	SoundFX.play(SoundFX.snd_click)
	_update_settings_labels()

func _update_settings_labels() -> void:
	sound_btn.text = "ЗВУК: ВКЛ" if GameState.sound_enabled else "ЗВУК: ВЫКЛ"
	radio_btn.text = "РАДИО: " + RADIO_NAMES[GameState.default_radio_station]

func _check_github_updates() -> void:
	update_http = HTTPRequest.new()
	update_http.timeout = 8.0
	add_child(update_http)
	update_http.request_completed.connect(_on_update_check_completed)
	var headers := PackedStringArray([
		"User-Agent: WastedWagon-Updater",
		"Accept: application/vnd.github+json"
	])
	update_http.request(GITHUB_API_LATEST, headers)

func _on_update_check_completed(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return
	var parsed: Variant = JSON.parse_string(body.get_string_from_utf8())
	if typeof(parsed) != TYPE_DICTIONARY:
		return
	var data: Dictionary = parsed
	var latest_tag: String = str(data.get("tag_name", "")).strip_edges()
	if latest_tag.is_empty() or latest_tag == GameState.APP_VERSION:
		return

	# Ищем прямую ссылку на .apk среди прикреплённых файлов релиза
	var apk_url: String = ""
	var assets: Variant = data.get("assets", [])
	if typeof(assets) == TYPE_ARRAY:
		for item in assets:
			if typeof(item) == TYPE_DICTIONARY:
				var fname: String = str(item.get("name", "")).to_lower()
				if fname.ends_with(".apk"):
					apk_url = str(item.get("browser_download_url", ""))
					break

	update_download_url = apk_url if not apk_url.is_empty() else str(data.get("html_url", GITHUB_RELEASES_FALLBACK))
	update_btn.text = "ОБНОВИТЬ (%s)" % latest_tag
	update_btn.visible = true

func _on_update_pressed() -> void:
	SoundFX.play(SoundFX.snd_click)
	if not update_download_url.is_empty():
		OS.shell_open(update_download_url)
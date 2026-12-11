extends Node2D

const W := 480.0
const H := 270.0
const TOP_THIRD_Y := 90.0
const DASH_TOP_Y := 180.0
const HORIZON_Y := 122.0
const ROAD_BOTTOM_Y := 182.0

const GEAR_MAX: Array[float] = [0.0, 52.0, 96.0, 142.0, 188.0, 238.0]
const GEAR_MIN: Array[float] = [0.0, 0.0, 32.0, 72.0, 114.0, 158.0]

# 8 полос (4 встречка: -3.5..-0.5 | 4 попутка: 0.5..3.5)
var car_x: float = 1.5
var speed: float = 98.0
var gear: int = 3
var rpm: float = 0.45
var steer_angle: float = 0.0
var steer_vel: float = 0.0
var wheel_broken: bool = false
var engine_running: bool = true
var crank_timer: float = 0.0
var distance: float = 0.0
var wobble_t: float = 0.0
var game_over: bool = false
var game_over_reason: String = ""


# Смена биомов каждые 500 м: 0=ГОРОД, 1=ПРОМЗОНА, 2=ЛЕС, 3=МОСТ
const BIOME_NAMES: Array[String] = ["НОЧНОЙ ГОРОД", "ПРОМЗОНА", "ЗАСНЕЖЕННЫЙ ЛЕС", "НОЧНОЙ МОСТ"]
var current_biome: int = 0
var biome_banner_timer: float = 3.0

# Выживание
var bac: float = 88.0
var bpm: float = 118.0
var heart_phase: float = 0.0
var heart_beat_scale: float = 1.0
var low_bpm_timer: float = 0.0

var dopamine: float = 85.0
var eye_moisture: float = 100.0
var blink_anim: float = 0.0

var nicotine: float = 95.0
var wheeze_timer: float = 2.0

# Печь на дровах
var stove_fuel: float = 82.0
var warmth: float = 100.0
var stove_smoke_timer: float = 0.4

# Запотевание лобового стекла (пиксельная маска 98x24 -> протирание пальцем)
const FOG_W := 98
const FOG_H := 24
var rect_windshield := Rect2(44, 88, 392, 94)
var fog_grid := PackedFloat32Array()
var fog_img: Image
var fog_tex: ImageTexture
var fog_update_acc: float = 0.0
var fog_dirty: bool = false
var wipe_touch_id: int = -2
var wipe_pos := Vector2.ZERO
var wipe_snd_cd: float = 0.0

# Мир
var stripe_offset: float = 0.0
var spawn_timer: float = 1.4
var traffic: Array[Dictionary] = []
var lamps: Array[float] = [0.08, 0.42, 0.78]
var snow: Array[Dictionary] = []
var buildings: Array[Dictionary] = []
var smoke_particles: Array[Dictionary] = []

# Джек Рассел
var dog_head_angle: float = 0.0
var dog_head_vel: float = 0.0

# Свинка-копилка + будильник + кубик
var pig_state: String = "CALM"
var pig_next_demand: float = 14.0
var pig_deadline: float = 0.0
var pig_alarm_snd_t: float = 0.0
var dice_rolled: bool = false
var dice_value: int = 1
var dice_roll_anim: float = 0.0
var coins_inserted: int = 0
var pig_settle_t: float = 0.0

# Радио над рулём (0=OFF, 1..5 станции) + помехи/заедание кассеты
var radio_station: int = 3
var radio_jammed: bool = false
var radio_jam_timer: float = 22.0
var radio_smack_timer: float = 0.0

# Телефон и бардачок с дровами
var phone_open: bool = false
var tiktok_index: int = 0
var tiktok_anim: float = 0.0
var phone_touch_id: int = -2

var wood_box_open: bool = false
var dragging_wood: bool = false
var wood_touch_id: int = -2
var wood_drag_pos := Vector2.ZERO

# Железная КПП
var shifter_rect := Rect2(184, 194, 66, 68)
const COL_XS: Array[float] = [197.0, 217.0, 237.0]
const Y_TOP := 208.0
const Y_MID := 228.0
const Y_BOT := 248.0
var gear_slots := {
	1: Vector2(197, 208),
	2: Vector2(197, 248),
	3: Vector2(217, 208),
	4: Vector2(217, 248),
	5: Vector2(237, 208),
	-1: Vector2(237, 248),
}
var shifter_knob_pos := Vector2(217, 208)
var shifter_touch_id: int = -2
var reverse_jam_timer: float = 0.0

# Рука, пиво и сигарета
var hand_mode: String = "IDLE"
var hand_t: float = 0.0
var cig_in_mouth: bool = false
var cig_puffs_done: int = 0
var cig_idle_smoke_t: float = 0.0
var cig_length: float = 1.0 # Уменьшается от 1.0 до 0.0 пока куришь
var cig_falling: bool = false
var cig_fall_pos := Vector2.ZERO
var cig_fall_vel := Vector2.ZERO
var cig_fall_rot: float = 0.0

var bottles_left: int = 8
var beer_reload_touch_id: int = -2
var beer_reload_progress: float = 0.0
const BEER_RELOAD_TIME := 1.2

var brick_on_gas: bool = false

# Интерактивные зоны
var rect_menu_btn := Rect2(428, 6, 46, 16)
var rect_cig_pack := Rect2(278, 14, 34, 28)
var rect_dice := Rect2(318, 16, 26, 26)
var rect_brick_top := Rect2(350, 16, 44, 24)

var rect_tab_phone := Rect2(0, 88, 28, 44)
var rect_tab_wood := Rect2(0, 138, 28, 40)
var rect_phone_panel := Rect2(28, 56, 118, 202)
var rect_wood_panel := Rect2(28, 56, 128, 108)

var rect_eye_btn := Rect2(436, 98, 40, 26)
var rect_pig := Rect2(374, 142, 56, 38)

# Магнитола над рулём (кнопка питания + экран + 5 станций)
var rect_radio := Rect2(44, 162, 116, 20)
var rect_radio_pwr := Rect2(46, 164, 12, 16)
var rect_radio_btns: Array[Rect2] = [
	Rect2(102, 164, 10, 16),
	Rect2(113, 164, 10, 16),
	Rect2(124, 164, 10, 16),
	Rect2(135, 164, 10, 16),
	Rect2(146, 164, 10, 16)
]

var rect_stove := Rect2(6, 200, 42, 62)
var wheel_center := Vector2(102, 232)
var wheel_radius := 38.0
var rect_key := Rect2(146, 224, 28, 26)
var rect_brake := Rect2(260, 192, 46, 28)
var rect_gas := Rect2(262, 224, 42, 40)
var rect_beer := Rect2(332, 198, 134, 68)
var rect_big_cig := Rect2(194, 196, 56, 74)
var rect_cig_held := Rect2(276, 168, 60, 32) # Строго по сигарете в руке!

var rect_retry := Rect2(254, 152, 146, 32)
var rect_menu_over := Rect2(254, 194, 146, 28)

var active_touches: Dictionary = {}
var using_touch: bool = false
var steer_touch_id: int = -2
var steer_origin_x: float = 0.0
var touch_steer: float = 0.0
var touch_gas: bool = false
var touch_brake: bool = false


func _ready() -> void:
	_init_scenery()
	_init_fog()
	shifter_knob_pos = gear_slots[gear]
	radio_station = GameState.default_radio_station
	SoundFX.set_radio(radio_station)
	radio_jam_timer = randf_range(20.0, 34.0)

func _init_fog() -> void:
	fog_grid.resize(FOG_W * FOG_H)
	fog_grid.fill(0.0)
	fog_img = Image.create_empty(FOG_W, FOG_H, false, Image.FORMAT_RGBA8)
	fog_img.fill(Color(1, 1, 1, 0))
	fog_tex = ImageTexture.create_from_image(fog_img)

func _sync_fog_texture() -> void:
	for y in range(FOG_H):
		for x in range(FOG_W):
			var d: float = fog_grid[y * FOG_W + x]
			var a: float = clampf(d * 0.72, 0.0, 0.72)
			fog_img.set_pixel(x, y, Color(0.88, 0.93, 0.98, a))
	fog_tex.update(fog_img)
	fog_dirty = false

func _wipe_fog_at(pos: Vector2) -> void:
	if not rect_windshield.has_point(pos):
		return
	var gx: int = int(((pos.x - rect_windshield.position.x) / rect_windshield.size.x) * float(FOG_W))
	var gy: int = int(((pos.y - rect_windshield.position.y) / rect_windshield.size.y) * float(FOG_H))
	var rad: int = 7 # След как от ладони
	var wiped_any: bool = false
	for dy in range(-rad, rad + 1):
		var py: int = gy + dy
		if py < 0 or py >= FOG_H: continue
		for dx in range(-rad, rad + 1):
			var px: int = gx + dx
			if px < 0 or px >= FOG_W: continue
			var dist_sq: int = dx * dx + dy * dy
			if dist_sq <= rad * rad:
				var idx: int = py * FOG_W + px
				var falloff: float = 1.0 - sqrt(float(dist_sq)) / float(rad)
				if fog_grid[idx] > 0.05:
					wiped_any = true
				fog_grid[idx] = maxf(0.0, fog_grid[idx] - (0.55 + falloff * 0.65))
	fog_dirty = true
	if wiped_any and wipe_snd_cd <= 0.0:
		SoundFX.play(SoundFX.snd_wipe, -10.0, randf_range(0.9, 1.15))
		wipe_snd_cd = 0.14

func _init_scenery() -> void:
	var x: float = 0.0
	while x < W:
		var bw: float = randf_range(16.0, 28.0)
		var bh: float = randf_range(14.0, 34.0)
		var wins: Array[Vector2] = []
		var wy: float = 4.0
		while wy < bh - 5.0:
			var wx: float = 3.0
			while wx < bw - 5.0:
				if randf() < 0.35:
					wins.append(Vector2(wx, wy))
				wx += 5.0
			wy += 6.0
		buildings.append({"x": x, "w": bw, "h": bh, "wins": wins})
		x += bw + 2.0

	for i in range(90):
		snow.append({
			"x": randf() * W,
			"y": randf_range(TOP_THIRD_Y - 10.0, ROAD_BOTTOM_Y),
			"s": 1.0 if randf() < 0.6 else 2.0,
			"vy": randf_range(26.0, 68.0),
			"vx": randf_range(-12.0, 12.0)
		})

func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			_exit_to_menu()
			return
		if game_over:
			if event.keycode == KEY_ENTER or event.keycode == KEY_R:
				SoundFX.set_radio(0)
				get_tree().reload_current_scene()
			return
		match event.keycode:
			KEY_1: _engage_gear(1, true)
			KEY_2: _engage_gear(2, true)
			KEY_3: _engage_gear(3, true)
			KEY_4: _engage_gear(4, true)
			KEY_5: _engage_gear(5, true)
			KEY_R: _jam_reverse()
			KEY_B: _start_beer()
			KEY_C: _interact_cig_key()
			KEY_K: _toggle_ignition_key()
			KEY_G: _toggle_brick()
			KEY_M: _do_blink()
			KEY_T: _toggle_phone()
			KEY_F: _toggle_wood_box()
			KEY_V: _radio_smack_or_cycle()

	if event is InputEventScreenTouch:
		using_touch = true
		if event.pressed:
			_on_pointer_down(event.index, event.position)
		else:
			_on_pointer_up(event.index)
	elif event is InputEventScreenDrag:
		using_touch = true
		_on_pointer_move(event.index, event.position)
	elif not using_touch and event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			_on_pointer_down(-1, event.position)
		else:
			_on_pointer_up(-1)
	elif not using_touch and event is InputEventMouseMotion and active_touches.has(-1):
		_on_pointer_move(-1, event.position)

func _exit_to_menu() -> void:
	SoundFX.update_engine(0.0, false)
	SoundFX.set_radio(0)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _on_pointer_down(id: int, pos: Vector2) -> void:
	active_touches[id] = pos

	if rect_menu_btn.has_point(pos):
		SoundFX.play(SoundFX.snd_click)
		_exit_to_menu()
		return

	if game_over:
		if rect_retry.has_point(pos):
			SoundFX.play(SoundFX.snd_click)
			SoundFX.set_radio(0)
			get_tree().reload_current_scene()
		elif rect_menu_over.has_point(pos):
			SoundFX.play(SoundFX.snd_click)
			_exit_to_menu()
		return

	# Стрелочки слева: телефон и бардачок с дровами
	if rect_tab_phone.has_point(pos):
		_toggle_phone()
		return
	if rect_tab_wood.has_point(pos):
		_toggle_wood_box()
		return

	if phone_open and rect_phone_panel.has_point(pos):
		phone_touch_id = id
		return

	if wood_box_open and rect_wood_panel.has_point(pos):
		if hand_mode == "IDLE" and not dragging_wood:
			dragging_wood = true
			wood_touch_id = id
			wood_drag_pos = pos
			SoundFX.play(SoundFX.snd_click, -8.0)
		return

	# Радио над рулём (если помехи — стукнуть по нему, чтобы починить!)
	if rect_radio.has_point(pos):
		if radio_jammed:
			_smack_radio()
		elif rect_radio_pwr.has_point(pos):
			_set_radio_station(0 if radio_station > 0 else 1)
		else:
			var picked: int = -1
			for i in range(5):
				if rect_radio_btns[i].has_point(pos):
					picked = i + 1
					break
			if picked != -1:
				_set_radio_station(picked)
			else:
				_set_radio_station((radio_station + 1) % 6)
		return

	# Сигарета: вернуть в рот ТОЛЬКО кликом по сигарете в руке!
	if hand_mode == "CIG_HELD_OUT" and rect_cig_held.has_point(pos):
		hand_mode = "CIG_PUT_BACK"
		hand_t = 0.0
		return
	if cig_in_mouth and hand_mode == "IDLE" and rect_big_cig.has_point(pos):
		cig_in_mouth = false
		hand_mode = "CIG_PULL_OUT"
		hand_t = 0.0
		SoundFX.play(SoundFX.snd_puff, -8.0)
		return

	# Глаз, свинка, кубик, сигареты, кирпич
	if rect_eye_btn.has_point(pos):
		_do_blink()
		return
	if rect_pig.has_point(pos):
		_click_piggy_bank()
		return
	if rect_dice.has_point(pos):
		_roll_dice()
		return
	if rect_cig_pack.has_point(pos):
		_start_cig()
		return
	if not brick_on_gas and rect_brick_top.has_point(pos):
		_toggle_brick()
		return
	if brick_on_gas and rect_gas.has_point(pos):
		_toggle_brick()
		return

	if rect_key.has_point(pos):
		_toggle_ignition_key()
		return

	if rect_beer.has_point(pos):
		if bottles_left <= 0:
			if hand_mode == "IDLE" and beer_reload_touch_id == -2:
				beer_reload_touch_id = id
		else:
			_start_beer()
		return

	if not wheel_broken and pos.distance_to(wheel_center) <= wheel_radius + 10.0 and steer_touch_id == -2:
		steer_touch_id = id
		steer_origin_x = pos.x
	elif shifter_rect.grow(6.0).has_point(pos) and shifter_touch_id == -2:
		shifter_touch_id = id
		_move_iron_shifter(pos)
	elif rect_windshield.has_point(pos) and wipe_touch_id == -2:
		# Протирание запотевшего лобового стекла пальцем
		wipe_touch_id = id
		wipe_pos = pos
		_wipe_fog_at(pos)

	_refresh_pedals()

func _on_pointer_move(id: int, pos: Vector2) -> void:
	active_touches[id] = pos
	if id == wood_touch_id and dragging_wood:
		wood_drag_pos = pos
		return
	if id == wipe_touch_id:
		wipe_pos = pos
		_wipe_fog_at(pos)
		return
	if id == steer_touch_id and not wheel_broken:
		touch_steer = clampf((pos.x - steer_origin_x) / 38.0, -1.0, 1.0)
	elif id == shifter_touch_id:
		_move_iron_shifter(pos)
	_refresh_pedals()

func _on_pointer_up(id: int) -> void:
	var last_pos: Vector2 = active_touches.get(id, Vector2.ZERO)
	active_touches.erase(id)

	if id == wipe_touch_id:
		wipe_touch_id = -2
		return

	if id == phone_touch_id:
		phone_touch_id = -2
		if phone_open and rect_phone_panel.has_point(last_pos):
			_next_tiktok()
		return

	if id == wood_touch_id and dragging_wood:
		dragging_wood = false
		wood_touch_id = -2
		if rect_stove.grow(14.0).has_point(last_pos):
			_add_wood_to_stove()
		return

	if id == beer_reload_touch_id:
		beer_reload_touch_id = -2
		beer_reload_progress = 0.0

	if id == steer_touch_id:
		steer_touch_id = -2
		touch_steer = 0.0
	elif id == shifter_touch_id:
		shifter_touch_id = -2
		if gear > 0:
			shifter_knob_pos = gear_slots[gear]
		else:
			shifter_knob_pos.y = Y_MID
	_refresh_pedals()

func _refresh_pedals() -> void:
	touch_gas = false
	touch_brake = false
	for p_var in active_touches.values():
		var p: Vector2 = p_var
		if rect_gas.has_point(p):
			touch_gas = true
		if rect_brake.has_point(p):
			touch_brake = true

# --- МЕХАНИКИ ---
func _set_radio_station(st: int) -> void:
	radio_station = clampi(st, 0, 5)
	radio_jammed = false
	radio_jam_timer = randf_range(22.0, 38.0)
	SoundFX.play(SoundFX.snd_click, -5.0)
	SoundFX.set_radio(radio_station)

func _smack_radio() -> void:
	radio_jammed = false
	radio_smack_timer = 0.25
	radio_jam_timer = randf_range(24.0, 42.0)
	SoundFX.play(SoundFX.snd_smack, -2.0)
	SoundFX.set_radio_jammed(false)

func _radio_smack_or_cycle() -> void:
	if radio_jammed:
		_smack_radio()
	else:
		_set_radio_station((radio_station + 1) % 6)

func _toggle_phone() -> void:
	phone_open = !phone_open
	if phone_open:
		wood_box_open = false
	SoundFX.play(SoundFX.snd_click)

func _toggle_wood_box() -> void:
	wood_box_open = !wood_box_open
	if wood_box_open:
		phone_open = false
	SoundFX.play(SoundFX.snd_click)

func _next_tiktok() -> void:
	tiktok_index = (tiktok_index + 1 + randi() % 4) % 5
	tiktok_anim = 0.0
	dopamine = minf(100.0, dopamine + 22.0)
	SoundFX.play(SoundFX.snd_swipe, -5.0, randf_range(0.85, 1.25))

func _add_wood_to_stove() -> void:
	stove_fuel = minf(100.0, stove_fuel + 45.0)
	SoundFX.play(SoundFX.snd_wood, -3.0)
	_spawn_smoke_cloud(Vector2(28, 200), 12, Vector2(22.0, -34.0))

func _do_blink() -> void:
	blink_anim = 0.22
	eye_moisture = 100.0
	SoundFX.play(SoundFX.snd_click, -12.0, 0.7)

func _roll_dice() -> void:
	dice_roll_anim = 0.35
	dice_value = 1 + randi() % 6
	dice_rolled = true
	SoundFX.play(SoundFX.snd_dice, -4.0)

func _click_piggy_bank() -> void:
	if pig_state != "DEMANDING" or not dice_rolled:
		SoundFX.play(SoundFX.snd_click, -10.0)
		return
	coins_inserted += 1
	SoundFX.play(SoundFX.snd_coin, -4.0)
	if coins_inserted == dice_value:
		pig_settle_t = 0.75
	elif coins_inserted > dice_value:
		_trigger_pig_tantrum()

func _trigger_pig_tantrum() -> void:
	pig_state = "ANGRY"
	wheel_broken = true
	steer_touch_id = -2
	touch_steer = 0.0
	SoundFX.play(SoundFX.snd_pig_angry, -2.0)
	SoundFX.play(SoundFX.snd_crash, -8.0, 1.4)

func _move_iron_shifter(target: Vector2) -> void:
	var tx: float = clampf(target.x, COL_XS[0], COL_XS[2])
	var ty: float = clampf(target.y, Y_TOP, Y_BOT)

	if absf(shifter_knob_pos.y - Y_MID) > 3.5:
		var col_x: float = shifter_knob_pos.x
		var max_y: float = Y_MID + 6.0 if absf(col_x - COL_XS[2]) < 2.0 else Y_BOT
		shifter_knob_pos.y = clampf(ty, Y_TOP, max_y)
		if absf(col_x - COL_XS[2]) < 2.0 and ty > Y_MID + 8.0:
			_jam_reverse()
		if absf(shifter_knob_pos.y - Y_MID) <= 3.5:
			shifter_knob_pos.y = Y_MID
			gear = 0
	else:
		shifter_knob_pos.y = Y_MID
		var want_vertical: bool = absf(ty - Y_MID) > 6.0
		var near_col: int = -1
		for i in range(3):
			if absf(shifter_knob_pos.x - COL_XS[i]) <= 5.5 and absf(tx - COL_XS[i]) <= 12.0:
				near_col = i
				break
		if want_vertical and near_col != -1:
			shifter_knob_pos.x = COL_XS[near_col]
			if near_col == 2 and ty > Y_MID + 4.0:
				_jam_reverse()
				shifter_knob_pos.y = Y_MID + 5.0
			else:
				shifter_knob_pos.y = clampf(ty, Y_TOP, Y_BOT)
		else:
			shifter_knob_pos.x = clampf(tx, COL_XS[0], COL_XS[2])
			gear = 0

	for g in [1, 2, 3, 4, 5]:
		if shifter_knob_pos.distance_to(gear_slots[g]) < 7.5:
			if gear != g:
				_engage_gear(g, false)
			break

func _engage_gear(new_g: int, snap_knob: bool) -> void:
	var old_g: int = gear
	gear = clampi(new_g, 1, 5)
	if snap_knob:
		shifter_knob_pos = gear_slots[gear]
	if gear != old_g:
		SoundFX.play(SoundFX.snd_clunk, -5.0)
		if engine_running and gear >= 3 and speed < GEAR_MIN[gear] - 18.0:
			_stall_engine()

func _stall_engine() -> void:
	if not engine_running:
		return
	engine_running = false
	SoundFX.play(SoundFX.snd_stall, -4.0)

func _toggle_ignition_key() -> void:
	if crank_timer > 0.0:
		return
	if engine_running:
		_stall_engine()
	else:
		crank_timer = 0.52
		SoundFX.play(SoundFX.snd_starter, -5.0)

func _jam_reverse() -> void:
	if reverse_jam_timer <= 0.1:
		SoundFX.play(SoundFX.snd_grind, -6.0)
	reverse_jam_timer = 0.45

func _toggle_brick() -> void:
	brick_on_gas = !brick_on_gas
	SoundFX.play(SoundFX.snd_brick, -4.0)

func _start_beer() -> void:
	if hand_mode != "IDLE" or dragging_wood or game_over or bottles_left <= 0:
		return
	hand_mode = "BEER_DRINK"
	hand_t = 0.0
	bottles_left -= 1

func _start_cig() -> void:
	if hand_mode != "IDLE" or cig_in_mouth or dragging_wood or game_over:
		return
	hand_mode = "CIG_GRAB"
	hand_t = 0.0
	cig_puffs_done = 0
	cig_length = 1.0
	cig_falling = false

func _drop_burnt_cig() -> void:
	# Догорела сама -> падает просто вниз, происходит выдох и засчитывается курение
	cig_in_mouth = false
	if hand_mode in ["CIG_PULL_OUT", "CIG_HELD_OUT", "CIG_PUT_BACK"]:
		hand_mode = "IDLE"
	cig_falling = true
	cig_fall_pos = Vector2(224, 224)
	cig_fall_vel = Vector2(randf_range(-16.0, 16.0), 40.0)
	cig_fall_rot = 0.12
	SoundFX.play(SoundFX.snd_exhale, -4.0)
	_spawn_smoke_cloud(Vector2(226, 178), 18, Vector2(0.0, -34.0))
	nicotine = minf(100.0, nicotine + 38.0)

func _interact_cig_key() -> void:
	if cig_in_mouth and hand_mode == "IDLE":
		cig_in_mouth = false
		hand_mode = "CIG_PULL_OUT"
		hand_t = 0.0
		SoundFX.play(SoundFX.snd_puff, -8.0)
	elif hand_mode == "CIG_HELD_OUT":
		hand_mode = "CIG_PUT_BACK"
		hand_t = 0.0
	elif hand_mode == "IDLE" and not cig_in_mouth:
		_start_cig()

func _spawn_smoke_cloud(origin: Vector2, count: int, base_vel: Vector2) -> void:
	for i in range(count):
		smoke_particles.append({
			"x": origin.x + randf_range(-16.0, 16.0),
			"y": origin.y + randf_range(-10.0, 10.0),
			"vx": base_vel.x + randf_range(-30.0, 30.0),
			"vy": base_vel.y + randf_range(-24.0, 4.0),
			"r": randf_range(9.0, 18.0),
			"life": randf_range(0.75, 1.15)
		})

# ======================== ЛОГИКА ========================

func _process(delta: float) -> void:
	wobble_t += delta
	var snow_mult: float = 1.45 if current_biome == 2 else 1.0
	for f: Dictionary in snow:
		var fy: float = f["y"]
		var fx: float = f["x"]
		fy += float(f["vy"]) * snow_mult * delta
		fx += (float(f["vx"]) - steer_angle * 18.0) * delta
		if fy > ROAD_BOTTOM_Y:
			fy = TOP_THIRD_Y - 12.0
			fx = randf() * W
		if fx < 0.0: fx = W
		if fx > W: fx = 0.0
		f["y"] = fy
		f["x"] = fx

	for i in range(smoke_particles.size() - 1, -1, -1):
		var sp: Dictionary = smoke_particles[i]
		sp["x"] = float(sp["x"]) + float(sp["vx"]) * delta
		sp["y"] = float(sp["y"]) + float(sp["vy"]) * delta
		sp["r"] = float(sp["r"]) + 20.0 * delta
		sp["life"] = float(sp["life"]) - delta * 0.42
		if float(sp["life"]) <= 0.0:
			smoke_particles.remove_at(i)

	if reverse_jam_timer > 0.0: reverse_jam_timer = maxf(0.0, reverse_jam_timer - delta)
	if dice_roll_anim > 0.0: dice_roll_anim = maxf(0.0, dice_roll_anim - delta)
	if blink_anim > 0.0: blink_anim = maxf(0.0, blink_anim - delta)
	if radio_smack_timer > 0.0: radio_smack_timer = maxf(0.0, radio_smack_timer - delta)
	if biome_banner_timer > 0.0: biome_banner_timer = maxf(0.0, biome_banner_timer - delta)
	if wipe_snd_cd > 0.0: wipe_snd_cd = maxf(0.0, wipe_snd_cd - delta)
	tiktok_anim += delta

	if game_over:
		SoundFX.update_engine(0.0, false)
		queue_redraw()
		return

	# Помехи на радио
	if radio_station > 0 and not radio_jammed:
		radio_jam_timer -= delta
		if radio_jam_timer <= 0.0:
			radio_jammed = true
			SoundFX.set_radio_jammed(true)

	# Запотевание лобового стекла (от горячей печи + снега снаружи)
	fog_update_acc += delta
	if fog_update_acc >= 0.14:
		var dt_f: float = fog_update_acc
		fog_update_acc = 0.0
		if stove_fuel > 5.0:
			var grow_rate: float = 0.022 * dt_f * (0.6 + 0.6 * (stove_fuel / 100.0))
			for y in range(FOG_H):
				for x in range(FOG_W):
					var idx: int = y * FOG_W + x
					# Края и низ стекла запотевают чуть быстрее
					var edge_boost: float = 1.0 + 0.45 * (absf(float(x) / float(FOG_W) - 0.5) * 2.0)
					fog_grid[idx] = minf(1.0, fog_grid[idx] + grow_rate * edge_boost)
			fog_dirty = true
		if fog_dirty:
			_sync_fog_texture()
	elif fog_dirty:
		_sync_fog_texture()

	if beer_reload_touch_id != -2 and bottles_left <= 0:
		beer_reload_progress += delta / BEER_RELOAD_TIME
		if beer_reload_progress >= 1.0:
			bottles_left = 8
			beer_reload_progress = 0.0
			beer_reload_touch_id = -2
			SoundFX.play(SoundFX.snd_wood, -4.0, 1.2)

	if crank_timer > 0.0:
		crank_timer -= delta
		if crank_timer <= 0.0:
			engine_running = true
			if gear >= 3 and speed < 25.0:
				gear = 1
				shifter_knob_pos = gear_slots[1]

	_update_hand_animations(delta)
	_update_piggy_bank(delta)

	# Падение догоревшего бычка вниз
	if cig_falling:
		cig_fall_vel.y += 280.0 * delta
		cig_fall_pos += cig_fall_vel * delta
		cig_fall_rot += 5.5 * delta
		if cig_fall_pos.y > H + 30.0:
			cig_falling = false

	# Сигарета по чуть-чуть сгорает, пока во рту или в руке
	if cig_in_mouth:
		cig_length = maxf(0.0, cig_length - 0.052 * delta)
		cig_idle_smoke_t -= delta
		if cig_idle_smoke_t <= 0.0:
			_spawn_smoke_cloud(Vector2(220, lerpf(244.0, 206.0, cig_length)), 2, Vector2(0.0, -30.0))
			cig_idle_smoke_t = 0.40
		if cig_length <= 0.0:
			_drop_burnt_cig()
	elif hand_mode in ["CIG_HELD_OUT", "CIG_PUT_BACK"]:
		cig_length = maxf(0.0, cig_length - 0.032 * delta)
		if cig_length <= 0.0:
			_drop_burnt_cig()

	# Руление
	var prev_steer: float = steer_angle
	if wheel_broken:
		steer_angle = lerpf(steer_angle, -0.78, delta * 2.4)
	else:
		var kb_steer: float = 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): kb_steer -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): kb_steer += 1.0
		var target_steer: float = kb_steer if kb_steer != 0.0 else touch_steer
		steer_angle = lerpf(steer_angle, target_steer, minf(1.0, delta * 6.5))
	steer_vel = (steer_angle - prev_steer) / maxf(0.001, delta)

	# Джек Рассел
	var target_dog: float = -steer_angle * 0.65 - steer_vel * 0.08 + sin(wobble_t * 11.0) * 0.04 * (speed / 120.0)
	var spring_acc: float = (target_dog - dog_head_angle) * 48.0 - dog_head_vel * 5.2
	dog_head_vel += spring_acc * delta
	dog_head_angle = clampf(dog_head_angle + dog_head_vel * delta, -0.75, 0.75)

	# Газ, тормоз, передачи
	var gas_on: bool = brick_on_gas or touch_gas or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE)
	var brake_on: bool = touch_brake or Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_SHIFT)

	if engine_running and gear > 0:
		var max_spd: float = GEAR_MAX[gear]
		var min_spd: float = GEAR_MIN[gear]
		if gas_on:
			if speed < min_spd - 14.0 and gear >= 3:
				_stall_engine()
			else:
				var accel: float = 16.0 if speed < min_spd else 46.0
				if speed < max_spd:
					speed = minf(max_spd, speed + accel * delta)
				else:
					speed -= 12.0 * delta
		else:
			speed = maxf(0.0, speed - 7.5 * delta)
		var span: float = maxf(1.0, max_spd - min_spd * 0.55)
		rpm = clampf((speed - min_spd * 0.55) / span, 0.12, 1.0)
	else:
		speed = maxf(0.0, speed - 6.5 * delta)
		if engine_running and gear == 0:
			rpm = lerpf(rpm, 0.85 if gas_on else 0.15, delta * 8.0)
		else:
			rpm = lerpf(rpm, 0.0, delta * 6.0)

	if brake_on:
		speed = maxf(0.0, speed - 82.0 * delta)

	SoundFX.update_engine(rpm, engine_running)

	# 8 полос (4 в каждую сторону): границы отбойников на -4.05 и +4.05
	var drift: float = sin(wobble_t * 1.5) * 0.08 * (bac / 100.0)
	var steer_spd: float = (speed / 92.0) * 1.95
	car_x += (steer_angle * steer_spd + (drift if speed > 10.0 else 0.0)) * delta
	if absf(car_x) > 4.05:
		_trigger_game_over("ВЛЕТЕЛ В ОТБОЙНИК")
		return

	# Алкоголь
	bac -= 3.2 * delta
	if bac <= 0.0:
		bac = 0.0
		_trigger_game_over("ПРОТРЕЗВЕЛ ЗА РУЛЁМ")
		return

	# Сердце (>100 BPM)
	var target_bpm: float = 62.0 + (speed / 195.0) * 98.0
	bpm = lerpf(bpm, target_bpm, delta * 0.65)
	heart_phase += (bpm / 60.0) * delta
	if heart_phase >= 1.0:
		heart_phase -= 1.0
		heart_beat_scale = 1.32
		SoundFX.play(SoundFX.snd_heart, -11.0 if bpm >= 100.0 else -5.0)
	heart_beat_scale = lerpf(heart_beat_scale, 1.0, delta * 10.0)
	if bpm < 100.0:
		low_bpm_timer += delta
		if low_bpm_timer >= 2.0:
			_trigger_game_over("СЕРДЦЕ ОСТАНОВИЛОСЬ (<100 BPM)")
			return
	else:
		low_bpm_timer = maxf(0.0, low_bpm_timer - delta * 2.0)

	# Дофамин
	dopamine -= 4.0 * delta
	if dopamine <= 0.0:
		dopamine = 0.0
		_trigger_game_over("ДОФАМИН НА НУЛЕ (ТИКТОК!)")
		return

	# Моргание
	eye_moisture -= 3.6 * delta
	if eye_moisture <= 0.0:
		eye_moisture = 0.0
		_trigger_game_over("ГЛАЗА ВЫСОХЛИ (НЕ МОРГАЛ)")
		return

	# Сигареты
	nicotine = maxf(0.0, nicotine - 5.0 * delta)
	if nicotine < 28.0:
		wheeze_timer -= delta
		if wheeze_timer <= 0.0:
			SoundFX.play(SoundFX.snd_wheeze, -5.0)
			wheeze_timer = randf_range(1.8, 3.2)
		if nicotine <= 0.0:
			_trigger_game_over("ЗАДОХНУЛСЯ БЕЗ МАЛЬБОРО")
			return

	# Печь
	if stove_fuel > 0.0:
		stove_fuel = maxf(0.0, stove_fuel - 3.6 * delta)
		warmth = minf(100.0, warmth + 12.0 * delta)
		stove_smoke_timer -= delta
		if stove_smoke_timer <= 0.0:
			_spawn_smoke_cloud(Vector2(26, 198), 2, Vector2(26.0, -24.0))
			stove_smoke_timer = 0.72
	else:
		warmth -= 6.5 * delta
		if warmth <= 0.0:
			warmth = 0.0
			_trigger_game_over("ЗАМЁРЗ (ПЕЧЬ ПОТУХЛА)")
			return

	# Дистанция и смена биомов каждые 500 м
	var world_step: float = (speed / 155.0) * delta
	distance += speed * delta * 0.1
	var new_biome: int = int(distance / 500.0) % 4
	if new_biome != current_biome:
		current_biome = new_biome
		biome_banner_timer = 3.2

	stripe_offset = fmod(stripe_offset + world_step * 3.0, 1.0)
	for i in range(lamps.size()):
		lamps[i] += world_step * 0.95
		if lamps[i] > 1.08:
			lamps[i] -= 1.08

	# Более спокойный трафик (реже спавнится, чтобы не дёргать руль постоянно)
	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_traffic()
		spawn_timer = maxf(1.25, 2.55 - speed / 270.0)

	for i in range(traffic.size() - 1, -1, -1):
		var t: Dictionary = traffic[i]
		var t_spd: float = t["speed"]
		var t_oncoming: bool = t["oncoming"]
		var t_z: float = t["z"]
		var t_lane: float = t["lane"]
		var rel_spd: float = (speed + t_spd) if t_oncoming else (speed - t_spd)
		t_z += (rel_spd / 210.0) * delta
		t["z"] = t_z
		if t_z >= 0.90 and t_z <= 1.02 and absf(t_lane - car_x) < 0.45:
			_trigger_game_over("ВРЕЗАЛСЯ В МАШИНУ")
			return
		if t_z > 1.18 or t_z < -0.1:
			traffic.remove_at(i)

	queue_redraw()

func _update_piggy_bank(delta: float) -> void:
	if pig_state == "CALM":
		pig_next_demand -= delta
		if pig_next_demand <= 0.0:
			pig_state = "DEMANDING"
			pig_deadline = 16.0
			dice_rolled = false
			coins_inserted = 0
			pig_settle_t = 0.0
			pig_alarm_snd_t = 0.0
			SoundFX.play(SoundFX.snd_alarm, -4.0)
	elif pig_state == "DEMANDING":
		pig_deadline -= delta
		pig_alarm_snd_t += delta
		if pig_alarm_snd_t >= 2.2:
			pig_alarm_snd_t = 0.0
			SoundFX.play(SoundFX.snd_alarm, -6.0)
		if pig_settle_t > 0.0:
			pig_settle_t -= delta
			if pig_settle_t <= 0.0 and coins_inserted == dice_value:
				pig_state = "CALM"
				pig_next_demand = randf_range(16.0, 28.0)
				SoundFX.play(SoundFX.snd_swipe, -4.0, 1.3)
				return
		if pig_deadline <= 0.0:
			if dice_rolled and coins_inserted == dice_value:
				pig_state = "CALM"
				pig_next_demand = randf_range(16.0, 28.0)
			else:
				_trigger_pig_tantrum()

func _update_hand_animations(delta: float) -> void:
	if hand_mode == "IDLE":
		return
	hand_t += delta

	match hand_mode:
		"BEER_DRINK":
			if hand_t >= 0.28 and hand_t <= 0.78:
				if fmod(hand_t, 0.25) < delta:
					SoundFX.play(SoundFX.snd_gulp, -6.0)
				bac = minf(100.0, bac + 54.0 * delta)
			if hand_t >= 0.78 and hand_t - delta < 0.78:
				SoundFX.play(SoundFX.snd_throw, -5.0)
			if hand_t >= 1.25:
				hand_mode = "IDLE"
		"CIG_GRAB":
			if hand_t >= 0.42:
				cig_in_mouth = true
				hand_mode = "IDLE"
				hand_t = 0.0
		"CIG_PULL_OUT":
			if hand_t >= 0.26:
				SoundFX.play(SoundFX.snd_exhale, -4.0)
				_spawn_smoke_cloud(Vector2(226, 178), 18, Vector2(0.0, -34.0))
				cig_puffs_done += 1
				cig_length = maxf(0.05, cig_length - 0.28)
				nicotine = minf(100.0, nicotine + 36.0)
				if cig_puffs_done >= 3:
					hand_mode = "CIG_FLICK"
					hand_t = 0.0
					SoundFX.play(SoundFX.snd_throw, -8.0, 1.4)
				else:
					hand_mode = "CIG_HELD_OUT"
					hand_t = 0.0
		"CIG_PUT_BACK":
			if hand_t >= 0.25:
				cig_in_mouth = true
				hand_mode = "IDLE"
				hand_t = 0.0
		"CIG_FLICK":
			if hand_t >= 0.35:
				hand_mode = "IDLE"

func _spawn_traffic() -> void:
	# 8 полос (по 4 в каждую сторону)
	var lanes: Array[float] = [-3.5, -2.5, -1.5, -0.5, 0.5, 1.5, 2.5, 3.5]
	var lane: float = lanes[randi() % lanes.size()]
	for t: Dictionary in traffic:
		if float(t["lane"]) == lane and float(t["z"]) < 0.24:
			return
	var oncoming: bool = lane < 0.0
	var colors: Array[Color] = [
		Color(0.76, 0.16, 0.16), Color(0.20, 0.40, 0.78),
		Color(0.82, 0.62, 0.16), Color(0.20, 0.56, 0.34),
		Color(0.74, 0.76, 0.80), Color(0.22, 0.24, 0.28)
	]
	var types: Array[String] = ["sedan", "suv", "truck"]
	traffic.append({
		"lane": lane,
		"oncoming": oncoming,
		"z": 0.01,
		"speed": randf_range(65.0, 100.0) if oncoming else randf_range(40.0, 82.0),
		"color": colors[randi() % colors.size()],
		"kind": types[randi() % types.size()]
	})

func _trigger_game_over(reason: String) -> void:
	game_over = true
	game_over_reason = reason
	SoundFX.play(SoundFX.snd_crash, -3.0)
	SoundFX.update_engine(0.0, false)
	SoundFX.set_radio(0)
	GameState.best_distance = maxf(GameState.best_distance, distance)

func _project(lane_offset: float, z: float) -> Vector2:
	# 8 широких полос (по 4 в каждую сторону): ~145 px на полосу внизу экрана
	var p: float = pow(maxf(0.0, z), 2.3)
	var y: float = lerpf(HORIZON_Y, ROAD_BOTTOM_Y, p)
	var half_road_w: float = lerpf(30.0, 580.0, p)
	var x: float = (W * 0.5) + ((lane_offset - car_x) / 4.0) * half_road_w
	return Vector2(x, y)

# ======================== ОТРИСОВКА ========================

func _draw() -> void:
	_draw_outside_world()
	_draw_windshield_fog()
	_draw_side_mirrors()
	_draw_car_frame_and_roof()
	_draw_broken_rearview_mirror()
	_draw_visor_items()
	_draw_jack_russell()
	_draw_radio()
	_draw_eye_and_piggy_bank()
	_draw_dashboard_and_dials()
	_draw_wood_stove()
	_draw_steering_wheel()
	_draw_ignition_key()
	_draw_iron_shifter()
	_draw_realistic_pedals_and_brick()
	_draw_passenger_seat_and_beer()
	_draw_left_tabs_and_panels()
	_draw_big_mouth_cigarette()
	_draw_smoke_and_hand()
	_draw_screen_effects_and_hud()
	if game_over:
		_draw_game_over()

func _draw_windshield_fog() -> void:
	if fog_tex != null:
		draw_texture_rect(fog_tex, rect_windshield, false)

func _draw_biome_horizon() -> void:
	match current_biome:
		0: # НОЧНОЙ ГОРОД
			draw_rect(Rect2(0, TOP_THIRD_Y - 12.0, W, HORIZON_Y - TOP_THIRD_Y + 12.0), Color(0.03, 0.04, 0.10))
			for b: Dictionary in buildings:
				var bx: float = b["x"]
				var bw: float = b["w"]
				var bh: float = b["h"]
				draw_rect(Rect2(bx, HORIZON_Y - bh, bw, bh), Color(0.07, 0.08, 0.15))
				var wins: Array = b["wins"]
				for wpos_var in wins:
					var wpos: Vector2 = wpos_var
					draw_rect(Rect2(bx + wpos.x, HORIZON_Y - bh + wpos.y, 2, 2), Color(0.95, 0.85, 0.45, 0.7))
		1: # ПРОМЗОНА (заводы, дымящие трубы, оранжевая дымка)
			draw_rect(Rect2(0, TOP_THIRD_Y - 12.0, W, HORIZON_Y - TOP_THIRD_Y + 12.0), Color(0.09, 0.05, 0.06))
			draw_rect(Rect2(0, HORIZON_Y - 16.0, W, 16.0), Color(0.22, 0.11, 0.06, 0.45))
			for i in range(9):
				var fx: float = float(i) * 56.0
				draw_rect(Rect2(fx, HORIZON_Y - 22.0, 44.0, 22.0), Color(0.08, 0.06, 0.07))
				# Труба с красным маячком и дымом
				draw_rect(Rect2(fx + 10.0, HORIZON_Y - 40.0, 6.0, 18.0), Color(0.11, 0.08, 0.09))
				if int(wobble_t * 2.5 + float(i)) % 2 == 0:
					draw_circle(Vector2(fx + 13.0, HORIZON_Y - 41.0), 1.5, Color(1.0, 0.15, 0.12))
				draw_circle(Vector2(fx + 17.0 + sin(wobble_t + float(i)) * 4.0, HORIZON_Y - 46.0), 5.0, Color(0.22, 0.18, 0.18, 0.45))
		2: # ЗАСНЕЖЕННЫЙ ЛЕС (холодное небо + силуэты елей)
			draw_rect(Rect2(0, TOP_THIRD_Y - 12.0, W, HORIZON_Y - TOP_THIRD_Y + 12.0), Color(0.02, 0.06, 0.10))
			for i in range(28):
				var tx: float = float(i) * 18.0
				var th: float = 16.0 + float((i * 11) % 18)
				draw_colored_polygon(PackedVector2Array([
					Vector2(tx - 10.0, HORIZON_Y), Vector2(tx + 10.0, HORIZON_Y), Vector2(tx, HORIZON_Y - th)
				]), Color(0.04, 0.10, 0.09))
				draw_colored_polygon(PackedVector2Array([
					Vector2(tx - 5.0, HORIZON_Y - th * 0.55), Vector2(tx + 5.0, HORIZON_Y - th * 0.55), Vector2(tx, HORIZON_Y - th)
				]), Color(0.75, 0.85, 0.92, 0.45))
		3: # НОЧНОЙ МОСТ (звёздное небо и тёмная река)
			draw_rect(Rect2(0, TOP_THIRD_Y - 12.0, W, HORIZON_Y - TOP_THIRD_Y + 12.0), Color(0.02, 0.03, 0.09))
			for i in range(24):
				var sx: float = fmod(float(i * 73), W)
				var sy: float = TOP_THIRD_Y + fmod(float(i * 19), 26.0)
				draw_rect(Rect2(sx, sy, 1.5, 1.5), Color(0.9, 0.94, 1.0, 0.7))

func _draw_outside_world() -> void:
	_draw_biome_horizon()

	# Фон за обочинами (снег, промземля, лес или тёмная вода под мостом)
	var ground_col := Color(0.12, 0.14, 0.20)
	if current_biome == 1: ground_col = Color(0.11, 0.10, 0.11)
	elif current_biome == 2: ground_col = Color(0.18, 0.22, 0.28)
	elif current_biome == 3: ground_col = Color(0.03, 0.06, 0.14)
	draw_rect(Rect2(0, HORIZON_Y, W, ROAD_BOTTOM_Y - HORIZON_Y), ground_col)

	# Блики воды под мостом
	if current_biome == 3:
		for i in range(10):
			var wy: float = HORIZON_Y + 6.0 + float(i) * 5.5
			var wx: float = fmod(float(i * 61) + wobble_t * 14.0, W)
			draw_line(Vector2(wx, wy), Vector2(wx + 24.0, wy), Color(0.22, 0.36, 0.62, 0.35), 1.5)

	# 8-полосная широкая трасса (-4.0 .. +4.0)
	draw_colored_polygon(PackedVector2Array([
		_project(-4.0, 0.0), _project(4.0, 0.0),
		_project(4.0, 1.0), _project(-4.0, 1.0)
	]), Color(0.08, 0.08, 0.11))

	# Наши фары
	var beam_l_far := _project(car_x - 0.55, 0.42)
	var beam_r_far := _project(car_x + 0.55, 0.42)
	var beam_c_far := _project(car_x, 0.35)
	draw_colored_polygon(PackedVector2Array([Vector2(145, ROAD_BOTTOM_Y), Vector2(215, ROAD_BOTTOM_Y), beam_c_far, beam_l_far]), Color(1.0, 0.96, 0.75, 0.14))
	draw_colored_polygon(PackedVector2Array([Vector2(265, ROAD_BOTTOM_Y), Vector2(335, ROAD_BOTTOM_Y), beam_r_far, beam_c_far]), Color(1.0, 0.96, 0.75, 0.14))

	# Световые пятна фонарей
	for lz: float in lamps:
		if lz <= 0.06 or lz > 1.05: continue
		var p: float = pow(lz, 2.3)
		for side: float in [-3.2, 3.2]:
			var pool_c := _project(side, lz)
			var rx: float = lerpf(6.0, 82.0, p)
			var ry: float = lerpf(2.0, 22.0, p)
			draw_colored_polygon(PackedVector2Array([
				pool_c + Vector2(-rx, 0), pool_c + Vector2(0, -ry),
				pool_c + Vector2(rx, 0), pool_c + Vector2(0, ry)
			]), Color(1.0, 0.85, 0.42, 0.15))

	# Разметка 8 полос: двойная сплошная по центру + пунктиры (-3, -2, -1, 1, 2, 3)
	draw_line(_project(-0.03, 0.0), _project(-0.03, 1.0), Color(0.92, 0.76, 0.2), 1.5)
	draw_line(_project(0.03, 0.0), _project(0.03, 1.0), Color(0.92, 0.76, 0.2), 1.5)
	for lane_line: float in [-3.0, -2.0, -1.0, 1.0, 2.0, 3.0]:
		for s in range(7):
			var z1: float = fmod(s / 7.0 + stripe_offset / 7.0, 1.0)
			var z2: float = minf(1.0, z1 + 0.07)
			if z2 > z1:
				draw_line(_project(lane_line, z1), _project(lane_line, z2), Color(0.72, 0.75, 0.82, 0.65), 1.5)

	# Отбойники по краям (-4.12 и +4.12), продлены до z = 1.35 под торпедо!
	var rail_top_col := Color(0.55, 0.35, 0.28) if current_biome == 1 else (Color(0.72, 0.24, 0.20) if current_biome == 3 else Color(0.42, 0.45, 0.52))
	for side: float in [-4.12, 4.12]:
		var b0 := _project(side, 0.01)
		var b1 := _project(side, 1.35)
		var h1: float = lerpf(2.5, 20.0, pow(1.35, 2.3))
		for s in range(11):
			var z: float = fmod(s / 11.0 + stripe_offset / 11.0, 1.0) * 1.35
			if z < 0.03: continue
			var bp := _project(side, z)
			var ph: float = lerpf(2.5, 20.0, pow(z, 2.3))
			draw_line(bp, Vector2(bp.x, bp.y - ph), Color(0.28, 0.30, 0.35), maxf(1.0, z * 3.0))
		draw_line(Vector2(b0.x, b0.y - 2.5), Vector2(b1.x, b1.y - h1 * 0.9), rail_top_col, 2.0)
		draw_line(Vector2(b0.x, b0.y - 1.2), Vector2(b1.x, b1.y - h1 * 0.5), Color(0.32, 0.35, 0.40), 1.5)

	# Придорожные объекты биома (фонари / ели в лесу / опоры и тросы моста)
	for lz: float in lamps:
		if lz <= 0.04 or lz > 1.08: continue
		var p: float = pow(lz, 2.3)
		var lh: float = lerpf(12.0, 96.0, p)
		var arm_w: float = lerpf(4.0, 40.0, p)
		for side: float in [-4.28, 4.28]:
			var base := _project(side, lz)
			var top := Vector2(base.x, base.y - lh)
			var inward: float = 1.0 if side < 0.0 else -1.0

			if current_biome == 2:
				# Заснеженные ёлки по обочинам леса
				var tw: float = lerpf(6.0, 36.0, p)
				draw_line(base, Vector2(base.x, base.y - lh * 0.25), Color(0.25, 0.16, 0.10), maxf(2.0, lz * 5.0))
				draw_colored_polygon(PackedVector2Array([
					Vector2(base.x - tw, base.y - lh * 0.2), Vector2(base.x + tw, base.y - lh * 0.2), top
				]), Color(0.05, 0.16, 0.11))
				draw_colored_polygon(PackedVector2Array([
					Vector2(base.x - tw * 0.5, base.y - lh * 0.6), Vector2(base.x + tw * 0.5, base.y - lh * 0.6), top
				]), Color(0.85, 0.92, 0.98, 0.75))
			elif current_biome == 3:
				# Высокие стальные пилоны и ванты моста
				draw_line(base, Vector2(base.x, base.y - lh * 1.35), Color(0.58, 0.18, 0.16), maxf(2.5, lz * 7.0))
				draw_line(Vector2(base.x, base.y - lh * 1.25), _project(side, maxf(0.02, lz - 0.25)), Color(0.45, 0.48, 0.54, 0.75), 1.2)
				draw_circle(Vector2(base.x, base.y - lh * 1.35), maxf(1.5, lz * 3.0), Color(1.0, 0.2, 0.15))
			else:
				# Большие чёрные фонари (Город и Промзона)
				var head := Vector2(top.x + inward * arm_w, top.y + lh * 0.06)
				draw_line(base, top, Color(0.05, 0.05, 0.07), maxf(1.5, lz * 5.0))
				draw_line(top, head, Color(0.05, 0.05, 0.07), maxf(1.2, lz * 3.5))
				draw_rect(Rect2(head.x - 4.0 * lz, head.y - 2.0, 8.0 * lz, 4.0 * lz), Color(0.03, 0.03, 0.04))
				var road_hit := _project(side + inward * 1.1, lz)
				var cone_w: float = lerpf(5.0, 52.0, p)
				var lamp_col := Color(1.0, 0.65, 0.25, 0.14) if current_biome == 1 else Color(1.0, 0.88, 0.48, 0.13)
				draw_colored_polygon(PackedVector2Array([head, Vector2(road_hit.x - cone_w, road_hit.y), Vector2(road_hit.x + cone_w, road_hit.y)]), lamp_col)
				draw_circle(head + Vector2(0, 2), maxf(1.2, lz * 3.5), Color(1.0, 0.94, 0.65))

	# Трафик
	traffic.sort_custom(func(a: Dictionary, b: Dictionary): return float(a["z"]) < float(b["z"]))
	for t: Dictionary in traffic:
		_draw_traffic_car(t)

	for f: Dictionary in snow:
		draw_rect(Rect2(float(f["x"]), float(f["y"]), float(f["s"]), float(f["s"])), Color(0.92, 0.96, 1.0, 0.85))

func _draw_traffic_car(t: Dictionary) -> void:
	var z: float = t["z"]
	if z <= 0.01 or z > 1.05: return
	var p: float = pow(z, 2.3)
	var pos := _project(float(t["lane"]), z)
	var cw: float = lerpf(4.0, 68.0, p)
	var kind: String = t["kind"]
	var oncoming: bool = t["oncoming"]
	var col: Color = t["color"]
	var dark: Color = col.darkened(0.32)
	var lite: Color = col.lightened(0.18)

	var body_h: float = cw * (0.34 if kind == "sedan" else (0.44 if kind == "suv" else 0.36))
	var cab_h: float = cw * (0.24 if kind == "sedan" else (0.30 if kind == "suv" else 0.44))
	var x0: float = pos.x - cw * 0.5
	var x1: float = pos.x + cw * 0.5
	var y_ground: float = pos.y
	var y_bumper: float = y_ground - cw * 0.08
	var y_belt: float = y_bumper - body_h
	var y_roof: float = y_belt - cab_h

	var rel_x: float = float(t["lane"]) - car_x
	var side_dx: float = clampf(-rel_x * cw * 0.14, -cw * 0.24, cw * 0.24)
	var side_dy: float = -absf(side_dx) * 0.22

	draw_colored_polygon(PackedVector2Array([
		Vector2(x0 - cw * 0.04, y_ground + 1.0), Vector2(x1 + cw * 0.04, y_ground + 1.0),
		Vector2(x1 + side_dx, y_ground + side_dy), Vector2(x0 + side_dx, y_ground + side_dy)
	]), Color(0.0, 0.0, 0.0, 0.50))

	var tw: float = cw * 0.18
	var th: float = cw * 0.14
	draw_rect(Rect2(x0 + cw * 0.06, y_ground - th, tw, th), Color(0.05, 0.05, 0.06))
	draw_rect(Rect2(x1 - cw * 0.06 - tw, y_ground - th, tw, th), Color(0.05, 0.05, 0.06))

	if absf(side_dx) > 1.4:
		var sx: float = x0 if side_dx < 0.0 else x1
		var fx: float = sx + side_dx
		var cab_inset: float = cw * (0.14 if kind == "sedan" else 0.09)
		var csx: float = (x0 + cab_inset) if side_dx < 0.0 else (x1 - cab_inset)
		var cfx: float = csx + side_dx * 0.85

		draw_colored_polygon(PackedVector2Array([Vector2(sx, y_belt), Vector2(fx, y_belt + side_dy), Vector2(fx, y_bumper + side_dy), Vector2(sx, y_bumper)]), dark)
		draw_colored_polygon(PackedVector2Array([Vector2(sx, y_belt), Vector2(csx, y_roof), Vector2(cfx, y_roof + side_dy * 0.85), Vector2(fx, y_belt + side_dy)]), dark.lightened(0.06))
		draw_colored_polygon(PackedVector2Array([
			Vector2(lerpf(sx, csx, 0.18), lerpf(y_belt, y_roof, 0.18)),
			Vector2(lerpf(sx, csx, 0.88), lerpf(y_belt, y_roof, 0.88)),
			Vector2(lerpf(fx, cfx, 0.85), lerpf(y_belt + side_dy, y_roof + side_dy * 0.85, 0.85)),
			Vector2(lerpf(fx, cfx, 0.15), lerpf(y_belt + side_dy, y_roof + side_dy * 0.85, 0.15))
		]), Color(0.07, 0.11, 0.18))
		draw_circle(Vector2(lerpf(sx, fx, 0.65), y_ground + side_dy * 0.72 - th * 0.25), maxf(1.2, th * 0.45), Color(0.04, 0.04, 0.05))

	var cab_in: float = cw * (0.14 if kind == "sedan" else (0.08 if kind == "suv" else 0.05))
	if kind == "truck":
		draw_rect(Rect2(x0 + cab_in, y_roof, cw - cab_in * 2.0, y_belt - y_roof), Color(0.84, 0.85, 0.88))
		draw_rect(Rect2(x0 + cab_in, y_roof, cw - cab_in * 2.0, y_belt - y_roof), Color(0.55, 0.57, 0.62), false, 1.0)
		draw_line(Vector2(pos.x, y_roof), Vector2(pos.x, y_belt), Color(0.45, 0.48, 0.52), 1.0)
	else:
		draw_colored_polygon(PackedVector2Array([Vector2(x0 + cw * 0.04, y_belt), Vector2(x0 + cab_in, y_roof), Vector2(x1 - cab_in, y_roof), Vector2(x1 - cw * 0.04, y_belt)]), col)
		draw_line(Vector2(x0 + cab_in + 1.0, y_roof + 1.0), Vector2(x1 - cab_in - 1.0, y_roof + 1.0), lite, 1.5)
		var g_in: float = cab_in + cw * 0.04
		var g_bot: float = y_belt - cab_h * 0.08
		var g_top: float = y_roof + cab_h * 0.14
		draw_colored_polygon(PackedVector2Array([Vector2(x0 + cw * 0.09, g_bot), Vector2(x0 + g_in, g_top), Vector2(x1 - g_in, g_top), Vector2(x1 - cw * 0.09, g_bot)]), Color(0.06, 0.10, 0.17))
		if cw > 14.0:
			draw_line(Vector2(x0 + g_in + cw * 0.06, g_top + 1.0), Vector2(x0 + cw * 0.15, g_bot - 1.0), Color(0.45, 0.62, 0.85, 0.35), 1.5)

	draw_colored_polygon(PackedVector2Array([Vector2(x0 + cw * 0.02, y_belt), Vector2(x1 - cw * 0.02, y_belt), Vector2(x1, y_bumper), Vector2(x0, y_bumper)]), col)
	draw_line(Vector2(x0 + cw * 0.03, y_belt + 1.0), Vector2(x1 - cw * 0.03, y_belt + 1.0), lite, 1.0)

	if cw > 14.0:
		draw_rect(Rect2(x0 - cw * 0.07, y_belt - cw * 0.05, cw * 0.09, cw * 0.07), dark)
		draw_rect(Rect2(x1 - cw * 0.02, y_belt - cw * 0.05, cw * 0.09, cw * 0.07), dark)

	var bmp_h: float = maxf(2.0, body_h * 0.32)
	draw_rect(Rect2(x0 - 1.0, y_bumper - bmp_h, cw + 2.0, bmp_h), Color(0.13, 0.13, 0.16))
	if cw > 12.0:
		var pw: float = cw * 0.24
		var ph: float = maxf(2.0, bmp_h * 0.65)
		draw_rect(Rect2(pos.x - pw * 0.5, y_bumper - bmp_h * 0.85, pw, ph), Color(0.92, 0.92, 0.90))
		if oncoming:
			draw_rect(Rect2(pos.x - cw * 0.20, y_belt + body_h * 0.28, cw * 0.40, body_h * 0.32), Color(0.06, 0.06, 0.08))
		else:
			draw_circle(Vector2(x1 - cw * 0.16, y_bumper + 1.0), maxf(1.0, cw * 0.035), Color(0.42, 0.44, 0.48))

	var lw: float = maxf(2.0, cw * 0.18)
	var lh: float = maxf(2.0, body_h * 0.28)
	var ly: float = y_belt + body_h * 0.26
	if oncoming:
		draw_rect(Rect2(x0 + cw * 0.05, ly, lw, lh), Color(1.0, 0.97, 0.80))
		draw_rect(Rect2(x1 - cw * 0.05 - lw, ly, lw, lh), Color(1.0, 0.97, 0.80))
		if cw > 10.0:
			draw_circle(Vector2(x0 + cw * 0.14, ly + lh * 0.5), cw * 0.20, Color(1.0, 0.96, 0.72, 0.20))
			draw_circle(Vector2(x1 - cw * 0.14, ly + lh * 0.5), cw * 0.20, Color(1.0, 0.96, 0.72, 0.20))
	else:
		draw_rect(Rect2(x0 + cw * 0.05, ly, lw, lh), Color(0.95, 0.12, 0.12))
		draw_rect(Rect2(x1 - cw * 0.05 - lw, ly, lw, lh), Color(0.95, 0.12, 0.12))
		if cw > 16.0:
			draw_rect(Rect2(x0 + cw * 0.05, ly + lh * 0.6, lw * 0.35, lh * 0.4), Color(0.98, 0.62, 0.10))
			draw_rect(Rect2(x1 - cw * 0.05 - lw * 0.35, ly + lh * 0.6, lw * 0.35, lh * 0.4), Color(0.98, 0.62, 0.10))
			draw_circle(Vector2(x0 + cw * 0.14, ly + lh * 0.5), cw * 0.14, Color(1.0, 0.15, 0.12, 0.16))
			draw_circle(Vector2(x1 - cw * 0.14, ly + lh * 0.5), cw * 0.14, Color(1.0, 0.15, 0.12, 0.16))

func _draw_side_mirrors() -> void:
	draw_line(Vector2(48, 166), Vector2(36, 160), Color(0.08, 0.08, 0.1), 4.0)
	draw_colored_polygon(PackedVector2Array([Vector2(6, 146), Vector2(40, 142), Vector2(42, 166), Vector2(10, 168)]), Color(0.11, 0.11, 0.14))
	draw_colored_polygon(PackedVector2Array([Vector2(9, 149), Vector2(37, 145), Vector2(39, 163), Vector2(13, 165)]), Color(0.18, 0.45, 0.88))

	draw_line(Vector2(432, 166), Vector2(444, 160), Color(0.08, 0.08, 0.1), 4.0)
	draw_colored_polygon(PackedVector2Array([Vector2(440, 142), Vector2(474, 146), Vector2(470, 168), Vector2(438, 166)]), Color(0.11, 0.11, 0.14))
	draw_colored_polygon(PackedVector2Array([Vector2(443, 145), Vector2(471, 149), Vector2(467, 165), Vector2(441, 163)]), Color(0.18, 0.45, 0.88))

func _draw_car_frame_and_roof() -> void:
	draw_rect(Rect2(0, 0, W, TOP_THIRD_Y), Color(0.13, 0.13, 0.15))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(W, 0), Vector2(414, 78), Vector2(66, 78)]), Color(0.17, 0.17, 0.20))
	draw_colored_polygon(PackedVector2Array([Vector2(66, 78), Vector2(414, 78), Vector2(404, TOP_THIRD_Y), Vector2(76, TOP_THIRD_Y)]), Color(0.08, 0.08, 0.10))

	draw_rect(Rect2(88, 12, 108, 34), Color(0.11, 0.11, 0.13))
	draw_rect(Rect2(90, 14, 104, 30), Color(0.15, 0.15, 0.18))
	draw_rect(Rect2(272, 12, 132, 34), Color(0.11, 0.11, 0.13))
	draw_rect(Rect2(274, 14, 128, 30), Color(0.15, 0.15, 0.18))
	draw_line(Vector2(274, 30), Vector2(402, 30), Color(0.07, 0.07, 0.09), 2.5)

	draw_rect(Rect2(224, 6, 32, 12), Color(0.09, 0.09, 0.11))
	draw_rect(Rect2(227, 8, 26, 8), Color(0.55, 0.52, 0.42))

	draw_colored_polygon(PackedVector2Array([Vector2(64, TOP_THIRD_Y - 12), Vector2(82, TOP_THIRD_Y - 12), Vector2(64, DASH_TOP_Y + 2), Vector2(44, DASH_TOP_Y + 2)]), Color(0.10, 0.10, 0.12))
	draw_colored_polygon(PackedVector2Array([Vector2(398, TOP_THIRD_Y - 12), Vector2(416, TOP_THIRD_Y - 12), Vector2(436, DASH_TOP_Y + 2), Vector2(416, DASH_TOP_Y + 2)]), Color(0.10, 0.10, 0.12))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 74), Vector2(68, TOP_THIRD_Y - 12), Vector2(66, TOP_THIRD_Y), Vector2(0, 90)]), Color(0.08, 0.08, 0.10))
	draw_colored_polygon(PackedVector2Array([Vector2(412, TOP_THIRD_Y - 12), Vector2(W, 74), Vector2(W, 90), Vector2(414, TOP_THIRD_Y)]), Color(0.08, 0.08, 0.10))
	draw_colored_polygon(PackedVector2Array([Vector2(0, 170), Vector2(48, DASH_TOP_Y), Vector2(48, H), Vector2(0, H)]), Color(0.09, 0.09, 0.11))
	draw_colored_polygon(PackedVector2Array([Vector2(432, DASH_TOP_Y), Vector2(W, 170), Vector2(W, H), Vector2(432, H)]), Color(0.09, 0.09, 0.11))

func _draw_visor_items() -> void:
	var font := ThemeDB.fallback_font
	var cr := rect_cig_pack
	draw_rect(cr, Color(0.95, 0.94, 0.92))
	draw_colored_polygon(PackedVector2Array([
		cr.position, Vector2(cr.end.x, cr.position.y),
		Vector2(cr.end.x, cr.position.y + 13),
		Vector2(cr.position.x + cr.size.x * 0.5, cr.position.y + 6),
		Vector2(cr.position.x, cr.position.y + 13)
	]), Color(0.84, 0.12, 0.12))
	draw_string(font, Vector2(cr.position.x + 1, cr.position.y + 23), "Мальб", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.1, 0.1, 0.12))
	if nicotine < 30.0:
		draw_rect(cr.grow(1.5), Color(0.95, 0.25, 0.2, 0.6 + 0.4 * sin(wobble_t * 10.0)), false, 1.5)

	var dr := rect_dice
	var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if dice_roll_anim > 0.0 else Vector2.ZERO
	var dbox := Rect2(dr.position + shake, dr.size)
	draw_rect(dbox, Color(0.96, 0.95, 0.90))
	draw_rect(dbox, Color(0.15, 0.15, 0.18), false, 1.5)
	var show_val: int = (1 + randi() % 6) if dice_roll_anim > 0.0 else dice_value
	_draw_dice_pips(dbox, show_val)
	if pig_state == "DEMANDING" and not dice_rolled:
		draw_rect(dr.grow(2.0), Color(1.0, 0.85, 0.2, 0.6 + 0.4 * sin(wobble_t * 12.0)), false, 1.5)

	if not brick_on_gas:
		_draw_brick(rect_brick_top)

func _draw_dice_pips(r: Rect2, val: int) -> void:
	var c := r.get_center()
	var o: float = 6.5
	var pts: Array[Vector2] = []
	match val:
		1: pts = [c]
		2: pts = [c + Vector2(-o, -o), c + Vector2(o, o)]
		3: pts = [c + Vector2(-o, -o), c, c + Vector2(o, o)]
		4: pts = [c + Vector2(-o, -o), c + Vector2(o, -o), c + Vector2(-o, o), c + Vector2(o, o)]
		5: pts = [c + Vector2(-o, -o), c + Vector2(o, -o), c, c + Vector2(-o, o), c + Vector2(o, o)]
		6: pts = [c + Vector2(-o, -o), c + Vector2(o, -o), c + Vector2(-o, 0), c + Vector2(o, 0), c + Vector2(-o, o), c + Vector2(o, o)]
	for pt: Vector2 in pts:
		draw_circle(pt, 2.0, Color(0.1, 0.1, 0.12))

func _draw_brick(r: Rect2) -> void:
	draw_rect(r, Color(0.68, 0.24, 0.16))
	draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 5), Color(0.82, 0.34, 0.24))
	draw_rect(Rect2(r.position.x, r.end.y - 4, r.size.x, 4), Color(0.42, 0.13, 0.09))
	for i in range(3):
		draw_rect(Rect2(r.position.x + 6 + i * 12, r.position.y + 8, 6, 5), Color(0.32, 0.10, 0.07))

func _draw_broken_rearview_mirror() -> void:
	draw_line(Vector2(240, 26), Vector2(240, 48), Color(0.05, 0.05, 0.07), 5.0)
	draw_colored_polygon(PackedVector2Array([Vector2(194, 46), Vector2(286, 48), Vector2(282, 78), Vector2(198, 76)]), Color(0.07, 0.07, 0.09))
	draw_colored_polygon(PackedVector2Array([Vector2(198, 50), Vector2(282, 52), Vector2(279, 66), Vector2(264, 65), Vector2(256, 74), Vector2(201, 72)]), Color(0.24, 0.30, 0.42))
	var impact := Vector2(248, 62)
	for c: Vector2 in [Vector2(202, 54), Vector2(226, 51), Vector2(268, 53), Vector2(278, 62), Vector2(256, 73), Vector2(218, 71), Vector2(200, 66)]:
		draw_line(impact, c, Color(0.04, 0.05, 0.07), 1.3)
		draw_line(impact + Vector2(1, 0), c + Vector2(1, 0), Color(0.85, 0.92, 1.0, 0.55), 0.8)
	draw_colored_polygon(PackedVector2Array([Vector2(264, 65), Vector2(279, 66), Vector2(278, 74), Vector2(258, 74)]), Color(0.04, 0.04, 0.05))

func _draw_radio() -> void:
	var font := ThemeDB.fallback_font
	var shake := Vector2(randf_range(-2, 2), randf_range(-1, 1)) if (radio_smack_timer > 0.0 or radio_jammed) else Vector2.ZERO
	var r := Rect2(rect_radio.position + shake, rect_radio.size)
	draw_rect(r.grow(1.0), Color(0.03, 0.03, 0.05))
	draw_rect(r, Color(0.11, 0.12, 0.15))

	# Кнопка питания
	var pwr_r := Rect2(rect_radio_pwr.position + shake, rect_radio_pwr.size)
	draw_rect(pwr_r, Color(0.85, 0.2, 0.18) if radio_station == 0 else Color(0.2, 0.72, 0.32))
	draw_string(font, Vector2(pwr_r.position.x + 2, pwr_r.position.y + 11), "O", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)

	# ЖК-дисплей магнитолы (помехи или станция)
	var scr := Rect2(60 + shake.x, 164 + shake.y, 40, 16)
	draw_rect(scr, Color(0.03, 0.06, 0.07))
	if radio_jammed:
		for i in range(18):
			draw_rect(Rect2(scr.position.x + randf() * 38.0, scr.position.y + randf() * 14.0, 2, 2), Color(0.85, 0.9, 0.95, 0.8))
		draw_string(font, Vector2(scr.position.x + 2, scr.position.y + 11), "СТУК!", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.25, 0.2))
		draw_rect(r.grow(1.5), Color(1.0, 0.3, 0.2, 0.5 + 0.5 * sin(wobble_t * 14.0)), false, 1.5)
	else:
		var names: Array[String] = ["ВЫКЛ", "КЛАС", "ФОНК", "HM 1", "HM 2", "HM 3"]
		var cols: Array[Color] = [
			Color(0.4, 0.45, 0.48), Color(0.95, 0.82, 0.3), Color(0.95, 0.25, 0.65),
			Color(0.25, 0.95, 0.95), Color(0.98, 0.45, 0.15), Color(0.75, 0.30, 0.98)
		]
		draw_string(font, Vector2(scr.position.x + 2, scr.position.y + 9), names[radio_station], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cols[radio_station])
		if radio_station > 0:
			for i in range(5):
				var bh: float = 2.0 + absf(sin(wobble_t * (12.0 + float(i) * 3.0))) * 5.0
				draw_rect(Rect2(scr.position.x + 3 + i * 7, scr.end.y - 1 - bh, 4, bh), cols[radio_station])

	# 5 кнопок станций
	for i in range(5):
		var br := Rect2(rect_radio_btns[i].position + shake, rect_radio_btns[i].size)
		var active: bool = (radio_station == i + 1)
		draw_rect(br, Color(0.32, 0.38, 0.48) if active else Color(0.18, 0.19, 0.23))
		draw_string(font, Vector2(br.position.x + 2, br.position.y + 11), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.9, 0.3) if active else Color(0.8, 0.82, 0.85))

func _draw_jack_russell() -> void:
	var base := Vector2(174, 183)
	draw_rect(Rect2(base.x - 10, base.y - 3, 20, 4), Color(0.08, 0.08, 0.10))
	draw_rect(Rect2(base.x - 7, base.y - 14, 14, 11), Color(0.95, 0.94, 0.90))
	draw_rect(Rect2(base.x + 1, base.y - 12, 6, 6), Color(0.68, 0.38, 0.16))
	draw_rect(Rect2(base.x - 5, base.y - 15, 10, 2.5), Color(0.85, 0.15, 0.15))

	var neck := Vector2(base.x, base.y - 16)
	draw_set_transform(neck, dog_head_angle, Vector2.ONE)
	draw_rect(Rect2(-7, -13, 14, 12), Color(0.96, 0.95, 0.91))
	draw_rect(Rect2(-7, -13, 6, 6), Color(0.68, 0.38, 0.16))
	draw_rect(Rect2(2, -13, 5, 5), Color(0.68, 0.38, 0.16))
	draw_colored_polygon(PackedVector2Array([Vector2(-7, -12), Vector2(-11, -7), Vector2(-7, -5)]), Color(0.58, 0.30, 0.12))
	draw_colored_polygon(PackedVector2Array([Vector2(7, -12), Vector2(11, -7), Vector2(7, -5)]), Color(0.58, 0.30, 0.12))
	draw_rect(Rect2(-5, -10, 2, 2), Color(0.05, 0.05, 0.06))
	draw_rect(Rect2(3, -10, 2, 2), Color(0.05, 0.05, 0.06))
	draw_rect(Rect2(-2, -6, 4, 3), Color(0.06, 0.06, 0.07))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_eye_and_piggy_bank() -> void:
	var font := ThemeDB.fallback_font

	var ec := rect_eye_btn.get_center()
	var eye_col := Color(0.98, 0.28, 0.28) if eye_moisture < 35.0 else Color(0.95, 0.96, 0.98)
	if blink_anim > 0.0:
		draw_line(ec + Vector2(-13, 0), ec + Vector2(13, 0), eye_col, 2.2)
	else:
		draw_colored_polygon(PackedVector2Array([
			ec + Vector2(-13, 0), ec + Vector2(-6, -6), ec + Vector2(0, -8),
			ec + Vector2(6, -6), ec + Vector2(13, 0), ec + Vector2(6, 6),
			ec + Vector2(0, 8), ec + Vector2(-6, 6)
		]), Color(0.96, 0.92, 0.92) if eye_moisture > 35.0 else Color(1.0, 0.72, 0.72))
		draw_arc(ec + Vector2(0, 7), 15.0, -PI * 0.76, -PI * 0.24, 14, Color(0.08, 0.08, 0.10), 2.0)
		draw_arc(ec + Vector2(0, -7), 15.0, PI * 0.24, PI * 0.76, 14, Color(0.08, 0.08, 0.10), 1.6)
		draw_circle(ec, 4.6, Color(0.22, 0.58, 0.92))
		draw_circle(ec, 2.2, Color.BLACK)
		draw_circle(ec + Vector2(-1.5, -1.5), 1.0, Color.WHITE)

	var pr := rect_pig
	var pc := Vector2(pr.position.x + 28, pr.position.y + 24)
	var shake := Vector2(randf_range(-1.5, 1.5), 0.0) if pig_state == "DEMANDING" else Vector2.ZERO
	var body_col := Color(0.92, 0.14, 0.14) if pig_state == "ANGRY" else Color(0.95, 0.60, 0.68)

	draw_rect(Rect2(pc.x - 16, pc.y + 10, 32, 4), Color(0.08, 0.08, 0.10))
	draw_circle(pc + shake, 12.0, body_col)
	draw_colored_polygon(PackedVector2Array([pc + shake + Vector2(-10, -8), pc + shake + Vector2(-13, -16), pc + shake + Vector2(-4, -11)]), body_col.darkened(0.15))
	draw_colored_polygon(PackedVector2Array([pc + shake + Vector2(10, -8), pc + shake + Vector2(13, -16), pc + shake + Vector2(4, -11)]), body_col.darkened(0.15))
	draw_line(pc + shake + Vector2(-4, -10), pc + shake + Vector2(4, -10), Color(0.15, 0.05, 0.08), 2.0)
	draw_circle(pc + shake + Vector2(0, 3), 4.5, body_col.lightened(0.18))
	draw_rect(Rect2(pc.x + shake.x - 2.5, pc.y + 2, 1.5, 2.5), Color(0.25, 0.05, 0.08))
	draw_rect(Rect2(pc.x + shake.x + 1.0, pc.y + 2, 1.5, 2.5), Color(0.25, 0.05, 0.08))
	if pig_state == "ANGRY":
		draw_circle(pc + Vector2(-5, -3), 2.2, Color.YELLOW)
		draw_circle(pc + Vector2(5, -3), 2.2, Color.YELLOW)
		draw_circle(pc + Vector2(-5, -3), 1.0, Color.BLACK)
		draw_circle(pc + Vector2(5, -3), 1.0, Color.BLACK)
		draw_line(pc + Vector2(-8, -7), pc + Vector2(-2, -5), Color.BLACK, 1.5)
		draw_line(pc + Vector2(8, -7), pc + Vector2(2, -5), Color.BLACK, 1.5)
	else:
		draw_circle(pc + shake + Vector2(-4.5, -3), 1.6, Color.BLACK)
		draw_circle(pc + shake + Vector2(4.5, -3), 1.6, Color.BLACK)

	var ac := Vector2(pr.position.x + 48, pr.position.y + 27) + shake
	draw_circle(ac, 6.5, Color(0.85, 0.2, 0.18) if pig_state == "DEMANDING" else Color(0.35, 0.38, 0.44))
	draw_circle(ac, 4.8, Color(0.95, 0.94, 0.88))
	draw_line(ac, ac + Vector2(0, -3.5), Color.BLACK, 1.0)
	draw_line(ac, ac + Vector2(2.5, 0), Color.BLACK, 1.0)
	draw_circle(ac + Vector2(-4, -6), 2.2, Color(0.85, 0.72, 0.2))
	draw_circle(ac + Vector2(4, -6), 2.2, Color(0.85, 0.72, 0.2))

	if pig_state == "DEMANDING":
		var txt: String = "КУБИК!" if not dice_rolled else ("%d/%d (%ds)" % [coins_inserted, dice_value, int(ceilf(pig_deadline))])
		draw_rect(Rect2(pr.position.x - 4, pr.position.y - 12, 66, 12), Color(0.08, 0.04, 0.06, 0.9))
		draw_string(font, Vector2(pr.position.x, pr.position.y - 3), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.85, 0.25))

func _draw_dashboard_and_dials() -> void:
	var font := ThemeDB.fallback_font
	draw_colored_polygon(PackedVector2Array([Vector2(44, DASH_TOP_Y), Vector2(436, DASH_TOP_Y), Vector2(W, 196), Vector2(0, 196)]), Color(0.14, 0.14, 0.17))
	draw_line(Vector2(44, DASH_TOP_Y), Vector2(436, DASH_TOP_Y), Color(0.24, 0.24, 0.28), 2.0)
	draw_rect(Rect2(0, 196, W, H - 196), Color(0.09, 0.09, 0.11))

	draw_colored_polygon(PackedVector2Array([Vector2(50, 182), Vector2(158, 182), Vector2(164, 200), Vector2(46, 200)]), Color(0.06, 0.06, 0.08))
	draw_rect(Rect2(52, 186, 104, 38), Color(0.04, 0.05, 0.07))

	var spd_c := Vector2(78, 206)
	draw_circle(spd_c, 17.0, Color(0.10, 0.12, 0.15))
	draw_arc(spd_c, 17.0, 0, TAU, 24, Color(0.4, 0.42, 0.48), 1.5)
	for i in range(7):
		var a: float = lerpf(PI * 0.75, PI * 2.25, float(i) / 6.0)
		draw_line(spd_c + Vector2(cos(a), sin(a)) * 12.5, spd_c + Vector2(cos(a), sin(a)) * 16.0, Color(0.85, 0.88, 0.92), 1.0)
	var spd_ang: float = lerpf(PI * 0.75, PI * 2.25, clampf(speed / 240.0, 0.0, 1.0))
	draw_line(spd_c, spd_c + Vector2(cos(spd_ang), sin(spd_ang)) * 13.0, Color(0.98, 0.3, 0.2), 1.5)
	draw_rect(Rect2(spd_c.x - 11, spd_c.y + 4, 22, 10), Color(0.02, 0.05, 0.03))
	draw_string(font, Vector2(spd_c.x - 9, spd_c.y + 12), "%3d" % int(speed), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.35, 0.98, 0.45))

	var rpm_c := Vector2(130, 206)
	draw_circle(rpm_c, 17.0, Color(0.10, 0.12, 0.15))
	draw_arc(rpm_c, 17.0, 0, TAU, 24, Color(0.4, 0.42, 0.48), 1.5)
	draw_arc(rpm_c, 14.5, PI * 1.9, PI * 2.25, 8, Color(0.92, 0.18, 0.15), 2.5)
	for i in range(8):
		var a: float = lerpf(PI * 0.75, PI * 2.25, float(i) / 7.0)
		var col := Color(0.95, 0.22, 0.2) if i >= 6 else Color(0.85, 0.88, 0.92)
		draw_line(rpm_c + Vector2(cos(a), sin(a)) * 12.5, rpm_c + Vector2(cos(a), sin(a)) * 16.0, col, 1.2)
	var rpm_ang: float = lerpf(PI * 0.75, PI * 2.25, rpm)
	draw_line(rpm_c, rpm_c + Vector2(cos(rpm_ang), sin(rpm_ang)) * 13.0, Color(0.98, 0.78, 0.2), 1.5)
	draw_string(font, Vector2(rpm_c.x - 8, rpm_c.y + 11), "RPM", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.7, 0.75, 0.8))

	if not engine_running:
		draw_rect(Rect2(96, 187, 16, 8), Color(0.95, 0.15, 0.12))
		draw_string(font, Vector2(97, 194), "OFF", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color.WHITE)

func _draw_wood_stove() -> void:
	var font := ThemeDB.fallback_font
	var r := rect_stove
	draw_rect(r.grow(1.5), Color(0.04, 0.04, 0.05))
	draw_rect(r, Color(0.16, 0.15, 0.17))
	var fire_r := Rect2(r.position.x + 5, r.position.y + 8, r.size.x - 10, 32)
	draw_rect(fire_r, Color(0.05, 0.03, 0.03))
	if stove_fuel > 0.0:
		var fh: float = clampf(stove_fuel / 100.0, 0.15, 1.0) * 26.0
		var flick: float = sin(wobble_t * 16.0) * 3.0
		draw_rect(Rect2(fire_r.position.x + 2, fire_r.end.y - fh, fire_r.size.x - 4, fh), Color(0.92, 0.32, 0.08))
		draw_rect(Rect2(fire_r.position.x + 6, fire_r.end.y - fh * 0.7 + flick * 0.4, fire_r.size.x - 12, fh * 0.7), Color(1.0, 0.78, 0.18))
	for i in range(4):
		var lx: float = fire_r.position.x + 4 + i * 7
		draw_line(Vector2(lx, fire_r.position.y), Vector2(lx, fire_r.end.y), Color(0.12, 0.12, 0.14), 1.5)
	draw_rect(Rect2(r.position.x + 5, r.position.y + 44, (r.size.x - 10) * (stove_fuel / 100.0), 4), Color(0.95, 0.45, 0.15))
	draw_string(font, Vector2(r.position.x + 6, r.end.y - 3), "ПЕЧЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	if dragging_wood:
		draw_rect(r.grow(2.0), Color(1.0, 0.8, 0.25, 0.8), false, 2.0)

func _draw_steering_wheel() -> void:
	var c := wheel_center + (Vector2(0, 8) if wheel_broken else Vector2.ZERO)
	var r: float = wheel_radius
	var ang: float = steer_angle * 1.45
	draw_arc(c + Vector2(2, 3), r, 0, TAU, 28, Color(0.0, 0.0, 0.0, 0.45), 8.0)
	for base_a: float in [0.0, PI, PI * 0.5]:
		var a: float = base_a + ang
		var dir := Vector2(cos(a), sin(a))
		var perp := Vector2(-dir.y, dir.x)
		draw_colored_polygon(PackedVector2Array([
			c + dir * 10.0 + perp * 4.0, c + dir * (r - 4.0) + perp * 2.5,
			c + dir * (r - 4.0) - perp * 2.5, c + dir * 10.0 - perp * 4.0
		]), Color(0.16, 0.16, 0.19))
	if wheel_broken:
		draw_arc(c, r, 0.3, TAU - 0.6, 26, Color(0.12, 0.10, 0.12), 7.5)
		draw_string(ThemeDB.fallback_font, c + Vector2(-24, -4), "СЛОМАН!", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.2, 0.2))
	else:
		draw_arc(c, r, 0, TAU, 32, Color(0.09, 0.09, 0.11), 8.5)
		draw_arc(c, r, 0, TAU, 32, Color(0.18, 0.18, 0.21), 5.5)
		var top_a: float = -PI * 0.5 + ang
		var m_dir := Vector2(cos(top_a), sin(top_a))
		draw_line(c + m_dir * (r - 3.5), c + m_dir * (r + 3.5), Color(0.85, 0.2, 0.18), 3.0)
	draw_circle(c, 11.5, Color(0.12, 0.12, 0.14))
	draw_circle(c, 9.0, Color(0.18, 0.18, 0.21))
	draw_circle(c, 3.0, Color(0.75, 0.62, 0.22))

func _draw_ignition_key() -> void:
	var c := rect_key.get_center()
	draw_circle(c, 9.0, Color(0.28, 0.30, 0.34))
	draw_circle(c, 6.5, Color(0.10, 0.10, 0.12))
	var rot: float = 0.8 if engine_running else (1.4 if crank_timer > 0.0 else 0.0)
	draw_set_transform(c, rot, Vector2.ONE)
	draw_rect(Rect2(-2, -11, 4, 14), Color(0.75, 0.78, 0.84))
	draw_rect(Rect2(-5, 2, 10, 8), Color(0.12, 0.12, 0.15))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not engine_running:
		draw_arc(c, 12.0, 0, TAU, 16, Color(0.98, 0.3, 0.2, 0.5 + 0.5 * sin(wobble_t * 12.0)), 1.5)
		draw_string(ThemeDB.fallback_font, Vector2(142, 260), "КЛЮЧ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.98, 0.35, 0.25))

func _draw_iron_shifter() -> void:
	var font := ThemeDB.fallback_font
	var r := shifter_rect
	draw_rect(r.grow(2.0), Color(0.05, 0.05, 0.07))
	draw_rect(r, Color(0.32, 0.34, 0.38))
	draw_rect(Rect2(r.position.x + 2, r.position.y + 2, r.size.x - 4, r.size.y - 4), Color(0.22, 0.24, 0.28))
	draw_line(Vector2(COL_XS[0], Y_MID), Vector2(COL_XS[2], Y_MID), Color(0.03, 0.03, 0.04), 5.0)
	for i in range(3):
		var by: float = Y_BOT if i < 2 else Y_MID + 10.0
		draw_line(Vector2(COL_XS[i], Y_TOP), Vector2(COL_XS[i], by), Color(0.03, 0.03, 0.04), 5.0)
	draw_string(font, Vector2(194, 203), "1", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_string(font, Vector2(194, 259), "2", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_string(font, Vector2(214, 203), "3", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_string(font, Vector2(214, 259), "4", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	draw_string(font, Vector2(234, 203), "5", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	var rp: Vector2 = gear_slots[-1]
	draw_line(rp + Vector2(-6, -5), rp + Vector2(6, 5), Color(0.9, 0.16, 0.14), 2.0)
	draw_line(rp + Vector2(6, -5), rp + Vector2(-6, 5), Color(0.9, 0.16, 0.14), 2.0)
	draw_string(font, Vector2(234, 259), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.92, 0.2, 0.2))

	var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if reverse_jam_timer > 0.0 else Vector2.ZERO
	var knob := shifter_knob_pos + shake
	draw_circle(knob + Vector2(1, 2), 8.5, Color(0.0, 0.0, 0.0, 0.5))
	draw_circle(knob, 8.0, Color(0.52, 0.55, 0.60))
	draw_circle(knob + Vector2(-2, -2), 4.0, Color(0.82, 0.86, 0.92))
	draw_string(font, knob + Vector2(-3, 3), "N" if gear == 0 else str(gear), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.08, 0.08, 0.10))

func _draw_realistic_pedals_and_brick() -> void:
	draw_rect(Rect2(256, 190, 56, 78), Color(0.03, 0.03, 0.04))
	var b_off: float = 3.0 if touch_brake else 0.0
	var br := Rect2(rect_brake.position.x + 2, rect_brake.position.y + 4 + b_off, rect_brake.size.x - 4, 20)
	draw_line(Vector2(br.get_center().x, 190), Vector2(br.get_center().x, br.position.y + 4), Color(0.45, 0.48, 0.52), 4.0)
	draw_rect(br.grow(1.0), Color(0.42, 0.44, 0.48))
	draw_rect(br, Color(0.28, 0.14, 0.14) if touch_brake else Color(0.14, 0.14, 0.16))
	for i in range(6):
		var lx: float = br.position.x + 4 + i * 6.5
		draw_line(Vector2(lx, br.position.y + 2), Vector2(lx, br.end.y - 2), Color(0.06, 0.06, 0.08), 2.0)

	var g_off: float = 3.0 if (touch_gas or brick_on_gas) else 0.0
	var gr := Rect2(rect_gas.position.x + 7, rect_gas.position.y + 2 + g_off, 28, 36 - g_off)
	draw_line(Vector2(gr.get_center().x, 220), Vector2(gr.get_center().x, gr.position.y + 4), Color(0.45, 0.48, 0.52), 3.5)
	draw_rect(gr.grow(1.0), Color(0.42, 0.44, 0.48))
	draw_rect(gr, Color(0.16, 0.28, 0.18) if (touch_gas or brick_on_gas) else Color(0.13, 0.13, 0.15))
	for i in range(5):
		var ly: float = gr.position.y + 4 + i * 6.5
		if ly < gr.end.y - 2:
			draw_line(Vector2(gr.position.x + 3, ly), Vector2(gr.end.x - 3, ly), Color(0.05, 0.05, 0.06), 2.0)

	if brick_on_gas:
		_draw_brick(Rect2(rect_gas.position.x + 1, rect_gas.position.y + 8, 40, 20))

func _draw_passenger_seat_and_beer() -> void:
	draw_colored_polygon(PackedVector2Array([Vector2(328, 194), Vector2(468, 184), Vector2(476, 232), Vector2(324, 232)]), Color(0.18, 0.14, 0.13))
	draw_colored_polygon(PackedVector2Array([Vector2(322, 228), Vector2(478, 228), Vector2(480, 270), Vector2(318, 270)]), Color(0.14, 0.11, 0.10))

	var fl := Vector2(342, 212)
	var fr := Vector2(458, 212)
	var bl := Vector2(354, 198)
	var br := Vector2(450, 198)
	var bottom_y: float = 266.0

	draw_colored_polygon(PackedVector2Array([bl, br, Vector2(br.x, bottom_y - 8), Vector2(bl.x, bottom_y - 8)]), Color(0.24, 0.14, 0.07))
	draw_colored_polygon(PackedVector2Array([fl, bl, Vector2(bl.x, bottom_y - 8), Vector2(fl.x, bottom_y)]), Color(0.32, 0.19, 0.09))
	draw_colored_polygon(PackedVector2Array([fr, br, Vector2(br.x, bottom_y - 8), Vector2(fr.x, bottom_y)]), Color(0.28, 0.16, 0.08))

	for i in range(4):
		if i < bottles_left - 4:
			_draw_bottle(Vector2(368 + i * 23, 210), 0.85, 0.0, 1.0)
	for i in range(4):
		if i < min(4, bottles_left):
			_draw_bottle(Vector2(360 + i * 26, 222), 0.96, 0.0, 1.0)

	for py: float in [214.0, 232.0, 250.0]:
		draw_rect(Rect2(fl.x, py, fr.x - fl.x, 13.0), Color(0.48, 0.30, 0.14))
		draw_line(Vector2(fl.x, py), Vector2(fr.x, py), Color(0.62, 0.42, 0.22), 1.5)
	draw_rect(Rect2(fl.x, 212, 8, 54), Color(0.42, 0.25, 0.11))
	draw_rect(Rect2(fr.x - 8, 212, 8, 54), Color(0.42, 0.25, 0.11))

	var font := ThemeDB.fallback_font
	if bottles_left <= 0:
		draw_string(font, Vector2(356, 242), "ЗАЖМИ: НОВЫЙ", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.85, 0.25))
		if beer_reload_progress > 0.0:
			draw_rect(Rect2(354, 248, 92, 6), Color(0.1, 0.1, 0.12))
			draw_rect(Rect2(354, 248, 92.0 * beer_reload_progress, 6), Color(0.35, 0.95, 0.4))
	else:
		draw_string(font, Vector2(380, 242), "ПИВО", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.22, 0.11, 0.04))

func _draw_left_tabs_and_panels() -> void:
	# 1. Кнопка телефона — КАРМАН ДЖИНСОВ
	var pr := rect_tab_phone
	# Если телефон в кармане — сверху торчит его край
	if not phone_open:
		draw_rect(Rect2(pr.position.x + 5, pr.position.y - 5, 16, 10), Color(0.12, 0.13, 0.16))
		draw_rect(Rect2(pr.position.x + 7, pr.position.y - 3, 12, 6), Color(0.18, 0.65, 0.80, 0.85))
	# Основа джинсовой ткани
	draw_colored_polygon(PackedVector2Array([
		Vector2(pr.position.x, pr.position.y),
		Vector2(pr.end.x, pr.position.y + 3),
		Vector2(pr.end.x - 2, pr.end.y - 6),
		Vector2(pr.position.x + 12, pr.end.y),
		Vector2(pr.position.x, pr.end.y)
	]), Color(0.14, 0.24, 0.42))
	# Текстура денима (тонкие полосы)
	for i in range(4):
		var dx: float = pr.position.x + 4.0 + float(i) * 6.0
		draw_line(Vector2(dx, pr.position.y + 4), Vector2(dx - 1.0, pr.end.y - 3), Color(0.18, 0.30, 0.50, 0.55), 1.0)
	# Тёмный край входа в карман
	draw_line(Vector2(pr.position.x, pr.position.y + 1), Vector2(pr.end.x, pr.position.y + 4), Color(0.06, 0.10, 0.18), 2.5)
	# Оранжевая джинсовая строчка пунктиром
	var stitch_col := Color(0.90, 0.58, 0.20)
	for s in range(4):
		var sx: float = pr.position.x + 2.0 + float(s) * 6.0
		draw_line(Vector2(sx, pr.position.y + 6), Vector2(sx + 3.5, pr.position.y + 6.5), stitch_col, 1.0)
	for s in range(5):
		var sy: float = pr.position.y + 8.0 + float(s) * 6.5
		draw_line(Vector2(pr.end.x - 3.5, sy), Vector2(pr.end.x - 3.8, sy + 3.5), stitch_col, 1.0)
	# Медная заклёпка в углу кармана
	draw_circle(Vector2(pr.end.x - 5, pr.position.y + 7), 2.2, Color(0.76, 0.44, 0.20))
	draw_circle(Vector2(pr.end.x - 5.5, pr.position.y + 6.5), 0.9, Color(0.95, 0.72, 0.45))

	# 2. Кнопка бардачка — РУЧКА БАРДАЧКА
	var wr := rect_tab_wood
	# Пластиковая рамка панели бардачка
	draw_rect(wr, Color(0.12, 0.12, 0.15))
	draw_rect(wr, Color(0.24, 0.25, 0.30), false, 1.0)
	# Углублённая ниша под пальцы
	var cav := Rect2(wr.position.x + 4, wr.position.y + 6, wr.size.x - 8, wr.size.y - 12)
	draw_rect(cav, Color(0.04, 0.04, 0.05))
	# Металлическая ручка-защёлка (при открытом бардачке слегка оттянута)
	var pull_x: float = 2.0 if wood_box_open else 0.0
	var handle := Rect2(cav.position.x + 3 + pull_x, cav.position.y + 3, 12, cav.size.y - 6)
	draw_rect(handle, Color(0.42, 0.45, 0.50))
	draw_line(Vector2(handle.position.x, handle.position.y + 1), Vector2(handle.end.x, handle.position.y + 1), Color(0.75, 0.78, 0.84), 1.5)
	draw_line(Vector2(handle.end.x - 1, handle.position.y), Vector2(handle.end.x - 1, handle.end.y), Color(0.22, 0.24, 0.28), 1.5)
	# Личинка замка бардачка
	var lock_c := Vector2(handle.get_center().x, handle.get_center().y)
	draw_circle(lock_c, 2.5, Color(0.65, 0.68, 0.72))
	draw_line(lock_c + Vector2(0, -1.5), lock_c + Vector2(0, 1.5), Color(0.06, 0.06, 0.08), 1.0)

	if phone_open:
		_draw_realistic_smartphone()
	if wood_box_open:
		_draw_realistic_glovebox()

func _draw_realistic_glovebox() -> void:
	var font := ThemeDB.fallback_font
	var wr := rect_wood_panel
	draw_rect(Rect2(wr.position.x + 3, wr.position.y + 3, wr.size.x, wr.size.y), Color(0.0, 0.0, 0.0, 0.55))
	draw_rect(wr, Color(0.16, 0.16, 0.19))
	draw_rect(wr, Color(0.32, 0.33, 0.38), false, 1.5)

	var inner := Rect2(wr.position.x + 6, wr.position.y + 8, wr.size.x - 12, 68)
	draw_rect(inner, Color(0.05, 0.04, 0.04))
	draw_colored_polygon(PackedVector2Array([
		inner.position, Vector2(inner.end.x, inner.position.y),
		Vector2(inner.end.x - 8, inner.position.y + 10), Vector2(inner.position.x + 8, inner.position.y + 10)
	]), Color(0.10, 0.10, 0.12))
	draw_colored_polygon(PackedVector2Array([
		inner.position, Vector2(inner.position.x + 8, inner.position.y + 10),
		Vector2(inner.position.x + 8, inner.end.y - 4), Vector2(inner.position.x, inner.end.y)
	]), Color(0.09, 0.09, 0.11))
	draw_colored_polygon(PackedVector2Array([
		Vector2(inner.end.x, inner.position.y), Vector2(inner.end.x - 8, inner.position.y + 10),
		Vector2(inner.end.x - 8, inner.end.y - 4), Vector2(inner.end.x, inner.end.y)
	]), Color(0.08, 0.08, 0.10))

	draw_rect(Rect2(inner.get_center().x - 8, inner.position.y + 2, 16, 4), Color(1.0, 0.90, 0.55))
	draw_circle(Vector2(inner.get_center().x, inner.position.y + 8), 24.0, Color(1.0, 0.85, 0.45, 0.08))

	_draw_log(Vector2(inner.get_center().x - 10, inner.position.y + 26), -0.04)
	_draw_log(Vector2(inner.get_center().x + 8, inner.position.y + 42), 0.05)
	_draw_log(Vector2(inner.get_center().x - 4, inner.position.y + 58), -0.02)

	var lid_top: float = inner.end.y
	draw_colored_polygon(PackedVector2Array([
		Vector2(wr.position.x + 4, lid_top), Vector2(wr.end.x - 4, lid_top),
		Vector2(wr.end.x + 4, wr.end.y), Vector2(wr.position.x - 4, wr.end.y)
	]), Color(0.13, 0.13, 0.16))
	draw_line(Vector2(wr.position.x + 4, lid_top), Vector2(wr.end.x - 4, lid_top), Color(0.32, 0.34, 0.39), 2.0)
	draw_line(Vector2(inner.position.x + 4, inner.end.y - 16), Vector2(wr.position.x + 6, wr.end.y - 12), Color(0.50, 0.52, 0.56), 2.0)
	draw_line(Vector2(inner.end.x - 4, inner.end.y - 16), Vector2(wr.end.x - 6, wr.end.y - 12), Color(0.50, 0.52, 0.56), 2.0)
	draw_rect(Rect2(wr.get_center().x - 14, wr.end.y - 12, 28, 7), Color(0.06, 0.06, 0.08))
	draw_rect(Rect2(wr.get_center().x - 10, wr.end.y - 10, 20, 3), Color(0.45, 0.47, 0.52))
	draw_string(font, Vector2(wr.position.x + 18, lid_top + 13), "ТАЩИ В ПЕЧЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.95, 0.78, 0.35))

func _draw_realistic_smartphone() -> void:
	var font := ThemeDB.fallback_font
	var pr := rect_phone_panel
	draw_rect(Rect2(pr.position.x + 3, pr.position.y + 4, pr.size.x, pr.size.y), Color(0.0, 0.0, 0.0, 0.55))
	draw_rect(Rect2(pr.end.x, pr.position.y + 36, 2.5, 18), Color(0.42, 0.45, 0.50))
	draw_rect(Rect2(pr.position.x - 2.5, pr.position.y + 28, 2.5, 12), Color(0.42, 0.45, 0.50))
	draw_rect(Rect2(pr.position.x - 2.5, pr.position.y + 44, 2.5, 12), Color(0.42, 0.45, 0.50))
	draw_rect(pr, Color(0.28, 0.30, 0.35))
	draw_rect(Rect2(pr.position.x + 2, pr.position.y + 2, pr.size.x - 4, pr.size.y - 4), Color(0.03, 0.03, 0.04))

	var scr := Rect2(pr.position.x + 5, pr.position.y + 6, pr.size.x - 10, pr.size.y - 12)
	draw_rect(scr, Color(0.05, 0.05, 0.08))
	_draw_tiktok_video(scr)

	draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 14, scr.position.y + 2, 28, 6), Color(0.02, 0.02, 0.03))
	draw_circle(Vector2(scr.position.x + scr.size.x * 0.5 + 8, scr.position.y + 5), 1.6, Color(0.12, 0.16, 0.28))
	draw_string(font, Vector2(scr.position.x + 4, scr.position.y + 9), "03:14", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color.WHITE)
	draw_rect(Rect2(scr.end.x - 14, scr.position.y + 3, 10, 5), Color.WHITE, false, 1.0)
	draw_rect(Rect2(scr.end.x - 13, scr.position.y + 4, 7, 3), Color(0.3, 0.95, 0.45))

	var ix: float = scr.end.x - 13.0
	var iy: float = scr.position.y + 84.0
	draw_circle(Vector2(ix, iy), 7.0, Color.WHITE)
	draw_circle(Vector2(ix, iy), 5.8, Color(0.95, 0.45, 0.25))
	var hy: float = iy + 20.0
	draw_circle(Vector2(ix - 2.5, hy - 1.5), 3.0, Color(0.98, 0.16, 0.34))
	draw_circle(Vector2(ix + 2.5, hy - 1.5), 3.0, Color(0.98, 0.16, 0.34))
	draw_colored_polygon(PackedVector2Array([Vector2(ix - 5.5, hy), Vector2(ix + 5.5, hy), Vector2(ix, hy + 6.0)]), Color(0.98, 0.16, 0.34))
	draw_string(font, Vector2(ix - 8, hy + 13), "1.4M", HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color.WHITE)
	var cy: float = hy + 24.0
	draw_circle(Vector2(ix, cy), 4.8, Color.WHITE)
	draw_string(font, Vector2(ix - 6, cy + 11), "12K", HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color.WHITE)
	var vy: float = scr.end.y - 24.0
	draw_circle(Vector2(ix, vy), 6.5, Color(0.12, 0.12, 0.14))
	draw_circle(Vector2(ix, vy), 2.5, Color(0.95, 0.78, 0.25))
	var va: float = tiktok_anim * 5.0
	draw_line(Vector2(ix, vy), Vector2(ix + cos(va) * 5.0, vy + sin(va) * 5.0), Color(0.4, 0.42, 0.48), 1.0)

	var authors: Array[String] = ["@cat_disco", "@phonk_drift", "@chef_rage", "@sub_runner", "@sigma_gym"]
	var descs: Array[String] = ["танцует жёстко", "дал боком 200", "горит суп!!", "рекорд 99999", "жим 300 кг"]
	draw_string(font, Vector2(scr.position.x + 4, scr.end.y - 26), authors[tiktok_index], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
	draw_string(font, Vector2(scr.position.x + 4, scr.end.y - 17), descs[tiktok_index], HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.85, 0.88, 0.92))

	draw_rect(Rect2(scr.position.x, scr.end.y - 13, scr.size.x, 13), Color(0.03, 0.03, 0.05))
	draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 8, scr.end.y - 11, 16, 8), Color(0.2, 0.92, 0.95))
	draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 6, scr.end.y - 11, 14, 8), Color(0.98, 0.18, 0.42))
	draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 7, scr.end.y - 11, 14, 8), Color.WHITE)
	draw_string(font, Vector2(scr.position.x + scr.size.x * 0.5 - 3, scr.end.y - 4), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.BLACK)
	draw_line(Vector2(scr.position.x + 32, scr.end.y - 1), Vector2(scr.end.x - 32, scr.end.y - 1), Color(0.8, 0.8, 0.85), 1.5)

func _draw_tiktok_video(scr: Rect2) -> void:
	var c := scr.get_center()
	var t: float = tiktok_anim
	match tiktok_index:
		0:
			draw_rect(scr, Color(0.10, 0.04, 0.18))
			var beam_x: float = scr.position.x + 54.0 + sin(t * 4.0) * 35.0
			draw_colored_polygon(PackedVector2Array([Vector2(scr.position.x + 15, scr.position.y), Vector2(beam_x - 22, scr.end.y - 25), Vector2(beam_x + 22, scr.end.y - 25)]), Color(0.95, 0.2, 0.7, 0.25))
			draw_colored_polygon(PackedVector2Array([Vector2(scr.end.x - 15, scr.position.y), Vector2(scr.end.x - beam_x + 30, scr.end.y - 25), Vector2(scr.end.x - beam_x + 70, scr.end.y - 25)]), Color(0.2, 0.85, 1.0, 0.22))
			for gx in range(5):
				var col := Color(0.85, 0.2, 0.6) if (gx + int(t * 4.0)) % 2 == 0 else Color(0.2, 0.8, 0.9)
				draw_rect(Rect2(scr.position.x + gx * 21.5, scr.end.y - 46, 21.0, 14), col)
			var bob: float = absf(sin(t * 9.0)) * 9.0
			var sway: float = sin(t * 4.5) * 6.0
			var cat := Vector2(c.x - 6.0 + sway, c.y + 8.0 - bob)
			draw_line(cat + Vector2(10, 12), cat + Vector2(22, 4 + sin(t * 10.0) * 6.0), Color(0.95, 0.62, 0.22), 3.0)
			draw_rect(Rect2(cat.x - 10, cat.y - 2, 20, 22), Color(0.95, 0.62, 0.22))
			draw_rect(Rect2(cat.x - 6, cat.y + 2, 12, 14), Color(0.98, 0.94, 0.85))
			draw_circle(cat + Vector2(0, -10), 11.0, Color(0.95, 0.62, 0.22))
			draw_colored_polygon(PackedVector2Array([cat + Vector2(-10, -16), cat + Vector2(-12, -26), cat + Vector2(-3, -19)]), Color(0.95, 0.62, 0.22))
			draw_colored_polygon(PackedVector2Array([cat + Vector2(10, -16), cat + Vector2(12, -26), cat + Vector2(3, -19)]), Color(0.95, 0.62, 0.22))
			draw_rect(Rect2(cat.x - 9, cat.y - 13, 18, 5), Color.BLACK)
			draw_rect(Rect2(cat.x - 7, cat.y - 12, 5, 2), Color.WHITE)
			draw_rect(Rect2(cat.x + 2, cat.y - 12, 5, 2), Color.WHITE)
			var paw_y: float = sin(t * 9.0) * 6.0
			draw_line(cat + Vector2(-10, 4), cat + Vector2(-20, -2 + paw_y), Color(0.95, 0.62, 0.22), 4.0)
			draw_line(cat + Vector2(10, 4), cat + Vector2(20, -2 - paw_y), Color(0.95, 0.62, 0.22), 4.0)
		1:
			draw_rect(scr, Color(0.06, 0.04, 0.14))
			draw_circle(Vector2(c.x, scr.position.y + 42), 20.0, Color(0.95, 0.25, 0.55))
			draw_rect(Rect2(scr.position.x, scr.position.y + 62, scr.size.x, scr.size.y - 75), Color(0.09, 0.09, 0.12))
			for i in range(6):
				var ry: float = scr.position.y + 64.0 + fmod(float(i) * 20.0 + t * 90.0, 110.0)
				draw_rect(Rect2(c.x - 2, ry, 4, 10), Color(0.95, 0.78, 0.2))
			var drift_x: float = c.x - 6.0 + sin(t * 3.5) * 14.0
			var drift_y: float = c.y + 22.0
			draw_circle(Vector2(drift_x - 12, drift_y + 16), 8.0 + sin(t * 14.0) * 2.0, Color(0.85, 0.88, 0.95, 0.45))
			draw_circle(Vector2(drift_x + 4, drift_y + 18), 7.0, Color(0.85, 0.88, 0.95, 0.35))
			draw_set_transform(Vector2(drift_x, drift_y), 0.38 * cos(t * 3.5), Vector2.ONE)
			draw_rect(Rect2(-14, -22, 28, 44), Color(0.92, 0.14, 0.24))
			draw_rect(Rect2(-11, -10, 22, 16), Color(0.08, 0.12, 0.20))
			draw_rect(Rect2(-14, 18, 28, 4), Color(0.1, 0.1, 0.12))
			draw_rect(Rect2(-12, 19, 7, 3), Color(1.0, 0.1, 0.1))
			draw_rect(Rect2(5, 19, 7, 3), Color(1.0, 0.1, 0.1))
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		2:
			draw_rect(scr, Color(0.20, 0.12, 0.08))
			draw_rect(Rect2(scr.position.x, c.y + 26, scr.size.x, 60), Color(0.32, 0.28, 0.26))
			draw_rect(Rect2(c.x - 24, c.y + 10, 34, 18), Color(0.65, 0.68, 0.74))
			var fh: float = 24.0 + sin(t * 18.0) * 10.0
			draw_colored_polygon(PackedVector2Array([Vector2(c.x - 22, c.y + 10), Vector2(c.x - 7, c.y + 10 - fh), Vector2(c.x + 8, c.y + 10)]), Color(0.98, 0.38, 0.08))
			draw_colored_polygon(PackedVector2Array([Vector2(c.x - 16, c.y + 10), Vector2(c.x - 7, c.y + 10 - fh * 0.6), Vector2(c.x + 2, c.y + 10)]), Color(1.0, 0.85, 0.2))
			var sh: float = sin(t * 28.0) * 2.5
			var chef := Vector2(c.x + 8 + sh, c.y - 16)
			draw_rect(Rect2(chef.x - 12, chef.y + 8, 24, 34), Color.WHITE)
			draw_circle(chef, 11.0, Color(0.95, 0.72, 0.58))
			draw_rect(Rect2(chef.x - 10, chef.y - 24, 20, 15), Color.WHITE)
			draw_circle(chef + Vector2(-7, -24), 6.0, Color.WHITE)
			draw_circle(chef + Vector2(7, -24), 6.0, Color.WHITE)
			draw_rect(Rect2(chef.x - 5, chef.y + 2, 10, 5), Color(0.45, 0.08, 0.08))
		3:
			draw_rect(scr, Color(0.28, 0.58, 0.88))
			draw_rect(Rect2(scr.position.x, scr.position.y + 44, scr.size.x, scr.size.y - 56), Color(0.32, 0.30, 0.28))
			for lx: float in [-26.0, 0.0, 26.0]:
				draw_line(Vector2(c.x + lx * 0.25, scr.position.y + 44), Vector2(c.x + lx * 1.4, scr.end.y - 16), Color(0.65, 0.68, 0.72), 2.0)
			var tz: float = fmod(t * 0.85, 1.0)
			var ty: float = lerpf(scr.position.y + 48.0, scr.end.y - 38.0, tz * tz)
			var tw: float = lerpf(8.0, 34.0, tz * tz)
			draw_rect(Rect2(c.x - 18.0 - tw * 0.5, ty - tw, tw, tw * 1.1), Color(0.85, 0.18, 0.16))
			draw_rect(Rect2(c.x - 18.0 - tw * 0.35, ty - tw * 0.8, tw * 0.7, tw * 0.35), Color(0.1, 0.15, 0.25))
			for ci in range(3):
				var cz: float = fmod(t * 0.85 + float(ci) * 0.28, 1.0)
				var cy: float = lerpf(scr.position.y + 48.0, scr.end.y - 24.0, cz * cz)
				draw_circle(Vector2(c.x + 14.0 * cz, cy), 3.0 + cz * 3.0, Color(1.0, 0.84, 0.15))
			var jump: float = absf(sin(t * 6.5)) * 16.0
			draw_rect(Rect2(c.x + 8, scr.end.y - 44 - jump, 12, 18), Color(0.2, 0.82, 0.38))
			draw_circle(Vector2(c.x + 14, scr.end.y - 49 - jump), 5.0, Color(0.95, 0.78, 0.6))
		_:
			draw_rect(scr, Color(0.10, 0.10, 0.14))
			draw_circle(c + Vector2(-4, -4), 32.0 + sin(t * 10.0) * 6.0, Color(0.95, 0.75, 0.15, 0.22))
			var gy := c + Vector2(-6, 12)
			draw_rect(Rect2(gy.x - 16, gy.y - 16, 32, 34), Color(0.85, 0.62, 0.48))
			draw_circle(gy + Vector2(0, -26), 10.0, Color(0.88, 0.65, 0.50))
			draw_rect(Rect2(gy.x - 8, gy.y - 29, 16, 4), Color.BLACK)
			var lift: float = sin(t * 5.0) * 16.0
			var by: float = gy.y - 14.0 - lift
			draw_line(Vector2(gy.x - 36, by), Vector2(gy.x + 36, by), Color(0.75, 0.78, 0.84), 3.0)
			draw_rect(Rect2(gy.x - 38, by - 12, 8, 24), Color(0.15, 0.15, 0.18))
			draw_rect(Rect2(gy.x + 30, by - 12, 8, 24), Color(0.15, 0.15, 0.18))

func _draw_log(pos: Vector2, rot: float) -> void:
	draw_set_transform(pos, rot, Vector2.ONE)
	draw_rect(Rect2(-24, -7, 48, 14), Color(0.44, 0.26, 0.12))
	draw_line(Vector2(-22, -2), Vector2(22, -2), Color(0.30, 0.16, 0.07), 2.0)
	draw_line(Vector2(-22, 3), Vector2(22, 3), Color(0.30, 0.16, 0.07), 1.5)
	draw_circle(Vector2(24, 0), 7.0, Color(0.76, 0.58, 0.36))
	draw_circle(Vector2(24, 0), 3.5, Color(0.58, 0.40, 0.20))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_bottle(pos: Vector2, scale_f: float, rot: float, fill: float) -> void:
	draw_set_transform(pos, rot, Vector2(scale_f, scale_f))
	draw_rect(Rect2(-7, -8, 14, 32), Color(0.10, 0.38, 0.16))
	draw_colored_polygon(PackedVector2Array([Vector2(-7, -8), Vector2(-3.5, -16), Vector2(3.5, -16), Vector2(7, -8)]), Color(0.11, 0.42, 0.18))
	draw_rect(Rect2(-3.5, -24, 7, 9), Color(0.12, 0.44, 0.19))
	if fill > 0.05:
		var lh: float = 24.0 * fill
		draw_rect(Rect2(-5.5, 22 - lh, 11, lh), Color(0.55, 0.35, 0.06, 0.55))
	draw_rect(Rect2(-4, -27, 8, 3.5), Color(0.92, 0.76, 0.22))
	draw_rect(Rect2(-6.5, -2, 13, 15), Color(0.95, 0.91, 0.78))
	draw_rect(Rect2(-6.5, -2, 13, 2.5), Color(0.78, 0.16, 0.14))
	draw_rect(Rect2(-6.5, 10.5, 13, 2.5), Color(0.78, 0.16, 0.14))
	draw_string(ThemeDB.fallback_font, Vector2(-5.5, 7.5), "ПИВ", HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color(0.12, 0.10, 0.08))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_realistic_arm(target_hand: Vector2) -> void:
	var shoulder := Vector2(355, 295)
	var elbow := shoulder.lerp(target_hand, 0.48) + Vector2(24, 22)
	draw_line(shoulder, elbow, Color(0.14, 0.18, 0.25), 20.0)
	draw_line(elbow, target_hand + Vector2(10, 8), Color(0.18, 0.22, 0.30), 15.0)
	draw_circle(target_hand + Vector2(10, 8), 7.5, Color(0.10, 0.12, 0.16))
	var dir := (target_hand - elbow).normalized()
	var perp := Vector2(-dir.y, dir.x)
	draw_circle(target_hand, 8.5, Color(0.86, 0.67, 0.53))
	draw_circle(target_hand - dir * 2.0, 6.5, Color(0.90, 0.72, 0.58))
	draw_line(target_hand + perp * 5.0, target_hand + dir * 7.0 + perp * 7.0, Color(0.84, 0.64, 0.50), 4.0)
	for i in range(4):
		var off: float = -5.0 + float(i) * 3.2
		var f_start := target_hand + perp * off
		var f_end := f_start + dir * (9.5 - absf(float(i) - 1.5) * 1.2)
		draw_line(f_start, f_end, Color(0.82, 0.62, 0.48), 3.0)

func _draw_big_mouth_cigarette() -> void:
	if cig_falling:
		_draw_small_cig(cig_fall_pos, cig_fall_rot)
	if not cig_in_mouth:
		return
	var base := Vector2(226, 274)
	# Фильтр остаётся на месте, а белая часть укорачивается по cig_length!
	var full_tip := Vector2(214, 204)
	var mid := base.lerp(full_tip, 0.36)
	var tip := mid.lerp(full_tip, clampf(cig_length, 0.04, 1.0))
	var dir := (full_tip - base).normalized()
	var perp := Vector2(-dir.y, dir.x)

	draw_colored_polygon(PackedVector2Array([base - perp * 11.0, base + perp * 11.0, mid + perp * 8.5, mid - perp * 8.5]), Color(0.86, 0.56, 0.20))
	var ash_start := mid.lerp(tip, 0.82)
	draw_colored_polygon(PackedVector2Array([mid - perp * 8.5, mid + perp * 8.5, ash_start + perp * 6.5, ash_start - perp * 6.5]), Color(0.95, 0.94, 0.91))
	draw_colored_polygon(PackedVector2Array([ash_start - perp * 6.5, ash_start + perp * 6.5, tip + perp * 5.5, tip - perp * 5.5]), Color(0.32, 0.30, 0.30))
	draw_circle(tip, 5.5, Color(1.0, 0.35, 0.08, 0.85))
	draw_circle(tip, 9.0, Color(1.0, 0.45, 0.1, 0.25))
	draw_string(ThemeDB.fallback_font, Vector2(182, 196), "УБЕРИ ПАЛЬЦЕМ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.88, 0.35))

func _draw_small_cig(pos: Vector2, rot: float) -> void:
	var paper_len: float = 19.0 * clampf(cig_length, 0.05, 1.0)
	draw_set_transform(pos, rot, Vector2.ONE)
	draw_rect(Rect2(0, -2.5, 11, 5), Color(0.86, 0.58, 0.22))
	draw_rect(Rect2(11, -2.5, paper_len, 5), Color(0.95, 0.94, 0.92))
	draw_rect(Rect2(11 + paper_len, -2.5, 4, 5), Color(0.98, 0.35, 0.10))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

func _draw_smoke_and_hand() -> void:
	for sp: Dictionary in smoke_particles:
		var a: float = clampf(float(sp["life"]) * 0.18, 0.0, 0.22)
		draw_circle(Vector2(float(sp["x"]), float(sp["y"])), float(sp["r"]), Color(0.86, 0.88, 0.92, a))

	if dragging_wood:
		_draw_log(wood_drag_pos, -0.25)
		_draw_realistic_arm(wood_drag_pos)
		return

	if wipe_touch_id != -2 and rect_windshield.has_point(wipe_pos):
		# Рука протирает запотевшее лобовое стекло
		_draw_realistic_arm(wipe_pos)
		return

	if beer_reload_touch_id != -2 and bottles_left <= 0:
		_draw_realistic_arm(Vector2(396, 224))
		return

	if hand_mode == "IDLE":
		return

	var font := ThemeDB.fallback_font
	match hand_mode:
		"BEER_DRINK":
			var t: float = hand_t
			if t < 0.28:
				var k: float = t / 0.28
				var p := Vector2(390, 218).lerp(Vector2(242, 178), k)
				_draw_bottle(p, lerpf(1.0, 2.2, k), lerpf(0.0, -0.4, k), 1.0)
				_draw_realistic_arm(p + Vector2(6, 10))
			elif t < 0.78:
				var k: float = (t - 0.28) / 0.50
				var p := Vector2(242, 178 + sin(k * PI * 6.0) * 4.0)
				_draw_bottle(p, 2.25, lerpf(-0.4, -1.85, minf(1.0, k * 2.2)), maxf(0.0, 1.0 - k))
				_draw_realistic_arm(p + Vector2(10, 14))
			else:
				var k: float = (t - 0.78) / 0.47
				var bp := Vector2(242, 172).lerp(Vector2(470, 128), k) + Vector2(0, -sin(k * PI) * 42.0)
				_draw_bottle(bp, lerpf(2.0, 0.35, k), -1.85 + k * 11.0, 0.0)
				_draw_realistic_arm(Vector2(242, 178).lerp(Vector2(392, 145), minf(1.0, k * 1.8)))
		"CIG_GRAB":
			var k: float = minf(1.0, hand_t / 0.42)
			var p := Vector2(294, 28).lerp(Vector2(224, 212), k)
			_draw_small_cig(p + Vector2(-8, -2), -0.2)
			_draw_realistic_arm(p)
		"CIG_PULL_OUT":
			var k: float = minf(1.0, hand_t / 0.26)
			var p := Vector2(222, 210).lerp(Vector2(296, 194), k)
			_draw_small_cig(p + Vector2(-6, -4), -0.35)
			_draw_realistic_arm(p)
		"CIG_HELD_OUT":
			var p := Vector2(296, 194)
			_draw_small_cig(p + Vector2(-6, -4), -0.35)
			_draw_realistic_arm(p)
			draw_string(font, Vector2(268, 174), "В РОТ (%d/3)" % cig_puffs_done, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.75, 0.95, 0.8))
		"CIG_PUT_BACK":
			var k: float = minf(1.0, hand_t / 0.25)
			var p := Vector2(296, 194).lerp(Vector2(222, 210), k)
			_draw_small_cig(p + Vector2(-6, -4), lerpf(-0.35, 0.15, k))
			_draw_realistic_arm(p)
		"CIG_FLICK":
			var k: float = minf(1.0, hand_t / 0.35)
			_draw_small_cig(Vector2(296, 194).lerp(Vector2(472, 128), k), k * 9.0)
			_draw_realistic_arm(Vector2(345, 168))

func _draw_screen_effects_and_hud() -> void:
	var font := ThemeDB.fallback_font

	if bac < 68.0:
		var yellow_a: float = clampf((68.0 - bac) / 68.0, 0.0, 1.0) * 0.50
		draw_rect(Rect2(0, 0, W, H), Color(0.95, 0.82, 0.10, yellow_a))

	if eye_moisture < 60.0:
		var k: float = clampf((60.0 - eye_moisture) / 60.0, 0.0, 1.0)
		draw_rect(Rect2(0, 0, W, H), Color(0.85, 0.05, 0.05, k * 0.42))
		var vein_col := Color(0.75, 0.02, 0.04, k * 0.85)
		var corners: Array[Vector2] = [Vector2(0, 0), Vector2(W, 0), Vector2(0, H), Vector2(W, H), Vector2(W * 0.5, 0), Vector2(0, H * 0.5), Vector2(W, H * 0.5)]
		for idx in range(corners.size()):
			var start := corners[idx]
			var to_c := (Vector2(W * 0.5, H * 0.5) - start).normalized()
			var p1 := start + to_c * (32.0 + 75.0 * k)
			var mid := start.lerp(p1, 0.5) + Vector2(-to_c.y, to_c.x) * (12.0 if idx % 2 == 0 else -12.0)
			draw_line(start, mid, vein_col, 2.0)
			draw_line(mid, p1, vein_col, 1.4)
			draw_line(mid, mid + (to_c + Vector2(-to_c.y, to_c.x) * 0.7) * (28.0 * k), vein_col, 1.0)
			draw_line(mid, mid + (to_c - Vector2(-to_c.y, to_c.x) * 0.7) * (22.0 * k), vein_col, 1.0)

	if warmth < 85.0:
		var fk: float = clampf((85.0 - warmth) / 85.0, 0.0, 1.0)
		var ice_col := Color(0.72, 0.92, 1.0, fk * 0.65)
		var ice_edge := Color(0.92, 0.98, 1.0, fk * 0.85)
		for i in range(16):
			var ix: float = i * 32.0
			var len_top: float = (14.0 + float((i * 17) % 24)) * fk
			draw_colored_polygon(PackedVector2Array([Vector2(ix, 0), Vector2(ix + 32, 0), Vector2(ix + 16, len_top)]), ice_col)
			draw_line(Vector2(ix + 16, 0), Vector2(ix + 16, len_top), ice_edge, 1.0)
			var len_bot: float = (12.0 + float((i * 13) % 20)) * fk
			draw_colored_polygon(PackedVector2Array([Vector2(ix, H), Vector2(ix + 32, H), Vector2(ix + 16, H - len_bot)]), ice_col)
		for j in range(9):
			var iy: float = j * 32.0
			var len_side: float = (14.0 + float((j * 19) % 26)) * fk
			draw_colored_polygon(PackedVector2Array([Vector2(0, iy), Vector2(0, iy + 32), Vector2(len_side, iy + 16)]), ice_col)
			draw_colored_polygon(PackedVector2Array([Vector2(W, iy), Vector2(W, iy + 32), Vector2(W - len_side, iy + 16)]), ice_col)

	if blink_anim > 0.0:
		var bk: float = sin((blink_anim / 0.22) * PI)
		var bh: float = (H * 0.55) * bk
		draw_rect(Rect2(0, 0, W, bh), Color.BLACK)
		draw_rect(Rect2(0, H - bh, W, bh), Color.BLACK)

	# Плашка смены биома каждые 500 м
	if biome_banner_timer > 0.0:
		var ba: float = minf(1.0, biome_banner_timer)
		draw_rect(Rect2(158, 92, 164, 16), Color(0.04, 0.05, 0.09, 0.82 * ba))
		draw_string(font, Vector2(168, 103), "%s // %d М" % [BIOME_NAMES[current_biome], int(distance)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.98, 0.85, 0.35, ba))

	var hc := Vector2(22, 22)
	var hs: float = heart_beat_scale
	var hcol := Color(0.95, 0.15, 0.2) if bpm >= 100.0 else Color(0.55, 0.1, 0.2)
	draw_set_transform(hc, 0.0, Vector2(hs, hs))
	draw_circle(Vector2(-4, -3), 5.0, hcol)
	draw_circle(Vector2(4, -3), 5.0, hcol)
	draw_colored_polygon(PackedVector2Array([Vector2(-9, -1), Vector2(9, -1), Vector2(0, 10)]), hcol)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	draw_string(font, Vector2(36, 26), "%d" % int(bpm), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE if bpm >= 100.0 else Color(1.0, 0.25, 0.2))

	draw_rect(Rect2(72, 10, 74, 22), Color(0.05, 0.05, 0.09, 0.82))
	draw_string(font, Vector2(76, 19), "ДОФАМИН", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.4, 0.95, 0.95))
	var dop_col := Color(0.95, 0.2, 0.4) if dopamine < 25.0 else Color(0.25, 0.88, 0.95)
	draw_rect(Rect2(76, 22, 66.0 * (dopamine / 100.0), 6), dop_col)

	_draw_fancy_button(rect_menu_btn, "МЕНЮ", Color(0.18, 0.21, 0.30), 8, false)

# --- ЭКРАН ПРОИГРЫША (без лица у сердца и без руки) ---
func _draw_game_over() -> void:
	var font := ThemeDB.fallback_font
	draw_rect(Rect2(0, 0, W, H), Color(0.03, 0.02, 0.05, 0.86))

	draw_string(font, Vector2(142, 46), "ПРИЕХАЛИ...", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.98, 0.26, 0.24))
	draw_string(font, Vector2(118, 72), game_over_reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.96, 0.88, 0.55))
	draw_string(font, Vector2(162, 92), "ПРОЕХАЛ: %d М" % int(distance), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.75, 0.82, 0.92))

	draw_rect(Rect2(44, 212, 186, 12), Color(0.10, 0.09, 0.12))
	_draw_bottle(Vector2(66, 206), 1.05, -1.42, 0.15)
	_draw_bottle(Vector2(98, 198), 0.95, 0.12, 0.45)
	_draw_bottle(Vector2(182, 214), 1.05, 1.38, 0.05)
	draw_circle(Vector2(48, 216), 8.0, Color(0.85, 0.62, 0.12, 0.55))
	draw_circle(Vector2(55, 217), 5.0, Color(0.85, 0.62, 0.12, 0.55))

	# Пьяное развалившееся сердце (без лица и без руки)
	var hc := Vector2(132, 180 + sin(wobble_t * 2.6) * 2.5)
	draw_set_transform(hc, -0.32 + sin(wobble_t * 1.8) * 0.06, Vector2(1.15, 0.95))
	var hcol := Color(0.88, 0.14, 0.22)
	draw_circle(Vector2(-15, -10), 17.0, hcol)
	draw_circle(Vector2(15, -10), 17.0, hcol)
	draw_colored_polygon(PackedVector2Array([Vector2(-31, -4), Vector2(31, -4), Vector2(0, 32)]), hcol)
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for i in range(3):
		var by: float = 138.0 - fmod(wobble_t * 16.0 + float(i) * 14.0, 34.0)
		var bx: float = 118.0 + float(i) * 12.0 + sin(wobble_t * 4.0 + float(i)) * 4.0
		draw_circle(Vector2(bx, by), 2.5 + float(i % 2), Color(0.95, 0.85, 0.35, 0.65))

	_draw_fancy_button(rect_retry, "ЕЩЁ РАЗ", Color(0.18, 0.58, 0.28), 13, true)
	_draw_fancy_button(rect_menu_over, "В МЕНЮ", Color(0.24, 0.27, 0.36), 12, false)

func _draw_fancy_button(r: Rect2, label: String, col: Color, font_size: int, highlight: bool = false) -> void:
	var font := ThemeDB.fallback_font
	# Тень под кнопкой
	draw_rect(Rect2(r.position.x + 1, r.position.y + 4, r.size.x, r.size.y), Color(0.0, 0.0, 0.0, 0.65))
	# Нижняя 3D-фаска
	draw_rect(Rect2(r.position.x, r.position.y + 3, r.size.x, r.size.y), col.darkened(0.45))
	# Основа кнопки
	draw_rect(r, col)
	# Верхний глянцевый блик
	draw_rect(Rect2(r.position.x + 2, r.position.y + 1, r.size.x - 4, r.size.y * 0.38), Color(1.0, 1.0, 1.0, 0.12))
	draw_line(Vector2(r.position.x + 1, r.position.y + 1), Vector2(r.end.x - 1, r.position.y + 1), col.lightened(0.42), 1.5)
	# Рамка (подсвеченная или металлическая)
	var border_col := Color(0.98, 0.84, 0.28, 0.75 + 0.25 * sin(wobble_t * 7.0)) if highlight else col.lightened(0.22)
	draw_rect(r, border_col, false, 1.5)
	# Текст по центру с тенью
	var txt_w: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var tx: float = r.position.x + (r.size.x - txt_w) * 0.5
	var ty: float = r.position.y + r.size.y * 0.5 + float(font_size) * 0.35
	draw_string(font, Vector2(tx + 1, ty + 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.0, 0.0, 0.0, 0.75))
	draw_string(font, Vector2(tx, ty), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
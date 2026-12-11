extends Node2D

const WorldRenderer := preload("res://scripts/game/world_renderer.gd")
const CockpitRenderer := preload("res://scripts/game/cockpit_renderer.gd")
const UIPanelsRenderer := preload("res://scripts/game/ui_panels_renderer.gd")

const W := 480.0
const H := 270.0
const TOP_THIRD_Y := 90.0
const DASH_TOP_Y := 180.0
const HORIZON_Y := 122.0
const ROAD_BOTTOM_Y := 182.0

const GEAR_MAX: Array[float] = [0.0, 52.0, 96.0, 142.0, 188.0, 238.0]
const GEAR_MIN: Array[float] = [0.0, 0.0, 32.0, 72.0, 114.0, 158.0]

# Машина и двигатель (8 полос: -3.5..-0.5 встречка | 0.5..3.5 попутка)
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
var looking_back: bool = false
var cough_death_timer: float = 0.0
var cough_snd_cd: float = 0.0

# Биомы каждые 500 м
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

# Топливо, верёвочка, шуфлядка и перетаскиваемая канистра
var fuel: float = 92.0
var fuel_drawer_open: bool = false
var hatch_anim: float = 0.0 # 0.0 педали -> 1.0 лючок
var holding_canister: bool = false
var dragging_canister: bool = false
var canister_touch_id: int = -2
var canister_pos := Vector2(342, 212)
var canister_tilted: bool = false
var pouring_fuel: bool = false
var stream_origin := Vector2.ZERO
var stream_hit := Vector2.ZERO
var pour_snd_cd: float = 0.0
var cord_touch_id: int = -2
var cord_start_x: float = 0.0
var cord_pull: float = 0.0

# Полиция и дробовик на заднем сиденье
var police_active: bool = false
var police_next_timer: float = 20.0
var police_dist: float = 0.0
var police_siren_cd: float = 0.0
var police_explosion_t: float = 0.0
var police_explosion_pos := Vector2(240, 122)

var shotgun_ammo: int = 0 # Макс 2 патрона, изначально пуст!
var shotgun_can_reload: bool = true # Перезарядка открывается только когда отстрелял всё до 0
var shotgun_racked: bool = false # Нужно обязательно передёрнуть после зарядки
var shotgun_rack_anim: float = 0.0
var shotgun_spent_pending: int = 0
var spent_shells: Array[Dictionary] = []
var holding_shotgun: bool = false
var shotgun_recoil: float = 0.0
var shotgun_flash: float = 0.0
var shotgun_aim_pos := Vector2(240, 120)
var shotgun_empty_msg_t: float = 0.0
var shotgun_msg: String = ""

# Печь на дровах
var stove_fuel: float = 82.0
var warmth: float = 100.0
var stove_smoke_timer: float = 0.4

# Запотевание строго внутри трапеции лобового стекла
const FOG_W := 88
const FOG_H := 23
var rect_windshield := Rect2(64, 90, 352, 90)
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

# Радио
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
var cig_length: float = 1.0
var cig_falling: bool = false
var cig_fall_pos := Vector2.ZERO
var cig_fall_vel := Vector2.ZERO
var cig_fall_rot: float = 0.0

var bottles_left: int = 8
var beer_reload_touch_id: int = -2
var beer_reload_progress: float = 0.0
const BEER_RELOAD_TIME := 1.2
var brick_on_gas: bool = false

var rect_rear_window := Rect2(72, 48, 336, 98)
var rect_shotgun_seat := Rect2(102, 198, 138, 42)
var rect_ammo_box := Rect2(318, 196, 68, 46)
var rect_put_shotgun_down := Rect2(12, 232, 92, 26)
var rect_menu_btn := Rect2(428, 6, 46, 16)
var rect_look_front_btn := Rect2(192, 10, 96, 22)
var rect_rearview := Rect2(194, 46, 92, 34)
var rect_cig_pack := Rect2(278, 14, 34, 28)
var rect_dice := Rect2(318, 16, 26, 26)
var rect_brick_top := Rect2(350, 16, 44, 24)

var rect_tab_phone := Rect2(0, 88, 28, 44)
var rect_tab_wood := Rect2(0, 138, 28, 40)
var rect_phone_panel := Rect2(28, 56, 118, 202)
var rect_wood_panel := Rect2(28, 56, 128, 108)

var rect_fuel_cord := Rect2(432, 68, 48, 24)
var rect_fuel_drawer := Rect2(358, 48, 122, 48)
var rect_canister_slot := Rect2(370, 52, 82, 40)

var rect_eye_btn := Rect2(436, 98, 40, 26)
var rect_pig := Rect2(374, 142, 56, 38)

var rect_radio := Rect2(44, 162, 116, 20)
var rect_radio_pwr := Rect2(46, 164, 12, 16)
var rect_radio_btns: Array[Rect2] = [
	Rect2(102, 164, 10, 16), Rect2(113, 164, 10, 16),
	Rect2(124, 164, 10, 16), Rect2(135, 164, 10, 16), Rect2(146, 164, 10, 16)
]

var rect_stove := Rect2(6, 200, 42, 62)
var wheel_center := Vector2(102, 232)
var wheel_radius := 38.0
var rect_key := Rect2(146, 224, 28, 26)
var rect_fuel_hatch := Rect2(256, 190, 56, 78)
var rect_put_canister_away := Rect2(256, 174, 56, 15)
var rect_brake := Rect2(260, 192, 46, 28)
var rect_gas := Rect2(262, 224, 42, 40)
var rect_beer := Rect2(332, 198, 134, 68)
var rect_big_cig := Rect2(194, 196, 56, 74)
var rect_cig_held := Rect2(276, 168, 60, 32)

var rect_retry := Rect2(254, 152, 146, 32)
var rect_menu_over := Rect2(254, 194, 146, 28)

var active_touches: Dictionary = {}
var steer_touch_id: int = -2
var steer_origin_x: float = 0.0
var touch_steer: float = 0.0
var touch_gas: bool = false
var touch_brake: bool = false

func _ready() -> void:
	active_touches.clear()
	steer_touch_id = -2
	touch_steer = 0.0
	_init_scenery()
	_init_fog()
	shifter_knob_pos = gear_slots[gear]
	radio_station = GameState.default_radio_station
	SoundFX.set_radio(radio_station)
	radio_jam_timer = randf_range(20.0, 34.0)

func is_inside_windshield(wx: float, wy: float) -> bool:
	if wy < TOP_THIRD_Y or wy > DASH_TOP_Y:
		return false
	var t: float = clampf((wy - 78.0) / 104.0, 0.0, 1.0)
	var lx: float = lerpf(82.0, 64.0, t)
	var rx: float = lerpf(398.0, 416.0, t)
	return wx >= lx and wx <= rx

func _init_fog() -> void:
	fog_grid.resize(FOG_W * FOG_H)
	fog_grid.fill(0.0)
	fog_img = Image.create_empty(FOG_W, FOG_H, false, Image.FORMAT_RGBA8)
	fog_img.fill(Color(1, 1, 1, 0))
	fog_tex = ImageTexture.create_from_image(fog_img)

func _sync_fog_texture() -> void:
	for y in range(FOG_H):
		var wy: float = rect_windshield.position.y + (float(y) + 0.5) * (rect_windshield.size.y / float(FOG_H))
		for x in range(FOG_W):
			var wx: float = rect_windshield.position.x + (float(x) + 0.5) * (rect_windshield.size.x / float(FOG_W))
			if not is_inside_windshield(wx, wy):
				fog_img.set_pixel(x, y, Color(0, 0, 0, 0))
				continue
			var d: float = fog_grid[y * FOG_W + x]
			var a: float = clampf(d * 0.72, 0.0, 0.72)
			fog_img.set_pixel(x, y, Color(0.88, 0.93, 0.98, a))
	fog_tex.update(fog_img)
	fog_dirty = false

func _wipe_fog_at(pos: Vector2) -> void:
	if not is_inside_windshield(pos.x, pos.y):
		return
	var gx: int = int(((pos.x - rect_windshield.position.x) / rect_windshield.size.x) * float(FOG_W))
	var gy: int = int(((pos.y - rect_windshield.position.y) / rect_windshield.size.y) * float(FOG_H))
	var rad: int = 7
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

func _to_canvas_pos(raw_pos: Vector2) -> Vector2:
	return get_canvas_transform().affine_inverse() * raw_pos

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
			KEY_TAB: _toggle_look_back()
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

	# Фильтруем только эмулированную мышь (DEVICE_ID_EMULATION) — баг первого захода и двойного тапа устранён
	if event is InputEventScreenTouch:
		var pos := _to_canvas_pos(event.position)
		if event.pressed:
			_on_pointer_down(event.index, pos)
		else:
			_on_pointer_up(event.index)
	elif event is InputEventScreenDrag:
		_on_pointer_move(event.index, _to_canvas_pos(event.position))
	elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.device != InputEvent.DEVICE_ID_EMULATION:
		var pos := _to_canvas_pos(event.position)
		if event.pressed:
			_on_pointer_down(-1, pos)
		else:
			_on_pointer_up(-1)
	elif event is InputEventMouseMotion and active_touches.has(-1) and event.device != InputEvent.DEVICE_ID_EMULATION:
		_on_pointer_move(-1, _to_canvas_pos(event.position))

func _exit_to_menu() -> void:
	SoundFX.update_engine(0.0, false)
	SoundFX.set_radio(0)
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _toggle_look_back() -> void:
	looking_back = !looking_back
	SoundFX.play(SoundFX.snd_click, -6.0)
	if looking_back:
		steer_touch_id = -2
		shifter_touch_id = -2
		wipe_touch_id = -2
		cord_touch_id = -2
		dragging_canister = false
		canister_touch_id = -2
		canister_tilted = false
		pouring_fuel = false
		touch_steer = 0.0
		touch_gas = false
		touch_brake = false
		phone_open = false
		wood_box_open = false
		fuel_drawer_open = false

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

	# В режиме просмотра назад работает только возврат вперёд (кнопка сверху или тап по верху)
	if looking_back:
		if rect_look_front_btn.has_point(pos):
			_toggle_look_back()
		elif rect_ammo_box.has_point(pos):
			_reload_shotgun_shell()
		elif not holding_shotgun and rect_shotgun_seat.has_point(pos):
			holding_shotgun = true
			SoundFX.play(SoundFX.snd_clunk, -5.0)
		elif holding_shotgun and rect_put_shotgun_down.has_point(pos):
			holding_shotgun = false
			SoundFX.play(SoundFX.snd_clunk, -6.0)
		elif holding_shotgun and pos.y >= 158.0 and absf(pos.x - clampf(shotgun_aim_pos.x, 125.0, 310.0)) <= 46.0:
			_rack_shotgun()
		elif holding_shotgun and rect_rear_window.has_point(pos):
			shotgun_aim_pos = pos
			_fire_shotgun()
		return

	# Зеркало заднего вида -> обернуться назад
	if rect_rearview.has_point(pos):
		_toggle_look_back()
		return

	# Шуфлядка с канистрой (можно сразу взять и тащить пальцем!)
	if fuel_drawer_open and rect_fuel_drawer.has_point(pos):
		if not holding_canister and rect_canister_slot.has_point(pos) and hand_mode == "IDLE" and not dragging_wood:
			holding_canister = true
			dragging_canister = true
			canister_touch_id = id
			canister_pos = pos
			fuel_drawer_open = false
			SoundFX.play(SoundFX.snd_clunk, -5.0)
		else:
			fuel_drawer_open = false
			SoundFX.play(SoundFX.snd_click, -8.0)
		return
	if not fuel_drawer_open and rect_fuel_cord.has_point(pos) and cord_touch_id == -2:
		cord_touch_id = id
		cord_start_x = pos.x
		cord_pull = 0.0
		return

	# Если держим канистру: кнопка «УБРАТЬ» или захват канистры для перетаскивания
	if holding_canister:
		if rect_put_canister_away.has_point(pos):
			holding_canister = false
			dragging_canister = false
			canister_touch_id = -2
			canister_tilted = false
			pouring_fuel = false
			SoundFX.play(SoundFX.snd_clunk, -6.0)
			return
		if pos.distance_to(canister_pos) <= 34.0 and canister_touch_id == -2:
			dragging_canister = true
			canister_touch_id = id
			canister_pos = pos
			return

	# Вкладки слева: карман джинсов (телефон) и ручка бардачка (дрова)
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
		if hand_mode == "IDLE" and not dragging_wood and not holding_canister:
			dragging_wood = true
			wood_touch_id = id
			wood_drag_pos = pos
			SoundFX.play(SoundFX.snd_click, -8.0)
		return

	# Радио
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
			_set_radio_station(picked if picked != -1 else (radio_station + 1) % 6)
		return

	# Сигарета
	if hand_mode == "CIG_HELD_OUT" and rect_cig_held.has_point(pos):
		hand_mode = "CIG_PUT_BACK"
		hand_t = 0.0
		return
	if cig_in_mouth and hand_mode == "IDLE" and not holding_canister and rect_big_cig.has_point(pos):
		cig_in_mouth = false
		hand_mode = "CIG_PULL_OUT"
		hand_t = 0.0
		SoundFX.play(SoundFX.snd_puff, -8.0)
		return

	# Глаз, свинка, кубик, сигареты, кирпич, ключ, пиво
	if rect_eye_btn.has_point(pos): _do_blink(); return
	if rect_pig.has_point(pos): _click_piggy_bank(); return
	if rect_dice.has_point(pos): _roll_dice(); return
	if rect_cig_pack.has_point(pos): _start_cig(); return
	if not brick_on_gas and rect_brick_top.has_point(pos): _toggle_brick(); return
	if not holding_canister and brick_on_gas and rect_gas.has_point(pos): _toggle_brick(); return
	if rect_key.has_point(pos): _toggle_ignition_key(); return

	if rect_beer.has_point(pos):
		if bottles_left <= 0:
			if hand_mode == "IDLE" and not holding_canister and beer_reload_touch_id == -2:
				beer_reload_touch_id = id
		else:
			_start_beer()
		return

	# Руль, КПП, протирание лобового стекла
	if steer_touch_id != -2 and not active_touches.has(steer_touch_id):
		steer_touch_id = -2
	if not wheel_broken and pos.distance_to(wheel_center) <= wheel_radius + 14.0 and steer_touch_id == -2:
		steer_touch_id = id
		steer_origin_x = pos.x
	elif shifter_rect.grow(6.0).has_point(pos) and shifter_touch_id == -2:
		shifter_touch_id = id
		_move_iron_shifter(pos)
	elif not holding_canister and not dragging_canister and is_inside_windshield(pos.x, pos.y) and wipe_touch_id == -2:
		wipe_touch_id = id
		wipe_pos = pos
		_wipe_fog_at(pos)

	_refresh_pedals()

func _on_pointer_move(id: int, pos: Vector2) -> void:
	active_touches[id] = pos
	if id == cord_touch_id:
		cord_pull = clampf((cord_start_x - pos.x) / 26.0, 0.0, 1.0)
		if cord_pull >= 0.72:
			fuel_drawer_open = true
			cord_touch_id = -2
			cord_pull = 0.0
			SoundFX.play(SoundFX.snd_clunk, -5.0)
		return
	if id == canister_touch_id and dragging_canister:
		canister_pos = pos
		return
	if id == wood_touch_id and dragging_wood:
		wood_drag_pos = pos
		return
	if id == wipe_touch_id:
		wipe_pos = pos
		_wipe_fog_at(pos)
		return
	if id == steer_touch_id and not wheel_broken:
		touch_steer = clampf((pos.x - steer_origin_x) / 36.0, -1.0, 1.0)
	elif id == shifter_touch_id:
		_move_iron_shifter(pos)
	_refresh_pedals()

func _on_pointer_up(id: int) -> void:
	var last_pos: Vector2 = active_touches.get(id, Vector2.ZERO)
	active_touches.erase(id)

	if id == cord_touch_id:
		cord_touch_id = -2
		cord_pull = 0.0
		return
	if id == canister_touch_id:
		canister_touch_id = -2
		dragging_canister = false
		return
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
	if holding_canister or looking_back:
		return
	for p_var in active_touches.values():
		var p: Vector2 = p_var
		if rect_gas.has_point(p): touch_gas = true
		if rect_brake.has_point(p): touch_brake = true

# --- МЕХАНИКИ ---
func _set_radio_station(st: int) -> void:
	radio_station = clampi(st, 0, 5)
	radio_jammed = false
	radio_jam_timer = randf_range(22.0, 38.0)
	SoundFX.play(SoundFX.snd_click, -5.0)
	SoundFX.set_radio(radio_station)
func _reload_shotgun_shell() -> void:
	if not shotgun_can_reload:
		shotgun_msg = "СНАЧАЛА ДОСТРЕЛЯЙ!" if shotgun_ammo > 0 else "ПЕРЕДЁРНИ ДРОБОВИК!"
		shotgun_empty_msg_t = 1.4
		SoundFX.play(SoundFX.snd_click, -5.0, 0.55)
		return
	if shotgun_ammo < 2:
		shotgun_ammo += 1
		SoundFX.play(SoundFX.snd_reload, -4.0)
		if shotgun_ammo >= 2:
			shotgun_can_reload = false
			shotgun_msg = "ЗАРЯЖЕНО! ПЕРЕДЁРНИ!"
			shotgun_empty_msg_t = 1.4

func _rack_shotgun() -> void:
	if shotgun_rack_anim > 0.1:
		return
	shotgun_rack_anim = 1.0
	SoundFX.play(SoundFX.snd_pump, -2.0)
	# Выброс стреляных гильз из окна затвора
	var eject_count: int = max(1, shotgun_spent_pending) if shotgun_spent_pending > 0 else 0
	for i in range(eject_count):
		spent_shells.append({
			"x": clampf(shotgun_aim_pos.x, 125.0, 310.0) + 14.0,
			"y": 230.0,
			"vx": randf_range(75.0, 125.0) + float(i) * 18.0,
			"vy": randf_range(-95.0, -55.0),
			"rot": randf_range(-0.5, 0.5),
			"vrot": randf_range(8.0, 14.0)
		})
	shotgun_spent_pending = 0
	if shotgun_ammo > 0:
		shotgun_racked = true
		shotgun_can_reload = false
	else:
		shotgun_racked = false
		shotgun_msg = "ПУСТО! ЗАРЯДИ ПАТРОНЫ!"
		shotgun_empty_msg_t = 1.3

func _fire_shotgun() -> void:
	if shotgun_rack_anim > 0.15:
		return
	if shotgun_ammo <= 0:
		shotgun_msg = "ПУСТО! ЗАРЯДИ ПАТРОНЫ!"
		shotgun_empty_msg_t = 1.4
		SoundFX.play(SoundFX.snd_click, -4.0, 0.5)
		return
	if not shotgun_racked:
		shotgun_msg = "ПЕРЕДЁРНИ ДРОБОВИК!"
		shotgun_empty_msg_t = 1.4
		SoundFX.play(SoundFX.snd_click, -4.0, 0.65)
		return
	shotgun_ammo -= 1
	shotgun_spent_pending += 1
	shotgun_recoil = 1.0
	shotgun_flash = 0.14
	if shotgun_ammo <= 0:
		shotgun_can_reload = true
		shotgun_racked = false
	SoundFX.play(SoundFX.snd_shotgun, -1.0)
	if police_active:
		var pd: float = clampf(police_dist, 0.0, 1.0)
		police_explosion_pos = Vector2(240.0 + sin(wobble_t * 2.2) * 14.0, lerpf(106.0, 145.0, pd * pd) - 12.0)
		police_explosion_t = 1.15
		police_active = false
		police_dist = 0.0
		police_next_timer = randf_range(24.0, 38.0)
		SoundFX.play(SoundFX.snd_explosion, -1.0)
func _smack_radio() -> void:
	radio_jammed = false
	radio_smack_timer = 0.25
	radio_jam_timer = randf_range(24.0, 42.0)
	SoundFX.play(SoundFX.snd_smack, -2.0)
	SoundFX.set_radio_jammed(false)

func _radio_smack_or_cycle() -> void:
	if radio_jammed: _smack_radio()
	else: _set_radio_station((radio_station + 1) % 6)

func _toggle_phone() -> void:
	phone_open = !phone_open
	if phone_open: wood_box_open = false
	SoundFX.play(SoundFX.snd_click)

func _toggle_wood_box() -> void:
	wood_box_open = !wood_box_open
	if wood_box_open: phone_open = false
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
	for g_idx in [1, 2, 3, 4, 5]:
		if shifter_knob_pos.distance_to(gear_slots[g_idx]) < 7.5:
			if gear != g_idx:
				_engage_gear(g_idx, false)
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
	if not engine_running: return
	engine_running = false
	SoundFX.play(SoundFX.snd_stall, -4.0)

func _toggle_ignition_key() -> void:
	if crank_timer > 0.0: return
	if engine_running:
		_stall_engine()
	elif fuel > 0.0:
		crank_timer = 0.52
		SoundFX.play(SoundFX.snd_starter, -5.0)
	else:
		SoundFX.play(SoundFX.snd_click, -4.0, 0.5)

func _jam_reverse() -> void:
	if reverse_jam_timer <= 0.1:
		SoundFX.play(SoundFX.snd_grind, -6.0)
	reverse_jam_timer = 0.45

func _toggle_brick() -> void:
	brick_on_gas = !brick_on_gas
	SoundFX.play(SoundFX.snd_brick, -4.0)

func _start_beer() -> void:
	if hand_mode != "IDLE" or dragging_wood or holding_canister or game_over or bottles_left <= 0:
		return
	hand_mode = "BEER_DRINK"
	hand_t = 0.0
	bottles_left -= 1

func _start_cig() -> void:
	if hand_mode != "IDLE" or cig_in_mouth or dragging_wood or holding_canister or game_over:
		return
	hand_mode = "CIG_GRAB"
	hand_t = 0.0
	cig_puffs_done = 0
	cig_length = 1.0
	cig_falling = false

func _drop_burnt_cig() -> void:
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
	if cig_in_mouth and hand_mode == "IDLE" and not holding_canister:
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
	if shotgun_recoil > 0.0: shotgun_recoil = maxf(0.0, shotgun_recoil - delta * 5.5)
	if shotgun_rack_anim > 0.0: shotgun_rack_anim = maxf(0.0, shotgun_rack_anim - delta * 3.8)
	for i in range(spent_shells.size() - 1, -1, -1):
		var sh: Dictionary = spent_shells[i]
		sh["vy"] = float(sh["vy"]) + 340.0 * delta
		sh["x"] = float(sh["x"]) + float(sh["vx"]) * delta
		sh["y"] = float(sh["y"]) + float(sh["vy"]) * delta
		sh["rot"] = float(sh["rot"]) + float(sh["vrot"]) * delta
		if float(sh["y"]) > H + 20.0:
			spent_shells.remove_at(i)
	if shotgun_flash > 0.0: shotgun_flash = maxf(0.0, shotgun_flash - delta)
	if shotgun_empty_msg_t > 0.0: shotgun_empty_msg_t = maxf(0.0, shotgun_empty_msg_t - delta)
	if police_explosion_t > 0.0: police_explosion_t = maxf(0.0, police_explosion_t - delta)
	if cough_snd_cd > 0.0: cough_snd_cd = maxf(0.0, cough_snd_cd - delta)
	hatch_anim = move_toward(hatch_anim, 1.0 if holding_canister else 0.0, delta * 4.5)

	wobble_t += delta
	var snow_mult: float = 1.45 if current_biome == 2 else 1.0
	for f: Dictionary in snow:
		var fy: float = float(f["y"]) + float(f["vy"]) * snow_mult * delta
		var fx: float = float(f["x"]) + (float(f["vx"]) - steer_angle * 18.0) * delta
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
	if pour_snd_cd > 0.0: pour_snd_cd = maxf(0.0, pour_snd_cd - delta)
	tiktok_anim += delta

	if game_over:
		SoundFX.update_engine(0.0, false)
		queue_redraw()
		return

	# Струя льётся всегда прямо из носика: в бак или до самого пола
	if holding_canister:
		canister_tilted = true
		stream_origin = canister_pos + Vector2(-23.0, 6.0)
		var neck_c := Vector2(rect_fuel_hatch.get_center().x + 4.0, rect_fuel_hatch.get_center().y + 4.0)
		var hits_tank: bool = hatch_anim > 0.65 and stream_origin.y < neck_c.y + 8.0 and absf((stream_origin.x - 6.0) - neck_c.x) <= 22.0
		if hits_tank:
			stream_hit = Vector2(clampf(stream_origin.x - 6.0, neck_c.x - 10.0, neck_c.x + 10.0), neck_c.y)
			pouring_fuel = true
			fuel = minf(100.0, fuel + 34.0 * delta)
			if pour_snd_cd <= 0.0:
				SoundFX.play(SoundFX.snd_gulp, -5.0, 0.85)
				pour_snd_cd = 0.25
			if fuel >= 99.8:
				fuel = 100.0
				holding_canister = false
				dragging_canister = false
				canister_touch_id = -2
				canister_tilted = false
				pouring_fuel = false
				SoundFX.play(SoundFX.snd_clunk, -5.0)
		else:
			stream_hit = Vector2(stream_origin.x - 12.0, H)
			pouring_fuel = false
	else:
		canister_tilted = false
		pouring_fuel = false

	# Помехи на радио
	if radio_station > 0 and not radio_jammed:
		radio_jam_timer -= delta
		if radio_jam_timer <= 0.0:
			radio_jammed = true
			SoundFX.set_radio_jammed(true)

	# Запотевание только лобового стекла
	fog_update_acc += delta
	if fog_update_acc >= 0.14:
		var dt_f: float = fog_update_acc
		fog_update_acc = 0.0
		if stove_fuel > 5.0:
			var grow_rate: float = 0.022 * dt_f * (0.6 + 0.6 * (stove_fuel / 100.0))
			for y in range(FOG_H):
				for x in range(FOG_W):
					var idx: int = y * FOG_W + x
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
		if crank_timer <= 0.0 and fuel > 0.0:
			engine_running = true
			if gear >= 3 and speed < 25.0:
				gear = 1
				shifter_knob_pos = gear_slots[1]

	_update_hand_animations(delta)
	_update_piggy_bank(delta)
	# Полиция сзади
	if not police_active:
		police_next_timer -= delta
		if police_next_timer <= 0.0:
			police_active = true
			police_dist = 0.0
			police_siren_cd = 0.0
			SoundFX.play(SoundFX.snd_siren, -4.0)
	else:
		police_dist += delta * 0.055
		police_siren_cd += delta
		if police_siren_cd >= 2.2:
			police_siren_cd = 0.0
			SoundFX.play(SoundFX.snd_siren, -5.0 if not looking_back else -2.0)
		if police_dist >= 1.0:
			_trigger_game_over("ПОЙМАЛА ПОЛИЦИЯ СЗАДИ")
			return

	if cig_falling:
		cig_fall_vel.y += 280.0 * delta
		cig_fall_pos += cig_fall_vel * delta
		cig_fall_rot += 5.5 * delta
		if cig_fall_pos.y > H + 30.0:
			cig_falling = false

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
	elif not looking_back:
		var kb_steer: float = 0.0
		if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): kb_steer -= 1.0
		if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): kb_steer += 1.0
		var target_steer: float = kb_steer if kb_steer != 0.0 else touch_steer
		steer_angle = lerpf(steer_angle, target_steer, minf(1.0, delta * 6.5))
	else:
		steer_angle = lerpf(steer_angle, 0.0, delta * 3.0)
	steer_vel = (steer_angle - prev_steer) / maxf(0.001, delta)

	# Джек Рассел
	var target_dog: float = -steer_angle * 0.65 - steer_vel * 0.08 + sin(wobble_t * 11.0) * 0.04 * (speed / 120.0)
	var spring_acc: float = (target_dog - dog_head_angle) * 48.0 - dog_head_vel * 5.2
	dog_head_vel += spring_acc * delta
	dog_head_angle = clampf(dog_head_angle + dog_head_vel * delta, -0.75, 0.75)

	# Газ, тормоз, расход топлива и передачи
	var gas_on: bool = brick_on_gas or touch_gas or (not looking_back and not holding_canister and (Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_SPACE)))
	var brake_on: bool = touch_brake or (not looking_back and not holding_canister and (Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_SHIFT)))

	if engine_running:
		fuel = maxf(0.0, fuel - (2.6 if gas_on else 1.2) * delta)
		if fuel <= 0.0:
			_stall_engine()

	if engine_running and gear > 0:
		var max_spd: float = GEAR_MAX[gear]
		var min_spd: float = GEAR_MIN[gear]
		if gas_on:
			if speed < min_spd - 14.0 and gear >= 3:
				_stall_engine()
			else:
				var accel: float = 16.0 if speed < min_spd else 46.0
				speed = minf(max_spd, speed + accel * delta) if speed < max_spd else (speed - 12.0 * delta)
		else:
			speed = maxf(0.0, speed - 7.5 * delta)
		var span: float = maxf(1.0, max_spd - min_spd * 0.55)
		rpm = clampf((speed - min_spd * 0.55) / span, 0.12, 1.0)
	else:
		speed = maxf(0.0, speed - 6.5 * delta)
		rpm = lerpf(rpm, (0.85 if gas_on else 0.15) if (engine_running and gear == 0) else 0.0, delta * 7.0)

	if brake_on:
		speed = maxf(0.0, speed - 82.0 * delta)

	SoundFX.update_engine(rpm, engine_running)

	var drift: float = sin(wobble_t * 1.5) * 0.08 * (bac / 100.0)
	var steer_spd: float = (speed / 92.0) * 1.95
	car_x += (steer_angle * steer_spd + (drift if speed > 10.0 else 0.0)) * delta
	if absf(car_x) > 4.05:
		_trigger_game_over("ВЛЕТЕЛ В ОТБОЙНИК")
		return

	# Показатели выживания
	bac -= 3.2 * delta
	if bac <= 0.0: bac = 0.0; _trigger_game_over("ПРОТРЕЗВЕЛ ЗА РУЛЁМ"); return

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

	dopamine -= 4.0 * delta
	if dopamine <= 0.0: dopamine = 0.0; _trigger_game_over("ДОФАМИН НА НУЛЕ (ТИКТОК!)"); return

	eye_moisture -= 3.6 * delta
	if eye_moisture <= 0.0: eye_moisture = 0.0; _trigger_game_over("ГЛАЗА ВЫСОХЛИ (НЕ МОРГАЛ)"); return

	nicotine = maxf(0.0, nicotine - 5.0 * delta)
	if nicotine > 0.0:
		cough_death_timer = maxf(0.0, cough_death_timer - delta * 2.5)
		if nicotine < 28.0:
			wheeze_timer -= delta
			if wheeze_timer <= 0.0:
				SoundFX.play(SoundFX.snd_cough if nicotine < 14.0 else SoundFX.snd_wheeze, -4.0)
				wheeze_timer = randf_range(1.6, 2.8)
	else:
		cough_death_timer += delta
		if cough_snd_cd <= 0.0:
			SoundFX.play(SoundFX.snd_cough, -2.0, randf_range(0.92, 1.08))
			cough_snd_cd = 0.92
		if cough_death_timer >= 5.5:
			_trigger_game_over("ЗАДОХНУЛСЯ ОТ КАШЛЯ (МАЛЬБОРО)")
			return

	if stove_fuel > 0.0:
		stove_fuel = maxf(0.0, stove_fuel - 3.6 * delta)
		warmth = minf(100.0, warmth + 12.0 * delta)
		stove_smoke_timer -= delta
		if stove_smoke_timer <= 0.0:
			_spawn_smoke_cloud(Vector2(26, 198), 2, Vector2(26.0, -24.0))
			stove_smoke_timer = 0.72
	else:
		warmth -= 6.5 * delta
		if warmth <= 0.0: warmth = 0.0; _trigger_game_over("ЗАМЁРЗ (ПЕЧЬ ПОТУХЛА)"); return

	# Дистанция, биомы и трафик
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

	spawn_timer -= delta
	if spawn_timer <= 0.0:
		_spawn_traffic()
		spawn_timer = maxf(1.25, 2.55 - speed / 270.0)

	for i in range(traffic.size() - 1, -1, -1):
		var t: Dictionary = traffic[i]
		var rel_spd: float = (speed + float(t["speed"])) if bool(t["oncoming"]) else (speed - float(t["speed"]))
		var t_z: float = float(t["z"]) + (rel_spd / 210.0) * delta
		t["z"] = t_z
		if t_z >= 1.08 and t_z <= 1.18 and absf(float(t["lane"]) - car_x) < 0.29:
			_trigger_game_over("ВРЕЗАЛСЯ В МАШИНУ")
			return
		if t_z > 1.30 or t_z < -0.1:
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
	if hand_mode == "IDLE": return
	hand_t += delta
	match hand_mode:
		"BEER_DRINK":
			if hand_t >= 0.28 and hand_t <= 0.78:
				if fmod(hand_t, 0.25) < delta:
					SoundFX.play(SoundFX.snd_gulp, -6.0)
				bac = minf(100.0, bac + 54.0 * delta)
			if hand_t >= 0.78 and hand_t - delta < 0.78:
				SoundFX.play(SoundFX.snd_throw, -5.0)
			if hand_t >= 1.25: hand_mode = "IDLE"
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
			if hand_t >= 0.35: hand_mode = "IDLE"

func _spawn_traffic() -> void:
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
	var p: float = pow(maxf(0.0, z), 2.3)
	var y: float = lerpf(HORIZON_Y, ROAD_BOTTOM_Y, p)
	var half_road_w: float = lerpf(30.0, 580.0, p)
	var x: float = (W * 0.5) + ((lane_offset - car_x) / 4.0) * half_road_w
	return Vector2(x, y)

func _draw() -> void:
	if looking_back:
		WorldRenderer.draw_backseat_view(self, self)
	else:
		WorldRenderer.draw_front_world(self, self)
		if fog_tex != null:
			draw_texture_rect(fog_tex, rect_windshield, false)
		CockpitRenderer.draw_cockpit(self, self)
		UIPanelsRenderer.draw_left_tabs_and_panels(self, self)
		CockpitRenderer.draw_cig_and_hand(self, self)

	UIPanelsRenderer.draw_effects_and_hud(self, self)
	if game_over:
		UIPanelsRenderer.draw_game_over(self, self)
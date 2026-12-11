extends RefCounted

static func draw_cockpit(c: CanvasItem, g: Node) -> void:
	_draw_side_mirrors(c, g)
	_draw_car_frame_and_roof(c, g)
	_draw_broken_rearview_mirror(c, g)
	_draw_visor_items(c, g)
	_draw_jack_russell(c, g)
	_draw_radio(c, g)
	_draw_eye_and_piggy_bank(c, g)
	_draw_fuel_cord_and_drawer(c, g)
	_draw_dashboard_and_dials(c, g)
	_draw_wood_stove(c, g)
	_draw_steering_wheel(c, g)
	_draw_ignition_key(c, g)
	_draw_iron_shifter(c, g)
	_draw_pedals_or_fuel_hatch(c, g)
	_draw_passenger_seat_and_beer(c, g)

static func _draw_side_mirrors(c: CanvasItem, _g: Node) -> void:
	c.draw_line(Vector2(48, 166), Vector2(36, 160), Color(0.08, 0.08, 0.1), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(6, 146), Vector2(40, 142), Vector2(42, 166), Vector2(10, 168)]), Color(0.11, 0.11, 0.14))
	c.draw_colored_polygon(PackedVector2Array([Vector2(9, 149), Vector2(37, 145), Vector2(39, 163), Vector2(13, 165)]), Color(0.18, 0.45, 0.88))

	c.draw_line(Vector2(432, 166), Vector2(444, 160), Color(0.08, 0.08, 0.1), 4.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(440, 142), Vector2(474, 146), Vector2(470, 168), Vector2(438, 166)]), Color(0.11, 0.11, 0.14))
	c.draw_colored_polygon(PackedVector2Array([Vector2(443, 145), Vector2(471, 149), Vector2(467, 165), Vector2(441, 163)]), Color(0.18, 0.45, 0.88))

static func _draw_car_frame_and_roof(c: CanvasItem, g: Node) -> void:
	c.draw_rect(Rect2(0, 0, g.W, g.TOP_THIRD_Y), Color(0.13, 0.13, 0.15))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(g.W, 0), Vector2(414, 78), Vector2(66, 78)]), Color(0.17, 0.17, 0.20))
	c.draw_colored_polygon(PackedVector2Array([Vector2(66, 78), Vector2(414, 78), Vector2(404, g.TOP_THIRD_Y), Vector2(76, g.TOP_THIRD_Y)]), Color(0.08, 0.08, 0.10))

	c.draw_rect(Rect2(88, 12, 108, 34), Color(0.11, 0.11, 0.13))
	c.draw_rect(Rect2(90, 14, 104, 30), Color(0.15, 0.15, 0.18))
	c.draw_rect(Rect2(272, 12, 132, 34), Color(0.11, 0.11, 0.13))
	c.draw_rect(Rect2(274, 14, 128, 30), Color(0.15, 0.15, 0.18))
	c.draw_line(Vector2(274, 30), Vector2(402, 30), Color(0.07, 0.07, 0.09), 2.5)

	c.draw_rect(Rect2(224, 6, 32, 12), Color(0.09, 0.09, 0.11))
	c.draw_rect(Rect2(227, 8, 26, 8), Color(0.55, 0.52, 0.42))

	c.draw_colored_polygon(PackedVector2Array([Vector2(64, g.TOP_THIRD_Y - 12), Vector2(82, g.TOP_THIRD_Y - 12), Vector2(64, g.DASH_TOP_Y + 2), Vector2(44, g.DASH_TOP_Y + 2)]), Color(0.10, 0.10, 0.12))
	c.draw_colored_polygon(PackedVector2Array([Vector2(398, g.TOP_THIRD_Y - 12), Vector2(416, g.TOP_THIRD_Y - 12), Vector2(436, g.DASH_TOP_Y + 2), Vector2(416, g.DASH_TOP_Y + 2)]), Color(0.10, 0.10, 0.12))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 74), Vector2(68, g.TOP_THIRD_Y - 12), Vector2(66, g.TOP_THIRD_Y), Vector2(0, 90)]), Color(0.08, 0.08, 0.10))
	c.draw_colored_polygon(PackedVector2Array([Vector2(412, g.TOP_THIRD_Y - 12), Vector2(g.W, 74), Vector2(g.W, 90), Vector2(414, g.TOP_THIRD_Y)]), Color(0.08, 0.08, 0.10))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 170), Vector2(48, g.DASH_TOP_Y), Vector2(48, g.H), Vector2(0, g.H)]), Color(0.09, 0.09, 0.11))
	c.draw_colored_polygon(PackedVector2Array([Vector2(432, g.DASH_TOP_Y), Vector2(g.W, 170), Vector2(g.W, g.H), Vector2(432, g.H)]), Color(0.09, 0.09, 0.11))

static func _draw_broken_rearview_mirror(c: CanvasItem, g: Node) -> void:
	c.draw_line(Vector2(240, 26), Vector2(240, 48), Color(0.05, 0.05, 0.07), 5.0)
	c.draw_colored_polygon(PackedVector2Array([Vector2(194, 46), Vector2(286, 48), Vector2(282, 78), Vector2(198, 76)]), Color(0.07, 0.07, 0.09))
	c.draw_colored_polygon(PackedVector2Array([Vector2(198, 50), Vector2(282, 52), Vector2(279, 66), Vector2(264, 65), Vector2(256, 74), Vector2(201, 72)]), Color(0.24, 0.30, 0.42))
	# Мигалки полиции в разбитом зеркале заднего вида!
	if g.police_active:
		var flash_r: bool = int(g.wobble_t * 10.0) % 2 == 0
		c.draw_circle(Vector2(226, 61), 9.0, Color(1.0, 0.12, 0.12, 0.85 if flash_r else 0.18))
		c.draw_circle(Vector2(252, 61), 9.0, Color(0.12, 0.45, 1.0, 0.18 if flash_r else 0.85))
	var impact := Vector2(248, 62)
	for pt: Vector2 in [Vector2(202, 54), Vector2(226, 51), Vector2(268, 53), Vector2(278, 62), Vector2(256, 73), Vector2(218, 71), Vector2(200, 66)]:
		c.draw_line(impact, pt, Color(0.04, 0.05, 0.07), 1.3)
		c.draw_line(impact + Vector2(1, 0), pt + Vector2(1, 0), Color(0.85, 0.92, 1.0, 0.55), 0.8)
	c.draw_colored_polygon(PackedVector2Array([Vector2(264, 65), Vector2(279, 66), Vector2(278, 74), Vector2(258, 74)]), Color(0.04, 0.04, 0.05))

static func _draw_visor_items(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var cr: Rect2 = g.rect_cig_pack
	c.draw_rect(cr, Color(0.95, 0.94, 0.92))
	c.draw_colored_polygon(PackedVector2Array([
		cr.position, Vector2(cr.end.x, cr.position.y),
		Vector2(cr.end.x, cr.position.y + 13),
		Vector2(cr.position.x + cr.size.x * 0.5, cr.position.y + 6),
		Vector2(cr.position.x, cr.position.y + 13)
	]), Color(0.84, 0.12, 0.12))
	c.draw_string(font, Vector2(cr.position.x + 1, cr.position.y + 23), "Мальб", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.1, 0.1, 0.12))
	if g.nicotine < 30.0:
		c.draw_rect(cr.grow(1.5), Color(0.95, 0.25, 0.2, 0.6 + 0.4 * sin(g.wobble_t * 10.0)), false, 1.5)

	var dr: Rect2 = g.rect_dice
	var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if g.dice_roll_anim > 0.0 else Vector2.ZERO
	var dbox := Rect2(dr.position + shake, dr.size)
	c.draw_rect(dbox, Color(0.96, 0.95, 0.90))
	c.draw_rect(dbox, Color(0.15, 0.15, 0.18), false, 1.5)
	var show_val: int = (1 + randi() % 6) if g.dice_roll_anim > 0.0 else g.dice_value
	_draw_dice_pips(c, dbox, show_val)
	if g.pig_state == "DEMANDING" and not g.dice_rolled:
		c.draw_rect(dr.grow(2.0), Color(1.0, 0.85, 0.2, 0.6 + 0.4 * sin(g.wobble_t * 12.0)), false, 1.5)

	if not g.brick_on_gas:
		draw_brick(c, g.rect_brick_top)

static func _draw_dice_pips(c: CanvasItem, r: Rect2, val: int) -> void:
	var ctr := r.get_center()
	var o: float = 6.5
	var pts: Array[Vector2] = []
	match val:
		1: pts = [ctr]
		2: pts = [ctr + Vector2(-o, -o), ctr + Vector2(o, o)]
		3: pts = [ctr + Vector2(-o, -o), ctr, ctr + Vector2(o, o)]
		4: pts = [ctr + Vector2(-o, -o), ctr + Vector2(o, -o), ctr + Vector2(-o, o), ctr + Vector2(o, o)]
		5: pts = [ctr + Vector2(-o, -o), ctr + Vector2(o, -o), ctr, ctr + Vector2(-o, o), ctr + Vector2(o, o)]
		6: pts = [ctr + Vector2(-o, -o), ctr + Vector2(o, -o), ctr + Vector2(-o, 0), ctr + Vector2(o, 0), ctr + Vector2(-o, o), ctr + Vector2(o, o)]
	for pt: Vector2 in pts:
		c.draw_circle(pt, 2.0, Color(0.1, 0.1, 0.12))

static func draw_brick(c: CanvasItem, r: Rect2) -> void:
	c.draw_rect(r, Color(0.68, 0.24, 0.16))
	c.draw_rect(Rect2(r.position.x, r.position.y, r.size.x, 5), Color(0.82, 0.34, 0.24))
	c.draw_rect(Rect2(r.position.x, r.end.y - 4, r.size.x, 4), Color(0.42, 0.13, 0.09))
	for i in range(3):
		c.draw_rect(Rect2(r.position.x + 6 + i * 12, r.position.y + 8, 6, 5), Color(0.32, 0.10, 0.07))

static func _draw_fuel_cord_and_drawer(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	if not g.fuel_drawer_open:
		# Верёвочка справа налево над глазом
		var pull_dx: float = g.cord_pull * 26.0
		var anchor := Vector2(g.W, 78.0)
		var ring_pos := Vector2(442.0 - pull_dx, 80.0 + sin(g.wobble_t * 3.0) * 1.2)
		var mid := Vector2((anchor.x + ring_pos.x) * 0.5, 83.0)
		c.draw_line(anchor, mid, Color(0.76, 0.64, 0.42), 2.5)
		c.draw_line(mid, ring_pos, Color(0.76, 0.64, 0.42), 2.5)
		# Металлическое колечко на конце верёвочки
		c.draw_arc(ring_pos, 4.5, 0, TAU, 14, Color(0.88, 0.72, 0.28), 2.0)
		if g.fuel < 30.0:
			c.draw_arc(ring_pos, 7.0, 0, TAU, 14, Color(1.0, 0.25, 0.2, 0.5 + 0.5 * sin(g.wobble_t * 10.0)), 1.2)
	else:
		# Выдвинутая шуфлятка с канистрой справа сверху
		var dr: Rect2 = g.rect_fuel_drawer
		c.draw_rect(Rect2(dr.position.x - 2, dr.position.y + 3, dr.size.x + 2, dr.size.y), Color(0.0, 0.0, 0.0, 0.55))
		c.draw_rect(dr, Color(0.18, 0.19, 0.22))
		c.draw_rect(dr, Color(0.42, 0.44, 0.50), false, 1.5)
		c.draw_rect(Rect2(dr.position.x + 4, dr.position.y + 4, dr.size.x - 10, dr.size.y - 8), Color(0.07, 0.07, 0.09))
		# Канистра внутри (если ещё не взята в руки)
		if not g.holding_canister:
			draw_fuel_canister(c, Vector2(dr.position.x + 48, dr.position.y + 27), 0.0, 1.0)
			c.draw_string(font, Vector2(dr.position.x + 76, dr.position.y + 22), "ВЗЯТЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.98, 0.86, 0.35))
			c.draw_string(font, Vector2(dr.position.x + 76, dr.position.y + 34), "БЕНЗ", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.98, 0.86, 0.35))
		else:
			c.draw_string(font, Vector2(dr.position.x + 24, dr.position.y + 28), "ПУСТО", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.6, 0.62, 0.68))

static func draw_fuel_canister(c: CanvasItem, pos: Vector2, rot: float, sc: float, flip_x: bool = false) -> void:
	c.draw_set_transform(pos, rot, Vector2(-sc if flip_x else sc, sc))
	# Красный корпус канистры
	c.draw_rect(Rect2(-14, -12, 28, 26), Color(0.82, 0.14, 0.12))
	c.draw_rect(Rect2(-14, -12, 28, 26), Color(0.45, 0.06, 0.06), false, 1.2)
	# Ручка сверху и заливная горловина
	c.draw_rect(Rect2(-10, -17, 14, 5), Color(0.72, 0.12, 0.10))
	c.draw_rect(Rect2(-7, -15, 8, 3), Color(0.08, 0.08, 0.10))
	c.draw_colored_polygon(PackedVector2Array([Vector2(6, -12), Vector2(12, -19), Vector2(16, -16), Vector2(12, -12)]), Color(0.92, 0.78, 0.20))
	# Выштамповка крестом на боку
	c.draw_line(Vector2(-9, -6), Vector2(9, 8), Color(0.58, 0.08, 0.08), 2.0)
	c.draw_line(Vector2(9, -6), Vector2(-9, 8), Color(0.58, 0.08, 0.08), 2.0)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _draw_radio(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var shake := Vector2(randf_range(-2, 2), randf_range(-1, 1)) if (g.radio_smack_timer > 0.0 or g.radio_jammed) else Vector2.ZERO
	var r := Rect2(g.rect_radio.position + shake, g.rect_radio.size)
	c.draw_rect(r.grow(1.0), Color(0.03, 0.03, 0.05))
	c.draw_rect(r, Color(0.11, 0.12, 0.15))

	var pwr_r := Rect2(g.rect_radio_pwr.position + shake, g.rect_radio_pwr.size)
	c.draw_rect(pwr_r, Color(0.85, 0.2, 0.18) if g.radio_station == 0 else Color(0.2, 0.72, 0.32))
	c.draw_string(font, Vector2(pwr_r.position.x + 2, pwr_r.position.y + 11), "O", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)

	var scr := Rect2(60 + shake.x, 164 + shake.y, 40, 16)
	c.draw_rect(scr, Color(0.03, 0.06, 0.07))
	if g.radio_jammed:
		for i in range(18):
			c.draw_rect(Rect2(scr.position.x + randf() * 38.0, scr.position.y + randf() * 14.0, 2, 2), Color(0.85, 0.9, 0.95, 0.8))
		c.draw_string(font, Vector2(scr.position.x + 2, scr.position.y + 11), "СТУК!", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.25, 0.2))
		c.draw_rect(r.grow(1.5), Color(1.0, 0.3, 0.2, 0.5 + 0.5 * sin(g.wobble_t * 14.0)), false, 1.5)
	else:
		var names: Array[String] = ["ВЫКЛ", "КЛАС", "ФОНК", "HM 1", "HM 2", "HM 3"]
		var cols: Array[Color] = [
			Color(0.4, 0.45, 0.48), Color(0.95, 0.82, 0.3), Color(0.95, 0.25, 0.65),
			Color(0.25, 0.95, 0.95), Color(0.98, 0.45, 0.15), Color(0.75, 0.30, 0.98)
		]
		c.draw_string(font, Vector2(scr.position.x + 2, scr.position.y + 9), names[g.radio_station], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, cols[g.radio_station])
		if g.radio_station > 0:
			for i in range(5):
				var bh: float = 2.0 + absf(sin(g.wobble_t * (12.0 + float(i) * 3.0))) * 5.0
				c.draw_rect(Rect2(scr.position.x + 3 + i * 7, scr.end.y - 1 - bh, 4, bh), cols[g.radio_station])

	for i in range(5):
		var br := Rect2(g.rect_radio_btns[i].position + shake, g.rect_radio_btns[i].size)
		var active: bool = (g.radio_station == i + 1)
		c.draw_rect(br, Color(0.32, 0.38, 0.48) if active else Color(0.18, 0.19, 0.23))
		c.draw_string(font, Vector2(br.position.x + 2, br.position.y + 11), str(i + 1), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.9, 0.3) if active else Color(0.8, 0.82, 0.85))

static func _draw_jack_russell(c: CanvasItem, g: Node) -> void:
	var base := Vector2(174, 183)
	c.draw_rect(Rect2(base.x - 10, base.y - 3, 20, 4), Color(0.08, 0.08, 0.10))
	c.draw_rect(Rect2(base.x - 7, base.y - 14, 14, 11), Color(0.95, 0.94, 0.90))
	c.draw_rect(Rect2(base.x + 1, base.y - 12, 6, 6), Color(0.68, 0.38, 0.16))
	c.draw_rect(Rect2(base.x - 5, base.y - 15, 10, 2.5), Color(0.85, 0.15, 0.15))

	var neck := Vector2(base.x, base.y - 16)
	c.draw_set_transform(neck, g.dog_head_angle, Vector2.ONE)
	c.draw_rect(Rect2(-7, -13, 14, 12), Color(0.96, 0.95, 0.91))
	c.draw_rect(Rect2(-7, -13, 6, 6), Color(0.68, 0.38, 0.16))
	c.draw_rect(Rect2(2, -13, 5, 5), Color(0.68, 0.38, 0.16))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-7, -12), Vector2(-11, -7), Vector2(-7, -5)]), Color(0.58, 0.30, 0.12))
	c.draw_colored_polygon(PackedVector2Array([Vector2(7, -12), Vector2(11, -7), Vector2(7, -5)]), Color(0.58, 0.30, 0.12))
	c.draw_rect(Rect2(-5, -10, 2, 2), Color(0.05, 0.05, 0.06))
	c.draw_rect(Rect2(3, -10, 2, 2), Color(0.05, 0.05, 0.06))
	c.draw_rect(Rect2(-2, -6, 4, 3), Color(0.06, 0.06, 0.07))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func _draw_eye_and_piggy_bank(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var ec: Vector2 = g.rect_eye_btn.get_center()
	var eye_col := Color(0.98, 0.28, 0.28) if g.eye_moisture < 35.0 else Color(0.95, 0.96, 0.98)
	if g.blink_anim > 0.0:
		c.draw_line(ec + Vector2(-13, 0), ec + Vector2(13, 0), eye_col, 2.2)
	else:
		c.draw_colored_polygon(PackedVector2Array([
			ec + Vector2(-13, 0), ec + Vector2(-6, -6), ec + Vector2(0, -8),
			ec + Vector2(6, -6), ec + Vector2(13, 0), ec + Vector2(6, 6),
			ec + Vector2(0, 8), ec + Vector2(-6, 6)
		]), Color(0.96, 0.92, 0.92) if g.eye_moisture > 35.0 else Color(1.0, 0.72, 0.72))
		c.draw_arc(ec + Vector2(0, 7), 15.0, -PI * 0.76, -PI * 0.24, 14, Color(0.08, 0.08, 0.10), 2.0)
		c.draw_arc(ec + Vector2(0, -7), 15.0, PI * 0.24, PI * 0.76, 14, Color(0.08, 0.08, 0.10), 1.6)
		c.draw_circle(ec, 4.6, Color(0.22, 0.58, 0.92))
		c.draw_circle(ec, 2.2, Color.BLACK)
		c.draw_circle(ec + Vector2(-1.5, -1.5), 1.0, Color.WHITE)

	var pr: Rect2 = g.rect_pig
	var pc := Vector2(pr.position.x + 28, pr.position.y + 24)
	var shake := Vector2(randf_range(-1.5, 1.5), 0.0) if g.pig_state == "DEMANDING" else Vector2.ZERO
	var body_col := Color(0.92, 0.14, 0.14) if g.pig_state == "ANGRY" else Color(0.95, 0.60, 0.68)

	c.draw_rect(Rect2(pc.x - 16, pc.y + 10, 32, 4), Color(0.08, 0.08, 0.10))
	c.draw_circle(pc + shake, 12.0, body_col)
	c.draw_colored_polygon(PackedVector2Array([pc + shake + Vector2(-10, -8), pc + shake + Vector2(-13, -16), pc + shake + Vector2(-4, -11)]), body_col.darkened(0.15))
	c.draw_colored_polygon(PackedVector2Array([pc + shake + Vector2(10, -8), pc + shake + Vector2(13, -16), pc + shake + Vector2(4, -11)]), body_col.darkened(0.15))
	c.draw_line(pc + shake + Vector2(-4, -10), pc + shake + Vector2(4, -10), Color(0.15, 0.05, 0.08), 2.0)
	c.draw_circle(pc + shake + Vector2(0, 3), 4.5, body_col.lightened(0.18))
	c.draw_rect(Rect2(pc.x + shake.x - 2.5, pc.y + 2, 1.5, 2.5), Color(0.25, 0.05, 0.08))
	c.draw_rect(Rect2(pc.x + shake.x + 1.0, pc.y + 2, 1.5, 2.5), Color(0.25, 0.05, 0.08))
	if g.pig_state == "ANGRY":
		c.draw_circle(pc + Vector2(-5, -3), 2.2, Color.YELLOW)
		c.draw_circle(pc + Vector2(5, -3), 2.2, Color.YELLOW)
		c.draw_circle(pc + Vector2(-5, -3), 1.0, Color.BLACK)
		c.draw_circle(pc + Vector2(5, -3), 1.0, Color.BLACK)
		c.draw_line(pc + Vector2(-8, -7), pc + Vector2(-2, -5), Color.BLACK, 1.5)
		c.draw_line(pc + Vector2(8, -7), pc + Vector2(2, -5), Color.BLACK, 1.5)
	else:
		c.draw_circle(pc + shake + Vector2(-4.5, -3), 1.6, Color.BLACK)
		c.draw_circle(pc + shake + Vector2(4.5, -3), 1.6, Color.BLACK)

	var ac := Vector2(pr.position.x + 48, pr.position.y + 27) + shake
	c.draw_circle(ac, 6.5, Color(0.85, 0.2, 0.18) if g.pig_state == "DEMANDING" else Color(0.35, 0.38, 0.44))
	c.draw_circle(ac, 4.8, Color(0.95, 0.94, 0.88))
	c.draw_line(ac, ac + Vector2(0, -3.5), Color.BLACK, 1.0)
	c.draw_line(ac, ac + Vector2(2.5, 0), Color.BLACK, 1.0)
	c.draw_circle(ac + Vector2(-4, -6), 2.2, Color(0.85, 0.72, 0.2))
	c.draw_circle(ac + Vector2(4, -6), 2.2, Color(0.85, 0.72, 0.2))

	if g.pig_state == "DEMANDING":
		var txt: String = "КУБИК!" if not g.dice_rolled else ("%d/%d (%ds)" % [g.coins_inserted, g.dice_value, int(ceilf(g.pig_deadline))])
		c.draw_rect(Rect2(pr.position.x - 4, pr.position.y - 12, 66, 12), Color(0.08, 0.04, 0.06, 0.9))
		c.draw_string(font, Vector2(pr.position.x, pr.position.y - 3), txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.85, 0.25))

static func _draw_dashboard_and_dials(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	c.draw_colored_polygon(PackedVector2Array([Vector2(44, g.DASH_TOP_Y), Vector2(436, g.DASH_TOP_Y), Vector2(g.W, 196), Vector2(0, 196)]), Color(0.14, 0.14, 0.17))
	c.draw_line(Vector2(44, g.DASH_TOP_Y), Vector2(436, g.DASH_TOP_Y), Color(0.24, 0.24, 0.28), 2.0)
	c.draw_rect(Rect2(0, 196, g.W, g.H - 196), Color(0.09, 0.09, 0.11))

	c.draw_colored_polygon(PackedVector2Array([Vector2(50, 182), Vector2(158, 182), Vector2(164, 200), Vector2(46, 200)]), Color(0.06, 0.06, 0.08))
	c.draw_rect(Rect2(52, 186, 104, 38), Color(0.04, 0.05, 0.07))

	var spd_c := Vector2(78, 206)
	c.draw_circle(spd_c, 17.0, Color(0.10, 0.12, 0.15))
	c.draw_arc(spd_c, 17.0, 0, TAU, 24, Color(0.4, 0.42, 0.48), 1.5)
	for i in range(7):
		var a: float = lerpf(PI * 0.75, PI * 2.25, float(i) / 6.0)
		c.draw_line(spd_c + Vector2(cos(a), sin(a)) * 12.5, spd_c + Vector2(cos(a), sin(a)) * 16.0, Color(0.85, 0.88, 0.92), 1.0)
	var spd_ang: float = lerpf(PI * 0.75, PI * 2.25, clampf(g.speed / 240.0, 0.0, 1.0))
	c.draw_line(spd_c, spd_c + Vector2(cos(spd_ang), sin(spd_ang)) * 13.0, Color(0.98, 0.3, 0.2), 1.5)
	c.draw_rect(Rect2(spd_c.x - 11, spd_c.y + 4, 22, 10), Color(0.02, 0.05, 0.03))
	c.draw_string(font, Vector2(spd_c.x - 9, spd_c.y + 12), "%3d" % int(g.speed), HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.35, 0.98, 0.45))

	var rpm_c := Vector2(130, 206)
	c.draw_circle(rpm_c, 17.0, Color(0.10, 0.12, 0.15))
	c.draw_arc(rpm_c, 17.0, 0, TAU, 24, Color(0.4, 0.42, 0.48), 1.5)
	c.draw_arc(rpm_c, 14.5, PI * 1.9, PI * 2.25, 8, Color(0.92, 0.18, 0.15), 2.5)
	for i in range(8):
		var a: float = lerpf(PI * 0.75, PI * 2.25, float(i) / 7.0)
		var col := Color(0.95, 0.22, 0.2) if i >= 6 else Color(0.85, 0.88, 0.92)
		c.draw_line(rpm_c + Vector2(cos(a), sin(a)) * 12.5, rpm_c + Vector2(cos(a), sin(a)) * 16.0, col, 1.2)
	var rpm_ang: float = lerpf(PI * 0.75, PI * 2.25, g.rpm)
	c.draw_line(rpm_c, rpm_c + Vector2(cos(rpm_ang), sin(rpm_ang)) * 13.0, Color(0.98, 0.78, 0.2), 1.5)
	c.draw_string(font, Vector2(rpm_c.x - 8, rpm_c.y + 11), "RPM", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.7, 0.75, 0.8))

	if not g.engine_running:
		c.draw_rect(Rect2(96, 187, 16, 8), Color(0.95, 0.15, 0.12))
		c.draw_string(font, Vector2(97, 194), "OFF", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color.WHITE)

static func _draw_wood_stove(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var r: Rect2 = g.rect_stove
	c.draw_rect(r.grow(1.5), Color(0.04, 0.04, 0.05))
	c.draw_rect(r, Color(0.16, 0.15, 0.17))
	var fire_r := Rect2(r.position.x + 5, r.position.y + 8, r.size.x - 10, 32)
	c.draw_rect(fire_r, Color(0.05, 0.03, 0.03))
	if g.stove_fuel > 0.0:
		var fh: float = clampf(g.stove_fuel / 100.0, 0.15, 1.0) * 26.0
		var flick: float = sin(g.wobble_t * 16.0) * 3.0
		c.draw_rect(Rect2(fire_r.position.x + 2, fire_r.end.y - fh, fire_r.size.x - 4, fh), Color(0.92, 0.32, 0.08))
		c.draw_rect(Rect2(fire_r.position.x + 6, fire_r.end.y - fh * 0.7 + flick * 0.4, fire_r.size.x - 12, fh * 0.7), Color(1.0, 0.78, 0.18))
	for i in range(4):
		var lx: float = fire_r.position.x + 4 + i * 7
		c.draw_line(Vector2(lx, fire_r.position.y), Vector2(lx, fire_r.end.y), Color(0.12, 0.12, 0.14), 1.5)
	c.draw_rect(Rect2(r.position.x + 5, r.position.y + 44, (r.size.x - 10) * (g.stove_fuel / 100.0), 4), Color(0.95, 0.45, 0.15))
	c.draw_string(font, Vector2(r.position.x + 6, r.end.y - 3), "ПЕЧЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	if g.dragging_wood:
		c.draw_rect(r.grow(2.0), Color(1.0, 0.8, 0.25, 0.8), false, 2.0)

static func _draw_steering_wheel(c: CanvasItem, g: Node) -> void:
	var ctr: Vector2 = g.wheel_center + (Vector2(0, 8) if g.wheel_broken else Vector2.ZERO)
	var r: float = g.wheel_radius
	var ang: float = g.steer_angle * 1.45
	c.draw_arc(ctr + Vector2(2, 3), r, 0, TAU, 28, Color(0.0, 0.0, 0.0, 0.45), 8.0)
	for base_a: float in [0.0, PI, PI * 0.5]:
		var a: float = base_a + ang
		var dir := Vector2(cos(a), sin(a))
		var perp := Vector2(-dir.y, dir.x)
		c.draw_colored_polygon(PackedVector2Array([
			ctr + dir * 10.0 + perp * 4.0, ctr + dir * (r - 4.0) + perp * 2.5,
			ctr + dir * (r - 4.0) - perp * 2.5, ctr + dir * 10.0 - perp * 4.0
		]), Color(0.16, 0.16, 0.19))
	if g.wheel_broken:
		c.draw_arc(ctr, r, 0.3, TAU - 0.6, 26, Color(0.12, 0.10, 0.12), 7.5)
		c.draw_string(ThemeDB.fallback_font, ctr + Vector2(-24, -4), "СЛОМАН!", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.2, 0.2))
	else:
		c.draw_arc(ctr, r, 0, TAU, 32, Color(0.09, 0.09, 0.11), 8.5)
		c.draw_arc(ctr, r, 0, TAU, 32, Color(0.18, 0.18, 0.21), 5.5)
		var top_a: float = -PI * 0.5 + ang
		var m_dir := Vector2(cos(top_a), sin(top_a))
		c.draw_line(ctr + m_dir * (r - 3.5), ctr + m_dir * (r + 3.5), Color(0.85, 0.2, 0.18), 3.0)
	c.draw_circle(ctr, 11.5, Color(0.12, 0.12, 0.14))
	c.draw_circle(ctr, 9.0, Color(0.18, 0.18, 0.21))
	c.draw_circle(ctr, 3.0, Color(0.75, 0.62, 0.22))

static func _draw_ignition_key(c: CanvasItem, g: Node) -> void:
	var ctr: Vector2 = g.rect_key.get_center()
	c.draw_circle(ctr, 9.0, Color(0.28, 0.30, 0.34))
	c.draw_circle(ctr, 6.5, Color(0.10, 0.10, 0.12))
	var rot: float = 0.8 if g.engine_running else (1.4 if g.crank_timer > 0.0 else 0.0)
	c.draw_set_transform(ctr, rot, Vector2.ONE)
	c.draw_rect(Rect2(-2, -11, 4, 14), Color(0.75, 0.78, 0.84))
	c.draw_rect(Rect2(-5, 2, 10, 8), Color(0.12, 0.12, 0.15))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	if not g.engine_running:
		c.draw_arc(ctr, 12.0, 0, TAU, 16, Color(0.98, 0.3, 0.2, 0.5 + 0.5 * sin(g.wobble_t * 12.0)), 1.5)
		var lbl: String = "НЕТ БЕНЗ" if g.fuel <= 0.0 else "КЛЮЧ!"
		c.draw_string(ThemeDB.fallback_font, Vector2(138, 260), lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.98, 0.35, 0.25))

static func _draw_iron_shifter(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var r: Rect2 = g.shifter_rect
	c.draw_rect(r.grow(2.0), Color(0.05, 0.05, 0.07))
	c.draw_rect(r, Color(0.32, 0.34, 0.38))
	c.draw_rect(Rect2(r.position.x + 2, r.position.y + 2, r.size.x - 4, r.size.y - 4), Color(0.22, 0.24, 0.28))
	c.draw_line(Vector2(g.COL_XS[0], g.Y_MID), Vector2(g.COL_XS[2], g.Y_MID), Color(0.03, 0.03, 0.04), 5.0)
	for i in range(3):
		var by: float = g.Y_BOT if i < 2 else g.Y_MID + 10.0
		c.draw_line(Vector2(g.COL_XS[i], g.Y_TOP), Vector2(g.COL_XS[i], by), Color(0.03, 0.03, 0.04), 5.0)
	c.draw_string(font, Vector2(194, 203), "1", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	c.draw_string(font, Vector2(194, 259), "2", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	c.draw_string(font, Vector2(214, 203), "3", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	c.draw_string(font, Vector2(214, 259), "4", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	c.draw_string(font, Vector2(234, 203), "5", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.WHITE)
	var rp: Vector2 = g.gear_slots[-1]
	c.draw_line(rp + Vector2(-6, -5), rp + Vector2(6, 5), Color(0.9, 0.16, 0.14), 2.0)
	c.draw_line(rp + Vector2(6, -5), rp + Vector2(-6, 5), Color(0.9, 0.16, 0.14), 2.0)
	c.draw_string(font, Vector2(234, 259), "R", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.92, 0.2, 0.2))

	var shake := Vector2(randf_range(-2, 2), randf_range(-2, 2)) if g.reverse_jam_timer > 0.0 else Vector2.ZERO
	var knob: Vector2 = g.shifter_knob_pos + shake
	c.draw_circle(knob + Vector2(1, 2), 8.5, Color(0.0, 0.0, 0.0, 0.5))
	c.draw_circle(knob, 8.0, Color(0.52, 0.55, 0.60))
	c.draw_circle(knob + Vector2(-2, -2), 4.0, Color(0.82, 0.86, 0.92))
	c.draw_string(font, knob + Vector2(-3, 3), "N" if g.gear == 0 else str(g.gear), HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.08, 0.08, 0.10))

static func _draw_pedals_or_fuel_hatch(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var bay: Rect2 = g.rect_fuel_hatch
	var ha: float = g.hatch_anim # 0.0 = педали, 1.0 = топливный лючок
	var ease_ha: float = ha * ha * (3.0 - 2.0 * ha)

	c.draw_rect(bay, Color(0.03, 0.03, 0.04))

	# 1. Педали (уезжают вправо при ease_ha -> 1.0)
	if ease_ha < 0.99:
		var p_dx: float = ease_ha * bay.size.x

		# Тормоз
		var b_off: float = 3.0 if g.touch_brake else 0.0
		var br_raw := Rect2(g.rect_brake.position.x + 2 + p_dx, g.rect_brake.position.y + 4 + b_off, g.rect_brake.size.x - 4, 20)
		var b_cx: float = br_raw.get_center().x
		if b_cx >= bay.position.x + 2.0 and b_cx <= bay.end.x - 2.0:
			c.draw_line(Vector2(b_cx, 190), Vector2(b_cx, br_raw.position.y + 4), Color(0.45, 0.48, 0.52), 4.0)
		var br := br_raw.intersection(bay)
		if br.has_area():
			c.draw_rect(br, Color(0.42, 0.44, 0.48), false, 1.0)
			c.draw_rect(br, Color(0.28, 0.14, 0.14) if g.touch_brake else Color(0.14, 0.14, 0.16))
			for i in range(6):
				var lx: float = br_raw.position.x + 4 + i * 6.5
				if lx >= bay.position.x + 1.0 and lx <= bay.end.x - 1.0:
					c.draw_line(Vector2(lx, br.position.y + 2), Vector2(lx, br.end.y - 2), Color(0.06, 0.06, 0.08), 2.0)

		# Газ
		var g_off: float = 3.0 if (g.touch_gas or g.brick_on_gas) else 0.0
		var gr_raw := Rect2(g.rect_gas.position.x + 7 + p_dx, g.rect_gas.position.y + 2 + g_off, 28, 36 - g_off)
		var g_cx: float = gr_raw.get_center().x
		if g_cx >= bay.position.x + 2.0 and g_cx <= bay.end.x - 2.0:
			c.draw_line(Vector2(g_cx, 220), Vector2(g_cx, gr_raw.position.y + 4), Color(0.45, 0.48, 0.52), 3.5)
		var gr := gr_raw.intersection(bay)
		if gr.has_area():
			c.draw_rect(gr, Color(0.42, 0.44, 0.48), false, 1.0)
			c.draw_rect(gr, Color(0.16, 0.28, 0.18) if (g.touch_gas or g.brick_on_gas) else Color(0.13, 0.13, 0.15))
			if gr.size.x > 6.0:
				for i in range(5):
					var ly: float = gr.position.y + 4 + i * 6.5
					if ly < gr.end.y - 2:
						c.draw_line(Vector2(gr.position.x + 3, ly), Vector2(gr.end.x - 3, ly), Color(0.05, 0.05, 0.06), 2.0)

		# Кирпич на газе (уезжает вместе с педалью)
		if g.brick_on_gas:
			var brick_r := Rect2(g.rect_gas.position.x + 1 + p_dx, g.rect_gas.position.y + 8, 40, 20).intersection(bay)
			if brick_r.size.x > 4.0:
				draw_brick(c, brick_r)

	# 2. Топливный лючок (выезжает слева направо при ease_ha -> 1.0)
	if ease_ha > 0.01:
		var h_dx: float = (ease_ha - 1.0) * bay.size.x
		var hb_raw := Rect2(bay.position.x + h_dx, bay.position.y, bay.size.x, bay.size.y)
		var hb := hb_raw.intersection(bay)
		if hb.has_area():
			c.draw_rect(hb, Color(0.16, 0.17, 0.20))
			c.draw_rect(hb, Color(0.45, 0.48, 0.54), false, 1.5)
			var door := Rect2(hb_raw.position.x + 2, hb_raw.position.y + 4, 8, hb_raw.size.y - 8).intersection(bay)
			if door.has_area():
				c.draw_rect(door, Color(0.28, 0.30, 0.34))

			var neck_c := Vector2(hb_raw.get_center().x + 4, hb_raw.get_center().y + 4)
			if neck_c.x - 14.0 >= bay.position.x:
				c.draw_circle(neck_c, 16.0, Color(0.08, 0.08, 0.10))
				c.draw_arc(neck_c, 16.0, 0, TAU, 20, Color(0.95, 0.80, 0.25) if g.pouring_fuel else Color(0.58, 0.60, 0.66), 2.5)
				c.draw_circle(neck_c, 11.0, Color(0.02, 0.02, 0.03))

		if ease_ha > 0.80:
			c.draw_string(font, Vector2(bay.position.x + 10, bay.position.y + 13), "ЛЕЙ СЮДА", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.98, 0.82, 0.25))
			var put_r: Rect2 = g.rect_put_canister_away
			c.draw_rect(put_r, Color(0.32, 0.16, 0.16))
			c.draw_rect(put_r, Color(0.85, 0.45, 0.42), false, 1.0)
			c.draw_string(font, Vector2(put_r.position.x + 10, put_r.position.y + 10), "УБРАТЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)

static func _draw_passenger_seat_and_beer(c: CanvasItem, g: Node) -> void:
	c.draw_colored_polygon(PackedVector2Array([Vector2(328, 194), Vector2(468, 184), Vector2(476, 232), Vector2(324, 232)]), Color(0.18, 0.14, 0.13))
	c.draw_colored_polygon(PackedVector2Array([Vector2(322, 228), Vector2(478, 228), Vector2(480, 270), Vector2(318, 270)]), Color(0.14, 0.11, 0.10))

	var fl := Vector2(342, 212)
	var fr := Vector2(458, 212)
	var bl := Vector2(354, 198)
	var br := Vector2(450, 198)
	var bottom_y: float = 266.0

	c.draw_colored_polygon(PackedVector2Array([bl, br, Vector2(br.x, bottom_y - 8), Vector2(bl.x, bottom_y - 8)]), Color(0.24, 0.14, 0.07))
	c.draw_colored_polygon(PackedVector2Array([fl, bl, Vector2(bl.x, bottom_y - 8), Vector2(fl.x, bottom_y)]), Color(0.32, 0.19, 0.09))
	c.draw_colored_polygon(PackedVector2Array([fr, br, Vector2(br.x, bottom_y - 8), Vector2(fr.x, bottom_y)]), Color(0.28, 0.16, 0.08))

	for i in range(4):
		if i < g.bottles_left - 4:
			draw_bottle(c, Vector2(368 + i * 23, 210), 0.85, 0.0, 1.0)
	for i in range(4):
		if i < min(4, g.bottles_left):
			draw_bottle(c, Vector2(360 + i * 26, 222), 0.96, 0.0, 1.0)

	for py: float in [214.0, 232.0, 250.0]:
		c.draw_rect(Rect2(fl.x, py, fr.x - fl.x, 13.0), Color(0.48, 0.30, 0.14))
		c.draw_line(Vector2(fl.x, py), Vector2(fr.x, py), Color(0.62, 0.42, 0.22), 1.5)
	c.draw_rect(Rect2(fl.x, 212, 8, 54), Color(0.42, 0.25, 0.11))
	c.draw_rect(Rect2(fr.x - 8, 212, 8, 54), Color(0.42, 0.25, 0.11))

	var font := ThemeDB.fallback_font
	if g.bottles_left <= 0:
		c.draw_string(font, Vector2(356, 242), "ЗАЖМИ: НОВЫЙ", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.85, 0.25))
		if g.beer_reload_progress > 0.0:
			c.draw_rect(Rect2(354, 248, 92, 6), Color(0.1, 0.1, 0.12))
			c.draw_rect(Rect2(354, 248, 92.0 * g.beer_reload_progress, 6), Color(0.35, 0.95, 0.4))
	else:
		c.draw_string(font, Vector2(380, 242), "ПИВО", HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.22, 0.11, 0.04))

static func draw_bottle(c: CanvasItem, pos: Vector2, scale_f: float, rot: float, fill: float) -> void:
	c.draw_set_transform(pos, rot, Vector2(scale_f, scale_f))
	c.draw_rect(Rect2(-7, -8, 14, 32), Color(0.10, 0.38, 0.16))
	c.draw_colored_polygon(PackedVector2Array([Vector2(-7, -8), Vector2(-3.5, -16), Vector2(3.5, -16), Vector2(7, -8)]), Color(0.11, 0.42, 0.18))
	c.draw_rect(Rect2(-3.5, -24, 7, 9), Color(0.12, 0.44, 0.19))
	if fill > 0.05:
		var lh: float = 24.0 * fill
		c.draw_rect(Rect2(-5.5, 22 - lh, 11, lh), Color(0.55, 0.35, 0.06, 0.55))
	c.draw_rect(Rect2(-4, -27, 8, 3.5), Color(0.92, 0.76, 0.22))
	c.draw_rect(Rect2(-6.5, -2, 13, 15), Color(0.95, 0.91, 0.78))
	c.draw_rect(Rect2(-6.5, -2, 13, 2.5), Color(0.78, 0.16, 0.14))
	c.draw_rect(Rect2(-6.5, 10.5, 13, 2.5), Color(0.78, 0.16, 0.14))
	c.draw_string(ThemeDB.fallback_font, Vector2(-5.5, 7.5), "ПИВ", HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color(0.12, 0.10, 0.08))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func draw_log(c: CanvasItem, pos: Vector2, rot: float) -> void:
	c.draw_set_transform(pos, rot, Vector2.ONE)
	c.draw_rect(Rect2(-24, -7, 48, 14), Color(0.44, 0.26, 0.12))
	c.draw_line(Vector2(-22, -2), Vector2(22, -2), Color(0.30, 0.16, 0.07), 2.0)
	c.draw_line(Vector2(-22, 3), Vector2(22, 3), Color(0.30, 0.16, 0.07), 1.5)
	c.draw_circle(Vector2(24, 0), 7.0, Color(0.76, 0.58, 0.36))
	c.draw_circle(Vector2(24, 0), 3.5, Color(0.58, 0.40, 0.20))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

static func draw_realistic_arm(c: CanvasItem, target_hand: Vector2) -> void:
	var shoulder := Vector2(355, 295)
	var elbow := shoulder.lerp(target_hand, 0.48) + Vector2(24, 22)
	c.draw_line(shoulder, elbow, Color(0.14, 0.18, 0.25), 20.0)
	c.draw_line(elbow, target_hand + Vector2(10, 8), Color(0.18, 0.22, 0.30), 15.0)
	c.draw_circle(target_hand + Vector2(10, 8), 7.5, Color(0.10, 0.12, 0.16))
	var dir := (target_hand - elbow).normalized()
	var perp := Vector2(-dir.y, dir.x)
	c.draw_circle(target_hand, 8.5, Color(0.86, 0.67, 0.53))
	c.draw_circle(target_hand - dir * 2.0, 6.5, Color(0.90, 0.72, 0.58))
	c.draw_line(target_hand + perp * 5.0, target_hand + dir * 7.0 + perp * 7.0, Color(0.84, 0.64, 0.50), 4.0)
	for i in range(4):
		var off: float = -5.0 + float(i) * 3.2
		var f_start := target_hand + perp * off
		var f_end := f_start + dir * (9.5 - absf(float(i) - 1.5) * 1.2)
		c.draw_line(f_start, f_end, Color(0.82, 0.62, 0.48), 3.0)

static func draw_cig_and_hand(c: CanvasItem, g: Node) -> void:
	# Большая сигарета во рту и падающий бычок
	if g.cig_falling:
		_draw_small_cig(c, g, g.cig_fall_pos, g.cig_fall_rot)
	if g.cig_in_mouth:
		var base := Vector2(226, 274)
		var full_tip := Vector2(214, 204)
		var mid := base.lerp(full_tip, 0.36)
		var tip := mid.lerp(full_tip, clampf(g.cig_length, 0.04, 1.0))
		var dir := (full_tip - base).normalized()
		var perp := Vector2(-dir.y, dir.x)
		c.draw_colored_polygon(PackedVector2Array([base - perp * 11.0, base + perp * 11.0, mid + perp * 8.5, mid - perp * 8.5]), Color(0.86, 0.56, 0.20))
		var ash_start := mid.lerp(tip, 0.82)
		c.draw_colored_polygon(PackedVector2Array([mid - perp * 8.5, mid + perp * 8.5, ash_start + perp * 6.5, ash_start - perp * 6.5]), Color(0.95, 0.94, 0.91))
		c.draw_colored_polygon(PackedVector2Array([ash_start - perp * 6.5, ash_start + perp * 6.5, tip + perp * 5.5, tip - perp * 5.5]), Color(0.32, 0.30, 0.30))
		c.draw_circle(tip, 5.5, Color(1.0, 0.35, 0.08, 0.85))
		c.draw_circle(tip, 9.0, Color(1.0, 0.45, 0.1, 0.25))
		c.draw_string(ThemeDB.fallback_font, Vector2(182, 196), "УБЕРИ ПАЛЬЦЕМ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(1.0, 0.88, 0.35))

	# Дым
	for sp: Dictionary in g.smoke_particles:
		var a: float = clampf(float(sp["life"]) * 0.18, 0.0, 0.22)
		c.draw_circle(Vector2(float(sp["x"]), float(sp["y"])), float(sp["r"]), Color(0.86, 0.88, 0.92, a))

	# Рука держит канистру носиком влево-вниз, струя льётся сразу из носика
	if g.holding_canister:
		var cpos: Vector2 = g.canister_pos
		var crot: float = -1.15 if g.canister_tilted else -0.18
		if g.canister_tilted:
			var stream_col := Color(0.98, 0.78, 0.18, 0.92) if g.pouring_fuel else Color(0.85, 0.62, 0.15, 0.65)
			c.draw_line(g.stream_origin, g.stream_hit, stream_col, 4.0)
			if g.pouring_fuel:
				c.draw_circle(g.stream_hit, 3.0 + sin(g.wobble_t * 20.0), stream_col)
		draw_fuel_canister(c, cpos, crot, 1.08, true)
		draw_realistic_arm(c, cpos + Vector2(10, 6))
		if not g.dragging_canister:
			c.draw_string(ThemeDB.fallback_font, cpos + Vector2(-24, -22), "ТАЩИ К БАКУ", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(1.0, 0.88, 0.35))
		return

	if g.dragging_wood:
		draw_log(c, g.wood_drag_pos, -0.25)
		draw_realistic_arm(c, g.wood_drag_pos)
		return

	if g.wipe_touch_id != -2 and g.is_inside_windshield(g.wipe_pos.x, g.wipe_pos.y):
		draw_realistic_arm(c, g.wipe_pos)
		return

	if g.beer_reload_touch_id != -2 and g.bottles_left <= 0:
		draw_realistic_arm(c, Vector2(396, 224))
		return

	if g.hand_mode == "IDLE":
		return

	var font := ThemeDB.fallback_font
	match g.hand_mode:
		"BEER_DRINK":
			var t: float = g.hand_t
			if t < 0.28:
				var k: float = t / 0.28
				var p := Vector2(390, 218).lerp(Vector2(242, 178), k)
				draw_bottle(c, p, lerpf(1.0, 2.2, k), lerpf(0.0, -0.4, k), 1.0)
				draw_realistic_arm(c, p + Vector2(6, 10))
			elif t < 0.78:
				var k: float = (t - 0.28) / 0.50
				var p := Vector2(242, 178 + sin(k * PI * 6.0) * 4.0)
				draw_bottle(c, p, 2.25, lerpf(-0.4, -1.85, minf(1.0, k * 2.2)), maxf(0.0, 1.0 - k))
				draw_realistic_arm(c, p + Vector2(10, 14))
			else:
				var k: float = (t - 0.78) / 0.47
				var bp := Vector2(242, 172).lerp(Vector2(470, 128), k) + Vector2(0, -sin(k * PI) * 42.0)
				draw_bottle(c, bp, lerpf(2.0, 0.35, k), -1.85 + k * 11.0, 0.0)
				draw_realistic_arm(c, Vector2(242, 178).lerp(Vector2(392, 145), minf(1.0, k * 1.8)))
		"CIG_GRAB":
			var k: float = minf(1.0, g.hand_t / 0.42)
			var p := Vector2(294, 28).lerp(Vector2(224, 212), k)
			_draw_small_cig(c, g, p + Vector2(-8, -2), -0.2)
			draw_realistic_arm(c, p)
		"CIG_PULL_OUT":
			var k: float = minf(1.0, g.hand_t / 0.26)
			var p := Vector2(222, 210).lerp(Vector2(296, 194), k)
			_draw_small_cig(c, g, p + Vector2(-6, -4), -0.35)
			draw_realistic_arm(c, p)
		"CIG_HELD_OUT":
			var p := Vector2(296, 194)
			_draw_small_cig(c, g, p + Vector2(-6, -4), -0.35)
			draw_realistic_arm(c, p)
			c.draw_string(font, Vector2(268, 174), "В РОТ (%d/3)" % g.cig_puffs_done, HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.75, 0.95, 0.8))
		"CIG_PUT_BACK":
			var k: float = minf(1.0, g.hand_t / 0.25)
			var p := Vector2(296, 194).lerp(Vector2(222, 210), k)
			_draw_small_cig(c, g, p + Vector2(-6, -4), lerpf(-0.35, 0.15, k))
			draw_realistic_arm(c, p)
		"CIG_FLICK":
			var k: float = minf(1.0, g.hand_t / 0.35)
			_draw_small_cig(c, g, Vector2(296, 194).lerp(Vector2(472, 128), k), k * 9.0)
			draw_realistic_arm(c, Vector2(345, 168))

static func _draw_small_cig(c: CanvasItem, g: Node, pos: Vector2, rot: float) -> void:
	var paper_len: float = 19.0 * clampf(g.cig_length, 0.05, 1.0)
	c.draw_set_transform(pos, rot, Vector2.ONE)
	c.draw_rect(Rect2(0, -2.5, 11, 5), Color(0.86, 0.58, 0.22))
	c.draw_rect(Rect2(11, -2.5, paper_len, 5), Color(0.95, 0.94, 0.92))
	c.draw_rect(Rect2(11 + paper_len, -2.5, 4, 5), Color(0.98, 0.35, 0.10))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
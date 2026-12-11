extends RefCounted

const Cockpit := preload("res://scripts/game/cockpit_renderer.gd")

static func draw_front_world(c: CanvasItem, g: Node) -> void:
	_draw_biome_horizon(c, g)

	var ground_col := Color(0.12, 0.14, 0.20)
	if g.current_biome == 1: ground_col = Color(0.11, 0.10, 0.11)
	elif g.current_biome == 2: ground_col = Color(0.18, 0.22, 0.28)
	elif g.current_biome == 3: ground_col = Color(0.03, 0.06, 0.14)
	c.draw_rect(Rect2(0, g.HORIZON_Y, g.W, g.ROAD_BOTTOM_Y - g.HORIZON_Y), ground_col)

	if g.current_biome == 3:
		for i in range(10):
			var wy: float = g.HORIZON_Y + 6.0 + float(i) * 5.5
			var wx: float = fmod(float(i * 61) + g.wobble_t * 14.0, g.W)
			c.draw_line(Vector2(wx, wy), Vector2(wx + 24.0, wy), Color(0.22, 0.36, 0.62, 0.35), 1.5)

	# 8-полосная трасса (-4.0 .. +4.0)
	c.draw_colored_polygon(PackedVector2Array([
		g._project(-4.0, 0.0), g._project(4.0, 0.0),
		g._project(4.0, 1.0), g._project(-4.0, 1.0)
	]), Color(0.08, 0.08, 0.11))

	# Наши фары
	var beam_l_far: Vector2 = g._project(g.car_x - 0.55, 0.42)
	var beam_r_far: Vector2 = g._project(g.car_x + 0.55, 0.42)
	var beam_c_far: Vector2 = g._project(g.car_x, 0.35)
	c.draw_colored_polygon(PackedVector2Array([Vector2(145, g.ROAD_BOTTOM_Y), Vector2(215, g.ROAD_BOTTOM_Y), beam_c_far, beam_l_far]), Color(1.0, 0.96, 0.75, 0.14))
	c.draw_colored_polygon(PackedVector2Array([Vector2(265, g.ROAD_BOTTOM_Y), Vector2(335, g.ROAD_BOTTOM_Y), beam_r_far, beam_c_far]), Color(1.0, 0.96, 0.75, 0.14))

	# Световые пятна фонарей
	for lz: float in g.lamps:
		if lz <= 0.06 or lz > 1.05: continue
		var p: float = pow(lz, 2.3)
		for side: float in [-3.2, 3.2]:
			var pool_c: Vector2 = g._project(side, lz)
			var rx: float = lerpf(6.0, 82.0, p)
			var ry: float = lerpf(2.0, 22.0, p)
			c.draw_colored_polygon(PackedVector2Array([
				pool_c + Vector2(-rx, 0), pool_c + Vector2(0, -ry),
				pool_c + Vector2(rx, 0), pool_c + Vector2(0, ry)
			]), Color(1.0, 0.85, 0.42, 0.15))

	# Разметка 8 полос
	c.draw_line(g._project(-0.03, 0.0), g._project(-0.03, 1.0), Color(0.92, 0.76, 0.2), 1.5)
	c.draw_line(g._project(0.03, 0.0), g._project(0.03, 1.0), Color(0.92, 0.76, 0.2), 1.5)
	for lane_line: float in [-3.0, -2.0, -1.0, 1.0, 2.0, 3.0]:
		for s in range(7):
			var z1: float = fmod(s / 7.0 + g.stripe_offset / 7.0, 1.0)
			var z2: float = minf(1.0, z1 + 0.07)
			if z2 > z1:
				c.draw_line(g._project(lane_line, z1), g._project(lane_line, z2), Color(0.72, 0.75, 0.82, 0.65), 1.5)

	# Отбойники (продлены до z = 1.35 под торпедо)
	var rail_top_col := Color(0.55, 0.35, 0.28) if g.current_biome == 1 else (Color(0.72, 0.24, 0.20) if g.current_biome == 3 else Color(0.42, 0.45, 0.52))
	for side: float in [-4.12, 4.12]:
		var b0: Vector2 = g._project(side, 0.01)
		var b1: Vector2 = g._project(side, 1.35)
		var h1: float = lerpf(2.5, 20.0, pow(1.35, 2.3))
		for s in range(11):
			var z: float = fmod(s / 11.0 + g.stripe_offset / 11.0, 1.0) * 1.35
			if z < 0.03: continue
			var bp: Vector2 = g._project(side, z)
			var ph: float = lerpf(2.5, 20.0, pow(z, 2.3))
			c.draw_line(bp, Vector2(bp.x, bp.y - ph), Color(0.28, 0.30, 0.35), maxf(1.0, z * 3.0))
		c.draw_line(Vector2(b0.x, b0.y - 2.5), Vector2(b1.x, b1.y - h1 * 0.9), rail_top_col, 2.0)
		c.draw_line(Vector2(b0.x, b0.y - 1.2), Vector2(b1.x, b1.y - h1 * 0.5), Color(0.32, 0.35, 0.40), 1.5)

	# Придорожные объекты биома
	for lz: float in g.lamps:
		if lz <= 0.04 or lz > 1.08: continue
		var p: float = pow(lz, 2.3)
		var lh: float = lerpf(12.0, 96.0, p)
		var arm_w: float = lerpf(4.0, 40.0, p)
		for side: float in [-4.28, 4.28]:
			var base: Vector2 = g._project(side, lz)
			var top := Vector2(base.x, base.y - lh)
			var inward: float = 1.0 if side < 0.0 else -1.0
			if g.current_biome == 2:
				var tw: float = lerpf(6.0, 36.0, p)
				c.draw_line(base, Vector2(base.x, base.y - lh * 0.25), Color(0.25, 0.16, 0.10), maxf(2.0, lz * 5.0))
				c.draw_colored_polygon(PackedVector2Array([Vector2(base.x - tw, base.y - lh * 0.2), Vector2(base.x + tw, base.y - lh * 0.2), top]), Color(0.05, 0.16, 0.11))
				c.draw_colored_polygon(PackedVector2Array([Vector2(base.x - tw * 0.5, base.y - lh * 0.6), Vector2(base.x + tw * 0.5, base.y - lh * 0.6), top]), Color(0.85, 0.92, 0.98, 0.75))
			elif g.current_biome == 3:
				c.draw_line(base, Vector2(base.x, base.y - lh * 1.35), Color(0.58, 0.18, 0.16), maxf(2.5, lz * 7.0))
				c.draw_line(Vector2(base.x, base.y - lh * 1.25), g._project(side, maxf(0.02, lz - 0.25)), Color(0.45, 0.48, 0.54, 0.75), 1.2)
				c.draw_circle(Vector2(base.x, base.y - lh * 1.35), maxf(1.5, lz * 3.0), Color(1.0, 0.2, 0.15))
			else:
				var head := Vector2(top.x + inward * arm_w, top.y + lh * 0.06)
				c.draw_line(base, top, Color(0.05, 0.05, 0.07), maxf(1.5, lz * 5.0))
				c.draw_line(top, head, Color(0.05, 0.05, 0.07), maxf(1.2, lz * 3.5))
				c.draw_rect(Rect2(head.x - 4.0 * lz, head.y - 2.0, 8.0 * lz, 4.0 * lz), Color(0.03, 0.03, 0.04))
				var road_hit: Vector2 = g._project(side + inward * 1.1, lz)
				var cone_w: float = lerpf(5.0, 52.0, p)
				var lamp_col := Color(1.0, 0.65, 0.25, 0.14) if g.current_biome == 1 else Color(1.0, 0.88, 0.48, 0.13)
				c.draw_colored_polygon(PackedVector2Array([head, Vector2(road_hit.x - cone_w, road_hit.y), Vector2(road_hit.x + cone_w, road_hit.y)]), lamp_col)
				c.draw_circle(head + Vector2(0, 2), maxf(1.2, lz * 3.5), Color(1.0, 0.94, 0.65))

	# Трафик
	g.traffic.sort_custom(func(a: Dictionary, b: Dictionary): return float(a["z"]) < float(b["z"]))
	for t: Dictionary in g.traffic:
		_draw_traffic_car(c, g, t)

	for f: Dictionary in g.snow:
		c.draw_rect(Rect2(float(f["x"]), float(f["y"]), float(f["s"]), float(f["s"])), Color(0.92, 0.96, 1.0, 0.85))

static func _draw_biome_horizon(c: CanvasItem, g: Node) -> void:
	match g.current_biome:
		0:
			c.draw_rect(Rect2(0, g.TOP_THIRD_Y - 12.0, g.W, g.HORIZON_Y - g.TOP_THIRD_Y + 12.0), Color(0.03, 0.04, 0.10))
			for b: Dictionary in g.buildings:
				var bx: float = b["x"]
				var bw: float = b["w"]
				var bh: float = b["h"]
				c.draw_rect(Rect2(bx, g.HORIZON_Y - bh, bw, bh), Color(0.07, 0.08, 0.15))
				var wins: Array = b["wins"]
				for wpos_var in wins:
					var wpos: Vector2 = wpos_var
					c.draw_rect(Rect2(bx + wpos.x, g.HORIZON_Y - bh + wpos.y, 2, 2), Color(0.95, 0.85, 0.45, 0.7))
		1:
			c.draw_rect(Rect2(0, g.TOP_THIRD_Y - 12.0, g.W, g.HORIZON_Y - g.TOP_THIRD_Y + 12.0), Color(0.09, 0.05, 0.06))
			c.draw_rect(Rect2(0, g.HORIZON_Y - 16.0, g.W, 16.0), Color(0.22, 0.11, 0.06, 0.45))
			for i in range(9):
				var fx: float = float(i) * 56.0
				c.draw_rect(Rect2(fx, g.HORIZON_Y - 22.0, 44.0, 22.0), Color(0.08, 0.06, 0.07))
				c.draw_rect(Rect2(fx + 10.0, g.HORIZON_Y - 40.0, 6.0, 18.0), Color(0.11, 0.08, 0.09))
				if int(g.wobble_t * 2.5 + float(i)) % 2 == 0:
					c.draw_circle(Vector2(fx + 13.0, g.HORIZON_Y - 41.0), 1.5, Color(1.0, 0.15, 0.12))
				c.draw_circle(Vector2(fx + 17.0 + sin(g.wobble_t + float(i)) * 4.0, g.HORIZON_Y - 46.0), 5.0, Color(0.22, 0.18, 0.18, 0.45))
		2:
			c.draw_rect(Rect2(0, g.TOP_THIRD_Y - 12.0, g.W, g.HORIZON_Y - g.TOP_THIRD_Y + 12.0), Color(0.02, 0.06, 0.10))
			for i in range(28):
				var tx: float = float(i) * 18.0
				var th: float = 16.0 + float((i * 11) % 18)
				c.draw_colored_polygon(PackedVector2Array([Vector2(tx - 10.0, g.HORIZON_Y), Vector2(tx + 10.0, g.HORIZON_Y), Vector2(tx, g.HORIZON_Y - th)]), Color(0.04, 0.10, 0.09))
				c.draw_colored_polygon(PackedVector2Array([Vector2(tx - 5.0, g.HORIZON_Y - th * 0.55), Vector2(tx + 5.0, g.HORIZON_Y - th * 0.55), Vector2(tx, g.HORIZON_Y - th)]), Color(0.75, 0.85, 0.92, 0.45))
		3:
			c.draw_rect(Rect2(0, g.TOP_THIRD_Y - 12.0, g.W, g.HORIZON_Y - g.TOP_THIRD_Y + 12.0), Color(0.02, 0.03, 0.09))
			for i in range(24):
				var sx: float = fmod(float(i * 73), g.W)
				var sy: float = g.TOP_THIRD_Y + fmod(float(i * 19), 26.0)
				c.draw_rect(Rect2(sx, sy, 1.5, 1.5), Color(0.9, 0.94, 1.0, 0.7))

static func _draw_traffic_car(c: CanvasItem, g: Node, t: Dictionary) -> void:
	var z: float = t["z"]
	if z <= 0.01 or z > 1.28: return
	var p: float = pow(z, 2.3)
	var pos: Vector2 = g._project(float(t["lane"]), z)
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

	var rel_x: float = float(t["lane"]) - g.car_x
	var side_dx: float = clampf(-rel_x * cw * 0.14, -cw * 0.24, cw * 0.24)
	var side_dy: float = -absf(side_dx) * 0.22

	c.draw_colored_polygon(PackedVector2Array([
		Vector2(x0 - cw * 0.04, y_ground + 1.0), Vector2(x1 + cw * 0.04, y_ground + 1.0),
		Vector2(x1 + side_dx, y_ground + side_dy), Vector2(x0 + side_dx, y_ground + side_dy)
	]), Color(0.0, 0.0, 0.0, 0.50))

	var tw: float = cw * 0.18
	var th: float = cw * 0.14
	c.draw_rect(Rect2(x0 + cw * 0.06, y_ground - th, tw, th), Color(0.05, 0.05, 0.06))
	c.draw_rect(Rect2(x1 - cw * 0.06 - tw, y_ground - th, tw, th), Color(0.05, 0.05, 0.06))

	if absf(side_dx) > 1.4:
		var sx: float = x0 if side_dx < 0.0 else x1
		var fx: float = sx + side_dx
		var cab_inset: float = cw * (0.14 if kind == "sedan" else 0.09)
		var csx: float = (x0 + cab_inset) if side_dx < 0.0 else (x1 - cab_inset)
		var cfx: float = csx + side_dx * 0.85

		c.draw_colored_polygon(PackedVector2Array([Vector2(sx, y_belt), Vector2(fx, y_belt + side_dy), Vector2(fx, y_bumper + side_dy), Vector2(sx, y_bumper)]), dark)
		c.draw_colored_polygon(PackedVector2Array([Vector2(sx, y_belt), Vector2(csx, y_roof), Vector2(cfx, y_roof + side_dy * 0.85), Vector2(fx, y_belt + side_dy)]), dark.lightened(0.06))
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(lerpf(sx, csx, 0.18), lerpf(y_belt, y_roof, 0.18)),
			Vector2(lerpf(sx, csx, 0.88), lerpf(y_belt, y_roof, 0.88)),
			Vector2(lerpf(fx, cfx, 0.85), lerpf(y_belt + side_dy, y_roof + side_dy * 0.85, 0.85)),
			Vector2(lerpf(fx, cfx, 0.15), lerpf(y_belt + side_dy, y_roof + side_dy * 0.85, 0.15))
		]), Color(0.07, 0.11, 0.18))
		c.draw_circle(Vector2(lerpf(sx, fx, 0.65), y_ground + side_dy * 0.72 - th * 0.25), maxf(1.2, th * 0.45), Color(0.04, 0.04, 0.05))

	var cab_in: float = cw * (0.14 if kind == "sedan" else (0.08 if kind == "suv" else 0.05))
	if kind == "truck":
		c.draw_rect(Rect2(x0 + cab_in, y_roof, cw - cab_in * 2.0, y_belt - y_roof), Color(0.84, 0.85, 0.88))
		c.draw_rect(Rect2(x0 + cab_in, y_roof, cw - cab_in * 2.0, y_belt - y_roof), Color(0.55, 0.57, 0.62), false, 1.0)
		c.draw_line(Vector2(pos.x, y_roof), Vector2(pos.x, y_belt), Color(0.45, 0.48, 0.52), 1.0)
	else:
		c.draw_colored_polygon(PackedVector2Array([Vector2(x0 + cw * 0.04, y_belt), Vector2(x0 + cab_in, y_roof), Vector2(x1 - cab_in, y_roof), Vector2(x1 - cw * 0.04, y_belt)]), col)
		c.draw_line(Vector2(x0 + cab_in + 1.0, y_roof + 1.0), Vector2(x1 - cab_in - 1.0, y_roof + 1.0), lite, 1.5)
		var g_in: float = cab_in + cw * 0.04
		var g_bot: float = y_belt - cab_h * 0.08
		var g_top: float = y_roof + cab_h * 0.14
		c.draw_colored_polygon(PackedVector2Array([Vector2(x0 + cw * 0.09, g_bot), Vector2(x0 + g_in, g_top), Vector2(x1 - g_in, g_top), Vector2(x1 - cw * 0.09, g_bot)]), Color(0.06, 0.10, 0.17))
		if cw > 14.0:
			c.draw_line(Vector2(x0 + g_in + cw * 0.06, g_top + 1.0), Vector2(x0 + cw * 0.15, g_bot - 1.0), Color(0.45, 0.62, 0.85, 0.35), 1.5)

	c.draw_colored_polygon(PackedVector2Array([Vector2(x0 + cw * 0.02, y_belt), Vector2(x1 - cw * 0.02, y_belt), Vector2(x1, y_bumper), Vector2(x0, y_bumper)]), col)
	c.draw_line(Vector2(x0 + cw * 0.03, y_belt + 1.0), Vector2(x1 - cw * 0.03, y_belt + 1.0), lite, 1.0)

	if cw > 14.0:
		c.draw_rect(Rect2(x0 - cw * 0.07, y_belt - cw * 0.05, cw * 0.09, cw * 0.07), dark)
		c.draw_rect(Rect2(x1 - cw * 0.02, y_belt - cw * 0.05, cw * 0.09, cw * 0.07), dark)

	var bmp_h: float = maxf(2.0, body_h * 0.32)
	c.draw_rect(Rect2(x0 - 1.0, y_bumper - bmp_h, cw + 2.0, bmp_h), Color(0.13, 0.13, 0.16))
	if cw > 12.0:
		var pw: float = cw * 0.24
		var ph: float = maxf(2.0, bmp_h * 0.65)
		c.draw_rect(Rect2(pos.x - pw * 0.5, y_bumper - bmp_h * 0.85, pw, ph), Color(0.92, 0.92, 0.90))
		if oncoming:
			c.draw_rect(Rect2(pos.x - cw * 0.20, y_belt + body_h * 0.28, cw * 0.40, body_h * 0.32), Color(0.06, 0.06, 0.08))
		else:
			c.draw_circle(Vector2(x1 - cw * 0.16, y_bumper + 1.0), maxf(1.0, cw * 0.035), Color(0.42, 0.44, 0.48))

	var lw: float = maxf(2.0, cw * 0.18)
	var lh: float = maxf(2.0, body_h * 0.28)
	var ly: float = y_belt + body_h * 0.26
	if oncoming:
		c.draw_rect(Rect2(x0 + cw * 0.05, ly, lw, lh), Color(1.0, 0.97, 0.80))
		c.draw_rect(Rect2(x1 - cw * 0.05 - lw, ly, lw, lh), Color(1.0, 0.97, 0.80))
		if cw > 10.0:
			c.draw_circle(Vector2(x0 + cw * 0.14, ly + lh * 0.5), cw * 0.20, Color(1.0, 0.96, 0.72, 0.20))
			c.draw_circle(Vector2(x1 - cw * 0.14, ly + lh * 0.5), cw * 0.20, Color(1.0, 0.96, 0.72, 0.20))
	else:
		c.draw_rect(Rect2(x0 + cw * 0.05, ly, lw, lh), Color(0.95, 0.12, 0.12))
		c.draw_rect(Rect2(x1 - cw * 0.05 - lw, ly, lw, lh), Color(0.95, 0.12, 0.12))
		if cw > 16.0:
			c.draw_rect(Rect2(x0 + cw * 0.05, ly + lh * 0.6, lw * 0.35, lh * 0.4), Color(0.98, 0.62, 0.10))
			c.draw_rect(Rect2(x1 - cw * 0.05 - lw * 0.35, ly + lh * 0.6, lw * 0.35, lh * 0.4), Color(0.98, 0.62, 0.10))
			c.draw_circle(Vector2(x0 + cw * 0.14, ly + lh * 0.5), cw * 0.14, Color(1.0, 0.15, 0.12, 0.16))
			c.draw_circle(Vector2(x1 - cw * 0.14, ly + lh * 0.5), cw * 0.14, Color(1.0, 0.15, 0.12, 0.16))

# --- ВИД НАЗАД (ЗАДНЕЕ СИДЕНЬЕ + ЗАДНЕЕ СТЕКЛО, ПОКА ПУСТОЕ) ---
static func _draw_backseat_trash(c: CanvasItem) -> void:
	# Разбросанные пустые и полупустые пивные бутылки на заднем диване и полу
	Cockpit.draw_bottle(c, Vector2(68, 214), 0.82, -1.35, 0.12)
	Cockpit.draw_bottle(c, Vector2(90, 232), 0.90, 1.48, 0.0)
	Cockpit.draw_bottle(c, Vector2(404, 212), 0.84, 1.25, 0.25)
	Cockpit.draw_bottle(c, Vector2(422, 236), 0.92, -1.52, 0.0)

	# Старая помятая газета на сиденье слева
	c.draw_colored_polygon(PackedVector2Array([
		Vector2(66, 184), Vector2(106, 178), Vector2(114, 200), Vector2(72, 204)
	]), Color(0.76, 0.74, 0.68, 0.88))
	c.draw_line(Vector2(74, 188), Vector2(102, 184), Color(0.25, 0.25, 0.28), 1.5)
	c.draw_line(Vector2(76, 194), Vector2(106, 190), Color(0.35, 0.35, 0.38), 1.0)
	c.draw_line(Vector2(78, 198), Vector2(98, 196), Color(0.35, 0.35, 0.38), 1.0)

	# Мятый бумажный пакет из фастфуда на задней полке и диване
	c.draw_colored_polygon(PackedVector2Array([
		Vector2(376, 152), Vector2(406, 149), Vector2(412, 166), Vector2(372, 168)
	]), Color(0.58, 0.44, 0.28))
	c.draw_line(Vector2(382, 154), Vector2(394, 165), Color(0.42, 0.30, 0.18), 1.5)

	# Мятые жестяные банки
	for can_data: Array in [
		[Vector2(146, 246), 0.4, Color(0.75, 0.16, 0.16)],
		[Vector2(292, 248), -0.6, Color(0.18, 0.42, 0.78)],
		[Vector2(392, 190), 1.1, Color(0.72, 0.75, 0.78)]
	]:
		var cp: Vector2 = can_data[0]
		var cr: float = can_data[1]
		var cc: Color = can_data[2]
		c.draw_set_transform(cp, cr, Vector2.ONE)
		c.draw_rect(Rect2(-6, -4, 12, 8), cc)
		c.draw_rect(Rect2(-6, -4, 2, 8), Color(0.82, 0.84, 0.88))
		c.draw_rect(Rect2(4, -4, 2, 8), Color(0.82, 0.84, 0.88))
		c.draw_line(Vector2(-2, -3), Vector2(1, 3), cc.darkened(0.45), 1.5)
		c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	# Пустая мятая пачка Мальборо и окурки
	c.draw_set_transform(Vector2(262, 178), 0.35, Vector2.ONE)
	c.draw_rect(Rect2(-7, -5, 14, 10), Color(0.92, 0.90, 0.86))
	c.draw_rect(Rect2(-7, -5, 14, 4), Color(0.82, 0.14, 0.14))
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for cig_pt: Vector2 in [Vector2(188, 248), Vector2(204, 254), Vector2(276, 190), Vector2(362, 252)]:
		c.draw_line(cig_pt, cig_pt + Vector2(5, 2), Color(0.86, 0.56, 0.22), 2.0)
		c.draw_line(cig_pt + Vector2(5, 2), cig_pt + Vector2(8, 3), Color(0.88, 0.88, 0.85), 2.0)

static func draw_backseat_view(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	c.draw_rect(Rect2(0, 0, g.W, g.H), Color(0.05, 0.05, 0.07))
	var win: Rect2 = g.rect_rear_window
	c.draw_rect(win, Color(0.03, 0.04, 0.10))

	# Город в заднем стекле
	for b: Dictionary in g.buildings:
		var bx: float = b["x"]
		if bx < win.position.x - 20.0 or bx > win.end.x: continue
		var bh: float = float(b["h"]) * 0.7
		c.draw_rect(Rect2(bx, 102.0 - bh, float(b["w"]), bh), Color(0.07, 0.08, 0.14))

	# Уходящее шоссе назад
	c.draw_rect(Rect2(win.position.x, 102, win.size.x, 44), Color(0.11, 0.13, 0.18))
	c.draw_colored_polygon(PackedVector2Array([
		Vector2(212, 102), Vector2(268, 102), Vector2(396, 146), Vector2(84, 146)
	]), Color(0.08, 0.08, 0.11))
	c.draw_line(Vector2(239, 102), Vector2(239, 146), Color(0.92, 0.76, 0.2, 0.75), 1.5)
	c.draw_line(Vector2(241, 102), Vector2(241, 146), Color(0.92, 0.76, 0.2, 0.75), 1.5)

	# Убегающие фонари
	for lz: float in g.lamps:
		var rz: float = 1.0 - fmod(lz, 1.0)
		var ry: float = lerpf(102.0, 142.0, rz * rz)
		var spread: float = lerpf(32.0, 152.0, rz * rz)
		c.draw_circle(Vector2(240.0 - spread, ry - 12.0 * rz), 2.0, Color(1.0, 0.88, 0.45, 0.8))
		c.draw_circle(Vector2(240.0 + spread, ry - 12.0 * rz), 2.0, Color(1.0, 0.88, 0.45, 0.8))

	# Полицейская машина сзади
	if g.police_active:
		var pd: float = clampf(g.police_dist, 0.0, 1.0)
		var py: float = lerpf(106.0, 145.0, pd * pd)
		var px: float = 240.0 + sin(g.wobble_t * 2.2) * 14.0
		var pw: float = lerpf(16.0, 92.0, pd * pd)
		var ph: float = pw * 0.56
		var pr := Rect2(px - pw * 0.5, py - ph, pw, ph)
		c.draw_rect(Rect2(pr.position.x, pr.position.y + ph * 0.42, pw, ph * 0.58), Color(0.10, 0.11, 0.14))
		c.draw_rect(Rect2(pr.position.x + pw * 0.14, pr.position.y, pw * 0.72, ph * 0.46), Color(0.92, 0.94, 0.96))
		c.draw_rect(Rect2(pr.position.x + pw * 0.18, pr.position.y + ph * 0.08, pw * 0.64, ph * 0.30), Color(0.06, 0.10, 0.16))
		c.draw_rect(Rect2(pr.position.x + pw * 0.08, pr.position.y + ph * 0.56, pw * 0.18, ph * 0.18), Color(1.0, 0.98, 0.82))
		c.draw_rect(Rect2(pr.end.x - pw * 0.26, pr.position.y + ph * 0.56, pw * 0.18, ph * 0.18), Color(1.0, 0.98, 0.82))
		var flash_red: bool = int(g.wobble_t * 10.0) % 2 == 0
		var lb_y: float = pr.position.y - maxf(3.0, ph * 0.14)
		var lb_w: float = pw * 0.24
		c.draw_rect(Rect2(px - lb_w, lb_y, lb_w, maxf(3.0, ph * 0.14)), Color(1.0, 0.12, 0.12) if flash_red else Color(0.4, 0.08, 0.08))
		c.draw_rect(Rect2(px, lb_y, lb_w, maxf(3.0, ph * 0.14)), Color(0.12, 0.45, 1.0) if not flash_red else Color(0.08, 0.14, 0.35))
		var glow_col := Color(1.0, 0.15, 0.15, 0.28) if flash_red else Color(0.15, 0.45, 1.0, 0.28)
		c.draw_circle(Vector2(px + (-lb_w * 0.5 if flash_red else lb_w * 0.5), lb_y), pw * 0.38, glow_col)

	# Взрыв полицейской машины
	if g.police_explosion_t > 0.0:
		var ek: float = 1.0 - (g.police_explosion_t / 1.15)
		var ec: Vector2 = g.police_explosion_pos
		var rad: float = lerpf(12.0, 74.0, sqrt(ek))
		var alpha: float = clampf(1.0 - ek * 0.85, 0.0, 1.0)
		c.draw_circle(ec, rad * 1.15, Color(0.18, 0.16, 0.18, alpha * 0.65))
		c.draw_circle(ec, rad * 0.90, Color(0.95, 0.25, 0.06, alpha * 0.9))
		c.draw_circle(ec, rad * 0.62, Color(1.0, 0.68, 0.12, alpha))
		c.draw_circle(ec, rad * 0.30, Color(1.0, 0.98, 0.82, alpha))
		for i in range(10):
			var ang: float = float(i) * (TAU / 10.0) + 0.3
			var dist: float = ek * 68.0 * (0.7 + 0.3 * float(i % 3))
			var dp := ec + Vector2(cos(ang) * dist, sin(ang) * dist + ek * ek * 28.0)
			c.draw_rect(Rect2(dp.x - 2, dp.y - 2, 4, 4), Color(1.0, 0.78, 0.2, alpha) if i % 2 == 0 else Color(0.12, 0.12, 0.15, alpha))

	# Нити обогрева и снег
	for i in range(6):
		var gy: float = 64.0 + float(i) * 14.0
		c.draw_line(Vector2(win.position.x + 8, gy), Vector2(win.end.x - 8, gy), Color(0.45, 0.28, 0.18, 0.25), 1.0)
	for f: Dictionary in g.snow:
		var fx: float = float(f["x"])
		var fy: float = float(f["y"]) - 35.0
		if win.has_point(Vector2(fx, fy)):
			c.draw_rect(Rect2(fx, fy, 1.5, 1.5), Color(0.92, 0.96, 1.0, 0.75))

	# Потолок, стойки и задний диван
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(g.W, 0), Vector2(408, 48), Vector2(72, 48)]), Color(0.14, 0.14, 0.17))
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 0), Vector2(72, 48), Vector2(56, 154), Vector2(0, 174)]), Color(0.10, 0.10, 0.13))
	c.draw_colored_polygon(PackedVector2Array([Vector2(g.W, 0), Vector2(408, 48), Vector2(424, 154), Vector2(g.W, 174)]), Color(0.10, 0.10, 0.13))
	c.draw_colored_polygon(PackedVector2Array([Vector2(56, 146), Vector2(424, 146), Vector2(442, 166), Vector2(38, 166)]), Color(0.11, 0.11, 0.13))

	c.draw_colored_polygon(PackedVector2Array([Vector2(44, 162), Vector2(436, 162), Vector2(448, 226), Vector2(32, 226)]), Color(0.18, 0.14, 0.13))
	c.draw_line(Vector2(176, 164), Vector2(172, 224), Color(0.10, 0.08, 0.08), 2.0)
	c.draw_line(Vector2(304, 164), Vector2(308, 224), Color(0.10, 0.08, 0.08), 2.0)
	c.draw_rect(Rect2(94, 138, 56, 26), Color(0.15, 0.12, 0.11))
	c.draw_rect(Rect2(330, 138, 56, 26), Color(0.15, 0.12, 0.11))
	c.draw_colored_polygon(PackedVector2Array([Vector2(28, 224), Vector2(452, 224), Vector2(g.W, g.H), Vector2(0, g.H)]), Color(0.14, 0.11, 0.10))
	c.draw_line(Vector2(30, 224), Vector2(450, 224), Color(0.07, 0.05, 0.05), 2.5)

	# Мусор и бутылки на заднем сиденье
	_draw_backseat_trash(c)

	# Коробка с патронами 12 калибра
	var ab: Rect2 = g.rect_ammo_box
	c.draw_rect(Rect2(ab.position.x + 2, ab.position.y + 3, ab.size.x, ab.size.y), Color(0.0, 0.0, 0.0, 0.5))
	c.draw_rect(ab, Color(0.55, 0.12, 0.12))
	c.draw_rect(Rect2(ab.position.x, ab.position.y, ab.size.x, 12), Color(0.75, 0.18, 0.16))
	var ab_border := Color(1.0, 0.88, 0.25) if (g.shotgun_can_reload and g.shotgun_ammo < 2) else Color(0.55, 0.45, 0.30)
	c.draw_rect(ab, ab_border, false, 1.5)
	for i in range(4):
		var sx: float = ab.position.x + 10.0 + float(i) * 13.0
		c.draw_rect(Rect2(sx, ab.position.y - 6, 8, 10), Color(0.86, 0.14, 0.14))
		c.draw_rect(Rect2(sx, ab.position.y + 1, 8, 4), Color(0.92, 0.76, 0.22))
	c.draw_string(font, Vector2(ab.position.x + 8, ab.position.y + 28), "ПАТРОНЫ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.98, 0.90, 0.55))
	c.draw_string(font, Vector2(ab.position.x + 16, ab.position.y + 40), "(%d/2)" % g.shotgun_ammo, HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)

	# РЕАЛИСТИЧНЫЙ ПОМПОВЫЙ ДРОБОВИК (на диване или в руках)
	if not g.holding_shotgun:
		var sg: Rect2 = g.rect_shotgun_seat
		var sy: float = sg.get_center().y
		var x0: float = sg.position.x
		# Тень на диване
		c.draw_line(Vector2(x0 + 4, sy + 11), Vector2(x0 + 148, sy + 7), Color(0.0, 0.0, 0.0, 0.45), 6.0)
		# Резиновый тыльник и деревянный приклад с текстурой
		c.draw_rect(Rect2(x0, sy - 4, 5, 17), Color(0.08, 0.08, 0.10))
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(x0 + 5, sy - 4), Vector2(x0 + 42, sy - 6),
			Vector2(x0 + 46, sy + 4), Vector2(x0 + 5, sy + 13)
		]), Color(0.46, 0.24, 0.11))
		c.draw_line(Vector2(x0 + 7, sy + 1), Vector2(x0 + 40, sy - 2), Color(0.32, 0.16, 0.07), 1.5)
		c.draw_line(Vector2(x0 + 7, sy + 6), Vector2(x0 + 38, sy + 3), Color(0.58, 0.34, 0.16), 1.0)
		# Ствольная коробка (воронёная сталь), окно выброса и спусковая скоба
		c.draw_rect(Rect2(x0 + 42, sy - 8, 32, 13), Color(0.18, 0.20, 0.24))
		c.draw_line(Vector2(x0 + 43, sy - 7), Vector2(x0 + 73, sy - 7), Color(0.45, 0.48, 0.55), 1.0)
		c.draw_rect(Rect2(x0 + 54, sy - 6, 13, 5), Color(0.62, 0.65, 0.70)) # Затвор
		c.draw_arc(Vector2(x0 + 50, sy + 6), 5.5, 0.0, PI, 10, Color(0.16, 0.18, 0.22), 1.5)
		# Верхний ствол + прицельная планка + латунная мушка
		c.draw_rect(Rect2(x0 + 74, sy - 8, 78, 5), Color(0.14, 0.16, 0.20))
		c.draw_line(Vector2(x0 + 74, sy - 8), Vector2(x0 + 151, sy - 8), Color(0.48, 0.52, 0.58), 1.0)
		c.draw_rect(Rect2(x0 + 148, sy - 10, 3, 2), Color(0.95, 0.78, 0.25))
		# Подствольный трубчатый магазин и хомут
		c.draw_rect(Rect2(x0 + 74, sy - 2, 56, 4), Color(0.22, 0.24, 0.28))
		c.draw_rect(Rect2(x0 + 124, sy - 8, 4, 11), Color(0.10, 0.11, 0.14))
		# Ребристое деревянное цевьё (помпа)
		c.draw_rect(Rect2(x0 + 84, sy - 3, 30, 8), Color(0.48, 0.26, 0.12))
		for rib in range(6):
			var rx: float = x0 + 87.0 + float(rib) * 4.5
			c.draw_line(Vector2(rx, sy - 2), Vector2(rx, sy + 4), Color(0.28, 0.14, 0.06), 1.5)
		c.draw_string(font, Vector2(x0 + 28, sg.position.y - 4), "ДРОБОВИК (ВЗЯТЬ)", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.95, 0.86, 0.45))
	else:
		# В руках — детальный вид от первого лица с анимированным цевьём
		var rec: float = g.shotgun_recoil * 18.0
		var rack_slide: float = sin(g.shotgun_rack_anim * PI) * 22.0
		var aim_x: float = clampf(g.shotgun_aim_pos.x, 125.0, 310.0)
		var muzzle := Vector2(aim_x, 134.0 + rec)

		if g.shotgun_flash > 0.0:
			c.draw_circle(muzzle + Vector2(0, -10), 28.0, Color(1.0, 0.82, 0.22, 0.85))
			c.draw_circle(muzzle + Vector2(0, -10), 13.0, Color(1.0, 1.0, 0.92))

		# Подствольный магазин
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(aim_x - 10, 218 + rec), Vector2(aim_x + 10, 218 + rec),
			muzzle + Vector2(5, 16), muzzle + Vector2(-5, 16)
		]), Color(0.12, 0.14, 0.18))
		# Основной стальной ствол + блик по центру + мушка
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(aim_x - 13, 216 + rec), Vector2(aim_x + 13, 216 + rec),
			muzzle + Vector2(6, 0), muzzle + Vector2(-6, 0)
		]), Color(0.18, 0.20, 0.25))
		c.draw_line(Vector2(aim_x, 216 + rec), muzzle, Color(0.45, 0.48, 0.56), 2.0)
		c.draw_circle(muzzle + Vector2(0, -2), 2.6, Color(0.98, 0.78, 0.22))

		# Ребристое деревянное цевьё (ездит туда-сюда при передёргивании!)
		var py0: float = 172.0 + rec + rack_slide
		var py1: float = 212.0 + rec + rack_slide
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(aim_x - 16, py1), Vector2(aim_x + 16, py1),
			Vector2(aim_x + 12, py0), Vector2(aim_x - 12, py0)
		]), Color(0.48, 0.25, 0.12))
		for r_i in range(5):
			var ry_rib: float = lerpf(py0 + 5.0, py1 - 5.0, float(r_i) / 4.0)
			c.draw_line(Vector2(aim_x - 12, ry_rib), Vector2(aim_x + 12, ry_rib), Color(0.28, 0.14, 0.06), 2.0)
		# Левая рука держит цевьё и двигается вместе с ним
		c.draw_circle(Vector2(aim_x - 15, (py0 + py1) * 0.5 + 4), 8.5, Color(0.84, 0.65, 0.50))
		c.draw_line(Vector2(aim_x - 18, (py0 + py1) * 0.5 + 10), Vector2(aim_x - 42, 276), Color(0.16, 0.20, 0.28), 16.0)

		# Ствольная коробка снизу + окно выброса гильз справа
		c.draw_colored_polygon(PackedVector2Array([
			Vector2(aim_x - 20, 276 + rec), Vector2(aim_x + 20, 276 + rec),
			Vector2(aim_x + 15, 212 + rec), Vector2(aim_x - 15, 212 + rec)
		]), Color(0.14, 0.16, 0.20))
		c.draw_line(Vector2(aim_x - 15, 212 + rec), Vector2(aim_x + 15, 212 + rec), Color(0.42, 0.45, 0.52), 1.5)
		# Окно затвора (при передёргивании открывается)
		var port_col := Color(0.05, 0.05, 0.06) if g.shotgun_rack_anim > 0.2 else Color(0.55, 0.58, 0.64)
		c.draw_rect(Rect2(aim_x + 9, 224 + rec, 7, 18), port_col)
		# Правая рука на шейке приклада
		c.draw_circle(Vector2(aim_x + 18, 258 + rec), 9.0, Color(0.86, 0.67, 0.53))

		# Вылетающие красные гильзы при передёргивании
		for sh: Dictionary in g.spent_shells:
			c.draw_set_transform(Vector2(float(sh["x"]), float(sh["y"])), float(sh["rot"]), Vector2.ONE)
			c.draw_rect(Rect2(-5, -2.5, 7, 5), Color(0.88, 0.14, 0.14))
			c.draw_rect(Rect2(2, -2.5, 3, 5), Color(0.95, 0.78, 0.22))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

		# Индикатор патронов (2 гильзы) + подсказка «ПЕРЕДЁРНИ!»
		for si in range(2):
			var scol := Color(0.92, 0.16, 0.14) if si < g.shotgun_ammo else Color(0.22, 0.22, 0.26)
			c.draw_rect(Rect2(14 + si * 14, 206, 8, 16), scol)
			c.draw_rect(Rect2(14 + si * 14, 218, 8, 4), Color(0.92, 0.76, 0.22) if si < g.shotgun_ammo else Color(0.32, 0.32, 0.36))

		if g.shotgun_ammo > 0 and not g.shotgun_racked:
			var pulse: float = 0.65 + 0.35 * sin(g.wobble_t * 12.0)
			c.draw_rect(Rect2(aim_x - 42, 182, 84, 16), Color(0.08, 0.04, 0.04, 0.88))
			c.draw_rect(Rect2(aim_x - 42, 182, 84, 16), Color(1.0, 0.82, 0.22, pulse), false, 1.5)
			c.draw_string(font, Vector2(aim_x - 36, 193), "ПЕРЕДЁРНИ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.86, 0.28))

		# Кнопка положить дробовик
		var pd_r: Rect2 = g.rect_put_shotgun_down
		c.draw_rect(pd_r, Color(0.26, 0.16, 0.16, 0.92))
		c.draw_rect(pd_r, Color(0.85, 0.45, 0.40), false, 1.0)
		c.draw_string(font, Vector2(pd_r.position.x + 12, pd_r.position.y + 16), "ПОЛОЖИТЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color.WHITE)
		if g.police_active and g.shotgun_racked and g.shotgun_ammo > 0:
			c.draw_string(font, Vector2(166, 62), "ЖМИ В ОКНО — ОГОНЬ!", HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(1.0, 0.35, 0.25))

	if g.shotgun_empty_msg_t > 0.0:
		c.draw_string(font, Vector2(160, 162), g.shotgun_msg, HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(1.0, 0.28, 0.22))

	# Края спинок передних кресел
	c.draw_colored_polygon(PackedVector2Array([Vector2(0, 178), Vector2(54, 198), Vector2(68, g.H), Vector2(0, g.H)]), Color(0.08, 0.07, 0.08))
	c.draw_colored_polygon(PackedVector2Array([Vector2(g.W, 178), Vector2(426, 198), Vector2(412, g.H), Vector2(g.W, g.H)]), Color(0.08, 0.07, 0.08))
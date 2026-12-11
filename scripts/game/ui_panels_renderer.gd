extends RefCounted

const Cockpit := preload("res://scripts/game/cockpit_renderer.gd")

static func draw_left_tabs_and_panels(c: CanvasItem, g: Node) -> void:
	# 1. Карман джинсов (телефон)
	var pr: Rect2 = g.rect_tab_phone
	if not g.phone_open:
		c.draw_rect(Rect2(pr.position.x + 5, pr.position.y - 5, 16, 10), Color(0.12, 0.13, 0.16))
		c.draw_rect(Rect2(pr.position.x + 7, pr.position.y - 3, 12, 6), Color(0.18, 0.65, 0.80, 0.85))
	c.draw_colored_polygon(PackedVector2Array([
		Vector2(pr.position.x, pr.position.y), Vector2(pr.end.x, pr.position.y + 3),
		Vector2(pr.end.x - 2, pr.end.y - 6), Vector2(pr.position.x + 12, pr.end.y),
		Vector2(pr.position.x, pr.end.y)
	]), Color(0.14, 0.24, 0.42))
	for i in range(4):
		var dx: float = pr.position.x + 4.0 + float(i) * 6.0
		c.draw_line(Vector2(dx, pr.position.y + 4), Vector2(dx - 1.0, pr.end.y - 3), Color(0.18, 0.30, 0.50, 0.55), 1.0)
	c.draw_line(Vector2(pr.position.x, pr.position.y + 1), Vector2(pr.end.x, pr.position.y + 4), Color(0.06, 0.10, 0.18), 2.5)
	var stitch_col := Color(0.90, 0.58, 0.20)
	for s in range(4):
		var sx: float = pr.position.x + 2.0 + float(s) * 6.0
		c.draw_line(Vector2(sx, pr.position.y + 6), Vector2(sx + 3.5, pr.position.y + 6.5), stitch_col, 1.0)
	for s in range(5):
		var sy: float = pr.position.y + 8.0 + float(s) * 6.5
		c.draw_line(Vector2(pr.end.x - 3.5, sy), Vector2(pr.end.x - 3.8, sy + 3.5), stitch_col, 1.0)
	c.draw_circle(Vector2(pr.end.x - 5, pr.position.y + 7), 2.2, Color(0.76, 0.44, 0.20))
	c.draw_circle(Vector2(pr.end.x - 5.5, pr.position.y + 6.5), 0.9, Color(0.95, 0.72, 0.45))

	# 2. Ручка бардачка (дрова)
	var wr: Rect2 = g.rect_tab_wood
	c.draw_rect(wr, Color(0.12, 0.12, 0.15))
	c.draw_rect(wr, Color(0.24, 0.25, 0.30), false, 1.0)
	var cav := Rect2(wr.position.x + 4, wr.position.y + 6, wr.size.x - 8, wr.size.y - 12)
	c.draw_rect(cav, Color(0.04, 0.04, 0.05))
	var pull_x: float = 2.0 if g.wood_box_open else 0.0
	var handle := Rect2(cav.position.x + 3 + pull_x, cav.position.y + 3, 12, cav.size.y - 6)
	c.draw_rect(handle, Color(0.42, 0.45, 0.50))
	c.draw_line(Vector2(handle.position.x, handle.position.y + 1), Vector2(handle.end.x, handle.position.y + 1), Color(0.75, 0.78, 0.84), 1.5)
	c.draw_line(Vector2(handle.end.x - 1, handle.position.y), Vector2(handle.end.x - 1, handle.end.y), Color(0.22, 0.24, 0.28), 1.5)
	var lock_c := handle.get_center()
	c.draw_circle(lock_c, 2.5, Color(0.65, 0.68, 0.72))
	c.draw_line(lock_c + Vector2(0, -1.5), lock_c + Vector2(0, 1.5), Color(0.06, 0.06, 0.08), 1.0)

	if g.phone_open:
		_draw_realistic_smartphone(c, g)
	if g.wood_box_open:
		_draw_realistic_glovebox(c, g)

static func _draw_realistic_glovebox(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var wr: Rect2 = g.rect_wood_panel
	c.draw_rect(Rect2(wr.position.x + 3, wr.position.y + 3, wr.size.x, wr.size.y), Color(0.0, 0.0, 0.0, 0.55))
	c.draw_rect(wr, Color(0.16, 0.16, 0.19))
	c.draw_rect(wr, Color(0.32, 0.33, 0.38), false, 1.5)

	var inner := Rect2(wr.position.x + 6, wr.position.y + 8, wr.size.x - 12, 68)
	c.draw_rect(inner, Color(0.05, 0.04, 0.04))
	c.draw_colored_polygon(PackedVector2Array([inner.position, Vector2(inner.end.x, inner.position.y), Vector2(inner.end.x - 8, inner.position.y + 10), Vector2(inner.position.x + 8, inner.position.y + 10)]), Color(0.10, 0.10, 0.12))
	c.draw_colored_polygon(PackedVector2Array([inner.position, Vector2(inner.position.x + 8, inner.position.y + 10), Vector2(inner.position.x + 8, inner.end.y - 4), Vector2(inner.position.x, inner.end.y)]), Color(0.09, 0.09, 0.11))
	c.draw_colored_polygon(PackedVector2Array([Vector2(inner.end.x, inner.position.y), Vector2(inner.end.x - 8, inner.position.y + 10), Vector2(inner.end.x - 8, inner.end.y - 4), Vector2(inner.end.x, inner.end.y)]), Color(0.08, 0.08, 0.10))

	c.draw_rect(Rect2(inner.get_center().x - 8, inner.position.y + 2, 16, 4), Color(1.0, 0.90, 0.55))
	c.draw_circle(Vector2(inner.get_center().x, inner.position.y + 8), 24.0, Color(1.0, 0.85, 0.45, 0.08))

	Cockpit.draw_log(c, Vector2(inner.get_center().x - 10, inner.position.y + 26), -0.04)
	Cockpit.draw_log(c, Vector2(inner.get_center().x + 8, inner.position.y + 42), 0.05)
	Cockpit.draw_log(c, Vector2(inner.get_center().x - 4, inner.position.y + 58), -0.02)

	var lid_top: float = inner.end.y
	c.draw_colored_polygon(PackedVector2Array([Vector2(wr.position.x + 4, lid_top), Vector2(wr.end.x - 4, lid_top), Vector2(wr.end.x + 4, wr.end.y), Vector2(wr.position.x - 4, wr.end.y)]), Color(0.13, 0.13, 0.16))
	c.draw_line(Vector2(wr.position.x + 4, lid_top), Vector2(wr.end.x - 4, lid_top), Color(0.32, 0.34, 0.39), 2.0)
	c.draw_line(Vector2(inner.position.x + 4, inner.end.y - 16), Vector2(wr.position.x + 6, wr.end.y - 12), Color(0.50, 0.52, 0.56), 2.0)
	c.draw_line(Vector2(inner.end.x - 4, inner.end.y - 16), Vector2(wr.end.x - 6, wr.end.y - 12), Color(0.50, 0.52, 0.56), 2.0)
	c.draw_rect(Rect2(wr.get_center().x - 14, wr.end.y - 12, 28, 7), Color(0.06, 0.06, 0.08))
	c.draw_rect(Rect2(wr.get_center().x - 10, wr.end.y - 10, 20, 3), Color(0.45, 0.47, 0.52))
	c.draw_string(font, Vector2(wr.position.x + 18, lid_top + 13), "ТАЩИ В ПЕЧЬ", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color(0.95, 0.78, 0.35))

static func _draw_realistic_smartphone(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	var pr: Rect2 = g.rect_phone_panel
	c.draw_rect(Rect2(pr.position.x + 3, pr.position.y + 4, pr.size.x, pr.size.y), Color(0.0, 0.0, 0.0, 0.55))
	c.draw_rect(Rect2(pr.end.x, pr.position.y + 36, 2.5, 18), Color(0.42, 0.45, 0.50))
	c.draw_rect(Rect2(pr.position.x - 2.5, pr.position.y + 28, 2.5, 12), Color(0.42, 0.45, 0.50))
	c.draw_rect(Rect2(pr.position.x - 2.5, pr.position.y + 44, 2.5, 12), Color(0.42, 0.45, 0.50))
	c.draw_rect(pr, Color(0.28, 0.30, 0.35))
	c.draw_rect(Rect2(pr.position.x + 2, pr.position.y + 2, pr.size.x - 4, pr.size.y - 4), Color(0.03, 0.03, 0.04))

	var scr := Rect2(pr.position.x + 5, pr.position.y + 6, pr.size.x - 10, pr.size.y - 12)
	c.draw_rect(scr, Color(0.05, 0.05, 0.08))
	_draw_tiktok_video(c, g, scr)

	c.draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 14, scr.position.y + 2, 28, 6), Color(0.02, 0.02, 0.03))
	c.draw_circle(Vector2(scr.position.x + scr.size.x * 0.5 + 8, scr.position.y + 5), 1.6, Color(0.12, 0.16, 0.28))
	c.draw_string(font, Vector2(scr.position.x + 4, scr.position.y + 9), "03:14", HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color.WHITE)
	c.draw_rect(Rect2(scr.end.x - 14, scr.position.y + 3, 10, 5), Color.WHITE, false, 1.0)
	c.draw_rect(Rect2(scr.end.x - 13, scr.position.y + 4, 7, 3), Color(0.3, 0.95, 0.45))

	var ix: float = scr.end.x - 13.0
	var iy: float = scr.position.y + 84.0
	c.draw_circle(Vector2(ix, iy), 7.0, Color.WHITE)
	c.draw_circle(Vector2(ix, iy), 5.8, Color(0.95, 0.45, 0.25))
	var hy: float = iy + 20.0
	c.draw_circle(Vector2(ix - 2.5, hy - 1.5), 3.0, Color(0.98, 0.16, 0.34))
	c.draw_circle(Vector2(ix + 2.5, hy - 1.5), 3.0, Color(0.98, 0.16, 0.34))
	c.draw_colored_polygon(PackedVector2Array([Vector2(ix - 5.5, hy), Vector2(ix + 5.5, hy), Vector2(ix, hy + 6.0)]), Color(0.98, 0.16, 0.34))
	c.draw_string(font, Vector2(ix - 8, hy + 13), "1.4M", HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color.WHITE)
	var cy: float = hy + 24.0
	c.draw_circle(Vector2(ix, cy), 4.8, Color.WHITE)
	c.draw_string(font, Vector2(ix - 6, cy + 11), "12K", HORIZONTAL_ALIGNMENT_LEFT, -1, 5, Color.WHITE)
	var vy: float = scr.end.y - 24.0
	c.draw_circle(Vector2(ix, vy), 6.5, Color(0.12, 0.12, 0.14))
	c.draw_circle(Vector2(ix, vy), 2.5, Color(0.95, 0.78, 0.25))
	var va: float = g.tiktok_anim * 5.0
	c.draw_line(Vector2(ix, vy), Vector2(ix + cos(va) * 5.0, vy + sin(va) * 5.0), Color(0.4, 0.42, 0.48), 1.0)

	var authors: Array[String] = ["@cat_disco", "@phonk_drift", "@chef_rage", "@sub_runner", "@sigma_gym"]
	var descs: Array[String] = ["танцует жёстко", "дал боком 200", "горит суп!!", "рекорд 99999", "жим 300 кг"]
	c.draw_string(font, Vector2(scr.position.x + 4, scr.end.y - 26), authors[g.tiktok_index], HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color.WHITE)
	c.draw_string(font, Vector2(scr.position.x + 4, scr.end.y - 17), descs[g.tiktok_index], HORIZONTAL_ALIGNMENT_LEFT, -1, 6, Color(0.85, 0.88, 0.92))

	c.draw_rect(Rect2(scr.position.x, scr.end.y - 13, scr.size.x, 13), Color(0.03, 0.03, 0.05))
	c.draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 8, scr.end.y - 11, 16, 8), Color(0.2, 0.92, 0.95))
	c.draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 6, scr.end.y - 11, 14, 8), Color(0.98, 0.18, 0.42))
	c.draw_rect(Rect2(scr.position.x + scr.size.x * 0.5 - 7, scr.end.y - 11, 14, 8), Color.WHITE)
	c.draw_string(font, Vector2(scr.position.x + scr.size.x * 0.5 - 3, scr.end.y - 4), "+", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, Color.BLACK)
	c.draw_line(Vector2(scr.position.x + 32, scr.end.y - 1), Vector2(scr.end.x - 32, scr.end.y - 1), Color(0.8, 0.8, 0.85), 1.5)

static func _draw_tiktok_video(c: CanvasItem, g: Node, scr: Rect2) -> void:
	var ctr := scr.get_center()
	var t: float = g.tiktok_anim
	match g.tiktok_index:
		0:
			c.draw_rect(scr, Color(0.10, 0.04, 0.18))
			var beam_x: float = scr.position.x + 54.0 + sin(t * 4.0) * 35.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(scr.position.x + 15, scr.position.y), Vector2(beam_x - 22, scr.end.y - 25), Vector2(beam_x + 22, scr.end.y - 25)]), Color(0.95, 0.2, 0.7, 0.25))
			c.draw_colored_polygon(PackedVector2Array([Vector2(scr.end.x - 15, scr.position.y), Vector2(scr.end.x - beam_x + 30, scr.end.y - 25), Vector2(scr.end.x - beam_x + 70, scr.end.y - 25)]), Color(0.2, 0.85, 1.0, 0.22))
			for gx in range(5):
				var col := Color(0.85, 0.2, 0.6) if (gx + int(t * 4.0)) % 2 == 0 else Color(0.2, 0.8, 0.9)
				c.draw_rect(Rect2(scr.position.x + gx * 21.5, scr.end.y - 46, 21.0, 14), col)
			var bob: float = absf(sin(t * 9.0)) * 9.0
			var sway: float = sin(t * 4.5) * 6.0
			var cat := Vector2(ctr.x - 6.0 + sway, ctr.y + 8.0 - bob)
			c.draw_line(cat + Vector2(10, 12), cat + Vector2(22, 4 + sin(t * 10.0) * 6.0), Color(0.95, 0.62, 0.22), 3.0)
			c.draw_rect(Rect2(cat.x - 10, cat.y - 2, 20, 22), Color(0.95, 0.62, 0.22))
			c.draw_rect(Rect2(cat.x - 6, cat.y + 2, 12, 14), Color(0.98, 0.94, 0.85))
			c.draw_circle(cat + Vector2(0, -10), 11.0, Color(0.95, 0.62, 0.22))
			c.draw_colored_polygon(PackedVector2Array([cat + Vector2(-10, -16), cat + Vector2(-12, -26), cat + Vector2(-3, -19)]), Color(0.95, 0.62, 0.22))
			c.draw_colored_polygon(PackedVector2Array([cat + Vector2(10, -16), cat + Vector2(12, -26), cat + Vector2(3, -19)]), Color(0.95, 0.62, 0.22))
			c.draw_rect(Rect2(cat.x - 9, cat.y - 13, 18, 5), Color.BLACK)
			c.draw_rect(Rect2(cat.x - 7, cat.y - 12, 5, 2), Color.WHITE)
			c.draw_rect(Rect2(cat.x + 2, cat.y - 12, 5, 2), Color.WHITE)
			var paw_y: float = sin(t * 9.0) * 6.0
			c.draw_line(cat + Vector2(-10, 4), cat + Vector2(-20, -2 + paw_y), Color(0.95, 0.62, 0.22), 4.0)
			c.draw_line(cat + Vector2(10, 4), cat + Vector2(20, -2 - paw_y), Color(0.95, 0.62, 0.22), 4.0)
		1:
			c.draw_rect(scr, Color(0.06, 0.04, 0.14))
			c.draw_circle(Vector2(ctr.x, scr.position.y + 42), 20.0, Color(0.95, 0.25, 0.55))
			c.draw_rect(Rect2(scr.position.x, scr.position.y + 62, scr.size.x, scr.size.y - 75), Color(0.09, 0.09, 0.12))
			for i in range(6):
				var ry: float = scr.position.y + 64.0 + fmod(float(i) * 20.0 + t * 90.0, 110.0)
				c.draw_rect(Rect2(ctr.x - 2, ry, 4, 10), Color(0.95, 0.78, 0.2))
			var drift_x: float = ctr.x - 6.0 + sin(t * 3.5) * 14.0
			var drift_y: float = ctr.y + 22.0
			c.draw_circle(Vector2(drift_x - 12, drift_y + 16), 8.0 + sin(t * 14.0) * 2.0, Color(0.85, 0.88, 0.95, 0.45))
			c.draw_circle(Vector2(drift_x + 4, drift_y + 18), 7.0, Color(0.85, 0.88, 0.95, 0.35))
			c.draw_set_transform(Vector2(drift_x, drift_y), 0.38 * cos(t * 3.5), Vector2.ONE)
			c.draw_rect(Rect2(-14, -22, 28, 44), Color(0.92, 0.14, 0.24))
			c.draw_rect(Rect2(-11, -10, 22, 16), Color(0.08, 0.12, 0.20))
			c.draw_rect(Rect2(-14, 18, 28, 4), Color(0.1, 0.1, 0.12))
			c.draw_rect(Rect2(-12, 19, 7, 3), Color(1.0, 0.1, 0.1))
			c.draw_rect(Rect2(5, 19, 7, 3), Color(1.0, 0.1, 0.1))
			c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		2:
			c.draw_rect(scr, Color(0.20, 0.12, 0.08))
			c.draw_rect(Rect2(scr.position.x, ctr.y + 26, scr.size.x, 60), Color(0.32, 0.28, 0.26))
			c.draw_rect(Rect2(ctr.x - 24, ctr.y + 10, 34, 18), Color(0.65, 0.68, 0.74))
			var fh: float = 24.0 + sin(t * 18.0) * 10.0
			c.draw_colored_polygon(PackedVector2Array([Vector2(ctr.x - 22, ctr.y + 10), Vector2(ctr.x - 7, ctr.y + 10 - fh), Vector2(ctr.x + 8, ctr.y + 10)]), Color(0.98, 0.38, 0.08))
			c.draw_colored_polygon(PackedVector2Array([Vector2(ctr.x - 16, ctr.y + 10), Vector2(ctr.x - 7, ctr.y + 10 - fh * 0.6), Vector2(ctr.x + 2, ctr.y + 10)]), Color(1.0, 0.85, 0.2))
			var sh: float = sin(t * 28.0) * 2.5
			var chef := Vector2(ctr.x + 8 + sh, ctr.y - 16)
			c.draw_rect(Rect2(chef.x - 12, chef.y + 8, 24, 34), Color.WHITE)
			c.draw_circle(chef, 11.0, Color(0.95, 0.72, 0.58))
			c.draw_rect(Rect2(chef.x - 10, chef.y - 24, 20, 15), Color.WHITE)
			c.draw_circle(chef + Vector2(-7, -24), 6.0, Color.WHITE)
			c.draw_circle(chef + Vector2(7, -24), 6.0, Color.WHITE)
			c.draw_rect(Rect2(chef.x - 5, chef.y + 2, 10, 5), Color(0.45, 0.08, 0.08))
		3:
			c.draw_rect(scr, Color(0.28, 0.58, 0.88))
			c.draw_rect(Rect2(scr.position.x, scr.position.y + 44, scr.size.x, scr.size.y - 56), Color(0.32, 0.30, 0.28))
			for lx: float in [-26.0, 0.0, 26.0]:
				c.draw_line(Vector2(ctr.x + lx * 0.25, scr.position.y + 44), Vector2(ctr.x + lx * 1.4, scr.end.y - 16), Color(0.65, 0.68, 0.72), 2.0)
			var tz: float = fmod(t * 0.85, 1.0)
			var ty: float = lerpf(scr.position.y + 48.0, scr.end.y - 38.0, tz * tz)
			var tw: float = lerpf(8.0, 34.0, tz * tz)
			c.draw_rect(Rect2(ctr.x - 18.0 - tw * 0.5, ty - tw, tw, tw * 1.1), Color(0.85, 0.18, 0.16))
			c.draw_rect(Rect2(ctr.x - 18.0 - tw * 0.35, ty - tw * 0.8, tw * 0.7, tw * 0.35), Color(0.1, 0.15, 0.25))
			for ci in range(3):
				var cz: float = fmod(t * 0.85 + float(ci) * 0.28, 1.0)
				var cy: float = lerpf(scr.position.y + 48.0, scr.end.y - 24.0, cz * cz)
				c.draw_circle(Vector2(ctr.x + 14.0 * cz, cy), 3.0 + cz * 3.0, Color(1.0, 0.84, 0.15))
			var jump: float = absf(sin(t * 6.5)) * 16.0
			c.draw_rect(Rect2(ctr.x + 8, scr.end.y - 44 - jump, 12, 18), Color(0.2, 0.82, 0.38))
			c.draw_circle(Vector2(ctr.x + 14, scr.end.y - 49 - jump), 5.0, Color(0.95, 0.78, 0.6))
		_:
			c.draw_rect(scr, Color(0.10, 0.10, 0.14))
			c.draw_circle(ctr + Vector2(-4, -4), 32.0 + sin(t * 10.0) * 6.0, Color(0.95, 0.75, 0.15, 0.22))
			var gy := ctr + Vector2(-6, 12)
			c.draw_rect(Rect2(gy.x - 16, gy.y - 16, 32, 34), Color(0.85, 0.62, 0.48))
			c.draw_circle(gy + Vector2(0, -26), 10.0, Color(0.88, 0.65, 0.50))
			c.draw_rect(Rect2(gy.x - 8, gy.y - 29, 16, 4), Color.BLACK)
			var lift: float = sin(t * 5.0) * 16.0
			var by: float = gy.y - 14.0 - lift
			c.draw_line(Vector2(gy.x - 36, by), Vector2(gy.x + 36, by), Color(0.75, 0.78, 0.84), 3.0)
			c.draw_rect(Rect2(gy.x - 38, by - 12, 8, 24), Color(0.15, 0.15, 0.18))
			c.draw_rect(Rect2(gy.x + 30, by - 12, 8, 24), Color(0.15, 0.15, 0.18))

static func draw_effects_and_hud(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font

	if g.bac < 68.0:
		var yellow_a: float = clampf((68.0 - g.bac) / 68.0, 0.0, 1.0) * 0.50
		c.draw_rect(Rect2(0, 0, g.W, g.H), Color(0.95, 0.82, 0.10, yellow_a))

	if g.eye_moisture < 60.0:
		var k: float = clampf((60.0 - g.eye_moisture) / 60.0, 0.0, 1.0)
		c.draw_rect(Rect2(0, 0, g.W, g.H), Color(0.85, 0.05, 0.05, k * 0.42))
		var vein_col := Color(0.75, 0.02, 0.04, k * 0.85)
		var corners: Array[Vector2] = [Vector2(0, 0), Vector2(g.W, 0), Vector2(0, g.H), Vector2(g.W, g.H), Vector2(g.W * 0.5, 0), Vector2(0, g.H * 0.5), Vector2(g.W, g.H * 0.5)]
		for idx in range(corners.size()):
			var start := corners[idx]
			var to_c := (Vector2(g.W * 0.5, g.H * 0.5) - start).normalized()
			var p1 := start + to_c * (32.0 + 75.0 * k)
			var mid := start.lerp(p1, 0.5) + Vector2(-to_c.y, to_c.x) * (12.0 if idx % 2 == 0 else -12.0)
			c.draw_line(start, mid, vein_col, 2.0)
			c.draw_line(mid, p1, vein_col, 1.4)
			c.draw_line(mid, mid + (to_c + Vector2(-to_c.y, to_c.x) * 0.7) * (28.0 * k), vein_col, 1.0)
			c.draw_line(mid, mid + (to_c - Vector2(-to_c.y, to_c.x) * 0.7) * (22.0 * k), vein_col, 1.0)

	if g.warmth < 85.0:
		var fk: float = clampf((85.0 - g.warmth) / 85.0, 0.0, 1.0)
		var ice_col := Color(0.72, 0.92, 1.0, fk * 0.65)
		var ice_edge := Color(0.92, 0.98, 1.0, fk * 0.85)
		for i in range(16):
			var ix: float = i * 32.0
			var len_top: float = (14.0 + float((i * 17) % 24)) * fk
			c.draw_colored_polygon(PackedVector2Array([Vector2(ix, 0), Vector2(ix + 32, 0), Vector2(ix + 16, len_top)]), ice_col)
			c.draw_line(Vector2(ix + 16, 0), Vector2(ix + 16, len_top), ice_edge, 1.0)
			var len_bot: float = (12.0 + float((i * 13) % 20)) * fk
			c.draw_colored_polygon(PackedVector2Array([Vector2(ix, g.H), Vector2(ix + 32, g.H), Vector2(ix + 16, g.H - len_bot)]), ice_col)
		for j in range(9):
			var iy: float = j * 32.0
			var len_side: float = (14.0 + float((j * 19) % 26)) * fk
			c.draw_colored_polygon(PackedVector2Array([Vector2(0, iy), Vector2(0, iy + 32), Vector2(len_side, iy + 16)]), ice_col)
			c.draw_colored_polygon(PackedVector2Array([Vector2(g.W, iy), Vector2(g.W, iy + 32), Vector2(g.W - len_side, iy + 16)]), ice_col)

	if g.blink_anim > 0.0:
		var bk: float = sin((g.blink_anim / 0.22) * PI)
		var bh: float = (g.H * 0.55) * bk
		c.draw_rect(Rect2(0, 0, g.W, bh), Color.BLACK)
		c.draw_rect(Rect2(0, g.H - bh, g.W, bh), Color.BLACK)
  # Сильный кашель перед смертью от сигарет
	if g.cough_death_timer > 0.0:
		var ck: float = clampf(g.cough_death_timer / 5.5, 0.0, 1.0)
		c.draw_rect(Rect2(0, 0, g.W, g.H), Color(0.18, 0.05, 0.05, ck * 0.45))
		c.draw_string(font, Vector2(158, 126 + sin(g.wobble_t * 24.0) * 2.0), "КАШЕЛЬ! ЗАКУРИ! (%ds)" % int(ceilf(5.5 - g.cough_death_timer)), HORIZONTAL_ALIGNMENT_LEFT, -1, 11, Color(1.0, 0.25, 0.20))

	# Предупреждение о полиции сзади (когда смотрим вперёд)
	if g.police_active and not g.looking_back:
		var flash_r: bool = int(g.wobble_t * 10.0) % 2 == 0
		var p_col := Color(1.0, 0.18, 0.18) if flash_r else Color(0.22, 0.55, 1.0)
		c.draw_string(font, Vector2(184, 86), "ПОЛИЦИЯ! ЖМИ ЗЕРКАЛО!", HORIZONTAL_ALIGNMENT_LEFT, -1, 8, p_col)
	if g.biome_banner_timer > 0.0 and not g.looking_back:
		var ba: float = minf(1.0, g.biome_banner_timer)
		c.draw_rect(Rect2(158, 92, 164, 16), Color(0.04, 0.05, 0.09, 0.82 * ba))
		c.draw_string(font, Vector2(168, 103), "%s // %d М" % [g.BIOME_NAMES[g.current_biome], int(g.distance)], HORIZONTAL_ALIGNMENT_LEFT, -1, 9, Color(0.98, 0.85, 0.35, ba))

	# Сердце
	var hc := Vector2(20, 21)
	var hs: float = g.heart_beat_scale
	var hcol := Color(0.95, 0.15, 0.2) if g.bpm >= 100.0 else Color(0.55, 0.1, 0.2)
	c.draw_set_transform(hc, 0.0, Vector2(hs, hs))
	c.draw_circle(Vector2(-4, -3), 5.0, hcol)
	c.draw_circle(Vector2(4, -3), 5.0, hcol)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-9, -1), Vector2(9, -1), Vector2(0, 10)]), hcol)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	c.draw_string(font, Vector2(33, 25), "%d" % int(g.bpm), HORIZONTAL_ALIGNMENT_LEFT, -1, 12, Color.WHITE if g.bpm >= 100.0 else Color(1.0, 0.25, 0.2))

	# Дофамин
	c.draw_rect(Rect2(66, 9, 68, 22), Color(0.05, 0.05, 0.09, 0.82))
	c.draw_string(font, Vector2(70, 18), "ДОФАМИН", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.4, 0.95, 0.95))
	var dop_col := Color(0.95, 0.2, 0.4) if g.dopamine < 25.0 else Color(0.25, 0.88, 0.95)
	c.draw_rect(Rect2(70, 21, 60.0 * (g.dopamine / 100.0), 6), dop_col)

	# Топливо
	c.draw_rect(Rect2(140, 9, 68, 22), Color(0.05, 0.05, 0.09, 0.82))
	c.draw_string(font, Vector2(144, 18), "ТОПЛИВО", HORIZONTAL_ALIGNMENT_LEFT, -1, 7, Color(0.98, 0.78, 0.25))
	var fuel_col := Color(0.95, 0.2, 0.18) if g.fuel < 25.0 else Color(0.95, 0.68, 0.16)
	c.draw_rect(Rect2(144, 21, 60.0 * (g.fuel / 100.0), 6), fuel_col)

	# Кнопка возврата вперёд (когда смотрим назад)
	if g.looking_back:
		draw_fancy_button(c, g, g.rect_look_front_btn, "ВПЕРЁД", Color(0.22, 0.42, 0.62), 11, true)

	draw_fancy_button(c, g, g.rect_menu_btn, "МЕНЮ", Color(0.18, 0.21, 0.30), 8, false)

static func draw_game_over(c: CanvasItem, g: Node) -> void:
	var font := ThemeDB.fallback_font
	c.draw_rect(Rect2(0, 0, g.W, g.H), Color(0.03, 0.02, 0.05, 0.86))

	c.draw_string(font, Vector2(142, 46), "ПРИЕХАЛИ...", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color(0.98, 0.26, 0.24))
	c.draw_string(font, Vector2(118, 72), g.game_over_reason, HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(0.96, 0.88, 0.55))
	c.draw_string(font, Vector2(162, 92), "ПРОЕХАЛ: %d М" % int(g.distance), HORIZONTAL_ALIGNMENT_LEFT, -1, 10, Color(0.75, 0.82, 0.92))

	c.draw_rect(Rect2(44, 212, 186, 12), Color(0.10, 0.09, 0.12))
	Cockpit.draw_bottle(c, Vector2(66, 206), 1.05, -1.42, 0.15)
	Cockpit.draw_bottle(c, Vector2(98, 198), 0.95, 0.12, 0.45)
	Cockpit.draw_bottle(c, Vector2(182, 214), 1.05, 1.38, 0.05)
	c.draw_circle(Vector2(48, 216), 8.0, Color(0.85, 0.62, 0.12, 0.55))
	c.draw_circle(Vector2(55, 217), 5.0, Color(0.85, 0.62, 0.12, 0.55))

	var hc := Vector2(132, 180 + sin(g.wobble_t * 2.6) * 2.5)
	c.draw_set_transform(hc, -0.32 + sin(g.wobble_t * 1.8) * 0.06, Vector2(1.15, 0.95))
	var hcol := Color(0.88, 0.14, 0.22)
	c.draw_circle(Vector2(-15, -10), 17.0, hcol)
	c.draw_circle(Vector2(15, -10), 17.0, hcol)
	c.draw_colored_polygon(PackedVector2Array([Vector2(-31, -4), Vector2(31, -4), Vector2(0, 32)]), hcol)
	c.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	for i in range(3):
		var by: float = 138.0 - fmod(g.wobble_t * 16.0 + float(i) * 14.0, 34.0)
		var bx: float = 118.0 + float(i) * 12.0 + sin(g.wobble_t * 4.0 + float(i)) * 4.0
		c.draw_circle(Vector2(bx, by), 2.5 + float(i % 2), Color(0.95, 0.85, 0.35, 0.65))

	draw_fancy_button(c, g, g.rect_retry, "ЕЩЁ РАЗ", Color(0.18, 0.58, 0.28), 13, true)
	draw_fancy_button(c, g, g.rect_menu_over, "В МЕНЮ", Color(0.24, 0.27, 0.36), 12, false)

static func draw_fancy_button(c: CanvasItem, g: Node, r: Rect2, label: String, col: Color, font_size: int, highlight: bool = false) -> void:
	var font := ThemeDB.fallback_font
	c.draw_rect(Rect2(r.position.x + 1, r.position.y + 4, r.size.x, r.size.y), Color(0.0, 0.0, 0.0, 0.65))
	c.draw_rect(Rect2(r.position.x, r.position.y + 3, r.size.x, r.size.y), col.darkened(0.45))
	c.draw_rect(r, col)
	c.draw_rect(Rect2(r.position.x + 2, r.position.y + 1, r.size.x - 4, r.size.y * 0.38), Color(1.0, 1.0, 1.0, 0.12))
	c.draw_line(Vector2(r.position.x + 1, r.position.y + 1), Vector2(r.end.x - 1, r.position.y + 1), col.lightened(0.42), 1.5)
	var border_col := Color(0.98, 0.84, 0.28, 0.75 + 0.25 * sin(g.wobble_t * 7.0)) if highlight else col.lightened(0.22)
	c.draw_rect(r, border_col, false, 1.5)
	var txt_w: float = font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size).x
	var tx: float = r.position.x + (r.size.x - txt_w) * 0.5
	var ty: float = r.position.y + r.size.y * 0.5 + float(font_size) * 0.35
	c.draw_string(font, Vector2(tx + 1, ty + 1), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color(0.0, 0.0, 0.0, 0.75))
	c.draw_string(font, Vector2(tx, ty), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
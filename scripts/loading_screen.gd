extends Node2D

var timer: float = 0.0
var duration: float = 1.6
var angle: float = 0.0

func _process(delta: float) -> void:
	timer += delta
	angle += delta * 6.5
	queue_redraw()
	if timer >= duration:
		get_tree().change_scene_to_file("res://scenes/gameplay.tscn")

func _draw() -> void:
	draw_rect(Rect2(0, 0, 480, 270), Color(0.04, 0.04, 0.07))

	# Крутящийся пиксельный кружочек справа внизу
	var center := Vector2(446, 238)
	var radius := 12.0
	var dots := 8
	for i in range(dots):
		var a := angle + (TAU / dots) * i
		var pos := center + Vector2(cos(a), sin(a)) * radius
		var alpha := float(i + 1) / float(dots)
		draw_rect(Rect2(pos.x - 2, pos.y - 2, 4, 4), Color(0.95, 0.8, 0.25, alpha))
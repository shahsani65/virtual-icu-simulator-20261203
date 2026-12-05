extends Control

var phase := 0.0

func _process(delta: float) -> void:
	phase += delta * 2.4
	queue_redraw()

func _draw() -> void:
	var w := size.x
	var h := size.y
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.015, 0.035, 0.04), true)
	for i in range(1, 5):
		var y := h * float(i) / 5.0
		draw_line(Vector2(0, y), Vector2(w, y), Color(0.08, 0.19, 0.18), 1.0)
	for i in range(1, 9):
		var x := w * float(i) / 9.0
		draw_line(Vector2(x, 0), Vector2(x, h), Color(0.08, 0.19, 0.18), 1.0)

	var points := PackedVector2Array()
	for x in range(int(w)):
		var t := float(x) / 105.0 + phase
		var beat := fposmod(t, 1.0)
		var y := h * 0.52
		y -= 4.0 * sin(t * TAU)
		if beat > 0.18 and beat < 0.23:
			y -= 8.0 * sin((beat - 0.18) / 0.05 * PI)
		if beat > 0.28 and beat < 0.31:
			y += 26.0 * sin((beat - 0.28) / 0.03 * PI)
		if beat > 0.31 and beat < 0.35:
			y -= 13.0 * sin((beat - 0.31) / 0.04 * PI)
		if beat > 0.55 and beat < 0.72:
			y -= 5.0 * sin((beat - 0.55) / 0.17 * PI)
		points.append(Vector2(float(x), y))
	if points.size() > 1:
		draw_polyline(points, Color(0.20, 1.0, 0.55), 2.0, true)

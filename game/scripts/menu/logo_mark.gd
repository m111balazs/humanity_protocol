class_name LogoMark
extends Control
## A logó jele: tizenkét osztás, közülük a tizenkettedik ciánkék, középen jelből rajzolt H.
## A geometria megegyezik az icon.svg fájléval (tools/scripts/make_logo.py).

const DESIGN_SIZE: float = 512.0
const TICK_COUNT: int = 12
const TICK_INNER: float = 200.0
const TICK_OUTER: float = 222.0
const TWELFTH_INNER: float = 152.0
const PILLAR_WIDTH: float = 30.0
const PILLAR_X: float = 100.0
const PILLAR_HALF_HEIGHT: float = 110.0
const WAVE_WIDTH: float = 17.0
const WAVE: PackedVector2Array = [
	Vector2(-86, 0), Vector2(-50, 0), Vector2(-24, -60), Vector2(2, 66),
	Vector2(28, -36), Vector2(44, 0), Vector2(86, 0),
]

## 0.0-nál üres, 1.0-nál teljes. Előbb az osztások gyúlnak ki, aztán a H rajzolódik fel.
var reveal: float = 1.0:
	set(value):
		if value != reveal:
			reveal = value
			queue_redraw()


func _draw() -> void:
	var factor: float = minf(size.x, size.y) / DESIGN_SIZE
	draw_set_transform(size * 0.5, 0.0, Vector2.ONE * factor)
	for i: int in range(1, TICK_COUNT + 1):
		var shown: float = clampf(reveal * 1.6 * TICK_COUNT - i + 1.0, 0.0, 1.0)
		if shown == 0.0:
			break
		var direction: Vector2 = Vector2.UP.rotated(i * TAU / TICK_COUNT)
		var is_twelfth: bool = i == TICK_COUNT
		var inner: float = TWELFTH_INNER if is_twelfth else TICK_INNER
		var color := Color(UiStyle.ACCENT if is_twelfth else UiStyle.TEXT, shown)
		draw_line(direction * TICK_OUTER, direction * lerpf(TICK_OUTER, inner, shown), color, 14.0 if is_twelfth else 12.0, true)
	var pillars: float = smoothstep(0.35, 0.75, reveal)
	if pillars > 0.0:
		for side: float in [-1.0, 1.0]:
			var half := Vector2(0.0, PILLAR_HALF_HEIGHT * pillars)
			var center := Vector2(PILLAR_X * side, 0.0)
			draw_line(center - half, center + half, Color(UiStyle.TEXT, pillars), PILLAR_WIDTH, true)
	_draw_wave(smoothstep(0.55, 1.0, reveal))


## A jel balról jobbra fut végig.
func _draw_wave(shown: float) -> void:
	if shown == 0.0:
		return
	var end_x: float = lerpf(WAVE[0].x, WAVE[-1].x, shown)
	var points := PackedVector2Array([WAVE[0]])
	for i: int in range(1, WAVE.size()):
		if WAVE[i].x >= end_x:
			points.append(WAVE[i - 1].lerp(WAVE[i], inverse_lerp(WAVE[i - 1].x, WAVE[i].x, end_x)))
			break
		points.append(WAVE[i])
	draw_polyline(points, UiStyle.ACCENT, WAVE_WIDTH, true)

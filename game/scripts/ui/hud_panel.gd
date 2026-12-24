class_name HudPanel
extends PanelContainer
## A HUD paneljeinek közös alapja: sarokjelek és nyelvváltáskor frissítés.

const BRACKET: float = 18.0

var bracket_color: Color = UiStyle.ACCENT


func _draw() -> void:
	var inset: float = 4.0
	var end: Vector2 = size - Vector2(inset, inset)
	draw_polyline(PackedVector2Array([Vector2(inset, inset + BRACKET), Vector2(inset, inset + 6.0),
		Vector2(inset + 6.0, inset), Vector2(inset + BRACKET, inset)]), bracket_color, 2.0)
	draw_polyline(PackedVector2Array([end - Vector2(0.0, BRACKET), end - Vector2(0.0, 6.0),
		end - Vector2(6.0, 0.0), end - Vector2(BRACKET, 0.0)]), bracket_color, 2.0)


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh()


## A szövegek és értékek újraírása.
func _refresh() -> void:
	pass

class_name TipsWindow
extends GameWindow
## Rövid tippek a játékmenethez.

const TIP_COUNT: int = 8


func _init() -> void:
	super("HUD_WINDOW_TIPS", &"open_tips")
	for i: int in TIP_COUNT:
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 12)
		var number: Label = UiStyle.heading("%02d" % (i + 1), UiStyle.AMBER, 16)
		number.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(number)
		var text: Label = UiStyle.paragraph(560.0)
		text.text = "TIP_%d" % (i + 1)
		row.add_child(text)
		_content.add_child(row)

class_name SkillWindow
extends GameWindow
## A képességfa. Egyelőre egyetlen, középső csomópont van rajta.

const NODE_SIZE: float = 116.0

var _skills: SkillTree


func _init(skills: SkillTree) -> void:
	super("HUD_WINDOW_SKILLS", &"open_skills")
	_skills = skills
	_skills.changed.connect(refresh_if_open)


func _refresh() -> void:
	UiStyle.clear(_content)
	var unlocked: bool = _skills.is_unlocked(SkillTree.AWAKENING)
	_content.add_child(UiStyle.label(tr("SKILL_POINTS") % _skills.get_free_points(), UiStyle.AMBER))
	var stage := CenterContainer.new()
	stage.custom_minimum_size.y = 230
	stage.draw.connect(_draw_rings.bind(stage, unlocked))
	_content.add_child(stage)
	var node := PanelContainer.new()
	node.custom_minimum_size = Vector2(NODE_SIZE, NODE_SIZE)
	node.add_theme_stylebox_override(&"panel", UiStyle.box(
		Color(0.08, 0.25, 0.3) if unlocked else UiStyle.RAISED, 18,
		UiStyle.ACCENT if unlocked or _skills.can_unlock(SkillTree.AWAKENING) else UiStyle.LINE, 34))
	node.add_child(UiStyle.icon(load("res://ui/icons/awakening.svg"), 72))
	node.modulate.a = 1.0 if unlocked or _skills.can_unlock(SkillTree.AWAKENING) else 0.6
	stage.add_child(node)
	var title: Label = UiStyle.heading("SKILL_AWAKENING_NAME")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(title)
	var description: Label = UiStyle.paragraph(560.0)
	description.text = "SKILL_AWAKENING_DESC"
	description.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_content.add_child(description)
	var button: Button = UiStyle.button("SKILL_UNLOCK", _skills.unlock.bind(SkillTree.AWAKENING))
	button.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	button.disabled = not _skills.can_unlock(SkillTree.AWAKENING)
	if unlocked:
		button.text = "SKILL_UNLOCKED"
	elif button.disabled:
		button.text = "SKILL_NEED_POINT"
	_content.add_child(button)


func _draw_rings(stage: Control, unlocked: bool) -> void:
	var color: Color = UiStyle.ACCENT if unlocked else UiStyle.LINE
	for i: int in 3:
		stage.draw_arc(stage.size * 0.5, 82.0 + i * 14.0, 0.4 * i, 0.4 * i + TAU * (0.8 - i * 0.2), 48, Color(color, 0.7 - i * 0.2), 1.5)

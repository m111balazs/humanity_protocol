class_name QuestWindow
extends GameWindow
## Küldetésnapló: futó és teljesített küldetések, a követett kiválasztása.

const TEXT_WIDTH: float = 440.0

var _quest_log: QuestLog


func _init(quest_log: QuestLog) -> void:
	super("HUD_WINDOW_QUESTS", &"open_quests")
	_quest_log = quest_log
	_quest_log.tracked_changed.connect(refresh_if_open)
	_quest_log.quest_started.connect(func(_quest: Quest) -> void: refresh_if_open())
	_quest_log.quest_completed.connect(func(_quest: Quest) -> void: refresh_if_open())


func _refresh() -> void:
	UiStyle.clear(_content)
	_add_section("QUEST_MAIN", func(quest: Quest) -> bool:
		return quest.kind == Quest.Kind.ACT and _quest_log.is_active(quest))
	_add_section("QUEST_SIDE", func(quest: Quest) -> bool:
		return quest.kind == Quest.Kind.SIDE and _quest_log.is_active(quest))
	_add_section("QUEST_COMPLETED", _quest_log.is_done)


func _add_section(title_key_text: String, filter: Callable) -> void:
	var quests: Array[Quest] = _quest_log.quests.filter(filter)
	if quests.is_empty():
		return
	_content.add_child(UiStyle.label(title_key_text, UiStyle.MUTED, 14))
	for quest: Quest in quests:
		_content.add_child(_create_done_row(quest) if _quest_log.is_done(quest) else _create_row(quest))


func _create_done_row(quest: Quest) -> Control:
	return UiStyle.label(quest.get_title(), UiStyle.MUTED.darkened(0.15), 15)


func _create_row(quest: Quest) -> Control:
	var is_tracked: bool = quest == _quest_log.tracked
	var row := HBoxContainer.new()
	var texts := VBoxContainer.new()
	texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	row.add_child(texts)
	var title: Label = UiStyle.paragraph(TEXT_WIDTH, UiStyle.ACCENT if is_tracked else UiStyle.TEXT, 17)
	title.text = quest.get_title()
	texts.add_child(title)
	var hint: Label = UiStyle.paragraph(TEXT_WIDTH, UiStyle.MUTED, 14)
	hint.text = "%s\n%d / %d   %s" % [quest.get_hint(), _quest_log.get_progress(quest), quest.target, tr("QUEST_REWARD") % quest.xp]
	texts.add_child(hint)
	var button: Button = UiStyle.button("QUEST_TRACKED" if is_tracked else "QUEST_TRACK", _quest_log.track.bind(quest))
	button.disabled = is_tracked
	button.custom_minimum_size.x = 110
	button.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(button)
	return row

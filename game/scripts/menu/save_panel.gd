class_name SavePanel
extends VBoxContainer
## A mentések listája. Betöltéskor a létező mentéseket, mentéskor az összes kézi helyet mutatja.

signal closed

enum Mode { LOAD, SAVE }

const ROW_WIDTH: float = 520.0

var _mode: Mode
var _list := VBoxContainer.new()
var _message: Label = MenuUi.label("", 20, UiStyle.MUTED)
var _back: Button
## Mentéskor a foglalt hely csak második kattintásra íródik felül.
var _confirm_slot: String = ""


func _init(mode: Mode) -> void:
	_mode = mode


func _ready() -> void:
	add_theme_constant_override(&"separation", 12)
	add_child(MenuUi.title("SAVE_LOAD_TITLE" if _mode == Mode.LOAD else "SAVE_SAVE_TITLE"))
	_list.custom_minimum_size.x = ROW_WIDTH
	add_child(_list)
	add_child(_message)
	_back = MenuUi.item("MENU_BACK", closed.emit, 24)
	add_child(_back)
	visibility_changed.connect(func() -> void:
		if is_visible_in_tree():
			_show_message("")
			_confirm_slot = ""
			_refresh())


func focus_first() -> void:
	var first: Control = _list.get_child(0) if _list.get_child_count() > 0 else _back
	first.grab_focus()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready() and is_visible_in_tree():
		_refresh()


func _refresh() -> void:
	for row: Node in _list.get_children():
		_list.remove_child(row)
		row.queue_free()
	var slots: Array[String] = SaveManager.get_used_slots() if _mode == Mode.LOAD else SaveManager.MANUAL_SLOTS
	for slot: String in slots:
		var row: Button = MenuUi.item(_describe(slot), _on_slot_pressed.bind(slot), 22)
		row.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
		_list.add_child(row)
	if _mode == Mode.LOAD and slots.is_empty():
		_show_message("SAVE_NONE")


func _describe(slot: String) -> String:
	var slot_name: String = _get_slot_name(slot)
	if not SaveManager.has_save(slot):
		return "%s\n%s" % [slot_name, tr("SAVE_EMPTY")]
	var info: Dictionary = SaveManager.get_info(slot)
	if info.is_empty():
		return "%s\n%s" % [slot_name, tr("SAVE_BROKEN")]
	var bias: int = Time.get_time_zone_from_system()["bias"] * 60
	var date: String = Time.get_datetime_string_from_unix_time(int(info["saved_at"]) + bias, true).left(16)
	var minutes: int = floori(float(info["playtime"]) / 60.0)
	var played: String = "%d:%02d" % [floori(minutes / 60.0), minutes % 60]
	var act: String = tr("MENU_ACT_1") if int(info["act"]) == 1 else tr("MENU_ACT_2")
	return "%s · %s\n%s" % [slot_name, act, tr("SAVE_PLAYED") % [date, played]]


func _get_slot_name(slot: String) -> String:
	match slot:
		SaveManager.AUTO_SLOT:
			return tr("SAVE_AUTO")
		SaveManager.OLD_AUTO_SLOT:
			return tr("SAVE_AUTO_OLD")
	return tr("SAVE_SLOT") % (SaveManager.MANUAL_SLOTS.find(slot) + 1)


func _on_slot_pressed(slot: String) -> void:
	if _mode == Mode.LOAD:
		if not GameFlow.load_game(slot):
			_show_message("SAVE_BROKEN")
	elif SaveManager.has_save(slot) and _confirm_slot != slot:
		_confirm_slot = slot
		_show_message("SAVE_OVERWRITE")
	else:
		_confirm_slot = ""
		_show_message("SAVE_DONE" if SaveManager.save_game(slot) else "SAVE_FAILED")
		_refresh()
		(_list.get_child(SaveManager.MANUAL_SLOTS.find(slot)) as Control).grab_focus()


func _show_message(key: String) -> void:
	_message.text = key

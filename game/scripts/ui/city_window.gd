class_name CityWindow
extends GameWindow
## A város szintje, és hogy miből jött a tapasztalat.

var _city: CityProgress


func _init(city: CityProgress) -> void:
	super("HUD_WINDOW_CITY", &"open_city")
	_city = city
	_city.xp_changed.connect(refresh_if_open)


func _refresh() -> void:
	UiStyle.clear(_content)
	_content.add_child(UiStyle.heading(tr("HUD_CITY_LEVEL") % _city.level, UiStyle.AMBER, 22))
	var bar := ProgressBar.new()
	bar.show_percentage = false
	bar.custom_minimum_size.y = 14
	bar.max_value = _city.get_xp_to_next()
	bar.value = _city.xp
	_content.add_child(bar)
	var is_max: bool = _city.level == CityProgress.MAX_LEVEL
	_content.add_child(UiStyle.label("CITY_MAX_LEVEL" if is_max else tr("CITY_XP") % [_city.xp, _city.get_xp_to_next()]))
	_content.add_child(UiStyle.label(tr("CITY_BONUS") % CityProgress.STORAGE_PER_LEVEL, UiStyle.MUTED, 15))
	_content.add_child(HSeparator.new())
	_content.add_child(UiStyle.label("CITY_SOURCES", UiStyle.MUTED, 14))
	for source: CityProgress.Source in CityProgress.Source.values():
		var planned: bool = CityProgress.PLANNED_SOURCES.has(source)
		var color: Color = UiStyle.MUTED.darkened(0.25) if planned else UiStyle.TEXT
		var row := HBoxContainer.new()
		var source_label: Label = UiStyle.label("CITY_SOURCE_" + CityProgress.SOURCE_KEYS[source].to_upper(), color)
		source_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(source_label)
		row.add_child(UiStyle.label("CITY_LATER" if planned else tr("QUEST_REWARD") % _city.get_source_total(source), color))
		_content.add_child(row)

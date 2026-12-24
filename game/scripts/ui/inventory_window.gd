class_name InventoryWindow
extends GameWindow
## A gyűjtött nyersanyagok mennyisége, bevétele és leírása.

var _colony: Colony


func _init(colony: Colony) -> void:
	super("HUD_WINDOW_INVENTORY", &"open_inventory")
	_colony = colony
	_colony.stock_changed.connect(refresh_if_open)


func _refresh() -> void:
	UiStyle.clear(_content)
	for kind: ResourceKind.Id in ResourceKind.Id.values():
		var row := HBoxContainer.new()
		row.add_theme_constant_override(&"separation", 16)
		_content.add_child(row)
		row.add_child(UiStyle.icon(ResourceKind.get_icon(kind), 56))
		var texts := VBoxContainer.new()
		texts.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_child(texts)
		var header := HBoxContainer.new()
		header.add_theme_constant_override(&"separation", 14)
		texts.add_child(header)
		var title: Label = UiStyle.heading(ResourceKind.get_display_name(kind), ResourceKind.COLORS[kind], 18)
		title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		header.add_child(title)
		header.add_child(UiStyle.label(tr("HUD_PER_MINUTE") % roundi(_colony.get_income_per_minute(kind)), UiStyle.MUTED, 14))
		header.add_child(UiStyle.label("%d / %d" % [_colony.get_stock(kind), _colony.storage_capacity], UiStyle.TEXT, 18))
		var bar := ProgressBar.new()
		bar.show_percentage = false
		bar.custom_minimum_size.y = 8
		bar.max_value = _colony.storage_capacity
		bar.value = _colony.get_stock(kind)
		bar.modulate = ResourceKind.COLORS[kind].lightened(0.2)
		texts.add_child(bar)
		var description: Label = UiStyle.paragraph(500.0, UiStyle.MUTED, 15)
		description.text = ResourceKind.get_description(kind)
		texts.add_child(description)

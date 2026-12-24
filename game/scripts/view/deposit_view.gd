class_name DepositView
extends Node3D
## Egy lelőhely modellje és a makró térképről is olvasható felirata.

const LABEL_HEIGHT: float = 6.5

var deposit: Deposit

var _label: Label3D


func setup(p_deposit: Deposit, ground_height: float, index: int) -> void:
	deposit = p_deposit
	position = Vector3(deposit.position.x, ground_height, deposit.position.y)
	var model := MeshInstance3D.new()
	model.mesh = LowPolyModels.deposit(deposit.resource, index + 1)
	add_child(model)
	if index == 0:
		var wreck := MeshInstance3D.new()
		wreck.mesh = LowPolyModels.wreck()
		add_child(wreck)
		add_child(_create_smoke())
	_label = Label3D.new()
	_label.font = UiStyle.create_theme().default_font
	_label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_label.fixed_size = true
	_label.pixel_size = 0.0007
	_label.font_size = 26
	_label.outline_size = 10
	_label.no_depth_test = true
	_label.modulate = ResourceKind.COLORS[deposit.resource]
	_label.position.y = LABEL_HEIGHT
	add_child(_label)
	refresh()


func refresh() -> void:
	var amount: String = str(deposit.amount) if deposit.amount > 0 else tr("HUD_DEPLETED")
	_label.text = "%s\n%s: %s" % [tr(deposit.name_key), ResourceKind.get_display_name(deposit.resource), amount]
	if deposit.assigned_drones > 0:
		_label.text += "  ·  " + tr("HUD_DRONE_COUNT") % deposit.assigned_drones


func get_bounds() -> AABB:
	var size := Vector3(Deposit.RADIUS * 2.0, 3.0, Deposit.RADIUS * 2.0)
	return AABB(global_position - Vector3(Deposit.RADIUS, 0.0, Deposit.RADIUS), size)


func _create_smoke() -> CPUParticles3D:
	var smoke := CPUParticles3D.new()
	var puff := SphereMesh.new()
	puff.radius = 0.5
	puff.height = 1.0
	puff.radial_segments = 6
	puff.rings = 2
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.16, 0.13, 0.15, 0.55)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	puff.material = material
	smoke.mesh = puff
	smoke.amount = 18
	smoke.lifetime = 5.0
	smoke.preprocess = 5.0
	smoke.position = Vector3(2.7, 1.2, -3.3)
	smoke.direction = Vector3(0.3, 1, 0.1)
	smoke.spread = 8.0
	smoke.gravity = Vector3.ZERO
	smoke.initial_velocity_min = 1.6
	smoke.initial_velocity_max = 2.4
	smoke.scale_amount_min = 1.0
	smoke.scale_amount_max = 2.6
	return smoke

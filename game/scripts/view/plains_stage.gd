class_name PlainsStage
extends Node3D
## A Vörös lapály díszletként: ezt mutatja a főmenü háttere és a nyitó cinematic is.
## A domborzat ugyanaz, mint a játékban, de város nélkül.

const RELAY_POSITION: Vector2 = Vector2(17, -27)
const RELAY_SCALE: float = 1.7
const FOG_COLOR: Color = Color(0.5, 0.21, 0.15)
const SMOKE_COLOR: Color = Color(0.13, 0.08, 0.09)

var map := RegionMap.new()
var environment := Environment.new()
var sun := DirectionalLight3D.new()
var network := ShaderMaterial.new()
var noise_texture := NoiseTexture2D.new()

var _beacon := OmniLight3D.new()


func _ready() -> void:
	_create_noise()
	_create_environment()
	_create_ground()
	_create_relay()
	for i: int in map.deposits.size():
		var deposit: Deposit = map.deposits[i]
		_add_mesh(LowPolyModels.deposit(deposit.resource, i), deposit.position)
	var wreck: MeshInstance3D = _add_mesh(LowPolyModels.wreck(), map.deposits[0].position)
	wreck.add_child(_create_smoke())
	add_child(_create_dust())


func ground(point: Vector2) -> Vector3:
	return Vector3(point.x, map.height_at(point), point.y)


## A relé fénye 0.0 és 1.0 között.
func set_beacon(energy: float) -> void:
	_beacon.light_energy = energy * 6.0


## Vízszintes vagy álló zajréteg a megadott mérettel.
func create_cloud(size: Vector2, opacity: float, coverage: float) -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = size
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/cloud_layer.gdshader")
	material.set_shader_parameter(&"noise_texture", noise_texture)
	material.set_shader_parameter(&"opacity", opacity)
	material.set_shader_parameter(&"coverage", coverage)
	var cloud := MeshInstance3D.new()
	cloud.mesh = quad
	cloud.material_override = material
	cloud.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return cloud


func _create_noise() -> void:
	var noise := FastNoiseLite.new()
	noise.frequency = 0.012
	noise.fractal_octaves = 5
	noise_texture.width = 512
	noise_texture.height = 512
	noise_texture.seamless = true
	noise_texture.generate_mipmaps = true
	noise_texture.noise = noise


func _create_environment() -> void:
	var sky_material := ShaderMaterial.new()
	sky_material.shader = preload("res://shaders/red_sky.gdshader")
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment.background_mode = Environment.BG_SKY
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.5, 0.36, 0.5)
	environment.ambient_light_energy = 0.55
	environment.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment.glow_enabled = true
	environment.glow_intensity = 0.7
	environment.glow_bloom = 0.04
	environment.fog_enabled = true
	environment.fog_mode = Environment.FOG_MODE_DEPTH
	environment.fog_light_color = FOG_COLOR
	environment.fog_density = 0.95
	environment.fog_depth_begin = 20.0
	environment.fog_depth_end = 190.0
	environment.fog_sky_affect = 0.0
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	# Alacsonyan álló csillag: a szürkület itt nem napszak, hanem helyszín.
	sun.rotation_degrees = Vector3(-9, 160, 0)
	sun.light_color = Color(1.0, 0.62, 0.38)
	sun.light_energy = 1.7
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 140.0
	add_child(sun)


func _create_ground() -> void:
	var terrain := TerrainView.new()
	terrain.ground_shader = preload("res://shaders/macro_grid.gdshader")
	add_child(terrain)
	terrain.setup(map)
	network.shader = preload("res://shaders/signal_ground.gdshader")
	network.set_shader_parameter(&"pulse_center", RELAY_POSITION)
	(terrain.get_child(0) as MeshInstance3D).material_overlay = network


func _create_relay() -> void:
	var relay: MeshInstance3D = _add_mesh(LowPolyModels.building(BuildingType.Id.RELAY), RELAY_POSITION)
	relay.scale = Vector3.ONE * RELAY_SCALE
	_beacon.light_color = LowPolyModels.CYAN
	_beacon.omni_range = 14.0
	_beacon.position.y = 8.4
	relay.add_child(_beacon)


func _add_mesh(mesh: Mesh, point: Vector2) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = ground(point)
	add_child(instance)
	return instance


func _create_smoke() -> GPUParticles3D:
	var process := ParticleProcessMaterial.new()
	process.direction = Vector3(0.35, 1, 0)
	process.spread = 8.0
	process.gravity = Vector3(0.25, 0.1, 0)
	process.initial_velocity_min = 1.0
	process.initial_velocity_max = 1.6
	process.scale_min = 0.8
	process.scale_max = 1.4
	var growth := CurveTexture.new()
	growth.curve = Curve.new()
	growth.curve.max_value = 5.0
	growth.curve.add_point(Vector2(0, 0.6))
	growth.curve.add_point(Vector2(1, 5.0))
	process.scale_curve = growth
	process.color_ramp = _fade_ramp(SMOKE_COLOR, 0.5)
	var smoke: GPUParticles3D = _create_particles(process, 1.0, 60, 14.0)
	smoke.position = Vector3(0.5, 1.5, -3.0)
	return smoke


## Lebegő hordozópor a kamera körül.
func _create_dust() -> GPUParticles3D:
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_box_extents = Vector3(30, 5, 30)
	process.direction = Vector3(1, 0.15, 0.2)
	process.spread = 25.0
	process.gravity = Vector3.ZERO
	process.initial_velocity_min = 0.4
	process.initial_velocity_max = 1.4
	process.scale_min = 0.5
	process.scale_max = 1.4
	process.color_ramp = _fade_ramp(Color(1.0, 0.75, 0.58), 0.55)
	var dust: GPUParticles3D = _create_particles(process, 0.06, 500, 16.0)
	dust.position.y = 5.0
	return dust


func _create_particles(process: ParticleProcessMaterial, size: float, amount: int, lifetime: float) -> GPUParticles3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	var spot := GradientTexture2D.new()
	spot.fill = GradientTexture2D.FILL_RADIAL
	spot.fill_from = Vector2(0.5, 0.5)
	spot.fill_to = Vector2(0.5, 0.0)
	spot.gradient = Gradient.new()
	spot.gradient.set_color(0, Color.WHITE)
	spot.gradient.set_color(1, Color(1, 1, 1, 0))
	material.albedo_texture = spot
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	quad.material = material
	var particles := GPUParticles3D.new()
	particles.draw_pass_1 = quad
	particles.process_material = process
	particles.amount = amount
	particles.lifetime = lifetime
	particles.preprocess = lifetime
	particles.visibility_aabb = AABB(Vector3(-60, -20, -60), Vector3(120, 60, 120))
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return particles


static func _fade_ramp(color: Color, alpha: float) -> GradientTexture1D:
	var ramp := GradientTexture1D.new()
	ramp.gradient = Gradient.new()
	ramp.gradient.offsets = [0.0, 0.2, 1.0]
	ramp.gradient.colors = [Color(color, 0.0), Color(color, alpha), Color(color, 0.0)]
	return ramp

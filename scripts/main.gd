extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_vehicle.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/traffic_car.gd")
const ROAD_SHADER = preload("res://shaders/asphalt.gdshader")
const FACADE_SHADER = preload("res://shaders/facade.gdshader")

const ROAD_SPACING := 180.0
const ROAD_EXTENT := 1260.0
const BLOCK_COUNT := 6

var world_environment: WorldEnvironment
var environment_data: Environment
var sky_material: ProceduralSkyMaterial
var sun: DirectionalLight3D
var road_material: ShaderMaterial
var facade_materials: Array[ShaderMaterial] = []
var street_lights: Array[OmniLight3D] = []
var rain_particles: GPUParticles3D
var player: VehicleBody3D
var speed_label: Label
var weather_selector: OptionButton
var weather_mode := 0

func _ready() -> void:
	randomize()
	_setup_environment()
	_build_ground()
	_build_roads()
	_build_city()
	_build_street_lights()
	_spawn_traffic()
	_spawn_player()
	_setup_rain()
	_build_hud()
	_set_weather(0)

func _process(_delta: float) -> void:
	if is_instance_valid(player) and is_instance_valid(speed_label):
		var speed_kmh := roundi(player.linear_velocity.length() * 3.6)
		speed_label.text = "%03d km/h" % speed_kmh
	if is_instance_valid(rain_particles) and is_instance_valid(player):
		rain_particles.global_position = player.global_position + Vector3(0.0, 9.0, 0.0)

func _setup_environment() -> void:
	environment_data = Environment.new()
	environment_data.background_mode = Environment.BG_SKY
	sky_material = ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.34, 0.62)
	sky_material.sky_horizon_color = Color(0.62, 0.76, 0.86)
	sky_material.ground_bottom_color = Color(0.16, 0.19, 0.22)
	sky_material.ground_horizon_color = Color(0.55, 0.62, 0.67)
	var sky := Sky.new()
	sky.sky_material = sky_material
	environment_data.sky = sky
	environment_data.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment_data.ambient_light_color = Color(0.58, 0.68, 0.78)
	environment_data.ambient_light_energy = 0.8
	environment_data.reflected_light_source = Environment.REFLECTION_SOURCE_BG
	environment_data.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	environment_data.glow_enabled = true
	environment_data.glow_intensity = 0.42
	environment_data.fog_enabled = true
	environment_data.fog_light_color = Color(0.63, 0.72, 0.79)
	environment_data.fog_density = 0.00055

	world_environment = WorldEnvironment.new()
	world_environment.environment = environment_data
	add_child(world_environment)

	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-48.0, -32.0, 0.0)
	sun.light_color = Color(1.0, 0.91, 0.78)
	sun.light_energy = 1.35
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 150.0
	add_child(sun)

	road_material = ShaderMaterial.new()
	road_material.shader = ROAD_SHADER
	road_material.set_shader_parameter("wetness", 0.0)
	road_material.set_shader_parameter("road_tint", Vector3(0.105, 0.12, 0.135))

func _build_ground() -> void:
	var ground := MeshInstance3D.new()
	var ground_mesh := PlaneMesh.new()
	ground_mesh.size = Vector2(ROAD_EXTENT * 2.0, ROAD_EXTENT * 2.0)
	ground.mesh = ground_mesh
	ground.position.y = -0.24
	var grass := StandardMaterial3D.new()
	grass.albedo_color = Color(0.12, 0.19, 0.13)
	grass.roughness = 1.0
	ground.material_override = grass
	add_child(ground)

	var ground_body := StaticBody3D.new()
	ground_body.position.y = -0.28
	var ground_collision := CollisionShape3D.new()
	var ground_shape := BoxShape3D.new()
	ground_shape.size = Vector3(ROAD_EXTENT * 2.0, 0.25, ROAD_EXTENT * 2.0)
	ground_collision.shape = ground_shape
	ground_body.add_child(ground_collision)
	add_child(ground_body)

func _build_roads() -> void:
	for index in range(-BLOCK_COUNT / 2, BLOCK_COUNT / 2 + 1):
		var coordinate := float(index) * ROAD_SPACING
		_add_road_strip(Vector3(0.0, -0.105, coordinate), false)
		_add_road_strip(Vector3(coordinate, -0.105, 0.0), true)

func _add_road_strip(origin: Vector3, rotated: bool) -> void:
	var road_body := StaticBody3D.new()
	road_body.position = origin
	if rotated:
		road_body.rotation.y = PI * 0.5
	var collision := CollisionShape3D.new()
	var collision_shape := BoxShape3D.new()
	collision_shape.size = Vector3(ROAD_EXTENT * 2.0, 0.22, 18.0)
	collision.shape = collision_shape
	collision.position.y = -0.045
	road_body.add_child(collision)
	add_child(road_body)

	var road := MeshInstance3D.new()
	var mesh := PlaneMesh.new()
	mesh.size = Vector2(ROAD_EXTENT * 2.0, 18.0)
	road.mesh = mesh
	road.material_override = road_material
	road.position = origin + Vector3(0.0, 0.06, 0.0)
	road.rotation.y = PI * 0.5 if rotated else 0.0
	add_child(road)

	var sidewalk_material := StandardMaterial3D.new()
	sidewalk_material.albedo_color = Color(0.31, 0.33, 0.34)
	sidewalk_material.roughness = 0.96
	for side in [-1.0, 1.0]:
		var sidewalk := MeshInstance3D.new()
		var sidewalk_mesh := PlaneMesh.new()
		sidewalk_mesh.size = Vector2(ROAD_EXTENT * 2.0, 2.6)
		sidewalk.mesh = sidewalk_mesh
		sidewalk.material_override = sidewalk_material
		var sidewalk_offset := Vector3(side * 10.35, 0.0, 0.0) if rotated else Vector3(0.0, 0.0, side * 10.35)
		sidewalk.position = origin + sidewalk_offset + Vector3(0.0, 0.005, 0.0)
		sidewalk.rotation.y = PI * 0.5 if rotated else 0.0
		add_child(sidewalk)

func _build_city() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 48291
	for x_index in range(-3, 3):
		for z_index in range(-3, 3):
			var block_center := Vector3((float(x_index) + 0.5) * ROAD_SPACING, 0.0, (float(z_index) + 0.5) * ROAD_SPACING)
			var buildings_in_block := rng.randi_range(2, 4)
			for building_index in range(buildings_in_block):
				var width := rng.randf_range(24.0, 54.0)
				var depth := rng.randf_range(24.0, 52.0)
				var height := rng.randf_range(14.0, 78.0)
				var offset_x := rng.randf_range(-54.0, 54.0)
				var offset_z := rng.randf_range(-54.0, 54.0)
				var tint := Color.from_hsv(rng.randf_range(0.52, 0.65), rng.randf_range(0.10, 0.28), rng.randf_range(0.48, 0.76))
				_add_building(block_center + Vector3(offset_x, 0.0, offset_z), Vector3(width, height, depth), tint)

func _add_building(origin: Vector3, dimensions: Vector3, tint: Color) -> void:
	var building := StaticBody3D.new()
	building.position = origin
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = dimensions
	collision.shape = shape
	collision.position.y = dimensions.y * 0.5
	building.add_child(collision)

	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	mesh_instance.mesh = mesh
	mesh_instance.position.y = dimensions.y * 0.5
	var material := ShaderMaterial.new()
	material.shader = FACADE_SHADER
	material.set_shader_parameter("base_color", tint)
	material.set_shader_parameter("window_color", Vector3(0.57, 0.78, 0.94))
	material.set_shader_parameter("night_factor", 0.0)
	mesh_instance.material_override = material
	facade_materials.append(material)
	building.add_child(mesh_instance)
	add_child(building)

func _build_street_lights() -> void:
	for position_x in [-360.0, 0.0, 360.0]:
		for position_z in [-360.0, 360.0]:
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.075
			pole_mesh.bottom_radius = 0.11
			pole_mesh.height = 7.0
			pole.mesh = pole_mesh
			pole.position = Vector3(position_x + 9.0, 3.5, position_z + 9.0)
			var metal := StandardMaterial3D.new()
			metal.albedo_color = Color(0.09, 0.11, 0.13)
			metal.metallic = 0.72
			pole.material_override = metal
			add_child(pole)

			var lamp := OmniLight3D.new()
			lamp.position = pole.position + Vector3(0.0, 3.2, 0.0)
			lamp.light_color = Color(0.72, 0.83, 1.0)
			lamp.light_energy = 0.65
			lamp.omni_range = 27.0
			lamp.shadow_enabled = false
			lamp.visible = false
			add_child(lamp)
			street_lights.append(lamp)

func _spawn_traffic() -> void:
	var clockwise: Array[Vector3] = [
		Vector3(-540.0, 0.48, -543.0),
		Vector3(543.0, 0.48, -540.0),
		Vector3(540.0, 0.48, 543.0),
		Vector3(-543.0, 0.48, 540.0)
	]
	var counter_clockwise: Array[Vector3] = [
		Vector3(540.0, 0.48, -537.0),
		Vector3(-537.0, 0.48, -540.0),
		Vector3(-540.0, 0.48, 537.0),
		Vector3(537.0, 0.48, 540.0)
	]
	var traffic_colors: Array[Color] = [
		Color(0.68, 0.12, 0.08), Color(0.78, 0.78, 0.72),
		Color(0.07, 0.15, 0.22), Color(0.56, 0.57, 0.59),
		Color(0.12, 0.31, 0.18), Color(0.78, 0.43, 0.08),
		Color(0.16, 0.18, 0.22), Color(0.72, 0.72, 0.75)
	]
	for index in range(16):
		var traffic := StreetDriveTrafficCar.new()
		add_child(traffic)
		var route := clockwise if index % 2 == 0 else counter_clockwise
		var fraction := float(index / 2) / 8.0
		traffic.configure(route, fraction, 15.0 + float(index % 4) * 1.7, traffic_colors[index % traffic_colors.size()])

func _spawn_player() -> void:
	player = VehicleBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	add_child(player)
	player.global_position = Vector3(0.0, 0.78, 22.0)

func _setup_rain() -> void:
	rain_particles = GPUParticles3D.new()
	rain_particles.name = "Rain"
	rain_particles.amount = 620
	rain_particles.lifetime = 1.2
	rain_particles.local_coords = false
	rain_particles.emitting = false
	var rain_process := ParticleProcessMaterial.new()
	rain_process.direction = Vector3(0.0, -1.0, 0.0)
	rain_process.spread = 3.0
	rain_process.initial_velocity_min = 19.0
	rain_process.initial_velocity_max = 27.0
	rain_process.gravity = Vector3(0.0, -9.8, 0.0)
	rain_process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_BOX
	rain_process.emission_box_extents = Vector3(34.0, 9.0, 34.0)
	rain_particles.process_material = rain_process
	var streak := BoxMesh.new()
	streak.size = Vector3(0.018, 0.62, 0.018)
	var rain_material := StandardMaterial3D.new()
	rain_material.albedo_color = Color(0.58, 0.72, 0.85, 0.62)
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	streak.material = rain_material
	rain_particles.draw_pass_1 = streak
	add_child(rain_particles)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var ui := Control.new()
	ui.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui.mouse_filter = Control.MOUSE_FILTER_PASS
	layer.add_child(ui)

	speed_label = Label.new()
	speed_label.text = "000 km/h"
	speed_label.position = Vector2(34.0, 24.0)
	speed_label.add_theme_font_size_override("font_size", 34)
	speed_label.add_theme_color_override("font_color", Color(0.94, 0.97, 1.0))
	speed_label.add_theme_color_override("font_shadow_color", Color(0.02, 0.04, 0.08, 0.9))
	speed_label.add_theme_constant_override("shadow_offset_x", 2)
	speed_label.add_theme_constant_override("shadow_offset_y", 2)
	ui.add_child(speed_label)

	var subtitle := Label.new()
	subtitle.text = "STREETDRIVE  /  COASTAL DISTRICT"
	subtitle.position = Vector2(36.0, 66.0)
	subtitle.add_theme_font_size_override("font_size", 13)
	subtitle.add_theme_color_override("font_color", Color(0.72, 0.83, 0.91))
	ui.add_child(subtitle)

	weather_selector = OptionButton.new()
	weather_selector.position = Vector2(900.0, 24.0)
	weather_selector.size = Vector2(168.0, 48.0)
	weather_selector.add_item("CLEAR")
	weather_selector.add_item("CLOUDY")
	weather_selector.add_item("RAIN")
	weather_selector.add_item("NIGHT")
	weather_selector.item_selected.connect(_set_weather)
	ui.add_child(weather_selector)

	var camera_button := Button.new()
	camera_button.text = "COCKPIT / EXTERIOR"
	camera_button.position = Vector2(1080.0, 24.0)
	camera_button.size = Vector2(172.0, 48.0)
	camera_button.add_theme_font_size_override("font_size", 13)
	camera_button.pressed.connect(Callable(player, "toggle_camera"))
	ui.add_child(camera_button)

	_add_hold_button(ui, "◀", "steer_left", Vector2(38.0, 570.0), Vector2(92.0, 92.0))
	_add_hold_button(ui, "▶", "steer_right", Vector2(140.0, 570.0), Vector2(92.0, 92.0))
	_add_hold_button(ui, "BRAKE", "brake", Vector2(948.0, 570.0), Vector2(118.0, 92.0))
	_add_hold_button(ui, "ACCEL", "accelerate", Vector2(1080.0, 550.0), Vector2(150.0, 112.0))

	var hint := Label.new()
	hint.text = "WASD / ARROWS  •  TOUCH TO DRIVE"
	hint.position = Vector2(465.0, 680.0)
	hint.add_theme_font_size_override("font_size", 12)
	hint.add_theme_color_override("font_color", Color(0.78, 0.85, 0.91, 0.8))
	ui.add_child(hint)

func _add_hold_button(parent: Control, caption: String, action: String, position: Vector2, button_size: Vector2) -> void:
	var button := Button.new()
	button.text = caption
	button.position = position
	button.size = button_size
	button.add_theme_font_size_override("font_size", 19)
	button.button_down.connect(_press_action.bind(action))
	button.button_up.connect(_release_action.bind(action))
	parent.add_child(button)

func _press_action(action: String) -> void:
	Input.action_press(action)

func _release_action(action: String) -> void:
	Input.action_release(action)

func _set_weather(index: int) -> void:
	weather_mode = index
	var wetness := 0.0
	var is_night := false
	match index:
		0:
			sun.light_energy = 1.35
			sun.light_color = Color(1.0, 0.91, 0.78)
			environment_data.ambient_light_color = Color(0.58, 0.68, 0.78)
			environment_data.ambient_light_energy = 0.8
			environment_data.fog_density = 0.00055
			environment_data.fog_light_color = Color(0.63, 0.72, 0.79)
			sky_material.sky_top_color = Color(0.12, 0.34, 0.62)
			sky_material.sky_horizon_color = Color(0.62, 0.76, 0.86)
		1:
			sun.light_energy = 0.82
			sun.light_color = Color(0.76, 0.81, 0.86)
			environment_data.ambient_light_color = Color(0.49, 0.56, 0.64)
			environment_data.ambient_light_energy = 0.72
			environment_data.fog_density = 0.0011
			environment_data.fog_light_color = Color(0.58, 0.64, 0.69)
			sky_material.sky_top_color = Color(0.28, 0.36, 0.44)
			sky_material.sky_horizon_color = Color(0.62, 0.67, 0.70)
		2:
			wetness = 1.0
			sun.light_energy = 0.42
			sun.light_color = Color(0.65, 0.72, 0.80)
			environment_data.ambient_light_color = Color(0.40, 0.49, 0.60)
			environment_data.ambient_light_energy = 0.62
			environment_data.fog_density = 0.0019
			environment_data.fog_light_color = Color(0.46, 0.54, 0.63)
			sky_material.sky_top_color = Color(0.16, 0.23, 0.32)
			sky_material.sky_horizon_color = Color(0.43, 0.51, 0.60)
		3:
			is_night = true
			sun.light_energy = 0.025
			sun.light_color = Color(0.43, 0.53, 0.78)
			environment_data.ambient_light_color = Color(0.12, 0.17, 0.28)
			environment_data.ambient_light_energy = 0.34
			environment_data.fog_density = 0.0009
			environment_data.fog_light_color = Color(0.10, 0.15, 0.26)
			sky_material.sky_top_color = Color(0.008, 0.018, 0.055)
			sky_material.sky_horizon_color = Color(0.045, 0.075, 0.13)
	road_material.set_shader_parameter("wetness", wetness)
	rain_particles.emitting = index == 2
	for light in street_lights:
		light.visible = is_night
	for material in facade_materials:
		material.set_shader_parameter("night_factor", 1.0 if is_night else 0.0)

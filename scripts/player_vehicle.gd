extends VehicleBody3D
class_name StreetDrivePlayer

var cockpit_camera: Camera3D
var chase_camera: Camera3D
var cockpit_view := true
var instrument_readout: Label3D

func _ready() -> void:
	mass = 1280.0
	can_sleep = false
	_build_chassis()
	_build_wheels()
	_build_cockpit()
	_build_cameras()
	_configure_input()

func _physics_process(delta: float) -> void:
	var throttle := Input.get_action_strength("accelerate")
	var brake_input := Input.get_action_strength("brake")
	var steer_input := Input.get_action_strength("steer_right") - Input.get_action_strength("steer_left")
	var speed := linear_velocity.length()
	var rpm := clampi(roundi(speed * 185.0 + throttle * 1050.0), 850, 7200)
	if is_instance_valid(instrument_readout):
		instrument_readout.text = "%03d km/h\\n%04d rpm" % [roundi(speed * 3.6), rpm]

	engine_force = throttle * 2600.0
	if brake_input > 0.05:
		if speed < 2.0 and throttle < 0.05:
			engine_force = -brake_input * 1000.0
			brake = 0.0
		else:
			brake = brake_input * 68.0
	else:
		brake = 0.0

	var steering_limit := lerpf(0.48, 0.22, clampf(speed / 48.0, 0.0, 1.0))
	steering = move_toward(steering, steer_input * steering_limit, delta * 2.7)

func toggle_camera() -> void:
	cockpit_view = not cockpit_view
	if cockpit_view:
		cockpit_camera.make_current()
	else:
		chase_camera.make_current()

func _build_chassis() -> void:
	var collider := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.9, 0.66, 4.3)
	collider.shape = shape
	collider.position = Vector3(0.0, 0.36, 0.0)
	add_child(collider)

	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.92, 0.55, 4.35)
	body.mesh = body_mesh
	body.position = Vector3(0.0, 0.39, 0.0)
	body.material_override = _paint_material(Color(0.035, 0.24, 0.48))
	add_child(body)

	var hood := MeshInstance3D.new()
	var hood_mesh := BoxMesh.new()
	hood_mesh.size = Vector3(1.78, 0.16, 1.34)
	hood.mesh = hood_mesh
	hood.position = Vector3(0.0, 0.67, -1.34)
	hood.material_override = _paint_material(Color(0.045, 0.31, 0.62))
	add_child(hood)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.48, 0.12, 1.8)
	roof.mesh = roof_mesh
	roof.position = Vector3(0.0, 1.32, 0.12)
	roof.material_override = _paint_material(Color(0.025, 0.16, 0.30))
	add_child(roof)

	var glass := _glass_material()
	var windshield := MeshInstance3D.new()
	var windshield_mesh := BoxMesh.new()
	windshield_mesh.size = Vector3(1.43, 0.055, 0.92)
	windshield.mesh = windshield_mesh
	windshield.position = Vector3(0.0, 1.01, -0.86)
	windshield.rotation.x = deg_to_rad(22.0)
	windshield.material_override = glass
	add_child(windshield)

	for side in [-1.0, 1.0]:
		var pillar := MeshInstance3D.new()
		var pillar_mesh := BoxMesh.new()
		pillar_mesh.size = Vector3(0.09, 0.77, 0.12)
		pillar.mesh = pillar_mesh
		pillar.position = Vector3(side * 0.72, 1.0, -0.15)
		pillar.material_override = _paint_material(Color(0.018, 0.035, 0.052))
		add_child(pillar)

	var tail := MeshInstance3D.new()
	var tail_mesh := BoxMesh.new()
	tail_mesh.size = Vector3(1.65, 0.12, 0.13)
	tail.mesh = tail_mesh
	tail.position = Vector3(0.0, 0.56, 2.13)
	tail.material_override = _paint_material(Color(0.28, 0.018, 0.025))
	add_child(tail)

func _build_wheels() -> void:
	for axle in range(2):
		for side in [-1.0, 1.0]:
			var wheel := VehicleWheel3D.new()
			wheel.name = "Wheel_%d_%d" % [axle, int(side)]
			wheel.position = Vector3(side * 0.86, -0.12, -1.34 if axle == 0 else 1.38)
			wheel.wheel_radius = 0.37
			wheel.wheel_rest_length = 0.18
			wheel.suspension_travel = 0.20
			wheel.suspension_stiffness = 31.0
			wheel.damping_compression = 0.38
			wheel.damping_relaxation = 0.48
			wheel.wheel_friction_slip = 2.25
			wheel.wheel_roll_influence = 0.08
			wheel.use_as_steering = axle == 0
			wheel.use_as_traction = axle == 1
			add_child(wheel)

			var tire := MeshInstance3D.new()
			var tire_mesh := CylinderMesh.new()
			tire_mesh.top_radius = 0.37
			tire_mesh.bottom_radius = 0.37
			tire_mesh.height = 0.24
			tire.mesh = tire_mesh
			tire.rotation.z = PI * 0.5
			tire.material_override = _rubber_material()
			wheel.add_child(tire)

			var rim := MeshInstance3D.new()
			var rim_mesh := CylinderMesh.new()
			rim_mesh.top_radius = 0.19
			rim_mesh.bottom_radius = 0.19
			rim_mesh.height = 0.25
			rim.mesh = rim_mesh
			rim.rotation.z = PI * 0.5
			rim.material_override = _paint_material(Color(0.42, 0.48, 0.53))
			wheel.add_child(rim)

func _build_cockpit() -> void:
	var dash := MeshInstance3D.new()
	var dash_mesh := BoxMesh.new()
	dash_mesh.size = Vector3(1.66, 0.31, 0.72)
	dash.mesh = dash_mesh
	dash.position = Vector3(0.0, 0.82, -1.05)
	dash.material_override = _paint_material(Color(0.025, 0.035, 0.045))
	add_child(dash)

	var instrument := MeshInstance3D.new()
	var instrument_mesh := BoxMesh.new()
	instrument_mesh.size = Vector3(0.64, 0.17, 0.045)
	instrument.mesh = instrument_mesh
	instrument.position = Vector3(0.0, 1.015, -0.78)
	instrument.material_override = _screen_material()
	add_child(instrument)

	instrument_readout = Label3D.new()
	instrument_readout.text = "000 km/h\\n0850 rpm"
	instrument_readout.font_size = 34
	instrument_readout.pixel_size = 0.0023
	instrument_readout.outline_size = 5
	instrument_readout.modulate = Color(0.30, 0.97, 0.84)
	instrument_readout.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	instrument_readout.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	instrument_readout.position = Vector3(-0.26, 1.018, -0.735)
	add_child(instrument_readout)

	var center_console := MeshInstance3D.new()
	var console_mesh := BoxMesh.new()
	console_mesh.size = Vector3(0.34, 0.43, 0.48)
	center_console.mesh = console_mesh
	center_console.position = Vector3(0.0, 0.66, -0.52)
	center_console.material_override = _paint_material(Color(0.035, 0.045, 0.055))
	add_child(center_console)

	var infotainment := Label3D.new()
	infotainment.text = "STREET / NAV\\nDRIVE MODE   D"
	infotainment.font_size = 18
	infotainment.pixel_size = 0.0024
	infotainment.outline_size = 4
	infotainment.modulate = Color(0.52, 0.83, 0.96)
	infotainment.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	infotainment.position = Vector3(0.0, 0.81, -0.265)
	add_child(infotainment)

	var steering := MeshInstance3D.new()
	var steering_mesh := TorusMesh.new()
	steering_mesh.inner_radius = 0.175
	steering_mesh.outer_radius = 0.22
	steering.mesh = steering_mesh
	steering.position = Vector3(-0.49, 0.99, -0.57)
	steering.rotation.x = deg_to_rad(72.0)
	steering.material_override = _paint_material(Color(0.07, 0.08, 0.09))
	add_child(steering)

	var steering_hub := MeshInstance3D.new()
	var hub_mesh := CylinderMesh.new()
	hub_mesh.top_radius = 0.075
	hub_mesh.bottom_radius = 0.075
	hub_mesh.height = 0.055
	steering_hub.mesh = hub_mesh
	steering_hub.position = steering.position
	steering_hub.rotation.x = steering.rotation.x
	steering_hub.material_override = _paint_material(Color(0.32, 0.36, 0.40))
	add_child(steering_hub)

	var mirror := MeshInstance3D.new()
	var mirror_mesh := BoxMesh.new()
	mirror_mesh.size = Vector3(0.38, 0.075, 0.10)
	mirror.mesh = mirror_mesh
	mirror.position = Vector3(0.0, 1.18, -1.35)
	mirror.material_override = _screen_material()
	add_child(mirror)

func _build_cameras() -> void:
	cockpit_camera = Camera3D.new()
	cockpit_camera.name = "CockpitCamera"
	cockpit_camera.position = Vector3(-0.34, 1.13, 0.42)
	cockpit_camera.fov = 76.0
	cockpit_camera.near = 0.06
	add_child(cockpit_camera)

	chase_camera = Camera3D.new()
	chase_camera.name = "ChaseCamera"
	chase_camera.position = Vector3(0.0, 3.55, 8.8)
	chase_camera.rotation.x = deg_to_rad(17.0)
	chase_camera.fov = 72.0
	chase_camera.current = false
	add_child(chase_camera)

	cockpit_camera.make_current()

func _configure_input() -> void:
	_add_action("accelerate", [KEY_W, KEY_UP])
	_add_action("brake", [KEY_S, KEY_DOWN])
	_add_action("steer_left", [KEY_A, KEY_LEFT])
	_add_action("steer_right", [KEY_D, KEY_RIGHT])

func _add_action(action_name: String, key_codes: Array) -> void:
	if InputMap.has_action(action_name):
		return
	InputMap.add_action(action_name)
	for key_code in key_codes:
		var event := InputEventKey.new()
		event.physical_keycode = key_code
		InputMap.action_add_event(action_name, event)

func _paint_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.58
	material.roughness = 0.26
	material.clearcoat_enabled = true
	material.clearcoat = 0.42
	return material

func _rubber_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.018, 0.02, 0.023)
	material.roughness = 0.94
	return material

func _glass_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.055, 0.14, 0.19, 0.52)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.metallic = 0.24
	material.roughness = 0.12
	return material

func _screen_material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.035, 0.22, 0.25)
	material.emission_enabled = true
	material.emission = Color(0.02, 0.22, 0.24)
	material.emission_energy_multiplier = 0.7
	material.roughness = 0.28
	return material

extends Node3D
class_name StreetDriveTrafficCar

var route: Array[Vector3] = []
var segment := 0
var progress := 0.0
var cruise_speed := 18.0

func configure(points: Array[Vector3], start_fraction: float, speed: float, paint: Color) -> void:
	route = points
	cruise_speed = speed
	var offset := clampf(start_fraction, 0.0, 0.9999) * float(route.size())
	segment = floori(offset) % route.size()
	progress = offset - floorf(offset)
	_build_vehicle(paint)
	_update_pose()

func _process(delta: float) -> void:
	if route.size() < 2:
		return
	var from_point := route[segment]
	var to_point := route[(segment + 1) % route.size()]
	var segment_length := from_point.distance_to(to_point)
	progress += cruise_speed * delta / maxf(segment_length, 0.01)
	while progress >= 1.0:
		progress -= 1.0
		segment = (segment + 1) % route.size()
	_update_pose()

func _update_pose() -> void:
	if route.size() < 2:
		return
	var from_point := route[segment]
	var to_point := route[(segment + 1) % route.size()]
	global_position = from_point.lerp(to_point, progress)
	var direction := (to_point - from_point).normalized()
	if direction.length_squared() > 0.001:
		rotation.y = atan2(-direction.x, -direction.z)

func _build_vehicle(paint: Color) -> void:
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(1.82, 0.58, 4.0)
	body.mesh = body_mesh
	body.position.y = 0.52
	body.material_override = _material(paint, 0.48)
	add_child(body)

	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.48, 0.62, 1.86)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0.0, 1.08, 0.18)
	cabin.material_override = _material(Color(0.035, 0.09, 0.12), 0.18)
	add_child(cabin)

	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(1.36, 0.09, 1.72)
	roof.mesh = roof_mesh
	roof.position = Vector3(0.0, 1.43, 0.18)
	roof.material_override = _material(paint.darkened(0.28), 0.4)
	add_child(roof)

	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.31
			wheel_mesh.bottom_radius = 0.31
			wheel_mesh.height = 0.21
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(side * 0.86, 0.34, axle * 1.25)
			wheel.rotation.z = PI * 0.5
			wheel.material_override = _material(Color(0.018, 0.02, 0.024), 0.92)
			add_child(wheel)

func _material(color: Color, roughness_value: float) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.metallic = 0.32
	material.roughness = roughness_value
	return material

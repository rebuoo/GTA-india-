extends Node3D

const CAR_SCRIPT = preload("res://scripts/player_car.gd")
var car: CharacterBody3D
var camera: Camera3D
var score := 0.0
var game_over := false
var hud: Label
var speed_label: Label
var touch_left := false
var touch_right := false
var touch_gas := false
var touch_brake := false
var obstacles: Array[Node3D] = []
var spawn_distance := 55.0

func _ready() -> void:
	_setup_input()
	_build_world()
	_build_car()
	_build_ui()

func _process(delta: float) -> void:
	if not is_instance_valid(car):
		return
	if not game_over:
		score += car.current_speed * delta * 0.12
		_spawn_obstacles()
		for obstacle in obstacles:
			if not is_instance_valid(obstacle):
				continue
			obstacle.position.z += car.current_speed * delta
			if obstacle.position.z > 15.0:
				obstacle.queue_free()
		obstacles = obstacles.filter(func(o): return is_instance_valid(o))
		_check_collision()
	_update_camera(delta)
	speed_label.text = "SPEED  %03d KM/H     DISTANCE  %04d M" % [int(car.current_speed * 3.2), int(score)]
	if game_over:
		hud.text = "CRASH!  DISTANCE: %d M\nTap RESTART to drive again" % int(score)
	else:
		hud.text = "INDIA • HIGHWAY DRIVE"

func _setup_input() -> void:
	for action in ["accelerate", "brake", "steer_left", "steer_right"]:
		if not InputMap.has_action(action):
			InputMap.add_action(action)

func _mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	return m

func _box(parent: Node3D, size: Vector3, pos: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = pos
	item.material_override = _mat(color)
	parent.add_child(item)
	return item

func _build_world() -> void:
	var env := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	environment.sky = Sky.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.84)
	environment.ambient_light_energy = 0.8
	env.environment = environment
	add_child(env)
	_box(self, Vector3(200, 0.2, 2200), Vector3(0, -0.25, -950), Color(0.20, 0.39, 0.19))
	_box(self, Vector3(15, 0.3, 2200), Vector3(0, 0, -950), Color(0.13, 0.14, 0.15))
	for x in [-2.5, 2.5]:
		for z in range(-2000, 100, 35):
			_box(self, Vector3(0.13, 0.025, 12), Vector3(x, 0.18, z), Color(0.95, 0.89, 0.62))
		_box(self, Vector3(0.22, 0.3, 2200), Vector3(x * 3.0, 0.1, -950), Color(0.86, 0.83, 0.72))
	for side in [-1, 1]:
		for i in range(55):
			var z := -float(i) * 38.0 - 20.0
			var x := side * randf_range(14.0, 30.0)
			var height := randf_range(5.0, 15.0)
			var building := _box(self, Vector3(randf_range(7, 13), height, randf_range(9, 16)), Vector3(x, height / 2.0, z), [Color(0.77,0.62,0.43), Color(0.72,0.74,0.69), Color(0.66,0.48,0.36)].pick_random())
			building.name = "Indian roadside building"
			if i % 3 == 0:
				_box(self, Vector3(0.3, 2.0, 0.3), Vector3(x - side * 7.0, 1.0, z), Color(0.28,0.18,0.1))
				var crown := MeshInstance3D.new()
				var crown_mesh := SphereMesh.new()
				crown_mesh.radius = 2.0
				crown_mesh.height = 4.0
				crown.mesh = crown_mesh
				crown.position = Vector3(x - side * 7.0, 3.5, z)
				crown.material_override = _mat(Color(0.16,0.42,0.19))
				add_child(crown)

func _build_car() -> void:
	car = CharacterBody3D.new()
	car.set_script(CAR_SCRIPT)
	car.position = Vector3(0, 0.8, 5)
	add_child(car)
	_box(car, Vector3(1.8, 0.65, 3.6), Vector3(0, 0.5, 0), Color(0.78, 0.08, 0.06))
	_box(car, Vector3(1.35, 0.65, 1.6), Vector3(0, 1.12, 0.15), Color(0.10, 0.18, 0.23))
	for x in [-0.95, 0.95]:
		for z in [-1.1, 1.1]:
			var wheel := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = 0.36
			mesh.bottom_radius = 0.36
			mesh.height = 0.22
			wheel.mesh = mesh
			wheel.rotation.z = PI / 2.0
			wheel.position = Vector3(x, 0.28, z)
			wheel.material_override = _mat(Color(0.04,0.04,0.04))
			car.add_child(wheel)
	camera = Camera3D.new()
	camera.position = Vector3(0, 5.2, 10.5)
	camera.rotation_degrees = Vector3(-17, 0, 0)
	camera.current = true
	car.add_child(camera)

func _spawn_obstacles() -> void:
	spawn_distance -= car.current_speed * get_process_delta_time()
	if spawn_distance > 0:
		return
	spawn_distance = randf_range(38.0, 68.0)
	var obstacle := Node3D.new()
	obstacle.position = Vector3([-3.8, 0.0, 3.8].pick_random(), 0.7, -125.0)
	add_child(obstacle)
	_box(obstacle, Vector3(1.8, 1.2, 3.5), Vector3.ZERO, [Color(0.9,0.66,0.08), Color(0.1,0.42,0.7), Color(0.75,0.75,0.72)].pick_random())
	_box(obstacle, Vector3(1.3, 0.55, 1.0), Vector3(0,0.82,0.1), Color(0.12,0.2,0.25))
	obstacles.append(obstacle)

func _check_collision() -> void:
	for obstacle in obstacles:
		if absf(obstacle.position.z - car.position.z) < 2.6 and absf(obstacle.position.x - car.position.x) < 1.65:
			game_over = true
			car.crashed = true

func _update_camera(delta: float) -> void:
	var target := car.global_position + Vector3(0, 5.2, 10.5)
	camera.global_position = camera.global_position.lerp(target, delta * 4.0)
	camera.look_at(car.global_position + Vector3(0, 0.5, -8), Vector3.UP)

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	hud = Label.new()
	hud.position = Vector2(28, 20)
	hud.add_theme_font_size_override("font_size", 25)
	hud.add_theme_color_override("font_color", Color.WHITE)
	root.add_child(hud)
	speed_label = Label.new()
	speed_label.position = Vector2(28, 58)
	speed_label.add_theme_font_size_override("font_size", 18)
	speed_label.add_theme_color_override("font_color", Color(1,0.9,0.5))
	root.add_child(speed_label)
	_add_button(root, "◀", Vector2(30, -125), Vector2(100, 85), "steer_left")
	_add_button(root, "▶", Vector2(145, -125), Vector2(100, 85), "steer_right")
	_add_button(root, "BRAKE", Vector2(-250, -125), Vector2(105, 85), "brake")
	_add_button(root, "GAS", Vector2(-130, -125), Vector2(105, 85), "accelerate")
	var restart := Button.new()
	restart.text = "RESTART"
	restart.position = Vector2(-140, 18)
	restart.size = Vector2(120, 48)
	restart.set_anchors_preset(Control.PRESET_CENTER)
	restart.pressed.connect(_restart)
	root.add_child(restart)

func _add_button(root: Control, caption: String, offset: Vector2, size: Vector2, action: String) -> void:
	var button := Button.new()
	button.text = caption
	button.size = size
	button.position = offset
	button.set_anchors_preset(Control.PRESET_BOTTOM_LEFT if offset.x >= 0 else Control.PRESET_BOTTOM_RIGHT)
	button.add_theme_font_size_override("font_size", 22)
	button.button_down.connect(func(): Input.action_press(action))
	button.button_up.connect(func(): Input.action_release(action))
	root.add_child(button)

func _restart() -> void:
	get_tree().reload_current_scene()

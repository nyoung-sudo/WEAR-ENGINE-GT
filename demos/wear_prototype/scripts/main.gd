extends Node3D
## WEAR ENGINE prototype: procedural floor, physics, and a code-built character.
## No paid assets or external downloads are required.

const FLOOR_SIZE := 40.0
const MOVE_SPEED := 5.5
const JUMP_VELOCITY := 5.0

var player: CharacterBody3D
var camera: Camera3D
var status_label: Label

func _ready() -> void:
	_build_environment()
	_build_floor()
	_build_player()
	_build_camera()
	_build_hud()

func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color(0.48, 0.68, 0.88)
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.72, 0.78, 0.9)
	environment.ambient_light_energy = 0.7
	world.environment = environment
	add_child(world)

	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-52, -28, 0)
	sun.light_energy = 1.25
	sun.shadow_enabled = true
	add_child(sun)

func _build_floor() -> void:
	# The visual slab and StaticBody share the same dimensions.
	var ground := StaticBody3D.new()
	ground.name = "Ground_Physics"
	ground.position.y = -0.25
	add_child(ground)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(FLOOR_SIZE, 0.5, FLOOR_SIZE)
	collision.shape = shape
	ground.add_child(collision)

	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Ground_Visual"
	var mesh := BoxMesh.new()
	mesh.size = shape.size
	mesh_instance.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.20, 0.48, 0.29)
	material.roughness = 0.92
	mesh_instance.material_override = material
	ground.add_child(mesh_instance)

	# Simple grid markings make scale and movement easier to judge.
	var grid_root := Node3D.new()
	grid_root.name = "Ground_Grid"
	add_child(grid_root)
	var grid_material := StandardMaterial3D.new()
	grid_material.albedo_color = Color(0.27, 0.56, 0.35)
	grid_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in range(-20, 21, 2):
		_add_grid_line(grid_root, Vector3(float(i), 0.006, 0), Vector3(0.025, 0.008, FLOOR_SIZE), grid_material)
		_add_grid_line(grid_root, Vector3(0, 0.006, float(i)), Vector3(FLOOR_SIZE, 0.008, 0.025), grid_material)

func _add_grid_line(parent: Node3D, at: Vector3, dimensions: Vector3, material: Material) -> void:
	var line := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = dimensions
	line.mesh = box
	line.position = at
	line.material_override = material
	parent.add_child(line)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "WEAR_ProceduralCharacter"
	player.position = Vector3(0, 0.05, 0)
	player.floor_snap_length = 0.25
	add_child(player)

	var body_collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.55
	body_collision.shape = capsule
	body_collision.position.y = 0.78
	player.add_child(body_collision)

	# Character is assembled entirely from primitive meshes in code.
	var body := MeshInstance3D.new()
	body.name = "StylizedBody"
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.36
	body_mesh.height = 1.5
	body.mesh = body_mesh
	body.position.y = 0.78
	var body_mat := StandardMaterial3D.new()
	body_mat.albedo_color = Color(0.12, 0.48, 0.95)
	body_mat.roughness = 0.55
	body.material_override = body_mat
	player.add_child(body)

	var head := MeshInstance3D.new()
	head.name = "Head"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.29
	head_mesh.height = 0.58
	head.mesh = head_mesh
	head.position = Vector3(0, 1.72, 0)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.96, 0.68, 0.48)
	head.material_override = skin
	player.add_child(head)

	var hair := MeshInstance3D.new()
	hair.name = "Hair"
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.30
	hair_mesh.height = 0.35
	hair.mesh = hair_mesh
	hair.position = Vector3(0, 1.91, -0.035)
	var hair_mat := StandardMaterial3D.new()
	hair_mat.albedo_color = Color(0.12, 0.075, 0.045)
	hair.material_override = hair_mat
	player.add_child(hair)

	# Bright chest panel helps read the character silhouette at a distance.
	var chest := MeshInstance3D.new()
	chest.name = "ChestAccent"
	var chest_mesh := BoxMesh.new()
	chest_mesh.size = Vector3(0.28, 0.25, 0.045)
	chest.mesh = chest_mesh
	chest.position = Vector3(0, 0.98, -0.335)
	var accent := StandardMaterial3D.new()
	accent.albedo_color = Color(1.0, 0.72, 0.16)
	chest.material_override = accent
	player.add_child(chest)

func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "ThirdPersonCamera"
	camera.position = Vector3(0, 3.3, 6.5)
	camera.current = true
	add_child(camera)
	camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)

func _build_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "HUD"
	add_child(layer)
	status_label = Label.new()
	status_label.position = Vector2(18, 16)
	status_label.add_theme_font_size_override("font_size", 20)
	status_label.add_theme_color_override("font_color", Color(1, 1, 1))
	status_label.text = "WEAR ENGINE  |  PROTOTYPE 01\nWASD / setas: mover   •   Espaço: pular"
	layer.add_child(status_label)

func _physics_process(delta: float) -> void:
	if player == null:
		return

	if not player.is_on_floor():
		player.velocity.y -= 9.8 * delta
	elif Input.is_action_just_pressed("ui_accept"):
		player.velocity.y = JUMP_VELOCITY

	var input_2d := Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
	var direction := Vector3(input_2d.x, 0, input_2d.y)
	if direction.length_squared() > 1.0:
		direction = direction.normalized()

	player.velocity.x = direction.x * MOVE_SPEED
	player.velocity.z = direction.z * MOVE_SPEED
	player.move_and_slide()

	if direction.length_squared() > 0.01:
		var target_angle := atan2(direction.x, direction.z)
		player.rotation.y = lerp_angle(player.rotation.y, target_angle, minf(10.0 * delta, 1.0))

	# A simple follow camera keeps the prototype understandable and stable.
	var target_camera_position := player.global_position + Vector3(0, 3.3, 6.5)
	camera.global_position = camera.global_position.lerp(target_camera_position, minf(4.0 * delta, 1.0))
	camera.look_at(player.global_position + Vector3(0, 0.8, 0), Vector3.UP)

extends Node3D
## WEAR ENGINE — original procedural hero prototype.
## All character geometry and materials are generated in GDScript; no external assets.

const FLOOR_SIZE := 40.0
const MOVE_SPEED := 5.5
const JUMP_VELOCITY := 5.0
const WALK_SWING := 7.5

var player: CharacterBody3D
var camera: Camera3D
var status_label: Label
var left_arm_pivot: Node3D
var right_arm_pivot: Node3D
var left_leg_pivot: Node3D
var right_leg_pivot: Node3D
var animation_clock := 0.0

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
	var ground := StaticBody3D.new()
	ground.name = "Ground_Physics"
	ground.position.y = -0.25
	add_child(ground)

	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(FLOOR_SIZE, 0.5, FLOOR_SIZE)
	collision.shape = shape
	ground.add_child(collision)

	# Smooth base under the decorative tiles; physics remains one simple box.
	var mesh_instance := MeshInstance3D.new()
	mesh_instance.name = "Ground_Visual_Base"
	var mesh := BoxMesh.new()
	mesh.size = shape.size
	mesh_instance.mesh = mesh
	mesh_instance.material_override = _material(Color(0.13, 0.32, 0.20), 0.98)
	ground.add_child(mesh_instance)

	# Low-poly grass tiles add depth without expensive terrain meshes.
	var tiles := Node3D.new()
	tiles.name = "Ground_Grass_Tiles"
	add_child(tiles)
	var grass_colors: Array[Color] = [
		Color(0.20, 0.43, 0.25),
		Color(0.22, 0.46, 0.27),
		Color(0.18, 0.40, 0.23),
		Color(0.24, 0.47, 0.28)
	]
	for x in range(-18, 19, 4):
		for z in range(-18, 19, 4):
			var tile_mesh := BoxMesh.new()
			tile_mesh.size = Vector3(3.88, 0.025, 3.88)
			var tile := MeshInstance3D.new()
			tile.name = "GrassTile_%d_%d" % [x, z]
			tile.mesh = tile_mesh
			tile.position = Vector3(float(x), 0.015, float(z))
			tile.material_override = _material(grass_colors[abs(x * 3 + z * 7) % grass_colors.size()], 1.0)
			tiles.add_child(tile)

	# A simple stone stepping path gives the test space a readable focal line.
	var path_root := Node3D.new()
	path_root.name = "Ground_Stone_Path"
	add_child(path_root)
	var stone_materials: Array[Material] = [
		_material(Color(0.43, 0.47, 0.48), 0.94),
		_material(Color(0.49, 0.52, 0.51), 0.94)
	]
	for i in range(-6, 7):
		var stone := BoxMesh.new()
		stone.size = Vector3(1.35, 0.055, 1.25)
		var slab := MeshInstance3D.new()
		slab.name = "PathStone_%02d" % (i + 6)
		slab.mesh = stone
		slab.position = Vector3(0, 0.045, float(i) * 1.45)
		slab.rotation_degrees.y = float((i % 3) - 1) * 2.0
		slab.material_override = stone_materials[abs(i) % stone_materials.size()]
		path_root.add_child(slab)

	# Dark green perimeter strips frame the walkable platform.
	var border_material := _material(Color(0.09, 0.23, 0.15), 0.9)
	_add_box(tiles, "Border_North", Vector3(FLOOR_SIZE, 0.08, 0.22), Vector3(0, 0.035, -19.85), border_material)
	_add_box(tiles, "Border_South", Vector3(FLOOR_SIZE, 0.08, 0.22), Vector3(0, 0.035, 19.85), border_material)
	_add_box(tiles, "Border_West", Vector3(0.22, 0.08, FLOOR_SIZE), Vector3(-19.85, 0.035, 0), border_material)
	_add_box(tiles, "Border_East", Vector3(0.22, 0.08, FLOOR_SIZE), Vector3(19.85, 0.035, 0), border_material)

	# Fine grid lines remain visible for measuring distance in the prototype.
	var grid_root := Node3D.new()
	grid_root.name = "Ground_Grid"
	add_child(grid_root)
	var grid_material := _material(Color(0.31, 0.53, 0.34), 1.0)
	grid_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	for i in range(-20, 21, 2):
		_add_box(grid_root, "GridX_%d" % i, Vector3(0.018, 0.006, FLOOR_SIZE - 0.5), Vector3(float(i), 0.031, 0), grid_material)
		_add_box(grid_root, "GridZ_%d" % i, Vector3(FLOOR_SIZE - 0.5, 0.006, 0.018), Vector3(0, 0.031, float(i)), grid_material)

func _material(color: Color, roughness: float = 0.65) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = color
	mat.roughness = roughness
	return mat

func _add_mesh(parent: Node3D, node_name: String, mesh: Mesh, at: Vector3, color: Color, roughness: float = 0.65) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = _material(color, roughness)
	parent.add_child(instance)
	return instance

func _add_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	var instance := MeshInstance3D.new()
	instance.name = node_name
	instance.mesh = mesh
	instance.position = at
	instance.material_override = mat
	parent.add_child(instance)
	return instance

func _add_capsule(parent: Node3D, node_name: String, radius: float, height: float, at: Vector3, color: Color) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return _add_mesh(parent, node_name, mesh, at, color)

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.name = "WEAR_Hero_Astra"
	player.position = Vector3(0, 0.05, 0)
	player.floor_snap_length = 0.25
	add_child(player)

	var body_collision := CollisionShape3D.new()
	body_collision.name = "CharacterCollision"
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.65
	body_collision.shape = capsule
	body_collision.position.y = 0.83
	player.add_child(body_collision)

	# A layered jacket silhouette with a bright, readable fantasy-game palette.
	_add_capsule(player, "JacketCore", 0.34, 0.92, Vector3(0, 0.99, 0), Color(0.10, 0.22, 0.48))
	_add_box(player, "JacketFront", Vector3(0.43, 0.56, 0.12), Vector3(0, 1.02, 0.285), _material(Color(0.13, 0.38, 0.76)))
	_add_box(player, "Belt", Vector3(0.58, 0.12, 0.39), Vector3(0, 0.63, 0), _material(Color(0.12, 0.10, 0.16)))
	_add_box(player, "Buckle", Vector3(0.13, 0.13, 0.04), Vector3(0, 0.64, 0.22), _material(Color(1.0, 0.72, 0.18), 0.35))
	_add_box(player, "Scarf", Vector3(0.48, 0.15, 0.38), Vector3(0, 1.48, 0), _material(Color(0.98, 0.43, 0.17)))

	# Neck and expressive anime-inspired face.
	_add_capsule(player, "Neck", 0.12, 0.23, Vector3(0, 1.55, 0), Color(0.91, 0.62, 0.44))
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.285
	head_mesh.height = 0.57
	_add_mesh(player, "Face", head_mesh, Vector3(0, 1.83, 0.015), Color(0.96, 0.72, 0.55))
	var eye_mesh := SphereMesh.new()
	eye_mesh.radius = 0.045
	eye_mesh.height = 0.09
	_add_mesh(player, "Eye_L", eye_mesh, Vector3(-0.105, 1.86, 0.264), Color(0.10, 0.20, 0.34), 0.25)
	_add_mesh(player, "Eye_R", eye_mesh, Vector3(0.105, 1.86, 0.264), Color(0.10, 0.20, 0.34), 0.25)

	# Layered dark hair and swept-up spikes give the hero a unique silhouette.
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.30
	hair_mesh.height = 0.34
	_add_mesh(player, "HairCap", hair_mesh, Vector3(0, 2.015, -0.025), Color(0.075, 0.055, 0.12))
	var spike := ConeMesh.new()
	spike.radius = 0.105
	spike.height = 0.34
	var spike_left := _add_mesh(player, "HairSpike_L", spike, Vector3(-0.15, 2.13, -0.01), Color(0.13, 0.10, 0.22))
	spike_left.rotation_degrees.z = -24
	var spike_mid := _add_mesh(player, "HairSpike_M", spike, Vector3(0.0, 2.17, -0.035), Color(0.13, 0.10, 0.22))
	spike_mid.rotation_degrees.z = 5
	var spike_right := _add_mesh(player, "HairSpike_R", spike, Vector3(0.15, 2.12, -0.01), Color(0.13, 0.10, 0.22))
	spike_right.rotation_degrees.z = 25

	# Shoulder guards, articulated arms, gloves, legs and boots.
	var shoulder_mesh := SphereMesh.new()
	shoulder_mesh.radius = 0.19
	shoulder_mesh.height = 0.28
	_add_mesh(player, "ShoulderGuard_L", shoulder_mesh, Vector3(-0.43, 1.28, 0), Color(0.95, 0.61, 0.18))
	_add_mesh(player, "ShoulderGuard_R", shoulder_mesh, Vector3(0.43, 1.28, 0), Color(0.95, 0.61, 0.18))

	left_arm_pivot = _build_limb_pivot("Arm_L", Vector3(-0.43, 1.24, 0))
	right_arm_pivot = _build_limb_pivot("Arm_R", Vector3(0.43, 1.24, 0))
	for arm in [left_arm_pivot, right_arm_pivot]:
		_add_capsule(arm, "Sleeve", 0.115, 0.58, Vector3(0, -0.29, 0), Color(0.12, 0.30, 0.62))
		_add_capsule(arm, "Glove", 0.105, 0.19, Vector3(0, -0.62, 0.025), Color(0.20, 0.13, 0.19))

	left_leg_pivot = _build_limb_pivot("Leg_L", Vector3(-0.19, 0.56, 0))
	right_leg_pivot = _build_limb_pivot("Leg_R", Vector3(0.19, 0.56, 0))
	for leg in [left_leg_pivot, right_leg_pivot]:
		_add_capsule(leg, "Trouser", 0.15, 0.66, Vector3(0, -0.29, 0), Color(0.12, 0.17, 0.30))
		_add_box(leg, "Boot", Vector3(0.30, 0.18, 0.40), Vector3(0, -0.61, 0.075), _material(Color(0.075, 0.065, 0.11)))

func _build_limb_pivot(node_name: String, at: Vector3) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = at
	player.add_child(pivot)
	return pivot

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
	status_label.text = "WEAR ENGINE  |  HERO PROTOTYPE"
	layer.add_child(status_label)

	# Touch controls for the Android APK; keyboard actions remain supported.
	_add_touch_button(layer, "▲", "ui_up", 98, -210, 70)
	_add_touch_button(layer, "◀", "ui_left", 22, -140, 70)
	_add_touch_button(layer, "▶", "ui_right", 174, -140, 70)
	_add_touch_button(layer, "▼", "ui_down", 98, -70, 70)
	_add_touch_button(layer, "PULAR", "ui_accept", -132, -112, 104, true)

func _add_touch_button(parent: Node, caption: String, action: String, x_offset: float, y_offset: float, button_size: float, right_side: bool = false) -> void:
	var button := Button.new()
	button.name = "Touch_" + action
	button.text = caption
	button.focus_mode = Control.FOCUS_NONE
	button.custom_minimum_size = Vector2(button_size, button_size)
	button.anchor_left = 1.0 if right_side else 0.0
	button.anchor_right = 1.0 if right_side else 0.0
	button.anchor_top = 1.0
	button.anchor_bottom = 1.0
	if right_side:
		button.offset_left = x_offset
		button.offset_right = x_offset + button_size
	else:
		button.offset_left = x_offset
		button.offset_right = x_offset + button_size
	button.offset_top = y_offset
	button.offset_bottom = y_offset + button_size
	button.add_theme_font_size_override("font_size", 18 if caption != "PULAR" else 15)
	parent.add_child(button)
	button.button_down.connect(func() -> void: Input.action_press(action))
	button.button_up.connect(func() -> void: Input.action_release(action))

func _physics_process(delta: float) -> void:
	if player == null:
		return

	animation_clock += delta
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
		var swing := sin(animation_clock * WALK_SWING) * 0.48
		left_arm_pivot.rotation.x = swing
		right_arm_pivot.rotation.x = -swing
		left_leg_pivot.rotation.x = -swing * 0.8
		right_leg_pivot.rotation.x = swing * 0.8
	else:
		left_arm_pivot.rotation.x = lerp_angle(left_arm_pivot.rotation.x, 0.0, minf(8.0 * delta, 1.0))
		right_arm_pivot.rotation.x = lerp_angle(right_arm_pivot.rotation.x, 0.0, minf(8.0 * delta, 1.0))
		left_leg_pivot.rotation.x = lerp_angle(left_leg_pivot.rotation.x, 0.0, minf(8.0 * delta, 1.0))
		right_leg_pivot.rotation.x = lerp_angle(right_leg_pivot.rotation.x, 0.0, minf(8.0 * delta, 1.0))

	var target_camera_position := player.global_position + Vector3(0, 3.3, 6.5)
	camera.global_position = camera.global_position.lerp(target_camera_position, minf(4.0 * delta, 1.0))
	camera.look_at(player.global_position + Vector3(0, 0.95, 0), Vector3.UP)

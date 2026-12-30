extends CharacterBody3D

@export var walk_speed: float = 6.5
@export var sprint_speed: float = 10.2
@export var jump_velocity: float = 8.2
@export var dash_speed: float = 19.0
@export var mouse_sens: float = 0.0022
@export var fall_limit_y: float = -22.0

@onready var head: Node3D = $HeadPivot
@onready var cam: Camera3D = $HeadPivot/Camera3D
@onready var gauntlet: Node3D = $HeadPivot/Gauntlet
@onready var core_glow: MeshInstance3D = $HeadPivot/Gauntlet/CoreGlow
@onready var gauntlet_light: OmniLight3D = $HeadPivot/Gauntlet/GauntletLight

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var spawn_pos: Vector3 = Vector3.ZERO
var mode: int = 0
var jumps_left: int = 2
var dash_timer: float = 0.0
var dash_cd: float = 0.0
var dash_dir: Vector3 = Vector3.ZERO
var bob_time: float = 0.0


func _ready() -> void:
	add_to_group("player")
	spawn_pos = global_position
	floor_snap_length = 0.35
	_setup_inputs()
	_apply_mode_color()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _setup_inputs() -> void:
	var keys := {
		"move_forward": KEY_W, "move_back": KEY_S,
		"move_left": KEY_A, "move_right": KEY_D,
		"jump": KEY_SPACE, "sprint": KEY_SHIFT,
		"dash": KEY_F, "mode_1": KEY_1, "mode_2": KEY_2, "mode_3": KEY_3
	}
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
			var ev := InputEventKey.new()
			ev.physical_keycode = keys[action]
			InputMap.action_add_event(action, ev)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sens)
		head.rotate_x(-event.relative.y * mouse_sens)
		head.rotation.x = clampf(head.rotation.x, deg_to_rad(-72.0), deg_to_rad(68.0))
	if event is InputEventMouseButton and event.pressed:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("ui_cancel"):
		var vis := Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if vis else Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("mode_1"):
		_set_mode(0)
	elif event.is_action_pressed("mode_2"):
		_set_mode(1)
	elif event.is_action_pressed("mode_3"):
		_set_mode(2)


func _set_mode(new_mode: int) -> void:
	mode = new_mode
	_apply_mode_color()


func _apply_mode_color() -> void:
	var colors := [Color(0.22, 0.88, 1.0), Color(1.0, 0.62, 0.18), Color(0.72, 0.36, 1.0)]
	var col: Color = colors[clampi(mode, 0, 2)]
	gauntlet_light.light_color = col
	if core_glow.material_override is ShaderMaterial:
		core_glow.material_override.set_shader_parameter("core_color", col)


func _physics_process(delta: float) -> void:
	dash_cd = maxf(0.0, dash_cd - delta)
	if is_on_floor():
		jumps_left = 2
	else:
		velocity.y -= gravity * delta

	var inp := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var dir := (transform.basis * Vector3(inp.x, 0.0, inp.y)).normalized()

	var jump_mult := 1.18 if mode == 2 else 1.0
	if Input.is_action_just_pressed("jump") and jumps_left > 0:
		velocity.y = jump_velocity * jump_mult
		jumps_left -= 1

	if Input.is_action_just_pressed("dash") and dash_cd <= 0.0 and dash_timer <= 0.0:
		dash_dir = dir if dir != Vector3.ZERO else -transform.basis.z
		dash_timer = 0.18
		dash_cd = 0.9 if mode == 0 else 1.25

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity.x = dash_dir.x * dash_speed
		velocity.z = dash_dir.z * dash_speed
		velocity.y = maxf(velocity.y, 0.0)
	else:
		var spd := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
		if mode == 0:
			spd *= 1.15
		velocity.x = move_toward(velocity.x, dir.x * spd, 42.0 * delta)
		velocity.z = move_toward(velocity.z, dir.z * spd, 42.0 * delta)

	move_and_slide()
	var h_spd := Vector2(velocity.x, velocity.z).length()
	cam.fov = lerpf(cam.fov, 76.0 + clampf(h_spd - walk_speed, 0.0, 10.0), 8.0 * delta)
	if h_spd > 0.5 and is_on_floor():
		bob_time += delta * 10.0
		gauntlet.position.y = -0.26 + sin(bob_time) * 0.018
	if global_position.y < fall_limit_y:
		global_position = spawn_pos
		velocity = Vector3.ZERO

extends CharacterBody3D

@export var patrol_offset: Vector3 = Vector3(0.0, 0.0, 7.0)
@export var walk_speed: float = 2.4
@export var chase_speed: float = 3.8
@export var detect_range: float = 11.0
@export var stun_duration: float = 3.5

@onready var visor_light: OmniLight3D = $VisorLight
@onready var hit_area: Area3D = $HitArea
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var _origin: Vector3 = Vector3.ZERO
var _forward: bool = true
var _stun_timer: float = 0.0
var _player: Node3D = null

func _ready() -> void:
	add_to_group("drones")
	_origin = global_position
	_player = get_tree().get_first_node_in_group("player") as Node3D
	if hit_area != null:
		hit_area.body_entered.connect(_on_hit_body)


func on_pulse_hit() -> void:
	_stun_timer = stun_duration
	if visor_light != null:
		visor_light.light_color = Color(0.35, 0.85, 1.0)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if _stun_timer > 0.0:
		_stun_timer -= delta
		visible = int(_stun_timer * 8.0) % 2 == 0
		if _stun_timer <= 0.0:
			visible = true
			if visor_light != null:
				visor_light.light_color = Color(1.0, 0.58, 0.2)
		move_and_slide()
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var target: Vector3 = _origin + patrol_offset if _forward else _origin
	var spd: float = walk_speed
	if _player != null and global_position.distance_to(_player.global_position) <= detect_range:
		target = _player.global_position
		spd = chase_speed
	elif Vector2(global_position.x - target.x, global_position.z - target.z).length() < 0.6:
		_forward = not _forward

	var dir := Vector3(target.x - global_position.x, 0.0, target.z - global_position.z)
	if dir.length() > 0.15:
		velocity.x = dir.normalized().x * spd
		velocity.z = dir.normalized().z * spd
		look_at(global_position + dir.normalized(), Vector3.UP)
	else:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()


func _on_hit_body(body: Node3D) -> void:
	if _stun_timer <= 0.0 and body.is_in_group("player") and "spawn_pos" in body:
		body.global_position = body.spawn_pos
		body.velocity = Vector3.ZERO

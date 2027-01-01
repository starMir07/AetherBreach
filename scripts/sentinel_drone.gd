extends CharacterBody3D

@export var patrol_offset: Vector3 = Vector3(8.0, 0.0, 0.0)
@export var patrol_speed: float = 3.2
@export var chase_speed: float = 4.6
@export var detect_range: float = 12.5
@export var stun_duration: float = 4.0

@onready var eye_light: OmniLight3D = $EyeLight
@onready var hit_area: Area3D = $HitArea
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
	if eye_light != null:
		eye_light.light_color = Color(0.3, 0.85, 1.0)


func _physics_process(delta: float) -> void:
	if _stun_timer > 0.0:
		_stun_timer -= delta
		visible = int(_stun_timer * 10.0) % 2 == 0
		if _stun_timer <= 0.0:
			visible = true
			if eye_light != null:
				eye_light.light_color = Color(1.0, 0.25, 0.2)
		return
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group("player") as Node3D
	var target: Vector3 = _origin + patrol_offset if _forward else _origin
	var spd: float = patrol_speed
	if _player != null and global_position.distance_to(_player.global_position) <= detect_range:
		target = Vector3(_player.global_position.x, _origin.y, _player.global_position.z)
		spd = chase_speed
	elif global_position.distance_to(target) < 0.5:
		_forward = not _forward

	var dir: Vector3 = target - global_position
	dir.y = 0.0
	velocity = dir.normalized() * spd if dir.length() > 0.1 else Vector3.ZERO
	if dir.length() > 0.1:
		look_at(global_position + dir.normalized(), Vector3.UP)
	move_and_slide()


func _on_hit_body(body: Node3D) -> void:
	if _stun_timer <= 0.0 and body.is_in_group("player") and "spawn_pos" in body:
		body.global_position = body.spawn_pos
		body.velocity = Vector3.ZERO

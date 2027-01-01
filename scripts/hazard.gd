extends Area3D
@export var damage: float = 45.0
@export var blink_interval: float = 0.0
@export var instant_respawn: bool = false
@onready var beam: MeshInstance3D = $Beam
@onready var col: CollisionShape3D = $CollisionShape3D

var _timer: float = 0.0
var _enabled: bool = true

func _ready() -> void:
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if blink_interval <= 0.0:
		return
	_timer += delta
	if _timer >= blink_interval:
		_timer = 0.0
		_set_hazard_active(not _enabled)


func _set_hazard_active(active: bool) -> void:
	_enabled = active
	if beam != null:
		beam.visible = active
	if col != null:
		col.set_deferred("disabled", not active)


func _on_body_entered(body: Node3D) -> void:
	if not _enabled or not body.is_in_group("player"):
		return
	if instant_respawn and body.has_method("kill_player"):
		body.kill_player()
	elif body.has_method("take_damage"):
		body.take_damage(damage)
	elif "spawn_pos" in body:
		body.global_position = body.spawn_pos
		if "velocity" in body:
			body.velocity = Vector3.ZERO


func deactivate() -> void:
	blink_interval = 0.0
	_set_hazard_active(false)

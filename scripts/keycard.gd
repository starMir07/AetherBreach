extends Area3D
signal picked_up

@export var spin_speed: float = 2.4
@export var bob_height: float = 0.14
@export var respawn_if_dropped: bool = false

@onready var card_mesh: MeshInstance3D = $CardMesh
@onready var card_light: OmniLight3D = $CardLight

var _base_y: float = 0.0
var _phase: float = 0.0
var _collected: bool = false


func _ready() -> void:
	add_to_group("keycards")
	_base_y = card_mesh.position.y
	_phase = randf() * TAU
	body_entered.connect(_on_body_entered)


func _process(delta: float) -> void:
	if _collected:
		return
	card_mesh.rotate_y(spin_speed * delta)
	var offset: float = sin(Time.get_ticks_msec() * 0.004 + _phase) * bob_height
	card_mesh.position.y = _base_y + offset
	if card_light != null:
		card_light.light_energy = 1.0 + 0.35 * sin(Time.get_ticks_msec() * 0.006)


func _on_body_entered(body: Node3D) -> void:
	if _collected:
		return
	if not body.is_in_group("player"):
		return

	_collected = true
	if has_node("/root/GameState"):
		get_node("/root/GameState").add_keycard()
	picked_up.emit()
	_hide_card()


func _hide_card() -> void:
	visible = false
	set_deferred("monitoring", false)
	if not respawn_if_dropped:
		await get_tree().create_timer(0.15).timeout
		queue_free()

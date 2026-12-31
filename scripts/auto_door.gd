extends StaticBody3D

signal door_opened

@export var requires_keycard: bool = true
@export var slide_height: float = 3.2
@export var slide_speed: float = 5.0

@onready var door_col: CollisionShape3D = $DoorCollision
@onready var trigger: Area3D = $TriggerZone
@onready var panel: MeshInstance3D = $DoorPanel
@onready var lamp: MeshInstance3D = $StatusLamp

var _is_open: bool = false
var _closed_y: float = 1.7
var _target_y: float = 1.7


func _ready() -> void:
	_closed_y = panel.position.y
	_target_y = _closed_y
	trigger.body_entered.connect(_on_trigger_entered)
	_set_lamp_color(Color(0.95, 0.28, 0.22))


func _process(delta: float) -> void:
	panel.position.y = lerpf(panel.position.y, _target_y, slide_speed * delta)


func _on_trigger_entered(body: Node3D) -> void:
	if _is_open or not body.is_in_group("player"):
		return
	if requires_keycard and has_node("/root/GameState"):
		var gs = get_node("/root/GameState")
		if not gs.use_keycard():
			return
	open_door()


func open_door() -> void:
	if _is_open:
		return
	_is_open = true
	_target_y = _closed_y + slide_height
	door_col.set_deferred("disabled", true)
	_set_lamp_color(Color(0.25, 0.95, 0.45))
	door_opened.emit()


func activate() -> void:
	open_door()


func _set_lamp_color(col: Color) -> void:
	if lamp != null and lamp.material_override is ShaderMaterial:
		lamp.material_override.set_shader_parameter("core_color", col)

extends Area3D
signal switched(is_on: bool)

@export var target_nodes: Array[NodePath] = []
@export var one_shot: bool = true

@onready var button_mesh: MeshInstance3D = $SwitchButton
@onready var status_light: OmniLight3D = $StatusLight

var _activated: bool = false
var _rest_y: float = 1.18


func _ready() -> void:
	_rest_y = button_mesh.position.y
	body_entered.connect(_on_body_entered)
	_update_visual(false)


func _on_body_entered(body: Node3D) -> void:
	if not body.is_in_group("player"):
		return
	if _activated and one_shot:
		return

	_activated = not _activated if not one_shot else true
	_update_visual(_activated)
	_trigger_targets()
	switched.emit(_activated)


func _trigger_targets() -> void:
	for path in target_nodes:
		var target := get_node_or_null(path)
		if target == null:
			continue
		if target.has_method("activate"):
			target.activate()
		elif target.has_method("open_door"):
			target.open_door()


func _update_visual(on: bool) -> void:
	button_mesh.position.y = _rest_y - (0.06 if on else 0.0)
	var col := Color(0.25, 0.95, 0.45) if on else Color(1.0, 0.65, 0.2)
	if status_light != null:
		status_light.light_color = col
	if button_mesh.material_override is ShaderMaterial:
		button_mesh.material_override.set_shader_parameter("core_color", col)

extends Area3D
signal gate_entered

@export var unlocked_color: Color = Color(0.22, 0.95, 0.55)
@export var locked_color: Color = Color(0.95, 0.25, 0.25)

@onready var gate_light: OmniLight3D = $GateLight
@onready var gate_field: MeshInstance3D = $GateField

var is_unlocked: bool = false
var _triggered: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_refresh_visual()


func set_unlocked(unlocked: bool) -> void:
	is_unlocked = unlocked
	_refresh_visual()


func _refresh_visual() -> void:
	var col: Color = unlocked_color if is_unlocked else locked_color
	if gate_light != null:
		gate_light.light_color = col
		gate_light.light_energy = 3.0 if is_unlocked else 1.2
	if gate_field != null:
		gate_field.visible = is_unlocked
		if gate_field.material_override is ShaderMaterial:
			gate_field.material_override.set_shader_parameter("core_color", col)


func _on_body_entered(body: Node3D) -> void:
	if _triggered or not is_unlocked:
		return
	if not body.is_in_group("player"):
		return

	_triggered = true
	gate_entered.emit()
	await get_tree().create_timer(0.4).timeout
	if has_node("/root/GameState"):
		var gs = get_node("/root/GameState")
		gs.complete_level()
		if gs.current_level + 1 < gs.LEVELS.size():
			gs.load_level(gs.current_level + 1)
		else:
			get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

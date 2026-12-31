extends StaticBody3D

@export var always_solid: bool = false
@export var active_alpha: float = 0.85
@export var ghost_alpha: float = 0.16

@onready var col: CollisionShape3D = $CollisionShape3D
@onready var mesh: MeshInstance3D = $MeshInstance3D


func _ready() -> void:
	if has_node("/root/GameState"):
		var gs = get_node("/root/GameState")
		gs.mode_changed.connect(_on_mode_changed)
		_on_mode_changed(gs.active_mode)
	else:
		_apply_state(true)


func _on_mode_changed(mode: int) -> void:
	var solid: bool = always_solid or (mode == 2)
	_apply_state(solid)


func _apply_state(solid: bool) -> void:
	if col != null:
		col.set_deferred("disabled", not solid)
	if mesh != null and mesh.material_override is ShaderMaterial:
		var alpha: float = active_alpha if solid else ghost_alpha
		mesh.material_override.set_shader_parameter("active_alpha", alpha)


func activate() -> void:
	always_solid = true
	_apply_state(true)


func _process(_delta: float) -> void:
	if Input.is_key_pressed(KEY_3) and not always_solid:
		if not has_node("/root/GameState"):
			_apply_state(true)
	elif Input.is_key_pressed(KEY_1) or Input.is_key_pressed(KEY_2):
		if not has_node("/root/GameState") and not always_solid:
			_apply_state(false)

extends Area3D
signal checkpoint_reached(pos: Vector3)

@export var respawn_offset: Vector3 = Vector3(0.0, 1.0, 0.0)
@export var active_color: Color = Color(0.25, 1.0, 0.55)
@export var idle_color: Color = Color(0.25, 0.75, 1.0)

@onready var light_node: OmniLight3D = $Light
@onready var beacon_mesh: MeshInstance3D = $Beacon

var _activated: bool = false
var _spin_speed: float = 0.8


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	_apply_visual(false)
	
	
	func _process(delta: float) -> void:
		if beacon_mesh != null:
			beacon_mesh.rotate_y(_spin_speed * delta)
			
			
			func _on_body_entered(body: Node3D) -> void:
				if not body.is_in_group("player"):
					return
					
					var target_pos: Vector3 = global_position + respawn_offset
					if "spawn_pos" in body:
						body.spawn_pos = target_pos
						elif body.has_method("set_spawn_point"):
							body.set_spawn_point(target_pos)
							
							if not _activated:
								_activated = true
								_spin_speed = 2.4
								_apply_visual(true)
								checkpoint_reached.emit(target_pos)
								
								
								func _apply_visual(active: bool) -> void:
									var col: Color = active_color if active else idle_color
									if light_node != null:
										light_node.light_color = collight_node.light_energy = 2.6 if active else 1.5
										if beacon_mesh != null and beacon_mesh.material_override is ShaderMaterial:
											beacon_mesh.material_override.set_shader_parameter("core_color", col)

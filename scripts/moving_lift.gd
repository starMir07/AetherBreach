extends AnimatableBody3D

@export var move_offset: Vector3 = Vector3(0.0, 4.0, 0.0)
@export var travel_time: float = 2.4
@export var pause_time: float = 0.6
@export var start_active: bool = true

var _origin: Vector3 = Vector3.ZERO
var _active: bool = true
var _progress: float = 0.0
var _going_up: bool = true
var _wait: float = 0.0


func _ready() -> void:
	_origin = global_position
	_active = start_active
	sync_to_physics = true
	
	
	func activate() -> void:
		_active = true
		
		
		func deactivate() -> void:
			_active = false
			
			
			func _physics_process(delta: float) -> void:
				if not _active or travel_time <= 0.05:
					return
					
					if _wait > 0.0:
						_wait -= deltareturn
						
						if _going_up:
							_progress += delta / travel_time
							if _progress >= 1.0:
								_progress = 1.0
								_going_up = false
								_wait = pause_time
								else:
									_progress -= delta / travel_time
									if _progress <= 0.0:
										_progress = 0.0
										_going_up = true
										_wait = pause_time
										
										var eased: float = smoothstep(0.0, 1.0, _progress)
										global_position = _origin.lerp(_origin + move_offset, eased)

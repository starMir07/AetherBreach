extends Nodesignal mode_changed(new_mode: int)
signal keycards_changed(count: int)

enum Mode { KINETIC, PULSE, PHASE }

const SAVE_PATH := "user://aether_breach_save.json"

const LEVELS := [
	"res://scenes/levels/level_01.tscn",
	"res://scenes/levels/level_02.tscn",
	"res://scenes/levels/level_03.tscn",
	"res://scenes/levels/level_04.tscn",
	"res://scenes/levels/level_05.tscn",
	"res://scenes/levels/level_06.tscn",
	"res://scenes/levels/level_07.tscn"
	]
	
	var active_mode: int = Mode.KINETIC
	var current_level: int = 0
	var highest_unlocked: int = 0
	var keycards_held: int = 0
	var deaths: int = 0
	
	
	func _ready() -> void:
		load_save()
		
		
		func set_mode(new_mode: int) -> void:
			if active_mode == new_mode:
				return
				active_mode = new_mode
				mode_changed.emit(active_mode)
				
				
				func add_keycard() -> void:
					keycards_held += 1
					keycards_changed.emit(keycards_held)
					
					
					func use_keycard() -> bool:
						if keycards_held <= 0:
							return false
							keycards_held -= 1
							eycards_changed.emit(keycards_held)
							return true
							
							func load_level(index: int) -> void:
								current_level = clampi(index, 0, LEVELS.size() - 1)
								keycards_held = 0
								active_mode = Mode.KINETIC
								get_tree().change_scene_to_file(LEVELS[current_level])
								
								
								func complete_level() -> void:
									if current_level + 1 > highest_unlocked and current_level + 1 < LEVELS.size():
										highest_unlocked = current_level + 1
										save_save()
										
										
										func save_save() -> void:
											var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
											if f != null:
												f.store_string(JSON.stringify({"unlocked": highest_unlocked, "deaths": deaths}))
												f.close()
												
												
												func load_save() -> void:
													if not FileAccess.file_exists(SAVE_PATH):
														return
														var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
														if f != null:
															var data = JSON.parse_string(f.get_as_text())
															f.close()
															if data is Dictionary:
																highest_unlocked = int(data.get("unlocked", 0))
																deaths = int(data.get("deaths", 0))

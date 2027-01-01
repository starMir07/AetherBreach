extends Node3D

@export var level_number: int = 1
@export var hud_script: Script = preload("res://scripts/hud.gd")

var _cores_collected: int = 0
var _cores_total: int = 0
var _paused: bool = false
var _hud: CanvasLayer = null
var _gate: Node = null

func _ready() -> void:
	if has_node("/root/GameState"):
		get_node("/root/GameState").current_level = maxi(0, level_number - 1)

	_hud = hud_script.new()
	add_child(_hud)
	_hud.resume_pressed.connect(_toggle_pause)
	_hud.restart_pressed.connect(func() -> void: get_tree().reload_current_scene())

	_gate = _find_gate(self)
	var cores_node := get_node_or_null("Cores")
	if cores_node != null:
		_cores_total = cores_node.get_child_count()
		for c in cores_node.get_children():
			c.tree_exiting.connect(_on_core_collected)

	if _gate != null and _gate.has_method("set_unlocked"):
		_gate.set_unlocked(_cores_total == 0)

	if has_node("/root/GameState"):
		get_node("/root/GameState").keycards_changed.connect(func(_k): _refresh_hud())
	_refresh_hud()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_toggle_pause()


func _toggle_pause() -> void:
	_paused = not _paused
	_hud.set_paused(_paused)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if _paused else Input.MOUSE_MODE_CAPTURED


func _on_core_collected() -> void:
	_cores_collected += 1
	_refresh_hud()
	if _gate != null and _cores_collected >= _cores_total and _gate.has_method("set_unlocked"):
		_gate.set_unlocked(true)


func _refresh_hud() -> void:
	var keys := 0
	if has_node("/root/GameState"):
		keys = get_node("/root/GameState").keycards_held
	_hud.set_counts(_cores_collected, _cores_total, keys)


func _find_gate(node: Node) -> Node:
	if node.name == "SectorGate":
		return node
	for child in node.get_children():
		var found := _find_gate(child)
		if found != null:
			return found
	return null

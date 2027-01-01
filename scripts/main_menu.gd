extends Node3D

@onready var cam_pivot: Node3D = $DioramaPivot

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_build_menu()


func _process(delta: float) -> void:
	if cam_pivot != null:
		cam_pivot.rotate_y(0.14 * delta)


func _build_menu() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)

	var panel := PanelContainer.new()
	panel.anchor_left = 0.06
	panel.anchor_top = 0.14
	panel.anchor_right = 0.38
	panel.anchor_bottom = 0.86
	root.add_child(panel)

	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 8)
	panel.add_child(vb)

	var title := Label.new()
	title.text = "AETHERBREACH"
	title.add_theme_font_size_override("font_size", 26)
	vb.add_child(title)

	var play_btn := Button.new()
	play_btn.text = "Play Game"
	play_btn.pressed.connect(func() -> void: _start_at(0))
	vb.add_child(play_btn)

	vb.add_child(HSeparator.new())

	for i in range(7):
		var btn := Button.new()
		btn.text = "Level %d" % (i + 1)
		if has_node("/root/GameState"):
			btn.disabled = i > get_node("/root/GameState").highest_unlocked
		var idx := i
		btn.pressed.connect(func() -> void: _start_at(idx))
		vb.add_child(btn)


func _start_at(index: int) -> void:
	if has_node("/root/GameState"):
		get_node("/root/GameState").load_level(index)
	else:
		get_tree().change_scene_to_file("res://scenes/levels/level_01.tscn")

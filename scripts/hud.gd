extends CanvasLayer

signal resume_pressed
signal restart_pressed

var _info_label: Label
var _mode_label: Label
var _pause_box: PanelContainer


func _ready() -> void:
	_build_hud()
	if has_node("/root/GameState"):
		var gs = get_node("/root/GameState")
		gs.mode_changed.connect(_update_mode)
		_update_mode(gs.active_mode)


func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel := PanelContainer.new()
	panel.position = Vector2(16, 16)
	root.add_child(panel)

	var vb := VBoxContainer.new()
	panel.add_child(vb)

	_info_label = Label.new()
	_info_label.text = "Cores: 0 / 0   |   Keycards: 0"
	vb.add_child(_info_label)

	_mode_label = Label.new()
	_mode_label.text = "Mode: [1] Kinetic"
	vb.add_child(_mode_label)

	_pause_box = PanelContainer.new()
	_pause_box.anchor_left = 0.5
	_pause_box.anchor_top = 0.5
	_pause_box.anchor_right = 0.5
	_pause_box.anchor_bottom = 0.5
	_pause_box.offset_left = -120
	_pause_box.offset_right = 120
	_pause_box.offset_top = -80
	_pause_box.offset_bottom = 80
	_pause_box.visible = false
	root.add_child(_pause_box)

	var pvb := VBoxContainer.new()
	_pause_box.add_child(pvb)

	var resume_btn := Button.new()
	resume_btn.text = "Resume"
	resume_btn.pressed.connect(func() -> void: resume_pressed.emit())
	pvb.add_child(resume_btn)

	var restart_btn := Button.new()
	restart_btn.text = "Restart Level"
	restart_btn.pressed.connect(func() -> void: restart_pressed.emit())
	pvb.add_child(restart_btn)


func set_counts(cores: int, total_cores: int, keys: int) -> void:
	_info_label.text = "Cores: %d / %d   |   Keycards: %d" % [cores, total_cores, keys]


func _update_mode(m: int) -> void:
	var names := ["[1] Kinetic", "[2] Pulse", "[3] Phase"]
	_mode_label.text = "Mode: " + names[clampi(m, 0, 2)]


func set_paused(paused: bool) -> void:
	_pause_box.visible = paused

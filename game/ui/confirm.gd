extends ColorRect
## A yes/no question over whatever is on screen. Works while the tree is paused.
## Esc answers no. The caller awaits `answered` (or connects to it); the box frees itself.
##
##   var box := CONFIRM.ask(self, "Quit the game?")
##   if await box.answered: ...

signal answered(yes: bool)

var question := ""
var yes_text := "Yes"
var no_text := "No"
var yes_button: Button
var no_button: Button


static func ask(parent: Node, text: String, yes := "Yes", no := "No") -> Node:
	var box: Node = load("res://ui/confirm.gd").new()
	box.question = text
	box.yes_text = yes
	box.no_text = no
	parent.add_child(box)
	return box


func _ready() -> void:
	name = "Confirm"
	process_mode = Node.PROCESS_MODE_ALWAYS
	color = Color(0, 0, 0, 0.6)
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(center)
	var panel := PanelContainer.new()
	center.add_child(panel)
	var margin := MarginContainer.new()
	for side in ["left", "right", "top", "bottom"]:
		margin.add_theme_constant_override("margin_" + side, 24)
	panel.add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 18)
	margin.add_child(column)
	var label := Label.new()
	label.name = "Question"
	label.text = question
	label.custom_minimum_size.x = 420
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	column.add_child(label)
	var row := HBoxContainer.new()
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	row.add_theme_constant_override("separation", 24)
	column.add_child(row)
	yes_button = Button.new()
	yes_button.name = "Yes"
	yes_button.text = yes_text
	yes_button.pressed.connect(_answer.bind(true))
	row.add_child(yes_button)
	no_button = Button.new()
	no_button.name = "No"
	no_button.text = no_text
	no_button.pressed.connect(_answer.bind(false))
	row.add_child(no_button)
	no_button.grab_focus.call_deferred()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_answer(false)


func _answer(yes: bool) -> void:
	if is_queued_for_deletion():
		return
	queue_free()
	answered.emit(yes)

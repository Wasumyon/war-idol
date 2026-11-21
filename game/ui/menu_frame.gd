extends Control
## The menu layout shared by the title and the in-game menu, after Ren'Py's default menus:
## a column of items on the left, a page on the right, Return at the bottom of the column.
## A plain placeholder look until the UI gets its real design (the green visor, chaac §11).
##
## The home page fills the right side when no other page is open (the title's art, the
## in-game menu's "Paused" card). show_page() puts another page there.

signal returned   ## Return was pressed (or Esc, when the owner forwards it)

const STRIP := Color(0.07, 0.08, 0.10, 0.96)
const INK := Color(0.86, 0.88, 0.90)
const DIM := Color(0.55, 0.58, 0.62)

var column: VBoxContainer
var return_button: Button
var buttons := {}          ## item name -> Button
var page: Control          ## what fills the right side now
var home: Control
var _area: Control


func _init() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var backdrop := ColorRect.new()
	backdrop.name = "Backdrop"
	backdrop.color = Color(0.02, 0.03, 0.04, 0.88)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)
	var strip := ColorRect.new()
	strip.color = STRIP
	strip.position = Vector2.ZERO
	strip.size = Vector2(250, 540)
	add_child(strip)
	column = VBoxContainer.new()
	column.name = "Items"
	column.position = Vector2(36, 150)
	column.size = Vector2(190, 300)
	column.add_theme_constant_override("separation", 6)
	add_child(column)
	return_button = _item_button("Return")
	return_button.position = Vector2(36, 480)
	return_button.size = Vector2(190, 36)
	return_button.pressed.connect(func() -> void: returned.emit())
	add_child(return_button)
	_area = Control.new()
	_area.name = "Page"
	_area.position = Vector2(290, 40)
	_area.size = Vector2(640, 460)
	add_child(_area)


## Adds an item to the left column. Returns its button.
func add_item(item_name: String, on_pressed: Callable) -> Button:
	var b := _item_button(item_name)
	b.pressed.connect(on_pressed)
	column.add_child(b)
	buttons[item_name] = b
	return b


func set_home(node: Control) -> void:
	home = node
	show_page(node)


## Puts a page on the right. The previous page is freed, unless it is the home page.
func show_page(node: Control) -> void:
	if is_instance_valid(page) and page != node:
		page.get_parent().remove_child(page)
		if page != home:
			page.queue_free()
	page = node
	if node.get_parent() == null:
		node.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_area.add_child(node)


func show_home() -> void:
	if is_instance_valid(home):
		show_page(home)


func at_home() -> bool:
	return page == home


func _item_button(text: String) -> Button:
	var b := Button.new()
	b.name = text.replace(" ", "")
	b.text = text
	b.flat = true
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.add_theme_font_size_override("font_size", 22)
	b.add_theme_color_override("font_color", INK)
	b.add_theme_color_override("font_disabled_color", Color(DIM, 0.5))
	b.add_theme_color_override("font_hover_color", Color(1.0, 0.86, 0.45))
	return b


## A page heading, for pages built in code.
static func heading(text: String) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 28)
	return label


## The home page is out of the tree while another page shows; free it with the menu.
func _notification(what: int) -> void:
	if what == NOTIFICATION_PREDELETE and is_instance_valid(home) and home.get_parent() == null:
		home.free()

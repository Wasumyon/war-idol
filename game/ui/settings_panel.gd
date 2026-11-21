extends VBoxContainer
## The settings page, shown by the title and by the in-game menu: three volume sliders,
## fullscreen, text speed. Every change applies at once and is saved (ui/settings.gd).

const SETTINGS := preload("res://ui/settings.gd")
const LABELS := {"master": "Master volume", "music": "Music volume", "sfx": "Effects volume"}

var sliders := {}   ## "master" | "music" | "sfx" | "text_speed" -> HSlider
var fullscreen: CheckButton


func _ready() -> void:
	name = "Settings"
	add_theme_constant_override("separation", 14)
	var heading := Label.new()
	heading.text = "Settings"
	heading.add_theme_font_size_override("font_size", 28)
	add_child(heading)
	for key in SETTINGS.BUSES:
		var slider := _slider(LABELS[key], 0.0, 1.0, 0.05, SETTINGS.volume[key])
		slider.value_changed.connect(func(v: float) -> void: SETTINGS.set_volume(key, v))
		sliders[key] = slider
	var speed := _slider("Text speed", SETTINGS.TEXT_SPEED_MIN, SETTINGS.TEXT_SPEED_MAX, 0.25, SETTINGS.text_speed)
	speed.value_changed.connect(SETTINGS.set_text_speed)
	sliders["text_speed"] = speed
	fullscreen = CheckButton.new()
	fullscreen.name = "Fullscreen"
	fullscreen.text = "Fullscreen"
	fullscreen.button_pressed = SETTINGS.fullscreen
	fullscreen.toggled.connect(SETTINGS.set_fullscreen)
	add_child(fullscreen)


func _slider(text: String, low: float, high: float, step: float, value: float) -> HSlider:
	var row := HBoxContainer.new()
	add_child(row)
	var label := Label.new()
	label.text = text
	label.custom_minimum_size.x = 170
	row.add_child(label)
	var slider := HSlider.new()
	slider.name = text.replace(" ", "")
	slider.min_value = low
	slider.max_value = high
	slider.step = step
	slider.value = value
	slider.custom_minimum_size.x = 260
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(slider)
	return slider

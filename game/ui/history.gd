extends RefCounted
## The history (backlog): every line the VN has shown since launch, speaker and text.
## The VN records into it; the in-game menu's History page shows it. Kept in memory only:
## it starts empty at each launch. Ticket 008 step 5.

const LIMIT := 500
const SPEAKER := Color(1.0, 0.86, 0.45)
const CHOICE := Color(0.62, 0.78, 0.95)

## {"who": String, "text": String (BBCode), "choice": bool}, oldest first.
static var lines: Array = []


static func record(who: String, text: String, choice := false) -> void:
	if text.strip_edges() == "":
		return
	lines.append({"who": who, "text": text, "choice": choice})
	if lines.size() > LIMIT:
		lines = lines.slice(lines.size() - LIMIT)


## A "|" pause continues the same line on screen; so it does here.
static func append_to_last(text: String) -> void:
	if lines.is_empty():
		record("", text)
	elif text.strip_edges() != "":
		lines[-1].text = str(lines[-1].text) + " " + text


static func clear() -> void:
	lines = []


## The History page: a scrolling list, newest at the bottom, opened scrolled to the bottom.
static func page() -> Control:
	var root := VBoxContainer.new()
	root.name = "History"
	var heading := Label.new()
	heading.text = "History"
	heading.add_theme_font_size_override("font_size", 28)
	root.add_child(heading)
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	root.add_child(scroll)
	var list := VBoxContainer.new()
	list.name = "Lines"
	list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list.add_theme_constant_override("separation", 12)
	scroll.add_child(list)
	if lines.is_empty():
		var none := Label.new()
		none.text = "Nothing yet."
		list.add_child(none)
	for line in lines:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 0)
		list.add_child(row)
		if str(line.who) != "":
			var who := Label.new()
			who.text = str(line.who)
			who.add_theme_color_override("font_color", SPEAKER)
			row.add_child(who)
		var text := RichTextLabel.new()
		text.bbcode_enabled = true
		text.fit_content = true
		text.scroll_active = false
		text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text.text = ("> " + str(line.text)) if line.choice else str(line.text)
		if line.choice:
			text.add_theme_color_override("default_color", CHOICE)
		row.add_child(text)
	# Open at the newest line, once the list has its size.
	list.resized.connect(func() -> void: scroll.scroll_vertical = int(list.size.y))
	return root

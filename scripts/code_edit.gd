extends CodeEdit

var TYPE_SPEED := 5

var highlight_base = syntax_highlighter
var highlight_toggled = true

var plainWhite = StyleBoxFlat.new()
var codeBlack = StyleBoxFlat.new()

func _ready() -> void:
	plainWhite.bg_color = Color.html("ffffff")
	codeBlack.bg_color = Color.html("191c2c")

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("increaseSize"):
		add_theme_font_size_override("font_size", (get_theme_font_size("font_size")/8 + 1)*8)
	if event.is_action_pressed("decreaseSize"):
		add_theme_font_size_override("font_size", (get_theme_font_size("font_size")/8 - 1)*8)


func type_tween(forward):
	text = bake_line_wraps()
	var og_text = text
	var final_text
	
	if forward:
		final_text = text
		text = ""
		await get_tree().create_timer(0.1).timeout
	else:
		await get_tree().process_frame
		if get_line_count() == 0:
			final_text = " "
		else:
			var visible_lines: PackedStringArray = []
			var first_line: int = get_first_visible_line()
			var last_line: int = get_last_full_visible_line()
			
			for i in range(first_line, last_line + 10):
				visible_lines.append(get_line(i))
			
			text = "\n".join(visible_lines)
			final_text = bake_line_wraps()

	for i in int(ceil(len(final_text)/5.0)) + 1:
		if forward:
			text = final_text.substr(0, i*5+5)
		else:
			text = final_text.substr(0, int((ceil(len(final_text)/5.0) - 1 - i)*20+5))
		scroll_vertical = 0
		await get_tree().create_timer(0.001).timeout
	
	await get_tree().create_timer(1).timeout
	text = og_text

func bake_line_wraps() -> String:
	var result_lines: PackedStringArray = []
	
	var new_text = ""
	for i in len(text):
		var char = text[i]
		if char == "—":
			new_text += "━"
		else:
			new_text += char
		
	text = new_text
	
	for i in get_line_count():
		var wrapped := get_line_wrapped_text(i)
		result_lines.append_array(wrapped)
	
	return "\n".join(result_lines)

func toggle_code_editor(state):
	highlight_toggled = state
	if highlight_toggled:
		syntax_highlighter = highlight_base
		remove_theme_color_override("font_color")
		add_theme_stylebox_override("normal", codeBlack)
	else:
		syntax_highlighter = null
		add_theme_color_override("font_color", Color.BLACK)
		add_theme_stylebox_override("normal", plainWhite)


func _on_type_speed_text_submitted(new_text: String) -> void:
	TYPE_SPEED = int(new_text)

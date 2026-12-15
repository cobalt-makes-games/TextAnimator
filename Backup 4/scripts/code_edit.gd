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
	
	if event.is_action_pressed("debug"):
		toggle_code_editor()


func type_tween():
	var final_text = bake_line_wraps()

	text = ""
	
	print("a")

	await get_tree().create_timer(0.1).timeout

	for i in ceil(len(final_text)/5) + 1:
		text = final_text.substr(0, i*5+5)
		scroll_vertical = 0
		await get_tree().create_timer(0.001).timeout

func bake_line_wraps() -> String:
	var result_lines: PackedStringArray = []
	
	for i in get_line_count():
		var wrapped := get_line_wrapped_text(i)
		result_lines.append_array(wrapped)
	
	return "\n".join(result_lines)

func toggle_code_editor():
	highlight_toggled = not highlight_toggled
	if highlight_toggled:
		syntax_highlighter = highlight_base
		remove_theme_color_override("font_color")
		add_theme_stylebox_override("normal", codeBlack)
	else:
		syntax_highlighter = null
		add_theme_color_override("font_color", Color.BLACK)
		add_theme_stylebox_override("normal", plainWhite)

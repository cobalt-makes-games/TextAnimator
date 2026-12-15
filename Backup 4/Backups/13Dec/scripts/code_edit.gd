extends CodeEdit

var TYPE_SPEED := 5

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("increaseSize"):
		add_theme_font_size_override("font_size", (get_theme_font_size("font_size")/8 + 1)*8)
	if event.is_action_pressed("decreaseSize"):
		add_theme_font_size_override("font_size", (get_theme_font_size("font_size")/8 - 1)*8)

func type_tween():
	await get_tree().process_frame
	var final_text = bake_line_wraps()

	text = ""
	await get_tree().create_timer(0.1).timeout

	for i in ceil(len(final_text)/5) + 1:
		text = final_text.substr(0, i*5+5)
		await get_tree().create_timer(0.001).timeout

func bake_line_wraps() -> String:
	var result_lines: PackedStringArray = []
	
	for i in get_line_count():
		var wrapped := get_line_wrapped_text(i)
		result_lines.append_array(wrapped)
	
	return "\n".join(result_lines)

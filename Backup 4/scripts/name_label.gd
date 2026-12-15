extends LineEdit

func type_tween():
	var full_text = text
	text = ""
	await get_tree().create_timer(0.1).timeout
	for i in len(full_text) + 1:
		text = full_text.substr(0, i)
		await get_tree().create_timer(0.025).timeout

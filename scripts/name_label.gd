extends LineEdit

func type_tween(forward):
	var full_text = text
	if forward:
		text = ""
	await get_tree().create_timer(0.1).timeout
	for i in len(full_text) + 1:
		if forward:
			text = full_text.substr(0, i)
		else:
			text = full_text.substr(0, len(full_text) - i)
		await get_tree().create_timer(0.025).timeout
	await get_tree().create_timer(1).timeout
	text = full_text

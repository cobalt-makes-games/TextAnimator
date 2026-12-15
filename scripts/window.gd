extends NinePatchRect

var edge_margin := 5.0
var top_bar_height := 16.0
var min_window_size = Vector2(60, 40)

@onready var code_edit: CodeEdit = $"../CodeEdit"
@onready var image: TextureRect = $"../Image"

enum DragMode {NONE, MOVE, RESIZE}
var _drag_mode: DragMode = DragMode.NONE
var resize_dir := Vector2i.ZERO
var _drag_offset := Vector2.ZERO
var resize_pos := global_position
var resize_size_init := size

var CURRENT_WINDOW_STATE = 0

var INTRO_DURATION = 0.5

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		if event.pressed:
			var mouse_pos = get_local_mouse_position()
			resize_dir = Vector2.ZERO
			if mouse_pos.x < edge_margin:
				resize_dir.x = -1
			elif mouse_pos.x > size.x - edge_margin:
				resize_dir.x = 1
			if mouse_pos.y < edge_margin:
				resize_dir.y = -1
			elif mouse_pos.y > size.y - edge_margin:
				resize_dir.y = 1
			if resize_dir.length() > 0:
				_drag_mode = DragMode.RESIZE
				_drag_offset = get_global_mouse_position()
				resize_pos = global_position
				resize_size_init = size
					
			elif mouse_pos.y < top_bar_height:
				if mouse_pos.x > edge_margin + 20:
					_drag_mode = DragMode.MOVE
					resize_dir = Vector2.ZERO
					_drag_offset = global_position - get_global_mouse_position()
				else:
					CURRENT_WINDOW_STATE += 1
					CURRENT_WINDOW_STATE %= 3
					match CURRENT_WINDOW_STATE:
						0:
							code_edit.toggle_code_editor(true)
							code_edit.visible = true
							image.visible = false
						1:
							code_edit.toggle_code_editor(false)
						2:
							code_edit.visible = false
							image.visible = true
		else:
			_drag_mode = DragMode.NONE
		

func _process(delta: float) -> void:
	if _drag_mode == DragMode.MOVE:
		global_position = _drag_offset + get_global_mouse_position()
	elif _drag_mode == DragMode.RESIZE:
		if resize_dir.x > 0:
			size.x = resize_size_init.x + get_global_mouse_position().x - _drag_offset.x
			size.x = max(size.x, min_window_size.x)
		elif resize_dir.x < 0:
			size.x = resize_size_init.x - get_global_mouse_position().x + _drag_offset.x
			size.x = max(size.x, min_window_size.x)
			position.x = resize_pos.x + resize_size_init.x - size.x
		if resize_dir.y > 0:
			size.y = resize_size_init.y + get_global_mouse_position().y - _drag_offset.y
			size.y = max(size.y, min_window_size.y)
		elif resize_dir.y < 0:
			size.y = resize_size_init.y - get_global_mouse_position().y + _drag_offset.y
			size.y = max(size.y, min_window_size.y)
			position.y = resize_pos.y + resize_size_init.y - size.y

func open_tween(DUR):
	var final_size = size
	var final_pos = position
	var center_pos = position + size/2
	var end_pos = position + size
	
	if resize_dir.length() != 1:
		size = Vector2(60, 30)
	elif abs(resize_dir.x) == 1:
		size.x = 60
	else:
		size.y = 30
	
	match resize_dir.x:
		0:
			position.x = center_pos.x - size.x/2
		1:
			position.x = end_pos.x - size.x

	match resize_dir.y:
		0:
			position.y = center_pos.y - size.y/2
		1:
			position.y = end_pos.y - size.y
	
	var intro_tween = get_tree().create_tween()
	intro_tween.set_parallel(true)
	intro_tween.set_ease(Tween.EASE_OUT)
	intro_tween.set_trans(Tween.TRANS_ELASTIC)
	
	intro_tween.tween_property(self, "size:x", final_size.x, INTRO_DURATION * DUR)
	intro_tween.tween_property(self, "position:x", final_pos.x, INTRO_DURATION * DUR)
	intro_tween.tween_property(code_edit, "size:x", final_size.x - 8, INTRO_DURATION * DUR)
	intro_tween.tween_property(code_edit, "position:x", final_pos.x + 4, INTRO_DURATION * DUR)
	
	intro_tween.tween_property(self, "size:y", final_size.y, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/8 * DUR)
	intro_tween.tween_property(self, "position:y", final_pos.y, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/8 * DUR)
	intro_tween.tween_property(code_edit, "size:y", final_size.y - 20, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/8 * DUR)
	intro_tween.tween_property(code_edit, "position:y", final_pos.y + 16, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/8 * DUR)


func close_tween(DUR):
	var final_size = size
	var final_pos = position
	var center_pos = position + size/2
	var end_pos = position + size
	
	var og_size = size
	var og_pos = position
	
	if resize_dir.length() != 1:
		final_size = Vector2(60, 30)
	elif abs(resize_dir.x) == 1:
		final_size.x = 60
	else:
		final_size.y = 30
	
	match resize_dir.x:
		0:
			final_pos.x = center_pos.x - final_size.x/2
		1:
			final_pos.x = end_pos.x - final_size.x

	match resize_dir.y:
		0:
			final_pos.y = center_pos.y - final_size.y/2
		1:
			final_pos.y = end_pos.y - final_size.y
	
	var intro_tween = get_tree().create_tween()
	intro_tween.set_parallel(true)
	intro_tween.set_ease(Tween.EASE_OUT)
	intro_tween.set_trans(Tween.TRANS_CUBIC)
	
	intro_tween.tween_property(self, "size:x", final_size.x, INTRO_DURATION * DUR)
	intro_tween.tween_property(self, "position:x", final_pos.x, INTRO_DURATION * DUR)
	intro_tween.tween_property(code_edit, "size:x", final_size.x - 8, INTRO_DURATION * DUR)
	intro_tween.tween_property(code_edit, "position:x", final_pos.x + 4, INTRO_DURATION * DUR)
	
	intro_tween.tween_property(self, "size:y", final_size.y, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/16 * DUR)
	intro_tween.tween_property(self, "position:y", final_pos.y, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/16 * DUR)
	intro_tween.tween_property(code_edit, "size:y", final_size.y - 20, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/16 * DUR)
	intro_tween.tween_property(code_edit, "position:y", final_pos.y + 16, INTRO_DURATION * DUR).set_delay(INTRO_DURATION/16 * DUR)
	
	await intro_tween.finished
	await get_tree().create_timer(1).timeout
	size = og_size
	position = og_pos

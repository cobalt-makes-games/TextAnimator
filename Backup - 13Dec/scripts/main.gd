extends Control

@onready var window: NinePatchRect = $Window
@onready var code_edit: CodeEdit = $CodeEdit
@onready var name_label: LineEdit = $NameLabel

var final_scroll_pos

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("release"):
		code_edit.release_focus()
		name_label.release_focus()
		window.resize_dir = Vector2.ZERO
	if event.is_action_pressed("animation"):
		window.open_tween()
		code_edit.type_tween()
		name_label.type_tween()

func _process(delta: float) -> void:
	code_edit.size = window.size - Vector2(8, 20)
	code_edit.position = window.position + Vector2(4, 16)
	name_label.position = window.position - Vector2(157 - window.size.x, 1)

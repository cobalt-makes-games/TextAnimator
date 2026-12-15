extends Control

@onready var window: NinePatchRect = $Window
@onready var code_edit: CodeEdit = $CodeEdit
@onready var name_label: LineEdit = $NameLabel

var window_pos: Vector2
var window_size: Vector2
var textVScroll: float

var TWEEN_DURATION = 1.0

var final_scroll_pos

func _ready() -> void:
	setTweenStartPos()

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("release"):
		code_edit.release_focus()
		name_label.release_focus()
		window.resize_dir = Vector2.ZERO
	
	if event.is_action_pressed("animation"):
		window.open_tween()
		code_edit.type_tween(true)
		name_label.type_tween(true)
	
	if event.is_action_pressed("close_anim"):
		window.close_tween()
		code_edit.type_tween(false)
		name_label.type_tween(false)
	
	if event.is_action_pressed("setStartPoint"):
		setTweenStartPos()
	
	if event.is_action_pressed("Tween"):
		var move_tween = get_tree().create_tween()
		move_tween.set_ease(Tween.EASE_OUT)
		move_tween.set_trans(Tween.TRANS_CUBIC)
		move_tween.set_parallel(true)
		
		var win_size = window.size
		var win_pos = window.position
		var vscroll = code_edit.scroll_vertical
		
		window.size = window_size
		window.position = window_pos
		code_edit.scroll_vertical = textVScroll
		
		move_tween.tween_property(window, "size", win_size, TWEEN_DURATION)
		move_tween.tween_property(window, "position", win_pos, TWEEN_DURATION)
		move_tween.tween_property(code_edit, "scroll_vertical", vscroll, TWEEN_DURATION)


func _process(delta: float) -> void:
	code_edit.size = window.size - Vector2(8, 20)
	code_edit.position = window.position + Vector2(4, 16)
	name_label.position = window.position - Vector2(4 - window.size.x + name_label.size.x, 1)

func setTweenStartPos():
	window_pos = window.position
	window_size = window.size
	textVScroll = code_edit.scroll_vertical

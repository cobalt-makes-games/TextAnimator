extends Control

@onready var window: NinePatchRect = $Window
@onready var code_edit: CodeEdit = $CodeEdit
@onready var name_label: LineEdit = $NameLabel
@onready var img: TextureRect = $Image
@onready var menu: Control = $Menu
@onready var screenshot_button: Button = $Menu/ScreenshotButton
@onready var screenshot_button_timer: Timer = $Menu/ButtonTimer
@onready var green_screen: ColorRect = $GreenScreen
@onready var green_screen_toggle: Button = $Menu/GreenScreenToggle

@onready var file_import: FileDialog = $FileDialog

var export_id = str(randi_range(10, 99)) + "-"
var export_num = 0

var green_screen_enabled = true

var window_pos: Vector2
var window_size: Vector2
var textVScroll: float

var TWEEN_DURATION = 1.0

var final_scroll_pos

func _ready() -> void:
	setTweenStartPos()
	menu.visible = false

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("release"):
		menu.visible = false
		code_edit.release_focus()
		name_label.release_focus()
		window.resize_dir = Vector2.ZERO
	
	if event.is_action_pressed("animation"):
		green_screen.visible = green_screen_enabled
		print("a")
		menu.visible = false
		window.open_tween(TWEEN_DURATION)
		code_edit.type_tween(true)
		name_label.type_tween(true)
		await get_tree().create_timer(25/16*TWEEN_DURATION).timeout
		green_screen.visible = false
		
	if event.is_action_pressed("close_anim"):
		green_screen.visible = green_screen_enabled
		menu.visible = false
		window.close_tween(TWEEN_DURATION)
		code_edit.type_tween(false)
		name_label.type_tween(false)
		await get_tree().create_timer(25/16*TWEEN_DURATION).timeout
		green_screen.visible = false
	
	if event.is_action_pressed("setStartPoint"):
		setTweenStartPos()
	
	if event.is_action_pressed("Menu"):
		if menu.visible:
			menu.visible = false
		else:
			menu.visible = true
			menu.position = get_global_mouse_position()
	
	if event.is_action_pressed("Tween"):
		green_screen.visible = green_screen_enabled
		menu.visible = false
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
		if code_edit.visible:
			move_tween.tween_property(code_edit, "size", win_size - Vector2(8, 20), TWEEN_DURATION)
			move_tween.tween_property(code_edit, "position", win_pos + Vector2(4, 16), TWEEN_DURATION)

		move_tween.tween_property(code_edit, "scroll_vertical", vscroll, TWEEN_DURATION)
		
		await move_tween.finished
		green_screen.visible = false

func _process(delta: float) -> void:
	code_edit.size = window.size - Vector2(8, 20)
	code_edit.position = window.position + Vector2(4, 16)
	img.size = code_edit.size
	img.position = code_edit.position
	name_label.position = window.position - Vector2(4 - window.size.x + name_label.size.x, 1)

func setTweenStartPos():
	window_pos = window.position
	window_size = window.size
	textVScroll = code_edit.scroll_vertical


func _on_image_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		file_import.popup_centered()

func on_file_imported(path: String) -> void:
	var new_img := Image.new()
	var error: Error = new_img.load(path)
	
	if error == OK:
		img.texture = ImageTexture.create_from_image(new_img)
	else:
		push_error("Failed to load image at: " + path)


func _on_tween_time_text_submitted(new_text: String) -> void:
	TWEEN_DURATION = float(new_text)


func _on_screenshot_button_pressed() -> void:
	green_screen.visible = false
	menu.visible = false
	await RenderingServer.frame_post_draw
	
	var image_ss: Image = get_viewport().get_texture().get_image()
	
	var desktop_dir: String = OS.get_system_dir(OS.SYSTEM_DIR_DESKTOP)
	var file_path: String = desktop_dir.path_join("TextAnimator Project Export " + export_id + str(export_num) + ".png")
	
	var err: Error = image_ss.save_png(file_path)
	if err == OK:
		menu.visible = true
		screenshot_button.text = "Screenshot Saved"
		screenshot_button_timer.start()
		export_num += 1
	else:
		menu.visible = true
		screenshot_button.text = "Screenshot Failed"
		screenshot_button_timer.start()


func _on_green_screen_toggle_pressed() -> void:
	green_screen_enabled = not green_screen_enabled
	if green_screen_enabled:
		green_screen_toggle.text = "Green Screen Enabled"
	else:
		green_screen_toggle.text = "Green Screen Disabled"

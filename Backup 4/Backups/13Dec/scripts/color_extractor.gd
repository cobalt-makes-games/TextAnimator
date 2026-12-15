@tool
extends CodeEdit

func _ready() -> void:
	_run()
	syntax_highlighter = GDScriptSyntaxHighlighter.new()

func _run() -> void:
	var settings := EditorInterface.get_editor_settings()
	var hl = CodeHighlighter.new()
	
	hl.number_color = settings.get_setting("text_editor/theme/highlighting/number_color")
	hl.symbol_color = settings.get_setting("text_editor/theme/highlighting/symbol_color")
	hl.function_color = settings.get_setting("text_editor/theme/highlighting/function_color")
	hl.member_variable_color = settings.get_setting("text_editor/theme/highlighting/member_variable_color")
	
	var string_color: Color = settings.get_setting("text_editor/theme/highlighting/string_color")
	var comment_color: Color = settings.get_setting("text_editor/theme/highlighting/comment_color")
	hl.add_color_region("'", "'", string_color)
	hl.add_color_region('"', '"', string_color)
	hl.add_color_region("#", "", comment_color, true)
	
	var control_color: Color = settings.get_setting("text_editor/theme/highlighting/control_flow_keyword_color")
	for keyword in ["if", "elif", "else", "for", "while", "match", "break", "continue", "pass", "return", "await"]:
		hl.add_keyword_color(keyword, control_color)
	
	var keyword_color: Color = settings.get_setting("text_editor/theme/highlighting/keyword_color")
	for keyword in ["func", "var", "const", "enum", "class", "class_name", "extends", "signal", "static", "onready", "export", "true", "false", "null", "self", "and", "or", "not", "in", "is"]:
		hl.add_keyword_color(keyword, keyword_color)
		
	var base_type_color: Color = settings.get_setting("text_editor/theme/highlighting/base_type_color")
	for keyword in ["int", "float", "bool", "String", "Vector2", "Vector2i", "Vector3", "Vector3i", "Color", "Array", "Dictionary", "Node", "void"]:
		hl.add_keyword_color(keyword, base_type_color)
		
	var engine_type_color: Color = settings.get_setting("text_editor/theme/highlighting/engine_type_color")
	for keyword in ClassDB.get_class_list():
		hl.add_keyword_color(keyword, engine_type_color)
	
	ResourceSaver.save(hl, "res://gdscript_colors.tres")

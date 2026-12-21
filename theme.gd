extends Node

class_name ThemeManager

static func apply(dark: bool, bg: ColorRect, editors: Array, list: ItemList, input: LineEdit) -> void:
	var bg_color := Color("#181818") if dark else Color("#cbd5e1")
	var panel_color := Color("#262626") if dark else Color("#ffffff")
	var font_color := Color("#ffffff") if dark else Color("#111827")
	
	bg.color = bg_color
	
	var style := StyleBoxFlat.new()
	style.bg_color = panel_color
	style.set_content_margin_all(8)
	
	for editor in editors:
		for state in ["normal", "read_only", "focus"]:
			editor.add_theme_stylebox_override(state, style)
		for color_type in ["font_color", "font_readonly_color", "caret_color"]:
			editor.add_theme_color_override(color_type, font_color)
	
	list.add_theme_stylebox_override("panel", style)
	list.add_theme_color_override("font_color", font_color)
	list.add_theme_color_override("font_hovered_color", font_color)
	list.add_theme_color_override("font_selected_color", font_color)
	list.add_theme_color_override("font_hovered_selected_color", font_color)
	
	for state in ["normal", "read_only"]:
		input.add_theme_stylebox_override(state, style)
	input.add_theme_color_override("font_color", font_color)
	input.add_theme_color_override("font_uneditable_color", font_color)
	var placeholder_col := Color("#9ca3af") if dark else Color("#6b7280")
	input.add_theme_color_override("font_placeholder_color", placeholder_col)

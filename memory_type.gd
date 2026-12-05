extends Node

class_name MemoryTape

const Visible_cells := 40

static func init(container: HBoxContainer) -> Array[PanelContainer]:
	var cells: Array[PanelContainer] = []
	for i in range(Visible_cells):
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(54, 48)
		
		var vbox := VBoxContainer.new()
		vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		
		var idx_label := Label.new()
		idx_label.name = "IdxLabel"
		idx_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		idx_label.add_theme_font_size_override("font_size", 11)
		idx_label.text = "[%d]" % i
		
		var val_label := Label.new()
		val_label.name = "ValLabel"
		val_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		val_label.add_theme_font_size_override("font_size", 15)
		val_label.text = "0"
		
		vbox.add_child(idx_label)
		vbox.add_child(val_label)
		panel.add_child(vbox)
		container.add_child(panel)
		cells.append(panel)
	return cells
	
static func update(cells: Array[PanelContainer], memory: PackedByteArray, ptr: int, dark: bool) -> void:
	var normal_bg := Color("#262626") if dark else Color("#ffffff")
	var active_bg := Color("#2563eb")
	var normal_text := Color("#ffffff") if dark else Color("#111827")
	var idx_color := Color("#9ca3af") if dark else Color("#6b7280")
	
	# Создаём два стиля один раз ДО цикла
	var normal_style := StyleBoxFlat.new()
	normal_style.bg_color = normal_bg
	normal_style.set_corner_radius_all(4)
	
	var active_style := StyleBoxFlat.new()
	active_style.bg_color = active_bg
	active_style.set_corner_radius_all(4)
	
	for i in range(cells.size()):
		var panel := cells[i]
		var val_label: Label = panel.get_child(0).get_node("ValLabel")
		var idx_label: Label = panel.get_child(0).get_node("IdxLabel")
		val_label.text = str(memory[i])
		
		# Внутри цикла просто выбираем готовый стиль
		panel.add_theme_stylebox_override("panel", active_style if i == ptr else normal_style)
		
		val_label.add_theme_color_override("font_color", Color.WHITE if i == ptr else normal_text)
		idx_label.add_theme_color_override("font_color", Color.WHITE if i == ptr else idx_color)
		

extends RefCounted

class_name FileManager

var open_dialog: FileDialog
var save_dialog: FileDialog

signal file_loaded(content: String)
signal file_saved(path: String)

func _init(parent: Control) -> void:
	open_dialog = _create_dialog(FileDialog.FILE_MODE_OPEN_FILE, "Открыть файл Brainfuck")
	open_dialog.file_selected.connect(_on_open_selected)
	parent.add_child(open_dialog)
	
	save_dialog = _create_dialog(FileDialog.FILE_MODE_SAVE_FILE, "Сохранить код Brainfuck")
	save_dialog.file_selected.connect(_on_save_selected)
	parent.add_child(save_dialog)

func _create_dialog(mode: FileDialog.FileMode, title_text: String) -> FileDialog:
	var dialog := FileDialog.new()
	dialog.file_mode = mode
	dialog.access = FileDialog.ACCESS_FILESYSTEM
	dialog.use_native_dialog = true
	dialog.title = title_text
	dialog.filters = PackedStringArray(["*.bf ; Brainfuck Files", "*.txt ; Text Files"])
	return dialog

func show_open() -> void:
	open_dialog.popup_centered()

func show_save() -> void:
	save_dialog.popup_centered()

func _on_open_selected(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file != null:
		var clean_text := file.get_as_text().replace("\r\n", "\n").replace("\r", "\n")
		file_loaded.emit(clean_text)

func _on_save_selected(path: String) -> void:
	file_saved.emit(path)

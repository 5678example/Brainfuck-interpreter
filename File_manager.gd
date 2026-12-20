extends RefCounted

class_name FileManager

var open_dialog: FileDialog
var save_dialog: FileDialog
var _pending_save_text: String = ""

signal file_loaded(content: String)
signal file_error(message: String)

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

func show_save(text_to_save: String) -> void:
	_pending_save_text = text_to_save
	save_dialog.popup_centered()

func _on_open_selected(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.READ)
	if file == null:
		file_error.emit("Не удалось открыть файл: " + error_string(FileAccess.get_open_error()))
		return
	var clean_text := file.get_as_text().replace("\r\n", "\n").replace("\r", "\n")
	file_loaded.emit(clean_text)

func _on_save_selected(path: String) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	if file == null:
		file_error.emit("Не удалось сохранить файл: " + error_string(FileAccess.get_open_error()))
		return
	file.store_string(_pending_save_text)

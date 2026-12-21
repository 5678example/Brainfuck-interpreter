extends Control

const MOON_ICON = preload("uid://45giysqvgqfs")
const SUN_ICON = preload("uid://ctsev7plrvngx")
const RUN_STEPS_PER_FRAME := 5000

var vm := BrainfuckVM.new()
var file_manager: FileManager
var memory_cells: Array[PanelContainer]

var is_running_instant: bool = false
var is_auto_stepping: bool = false
var is_dark_theme: bool = true

# верхняя панель
@onready var open_btn: Button = $MarginContainer/VBoxContainer/TopBar/OpenBtn
@onready var save_btn: Button = $MarginContainer/VBoxContainer/TopBar/SaveBtn
@onready var input_edit: LineEdit = $MarginContainer/VBoxContainer/TopBar/inputEdit
@onready var step_btn: Button = $MarginContainer/VBoxContainer/TopBar/Step
@onready var start_btn: Button = $MarginContainer/VBoxContainer/TopBar/Start
@onready var reset_btn: Button = $MarginContainer/VBoxContainer/TopBar/Reset
@onready var run_btn: Button = $MarginContainer/VBoxContainer/TopBar/Run
@onready var themebtn: TextureButton = $MarginContainer/VBoxContainer/TopBar/Themebtn

# рабочая зона
@onready var color_rect: ColorRect = $ColorRect
@onready var memory_container: HBoxContainer = $MarginContainer/VBoxContainer/ScrollContainer/MemoryCellsContainer
@onready var code_edit: CodeEdit = $MarginContainer/VBoxContainer/HSplitContainer/CodeEdit
@onready var loop_stack_list: ItemList = $MarginContainer/VBoxContainer/HSplitContainer/VBoxContainer/LoopStackList
@onready var output_text: TextEdit = $MarginContainer/VBoxContainer/HSplitContainer/VBoxContainer/OutputText
@onready var step_timer: Timer = $Timer


func _ready() -> void:
	get_window().min_size = Vector2i(850, 520)
	OS.low_processor_usage_mode = true
	input_edit.editable = false

	step_btn.pressed.connect(_on_step_pressed)
	start_btn.pressed.connect(_on_start_pressed)
	reset_btn.pressed.connect(_on_reset_pressed)
	run_btn.pressed.connect(_on_run_pressed)
	step_timer.timeout.connect(_on_step_timer_timeout)

	input_edit.text_submitted.connect(_on_input_submitted)
	themebtn.pressed.connect(_on_theme_pressed)
	memory_cells = MemoryTape.init(memory_container)

	file_manager = FileManager.new(self)
	open_btn.pressed.connect(file_manager.show_open)
	save_btn.pressed.connect(func(): file_manager.show_save(code_edit.text))
	file_manager.file_loaded.connect(_on_file_loaded)
	file_manager.file_error.connect(_on_file_error)

	_update_theme()
	update_ui()


func _process(_delta: float) -> void:
	if not is_running_instant or vm.waiting_for_input:
		return
	var executed: int = 0
	while executed < RUN_STEPS_PER_FRAME:
		if not vm.step():
			if not vm.waiting_for_input:
				is_running_instant = false
			break
		executed += 1
	_finish_vm_if_needed()
	update_ui()


# управление vm
func _prepare_vm_if_needed() -> void:
	if vm.code == "":
		vm.code = code_edit.text.replace("\r\n", "\n").replace("\r", "\n")
		vm.reset()
		code_edit.editable = false
		input_edit.editable = false
		


func _finish_vm_if_needed() -> void:
	var is_finished: bool = (vm.code != "" and vm.pc >= vm.code.length()) or vm.error != ""
	if is_finished:
		is_running_instant = false
		code_edit.editable = true
		vm.code = ""


func _on_step_pressed() -> void:
	is_running_instant = false
	is_auto_stepping = false
	_prepare_vm_if_needed()
	vm.step()
	_finish_vm_if_needed()
	update_ui()


func _on_start_pressed() -> void:
	if step_timer.is_stopped():
		_prepare_vm_if_needed()
		is_running_instant = false
		is_auto_stepping = true
		step_timer.start()
		start_btn.text = "Stop"
		step_btn.disabled = true
	else:
		_stop_auto_step()


func _on_step_timer_timeout() -> void:
	if not vm.step():
		if vm.waiting_for_input:
			step_timer.stop()
		else:
			_stop_auto_step()
	_finish_vm_if_needed()
	update_ui()


func _stop_auto_step() -> void:
	is_auto_stepping = false
	step_timer.stop()
	start_btn.text = "Start"
	step_btn.disabled = false


func _on_run_pressed() -> void:
	_stop_auto_step()
	_prepare_vm_if_needed()
	is_running_instant = true


func _on_reset_pressed() -> void:
	_stop_auto_step()
	is_running_instant = false
	vm.code = ""
	vm.reset()
	code_edit.editable = true
	input_edit.editable = false
	input_edit.clear()
	update_ui()


# ввод
func _on_input_submitted(new_text: String) -> void:
	if not vm.waiting_for_input or new_text.is_empty():
		return

	vm.input += new_text
	vm.waiting_for_input = false
	input_edit.clear()
	input_edit.editable = false

	if is_running_instant:
		return
	elif is_auto_stepping:
		step_timer.start()
		start_btn.text = "Stop"
		step_btn.disabled = true
	else:
		vm.step()
		_finish_vm_if_needed()
		update_ui()


# интерфейс и тема
func update_ui() -> void:
	output_text.text = vm.output
	if vm.error != "":
		output_text.text += "\n[Ошибка]: " + vm.error

	loop_stack_list.clear()
	for loop_pc in vm.loop_stack:
		loop_stack_list.add_item("Цикл на позиции: " + str(loop_pc))

	if vm.waiting_for_input:
		if not input_edit.editable:
			input_edit.editable = true
			input_edit.placeholder_text = "Ожидание ввода... Введите символ и нажмите Enter"
			input_edit.grab_focus()
	else:
		input_edit.editable = false
		input_edit.placeholder_text = ""

	MemoryTape.update(memory_cells, vm.memory, vm.ptr, is_dark_theme)
	CodeHighlighte.highlight_pc(code_edit, vm.code, vm.pc)


func _on_theme_pressed() -> void:
	is_dark_theme = not is_dark_theme
	_update_theme()


func _update_theme() -> void:
	themebtn.texture_normal = SUN_ICON if is_dark_theme else MOON_ICON
	ThemeManager.apply(is_dark_theme, color_rect, [code_edit, output_text], loop_stack_list, input_edit)
	MemoryTape.update(memory_cells, vm.memory, vm.ptr, is_dark_theme)


# файлы
func _on_file_loaded(content: String) -> void:
	_on_reset_pressed()
	code_edit.text = content


func _on_file_error(message: String) -> void:
	output_text.text = "[Ошибка файла]: " + message

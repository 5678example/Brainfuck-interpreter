extends RefCounted
class_name BrainfuckVM

var memory := PackedByteArray()
var ptr: int = 0
var code: String = ""
var pc: int = 0
var output: String = ""
var loop_stack: Array[int] = []
var input: String = ""
var input_ptr: int = 0
var waiting_for_input: bool = false

var steps_count: int = 0
var max_steps: int = 300000

var error: String = ""


func _init() -> void:
	memory.resize(30000)
	reset()


func reset() -> void:
	memory.fill(0)
	ptr = 0
	pc = 0
	input_ptr = 0
	output = ""
	steps_count = 0
	error = ""
	waiting_for_input = false
	input = ""
	loop_stack.clear()
	_validate_brackets()


func step() -> bool:
	if error != "" or waiting_for_input or pc >= code.length():
		return false
	if steps_count >= max_steps:
		error = "Превышен лимит шагов (" + str(max_steps) + ")"
		return false

	match code[pc]:
		">":
			ptr = (ptr + 1) % memory.size()
		"<":
			ptr = (ptr - 1 + memory.size()) % memory.size()
		"+":
			memory[ptr] += 1
		"-":
			memory[ptr] -= 1
		".":
			output += char(memory[ptr])
		",":
			if input_ptr >= input.length():
				waiting_for_input = true
				return false
			var code_point: int = input.unicode_at(input_ptr)
			if code_point < 0 or code_point > 255:
				error = "Недопустимый символ ввода (код %d вне диапазона 0–255)" % code_point
				return false
			waiting_for_input = false
			memory[ptr] = code_point
			input_ptr += 1
		"[":
			if memory[ptr] == 0:
				var depth: int = 1
				while depth > 0 and pc + 1 < code.length():
					pc += 1
					if code[pc] == "[":
						depth += 1
					elif code[pc] == "]":
						depth -= 1
			else:
				loop_stack.append(pc)
		"]":
			if not loop_stack.is_empty():
				if memory[ptr] != 0:
					pc = loop_stack.back()
				else:
					loop_stack.pop_back()

	steps_count += 1
	pc += 1
	return true


func run() -> void:
	while step():
		pass


func _validate_brackets() -> bool:
	var stack: Array[int] = []
	for i in range(code.length()):
		if code[i] == "[":
			stack.append(i)
		elif code[i] == "]":
			if stack.is_empty():
				error = "Лишняя закрывающая скобка ']' на позиции: " + str(i)
				return false
			stack.pop_back()

	if not stack.is_empty():
		error = "Незакрытая скобка '[' на позиции: " + str(stack.back())
		return false

	return true

extends Node

class_name CodeHighlighte

static func highlight_pc(editor: CodeEdit, code: String, pc: int) -> void:
	if code.is_empty() or pc < 0 or pc >= code.length():
		editor.deselect()
		return
	var line := 0
	var col := 0
	for i in range(pc):
		if code[i] == "\n":
			line += 1
			col = 0
		else:
			col += 1
			
	editor.select(line, col, line, col + 1)
	editor.set_caret_line(line)
	editor.set_caret_column(col + 1)

@tool
class_name PuzzleResource
extends Resource

@export var WIDTH := 0
@export var HEIGHT := 0
@export var PUZZLE_ID := 0
@export var data: Array[Array]
@export_tool_button("Edit Puzzle", "Edit") var edit_puzzle_action = func(): on_edit_puzzle()

var editor_scene := preload("res://addons/puzzleeditor/puzzleeditor_editor.tscn")

var window: Window

func on_edit_puzzle():
	if data == null or len(data) < 1:
		data = []
		for x in range(WIDTH):
			var row := []
			for y in range(HEIGHT):
				row.append(false)
			data.append(row)
	
	var editor := editor_scene.instantiate() as PuzzleEditor_Editor
	editor.WIDTH = WIDTH
	editor.HEIGHT = HEIGHT
	editor.data = data
	
	window = Window.new()
	window.title = "Puzzle Editor"
	window.close_requested.connect(on_window_close_requested)
	window.add_child(editor)
	
	EditorInterface.popup_dialog(window, Rect2i(50, 50, WIDTH * 51, HEIGHT * 51))

func on_window_close_requested() -> void:
	#ResourceSaver.save(self, self.resource_path)
	window.queue_free()


func get_puzzle_identifier_string() -> String:
	return "%02d" % PUZZLE_ID

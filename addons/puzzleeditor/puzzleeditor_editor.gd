@tool
class_name PuzzleEditor_Editor
extends Control

var tile_button_scene := preload("res://addons/puzzleeditor/tile_button.tscn")

@export var WIDTH := 0
@export var HEIGHT := 0
@export var data: Array[Array]

func _ready() -> void:
	for x in range(WIDTH):
		for y in range(HEIGHT):
			var value := data[x][y] as bool
			var button := tile_button_scene.instantiate() as TileButton
			button.value = value
			button.x = x
			button.y = y
			button.position = Vector2(x * 51, y * 51)
			button.tile_toggled.connect(on_tile_toggled)
			add_child(button)


func on_tile_toggled(x: int, y: int, value: bool) -> void:
	data[x][y] = value

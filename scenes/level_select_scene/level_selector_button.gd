class_name LevelSelectorButton
extends VBoxContainer

signal level_selected(puzzle: PuzzleResource)

@export var puzzle: PuzzleResource

@onready var id_label := $IdLabel as Label
@onready var dimensions_label := $DimensionsLabel as Label

func _ready() -> void:
	id_label.text = "P%s" % puzzle.get_puzzle_identifier_string()
	dimensions_label.text = "%dx%d" % [puzzle.WIDTH, puzzle.HEIGHT]


func _on_edit_icon_button_pressed() -> void:
	level_selected.emit(puzzle)

extends Control

var solve_puzzle_scene := preload("res://scenes/solve_puzzle_scene/solve_puzzle_scene.tscn")

@onready var level_grid := %LevelGrid as HFlowContainer

func _ready() -> void:
	var children := level_grid.get_children()
	for child in children:
		var level := child as LevelSelectorButton
		level.level_selected.connect(_on_level_selected)
		


func _on_level_selected(puzzle: PuzzleResource) -> void:
	# Change scenes
	GameManager.current_puzzle = puzzle
	get_tree().change_scene_to_packed(solve_puzzle_scene)

class_name SolvePuzzleScene
extends CanvasLayer

var _puzzle: PuzzleResource

var _puzzle_processor: PicrossProcessor.Implementation
var _puzzle_dimensions: Vector2
var _puzzle_column_hint_layouts:   Array[PicrossProcessor.SeriesHintLayout] = []
var _puzzle_row_hint_layouts:      Array[PicrossProcessor.SeriesHintLayout] = []
var _puzzle_player_working_canvas: Array[PicrossProcessor.PuzzleSeries] = []

var _puzzle_tile_scene := preload("res://scenes/solve_puzzle_scene/puzzle_tile.tscn")
var _puzzle_tile_node_grid := {} as Dictionary[Vector2, PuzzleTile]

var _time_elapsed := 0.0
var _sw_update_timer := 0.0
const _SW_UPDATE_INTERVAL = 0.1

@onready var puzzle_area := $PuzzleArea as ColorRect
@onready var level_complete := $LevelCompleteLabel as Label
@onready var puzzle_identifier := $MarginContainer/VBoxContainer/PuzzleIdentifier as Label
@onready var timer_label := $MarginContainer/VBoxContainer/Timer as Label

func _ready() -> void:
	_puzzle = GameManager.current_puzzle
	
	_init_ui()
	_init_processor()
	_init_puzzle_dimensions()
	_init_hint_layouts()
	_init_puzzle_tiles()
	
	_puzzle_processor.puzzle_start_logic()


func _init_ui() -> void:
	puzzle_identifier.text = "P%s" % _puzzle.get_puzzle_identifier_string()


func _init_processor() -> void:
	_puzzle_processor = PicrossProcessor.Implementation.new(_puzzle)
	_puzzle_processor.puzzle_completed.connect(
		func():
			level_complete.visible = true
	)
	_puzzle_processor.tile_state_updated.connect(
		func(x, y, state):
			var tile := _puzzle_tile_node_grid[Vector2(x, y)]
			tile.change_state(state)
	)


func _init_puzzle_dimensions() -> void:
	_puzzle_dimensions = Vector2(_puzzle.WIDTH, _puzzle.HEIGHT)


func _init_hint_layouts() -> void:
	# Generate series hint layouts for rows and columns
	for x in range(_puzzle_dimensions.x):
		var series := col_id_to_series_array(x)
		_puzzle_column_hint_layouts.append(build_series_hint_layout(series))
	for y in range(_puzzle_dimensions.y):
		var series := row_id_to_series_array(y)
		_puzzle_row_hint_layouts.append(build_series_hint_layout(series))
	
	# Create labels
	var x_gap = puzzle_area.size.x / _puzzle_dimensions.x
	for x in range(_puzzle_dimensions.x):
		var hint_layout := _puzzle_column_hint_layouts[x].layout
		var label_str := "\n".join(hint_layout)
		var label := Label.new()
		label.text = label_str
		label.ready.connect(
			func():
				var x_pos = puzzle_area.position.x
				x_pos += x_gap * x
				x_pos += x_gap / 2 - label.size.x / 2
				
				var y_pos = puzzle_area.position.y
				y_pos -= label.size.y
				y_pos -= 15
				
				label.position = Vector2(x_pos, y_pos)
		)
		add_child(label)
	
	var y_gap := puzzle_area.size.y / _puzzle_dimensions.y
	for y in range(_puzzle_dimensions.y):
		var hint_layout := _puzzle_row_hint_layouts[y].layout
		var label_str := "  ".join(hint_layout)
		var label := Label.new()
		label.text = label_str
		label.ready.connect(
			func():
				var x_pos = puzzle_area.position.x
				x_pos -= label.size.x
				x_pos -= 15
				
				var y_pos = puzzle_area.position.y
				y_pos += y_gap * y
				y_pos += y_gap / 2 - label.size.y / 2
				
				label.position = Vector2(x_pos, y_pos)
		)
		add_child(label)


func _init_puzzle_tiles() -> void:
	var x_gap := puzzle_area.size.x / _puzzle_dimensions.x
	var y_gap := puzzle_area.size.y / _puzzle_dimensions.y
					
	for x in range(_puzzle_dimensions.x):
		for y in range(_puzzle_dimensions.y):
			var puzzle_tile := _puzzle_tile_scene.instantiate() as PuzzleTile
			
			puzzle_tile.x_coord = x
			puzzle_tile.y_coord = y
			
			puzzle_tile.size = Vector2(x_gap - 4, y_gap - 4)
			puzzle_tile.ready.connect(
				func():
					var x_pos := puzzle_area.position.x
					var y_pos := puzzle_area.position.y
					
					x_pos += 2 + x * x_gap
					y_pos += 2 + y * y_gap
					
					puzzle_tile.position = Vector2(x_pos, y_pos)
			)
			
			puzzle_tile.fill_input.connect(
				func(_x: int, _y: int) -> void:
					_puzzle_processor.on_tile_fill_input(x, y)
			)
			puzzle_tile.cross_input.connect(
				func(_x: int, _y: int) -> void:
					_puzzle_processor.on_tile_cross_input(x, y)
			)
			_puzzle_tile_node_grid[Vector2(x, y)] = puzzle_tile
			add_child(puzzle_tile)
	
	for x in range(_puzzle_dimensions.x):
		var column := PicrossProcessor.PuzzleSeries.new()
		for y in range(_puzzle_dimensions.y):
			column.tiles.append(PuzzleTile.TileState.UNFILLED)
		_puzzle_player_working_canvas.append(column)


func _is_level_complete() -> bool:
	for x in range(_puzzle_dimensions.x):
		for y in range(_puzzle_dimensions.y):
			var is_player_tile_filled := _puzzle_player_working_canvas[x].tiles[y] == PuzzleTile.TileState.FILLED
			var is_puzzle_tile_filled := _puzzle.data[x][y] as bool
			
			if (is_player_tile_filled != is_puzzle_tile_filled):
				return false
	
	return true

func _process(delta: float) -> void:
	_time_elapsed += delta
	_sw_update_timer += delta
	if _sw_update_timer >= _SW_UPDATE_INTERVAL:
		_sw_update_timer = 0.0
		_update_sw_ui()


func _update_sw_ui() -> void:
	var remaining_seconds := floor(_time_elapsed) as int
	# Using remaining_seconds := 20
	# First get hours
	var hours := remaining_seconds / 3600 # 20 / 3600 = 0
	remaining_seconds -= hours * 3600 # 20 - 0
	var minutes := remaining_seconds / 60 # 20 / 60 = 0
	remaining_seconds -= minutes * 60
	var seconds := remaining_seconds
	timer_label.text = "%02d:%02d:%02d" % [hours, minutes, seconds]


func row_id_to_series_array(row_id: int) -> Array[int]:
	var series := [] as Array[int]
	for x in range(_puzzle_dimensions.x):
		series.append(1 if _puzzle.data[x][row_id] == true else 0)
	return series


func col_id_to_series_array(col_id: int) -> Array[int]:
	var ut_array := _puzzle.data[col_id]
	var wt_array: Array[int]
	wt_array.assign(ut_array)
	return wt_array


func build_series_hint_layout(series: Array[int]) -> PicrossProcessor.SeriesHintLayout:
	var layout := [] as Array[int]
	var running_count := 0
	
	for i in range(len(series)):
		if series[i] == 1:
			running_count += 1
		else:
			if running_count > 0:
				layout.append(running_count)
			running_count = 0
	
	if running_count > 0:
		layout.append(running_count)
	if layout.is_empty():
		return PicrossProcessor.SeriesHintLayout.new([0])
	return PicrossProcessor.SeriesHintLayout.new(layout)

class_name PicrossProcessor
extends Node

class Implementation:
	signal puzzle_completed
	signal tile_state_updated(x: int, y: int, state: PuzzleTile.TileState)
	
	# TODO: Make these configurable
	var _cfg_auto_cross := true
	
	var _puzzle: PuzzleResource
	var _dimensions: Vector2
	var _solution_col_x_row: Array[PuzzleSeries]
	var _col_x_row: Array[PuzzleSeries]
	
	func _init(p_puzzle: PuzzleResource) -> void:
		self._puzzle = p_puzzle
		self._dimensions = Vector2(_puzzle.WIDTH, _puzzle.HEIGHT)
		_init_data()
	
	func _init_data() -> void:
		_col_x_row = []
		_solution_col_x_row = []
		for x in range(_dimensions.x):
			var sol_col := PuzzleSeries.new()
			var col := PuzzleSeries.new()
			for y in range(_dimensions.y):
				var is_filled := _puzzle.data[x][y] as bool
				sol_col.tiles.append(PuzzleTile.TileState.FILLED if is_filled else PuzzleTile.TileState.UNFILLED)
				col.tiles.append(PuzzleTile.TileState.UNFILLED)
			_solution_col_x_row.append(sol_col)
			_col_x_row.append(col)
	
	
	func on_tile_fill_input(x: int, y: int) -> void:
		var tile_state := _col_x_row[x].tiles[y]
		if tile_state == PuzzleTile.TileState.CROSSED:
			return
		
		var new_state := PuzzleTile.TileState.FILLED if tile_state == PuzzleTile.TileState.UNFILLED else PuzzleTile.TileState.UNFILLED
		_on_tile_state_changed(x, y, new_state)
	
	
	func on_tile_cross_input(x: int, y: int) -> void:
		var tile_state := _col_x_row[x].tiles[y]
		if tile_state == PuzzleTile.TileState.FILLED:
			return
		
		var new_state := PuzzleTile.TileState.CROSSED if tile_state == PuzzleTile.TileState.UNFILLED else PuzzleTile.TileState.UNFILLED
		_on_tile_state_changed(x, y, new_state)
	
	
	func _on_tile_state_changed(x: int, y: int, state: PuzzleTile.TileState) -> void:
		print("Tile State Changed: [%d,%d] = %s" % [x, y, state])
		_col_x_row[x].tiles[y] = state
		tile_state_updated.emit(x, y, state)
		_check_for_auto_crossing(x, y)
		_check_for_completion()
	
	
	func _check_for_auto_crossing(x: int, y: int) -> void:
		if !_cfg_auto_cross:
			return
		
		# First check row
		var player_row := PuzzleSeries.new()
		var solution_row := PuzzleSeries.new()
		for x2 in range(_dimensions.x):
			player_row.tiles.append(_col_x_row[x2].tiles[y])
			solution_row.tiles.append(_solution_col_x_row[x2].tiles[y])
		
		print("ROW %d == %d?" % [player_row.get_filled_sum(), solution_row.get_filled_sum()])
		if player_row.get_filled_sum() == solution_row.get_filled_sum():
			for x2 in range(_dimensions.x):
				if player_row.tiles[x2] != PuzzleTile.TileState.FILLED:
					_col_x_row[x2].tiles[y] = PuzzleTile.TileState.CROSSED
					tile_state_updated.emit(x2, y, _col_x_row[x2].tiles[y])
		
		# Then check column
		var player_col := _col_x_row[x]
		var solution_col := _solution_col_x_row[x]
		
		print("COL %d == %d?" % [player_col.get_filled_sum(), solution_col.get_filled_sum()])
		if player_col.get_filled_sum() == solution_col.get_filled_sum():
			for y2 in range(_dimensions.y):
				if player_col.tiles[y2] != PuzzleTile.TileState.FILLED:
					_col_x_row[x].tiles[y2] = PuzzleTile.TileState.CROSSED
					tile_state_updated.emit(x, y2, _col_x_row[x].tiles[y2])
	
	func _check_for_completion() -> void:
		for x in range(_dimensions.x):
			for y in range(_dimensions.y):
				var player_tile := _col_x_row[x].tiles[y]
				var solution_tile := _solution_col_x_row[x].tiles[y]
				
				if solution_tile == PuzzleTile.TileState.FILLED && player_tile != solution_tile:
					return
				elif solution_tile == PuzzleTile.TileState.UNFILLED && player_tile == PuzzleTile.TileState.FILLED:
					return
		
		puzzle_completed.emit()
	
	
	func puzzle_start_logic() -> void:
		# If there are any rows/columns that are completely empty, auto-cross them
		for x in range(_dimensions.x):
			_check_for_auto_crossing(x, 0)
		for y in range(_dimensions.y):
			_check_for_auto_crossing(0, y)


class PuzzleSeries:
	var tiles: Array[PuzzleTile.TileState] = []
	
	func get_filled_sum() -> int:
		return len(tiles.filter(func(x): return x == PuzzleTile.TileState.FILLED))


# "Series" refers to either a column or row
# SeriesHintLayout: the set of numbers displayed to user as a hint on what each row/column contains (e.g. 3 3 2 1 3)
class SeriesHintLayout:
	var layout: Array[int] = []
	
	func _init(p_layout: Array[int]) -> void:
		self.layout = p_layout

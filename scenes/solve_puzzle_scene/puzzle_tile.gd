class_name PuzzleTile
extends Control

signal fill_input(x: int, y: int)
signal cross_input(x: int, y: int)

enum TileState {
	UNFILLED,
	FILLED,
	CROSSED
}

@export var x_coord: int
@export var y_coord: int
@export var state: TileState = TileState.UNFILLED

@onready var texture_button := $TextureButton as TextureButton

func _ready() -> void:
	pass


func _on_mouse_entered() -> void:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		fill_input.emit(x_coord, y_coord)
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		cross_input.emit(x_coord, y_coord)


func _on_mouse_exited() -> void:
	pass


func _on_gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.is_pressed():
		var mouseButtonEvent := event as InputEventMouseButton
		if mouseButtonEvent.button_index == MOUSE_BUTTON_LEFT:
			fill_input.emit(x_coord, y_coord)
		else:
			cross_input.emit(x_coord, y_coord)
		#if mouseButtonEvent.button_index == MOUSE_BUTTON_LEFT:
			#_filled_unfilled_toggle()
		#else:
			#_crossed_uncrossed_toggle()
		#_update_tile_texture()


func change_state(new_state: PuzzleTile.TileState) -> void:
	state = new_state
	_update_tile_texture()


func _update_tile_texture() -> void:
	var atlas_texture := texture_button.texture_normal as AtlasTexture
	match state:
		TileState.UNFILLED:
			atlas_texture.region.position.x = 16
		TileState.FILLED:
			atlas_texture.region.position.x = 0
		TileState.CROSSED:
			atlas_texture.region.position.x = 32

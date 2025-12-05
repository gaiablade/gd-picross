@tool
class_name TileButton
extends TextureButton

signal tile_toggled(x: int, y: int, value: bool)

var x := 0
var y := 0
var value := false

func _enter_tree() -> void:
	_update_texture_region()
	pressed.connect(clicked)

func clicked():
	value = !value
	_update_texture_region()
	tile_toggled.emit(x, y, value)

func _update_texture_region() -> void:
	var texture := texture_normal as AtlasTexture
	var region := texture.region
	if value:
		texture.region.position.x = 0
	else:
		texture.region.position.x = 16

class_name Background
extends TextureRect

@export var _bg_white: Texture2D
@export var _bg_black: Texture2D

var _is_light: bool


func _unhandled_key_input(event: InputEvent) -> void:
	var key_event: = event as InputEventKey
	var key: Key = key_event.keycode

	if key_event.pressed == false:
		return

	if key_event.echo == true:
		return

	if key == KEY_L:
		_is_light = !_is_light
		if _is_light == true:
			texture  = _bg_white
		elif _is_light == false:
			texture  = _bg_black

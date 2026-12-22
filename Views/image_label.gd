class_name ImageLabel
extends Control

signal on_submitted(text: String)
signal on_copy_pressed(text: String)

var _copy_tween: Tween
var _copy_text: String
var _copy_text_old: String
var _copy_enabled: bool

@onready var _copy: = get_child(0) as ImageLabelCopy
@onready var _input: = get_child(1) as MyInput
@onready var _time: = get_child(2) as Label
@onready var _scale: = get_child(3) as Label


func _ready() -> void:
	_copy.mouse_entered.connect(_on_copy_hover)
	_copy.button_down.connect(_on_copy_pressed)
	_input.submitted.connect(_on_input_submitted)


func edit(text: String) -> void:
	_input.change_text(text)


func edit_time(time: float) -> void:
	_time.visible = true
	_time.text = str(time)


func hide_time() -> void:
	_time.visible = false


func edit_scale(scale: float) -> void:
	_scale.visible = true
	_scale.text = "x%s" % [scale]


func hide_scale() -> void:
	_scale.visible = false


func submit() -> void:
	on_submitted.emit(_input.text)


func get_text() -> String:
	return _input.text


func _on_input_submitted(text: String) -> void:
	on_submitted.emit(text)


func _on_copy_pressed() -> void:
	if _copy_enabled == false:
		return

	_copy_text_old = _input.text
	_copy_text = _copy_text_old.split("/")[-1]
	DisplayServer.clipboard_set(_copy_text)

	if _copy_tween:
		_copy_tween.kill()
	_copy_tween = create_tween()
	_copy_tween.tween_callback(func(): _input.text = "Copied!")
	_copy_tween.tween_interval(0.5)
	_copy_tween.tween_callback(func(): _input.text = _copy_text_old)

	on_copy_pressed.emit(_input.text)


func _on_copy_hover() -> void:
	_copy_enabled = true
	_copy.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	if _input.text.contains("items total") == true:
		_copy_enabled = false
		_copy.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN

	elif _input.text.contains("items selected") == true:
		_copy_enabled = false
		_copy.mouse_default_cursor_shape = Control.CURSOR_FORBIDDEN

class_name ImageSizes
extends Control

signal on_submitted(type: Type, count: int)

enum Type
{
	HFRAMES,
	WIDTHPX,
}

@export var _type: Type

@onready var _label: = get_child(0) as Label
@onready var _input: = get_child(1) as MyInput


func _ready() -> void:
	_input.submitted.connect(_on_input_submitted)

	if _type == Type.HFRAMES:
		_label.text = "hframes"

	elif _type == Type.WIDTHPX:
		_label.text = "width px"

	visible = false


func edit(count: int) -> void:
	visible = true

	if count == -1:
		_input.change_text("--")
	else:
		_input.change_text("%d" % count)


func my_hide() -> void:
	visible = false


func _on_input_submitted(text: String) -> void:
	if text.is_valid_float() == false:
		print("invalid float")
		return

	on_submitted.emit(_type, text.to_int())

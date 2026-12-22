class_name MyInterface
extends CanvasLayer

@onready var _base: = get_child(0) as Control


func _ready() -> void:
	scale = Vector2(0.5, 0.5)													# based on viewport

	_base.set_size.call_deferred(Vector2(1280.0, 720.0))						# multiple of viewport
	_base.mouse_filter = Control.MOUSE_FILTER_IGNORE

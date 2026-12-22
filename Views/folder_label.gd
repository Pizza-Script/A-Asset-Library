class_name FolderLabel
extends Label

signal on_click


func _ready() -> void:
	mouse_entered.connect(_on_mouse_entered)
	mouse_exited.connect(_on_mouse_exited)

	mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	mouse_filter = Control.MOUSE_FILTER_PASS


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: = event as InputEventMouseButton

		if mouse_event.pressed == false:
			return

		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			on_click.emit()


func _on_mouse_entered() -> void:
	modulate = "dcdcdc"


func _on_mouse_exited() -> void:
	modulate = "ffffff"

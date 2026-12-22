class_name MyCamera
extends Camera2D

signal on_move
signal on_zoom(zoom_value: Vector2)

enum Type {
	STATIC,
	INPUT,
	CHILD,
}

@export var _type: Type = Type.STATIC
@export var _start_centered: bool = true
@export var _start_position: Vector2 = Vector2(0.0, 0.0)

@export var _filter_enabled: bool = false
@export var _filter_index: int = 0

@export var _zoom_count: int = 2												# for zoom_out
@export var _zoom_start: int = 0												# start game zoomed in

@export var _zoom_to_mouse: bool = false
@export var _zoom_smooth: bool = false
@export var _zoom_smooth_time: float = 0.15

@export var _speed: int = 200

var _is_zoom_held: bool

var _world_size: Vector2 = MyCore.WORLD_SIZE									# different world size
var _world_half: Vector2 = _world_size * 0.5

var _position_min: Vector2
var _position_max: Vector2
var _position: Vector2
var _direction: Vector2

var _zoom_index: int
var _zoom_tween: Tween

@onready var _viewport: Viewport = get_viewport()


func _ready() -> void:
	if _start_centered == true:
		position = _world_half
	else:
		position = _start_position

	limit_left = 0
	limit_top = 0
	limit_right = int(_world_size.x)											# camera 'view' would stop at the limit
	limit_bottom = int(_world_size.y)											# camera position will still move past limit

	_zoom_index = _zoom_start													# export inspector value applied after init
	_zoom_camera()

	if _type != Type.INPUT:
		set_process(false)

	if _type == Type.CHILD:
		position = Vector2.ZERO


func _process(delta: float) -> void:
	_direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")	# 0.707107
	if _direction != Vector2.ZERO:
		position += _direction * _speed * delta
		position = position.clamp(_position_min, _position_max)
		on_move.emit()


func _unhandled_key_input(event: InputEvent) -> void:
	var key_event: = event as InputEventKey
	# var key: Key = key_event.keycode

	if key_event.pressed == false:
		return

	if _zoom_smooth == true && _zoom_tween.is_valid() == true:
		return

	"""
	if key == KEY_PLUS || key == KEY_KP_ADD || key == KEY_EQUAL:				# web - KEY_PLUS / window - KEY_KP_ADD
		if _zoom_index == _zoom_count:											# NOTE: web have no 'KEY_KP' for numpad keys
			return																# numpad 'KEY_KP_0' is treated as normal 'KEY_0'
		_zoom_index += 1
		_zoom_camera(1)

	elif key == KEY_MINUS || key == KEY_KP_SUBTRACT:
		if _zoom_index == 0:													# zoom out
			return
		_zoom_index -= 1
		_zoom_camera()
	"""


func _unhandled_input(event: InputEvent) -> void:
	if _zoom_smooth == true && _zoom_tween.is_valid() == true:
		return

	if event is InputEventMouseButton:
		var mouse_event: = event as InputEventMouseButton

		if mouse_event.pressed == true:
			if mouse_event.button_index == MOUSE_BUTTON_WHEEL_UP:					# zoom in
				if _zoom_index == _zoom_count:
					return
				_zoom_index += 1
				_zoom_camera(1)

			elif mouse_event.button_index == MOUSE_BUTTON_WHEEL_DOWN:				# zoom out
				if _zoom_index == 0:
					return
				_zoom_index -= 1
				_zoom_camera()

			if mouse_event.button_index == MOUSE_BUTTON_MIDDLE:
				_is_zoom_held = true
				Input.set_default_cursor_shape(Input.CursorShape.CURSOR_DRAG)

		elif mouse_event.pressed == false:
			if mouse_event.button_index == MOUSE_BUTTON_MIDDLE:
				_is_zoom_held = false
				Input.set_default_cursor_shape(Input.CursorShape.CURSOR_ARROW)

	elif event is InputEventMouseMotion:
		var mouse_event: = event as InputEventMouseMotion

		if _is_zoom_held == true && _zoom_index != 0:
			position += mouse_event.relative / zoom * -1.0


func _zoom_camera(zoom_sign: int = -1) -> void:
	var zoom_float: float = 2 ** _zoom_index
	var zoom_v2: Vector2 = Vector2(zoom_float, zoom_float)

	_position_min = _world_half / zoom_v2
	_position_max = _world_size - _position_min

	if _zoom_smooth == false:
		zoom = zoom_v2															# apply zoom
		if _type != Type.CHILD:													# apply limit
			if _zoom_to_mouse == true && zoom_sign == 1:
				position = get_global_mouse_position().clamp(_position_min, _position_max)
				_warp_mouse(_world_half)

		on_zoom.emit(zoom_v2)

	elif _zoom_smooth == true:
		if _zoom_tween:
			_zoom_tween.kill()
		_zoom_tween = create_tween()
		_zoom_tween.tween_callback(set_process.bind(false))						# disable controls (messes zoom position)

		if _type != Type.CHILD:
			if _zoom_to_mouse == true && zoom_sign == 1:						# zoom in
				_position = get_global_mouse_position().clamp(_position_min, _position_max)
				_zoom_tween.tween_callback(func(): position = _position)
				# _zoom_tween.tween_property(self, "position", _position, _zoom_smooth_time)

				# TODO: wrap on edge

				var _mouse_start: Vector2 = _viewport.get_mouse_position()			# move mouse to screen center
				_zoom_tween.parallel().tween_method(_warp_mouse, _mouse_start, _world_half, _zoom_smooth_time)

		_zoom_tween.parallel().tween_property(self, "zoom", zoom_v2, _zoom_smooth_time)
		_zoom_tween.tween_callback(set_process.bind(true))
		_zoom_tween.tween_callback(func(): on_zoom.emit(zoom_v2))

	_zoom_filter()


func _zoom_filter() -> void:
	if _filter_enabled == false:												# apply filter
		return

	if _zoom_index > _filter_index:												# zoom in 		(better pixel aesthetic)
		_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST

	elif _zoom_index <= _filter_index:											# zoom out 		(removes "pixel jitter")
		_viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_LINEAR


func _warp_mouse(target: Vector2) -> void:										# based on _viewport_size
	_viewport.warp_mouse(target)

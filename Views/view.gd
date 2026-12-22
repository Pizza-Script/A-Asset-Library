class_name View
extends Area2D

signal on_edit(index: int)
signal on_focus(index: int)
signal on_dragged

var index: int

var _is_looping: bool
var _is_autoplay: bool

var _is_collided: bool															# show border on collision
var _is_multi_hovered: bool														# show border when multi selecting
var _is_multi_dragged: bool														# start multi drag on all focused
var _is_light: bool																# change border if light enabled

var _border_type: int															# default | show | hide

var _is_hovered: bool
var _is_pressed: bool
var _is_dragged: bool
var _is_focused: bool
var _is_shifting: bool

var _world_size: Vector2
var _world_min: Vector2
var _world_max: Vector2

var _mouse_position: Vector2
var _start_position: Vector2

var _image_size: Vector2
var _full_size: Vector2
var _half_size: Vector2
var _area_rect: MyRect2
var _area_array: Array[View]
var _area_other: View

var _loop_size: Vector2
var _loop_spent: float
var _loop_timer: float
var _time: float
var _max_time: float = 3.0
var _is_loop_wait: bool
var _scale_index: int = 0
var _scale_value: float

@onready var _collider: = get_child(0) as CollisionShape2D
@onready var _sprite: = get_child(1) as Sprite2D


func setup(texture: Texture2D, hframes: float, time: float, _scale: int,
	border_type: int, is_autoplay: bool) -> void:
	visible = true
	_is_collided = false
	_area_array.clear()

	if is_connected("mouse_entered", _on_mouse_entered) == false:
		set_collision_layer_value(1, true)
		set_collision_mask_value(1, true)

		mouse_entered.connect(_on_mouse_entered)
		mouse_exited.connect(_on_mouse_exited)
		area_entered.connect(_on_area_entered)
		area_exited.connect(_on_area_exited)

		MyDraw.draw.connect(_on_draw)
		MyDraw.queue_redraw()

	_image_size = texture.get_size()
	_sprite.texture = texture

	if hframes == 0:
		hframes = 1

	_scale_index = _scale
	_scale_value = 2.0 ** _scale_index
	scale = Vector2(_scale_value, _scale_value)

	_border_type = border_type
	_is_autoplay = is_autoplay

	_time = time
	if time == 0.0:
		_time = 1.0

	if hframes != 1:
		_sprite.hframes = int(hframes)
		_start_loop()
		_loop_size = _image_size / Vector2(hframes, 1)
		_refresh_size(_loop_size)
	else:
		_loop_size = _image_size
		_sprite.hframes = 1
		_refresh_size(texture.get_size())


func _refresh_size(size: Vector2) -> void:
	_full_size = size
	_half_size = _full_size * 0.5 * scale
	_area_rect = MyRect2.new_pos(global_position, _full_size * scale)

	_world_size = MyCore.WORLD_SIZE
	_world_min = _half_size + Vector2(16.0, 32.0)								# for draw border
	_world_max = _world_size - _world_min + Vector2(0.0, 16.0)

	_collider.shape = RectangleShape2D.new()
	(_collider.shape as RectangleShape2D).size = _full_size - Vector2.ONE

	global_position = global_position.clamp(_world_min, _world_max)
	_area_rect.position = global_position - _half_size
	MyDraw.queue_redraw()


func _process(delta: float) -> void:
	_loop_spent -= delta
	if _loop_spent < 0.0:
		_loop_spent = _loop_timer

		if _is_loop_wait == true:
			_is_loop_wait = false
			return

		if _sprite.frame_coords.x < _sprite.hframes - 1:
			_sprite.frame_coords.x = _sprite.frame_coords.x + 1
		else:
			if _is_looping == true || _is_autoplay == true:
				_start_loop()
			elif _is_looping == false:
				_sprite.frame_coords.x = 0
				_loop_spent = _max_time - _time									# all loop at the same time
				_is_loop_wait = true

		MyDraw.queue_redraw()


func _on_draw() -> void:
	var rect_color: Color = "cccccc1a"

	if _is_light == true:
		rect_color = "3333331a"

	if _border_type == 2 && _is_hovered == false:								# always hide (can still hover)
		rect_color.a = 0.0

	elif _is_hovered == true || _is_collided == true \
	|| _is_multi_hovered == true || _border_type == 1:
		rect_color.a = 1.0

	if _is_focused == true:
		rect_color = Color.SEA_GREEN
		rect_color.a = 1.0

	MyDraw.rect(_area_rect.rect, rect_color)
	# MyDraw.text(position - Vector2(18.0, 0.0), "%5.2f" % _loop_spent, 8)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: = event as InputEventMouseButton
		if mouse_event.button_index == MOUSE_BUTTON_RIGHT:
			if mouse_event.pressed == false:
				unfocus()

		if mouse_event.button_index == MOUSE_BUTTON_LEFT:

			if mouse_event.pressed == true:
				if _sprite.hframes != 1:
					_start_loop()
					_is_looping = true

				if _is_hovered == true:
					_is_pressed = true
					_mouse_position = get_local_mouse_position()				# to maintain mouse position
					_start_position = global_position							# save global position
					top_level = true
					position = _start_position									# re-adjust position after top-level

					if _is_focused == false:									# when not shifting
						_is_focused = true										# single focus only
						on_focus.emit(index)
						get_viewport().set_input_as_handled()					# only focus one at a time

					elif _is_shifting == true:
						_is_focused = !_is_focused								# toggle when shifting
						if _is_focused == true:
							on_focus.emit(index)

			elif mouse_event.pressed == false:
				if _sprite.hframes != 1:
					_is_looping = false

				if _is_dragged == true:											# after dragging
					_is_dragged = false
					_is_pressed = false

					top_level = false 											# NOTE: only for top-level
					global_position = get_global_mouse_position() - _mouse_position * scale
					global_position = global_position.clamp(_world_min, _world_max)

					_area_rect.position = global_position - _half_size
					MyDraw.queue_redraw()

					on_edit.emit(index)											# save data

					if _is_multi_dragged == true:
						on_dragged.emit(false)

				elif _is_pressed == true:										# to detect clicks
					_is_pressed = false

					MyDraw.queue_redraw()

	elif event is InputEventMouseMotion:
		if _is_focused == false:
			return

		if _is_multi_dragged == true || _is_pressed == true:
			_is_dragged = true

			global_position = get_global_mouse_position() - _mouse_position * scale
			global_position = global_position.clamp(_world_min, _world_max)

			if _is_shifting == true:
				_snap_position()

			_area_rect.position = global_position - _half_size
			MyDraw.queue_redraw()

			if _is_multi_dragged == false:										# also move other focused
				on_dragged.emit(true)


func _unhandled_key_input(event: InputEvent) -> void:
	var key_event: = event as InputEventKey
	var key: Key = key_event.keycode

	if key == KEY_SHIFT:
		_is_shifting = key_event.pressed

	if key_event.pressed == false:
		return

	if key == KEY_A && key_event.ctrl_pressed:
		_is_focused = true
		MyDraw.queue_redraw()

	if key == KEY_L && key_event.echo == false:
		_is_light = !_is_light

	if _is_focused == false:													# NOTE: FOCUS ONLY
		return

	if key == KEY_LEFT:
		if _is_shifting == true:
			global_position.x -= 8.0
		else:
			global_position.x -= 1.0
		global_position = global_position.clamp(_world_min, _world_max)
		_area_rect.position = global_position - _half_size
		MyDraw.queue_redraw()
		on_edit.emit(index)														# save data

	elif key == KEY_RIGHT:
		if _is_shifting == true:
			global_position.x += 8.0
		else:
			global_position.x += 1.0
		global_position = global_position.clamp(_world_min, _world_max)
		_area_rect.position = global_position - _half_size
		MyDraw.queue_redraw()
		on_edit.emit(index)														# save data

	if key == KEY_UP:
		if _is_shifting == true:
			global_position.y -= 8.0
		else:
			global_position.y -= 1.0
		global_position = global_position.clamp(_world_min, _world_max)
		_area_rect.position = global_position - _half_size
		MyDraw.queue_redraw()
		on_edit.emit(index)														# save data

	elif key == KEY_DOWN:
		if _is_shifting == true:
			global_position.y += 8.0
		else:
			global_position.y += 1.0
		global_position = global_position.clamp(_world_min, _world_max)
		_area_rect.position = global_position - _half_size
		MyDraw.queue_redraw()
		on_edit.emit(index)														# save data

	if key == KEY_DELETE:
		_sprite.hframes += 1
		_loop_size = _image_size / Vector2(_sprite.hframes, _sprite.vframes)
		global_position.x -= (_full_size.x - _loop_size.x) / 2.0				# maintain left position
		_refresh_size(_loop_size)
		_edit_loop()

	elif key == KEY_INSERT:
		if _sprite.hframes > 1:
			_sprite.hframes -= 1
			_loop_size = _image_size / Vector2(_sprite.hframes, _sprite.vframes)
			global_position.x += ( _loop_size.x - _full_size.x) / 2.0
			_refresh_size(_loop_size)
			_edit_loop()

	if key_event.echo == true:													# NOTE: no echo
		return

	if key == KEY_KP_ADD:
		if _time < _max_time:
			_time += 0.25
			_start_loop()
			on_edit.emit(index)

	elif key == KEY_KP_SUBTRACT:
		if _time > 0.25:
			_time -= 0.25
			_start_loop()
			on_edit.emit(index)

	if key == KEY_HOME:
		if _scale_index == 2:
			return

		_scale_index += 1
		_scale_value = 2.0 ** _scale_index
		scale = Vector2(_scale_value, _scale_value)
		on_edit.emit(index)

		if _sprite.hframes != 1:
			_loop_size = _image_size / Vector2(_sprite.hframes, 1)
			_refresh_size(_loop_size)
		else:
			_refresh_size(_image_size)

	if key == KEY_END:
		if _scale_index == -2:
			return

		_scale_index -= 1
		_scale_value = 2.0 ** _scale_index
		scale = Vector2(_scale_value, _scale_value)
		on_edit.emit(index)

		if _sprite.hframes != 1:
			_loop_size = _image_size / Vector2(_sprite.hframes, 1)
			_refresh_size(_loop_size)
		else:
			_refresh_size(_image_size)


func _edit_loop() -> void:
	MyDraw.queue_redraw()
	on_edit.emit(index)
	_start_loop()


func _start_loop() -> void:
	_loop_timer = _time / _sprite.hframes
	_loop_spent = _loop_timer
	_sprite.frame_coords.x = 0


func _snap_position() -> void:
	var cell_size: Vector2 = Vector2(8.0, 8.0)

	var pos: Vector2 = global_position
	var coord: Vector2 = (pos / cell_size).round()								# global to coords
	var snap: Vector2 = coord * cell_size
	var diff: Vector2 = pos - snap

	if fposmod(_half_size.x, cell_size.x) != 0:
		if signf(diff.x) == -1.0:
			snap.x -= 4.0
		else:
			snap.x += 4.0

	if fposmod(_half_size.y, cell_size.y) != 0:
		if signf(diff.y) == -1.0:
			snap.y -= 4.0
		else:
			snap.y += 4.0

	global_position = snap


func focus() -> void:
	_is_focused = true
	MyDraw.queue_redraw()


func unfocus() -> void:
	_is_focused = false
	MyDraw.queue_redraw()


func is_focused() -> bool:
	return _is_focused


func get_h_frame() -> int:
	return _sprite.hframes


func set_h_frame(count: int) -> void:
	if count > 1:
		_sprite.hframes = count
		_loop_size = _image_size / Vector2(_sprite.hframes, _sprite.vframes)
		global_position.x += ( _loop_size.x - _full_size.x) / 2.0
		_refresh_size(_loop_size)
		_edit_loop()


func set_h_frame_by_pixel(pixels: float) -> void:
	var xframes: float = _image_size.x / pixels
	if is_equal_approx(xframes, roundf(xframes)) == false:						# check if whole number
		return

	set_h_frame(int(xframes))


func set_border_type(border_type: int) -> void:
	_border_type = border_type


func set_autoplay(is_autoplay: bool) -> void:
	_is_autoplay = is_autoplay


func get_width_px() -> int:
	return int(_loop_size.x)


func get_time() -> float:
	return _time


func get_scale_index() -> int:
	return _scale_index


func multi_hovered(is_hovered: bool) -> void:
	_is_multi_hovered = is_hovered
	MyDraw.queue_redraw()


func multi_dragged(is_dragged: bool) -> void:
	if _is_focused == true:
		_is_multi_dragged = is_dragged
		_mouse_position = get_local_mouse_position()


func arrange_horizontal(edge_pos: Vector2) -> Vector2:
	if edge_pos.is_finite() == false:
		return _area_rect.RB

	global_position.x = edge_pos.x + (_half_size.x) + 1.0
	global_position.y = edge_pos.y - (_half_size.y)
	global_position = global_position.clamp(_world_min, _world_max)
	_area_rect.position = global_position - _half_size
	MyDraw.queue_redraw()
	on_edit.emit(index)

	return _area_rect.RB


func arrange_vertical(edge_pos: Vector2) -> Vector2:
	if edge_pos.is_finite() == false:
		return _area_rect.LB

	global_position.x = edge_pos.x + (_half_size.x)
	global_position.y = edge_pos.y + (_half_size.y) + 1.0
	global_position = global_position.clamp(_world_min, _world_max)
	_area_rect.position = global_position - _half_size
	MyDraw.queue_redraw()
	on_edit.emit(index)

	return _area_rect.LB


func arrange_horizontal_grid(count: int, start_pos: Vector2) -> void:
	global_position = start_pos + Vector2(16.0 * count, 0.0)
	global_position = global_position.clamp(_world_min, _world_max)
	_area_rect.position = global_position - _half_size
	MyDraw.queue_redraw()
	on_edit.emit(index)


func arrange_vertical_grid(count: int, start_pos: Vector2) -> void:
	global_position = start_pos + Vector2(0.0, 16.0 * count)
	global_position = global_position.clamp(_world_min, _world_max)
	_area_rect.position = global_position - _half_size
	MyDraw.queue_redraw()
	on_edit.emit(index)


func arrange_compact(pos: Vector2) -> void:
	global_position = pos
	global_position = global_position.clamp(_world_min, _world_max)
	_area_rect.position = global_position - _half_size
	MyDraw.queue_redraw()
	on_edit.emit(index)


func reset() -> void:
	visible = false
	_is_hovered = false

	if is_connected("mouse_entered", _on_mouse_entered) == true:
		set_collision_layer_value(1, false)
		set_collision_mask_value(1, false)

		mouse_entered.disconnect(_on_mouse_entered)
		mouse_exited.disconnect(_on_mouse_exited)
		area_entered.disconnect(_on_area_entered)
		area_exited.disconnect(_on_area_exited)

		MyDraw.draw.disconnect(_on_draw)
		MyDraw.queue_redraw()

	_sprite.texture = null
	_sprite.hframes = 1

	scale = Vector2.ONE
	position = Vector2.ZERO


func _on_mouse_entered() -> void:
	_is_hovered = true
	MyNode.mouse_enter()
	MyDraw.queue_redraw()


func _on_mouse_exited() -> void:
	_is_hovered = false
	MyNode.mouse_exit()
	MyDraw.queue_redraw()


func _on_area_entered(area: Area2D) -> void:
	_area_other = area as View
	_area_array.append(_area_other)
	_is_collided = true
	MyDraw.queue_redraw()


func _on_area_exited(area: Area2D) -> void:
	_area_other = area as View
	_area_array.erase(_area_other)
	if _area_array.is_empty():
		_is_collided = false
		MyDraw.queue_redraw()

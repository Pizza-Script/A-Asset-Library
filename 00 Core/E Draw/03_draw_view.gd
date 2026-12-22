class_name DrawView
extends Node

var _viewport: Viewport

var _camera: MyCamera
var _camera_corner: Array[Vector2]												# top-left, top-right, bottom-right, bottom-left
var _camera_center: Vector2
var _camera_zoom: Vector2
var _camera_view: Vector2


func _ready() -> void:
	_viewport = get_viewport()

	_camera = _viewport.get_camera_2d() as MyCamera
	_camera.on_move.connect(_on_camera_move)
	_camera.on_zoom.connect(_on_camera_zoom)
	_camera_zoom = _camera.zoom
	_camera_view = _viewport.get_visible_rect().size / _camera_zoom

	MyDraw.draw.connect(_on_draw)


func _on_draw() -> void:
	_draw_lines()
	_draw_stats()


func _draw_lines() -> void:
	_camera_corner.resize(4)
	_camera_center = _camera.get_screen_center_position()						# screen center in global coords

	_camera_corner[0] = _camera_center - (_camera_view * 0.5)					# top-left
	_camera_corner[2] = _camera_center + (_camera_view * 0.5)					# bottom-right

	_camera_corner[1] = Vector2(_camera_corner[2].x, _camera_corner[0].y)		# top-right
	_camera_corner[3] = Vector2(_camera_corner[0].x, _camera_corner[2].y)		# bottom-left

	MyDraw.line(_camera_center + Vector2(-3, -0), _camera_center + Vector2(+3, -0), 1.0) # center
	MyDraw.line(_camera_center + Vector2(-0, -3), _camera_center + Vector2(-0, +3), 1.0)

	MyDraw.line(_camera_corner[0] + Vector2(+0, +2), _camera_corner[0] + Vector2(+7, +2)) # top-left
	MyDraw.line(_camera_corner[0] + Vector2(+2, +0), _camera_corner[0] + Vector2(+2, +7))

	MyDraw.line(_camera_corner[1] + Vector2(+0, +2), _camera_corner[1] + Vector2(-7, +2)) # top-right
	MyDraw.line(_camera_corner[1] + Vector2(-2, +0), _camera_corner[1] + Vector2(-2, +7))

	MyDraw.line(_camera_corner[3] + Vector2(+0, -2), _camera_corner[3] + Vector2(+7, -2)) # bottom-left
	MyDraw.line(_camera_corner[3] + Vector2(+2, +0), _camera_corner[3] + Vector2(+2, -7))

	MyDraw.line(_camera_corner[2] + Vector2(+0, -2), _camera_corner[2] + Vector2(-7, -2)) # bottom-right
	MyDraw.line(_camera_corner[2] + Vector2(-2, +0), _camera_corner[2] + Vector2(-2, -7))


func _draw_stats() -> void:
	_draw_stat("MONITOR ", DisplayServer.screen_get_size())						# monitor size
	_draw_stat("WINDOW  ", DisplayServer.window_get_size())						# window size
	_draw_stat("VIEWPORT", _viewport.get_visible_rect().size)					# viewport size
	_draw_stat("WORLD   ", MyCore.WORLD_SIZE)									# world size
	_draw_stat("CAMERA  ", _camera_view)										# camera view size
	_draw_stat("CENTER  ", _camera_center)										# camera center in global coords
	_draw_stat("ZOOM    ", _camera_zoom)										# camera zoom


func _draw_stat(label: String, stat: Vector2) -> void:
	MyDraw.text_auto("%s %7.2f, %7.2f" % [label, stat.x, stat.y], 4)


func _on_camera_move() -> void:
	await get_tree().create_timer(0.1).timeout
	MyDraw.queue_redraw()


func _on_camera_zoom(zoom: Vector2) -> void:
	_camera_zoom = zoom
	_camera_view = _viewport.get_visible_rect().size / _camera_zoom				# view size based on zoom
	await get_tree().create_timer(0.1).timeout
	MyDraw.queue_redraw()

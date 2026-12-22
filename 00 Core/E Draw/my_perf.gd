class_name MyPerf
extends Node2D

static var info: String = ""

@export var _draw_font: Font = ThemeDB.fallback_font

var _font_size_index: int = 0													# font size index
var _font_size_array: Array[int] = [16, 32, 64]
var _font_size: int = _font_size_array[_font_size_index]

var _label_pos: Vector2 = Vector2(10, 16)										# starting label position
var _label_set: bool = false
var _label_index: int = 0
var _label_pos_array: Array[Vector2] = [_label_pos]

var _fps_array: Array[float] = []
var _fps_cur: float = 0.0
var _fps_avg: float = 0.0
var _fps_min: float = 0.0
var _fps_max: float = 0.0
var _fps_spent: float = 0.0


func _ready() -> void:
	top_level = true

	set_process(false)
	await get_tree().create_timer(1.0).timeout
	set_process(true)


func _process(delta: float) -> void:
	_fps_spent -= delta
	if _fps_spent <= 0.0:
		_fps_spent = 1.0

		_fps_cur = Engine.get_frames_per_second()
		_fps_array.append(_fps_cur)

		if _fps_array.size() > 60:
			_fps_array.pop_front()

		# _fps_avg = MyArray.averagef(_fps_array)
		_fps_avg = _array_average(_fps_array)
		_fps_min = _fps_array.min()
		_fps_max = _fps_array.max()

		queue_redraw()


func _draw() -> void:
	_draw_text_auto("%03d seconds" % (Time.get_ticks_msec() / 1000))
	_draw_text_auto("%03d fps - %03d avg" % [_fps_cur, _fps_avg])
	_draw_text_auto("%03d min - %03d max" % [_fps_min, _fps_max])

	if info != "":
		_draw_text_auto(info)

	_label_set = true
	_label_index = 0


func _draw_text_auto(message: String) -> void:
	if _label_set == false && _label_index != 0:
		_label_pos.y += _font_size
		_label_pos_array.append(_label_pos)

	draw_string(_draw_font, _label_pos_array[_label_index], message, HORIZONTAL_ALIGNMENT_LEFT, -1, _font_size)

	_label_index += 1


func _array_average(my_array: Array[float]) -> float:
	var func_sum: Callable = func(sum: float, num: float): return sum + num
	var total: float = my_array.reduce(func_sum)
	return total / my_array.size()

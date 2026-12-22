@tool
# class_name MyDraw																# all about _draw()
extends Node

class_name _MyDraw																# class_name for @tool use
static var tool: _MyDraw														# singleton name for globals

# MyDraw.draw.connect(_on_draw)
# func _on_draw() -> void:
# MyDraw.queue_redraw()

# MyDraw.text_auto(_string, edge = TL)
# MyDraw.text_auto_space(_count = 1, edge = TL)

# MyDraw.text(_position, _string)
# MyDraw.text_xy(_pos_x, _pos_y, _string)
# MyDraw.text_multi(_position, _string)

# MyDraw.line(_start, _end)
# MyDraw.line_deg(_start, _degree, _length)
# MyDraw.line_rad(_start, _radian, _length)

# MyDraw.cross(_position, _length)
# MyDraw.arrow(_position, _degree, _length)
# MyDraw.arrow_rad(_position, _radian, _length)

# MyDraw.circle(_position, _radius)
# MyDraw.circle_full(_position, _radius)

# MyDraw.rect(_rect)
# MyDraw.rect_full(_rect)

# MyDraw.texture(_image, _position)
# MyDraw.polygon(_points, _colors)
# MyDraw.polyline(_points, color)

signal draw

const TL: int = 0
const BL: int = 1
const TR: int = 2
const BR: int = 3

var _world_size: Vector2 = MyCore.WORLD_SIZE
var _draw_font: Font = preload("res://00 Core/F Assets/Fonts/5x5 mono.ttf")

var _text_auto_count: Array[int] = [0, 0, 0, 0]
var _text_auto_start: Vector2 = Vector2(4.0, 8.0)
var _text_auto_shift: Vector2 = Vector2(0.0, 8.0)
var _text_auto_size: int = 8

var _node: Node2D																# to make all global into Node


func _ready() -> void:
	if get_parent().name != "root":
		return

	_node = Node2D.new()
	_node.name = "MyDrawNode"
	_node.draw.connect(_on_draw)
	add_child(_node)

	if Engine.is_editor_hint() == false:
		MyNode.set_z_index(_node, MyNode.ZIndex.DRAW)

	_node.queue_redraw()

	tool = self																	# add here to avoid race conditions


func _on_draw() -> void:
	draw.emit()

	_text_auto_count.fill(0)


func queue_redraw() -> void:
	_node.queue_redraw()


func text_auto(_text: String, edge: int = 0, color: Color = "f9f9f9") -> void:
	var start_pos: Vector2
	var shift_pos: Vector2
	var final_pos: Vector2
	var alignment: HorizontalAlignment

	match edge:
		TL:
			start_pos = _text_auto_start
			shift_pos = _text_auto_shift
			alignment = HORIZONTAL_ALIGNMENT_LEFT
		BL:
			start_pos.x = _text_auto_start.x
			start_pos.y = _world_size.y - _text_auto_start.y
			shift_pos = _text_auto_shift * -1
			alignment = HORIZONTAL_ALIGNMENT_LEFT
		TR:
			start_pos.x = _world_size.x - _text_auto_start.x - 50.0				# TODO:
			start_pos.y = _text_auto_start.y
			shift_pos = _text_auto_shift
			alignment = HORIZONTAL_ALIGNMENT_RIGHT
		BR:
			start_pos.x = _world_size.x - _text_auto_start.x - 50.0
			start_pos.y = _world_size.y - _text_auto_start.y
			shift_pos = _text_auto_shift * -1
			alignment = HORIZONTAL_ALIGNMENT_RIGHT

	final_pos = start_pos + (shift_pos * _text_auto_count[edge])
	_text_auto_count[edge] += 1

	_node.draw_string(_draw_font, final_pos, _text, alignment, -1, _text_auto_size, color)


func text_auto_space(count: int = 1, edge: int = 0) -> void:
	for i in count:
		text_auto("", edge)


func text(pos: Vector2, _text: String, font_size: int = 16, color: Color = "f9f9f9") -> void:
	_node.draw_string(_draw_font, pos, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func text_xy(pos_x: float, pos_y: float, _text: String, font_size: int = 16, color: Color = "f9f9f9") -> void:
	_node.draw_string(_draw_font, Vector2(pos_x, pos_y), _text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, color)


func text_multi(pos: Vector2, _text: String, font_size: int = 16, color: Color = "f9f9f9") -> void:
	_node.draw_multiline_string(_draw_font, pos, _text, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, -1, color)


func line(pos_on: Vector2, pos_to: Vector2, weight: float = -1.0, color: Color = "f9f9f9") -> void:
	_node.draw_line(pos_on, pos_to, color, weight)


func line_deg(pos_on: Vector2, degree: float, length: float, weight: float = -1.0, color: Color = "f9f9f9") -> void:
	var direction: Vector2 = Vector2.RIGHT.rotated(deg_to_rad(degree))
	var pos_to: Vector2 = pos_on + (direction * length)
	_node.draw_line(pos_on, pos_to, color, weight)


func line_rad(pos_on: Vector2, radian: float, length: float, weight: float = -1.0, color: Color = "f9f9f9") -> void:
	var direction: Vector2 = Vector2.RIGHT.rotated(radian)
	var pos_to: Vector2 = pos_on + (direction * length)
	_node.draw_line(pos_on, pos_to, color, weight)


func cross(pos: Vector2, length: float = 1.0, weight: float = -1.0, color: Color = "f9f9f9") -> void:
	var half_length: float = length * 0.5
	var L_on: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(225))
	var L_to: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(45))
	var R_on: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(315))
	var R_to: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(135))
	_node.draw_line(L_on, L_to, color, weight)
	_node.draw_line(R_on, R_to, color, weight)


func arrow(pos: Vector2, degree: float, length: float, weight: float = -1.0, color: Color = "f9f9f9") -> void:
	var half_length: float = length * 0.5
	var L_on: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(degree + 0))
	var L_to: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(degree + 225))
	var R_on: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(degree + 0))
	var R_to: Vector2 = pos + Vector2(half_length, 0).rotated(deg_to_rad(degree + 135))
	_node.draw_line(L_on, L_to, color, weight)
	_node.draw_line(R_on, R_to, color, weight)


func arrow_rad(pos: Vector2, radian: float, length: float, weight: float = -1.0, color: Color = "f9f9f9") -> void:
	var half_length: float = length * 0.5
	var L_on: Vector2 = pos + Vector2(half_length, 0).rotated(radian + deg_to_rad(0))
	var L_to: Vector2 = pos + Vector2(half_length, 0).rotated(radian + deg_to_rad(225))
	var R_on: Vector2 = pos + Vector2(half_length, 0).rotated(radian + deg_to_rad(0))
	var R_to: Vector2 = pos + Vector2(half_length, 0).rotated(radian + deg_to_rad(135))
	_node.draw_line(L_on, L_to, color, weight)
	_node.draw_line(R_on, R_to, color, weight)


func circle(center: Vector2, radius: float, color: Color = "f9f9f9", width: float = -1.0) -> void:
	# _node.draw_arc(center, radius, 0, TAU, 1000, color, width)					# square-ish circle
	_node.draw_circle(center, radius, color, false, width)


func circle_full(center: Vector2, radius: float, color: Color = "f9f9f9") -> void:
	_node.draw_circle(center, radius, color)


func rect(_rect: Rect2, color: Color = "f9f9f9", width: int = -1) -> void:
	_node.draw_rect(_rect, color, false, width)


func rect_full(_rect: Rect2, color: Color = "f9f9f9") -> void:
	_node.draw_rect(_rect, color)


func texture(_texture: Texture2D, pos: Vector2) -> void:
	_node.draw_texture(_texture, pos)


func polygon(_points: PackedVector2Array, color: PackedColorArray) -> void:		# can be 1 color
	_node.draw_polygon(_points, color)


func polyline(_points: PackedVector2Array, color: Color, width: float = -1.0, antialiased: bool = false) -> void:
	_node.draw_polyline(_points, color, width, antialiased)

@tool
# class_name MyGrid																# all about tiles
extends Node

class_name _MyGrid																# class_name for @tool use
static var tool: _MyGrid														# singleton name for globals

# MyGrid.has_global(v2)

# MyGrid.coord_to_global(v2)
# MyGrid.index_to_global(i)

# MyGrid.global_to_coord(v2, false)												# Vector2.INF if out of grid
# MyGrid.global_to_index(v2, false)												# Vector2.is_finite() == false:
# MyGrid.global_to_snap(v2, false)

# MyGrid.cell_near[]
# MyGrid.cell_near_four[]
# MyGrid.cell_global[]
# MyGrid.cell_rect[]

const BASE: int = 0
const RIGHT: int = 1
const BOTTOM_RIGHT: int = 2
const BOTTOM: int = 3
const BOTTOM_LEFT: int = 4
const LEFT: int = 5
const TOP_LEFT: int = 6
const TOP: int = 7
const TOP_RIGHT: int = 8

var margin_TL: Vector2 = Vector2(0.0, 0.0)										# start of grid (origin)
var margin_BR: Vector2 = Vector2(0.0, 0.0)										# based on world size
var margin: Vector2 = margin_TL + margin_BR

var cell_size: int = 16
var cell_size_v2: Vector2 = Vector2(cell_size, cell_size)
var grid_rect: Rect2 = Rect2(margin_TL, MyCore.WORLD_SIZE - margin)

var wide: int = ceili((MyCore.WORLD_SIZE.x - margin.x) / cell_size)
var tall: int = ceili((MyCore.WORLD_SIZE.y - margin.y) / cell_size)
var size: int = wide * tall

var cell_near: Array[PackedInt32Array] = _compute_near()						# 0, 1, 2,   3, 4, 5,   6, 7, 8
var cell_near_four: Array[PackedInt32Array] = _compute_near_four()				# R, D, L, T
var cell_global: Array[Vector2] = _compute_global()
var cell_rect: Array[Rect2] = _compute_rect()


func _ready() -> void:
	if get_parent().name != "root":
		return

	tool = self																	# add here to avoid race conditions


func has_global(pos: Vector2) -> bool:
	return grid_rect.has_point(pos)
	# var map_coord: Vector2i = Vector2i((((pos - origin) / cell_size) + Vector2(0.00005, 0.00005)).floor())
	# return map_coord.x >= 0 && map_coord.x < wide && map_coord.y >= 0 && map_coord.y < tall


func coord_to_global(coord: Vector2i) -> Vector2:
	return (Vector2(coord) + Vector2(0.5, 0.5)) * cell_size + margin_TL


func index_to_global(index: int) -> Vector2:
	return cell_global[index]
	# return (Vector2(index % wide, index / wide) + Vector2(0.5, 0.5)) * cell_size + origin


func global_to_coord(pos: Vector2, has_check: bool = false) -> Vector2:
	if has_check == true:
		if grid_rect.has_point(pos) == false:
			return Vector2.INF

	# coord in Vector2 to avoid Vector2i conversions
	# scene > resources > 2d > tile_set.cpp > TileSet::local_to_map
	# + Vector2(0.00005, 0.00005) to avoid float precision errors				# github.com/godotengine/godot/issues/23250

	var map_coord: Vector2 # = Vector2i(((pos - margin_TL) / cell_size).floor())
	pos -= margin_TL															# global origin
	map_coord = pos / cell_size													# global to coords
	map_coord = map_coord.floor()												# prevents [-0.1 to -0.9] == 0.0
	return map_coord


func global_to_index(pos: Vector2, has_check: bool = false) -> int:
	if has_check == true:
		if grid_rect.has_point(pos) == false:
			return -1

	var map_coord: Vector2i = Vector2i(((pos - margin_TL) / cell_size).floor())
	return map_coord.x + map_coord.y * wide


func global_to_snap(pos: Vector2, has_check: bool = false) -> Vector2:
	if has_check == true:
		if grid_rect.has_point(pos) == false:
			return Vector2.INF

	var map_coord: Vector2i = Vector2i(((pos - margin_TL) / cell_size).floor())
	return map_coord * cell_size


func _compute_near() -> Array[PackedInt32Array]:
	var grid_wide: int = wide
	var grid_tall: int = tall
	var grid_size: int = size

	var grid_near: Array[PackedInt32Array]

	var coord: Vector2i
	var border: PackedInt32Array
	var max_x: int = grid_wide - 1
	var max_y: int = grid_tall - 1

	grid_near.resize(grid_size)
	for index in grid_size:                                                     # 0    1    2
		coord = Vector2i(index % grid_wide, index / grid_wide)                  # 3    4    5
		border = [-1, -1, -1, -1, -1, -1, -1, -1, -1]                           # 6    7    8

		if index > max_x:
			border[1] = index - grid_wide
			if coord.x > 0:
				border[0] = border[1] - 1
			if coord.x < max_x:
				border[2] = border[1] + 1

		border[4] = index
		if coord.x > 0:
			border[3] = index - 1
		if coord.x < max_x:
			border[5] = index + 1

		if coord.y < max_y:
			border[7] = index + grid_wide
			if coord.x > 0:
				border[6] = border[7] - 1
			if coord.x < max_x:
				border[8] = border[7] + 1

		grid_near[index] = border.duplicate()

	return grid_near


func _compute_near_four() -> Array[PackedInt32Array]:
	var grid_wide: int = wide
	var grid_tall: int = tall
	var grid_size: int = size

	var grid_near: Array[PackedInt32Array]

	var max_x: int = grid_wide - 1
	var max_y: int = grid_tall - 1
	var cell_coord: Vector2i

	grid_near.resize(grid_size)
	for index in grid_size:
		cell_coord = Vector2i(index % grid_wide, index / grid_wide)
		grid_near[index] = [-1, -1, -1, -1] as PackedInt32Array					# -1 if out of bounds

		if cell_coord.x != max_x:												# RIGHT
			grid_near[index][0] = index + 1

		if cell_coord.y != max_y:												# DOWN
			grid_near[index][1] = index + grid_wide

		if cell_coord.x != 0:													# LEFT
			grid_near[index][2] = index - 1

		if index > max_x:														# TOP
			grid_near[index][3] = index - grid_wide

	return grid_near


func _compute_global() -> Array[Vector2]:
	var grid_wide: int = wide
	var grid_tall: int = tall
	var grid_size: int = size

	var grid_global: Array[Vector2]
	grid_global.resize(grid_size)

	var index: int = 0
	for y in grid_tall:
		for x in grid_wide:
			grid_global[index] = (Vector2(x, y) + Vector2(0.5, 0.5)) * cell_size + margin_TL # middle of cell
			index += 1

	return grid_global


func _compute_rect() -> Array[Rect2]:
	var grid_wide: int = wide
	var grid_tall: int = tall
	var grid_size: int = size

	var rect: Array[Rect2]
	rect.resize(grid_size)

	var rect_position: Vector2
	var rect_size: Vector2 = cell_size_v2

	var index: int = 0
	for y in grid_tall:
		for x in grid_wide:
			rect_position = Vector2(x, y) * cell_size + margin_TL				# top-left
			rect[index] = Rect2(rect_position, rect_size)
			index += 1

	return rect


"""
# Cartesian Frame
# en.wikipedia.org/wiki/Cartesian_coordinate_system
"""
func global_to_frame(global: Vector2, has_check: bool = false) -> Vector2:		# TODO: don't snap
	if has_check == true:
		if MyGrid.grid_rect.has_point(global) == false:
			return Vector2.INF

	global += cell_size_v2 * 0.5												# add half cell (frame is on corners)
	global -= margin_TL															# global origin

	var frame: Vector2
	frame = global / cell_size													# global to coords
	frame = frame.floor()														# prevents [-0.1 to -0.9] == 0.0

	frame -= Vector2(wide * 0.5, tall * 0.5)									# (0, 0) at middle
	frame.y *= -1																# y is inverted
	return frame


func frame_to_global(frame: Vector2) -> Vector2:
	frame.y *= -1																# y is inverted
	frame += Vector2(wide * 0.5, tall * 0.5)									# (0, 0) at middle

	var global: Vector2
	global = frame * cell_size													# coord to global
	global += margin_TL															# global origin
	return global


func global_snap_to_frame(global: Vector2, has_check: bool = false) -> Vector2:
	if has_check == true:
		if MyGrid.grid_rect.has_point(global) == false:
			return Vector2.INF

	global += cell_size_v2 * 0.5												# add half cell (frame is on corners)
	global -= margin_TL															# global origin

	var frame: Vector2
	frame = global / cell_size													# global to coords
	frame = frame.floor()														# prevents [-0.1 to -0.9] == 0.0

	global = frame * cell_size													# frame to global
	global += margin_TL															# global origin
	return global


func frame_snap_to_frame(frame: Vector2, has_check: bool = false) -> Vector2:
	if has_check == true:
		if MyGrid.grid_rect.has_point(frame) == false:
			return Vector2.INF

	return frame.round()

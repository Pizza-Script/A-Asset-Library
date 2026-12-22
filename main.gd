@tool
class_name Main
extends Node2D

# kenney.nl/assets
# craftpix.net/freebies/free-top-down-roguelike-game-kit-pixel-art

enum Info
{
	POSX,
	POSY,
	FRAME,
	TIME,
	SCALE,
}

@export var _image_label: ImageLabel
@export var _folders: MyOptions
@export var _parent: Node2D

@export var _image_hframes: ImageSizes
@export var _image_widthpx: ImageSizes
@export var _chk_autoplay: MyCheckBox

@export var _active_folder: int = 0
@export var _core_folder: String = "res://Assets/"
@export var _config_name: String = "0_data.cfg"
@export var _node_view: PackedScene = preload("res://Views/view.tscn")

@export_tool_button("Check", "ImportCheck") var check = _check_folders

var _folder_list: PackedStringArray = \
[
	"Previews",

	"Dungeon Gathering v1.7",													# snowhex.itch.io/dungeon-gathering
	"Dungeon Gathering Player",
	"Dungeon Gathering Knights",
	"Dungeon Gathering Monsters",
	"Dungeon Gathering Tiles",
	"Dungeon Gathering UI",

	"Sprout Lands",																# cupnooble.itch.io/sprout-lands-asset-pack
	"Sprout Lands UI",

	"Craftpix Roguelike",														# craftpix.net/freebies/free-roguelike-shoot-em-up-pixel-art-game-kit
	# o-lobster.itch.io/simple-dungeon-crawler-16x16-pixel-pack

	"Smallburg Dungeon Characters",
	"Smallburg Dungeon Enemies",
	"Smallburg Dungeon",
	"Smallburg UI",

	"Penusbmic Scifi A",
	"Penusbmic Scifi B",
	"Penusbmic Scifi C",
	"Penusbmic Scifi Tileset",
	"Penusbmic Dungeon",
	"Penusbmic Brawler",
	"Penusbmic Tiny Alchemist",

	"Penusbmic DARK A",
	"Penusbmic DARK B",
	"Penusbmic DARK C",
	"Penusbmic DARK D",
	"Penusbmic DARK E",
	"Penusbmic DARK F",
	"DARK Backgrounds A",
	"DARK Backgrounds B",
	"DARK Tileset A",
	"DARK Tileset B",
	"DARK Tileset C",
	"DARK Objects A",
	"DARK Objects B",
	"DARK UI & Icons",
	"DARK Topdown",

	"Stranded A",
	"Stranded B",
	"Stranded C",
	"Stranded Tileset A",
	"Stranded Tileset B",
	"Stranded Objects",
	"Stranded UI & Icons",

	"Tiny Thrones",
	"Fantasy Cards",
]

var _is_shifting: bool
var _is_pressed: bool
var _is_dragged: bool
var _is_saved: bool																# only save once per frame
var _is_multi_selected: bool
var _is_autoplay: bool = true

var _config_file: ConfigFile
var _config_path: String
var _asset_path: String

var _all_names: Array[PackedStringArray]
var _all_files: Array[Texture2D]
var _all_loaded: Array[bool]
var _avoid_files: PackedStringArray = [".import", ".ttf"]

var _folder_start: PackedInt32Array
var _folder_array: PackedStringArray
var _name_array: PackedStringArray												# file name as sections
var _info_keys: PackedStringArray

var _folder_index: int = 0
var _focus_index: int = -1
var _node_array: Array[View]
var _node_count: int
var _node_active: int
var _border_type: int															# default | show | hide

var _query_shape: RID = PhysicsServer2D.rectangle_shape_create()
var _query_parameters: = PhysicsShapeQueryParameters2D.new()
var _query_state: PhysicsDirectSpaceState2D
var _query_result: Array[Dictionary]
var _query_on: Vector2
var _query_to: Vector2
var _query_pos: Vector2
var _query_half: Vector2
var _query_rect: MyRect2
var _query_view: View

var _is_equal_checked: bool														# check ones on keyboard hframe
var _is_equal_hframes: bool
var _is_equal_widthpx: bool
var _multi_hframes: int
var _multi_widthpx: int


func _query() -> void:
	_query_rect = MyRect2.new(0, 0, 0, 0)
	_query_parameters.shape_rid = _query_shape
	_query_parameters.collide_with_areas = true									# default false
	_query_parameters.collide_with_bodies = false								# default true
	_query_parameters.collision_mask = 1 << 00									# search this layer (bitwise)
	_query_parameters.exclude = []
	_query_state = get_world_2d().direct_space_state							# World2D.PhysicsDirectSpaceState2D


func _ready() -> void:
	if Engine.is_editor_hint() == true:
		return

	_query()

	set_process(false)
	_get_all_files()
	set_process(true)

	MyDraw.draw.connect(_on_draw)
	MyDraw.queue_redraw()

	_image_label.on_submitted.connect(_on_image_label_submitted)
	_image_label.on_copy_pressed.connect(_on_image_label_on_copy_pressed)
	_folders.value_changed.connect(_on_folders_changed)
	_folders.on_open.connect(_on_folder_open)

	_image_hframes.on_submitted.connect(_on_image_sizes_submitted)
	_image_widthpx.on_submitted.connect(_on_image_sizes_submitted)
	_chk_autoplay.toggled.connect(_on_autoplay_toggled)


func _on_draw() -> void:
	if is_processing() == true:
		MyDraw.text_auto("   LOADED: %s FILES" % [_all_loaded.count(true)], MyDraw.BL)

	elif _folder_index == 0:
		MyDraw.text_auto("   TOTAL: %s FILES" % [_all_loaded.size()], MyDraw.BL)

	if _is_dragged == true:
		MyDraw.rect(_query_rect.rect)


func _process(_delta: float) -> void:
	var folder_index: int = -1
	var asset_path: String

	var per_frame: int = 5

	var index: int = -1
	for name_array in _all_names:
		folder_index += 1
		asset_path = _core_folder + _folder_array[folder_index] + "/"

		for file_name in name_array:
			index += 1

			if _all_loaded[index] == false:
				per_frame -= 1
				_all_loaded[index] = true
				_all_files[index] = load(asset_path + file_name)
				MyDraw.queue_redraw()

				if per_frame == 0:
					return

	MyDraw.queue_redraw()
	set_process(false)															# all files loaded


func _get_all_files() -> void:
	var file_count: int = 0
	_folder_start.append(file_count)

	for folder_name in ResourceLoader.list_directory(_core_folder):
		if folder_name.ends_with("/") == false:
			continue

		_folder_array.append(folder_name.left(-1))

		var asset_path: String = _core_folder + folder_name + "/"
		var name_array: PackedStringArray
		for layer_a in ResourceLoader.list_directory(asset_path):				# OTE: FILE NAMES
			if _check_avoid(layer_a) == true:									# remove .import files
				continue

			if layer_a.ends_with("/") == true:
				for layer_b in ResourceLoader.list_directory(asset_path + layer_a):
					if _check_avoid(layer_b) == true:							# remove .import files
						continue

					if layer_b.ends_with("/") == true:
						for layer_c in ResourceLoader.list_directory(asset_path + layer_a + layer_b):
							if _check_avoid(layer_c) == true:					# remove .import files
								continue

							name_array.append(layer_a + layer_b + layer_c)
							# _all_files.append(load(asset_path + "/" + layer_a + layer_b + layer_c) as Texture2D)
					else:
						name_array.append(layer_a + layer_b)
						# _all_files.append(load(asset_path + "/" + layer_a + layer_b) as Texture2D)
			else:
				name_array.append(layer_a)
				# _all_files.append(load(asset_path + "/" + layer_a) as Texture2D)

		_all_names.append(name_array)

		file_count += name_array.size()
		_folder_start.append(file_count)

	_all_files.resize(file_count)
	_all_loaded.resize(file_count)

	_folder_index = _active_folder
	_load_config()

	_folders.set_options(_folder_array)
	_folders.update_value(_active_folder)


func _check_avoid(filename: String) -> bool:
	var is_avoid: bool = false
	for avoid in _avoid_files:
		if filename.ends_with(avoid) == true:
			is_avoid = true
	return is_avoid


func _load_config() -> void:
	var folder_name: String = _folder_array[_folder_index]

	_asset_path = _core_folder + folder_name + "/"
	_config_path = _core_folder + folder_name + "/" + _config_name

	_config_file = ConfigFile.new()
	_info_keys = Info.keys()

	_name_array.clear()
	_name_array = _all_names[_folder_index].duplicate()
	_image_label.edit("%s items total" % _name_array.size())

	var position_array: PackedVector2Array
	var hframes_array: PackedInt32Array

	if FileAccess.file_exists(_config_path) == false:							# NOTE: CONFIG FILE
		print("---NOTE: CONFIG FILE MISSING!")									# file missing
		print("---NOTE: file created %s" % _config_path)
		for file_str in _name_array:
			for info_str in _info_keys:
				_config_file.set_value(file_str, info_str, 0.0)
				position_array.append(Vector2.ZERO)
				hframes_array.append(0)
	else:																		# file found
		var config_old: ConfigFile = ConfigFile.new()
		config_old.load(_config_path)

		var value_old: Variant
		var sections_old: PackedStringArray = config_old.get_sections()

		for file_str in _name_array:											# fill in default values
			if config_old.has_section(file_str) == false:						# section missing
				for info_str in _info_keys:										# fixes re-arranged values
					_config_file.set_value(file_str, info_str, 0.0)				# create

			elif config_old.has_section(file_str) == true:
				sections_old.erase(file_str)

				var section_position: Vector2
				var section_hframes: int

				for info_str in _info_keys:
					if config_old.has_section_key(file_str, info_str) == false: # value missing
						_config_file.set_value(file_str, info_str, 0.0)
					else:
						value_old = config_old.get_value(file_str, info_str)	# value found
						_config_file.set_value(file_str, info_str, value_old)	# re-save

					position_array.append(section_position)
					hframes_array.append(section_hframes)

		sections_old.erase("--- OLD ---")
		if sections_old.is_empty() == false:
			_config_file.set_value("--- OLD ---", "unused sections", "")
			print("NOTE: %s unused sections in %s" % [sections_old.size(), _asset_path])
			for section in sections_old:
				for info_str in _info_keys:
					value_old = config_old.get_value(section, info_str)
					_config_file.set_value(section, info_str, value_old)

	_is_saved = false
	_save_config()																# save default values
	_load_files()


func _save_config() -> void:
	if _is_saved == true:
		return
	_is_saved = true

	var result: = _config_file.save(_config_path)								# save file
	if result != OK:
		print(result)
		return

	var config_string: String = _config_file.encode_to_text()					# NOTE: PRETTIFY FILE
	var regex = RegEx.new()

	regex.compile("]\n")														# remove spaces after section
	config_string = regex.sub(config_string, "]", true)

	regex.compile("=")															# add spaces around equal signs
	config_string = regex.sub(config_string, " = ", true)

	var file: = FileAccess.open(_config_path, FileAccess.WRITE)					# save file
	file.store_string(config_string)
	file.close()


func _load_files() -> void:
	if _node_count < _name_array.size():										# NOTE: INCREASE OBJECT POOL
		var new_count: int = _name_array.size() - _node_count
		_node_count = _name_array.size()

		var node: View
		for i in new_count:
			node = _node_view.instantiate() as View
			node.index = _node_array.size()

			node.on_edit.connect(_on_node_edit)
			node.on_focus.connect(_on_node_focus)
			node.on_dragged.connect(_on_node_dragged)

			_parent.add_child(node)
			_node_array.append(node)

		await get_tree().process_frame

	if _node_active > _name_array.size():										# NOTE: RESET UNUSED
		var new_count: int = _node_active - _name_array.size()
		for i in new_count:
			_node_array[i + _name_array.size()].reset()
	_node_active = _name_array.size()

	var file: Texture2D
	var pos: Vector2
	var hframes: float
	var time: float
	var _scale: int

	var index: int = 0
	var file_index: int
	var file_start: int = _folder_start[_folder_index]
	for file_name in _name_array:
		pos.x = float(str(_config_file.get_value(file_name, _info_keys[Info.POSX])))
		pos.y = float(str(_config_file.get_value(file_name, _info_keys[Info.POSY])))
		hframes = float(str(_config_file.get_value(file_name, _info_keys[Info.FRAME])))
		time = float(str(_config_file.get_value(file_name, _info_keys[Info.TIME])))
		_scale = int(str(_config_file.get_value(file_name, _info_keys[Info.SCALE])))

		_node_array[index].name = file_name

		if pos.is_equal_approx(Vector2(0, 0)) == true:
			_node_array[index].position = Vector2(16.0, 48.0)
		else:
			_node_array[index].position = pos

		file_index = file_start + index

		if _all_loaded[file_index] == false:
			_all_loaded[file_index] = true
			_all_files[file_index] = load(_asset_path + "/" + file_name)

		file = _all_files[file_index]

		_node_array[index].setup.call_deferred(file, hframes, time, _scale, _border_type, _is_autoplay)
		index += 1


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mouse_event: = event as InputEventMouseButton

		if mouse_event.button_index == MOUSE_BUTTON_LEFT:
			if mouse_event.pressed == true:
				if await MyNode.is_mouse_hovered() == false:
					if _is_shifting == false:
						if _focus_index != -1:									# rename on unfocus
							_image_label.submit()

						_image_hframes.my_hide()
						_image_widthpx.my_hide()

						_image_label.edit("%s items total" % _name_array.size())
						_unfocus_all_nodes()

					_is_pressed = true
					_query_on = get_global_mouse_position()

			elif mouse_event.pressed == false:
				if _is_pressed == true:
					_is_pressed = false
					_is_dragged = false
					_query_to = get_global_mouse_position()

					_unhover_all_nodes()
					_multi_select(true)
					MyDraw.queue_redraw()

	elif event is InputEventMouseMotion:
		if _is_pressed == true:
			_is_dragged = true
			_query_to = get_global_mouse_position()
			_query_rect.LT = _query_on
			_query_rect.RB = _query_to

			_unhover_all_nodes()
			_multi_select(false)
			MyDraw.queue_redraw()


func _unhandled_key_input(event: InputEvent) -> void:
	var key_event: = event as InputEventKey
	var key: Key = key_event.keycode

	if key_event.echo == true:
		return

	if key == KEY_SHIFT:
		_is_shifting = key_event.pressed

	if key_event.pressed == false:
		return

	if key == KEY_B:
		_border_type = (_border_type + 1) % 3
		for node in _node_array:
			node.set_border_type(_border_type)

	elif key == KEY_A:
		_is_autoplay = !_is_autoplay
		for node in _node_array:
			node.set_autoplay(_is_autoplay)

		_chk_autoplay.button_pressed_no_signal(_is_autoplay)

	if _focus_index != -1:														# if multi_selected = true
		return																	# _focus_index = -1

	if key == KEY_TAB || key == KEY_PAGEDOWN:
		_folder_index = _folders.button_right()
		_load_folder()

	elif key == KEY_QUOTELEFT || key == KEY_PAGEUP:
		_folder_index = _folders.button_left()
		_load_folder()

	elif key == KEY_RIGHT && _is_multi_selected == false:
		_folder_index = _folders.button_right()
		_load_folder()

	elif key == KEY_LEFT && _is_multi_selected == false:
		_folder_index = _folders.button_left()
		_load_folder()

	elif key == KEY_A && key_event.ctrl_pressed:
		_image_label.edit("%s items selected" % _name_array.size())

	if _is_multi_selected == false:												# NOTE: MULTI SELECTED
		return

	if key == KEY_F1:
		var edge_pos: = Vector2.INF
		for node in _node_array:
			if node.is_focused() == true:
				edge_pos = node.arrange_horizontal(edge_pos)

	elif key == KEY_F2:
		var edge_pos: = Vector2.INF
		for node in _node_array:
			if node.is_focused() == true:
				edge_pos = node.arrange_vertical(edge_pos)

	elif key == KEY_F3:
		var start_pos: Vector2
		var count: int = -1
		for node in _node_array:
			if node.is_focused() == true:
				count += 1
				if count == 0:
					start_pos = node.global_position
				node.arrange_horizontal_grid(count, start_pos)

	elif key == KEY_F4:
		var start_pos: Vector2
		var count: int = -1
		for node in _node_array:
			if node.is_focused() == true:
				count += 1
				if count == 0:
					start_pos = node.global_position
				node.arrange_vertical_grid(count, start_pos)

	elif key == KEY_F5:
		var start_pos: = Vector2.INF
		for node in _node_array:
			if node.is_focused() == true:
				if start_pos.is_finite() == false:
					start_pos = node.global_position
				node.arrange_compact(start_pos)

	elif key == KEY_INSERT ||  key == KEY_DELETE:								# check only once
		_is_equal_checked = false												# check if equal size


func _unfocus_all_nodes() -> void:
	_image_label.hide_time()
	_image_label.hide_scale()
	_is_multi_selected = false
	_focus_index = -1
	for node in _node_array:
		node.unfocus()


func _unhover_all_nodes() -> void:
	for node in _node_array:
		node.multi_hovered(false)


func _multi_select(is_released: bool) -> void:									# multiple results
	_query_half = (_query_on - _query_to) * 0.5
	_query_pos = _query_on - _query_half

	PhysicsServer2D.shape_set_data(_query_shape, abs(_query_half))				# rectangle (half extents)
	_query_parameters.transform = Transform2D(0, _query_pos)

	_query_result = _query_state.intersect_shape(_query_parameters, 1_000)		# max_results = 32 (default)
	if _query_result.is_empty() == false:

		_is_equal_hframes = true
		_is_equal_widthpx = true
		_multi_hframes = -1
		_multi_widthpx = -1

		_image_hframes.my_hide()
		_image_widthpx.my_hide()

		for result in _query_result:
			_query_view = instance_from_id(result['collider_id']) as View

			if _multi_hframes == -1:
				_multi_hframes = _query_view.get_h_frame()
			elif _multi_hframes != _query_view.get_h_frame():
				_is_equal_hframes = false

			if _multi_widthpx == -1:
				_multi_widthpx = _query_view.get_width_px()
			elif _multi_widthpx != _query_view.get_width_px():
				_is_equal_widthpx = false

			if _query_result.size() == 1:
				_focus_index = _node_array.find(_query_view)
				_image_label.edit("%s" % [_name_array[_focus_index]])

			elif _query_result.size() > 1:
				_image_label.edit("%s items selected" % _query_result.size())
				_is_multi_selected = true
				_focus_index = -1

			if is_released == false:
				_query_view.multi_hovered(true)
			elif is_released == true:
				_query_view.focus()

		if _query_result.size() == 1:
			_image_hframes.edit(_query_view.get_h_frame())						# 1 image, show sizes
			_image_widthpx.edit(_query_view.get_width_px())

		else:
			if _is_equal_hframes == true:
				_image_hframes.edit(_multi_hframes)								# equal sizes
			else:
				_image_hframes.edit(-1)											# unequal sizes

			if _is_equal_widthpx == true:
				_image_widthpx.edit(_multi_widthpx)
			else:
				_image_widthpx.edit(-1)


func _load_folder() -> void:
	_unfocus_all_nodes()
	_load_config()
	MyNode.mouse_reset()
	_image_label.edit("%s items total" % _name_array.size())


func _on_node_edit(index: int) -> void:
	var node: View = _node_array[index]
	_config_file.set_value(_name_array[index], _info_keys[Info.POSX], node.position.x)
	_config_file.set_value(_name_array[index], _info_keys[Info.POSY], node.position.y)
	_config_file.set_value(_name_array[index], _info_keys[Info.FRAME], node.get_h_frame())
	_config_file.set_value(_name_array[index], _info_keys[Info.TIME], node.get_time())
	_config_file.set_value(_name_array[index], _info_keys[Info.TIME], node.get_time())
	_config_file.set_value(_name_array[index], _info_keys[Info.SCALE], node.get_scale_index())

	_image_label.edit_time(_node_array[index].get_time())
	_image_label.edit_scale(_node_array[index].get_scale().x)

	if _is_multi_selected == false:
		_image_hframes.edit(_node_array[index].get_h_frame())					# 1 image, show sizes
		_image_widthpx.edit(_node_array[index].get_width_px())
	else:
		if _is_equal_checked == false:											# check sizes
			_is_equal_checked = true
			await get_tree().process_frame

			_is_equal_hframes = true
			_is_equal_widthpx = true
			_multi_hframes = -1
			_multi_widthpx = -1

			for my_node in _node_array:
				if my_node.is_focused() == true:
					if _multi_hframes == -1:
						_multi_hframes = my_node.get_h_frame()
					elif _multi_hframes != my_node.get_h_frame():
						_is_equal_hframes = false

					if _multi_widthpx == -1:
						_multi_widthpx = my_node.get_width_px()
					elif _multi_widthpx != my_node.get_width_px():
						_is_equal_widthpx = false

			if _is_equal_hframes == true:
				_image_hframes.edit(_multi_hframes)								# equal sizes
			else:
				_image_hframes.edit(-1)											# unequal sizes

			if _is_equal_widthpx == true:
				_image_widthpx.edit(_multi_widthpx)
			else:
				_image_widthpx.edit(-1)

	_is_saved = false
	_save_config.call_deferred()


func _on_node_focus(index: int) -> void:
	if _is_shifting == false:
		_unfocus_all_nodes()
		_node_array[index].focus()
		_image_label.edit_time(_node_array[index].get_time())
		_image_label.edit_scale(_node_array[index].get_scale().x)
		_focus_index = index

		_image_label.edit(_name_array[index])
		_image_hframes.edit(_node_array[index].get_h_frame())
		_image_widthpx.edit(_node_array[index].get_width_px())

	elif _is_shifting == true:													# NOTE: SHIFT SELECT
		_is_equal_hframes = true
		_is_equal_widthpx = true
		_multi_hframes = -1
		_multi_widthpx = -1

		_image_hframes.my_hide()
		_image_widthpx.my_hide()

		var focus_count: int = 0
		for node in _node_array:
			if node.is_focused() == true:
				focus_count += 1

				if _multi_hframes == -1:
					_multi_hframes = node.get_h_frame()
				elif _multi_hframes != node.get_h_frame():
					_is_equal_hframes = false

				if _multi_widthpx == -1:
					_multi_widthpx = node.get_width_px()
				elif _multi_widthpx != node.get_width_px():
					_is_equal_widthpx = false

				if focus_count == 1:
					_focus_index = node.index
					_image_label.edit("%s" % [_name_array[node.index]])

				elif focus_count > 1:
					_image_label.edit("%s items selected" % focus_count)
					_is_multi_selected = true
					_focus_index = -1

		if focus_count == 1:
			_image_hframes.edit(_node_array[_focus_index].get_h_frame())		# 1 image, show sizes
			_image_widthpx.edit(_node_array[_focus_index].get_width_px())

		else:
			if _is_equal_hframes == true:
				_image_hframes.edit(_multi_hframes)								# equal sizes
			else:
				_image_hframes.edit(-1)											# unequal sizes

			if _is_equal_widthpx == true:
				_image_widthpx.edit(_multi_widthpx)
			else:
				_image_widthpx.edit(-1)


func _on_node_dragged(is_dragged: bool) -> void:
	for node in _node_array:
		node.multi_dragged(is_dragged)


func _on_image_label_submitted(text: String) -> void:
	if _focus_index == -1:
		return

	var new_name: String = text

	var old_file: String = _asset_path + _name_array[_focus_index]
	var new_file: String = _asset_path + new_name

	if _is_multi_selected == true:
		printerr("SHOULD NOT SAVE")
		return

	if old_file != new_file:
		while FileAccess.file_exists(new_file):
			new_name = new_name.left(-4) + "2.png"
			new_file = _asset_path + new_name

		DirAccess.rename_absolute(old_file, new_file)

		_config_file = ConfigFile.new()
		_config_file.load(_config_path)

		var value_old: int
		var section_old: String = _name_array[_focus_index]
		var section_new: String = new_name
		for info_str in _info_keys:
			value_old = int(str(_config_file.get_value(section_old, info_str)))
			_config_file.set_value(section_new, info_str, value_old)

		_config_file.erase_section(section_old)
		_is_saved = false
		_save_config()

		_all_names[_folder_index][_focus_index] = new_name
		_name_array[_focus_index] = new_name
		_image_label.edit("%s" % [new_name])


func _on_image_label_on_copy_pressed(text: String) -> void:
	if _focus_index == -1:
		return

	var file: String = text.split("/")[-1]
	text = text.left(-file.length())
	OS.shell_open("D:/Godot Projects/B Assets/A Asset Library/Assets/" + _folders.get_text() + "/" + text)


func _on_folder_open() -> void:
	if _is_multi_selected == true:
		return

	var asset_path: String = "res://Assets/%s/%s" % [_folders.get_text(), _image_label.get_text()]
	var image_name: String = asset_path.split("/")[-1]
	var folder_path: String = asset_path.replace(image_name, "")
	OS.shell_open(ProjectSettings.globalize_path(folder_path))


func _on_folders_changed(folder_index: int) -> void:
	if _focus_index == -1:
		_folder_index = folder_index
		_load_config()
		MyNode.mouse_reset()


func _on_image_sizes_submitted(type: ImageSizes.Type, my_size: float) -> void:
	for node in _node_array:
		if node.is_focused() == true:

			if type == ImageSizes.Type.HFRAMES:
				node.set_h_frame(int(my_size))

			if type == ImageSizes.Type.WIDTHPX:
				node.set_h_frame_by_pixel(my_size)


func _check_folders() -> void:
	var name_array: PackedStringArray = _folder_list
	var name_exist: Array[bool]
	name_exist.resize(_folder_list.size())

	var target_folder: String = "res://Assets/"
	var folder_array: PackedStringArray = ResourceLoader.list_directory(target_folder)

	var folder_index: int
	var folder_name: String
	var name_index: int

	for folder in folder_array:
		folder_index = int(folder.left(3))
		folder_name = folder.substr(4).left(-1)

		name_index = name_array.find(folder_name)

		if name_index == -1:
			printerr("ERROR: folder not in _name_array: " % [folder])
		else:
			name_exist[name_index] = true

		if folder_index != name_index:
			var old_folder: String = target_folder + folder
			var new_folder: String = "%s%03d %s/" % [target_folder, name_index, folder_name]
			DirAccess.rename_absolute(old_folder, new_folder)
			print("RENAME: \"%s\" to \"%03d %s\"" % [folder.left(-1), name_index, folder_name])

	var array_index: = -1
	for my_name in name_array:
		array_index += 1

		if name_exist[array_index] == false:
			name_index = name_array.find(folder_name)
			DirAccess.make_dir_recursive_absolute("%s%03d %s" % [target_folder, array_index, my_name])
			print("CREATED: %s%03d %s/" % [target_folder, array_index, my_name])

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()


func _on_autoplay_toggled(toggle: bool) -> void:
	_is_autoplay = toggle
	for node in _node_array:
		node.set_autoplay(_is_autoplay)

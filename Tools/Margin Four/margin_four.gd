@tool
class_name MarginFour
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _cell_size: Vector2i

@export var _margin_L: int
@export var _margin_R: int

@export var _margin_T: int
@export var _margin_B: int

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	for file_name in ResourceLoader.list_directory(target_path):
		if file_name.ends_with(".import") == true:								# remove .import files
			continue

		var file_texture: Texture2D = load(target_path + file_name) as Texture2D

		var old_image: Image = file_texture.get_image()
		var old_image_size: Vector2i = old_image.get_size()
		var cell_count: Vector2i = old_image_size / _cell_size

		var size_check: Vector2 = Vector2(old_image_size) / Vector2(_cell_size)
		if fmod(size_check.x, 1.0) != 0.0\
		|| fmod(size_check.y, 1.0) != 0.0:
			printerr("IMAGE NOT DIVISIBLE BY CELL SIZE: %s" % [file_name])

		var old_cell_size: Vector2i = _cell_size
		var new_cell_size: Vector2i = _cell_size + Vector2i(_margin_L + _margin_R, _margin_T + _margin_B)
		var new_image_size: Vector2i = cell_count * new_cell_size

		var new_image: = Image.create_empty(new_image_size.x, new_image_size.y, false, Image.FORMAT_RGBA8)
		var new_cell_position: Vector2i
		var old_cell_position: Vector2i

		for y in cell_count.y:
			for x in cell_count.x:

				if signf(_margin_L) == 1.0:										# NOTE: SPREAD
					new_cell_position.x = (x * new_cell_size.x) + _margin_L
					old_cell_position.x = (x * old_cell_size.x)

				elif signf(_margin_L) == -1.0:									# NOTE: COMPRESS
					new_cell_position.x = (x * new_cell_size.x)
					old_cell_position.x = (x * old_cell_size.x) - _margin_L

				else:
					new_cell_position.x = (x * new_cell_size.x)
					old_cell_position.x = (x * old_cell_size.x)

				if signf(_margin_T) == 1.0:
					new_cell_position.y = (y * new_cell_size.y) + _margin_T
					old_cell_position.y = (y * old_cell_size.y)

				elif signf(_margin_T) == -1.0:
					new_cell_position.y = (y * new_cell_size.y)
					old_cell_position.y = (y * old_cell_size.y) - _margin_T

				else:
					new_cell_position.y = (y * new_cell_size.y)
					old_cell_position.y = (y * old_cell_size.y)

				new_image.blend_rect(old_image,
					Rect2i(old_cell_position, old_cell_size),					# source rect
					new_cell_position											# target pos
				)

		var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: UPDATE SPRITE
		ResourceSaver.save(new_texture, result_path + file_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

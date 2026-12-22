@tool
class_name Flattener
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _cell_size: Vector2i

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
		var cell_size: Vector2i = _cell_size

		if _cell_size.x == 0:
			cell_size.x = old_image_size.x

		if _cell_size.y == 0:
			cell_size.y = old_image_size.y

		var cell_count: Vector2i = old_image_size / cell_size
		var cell_length: int = cell_count.x * cell_count.y

		var new_image: = Image.create_empty(cell_size.x * cell_length, cell_size.y, false, Image.FORMAT_RGBA8)

		var old_cell: Vector2i
		for index in cell_length:
			old_cell.x = index % cell_count.x
			old_cell.y = index / cell_count.x

			new_image.blend_rect(old_image,
				Rect2i(old_cell * cell_size, cell_size),						# source rect
				Vector2i(index * cell_size.x, 0)								# target pos
			)

		var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: SAVE SPRITE
		ResourceSaver.save(new_texture, result_path + file_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

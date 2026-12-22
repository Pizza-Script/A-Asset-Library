@tool
class_name SlicerY
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _y_size: int

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	for file_name in ResourceLoader.list_directory(target_path):
		if file_name.ends_with(".import") == true:								# remove .import files
			continue

		var file_path: String = target_path + file_name
		var file_texture: Texture2D = load(file_path) as Texture2D
		var file_image: Image = file_texture.get_image()
		var image_size: Vector2i = file_image.get_size()

		var size_check_y: float = float(image_size.y) / float(_y_size)
		if fmod(size_check_y, 1.0) != 0.0:
			printerr("IMAGE NOT DIVISIBLE BY CELL SIZE: %s" % [file_name])

		var cut_count: int = image_size.y / _y_size
		for y in cut_count:

			var new_pos: = Vector2i(0, y * _y_size)
			var new_size: = Vector2i(image_size.x, _y_size)

			var new_image: = Image.create_empty(image_size.x, _y_size, false, Image.FORMAT_RGBA8)
			new_image.blend_rect(file_image,
				Rect2i(new_pos, new_size),										# source rect
				Vector2i(0, 0)													# target pos
			)

			var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: UPDATE SPRITE
			var new_name: String = file_name.left(-4)
			var extension: String = file_name.right(4)
			new_name = "%s_%02d%s" % [new_name, y, extension]
			ResourceSaver.save(new_texture, result_path + new_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

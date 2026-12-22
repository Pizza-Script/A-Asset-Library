@tool
class_name Swapper
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _frames: Array[int] = [2, 0, 1, 3]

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

		var cut_size_y: int = image_size.y / _frames.size()
		var cut_count: int = image_size.y / cut_size_y
		var new_image: = Image.create_empty(image_size.x, image_size.y, false, Image.FORMAT_RGBA8)

		for cut_y in cut_count:
			var old_pos: = Vector2i(0, _frames[cut_y] * cut_size_y)
			var old_size: = Vector2i(image_size.x, cut_size_y)

			new_image.blend_rect(file_image,
				Rect2i(old_pos, old_size),										# source rect
				Vector2i(0, cut_y * cut_size_y)									# target pos
			)

		var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: UPDATE SPRITE
		ResourceSaver.save(new_texture, result_path + file_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

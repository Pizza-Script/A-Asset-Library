@tool
class_name Merger
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _name: String = ""

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	if _name.is_empty():
		printerr("NAME IS EMPTY")
		return

	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	var image_array: Array[Image]
	var file_array: PackedStringArray = ResourceLoader.list_directory(target_path)
	for file_name in file_array:
		if file_name.ends_with(".import") == true:								# remove .import files
			continue

		var file_texture: Texture2D = load(target_path + file_name) as Texture2D
		image_array.append(file_texture.get_image())

	var image_size_one: Vector2i = image_array[0].get_size()
	var image_size_new: Vector2i = image_size_one * Vector2i(image_array.size(), 1)
	var image_new: = Image.create_empty(image_size_new.x, image_size_new.y, false, Image.FORMAT_RGBA8)

	var index: int = -1
	for image in image_array:
		index += 1

		if image.get_size() != image_size_one:
			printerr("IMAGE NOT EQUAL IN SIZE SIZE: %s" % [file_array[index]])

		image_new.blend_rect(image, Rect2i(Vector2.ZERO, image_size_one), Vector2i(image_size_one.x * index, 0))

	var new_texture: = ImageTexture.create_from_image(image_new)			# NOTE: SAVE SPRITE
	ResourceSaver.save(new_texture, result_path + _name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

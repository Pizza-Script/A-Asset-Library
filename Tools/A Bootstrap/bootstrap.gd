@tool
class_name Bootstrap
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	for file_name in ResourceLoader.list_directory(target_path):
		if file_name.ends_with(".import") == true:								# remove .import files
			continue

		var file_texture: Texture2D = load(target_path + file_name) as Texture2D


		# var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: UPDATE SPRITE
		# ResourceSaver.save(new_texture, result_path + file_name)

	# var editor_interface = Engine.get_singleton(&"EditorInterface")
	# editor_interface.get_resource_filesystem().scan()


func _get_name_sizes(file_name: String) -> Vector2i:
	var file_sizes: = Vector2i.ZERO

	var name_sizes: String = file_name.left(-4)									# remove extension
	name_sizes = name_sizes.split("_")[-1]										# split by underscore
	var size_divider: int = name_sizes.find("x")								# name has sizes

	if size_divider != -1:
		file_sizes.x = name_sizes.left(size_divider).to_int()
		file_sizes.y = name_sizes.right(-size_divider).to_int()

	return file_sizes

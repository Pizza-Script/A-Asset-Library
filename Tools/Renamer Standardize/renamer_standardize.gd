@tool
class_name RenamerStandardize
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

		var extension: String = file_name.right(4)
		var base_name: String = file_name.left(-4)
		base_name = base_name.to_lower()										# remove capital letters
		base_name = base_name.replace(" ", "_")									# spaces to underscore
		base_name = base_name.replace("-", "_")									# dashes to underscore

		var new_name: String
		var sizes: String = base_name.split("_")[-1]
		var size_divider: int = sizes.find("x")
		if size_divider == -1:
			new_name = "%s%s" % [base_name, extension]

		else:
			var size_x: int = sizes.left(size_divider).to_int()
			var size_y: int = sizes.right(-size_divider).to_int()

			base_name = base_name.left(-sizes.length() - 1)
			new_name = "%s_%03dx%03d%s" % [base_name, size_x, size_y, extension]

		DirAccess.copy_absolute(target_path + file_name, result_path + new_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

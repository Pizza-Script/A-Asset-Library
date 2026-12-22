@tool
class_name FileExtractor
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	var folder_array: = ResourceLoader.list_directory(target_path)
	var folder_temp: PackedStringArray

	while folder_array.is_empty() == false:

		folder_temp.clear()
		for folder in folder_array:

			for file in ResourceLoader.list_directory(target_path + folder):
				if file.ends_with("/") == true:
					folder_temp.append(folder + file)
				else:
					DirAccess.copy_absolute(target_path + folder + file, result_path + file)

			folder_array.erase(folder)

		folder_array.append_array(folder_temp)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

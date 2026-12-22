@tool
class_name RenamerReplace
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _find: String
@export var _replace: String

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	for file_name in ResourceLoader.list_directory(target_path):
		if file_name.ends_with(".import") == true:								# remove .import files
			continue

		var file_name_new: String = file_name.replace(_find, _replace)
		DirAccess.copy_absolute(target_path + file_name, result_path + file_name_new)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

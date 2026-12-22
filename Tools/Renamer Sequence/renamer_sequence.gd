@tool
class_name RenamerSequence
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _base: String

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	var index: int = 0
	for file_name in ResourceLoader.list_directory(target_path):
		if file_name.ends_with(".import") == true:								# remove .import files
			continue

		var extension: String = file_name.right(4)
		var new_name: String = "%s_%02d%s" % [_base, index, extension]

		DirAccess.copy_absolute(target_path + file_name, result_path + new_name)
		index += 1

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

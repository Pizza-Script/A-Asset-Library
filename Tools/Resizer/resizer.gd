@tool
class_name Resizer
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _target_size: Vector2i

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

		if old_image_size.x > _target_size.x\
		|| old_image_size.y > _target_size.y:
			printerr("IMAGE LARGER THAN TARGET SIZE: %s" % [file_name])

		var new_image: = Image.create_empty(_target_size.x, _target_size.y, false, Image.FORMAT_RGBA8)
		var margin: Vector2 = _target_size - old_image_size
		var margin_half: Vector2i = margin / 2

		new_image.blend_rect(old_image,
			Rect2i(Vector2i.ZERO, old_image_size),								# source rect
			margin_half															# target pos
		)

		var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: UPDATE SPRITE
		ResourceSaver.save(new_texture, result_path + file_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

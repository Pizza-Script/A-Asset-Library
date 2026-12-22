@tool
class_name TrimmerX
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _x_size: int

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

		var size_check_x: float = float(image_size.x) / float(_x_size)
		if fmod(size_check_x, 1.0) != 0.0:
			printerr("IMAGE NOT DIVISIBLE BY CELL SIZE: %s" % [file_name])

		var cell_size: Vector2i = Vector2i(_x_size, image_size.y)
		var cell_count: Vector2i = image_size / cell_size

		var pixel_x: int
		var pixel_y: int
		var pixel: Color

		var empty_count: int = 0
		var is_empty: bool = true

		for y in cell_count.y:
			for x in cell_count.x:

				is_empty = true
				for cell_y in cell_size.y:
					for cell_x in cell_size.x:
						pixel_x = (x * cell_size.x) + cell_x
						pixel_y = (y * cell_size.y) + cell_y
						pixel = file_image.get_pixel(pixel_x, pixel_y)

						if pixel.is_equal_approx(Color(0.0, 0.0, 0.0, 0.0)) == false \
						&& is_equal_approx(pixel.a, 0.0) == false:				# BUG: 0.0 alpha pixel w/ color
							is_empty = false

				if is_empty == true:
					empty_count += 1

		var new_size_x: int = (cell_count.x - empty_count) * cell_size.x
		var new_image: = Image.create_empty(new_size_x, image_size.y, false, Image.FORMAT_RGBA8)
		new_image.blend_rect(file_image, Rect2i(0, 0, new_size_x, image_size.y), Vector2i(0, 0))

		var new_texture: = ImageTexture.create_from_image(new_image)			# NOTE: SAVE SPRITE
		ResourceSaver.save(new_texture, result_path + file_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()

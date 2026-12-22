@tool
class_name SliceYTrimX
extends Node2D

@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export var _x_size: int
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

		file_name = _standardize_name(file_name)								# NOTE: STANDARDIZE
																				# NOTE: NAME SIZES
		var name_sizes: String = file_name.left(-4)								# remove extension
		name_sizes = name_sizes.split("_")[-1]									# split by underscore
		var size_divider: int = name_sizes.find("x")							# name has sizes
		if size_divider != -1:
			_x_size = name_sizes.left(size_divider).to_int()
			_y_size = name_sizes.right(-size_divider).to_int()

		var size_check_y: float = float(image_size.y) / float(_y_size)			# NOTE: SIZE CHECKS
		if fmod(size_check_y, 1.0) != 0.0:
			printerr("IMAGE NOT DIVISIBLE BY CELL Y SIZE: %s" % [file_name])

		var size_check_x: float = float(image_size.x) / float(_x_size)
		if fmod(size_check_x, 1.0) != 0.0:
			printerr("IMAGE NOT DIVISIBLE BY CELL X SIZE: %s" % [file_name])

		var cell_count: Vector2i = image_size / Vector2i(_x_size, _y_size)

		var pixel_x: int
		var pixel_y: int
		var pixel: Color

		for y in cell_count.y:													# NOTE: EMPTY CHECKS
			var empty_count: int = 0
			var is_empty: bool = true
			for x in cell_count.x:

				is_empty = true
				for cell_y in _y_size:
					for cell_x in _x_size:
						pixel_x = (x * _x_size) + cell_x
						pixel_y = (y * _y_size) + cell_y
						pixel = file_image.get_pixel(pixel_x, pixel_y)

						if pixel.is_equal_approx(Color(0.0, 0.0, 0.0, 0.0)) == false \
						&& is_equal_approx(pixel.a, 0.0) == false:				# BUG: 0.0 alpha pixel w/ color
							is_empty = false

				if is_empty == true:
					empty_count += 1

			var new_pos: = Vector2i(0, y * _y_size)								# NOTE: CREATE IMAGES
			var new_size_x: int = (cell_count.x - empty_count) * _x_size
			var new_size: = Vector2i(new_size_x, _y_size)
			var new_image: = Image.create_empty(new_size_x, _y_size, false, Image.FORMAT_RGBA8)

			new_image.blend_rect(file_image,
				Rect2i(new_pos, new_size),										# source rect
				Vector2i(0, 0)													# target pos
			)

			var new_texture: = ImageTexture.create_from_image(new_image)		# NOTE: UPDATE SPRITE
			var new_name: String = file_name.left(-4)
			var extension: String = file_name.right(4)

			if size_divider == -1:
				new_name = "%s_%02d%s" % [new_name, y, extension]
			elif cell_count.y == 1:												# has dimentions (single)
				new_name = new_name.left(-name_sizes.length() - 1)
				new_name = "%s_%03dx%03d%s" % [new_name, _x_size, _y_size, extension]
			elif size_divider != -1:											# has dimentions (multi)
				new_name = new_name.left(-name_sizes.length() - 1)
				new_name = "%s_%02d_%03dx%03d%s" % [new_name, y, _x_size, _y_size, extension]

			ResourceSaver.save(new_texture, result_path + new_name)

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()


func _standardize_name(file_name: String) -> String:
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

	return new_name

@tool
class_name Smallburg
extends Node2D

enum Base
{
	ARMOR,
	BODY,
	CLOTH,
	HAIR,
}


@export var _target_folder: String = "Target"
@export var _result_folder: String = "Result"

@export_tool_button("Edit", "ImportCheck") var edit = _edit


func _edit() -> void:
	var target_path: String = get_script().get_path().get_base_dir() + "/" + _target_folder + "/"
	var result_path: String = get_script().get_path().get_base_dir() + "/" + _result_folder + "/"

	var all_folders: PackedStringArray = ResourceLoader.list_directory(target_path)
	var base_folders: PackedStringArray
	var base_name: String

	var body_files: PackedStringArray
	var body_path: String
	var body: Image
	var body_size: Vector2i

	var hair_files: PackedStringArray
	var hair_path: String
	var hair: Image

	var armor_folders: PackedStringArray
	var armor_files: PackedStringArray
	var armor_path: String

	var armor_a: Image
	var armor_b: Image
	var armor_c: Image

	var cloth_folders: PackedStringArray
	var cloth_files: PackedStringArray
	var cloth_path: String

	var new_mage: Image
	var new_knight: Image
	var new_rogue: Image

	for folder in all_folders:
		base_name = folder.left(-1)												# e.g: idle
		base_folders = ResourceLoader.list_directory(target_path + folder)		# armor, body, cloth, hair

		# NOTE: BODY
		body_files = ResourceLoader.list_directory(target_path + folder + base_folders[Base.BODY])	# body
		body_path = target_path + folder + base_folders[Base.BODY] + body_files[2]					# [2] light
		body = (load(body_path) as Texture2D).get_image()
		body_size = body.get_size()

		new_mage = Image.create_empty(body_size.x, body_size.y, false, Image.FORMAT_RGBA8)			# NEW IMAGES
		new_knight = Image.create_empty(body_size.x, body_size.y, false, Image.FORMAT_RGBA8)
		new_rogue = Image.create_empty(body_size.x, body_size.y, false, Image.FORMAT_RGBA8)

		new_mage.blend_rect(body, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))					# BODY
		new_knight.blend_rect(body, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))
		new_rogue.blend_rect(body, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

		# NOTE: HAIR
		hair_files = ResourceLoader.list_directory(target_path + folder + base_folders[Base.HAIR])	# hair
		hair_path = target_path + folder + base_folders[Base.HAIR] + hair_files[6] # [3] long / [6] short
		hair_files = ResourceLoader.list_directory(hair_path)
		hair_path += hair_files[1]												# [1] black
		hair = (load(hair_path) as Texture2D).get_image()

		# NOTE: ARMOR
		armor_folders = ResourceLoader.list_directory(target_path + folder + base_folders[Base.ARMOR])
		armor_folders = ["legs/", "chest/", "hands/", "head/", "paldrons/"]
			# manual rearrange for hair

		for armor_folder in armor_folders:

			armor_path = target_path + folder + base_folders[Base.ARMOR] + armor_folder
			armor_files = ResourceLoader.list_directory(armor_path)
			# print(armor_files)

			if armor_folder == "head/":											# apply hair before head
				new_mage.blend_rect(hair, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))
				new_knight.blend_rect(hair, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))
				new_rogue.blend_rect(hair, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

			if armor_folder == "hands/" || armor_folder == "paldrons/":			# knight / rogue
				armor_a = (load(armor_path + armor_files[0]) as Texture2D).get_image()
				armor_b = (load(armor_path + armor_files[1]) as Texture2D).get_image()

				new_knight.blend_rect(armor_a, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))
				new_rogue.blend_rect(armor_b, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

			else:
				armor_a = (load(armor_path + armor_files[0]) as Texture2D).get_image()
				armor_b = (load(armor_path + armor_files[1]) as Texture2D).get_image()
				armor_c = (load(armor_path + armor_files[2]) as Texture2D).get_image()

				new_mage.blend_rect(armor_a, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))
				new_knight.blend_rect(armor_b, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))
				new_rogue.blend_rect(armor_c, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

		var mage_texture: = ImageTexture.create_from_image(new_mage)				# NOTE: SAVE SPRITES
		ResourceSaver.save(mage_texture, result_path + base_name + "_mage.png")

		var knight_texture: = ImageTexture.create_from_image(new_knight)
		ResourceSaver.save(knight_texture, result_path + base_name + "_knight.png")

		var rogue_texture: = ImageTexture.create_from_image(new_rogue)
		ResourceSaver.save(rogue_texture, result_path + base_name + "_rogue.png")




		# NOTE: CLOTHES
		var new_other: = Image.create_empty(body_size.x, body_size.y, false, Image.FORMAT_RGBA8)
		new_other.blend_rect(body, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

		cloth_folders = ResourceLoader.list_directory(target_path + folder + base_folders[Base.CLOTH])
		cloth_folders = ["shoes/", "legs/", "chest/", "full_body/", "accessories/"]
			# manual rearrange for hair

		for cloth_folder in cloth_folders:
			cloth_path = target_path + folder + base_folders[Base.CLOTH] + cloth_folder
			cloth_files = ResourceLoader.list_directory(cloth_path)
			# print(cloth_files)

			if cloth_folder == "shoes/":
				var shoes: = (load(cloth_path + cloth_files[1]) as Texture2D).get_image() # [1] black
				new_other.blend_rect(shoes, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

			elif cloth_folder == "legs/":
				cloth_path += cloth_files[0]									# [0] pants
				cloth_files = ResourceLoader.list_directory(cloth_path)

				var pants: = (load(cloth_path + cloth_files[1]) as Texture2D).get_image() # [1] black
				new_other.blend_rect(pants, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

			elif cloth_folder == "chest/":
				cloth_path += cloth_files[0]									# [0] jackets
				cloth_files = ResourceLoader.list_directory(cloth_path)

				var jacket: = (load(cloth_path + cloth_files[1]) as Texture2D).get_image() # [1] black
				new_other.blend_rect(jacket, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

			elif cloth_folder == "accessories/":
				if cloth_files.size() < 2:
					continue

				cloth_path += cloth_files[1]									# [1] ties
				cloth_files = ResourceLoader.list_directory(cloth_path)

				var ties: = (load(cloth_path + cloth_files[1]) as Texture2D).get_image() # [1] blue
				new_other.blend_rect(ties, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

		new_other.blend_rect(hair, Rect2i(Vector2.ZERO, body_size), Vector2i(0, 0))

		var other_texture: = ImageTexture.create_from_image(new_other)				# NOTE: SAVE
		ResourceSaver.save(other_texture, result_path + base_name + "_other.png")

	var editor_interface = Engine.get_singleton(&"EditorInterface")
	editor_interface.get_resource_filesystem().scan()



# WHY NOTES
"""
Body animation > Weapons > Shoes > Legs > Chest > Hands > Hairstyles > Head armour > Paldrons

character_body
	> armor (mage, knight, rogue)
	> legs
	> chest
	> hands
			> hairstyles
	> head
	> paldrons


	> clothes (OTHER)
	> shoes
	> legs
	> chest
	> accessories
	? full_body


# TARGET: simplify colors
	> 1 body - [2] idle_body_light
	> 1 hair - [6] short + [1] black

	> 1 shoes - [1] black


# WHY
	* full_body vs fullbody

	* empty folders
		> push
		> all tool_

	* HAS NO TIES
		> hit/clothes/accessories
		> walk/clothes/accessories

	# deathblast > armor > character_deathblastl [MISPELLING]
	# has dust (run, jump)
	# hit character_body is green (NOT orc_green)
	# HAS NO ALL
		# hit
		# deathblast
		# deathfall
	# deathfall has no bald !!!
"""

# class_name MyCore																# all about initial settings
extends Node

const TARGET_FPS: int = 144

const WINDOW_SIZE: Vector2 = Vector2(1280, 720)
	#  (160, 090) = [10 x 05.625]		[quarter]								# 16 : 9 [16px]
	#  (320, 180) = [20 x 11.250]		[half screen]
	#  (640, 360) = [40 x 22.500]		[default]
	# (1280, 720) = [80 x 45]			[full screen]

const VIEWPORT_SIZE: Vector2 = Vector2(1280, 720)
	# Vector2(160, 90), Vector2(320, 180), Vector2(640, 360)
	# Vector2(1280, 720), Vector2(2560, 1440), Vector2(5120, 2880)
	# Vector2(1920, 1080), Vector2(3840, 2160), Vector2(5760, 3240)				# fullscreen only

const WORLD_SIZE: Vector2 = VIEWPORT_SIZE										# TODO: must edit MyCamera code


func _ready() -> void:
	if get_parent().name != "root":
		return

	if get_viewport().get_visible_rect().size == WORLD_SIZE:					# viewport size
		Engine.max_fps = TARGET_FPS
		_add_input_map()
		_sub_input_map()
		return

	ProjectSettings.set_setting("display/window/size/window_width_override", WINDOW_SIZE.x)			# window width
	ProjectSettings.set_setting("display/window/size/window_height_override", WINDOW_SIZE.y)		# window height
	ProjectSettings.set_setting("display/window/size/viewport_width", VIEWPORT_SIZE.x)				# viewport width
	ProjectSettings.set_setting("display/window/size/viewport_height", VIEWPORT_SIZE.y)				# viewport height

	ProjectSettings.set_setting("display/window/stretch/mode", "canvas_items")							# canvas_items / viewport
	ProjectSettings.set_setting("display/window/stretch/scale_mode", "integer")						# scale mode - integer
	ProjectSettings.set_setting("display/window/size/resizable", false)								# resizable

	ProjectSettings.set_setting("rendering/textures/canvas_textures/default_texture_filter", "0") 	# texture filter - nearest
	ProjectSettings.set_setting("rendering/environment/defaults/default_clear_color", Color("3a4466")) # default clear color

	ProjectSettings.set_setting("debug/gdscript/warnings/integer_division", "ignore")
	ProjectSettings.save()														# save


func _add_input_map() -> void:
	var keys: Dictionary[String, Array] = {
		"ui_up": 	[KEY_W],
		"ui_left": 	[KEY_A],
		"ui_down": 	[KEY_S],
		"ui_right": [KEY_D],
	}

	var my_event: InputEventKey
	for action in keys:
		if not InputMap.has_action(action):										# add action (if not existing)
			InputMap.add_action(action)

		for key in keys[action] as Array[Key]:									# add event to action
			my_event = InputEventKey.new()										# passed by reference
			my_event.keycode = key
			InputMap.action_add_event(action, my_event)


func _sub_input_map() -> void:													# seperated for twin-stick shooters
	var keys: Dictionary[String, Array] = {
		"ui_up": 	[KEY_UP],
		"ui_left": 	[KEY_LEFT],
		"ui_down": 	[KEY_DOWN],
		"ui_right": [KEY_RIGHT],
	}

	var my_event: InputEventKey
	for action in keys:
		if not InputMap.has_action(action):
			InputMap.add_action(action)

		for key in keys[action] as Array[Key]:
			my_event = InputEventKey.new()
			my_event.keycode = key
			InputMap.action_erase_event(action, my_event)

@tool
extends Control
class_name _LevelManage

var plugin: EditorPlugin

var engine_control: Control
var window_create_level: _WinCreateLevel = load("res://addons/Game-Level-Tools/nodes/create_level.tscn").instantiate()
var window_create_category: Window = load("res://addons/Game-Level-Tools/nodes/create_category.tscn").instantiate()

var level_base_path: String = "res://assets/game/loops/loop_base.tscn"
var level_directory: String = "res://assets/game/loops/"
var level_array: Array[Node3D] = []

var categories_array: Array[String] = []

var play: bool = false

var actual_category: String = ""

@onready var categories_container: HBoxContainer = $CategoriesPanel/ScrollContainer/CategoriesContainer
@onready var level_container: VBoxContainer = $LevelPanel/ScrollContainer/LevelContainer

func _exit_tree() -> void:
	engine_control = null
	window_create_level.queue_free()
	for item in level_array:
		item.queue_free()
	level_array.clear()

func _ready() -> void:
	window_create_level.level_manage = self
	if Engine.is_editor_hint():
		engine_control = EditorInterface.get_base_control()
		$LevelPanel/ScrollContainer/LevelContainer/AddLevel.icon = engine_control.get_theme_icon("Add","EditorIcons")
		EditorInterface.get_resource_filesystem().filesystem_changed.connect(categories_scan)
		categories_scan()

func _process(_delta: float) -> void:
	if Engine.is_editor_hint():
		verify_scene_open(EditorInterface.get_edited_scene_root())

func verify_base_dir() -> void:
	for item in DirAccess.get_files_at(level_directory):
		if item.find(".tscn"):
			var button: Button = Button.new()
			button.text = "[NONE]"
			button.pressed.connect(switch_category.bind(""))
			categories_container.add_child(button, false, Node.INTERNAL_MODE_FRONT)
			break

func verify_scene_open(node: Node) -> void:
	for item in range(level_array.size()):
		if node:
			level_container.get_child(item, true).get_child(0).disabled = (
				level_array[item].scene_file_path == node.scene_file_path
				)
		else:
			level_container.get_child(item, true).get_child(0).disabled = false

func update_list() -> void:
	if level_array.size() > 0:
		level_array.clear()
	if level_container.get_children(true).size() > 1:
		for item in level_container.get_children(true):
			if not item.name == "AddLevel":
				item.queue_free()
	for item in DirAccess.get_files_at(level_directory + actual_category):
		if actual_category == "":
			level_array.append(load(level_directory + item).instantiate())
		else:
			level_array.append(load(level_directory + actual_category + "/" + item).instantiate())
	for level in level_array:
		var h_box: HBoxContainer = HBoxContainer.new()
		var button_open: Button = Button.new()
		var button_play: Button = Button.new()
		button_open.pressed.connect(open_scene.bind(level))
		button_play.pressed.connect(play_scene.bind(level))
		button_open.text = level.name
		button_open.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		if Engine.is_editor_hint():
			button_play.icon = engine_control.get_theme_icon("Play","EditorIcons")
		h_box.add_child(button_open)
		h_box.add_child(button_play)
		level_container.add_child(h_box,false,Node.INTERNAL_MODE_FRONT)

func open_scene(level: Node3D) -> void:
	EditorInterface.inspect_object(level)
	verify_scene_open(level)
	EditorInterface.open_scene_from_path(level.scene_file_path)

func play_scene(level: Node3D) -> void:
	EditorInterface.play_custom_scene(level.scene_file_path)
	
func create_level(level_name: String, level_base: String, level_path: String) -> void:
	if not DirAccess.get_files_at(level_directory).has(level_path.get_file()): 
		if not ResourceSaver.save(load(level_base), level_path):
			var new_level: PackedScene = load(level_path)
			var level_instance: Node3D = new_level.instantiate()
			level_instance.name = level_name
			new_level.pack(level_instance)
			ResourceSaver.save(new_level)
			open_scene(level_instance)
			update_list()
		else:
			printerr("Failed in create new level")
	else:
		printerr("The ",level_path.get_file(), " is already exists")
		
func create_category(category_name: String) -> void:
	DirAccess.make_dir_absolute(level_directory + category_name + "/")
	EditorInterface.get_resource_filesystem().scan()
	categories_scan()
	
func categories_scan() -> void:
	if categories_array.size() > 0:
		categories_array.clear()
	if categories_container.get_children(true).size() > 1:
		for item in categories_container.get_children(true):
			if not item.name == "AddCategory":
				item.queue_free()
	verify_base_dir()
	for i in DirAccess.get_directories_at(level_directory):
		if DirAccess.get_directories_at(level_directory + i + "/").size() < 1 or \
		DirAccess.get_files_at(level_directory + i + "/").size() > 0:
			var button: Button = Button.new()
			categories_array.append(str(i))
			button.text = i.capitalize()
			button.pressed.connect(switch_category.bind(i))
			categories_container.add_child(button, false, Node.INTERNAL_MODE_FRONT)
		else:
			for ii in DirAccess.get_directories_at(level_directory + i + "/"):
				var button: Button = Button.new()
				categories_array.append(str(i + "/" + ii))
				button.text = str(i.capitalize() + "/" + ii.capitalize())
				button.pressed.connect(switch_category.bind(i + "/" + ii))
				categories_container.add_child(button, false, Node.INTERNAL_MODE_FRONT)
	verify_tabs_category()
	update_list()

func verify_tabs_category() -> void:
	for item: Button in categories_container.get_children(true):
		if not item.name == "AddCategory" and not item.text == "[NONE]":
			item.flat = (item.text.capitalize() != actual_category.capitalize())
		if item.text == "[NONE]":
			item.flat = !(actual_category == "")

func switch_category(category_name: String) -> void:
	actual_category = category_name
	verify_tabs_category()
	update_list()

func _on_add_level_pressed() -> void:
	add_child(window_create_level)
	window_create_level.level_name.text = ""
	window_create_level.level_base.text = level_base_path
	window_create_level.level_path.text = level_directory
	
	window_create_level.level_category.clear()
	for id in range(categories_array.size()):
		window_create_level.level_category.add_item(categories_array[id], id)
		var idx: int = window_create_level.level_category.get_item_index(id)
		window_create_level.level_category.set_item_metadata(idx, categories_array[id])
	window_create_level.level_category.add_item("[NONE]")
	window_create_level.popup_centered()

func _on_add_category_pressed() -> void:
	add_child(window_create_category)
	window_create_category.popup_centered()

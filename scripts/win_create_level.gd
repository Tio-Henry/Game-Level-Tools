@tool
extends Window
class_name _WinCreateLevel

@onready var level_name: LineEdit = $Control/MarginContainer/VBoxContainer/LevelName/LineEdit
@onready var level_base: LineEdit = $Control/MarginContainer/VBoxContainer/LevelBase/LineEdit
@onready var level_path: LineEdit = $Control/MarginContainer/VBoxContainer/LevelPath/LineEdit
@onready var level_category: OptionButton = $Control/MarginContainer/VBoxContainer/LevelCategory/OptionButton

var level_manage: _LevelManage

func close_window() -> void:
	self.hide()
	level_manage.call_deferred("remove_child", self) 

func _ready() -> void:
	print("aas")

func _process(_delta: float) -> void:
	$Control/MarginContainer/VBoxContainer/HBoxContainer/CreateBtn.disabled = (
		level_name.text == "" or \
		level_base.text == "" or \
		not FileAccess.file_exists(level_base.text) or \
		level_path.text == "" or \
		not DirAccess.dir_exists_absolute(level_path.text.get_base_dir()) or \
		FileAccess.file_exists(level_path.text)
	)

func _on_create_btn_pressed() -> void:
	level_manage.create_level(level_name.text, level_base.text, level_path.text)
	close_window()

func _on_level_name_text_changed(new_text: String) -> void:
	if level_category.get_selected_metadata() != null:
		level_path.text = level_manage.level_directory + level_category.get_selected_metadata() + "/" + new_text.to_snake_case() + ".tscn"
	else:
		level_path.text = level_manage.level_directory + new_text.to_snake_case() + ".tscn"

func _on_option_button_item_selected(_index: int) -> void:
	if level_category.get_selected_metadata() != null:
		level_path.text = level_manage.level_directory + level_category.get_selected_metadata() + "/" + level_name.text.to_snake_case() + ".tscn"
	else:
		level_path.text = level_manage.level_directory + level_name.text.to_snake_case() + ".tscn"

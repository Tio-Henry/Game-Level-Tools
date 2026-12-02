@tool
extends Window

@onready var category_name: LineEdit = $Control/MarginContainer/VBoxContainer/CategoryName/LineEdit

func close_window() -> void:
	self.hide()
	$"../".call_deferred("remove_child", self) 

func _process(_delta: float) -> void:
	$Control/MarginContainer/VBoxContainer/HBoxContainer/CreateBtn.disabled = (
		category_name.text == "" or \
		DirAccess.dir_exists_absolute($"../".level_directory + category_name.text.to_snake_case())
	)

func _on_create_btn_pressed() -> void:
	$"../".create_category(category_name.text.to_snake_case())
	close_window()

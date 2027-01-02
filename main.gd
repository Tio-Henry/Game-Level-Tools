@tool
extends EditorPlugin


var ps_level_base_path: String = "game_level_tools/levels/base_path"
var ps_level_directory: String = "game_level_tools/levels/directory"
var ps_assets_directory: String = "game_level_tools/assets/directory"

var dock: Control = preload("res://addons/Game-Level-Tools/interfaces/tools.tscn").instantiate()
var level_manage: _LevelManage = preload("res://addons/Game-Level-Tools/interfaces/level_manage.tscn").instantiate()
var filesystem: EditorFileSystem = EditorInterface.get_resource_filesystem()

func _enter_tree() -> void:
#region ProjectSettings
#region Assets Options
	if not ProjectSettings.has_setting(ps_assets_directory):
		ProjectSettings.set_setting(ps_assets_directory,"res://")
	ProjectSettings.set_initial_value(ps_assets_directory,"res://")
	ProjectSettings.add_property_info({
		"name": ps_assets_directory,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_DIR
	})
#endregion
#region Level Options
	if not ProjectSettings.has_setting(ps_level_base_path):
		ProjectSettings.set_setting(ps_level_base_path,"res://")
	ProjectSettings.set_initial_value(ps_level_base_path,"res://")
	ProjectSettings.add_property_info({
		"name": ps_level_base_path,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE_PATH,
		"hint_string": "*.tscn"
	})
	
	if not ProjectSettings.has_setting(ps_level_directory):
		ProjectSettings.set_setting(ps_level_directory,"res://")
	ProjectSettings.set_initial_value(ps_level_directory,"res://")
	ProjectSettings.add_property_info({
		"name": ps_level_directory,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_DIR
	})
#endregion
#endregion

	filesystem.filesystem_changed.connect(level_manage.update_list)
	project_settings_changed.connect(update_path)
	add_control_to_bottom_panel(dock,"Level Tools")
	add_control_to_dock(EditorPlugin.DOCK_SLOT_LEFT_BR,level_manage)
	update_path()
	
func _exit_tree() -> void:
	remove_control_from_bottom_panel(dock)
	dock.queue_free()
	dock = null
	filesystem.filesystem_changed.disconnect(level_manage.update_list)
	remove_control_from_docks(level_manage)
	level_manage.queue_free()
	level_manage = null

func update_path() -> void:
	if level_manage.level_base_path != ProjectSettings.get_setting(ps_level_base_path) or \
	level_manage.level_directory != str(ProjectSettings.get_setting(ps_level_directory) + "/"):
		level_manage.level_base_path = ProjectSettings.get_setting(ps_level_base_path)
		level_manage.level_directory = ProjectSettings.get_setting(ps_level_directory) + "/"
		level_manage.categories_scan()
		level_manage.update_list()

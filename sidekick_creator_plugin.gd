@tool
# Main addon class, handles settings
class_name SidekickCreatorPlugin extends EditorPlugin

var import_plugin: SidekickCreatorScenePostImportPlugin

func _enter_tree():
	import_plugin = SidekickCreatorScenePostImportPlugin.new()
	add_scene_post_import_plugin(import_plugin)

	# Directory with the Sidekick assets
	if not ProjectSettings.has_setting(SidekickDefs.SETTING_SIDEKICK_ROOT_DIR):
		ProjectSettings.set_setting(SidekickDefs.SETTING_SIDEKICK_ROOT_DIR, SidekickDefs.SETTING_SIDEKICK_ROOT_DIR_DEFAULT)
	ProjectSettings.add_property_info({
		"name": SidekickDefs.SETTING_SIDEKICK_ROOT_DIR,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_DIR,
	})
	ProjectSettings.set_initial_value(SidekickDefs.SETTING_SIDEKICK_ROOT_DIR, SidekickDefs.SETTING_SIDEKICK_ROOT_DIR_DEFAULT)
	# TODO: support changing this
	ProjectSettings.set_as_internal(SidekickDefs.SETTING_SIDEKICK_ROOT_DIR, true)

	# Where to save characters
	if not ProjectSettings.has_setting(SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR):
		ProjectSettings.set_setting(SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR, SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR_EFAULT)
	ProjectSettings.add_property_info({
		"name": SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_DIR,
	})
	ProjectSettings.set_initial_value(SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR, SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR_EFAULT)

	# Name of the Skeleton3D to generate
	if not ProjectSettings.has_setting(SidekickDefs.SETTING_SKELETON_NAME):
		ProjectSettings.set_setting(SidekickDefs.SETTING_SKELETON_NAME, SidekickDefs.SETTING_SKELETON_NAME_DEFAULT)
	ProjectSettings.add_property_info({
		"name": SidekickDefs.SETTING_SKELETON_NAME,
		"type": TYPE_STRING,
	})
	ProjectSettings.set_initial_value(SidekickDefs.SETTING_SKELETON_NAME, SidekickDefs.SETTING_SKELETON_NAME_DEFAULT)

	# Enable the use of a Bone Map when importing the skeleton
	if not ProjectSettings.has_setting(SidekickDefs.SETTING_BONE_MAP_APPLY):
		ProjectSettings.set_setting(SidekickDefs.SETTING_BONE_MAP_APPLY, false)
	ProjectSettings.add_property_info({
		"name": SidekickDefs.SETTING_BONE_MAP_APPLY,
		"type": TYPE_BOOL,
	})
	ProjectSettings.set_initial_value(SidekickDefs.SETTING_BONE_MAP_APPLY, false)

	# A Bone Map to apply
	if not ProjectSettings.has_setting(SidekickDefs.SETTING_BONE_MAP):
		ProjectSettings.set_setting(SidekickDefs.SETTING_BONE_MAP, SidekickDefs.SETTING_BONE_MAP_DEFAULT)
	ProjectSettings.add_property_info({
		"name": SidekickDefs.SETTING_BONE_MAP,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.res,*.tres",
	})
	ProjectSettings.set_initial_value(SidekickDefs.SETTING_BONE_MAP, SidekickDefs.SETTING_BONE_MAP_DEFAULT)

func _exit_tree():
	remove_scene_post_import_plugin(import_plugin)

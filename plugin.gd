@tool
class_name SidekickCreatorPlugin extends EditorPlugin

var import_plugin: SidekickCreatorScenePostImportPlugin

const SETTING_BONE_MAP: String = "addons/sidekick_creator/bone_map"
const SETTIG_BONE_MAP_DEFAULT: String = "res://addons/sidekick_creator/sidekick_bone_map.tres"

const SETTING_SKELETON_NAME: String = "addons/sidekick_creator/skeleton_name"
const SETTING_SKELETON_NAME_DEFAULT: String = "GeneralSkeleton"

const SETTING_SIDEKICK_ROOT: String = "addons/sidekick_creator/sidekick_root"
const SETTING_SIDEKICK_ROOT_DEFAULT: String = "res://Assets/Synty/SidekickCharacters/"

func _enter_tree():
	import_plugin = SidekickCreatorScenePostImportPlugin.new()
	add_scene_post_import_plugin(import_plugin)

	if not ProjectSettings.has_setting(SETTING_BONE_MAP):
		ProjectSettings.set_setting(SETTING_BONE_MAP, SETTIG_BONE_MAP_DEFAULT)
	ProjectSettings.add_property_info({
		"name": SETTING_BONE_MAP,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_FILE,
		"hint_string": "*.res,*.tres",
#		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_EDITOR,
	})
	ProjectSettings.set_initial_value(SETTING_BONE_MAP, SETTIG_BONE_MAP_DEFAULT)

	if not ProjectSettings.has_setting(SETTING_SKELETON_NAME):
		ProjectSettings.set_setting(SETTING_SKELETON_NAME, SETTING_SKELETON_NAME_DEFAULT)
	ProjectSettings.add_property_info({
		"name": SETTING_SKELETON_NAME,
		"type": TYPE_STRING,
#		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_EDITOR
	})
	ProjectSettings.set_initial_value(SETTING_SKELETON_NAME, SETTING_SKELETON_NAME_DEFAULT)

	if not ProjectSettings.has_setting(SETTING_SIDEKICK_ROOT):
		ProjectSettings.set_setting(SETTING_SIDEKICK_ROOT, SETTING_SIDEKICK_ROOT_DEFAULT)
	ProjectSettings.add_property_info({
		"name": SETTING_SIDEKICK_ROOT,
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_DIR,
#		"usage": PROPERTY_USAGE_DEFAULT | PROPERTY_USAGE_EDITOR
	})
	ProjectSettings.set_initial_value(SETTING_SIDEKICK_ROOT, SETTING_SIDEKICK_ROOT_DEFAULT)

func _exit_tree():
	remove_scene_post_import_plugin(import_plugin)

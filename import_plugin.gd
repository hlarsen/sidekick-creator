@tool
class_name SidekickCreatorScenePostImportPlugin extends EditorScenePostImportPlugin

var path: String

func _pre_process(scene: Node) -> void:
	if not path.begins_with(ProjectSettings.get_setting(SidekickCreatorPlugin.SETTING_SIDEKICK_ROOT)):
		return

	var subresources: Dictionary = get_option_value("_subresources")
	var opt = subresources.get_or_add("nodes", {}).get_or_add("PATH:Skeleton3D", {})

	opt["retarget/bone_map"] = load(ProjectSettings.get_setting(SidekickCreatorPlugin.SETTING_BONE_MAP))
#	opt["retarget/remove_tracks/unmapped_bones"] = 1    # 0 None, 1 Remove, 2 External Library

	opt["retarget/bone_renamer/unique_node/skeleton_name"] = ProjectSettings.get_setting(SidekickCreatorPlugin.SETTING_SKELETON_NAME)
#	opt["retarget/bone_renamer/unique_node/make_unique"] = false

func _post_process(scene: Node) -> void:
	path = ""

func _get_import_options(p_path: String) -> void:
	path = p_path

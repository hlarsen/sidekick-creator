@tool
class_name SidekickCharacter extends Node3D

@export_tool_button("Randomize", "RandomNumberGenerator") var _btn_randomize: Callable = randomize
@export_tool_button("Randomize Head", "RandomNumberGenerator") var _btn_rand_head: Callable = randomize_head
@export_tool_button("Randomize Upper", "RandomNumberGenerator") var _btn_rand_upper: Callable = randomize_upper
@export_tool_button("Randomize Lower", "RandomNumberGenerator") var _btn_rand_lower: Callable = randomize_lower
@export_tool_button("Save Scene", "Save") var _btn_save: Callable = save_scene
# TODO: char save/load yaml?
@export_tool_button("Clear", "Clear") var _btn_clear: Callable = clear

# Species is a filter for everything below it (TODO: right?)
@export var species: SidekickDefs.Species = SidekickDefs.Species.Human:
	set(value):
		if species == value:
			return
		species = value
		_properties = []
		notify_property_list_changed()

# (Part) Filter filters everything below it
@export var filter_id: int:
	set(value):
		if filter_id == value:
			return
		filter_id = value
		_properties = []
		notify_property_list_changed()

# Do not populate attachments - they are still not 100%
# body sliders move them weirdly, probably other things
# NOTE: there is some clipping in Unity for shoulders at 100% Muscular so even that isn't perfect
@export var no_attachments: bool = false

# Generate a single mesh instead of all the parts
# NOTE: can we animate this?
var generate_single_mesh: bool = false

@export var parts: Dictionary[SidekickDefs.Part, String]
@export var colors: Dictionary[int, Color]
@export var part_presets: Dictionary[int, String]
@export var color_presets: Dictionary[int, String]

var sk_root: String = ProjectSettings.get_setting(SidekickDefs.SETTING_SIDEKICK_ROOT_DIR)
var sk_db: String = sk_root.path_join("Database/Side_Kick_Data.db")
var sk_base_model: String = sk_root.path_join("Resources/Meshes/SK_BaseModel.fbx")
var sk_color_map: String = sk_root.path_join("Resources/Textures/T_ColorMap.png")

var db: SQLite

## Body Type: Masculine (-100) <> Feminine (100)
var body_type: int = 0:
	set(value):
		if body_type == value:
			return
		body_type = value
		queue_combine()

## Body Size: Slim (-100) <> Heavy (100)
var body_size: int = 0:
	set(value):
		body_size = value
		queue_combine()

## Musculature: Lean (-100) <> Muscular (100)
var musculature: int = 0:
	set(value):
		musculature = value
		queue_combine()

var color_properties: Array
var queued: bool
var _properties: Array

func _ready() -> void:
	if db == null:
		init()

func init() -> void:
	db = SQLite.new()
	db.default_extension = ""

	var db_path: String

	if OS.has_feature("editor"):
		db_path = sk_db  
	else:
		# TODO: runtime/headless? should put dir in config
		var exe_dir: String = OS.get_executable_path().get_base_dir()
		db_path = exe_dir.path_join("data/Side_Kick_Data.db")

	db.path = db_path
	var db_open: bool = db.open_db()

	db.query("select * from sk_color_property")
	color_properties = db.query_result

	_validate_enums()
	_sanitize_presets()

func _validate_enums() -> void:
	db.query("select id, name from sk_species")
	for row in db.query_result:
		var id: int = row["id"]
		if not SidekickDefs.Species.values().has(id):
			push_warning("DB species id=%d name=%s not in Species enum" % [id, row["name"]])

	db.query("select distinct type from sk_part")
	for row in db.query_result:
		var id: int = row["type"]
		if not SidekickDefs.Part.values().has(id):
			push_warning("DB part type=%d not in Part enum" % id)

	db.query("select distinct part_group from sk_part")
	for row in db.query_result:
		var id: int = row["part_group"]
		if not SidekickDefs.PartGroup.values().has(id):
			push_warning("DB part_group=%d not in PartGroup enum" % id)

	db.query("select distinct color_group from sk_color_property")
	for row in db.query_result:
		var id: int = row["color_group"]
		if not SidekickDefs.ColorGroup.values().has(id):
			push_warning("DB color_group=%d not in ColorGroup enum" % id)

	db.query("select distinct blend_type from sk_blend_shape_rig_movement")
	for row in db.query_result:
		var id: int = row["blend_type"]
		if not SidekickDefs.BlendShape.values().has(id):
			push_warning("DB blend_type=%d not in BlendShape enum" % id)

func _sanitize_presets():
	# Remove invalid part presets
	for group in part_presets.keys():
		var name: String = part_presets[group]
		if name == "None":
			continue

		db.query("select 1 from sk_part_preset where name = '%s' and part_group = %d" % [name, group])
		if db.query_result.is_empty():
			part_presets[group] = "None"

	# Remove invalid color presets
	for group in color_presets.keys():
		var name: String = color_presets[group]
		if name == "None":
			continue

		db.query("select 1 from sk_color_preset where name = '%s' and color_group = %d and ptr_species = %d" % [name, group, species])
		if db.query_result.is_empty():
			color_presets[group] = "None"

	# Remove invalid parts (optional but recommended)
	for part in parts.keys():
		var name: String = parts[part]
		if name == "None":
			continue

		db.query("select 1 from sk_part where name = '%s'" % name)
		if db.query_result.is_empty():
			parts[part] = "None"

func queue_combine():
	if not queued and is_inside_tree():
		queued = true
		combine.call_deferred()

func _is_attachment(id: SidekickDefs.Part) -> bool:
	return id in [
		SidekickDefs.Part.AttachmentHead,
		SidekickDefs.Part.AttachmentFace,
		SidekickDefs.Part.AttachmentBack,
		SidekickDefs.Part.AttachmentHipsFront,
		SidekickDefs.Part.AttachmentHipsBack,
		SidekickDefs.Part.AttachmentHipsLeft,
		SidekickDefs.Part.AttachmentHipsRight,
		SidekickDefs.Part.AttachmentShoulderLeft,
		SidekickDefs.Part.AttachmentShoulderRight,
		SidekickDefs.Part.AttachmentElbowLeft,
		SidekickDefs.Part.AttachmentElbowRight,
		SidekickDefs.Part.AttachmentKneeLeft,
		SidekickDefs.Part.AttachmentKneeRight,
	]

func get_part_location(asset_path: String) -> String:
	var res: String = "res://%s" % asset_path

	# TODO: need to support different paths here
#	res.replace(
#		SidekickDefs.SETTING_SIDEKICK_ROOT_DIR_DEFAULT,
#		ProjectSettings.get_setting(SidekickDefs.SETTING_SIDEKICK_ROOT_DIR)
#	)

	return res

func get_blend_shapes() -> Dictionary[SidekickDefs.BlendShape, float]:
	var body_size_f: float = float(body_size if body_size != null else 0) / 100.0
	var bt: int = body_type if body_type != null else 0
	var musc: int = musculature if musculature != null else 0

	return {
		SidekickDefs.BlendShape.Heavy: body_size_f if body_size_f > 0 else 0.0,
		SidekickDefs.BlendShape.Skinny: -body_size_f if body_size_f < 0 else 0.0,
		SidekickDefs.BlendShape.Feminine: remap(bt, -100, 100, 0.0, 1.0),
		SidekickDefs.BlendShape.Bulk: (musc + 100.0) / 2.0 / 100.0,
	}

func apply_blend_shapes(sk: Skeleton3D, mi: MeshInstance3D, blends: Dictionary[SidekickDefs.BlendShape, float]):
	for i in range(mi.mesh.get_blend_shape_count()):
		var name = mi.mesh.get_blend_shape_name(i)
		match name:
			"defaultHeavy":
				mi.set_blend_shape_value(i, blends[SidekickDefs.BlendShape.Heavy])
			"defaultSkinny":
				mi.set_blend_shape_value(i, blends[SidekickDefs.BlendShape.Skinny])
			"masculineFeminine":
				mi.set_blend_shape_value(i, blends[SidekickDefs.BlendShape.Feminine])
			"defaultBuff":
				mi.set_blend_shape_value(i, blends[SidekickDefs.BlendShape.Bulk])
			_:
				mi.set_blend_shape_value(i, 0.0)

func apply_blend_rig_movement(sk: Skeleton3D, blends: Dictionary[SidekickDefs.BlendShape, float]) -> void:
	var fem: float = blends[SidekickDefs.BlendShape.Feminine]
	var bulk: float = blends[SidekickDefs.BlendShape.Bulk]
	var body_size_f: float = float(body_size) / 100.0
	var heavy: float = body_size_f if body_size_f > 0 else 0.0
	var skinny: float = -body_size_f if body_size_f < 0 else 0.0

	for bone_name in SidekickDefs.ATTACHMENT_OFFSETS:
		var idx: int = sk.find_bone(bone_name)
		if idx == -1:
			continue

		var o: Array = SidekickDefs.ATTACHMENT_OFFSETS[bone_name]
		var world_offset: Vector3 = (
			Vector3.ZERO.lerp(o[0], fem)
			+ Vector3.ZERO.lerp(o[1], bulk)
			+ Vector3.ZERO.lerp(o[2], heavy)
			+ Vector3.ZERO.lerp(o[3], skinny)
		)

		var global_rest: Transform3D = sk.get_bone_global_rest(idx)
		var rest: Transform3D = sk.get_bone_rest(idx)
		var new_global_origin: Vector3 = global_rest.origin + world_offset

		var parent_idx: int = sk.get_bone_parent(idx)
		if parent_idx != -1:
			var parent_global: Transform3D = sk.get_bone_global_rest(parent_idx)
			rest.origin = parent_global.affine_inverse() * new_global_origin
		else:
			rest.origin = new_global_origin

		sk.set_bone_rest(idx, rest)

	# apply rotations from DB using quaternion slerp
	db.query("select * from sk_blend_shape_rig_movement where max_rotation_x != 0 or max_rotation_y != 0 or max_rotation_z != 0")
	for movement in db.query_result:
		var bone_name: String = SidekickDefs.ATTACHMENT_BONES.get(movement["part_type"], "")
		if bone_name.is_empty():
			continue

		var idx: int = sk.find_bone(bone_name)
		if idx == -1:
			continue

		var blend: float = blends[movement["blend_type"]]
		if blend == 0.0:
			continue

		var max_rotation: Vector3 = Vector3(movement["max_rotation_x"], movement["max_rotation_y"], movement["max_rotation_z"])
		var target_quat: Quaternion = Quaternion.from_euler(max_rotation * deg_to_rad(1.0))
		var blended_quat: Quaternion = Quaternion.IDENTITY.slerp(target_quat, blend)
		var rest: Transform3D = sk.get_bone_rest(idx)
		rest.basis = rest.basis * Basis(blended_quat)

		sk.set_bone_rest(idx, rest)

	sk.reset_bone_poses()

func _get_property_list() -> Array:
	if db == null:
		init()

	if not _properties.is_empty():
		return _properties

	db.query("select * from sk_part_filter order by filter_term")
	var hint: String = "All,"
	for part_filter in db.query_result:
		hint += "%s," % part_filter["filter_term"]

	_properties.append({
		"name": "filter",
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_ENUM,
		"hint_string": hint,
	})

	# Presets
	_properties.append({
		"name": "Presets",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
	})

	# preset dropdown to load starting values
	_properties.append({
		"name": "Body",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_SUBGROUP,
		"hint_string": "body_preset_",
	})
	db.query("select * from sk_body_shape_preset order by name")
	hint = "None"
	# TODO: would be nice for body to have some Body Type 0 presets, not just -100/100
	for row in db.query_result:
		hint += ",%s" % row["name"]
	_properties.append({
		"name": "body_preset_body",
		"type": TYPE_STRING,
		"hint": PROPERTY_HINT_ENUM,
		"hint_string": hint,
	})

	_properties.append({
		"name": "Parts",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_SUBGROUP,
		"hint_string": "part_preset_",
	})
	for group in SidekickDefs.PartGroup.values():
		db.query("select * from sk_part_preset where part_group = %d order by name" % group)
		hint = "None"
		for part_filter in db.query_result:
			hint += ",%s" % part_filter["name"]
		_properties.append({
			"name": "part_preset_%s" % SidekickDefs.PartGroup.find_key(group),
			"type": TYPE_STRING,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": hint,
		})

	_properties.append({
		"name": "Colors",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_SUBGROUP,
		"hint_string": "color_preset_",
	})
	for group in SidekickDefs.ColorGroup.values():
		db.query("select * from sk_color_preset where color_group = %d and ptr_species = %d" % [group, species])
		hint = "None,"
		for preset in db.query_result:
			hint += "%s," % preset["name"]
		_properties.append({
			"name": color_preset_to_prop(group),
			"type": TYPE_STRING,
			"hint": PROPERTY_HINT_ENUM,
			"hint_string": hint,
		})

	# Body Sliders
	_properties.append({
		"name": "Body Sliders",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
	})

	_properties.append({
		"name": "body_type",
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "-100,100,1",    # Masculine <> Feminine
	})

	_properties.append({
		"name": "body_size",
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "-100,100,1",    # Slim <> Heavy
	})

	_properties.append({
		"name": "musculature",
		"type": TYPE_INT,
		"hint": PROPERTY_HINT_RANGE,
		"hint_string": "-100,100,1",    # Lean <> Muscular
	})

	# Parts
	_properties.append({
		"name": "Parts",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
	})
	for group in SidekickDefs.PartGroup.keys():
		_properties.append({
			"name": group,
			"type": TYPE_NIL,
			"usage": PROPERTY_USAGE_SUBGROUP,
			"hint_string": "part_",
		})
		for id in SidekickDefs.PART_GROUPS[SidekickDefs.PartGroup[group]]:
			hint = "None"
			for part in query_parts(id):
				if not FileAccess.file_exists(get_part_location(part["part_location"])):
					continue
				hint += ",%s" % part["name"]

			_properties.append({
				"name": part_to_prop(id),
				"type": TYPE_STRING,
				"hint": PROPERTY_HINT_ENUM,
				"hint_string": hint,
			})

	# Colors
	_properties.append({
		"name": "Colors",
		"type": TYPE_NIL,
		"usage": PROPERTY_USAGE_GROUP,
		"hint_string": "color_",
	})
	for group in SidekickDefs.ColorGroup.values():
		_properties.append({
			"name": SidekickDefs.ColorGroup.find_key(group),
			"type": TYPE_NIL,
			"usage": PROPERTY_USAGE_SUBGROUP,
			"hint_string": "color_",
		})
		for color_prop in color_properties.filter(func(p): return p["color_group"] == group):
			_properties.append({
				"name": color_to_prop(color_prop["id"]),
				"type": TYPE_COLOR,
			})

	return _properties

func _property_can_revert(property: StringName) -> bool:
	if property.begins_with("part_"):
		return true
	elif property.begins_with("color_"):
		return true
	elif property == "body_preset_body":
		return true
	elif property in ["body_type", "body_size", "musculature"]:
		return true

	return false

func _property_get_revert(property: StringName) -> Variant:
	if property.begins_with("part_"):
		return "None"
	elif property.begins_with("color_preset_"):
		return "None"
	elif property.begins_with("color_"):
		return Color.TRANSPARENT
	elif property == "body_preset_body":
		return "None"
	elif property in ["body_type", "body_size", "musculature"]:
		return 0

	return null

func _set(name: StringName, value: Variant) -> bool:
	var part_group = part_preset_from_prop(name)
	if part_group != null:
		if value == null:
			value = "None"
		part_presets[part_group] = value
		queue_combine()
		return true

	var part = part_from_prop(name)
	if part != null:
		if no_attachments and _is_attachment(part):
			return true

		if value == null:
			value = "None"
		parts[part] = value
		queue_combine()
		return true

	if name == "body_preset_body" and db != null:
		if value == "None":
			return true
		db.query("select * from sk_body_shape_preset where name = '%s'" % value)
		if db.query_result.size() > 0:
			var preset: Dictionary = db.query_result[0]
			body_type = int(preset["body_type"])
			body_size = int(preset["body_size"])
			musculature = int(preset["musculature"])
		return true

	if name == "filter" and db != null:
		if value == "All":
			filter_id = 0
			return true
		db.query("select id from sk_part_filter where filter_term = '%s'" % value)
		filter_id = db.query_result[0]["id"]
		return true

	var color = color_from_prop(name)
	if color != null:
		colors[color] = value
		queue_combine()
		return true

	var color_group = color_preset_from_prop(name)
	if color_group != null:
		color_presets[color_group] = value
		queue_combine()
		return true

	return false

func _get(name: StringName) -> Variant:
	var part_group = part_preset_from_prop(name)
	if part_group != null:
		if part_presets.has(part_group):
			return part_presets[part_group]
		return "None"

	var part = part_from_prop(name)
	if part != null:
		if parts.has(part):
			return parts[part]
		return "None"

	if name == "body_preset_body":
		return "None"

	if name == "filter":
		db.query("select filter_term from sk_part_filter where id = %d" % filter_id)
		if db.query_result.size() < 1:
			return "All"
		return db.query_result[0]["filter_term"]

	var color = color_from_prop(name)
	if color != null:
		if colors.has(color):
			return colors[color]
		return Color.TRANSPARENT

	var color_group = color_preset_from_prop(name)
	if color_group != null:
		if color_presets.has(color_group):
			return color_presets[color_group]
		return "None"

	return null

func _validate_property(property: Dictionary):
	if property.name in ["parts", "filter_id", "colors", "color_presets", "part_presets"]:
		property.usage = PROPERTY_USAGE_NO_EDITOR

func query_parts(type: SidekickDefs.Part) -> Array:
	var query: String = "select * from sk_part where type = %d and ptr_species = %d order by name" % [type, species]
	if filter_id > 0:
		query = "select p.* from sk_part p inner join sk_part_filter_row r on p.id = r.ptr_part where p.type = %d and p.ptr_species = %d and r.ptr_filter = %d" % [type, species, filter_id]
		query += " union select p.* from sk_part p where p.type = %d and p.ptr_species = %d and p.name like 'SK_%%_BASE%%' order by name" % [type, species]

	db.query(query)

	return db.query_result

func load_part_preset(group: SidekickDefs.PartGroup, name: String, out: Dictionary[SidekickDefs.Part, String]) -> void:
	db.query("select * from sk_part_preset where name = '%s' and part_group = %d" % [name, group])
	if db.query_result.size() < 1:
		push_warning("Part preset not found: %s for group %d" % [name, group])
		return
		
	var preset = db.query_result[0]
	db.query("select * from sk_part p inner join sk_part_preset_row r on p.name = r.part_name where r.ptr_part_preset = %d  order by name" % preset["id"])

	for part in db.query_result:
		if out.has(part["type"]) and out[part["type"]] != "None":
			continue

		if no_attachments and _is_attachment(part["type"]):
			continue

		out[part["type"]] = part["name"]

func load_color_preset(id: int, out: Dictionary):
	db.query("select * from sk_color_preset_row where ptr_color_preset = %d" % id)
	for row in db.query_result:
		var color = row["ptr_color_property"]
		if out.has(color) and out[color] != Color.TRANSPARENT:
			continue

		out[color] = Color(row["color"])

func part_preset_to_prop(group: SidekickDefs.PartGroup) -> String:
	return "part_preset_%s" % SidekickDefs.Part.find_key(group)

func part_preset_from_prop(prop: String) -> Variant:
	if not prop.begins_with("part_preset_"):
		return null

	return SidekickDefs.PartGroup[prop.trim_prefix("part_preset_")]

func part_to_prop(part: SidekickDefs.Part) -> String:
	return "part_%s" % SidekickDefs.Part.find_key(part)

func part_from_prop(prop: String) -> Variant:
	if not prop.begins_with("part_"):
		return null

	return SidekickDefs.Part[prop.trim_prefix("part_")]

func color_preset_to_prop(g: SidekickDefs.ColorGroup) -> String:
	return "color_preset_%s" % SidekickDefs.ColorGroup.find_key(g)

func color_preset_from_prop(prop: String) -> Variant:
	if not prop.begins_with("color_preset_"):
		return null

	return SidekickDefs.ColorGroup[prop.trim_prefix("color_preset_")]

func color_to_prop(color: int) -> String:
	return "color_%s" % get_color_prop(color)["name"]

func color_from_prop(prop: String) -> Variant:
	if not prop.begins_with("color_"):
		return null

	var key: String = prop.trim_prefix("color_")
	var i: int = color_properties.find_custom(func(c): return c["name"] == key)
	if i == -1:
		return null

	return color_properties[i]["id"]

func get_color_prop(color: int) -> Dictionary:
	var i: int = color_properties.find_custom(func(p): return p["id"] == color)
	if i == -1:
		push_warning("Color property not found for id: %d" % color)
		return {}

	return color_properties[i]

func get_material() -> StandardMaterial3D:
	var image: Image = load(sk_color_map).get_image().duplicate()
	if image.is_compressed():
		image.decompress()

	var final_colors: Dictionary = colors.duplicate()
	for group in color_presets:
		if color_presets[group] == "None":
			continue
			
		var query_string: String = "select id from sk_color_preset where name = '%s' and color_group = %d and ptr_species = %d" % [color_presets[group], group, species]
		db.query(query_string)
		
		if db.query_result.size() < 1:
			push_warning("Color preset not found: %s for group %d" % [color_presets[group], group])
			continue
			
		load_color_preset(db.query_result[0]["id"], final_colors)

	for id in final_colors:
		if final_colors[id] == Color.TRANSPARENT:
			continue

		var prop: Dictionary = get_color_prop(id)
		if prop.is_empty():
			push_warning("Color property not found for id: %d" % id)
			continue

		var u: int = prop["u"] * 2
		# UV coords flip from Unity (bottom-left origin) to match Godot's top-left origin
		var v: int = prop["v"] * 2 * -1 + 31
		image.set_pixel(u, v, final_colors[id])
		image.set_pixel(u + 1, v, final_colors[id])
		image.set_pixel(u, v - 1, final_colors[id])
		image.set_pixel(u + 1, v - 1, final_colors[id])

	var material: StandardMaterial3D = StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)

	return material

func clear():
	body_type = 0
	body_size = 0
	musculature = 0
	parts.clear()
	part_presets.clear()
	color_presets.clear()
	queue_combine()

func _randomize_group(group: SidekickDefs.PartGroup) -> void:
	for id in SidekickDefs.PART_GROUPS[group]:
		if no_attachments and _is_attachment(id):
			continue

		var valid_parts: Array = query_parts(id).filter(func(p): return FileAccess.file_exists(get_part_location(p["part_location"])))
		if valid_parts.is_empty():
			continue

		if SidekickDefs.PART_MIRRORS.values().has(id):
			continue

		var picked: String = valid_parts[randi_range(0, valid_parts.size() - 1)]["name"]
		parts[id] = picked

		if SidekickDefs.PART_MIRRORS.has(id):
			var right_id: SidekickDefs.Part = SidekickDefs.PART_MIRRORS[id]
			# get everything before the part abbreviation token and match right side
			var prefix: String = picked.left(picked.rfind("_") - 6)  # strip "11AUPL_HU01"
			db.query("select * from sk_part where type = %d and ptr_species = %d and name like '%s%%'" % [right_id, species, prefix])
			if db.query_result.size() > 0 and FileAccess.file_exists(get_part_location(db.query_result[0]["part_location"])):
				parts[right_id] = db.query_result[0]["name"]
			else:
				push_warning("Mirror part not found for %s" % picked)

	combine()

func randomize_head() -> void:
	_randomize_group(SidekickDefs.PartGroup.Head)

func randomize_upper() -> void:
	_randomize_group(SidekickDefs.PartGroup.UpperBody)

func randomize_lower() -> void:
	_randomize_group(SidekickDefs.PartGroup.LowerBody)

func randomize() -> void:
	_randomize_group(SidekickDefs.PartGroup.Head)
	_randomize_group(SidekickDefs.PartGroup.UpperBody)
	_randomize_group(SidekickDefs.PartGroup.LowerBody)

func save_scene() -> void:
	var skel: Skeleton3D = find_child("*Skeleton*")
	if skel == null:
		push_error("No skeleton found, combine first")
		return

	var root: CharacterBody3D = CharacterBody3D.new()
	root.name = name

	var new_skel: Skeleton3D = skel.duplicate(true)
	root.add_child(new_skel)
	new_skel.owner = root

	for child in new_skel.get_children():
		if child is MeshInstance3D:
			child.owner = root

	# material is embedded — to export separately, save as .tres and use:
#	var save_fn: String = "%s_%s_mat.tres" % [SidekickDefs.Species.find_key(species), timestamp]
#	var path: String = ProjectSettings.get_setting(SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS).path_join(save_fn)
#	ResourceSaver.save(material, save_fn)
#	then assign it to each mesh surface

	var scene: PackedScene = PackedScene.new()
	var result: int = scene.pack(root)
	if result != OK:
		push_error("Failed to pack scene")
		return

	DirAccess.make_dir_recursive_absolute(ProjectSettings.get_setting(SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR))
	var timestamp: String = Time.get_datetime_string_from_system().replace(":", "-")
	var save_fn: String = "%s_%s.tscn" % [SidekickDefs.Species.find_key(species), timestamp]
	var path: String = ProjectSettings.get_setting(SidekickDefs.SETTING_SIDEKICK_SAVED_CHARS_DIR).path_join(save_fn)

	result = ResourceSaver.save(scene, path)
	if result != OK:
		push_error("Failed to save scene to %s" % path)
		return

	print("Saved character scene to %s" % path)

func combine():
	queued = false

	var material: StandardMaterial3D = get_material()
	var blends: Dictionary[SidekickDefs.BlendShape, float] = get_blend_shapes()

	var skel: Skeleton3D = find_child("*Skeleton*")
	if skel == null:
		skel = load(sk_base_model).instantiate().find_child("*Skeleton*")
		skel.owner = null
		skel.scene_file_path = ""
		skel.reparent(self, false)
		if Engine.is_editor_hint():
			skel.owner = get_tree().edited_scene_root
	else:
		skel.reset_bone_poses()
		var from_skel: Skeleton3D = load(sk_base_model).instantiate().find_child("*Skeleton*")
		for idx in range(from_skel.get_bone_count()):
			skel.set_bone_pose(idx, from_skel.get_bone_pose(idx))
			skel.set_bone_rest(idx, from_skel.get_bone_rest(idx))

	for child in skel.get_children():
		if child is MeshInstance3D and child.name.begins_with("SK_"):
			skel.remove_child(child)

	var resolved_parts: Dictionary = self.parts.duplicate()
	for group in part_presets:
		var preset: String = part_presets[group]
		if preset == "None":
			continue
		load_part_preset(group, preset, resolved_parts)

	var mis: Array[MeshInstance3D]

	for part in resolved_parts:
		var name = resolved_parts[part]
		if name == "None":
			continue

		db.query("select * from sk_part where name = '%s'" % name)
		if db.query_result.size() < 1:
			push_error("missing part %s" % name)
			continue

		var res = load(get_part_location(db.query_result[0]["part_location"]))
		if res == null:
			push_error("missing file %s" % name)
			continue

		var node: Node3D = res.instantiate()
		var from_skel: Skeleton3D = node.find_child("*Skeleton*")

		if from_skel == null:
			continue

		var part_meshes: Array[MeshInstance3D]
		for child in from_skel.get_children():
			if child is MeshInstance3D:
				part_meshes.append(child)

		if part_meshes.is_empty():
			continue

		for mi in part_meshes:
			mis.append(mi)

		var bones_to_add: Array = []
		var bones_to_add_names: Dictionary = {}

		for mi in part_meshes:
			if mi.skin == null:
				continue

			for i in range(mi.skin.get_bind_count()):
				var bone_name: StringName = mi.skin.get_bind_name(i)
				if bone_name.is_empty():
					var bone_idx: int = mi.skin.get_bind_bone(i)
					if bone_idx >= 0 and bone_idx < from_skel.get_bone_count():
						bone_name = from_skel.get_bone_name(bone_idx)
					else:
						continue

				if skel.find_bone(bone_name) != -1:
					continue

				var from_bone: int = from_skel.find_bone(bone_name)
				if from_bone == -1:
					continue

				if not bones_to_add_names.has(bone_name):
					bones_to_add.append({
						"name": bone_name,
						"from_bone": from_bone,
						"from_skel": from_skel
					})

					bones_to_add_names[bone_name] = true

				var ancestor_idx: int = from_skel.get_bone_parent(from_bone)
				while ancestor_idx != -1:
					var ancestor_name: String = from_skel.get_bone_name(ancestor_idx)
					if skel.find_bone(ancestor_name) != -1:
						break
					if not bones_to_add_names.has(ancestor_name):
						bones_to_add.append({
							"name": ancestor_name,
							"from_bone": ancestor_idx,
							"from_skel": from_skel
						})

						bones_to_add_names[ancestor_name] = true
					ancestor_idx = from_skel.get_bone_parent(ancestor_idx)

		var max_passes: int = 10
		var pass_count: int = 0

		while bones_to_add.size() > 0 and pass_count < max_passes:
			var added_this_pass: bool = false
			var remaining_bones: Array = []

			for bone_data in bones_to_add:
				var bone_name = bone_data.name
				var from_bone = bone_data.from_bone
				var bone_from_skel = bone_data.from_skel

				var parent_bone_idx = bone_from_skel.get_bone_parent(from_bone)
				var can_add: bool = true

				if parent_bone_idx != -1:
					var parent_name = bone_from_skel.get_bone_name(parent_bone_idx)
					if skel.find_bone(parent_name) == -1:
						can_add = false

				if can_add:
					var to_bone: int = skel.add_bone(bone_name)
					var parent_idx: int = -1

					if parent_bone_idx != -1:
						var parent_name = bone_from_skel.get_bone_name(parent_bone_idx)
						parent_idx = skel.find_bone(parent_name)

					skel.set_bone_parent(to_bone, parent_idx)
					var source_global_rest: Transform3D = bone_from_skel.get_bone_global_rest(from_bone)
					if parent_idx != -1:
						var target_parent_global: Transform3D = skel.get_bone_global_rest(parent_idx)
						skel.set_bone_rest(to_bone, target_parent_global.affine_inverse() * source_global_rest)
					else:
						skel.set_bone_rest(to_bone, source_global_rest)
					skel.set_bone_pose(to_bone, Transform3D())
					added_this_pass = true
				else:
					remaining_bones.append(bone_data)

			bones_to_add = remaining_bones
			pass_count += 1

		for mi in part_meshes:
			for idx in range(mi.get_blend_shape_count()):
				var blend_shape_name: String = mi.mesh.get_blend_shape_name(idx)
				var arr: PackedStringArray = blend_shape_name.split(".")
				if arr.size() > 1:
					mi.mesh.set_blend_shape_name(idx, arr[1])

	for mi in mis:
		for surface in range(mi.mesh.get_surface_count()):
			mi.set_surface_override_material(surface, material)

		if mi.skin:
			var old_skin: Skin = mi.skin
			var src_skel: Skeleton3D = mi.get_parent()
			var new_skin: Skin = Skin.new()
			for i in range(old_skin.get_bind_count()):
				var bone_name: StringName = old_skin.get_bind_name(i)
				if bone_name.is_empty():
					var bone_idx: int = old_skin.get_bind_bone(i)
					if bone_idx >= 0 and bone_idx < src_skel.get_bone_count():
						bone_name = src_skel.get_bone_name(bone_idx)
				new_skin.add_named_bind(bone_name, old_skin.get_bind_pose(i))
			mi.skin = new_skin

		mi.owner = null
		mi.reparent(skel, false)
		if Engine.is_editor_hint():
			mi.owner = get_tree().edited_scene_root

		if mi.skin:
			for i in range(mi.skin.get_bind_count()):
				var bone_name: StringName = mi.skin.get_bind_name(i)
				var bone_idx: int = skel.find_bone(bone_name)
				if bone_idx != -1:
					mi.skin.set_bind_pose(i, skel.get_bone_global_rest(bone_idx).affine_inverse())

		if mi.mesh and mi.mesh.get_blend_shape_count() > 0:
			apply_blend_shapes(skel, mi, blends)

	apply_blend_rig_movement(skel, blends)

	for child in skel.get_children():
		if child is MeshInstance3D and child.mesh and child.mesh.get_blend_shape_count() > 0:
			if not mis.has(child):
				apply_blend_shapes(skel, child, blends)

	if generate_single_mesh:
		bake_single_mesh(skel)

func bake_single_mesh(skel: Skeleton3D) -> void:
	var material: Material = get_material()

	var merged := ArrayMesh.new()
	var final_mi := MeshInstance3D.new()
	final_mi.name = "SK_Combined"
	final_mi.mesh = merged

	for child in skel.get_children():
		if child is MeshInstance3D and child.mesh:
			var mi := child as MeshInstance3D

			for s in range(mi.mesh.get_surface_count()):
				merged.add_surface_from_arrays(
					Mesh.PRIMITIVE_TRIANGLES,
					mi.mesh.surface_get_arrays(s)
				)
				merged.surface_set_material(merged.get_surface_count() - 1, material)

			skel.remove_child(mi)

	skel.add_child(final_mi)
	final_mi.owner = get_tree().edited_scene_root if Engine.is_editor_hint() else null

# Enums and constants
class_name SidekickDefs

# Plugin Settings
const SETTING_SIDEKICK_ROOT_DIR: String = "addons/sidekick_creator/general/sidekick_root"
const SETTING_SIDEKICK_ROOT_DIR_DEFAULT: String = "res://Assets/Synty/SidekickCharacters/"

const SETTING_SIDEKICK_SAVED_CHARS_DIR: String = "addons/sidekick_creator/general/saved_chars"
const SETTING_SIDEKICK_SAVED_CHARS_DIR_EFAULT: String = "res://Assets/Synty/SavedSidekickCharacters/"

const SETTING_SKELETON_NAME: String = "addons/sidekick_creator/skeleton/skeleton_name"
const SETTING_SKELETON_NAME_DEFAULT: String = "GeneralSkeleton"

const SETTING_BONE_MAP_APPLY: String = "addons/sidekick_creator/skeleton/apply_bone_map"
const SETTING_BONE_MAP_APPLY_DEFAULT: bool = false

const SETTING_BONE_MAP: String = "addons/sidekick_creator/skeleton/bone_map"
const SETTING_BONE_MAP_DEFAULT: String = "res://addons/sidekick-creator/sidekick_bone_map.tres"

# Enums for data from DB
enum Species {
	## Human
	Human = 1,
	Goblin = 2,
	Skeleton = 4,
	Elves = 5,
	Zombie = 6,
	Unrestricted = 7,
	Robots = 8
}

enum PartGroup {
	Head = 1,
	UpperBody,
	LowerBody,
}

enum Part {
	Head = 1,
	Hair,
	EyebrowLeft,
	EyebrowRight,
	EyeLeft,
	EyeRight,
	EarLeft,
	EarRight,
	FacialHair,
	Torso,
	ArmUpperLeft,
	ArmUpperRight,
	ArmLowerLeft,
	ArmLowerRight,
	HandLeft,
	HandRight,
	Hips,
	LegLeft,
	LegRight,
	FootLeft,
	FootRight,
	AttachmentHead,
	AttachmentFace,
	AttachmentBack,
	AttachmentHipsFront,
	AttachmentHipsBack,
	AttachmentHipsLeft,
	AttachmentHipsRight,
	AttachmentShoulderLeft,
	AttachmentShoulderRight,
	AttachmentElbowLeft,
	AttachmentElbowRight,
	AttachmentKneeLeft,
	AttachmentKneeRight,
	Nose,
	Teeth,
	Tongue,
	Wrap,
}

enum ColorGroup {
	Species = 1,
	Outfits,
	Attachments,
	Materials,
	Elements
}

enum ColorType {
	MainColor,
	Metallic,
	Smoothness,
	Reflection,
	Emission,
	Opacity
}

enum BlendShape {
	Feminine,
	Heavy,
	Skinny,
	Bulk
}

# Various consts
const PART_GROUPS: Dictionary[PartGroup, Array] = {
	PartGroup.Head: [
		Part.Head,
		Part.Hair,
		Part.EyebrowLeft,
		Part.EyebrowRight,
		Part.EyeLeft,
		Part.EyeRight,
		Part.EarLeft,
		Part.EarRight,
		Part.FacialHair,
		Part.AttachmentHead,
		Part.AttachmentFace,
		Part.Nose,
		Part.Teeth,
		Part.Tongue,
	],
	PartGroup.UpperBody: [
		Part.Torso,
		Part.ArmUpperLeft,
		Part.ArmUpperRight,
		Part.ArmLowerLeft,
		Part.ArmLowerRight,
		Part.HandLeft,
		Part.HandRight,
		Part.AttachmentBack,
		Part.AttachmentShoulderLeft,
		Part.AttachmentShoulderRight,
		Part.AttachmentElbowLeft,
		Part.AttachmentElbowRight,
		Part.Wrap,
	],
	PartGroup.LowerBody: [
		Part.Hips,
		Part.LegLeft,
		Part.LegRight,
		Part.FootLeft,
		Part.FootRight,
		Part.AttachmentHipsFront,
		Part.AttachmentHipsBack,
		Part.AttachmentHipsLeft,
		Part.AttachmentHipsRight,
		Part.AttachmentKneeLeft,
		Part.AttachmentKneeRight,
	]
}

const PART_MIRRORS: Dictionary[Part, Part] = {
	Part.EyebrowLeft: Part.EyebrowRight,
	Part.EyeLeft: Part.EyeRight,
	Part.EarLeft: Part.EarRight,
	Part.ArmUpperLeft: Part.ArmUpperRight,
	Part.ArmLowerLeft: Part.ArmLowerRight,
	Part.HandLeft: Part.HandRight,
	Part.LegLeft: Part.LegRight,
	Part.FootLeft: Part.FootRight,
	Part.AttachmentHipsLeft: Part.AttachmentHipsRight,
	Part.AttachmentShoulderLeft: Part.AttachmentShoulderRight,
	Part.AttachmentElbowLeft: Part.AttachmentElbowRight,
	Part.AttachmentKneeLeft: Part.AttachmentKneeRight,
}

const ATTACHMENT_BONES: Dictionary[Part, String] = {
	Part.AttachmentBack: "backAttach",
	Part.AttachmentHipsFront: "hipAttachFront",
	Part.AttachmentHipsBack: "hipAttachBack",
	Part.AttachmentHipsLeft: "hipAttach_l",
	Part.AttachmentHipsRight: "hipAttach_r",
	Part.AttachmentShoulderLeft: "shoulderAttach_l",
	Part.AttachmentShoulderRight: "shoulderAttach_r",
	Part.AttachmentElbowLeft: "elbowAttach_l",
	Part.AttachmentElbowRight: "elbowAttach_r",
	Part.AttachmentKneeLeft: "kneeAttach_l",
	Part.AttachmentKneeRight: "kneeAttach_r"
}

# Bone attachment offsets ported from Unity BlendshapeJointAdjustment hardcoded constants
# There is data in the db but it looks like these are used
# Pretty sure coords need Unity > Godot fixing
# Keys are bone names, values are [feminine, bulk, heavy, skinny] offsets
const ATTACHMENT_OFFSETS: Dictionary = {
	"backAttach":        [Vector3(0.0, 0.00137, 0.01903),  Vector3(0.0, 0.00465, -0.03104),  Vector3(0.0, 0.02174, -0.07185),    Vector3(-0.00001, -0.00079, 0.00938)],
	"hipAttachFront":    [Vector3(0.0, 0.00138, -0.01824), Vector3(0.0, 0.00132, 0.00489),   Vector3(0.0, -0.06413, 0.14101),    Vector3(0.0, 0.00159, -0.01787)],
	"hipAttachBack":     [Vector3(0.0, 0.00095, 0.00072),  Vector3(0.0, 0.00093, -0.01182),  Vector3(0.0, -0.02628, -0.15593),   Vector3(0.0, -0.0042, 0.00849)],
	"hipAttach_l":       [Vector3(-0.0031, -0.00241, 0.00727),  Vector3(0.00115, 0.00139, 0.00299),  Vector3(-0.14163, 0.00034, 0.00718),   Vector3(0.01571, -0.00161, -0.00123)],
	"hipAttach_r":       [Vector3(0.0031, -0.00241, 0.00727), Vector3(-0.00115, 0.00139, 0.00299),   Vector3(0.14163, 0.00034, 0.00718),  Vector3(-0.01571, -0.00161, -0.00123)],
	"shoulderAttach_l":  [Vector3(-0.01559, -0.00467, -0.00124), Vector3(0.02127, 0.04615, 0.00861),  Vector3(-0.00707, 0.03154, -0.00351), Vector3(0.0003, -0.00818, -0.00089)],
	"shoulderAttach_r":  [Vector3(-0.01559, -0.00467, 0.00124),  Vector3(0.02127, 0.04615, -0.00861), Vector3(-0.00707, 0.03154, 0.00351),  Vector3(0.0003, -0.00818, 0.00089)],
	"elbowAttach_l":     [Vector3(-0.00125, -0.00021, 0.0093),  Vector3(-0.00609, 0.01381, -0.06119), Vector3(0.0, 0.00138, -0.02725),      Vector3(-0.00128, -0.00342, 0.01043)],
	"elbowAttach_r":     [Vector3(0.00125, -0.00021, 0.0093),   Vector3(0.00609, 0.01381, -0.06119),  Vector3(0.0, 0.00138, -0.02725),      Vector3(0.00128, -0.00342, 0.01043)],
	"kneeAttach_l":      [Vector3(-0.00064, -0.00106, -0.001), Vector3(0.00041, 0.00005, 0.00033), Vector3(0.00331, -0.00084, 0.02737), Vector3(0.00167, 0.00145, -0.00388)],
	"kneeAttach_r":      [Vector3(-0.00064, -0.00106, -0.001), Vector3(0.00041, 0.00005, 0.00033), Vector3(0.00331, -0.00084, 0.02737), Vector3(0.00167, 0.00145, -0.00388)],
}

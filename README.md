# Sidekick Creator

This is a Godot addon to help with creating Synty Sidekick characters in Godot.

## Installation

You must install [godot-sqlite](https://github.com/2shady4u/godot-sqlite) (available via Godot Asset Library) so this
addon can read the Sidekick Database.

- Move addon to `res://addons/sidekick-creator/`
- Enable addons in `Project > Project Settings > Plugins`
- Install your Sidekick file(s) into a Unity 3D URP project
- Copy the `Assets` folder into your Godot project (you will see many errors and warnings)

From there you should be able to add a `SidekickCreator` node into a scene and use it to build a character.

## Settings

Addon settings can be updated at `Project > Project Settings > Addons > Sidekick Creator`:

- `Sidekick Root`: The root directory of the assets
- `Saved Chars`: The directory where character scenes will be saved
- `Skeleton Name`: The name of the generated skeleton (this matters for animations)
- `Enable Bone Map`: Toggle to enable using a Bone Map when importing `SK_BaseModel.fbx`
- `Bone Map`: The bone map to use when importing `SK_BaseModel.fbx`

NOTE: If Bone Map or Skeleton Name settings are changed you'll need to delete `SK_BaseModel.fbx.import` so it will
re-import with the new settings.

## Known Issues

If anyone can help please feel free to open an issue or PR.

### Animations

If you do _not_ enable a bone map, using Synty Base Locomotion animations (Sidekick versions) that have been
"rest pose fixed" (see below) works with characters created by this addon as long as the Skeleton names match.

If you _do_ apply a bone map, matching bones should still be driven by the animations. The Sidekick skeletons have a ton
of bones, joints, and other things, so you "lose" a lot when mapping "down" to Godot's `SkeletonProfileHumanoid`.
In my limited testing I was unable to get this working, ending up with some bones moving and some not (e.g. Hair not
moving), or other skin/mesh problems.

#### Rest Pose Fixing

- [Original Guide](https://docs.google.com/document/d/1YY13DwUG3GuCoiVYJcPvA6R2umzeMt21-Q-fkxkwSQ0/edit?tab=t.0)
- [Example Script](https://github.com/hlarsen/godot-synty-tools/blob/main/addons/godot-synty-tools/import_generators/base_locomotion_import_generator.gd)
    - NOTE: This script applies a bone map, as per the docs above you may not want to do that

### Attachments

Attachments are not properly implemented:

- Initial placement looks ok with "neutral" body sliders all at 0
- Repositioning does not work properly
    - L/R Hip and Shoulder attachments move in very obvious "wrong" directions when body sliders are changed
    - Some back attachments appear to be correct, others not: Slim > Heavy is good(?), Lean > Muscular is half good(?)
    - Other attachments are off but fairly close
- Attachments appear to be at odd angles when character is animated

## TODO

- Review properties, add help to inspector fields and settings
- Review filters to make sure we're filtering the properties we want and not under/over filtering (presets, etc.)
- Research and fix attachment issues (BoneAttachments?)
- Research facial animations
- Research bone mapping / animation possibilities (e.g. mapping both skeleton and third party animations to
  `SkeletonProfileHumanoid` like we can with Polygon)

## Thanks

Thanks to `jgillich` for creating this [project](https://jgillich.itch.io/sidekick-creator) initially and `Jasper` for working to improve it.

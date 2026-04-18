extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _check_bar(name: String, bar: TextureProgressBar) -> String:
  if bar == null:
    return "%s_null" % name
  if bar.texture_progress == null or bar.texture_under == null or bar.texture_over == null:
    return "%s_texture_missing" % name
  var need_w := int(bar.custom_minimum_size.x)
  var need_h := int(bar.custom_minimum_size.y)
  if bar.texture_progress.get_width() < need_w or bar.texture_progress.get_height() < need_h:
    return "%s_progress_texture_too_small" % name
  if bar.texture_under.get_width() < need_w or bar.texture_under.get_height() < need_h:
    return "%s_under_texture_too_small" % name
  if bar.texture_over.get_width() < need_w or bar.texture_over.get_height() < need_h:
    return "%s_over_texture_too_small" % name
  return ""

func _init() -> void:
  var scene = load("res://scenes/HUD.tscn")
  if scene == null:
    _fail("HUD_BAR_SMOKE_FAIL: scene_null")
    return

  var hud = scene.instantiate()
  root.add_child(hud)
  await hud.ready

  var bars := {
    "applause": hud.get_node("Root/HudBottom/ApplauseBox/ApplauseBar"),
    "suspicion": hud.get_node("Root/HudBottom/SuspicionBox/SuspicionBar"),
    "progress": hud.get_node("Root/HudBottom/ProgressBox/ProgressBar")
  }

  for key in bars.keys():
    var err := _check_bar(key, bars[key])
    if err != "":
      _fail("HUD_BAR_SMOKE_FAIL: %s" % err)
      return

  print("HUD_BAR_SMOKE_PASS")
  quit()

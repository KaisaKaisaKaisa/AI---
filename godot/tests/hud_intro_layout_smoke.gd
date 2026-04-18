extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var scene := load("res://scenes/HUD.tscn")
  if scene == null:
    _fail("HUD_INTRO_LAYOUT_FAIL: scene_null")
    return

  var hud = scene.instantiate()
  root.add_child(hud)
  await hud.ready
  await process_frame
  await process_frame

  var root_control: Control = hud.get_node("Root")
  var intro_card: Control = hud.get_node("Root/IntroCard")
  var start_button: Button = hud.get_node("Root/IntroCard/IntroContent/IntroActions/StartButton")
  if root_control == null or intro_card == null or start_button == null:
    _fail("HUD_INTRO_LAYOUT_FAIL: node_missing")
    return

  var root_size := root_control.size
  var intro_size := intro_card.size
  if root_size.x <= 0.0 or root_size.y <= 0.0:
    _fail("HUD_INTRO_LAYOUT_FAIL: root_size_invalid")
    return

  var area_ratio := (intro_size.x * intro_size.y) / (root_size.x * root_size.y)
  if intro_size.x > root_size.x * 0.48:
    _fail("HUD_INTRO_LAYOUT_FAIL: width_ratio_%s" % str(intro_size.x / root_size.x))
    return
  if intro_size.y > root_size.y * 0.42:
    _fail("HUD_INTRO_LAYOUT_FAIL: height_ratio_%s" % str(intro_size.y / root_size.y))
    return
  if area_ratio > 0.24:
    _fail("HUD_INTRO_LAYOUT_FAIL: area_ratio_%s" % str(area_ratio))
    return
  if not start_button.visible:
    _fail("HUD_INTRO_LAYOUT_FAIL: start_button_hidden")
    return

  print("HUD_INTRO_LAYOUT_PASS")
  quit()

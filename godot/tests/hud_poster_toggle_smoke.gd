extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var scene := load("res://scenes/HUD.tscn")
  if scene == null:
    _fail("HUD_POSTER_TOGGLE_FAIL: scene_null")
    return

  var hud = scene.instantiate()
  root.add_child(hud)
  await hud.ready
  await process_frame

  var poster_overlay: Control = hud.get_node("Root/PosterOverlay")
  var poster_button: Button = hud.get_node("Root/IntroCard/IntroContent/IntroActions/PosterButton")
  var poster_continue_button: Button = hud.get_node("Root/PosterOverlay/PosterBoard/PosterContent/PosterContinue")
  if poster_overlay == null or poster_button == null or poster_continue_button == null:
    _fail("HUD_POSTER_TOGGLE_FAIL: node_missing")
    return

  if poster_overlay.visible:
    _fail("HUD_POSTER_TOGGLE_FAIL: initial_visible")
    return

  poster_button.emit_signal("pressed")
  await process_frame
  if not poster_overlay.visible:
    _fail("HUD_POSTER_TOGGLE_FAIL: not_opened")
    return

  poster_continue_button.emit_signal("pressed")
  await process_frame
  if poster_overlay.visible:
    _fail("HUD_POSTER_TOGGLE_FAIL: not_closed")
    return

  print("HUD_POSTER_TOGGLE_PASS")
  quit()

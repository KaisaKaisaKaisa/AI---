extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var main_scene := load("res://scenes/Main.tscn")
  if main_scene == null:
    _fail("MAIN_INTRO_FLOW_FAIL: scene_null")
    return

  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame

  if main.state == null:
    _fail("MAIN_INTRO_FLOW_FAIL: state_null")
    return
  if main.hud == null:
    _fail("MAIN_INTRO_FLOW_FAIL: hud_null")
    return

  var hud = main.hud
  var intro_card: Control = hud.get_node("Root/IntroCard")
  var poster_overlay: Control = hud.get_node("Root/PosterOverlay")
  var start_button: Button = hud.get_node("Root/IntroCard/IntroContent/IntroActions/StartButton")
  var poster_continue_button: Button = hud.get_node("Root/PosterOverlay/PosterBoard/PosterContent/PosterContinue")

  if str(main.state.mode) != "intro":
    _fail("MAIN_INTRO_FLOW_FAIL: initial_mode_%s" % str(main.state.mode))
    return
  if not intro_card.visible:
    _fail("MAIN_INTRO_FLOW_FAIL: intro_hidden_initial")
    return
  if poster_overlay.visible:
    _fail("MAIN_INTRO_FLOW_FAIL: poster_visible_initial")
    return

  start_button.emit_signal("pressed")
  await process_frame
  if str(main.state.mode) != "poster":
    _fail("MAIN_INTRO_FLOW_FAIL: start_mode_%s" % str(main.state.mode))
    return
  if intro_card.visible:
    _fail("MAIN_INTRO_FLOW_FAIL: intro_still_visible")
    return
  if not poster_overlay.visible:
    _fail("MAIN_INTRO_FLOW_FAIL: poster_not_visible")
    return

  poster_continue_button.emit_signal("pressed")
  await process_frame
  if str(main.state.mode) != "running":
    _fail("MAIN_INTRO_FLOW_FAIL: continue_mode_%s" % str(main.state.mode))
    return
  if poster_overlay.visible:
    _fail("MAIN_INTRO_FLOW_FAIL: poster_still_visible")
    return

  print("MAIN_INTRO_FLOW_PASS")
  quit()

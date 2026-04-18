extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _key_event(keycode: Key, pressed: bool = true) -> InputEventKey:
  var ev := InputEventKey.new()
  ev.keycode = keycode
  ev.pressed = pressed
  return ev

func _init() -> void:
  var main_scene := load("res://scenes/Main.tscn")
  if main_scene == null:
    _fail("MAIN_MODE_INPUT_FAIL: scene_null")
    return

  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame

  if main.state == null or main.hud == null:
    _fail("MAIN_MODE_INPUT_FAIL: main_not_ready")
    return

  var hud = main.hud
  var start_button: Button = hud.get_node("Root/IntroCard/IntroContent/IntroActions/StartButton")
  start_button.emit_signal("pressed")
  await process_frame

  if str(main.state.mode) != "poster":
    _fail("MAIN_MODE_INPUT_FAIL: poster_enter_setup_%s" % str(main.state.mode))
    return

  main._unhandled_input(_key_event(KEY_P))
  await process_frame
  if bool(main.state.pause):
    _fail("MAIN_MODE_INPUT_FAIL: poster_pause_changed")
    return

  main._unhandled_input(_key_event(KEY_ENTER))
  await process_frame
  if str(main.state.mode) != "running":
    _fail("MAIN_MODE_INPUT_FAIL: enter_not_running_%s" % str(main.state.mode))
    return

  var before_pause := bool(main.state.pause)
  main._unhandled_input(_key_event(KEY_P))
  await process_frame
  if bool(main.state.pause) == before_pause:
    _fail("MAIN_MODE_INPUT_FAIL: running_pause_not_toggled")
    return

  print("MAIN_MODE_INPUT_PASS")
  quit()

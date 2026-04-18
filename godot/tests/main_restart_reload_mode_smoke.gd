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
    _fail("MAIN_RESTART_RELOAD_FAIL: scene_null")
    return

  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame

  if main.state == null or not main.has_method("_unhandled_input"):
    _fail("MAIN_RESTART_RELOAD_FAIL: main_not_ready")
    return

  if main.get("_reload_requests") == null:
    _fail("MAIN_RESTART_RELOAD_FAIL: reload_counter_missing")
    return
  if main.get("_restart_requests") == null:
    _fail("MAIN_RESTART_RELOAD_FAIL: restart_counter_missing")
    return

  var reload_before: int = int(main.get("_reload_requests"))
  main._unhandled_input(_key_event(KEY_L))
  await process_frame
  if int(main.get("_reload_requests")) != reload_before:
    _fail("MAIN_RESTART_RELOAD_FAIL: intro_reload_allowed")
    return

  main._on_hud_start_requested()
  await process_frame
  main._unhandled_input(_key_event(KEY_L))
  await process_frame
  if int(main.get("_reload_requests")) != reload_before:
    _fail("MAIN_RESTART_RELOAD_FAIL: poster_reload_allowed")
    return

  main._unhandled_input(_key_event(KEY_ENTER))
  await process_frame
  main._unhandled_input(_key_event(KEY_L))
  await process_frame
  if int(main.get("_reload_requests")) != reload_before + 1:
    _fail("MAIN_RESTART_RELOAD_FAIL: running_reload_missing")
    return

  var restart_before: int = int(main.get("_restart_requests"))
  main._unhandled_input(_key_event(KEY_R))
  await process_frame
  if int(main.get("_restart_requests")) != restart_before:
    _fail("MAIN_RESTART_RELOAD_FAIL: running_restart_allowed")
    return

  main.state.mode = "win"
  main._unhandled_input(_key_event(KEY_R))
  await process_frame
  if int(main.get("_restart_requests")) != restart_before + 1:
    _fail("MAIN_RESTART_RELOAD_FAIL: win_restart_missing")
    return

  main.state.mode = "lose"
  main._unhandled_input(_key_event(KEY_R))
  await process_frame
  if int(main.get("_restart_requests")) != restart_before + 2:
    _fail("MAIN_RESTART_RELOAD_FAIL: lose_restart_missing")
    return

  print("MAIN_RESTART_RELOAD_PASS")
  quit()

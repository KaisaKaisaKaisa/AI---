extends SceneTree

func _key_event(keycode: Key, pressed: bool = true) -> InputEventKey:
  var ev := InputEventKey.new()
  ev.keycode = keycode
  ev.pressed = pressed
  return ev

func _init() -> void:
  var main_scene := load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame

  main.state.mode = "running"
  main.state.pause = false
  main.state.score = 2001
  main.state.applause = 5.0
  main.state.suspicion = 65.0
  main.state.combo["count"] = 11.0
  main.state.prime["active"] = true
  main.state.zeroBurst["active"] = true
  main.contracts.active = true
  main.events.active = true
  main.events.event_id = "chaos"
  main.rooms.rooms[1]["started"] = true
  main.rooms.rooms[1]["active"] = true
  main.rooms.active_room = main.rooms.rooms[1]
  main.world_player.global_position = Vector2(3200.0, 388.0)
  main.world_player.velocity = Vector2(-90.0, 12.0)
  Engine.time_scale = 0.22

  print("BEFORE runCycle=", main.state.runCycle, " applause=", main.state.applause, " suspicion=", main.state.suspicion)
  main.state.mode = "win"
  main.state.pause = true
  main._unhandled_input(_key_event(KEY_R))
  print("AFTER_CALL runCycle=", main.state.runCycle, " applause=", main.state.applause, " suspicion=", main.state.suspicion, " hint=", main.state.hint)
  await process_frame
  print("AFTER_FRAME1 runCycle=", main.state.runCycle, " applause=", main.state.applause, " suspicion=", main.state.suspicion)
  await process_frame
  print("AFTER_FRAME2 runCycle=", main.state.runCycle, " applause=", main.state.applause, " suspicion=", main.state.suspicion)
  quit()

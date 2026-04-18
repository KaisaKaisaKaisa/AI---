extends SceneTree

const DT := 1.0 / 60.0

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await process_frame
  await process_frame

  main.boss_system.range_min_x = 999999.0
  main.state.mode = "running"
  main.world_player.global_position = Vector2(12250.0, 388.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(DT)

  if str(main.rooms.active_room.get("id", "")) != "room_11":
    _fail("MAIN_DRIFT_WRONG_FAIL: drift_room")
    return

  main.rooms.active_room["driftLaneSpeed"] = 0.0
  main.rooms.active_room["driftPhase"] = 0.0
  main.rooms.active_room["driftWindowSpeed"] = 0.0
  main.rooms.active_room["driftWindowThreshold"] = -1.0
  main.rooms.active_room["driftWindowOpen"] = 1
  main.rooms.active_room["driftDir"] = 1
  main.rooms.active_room["driftSwap"] = 999.0
  main.rooms.active_room["driftChain"] = 3.0
  main.rooms.active_room["progress"] = 2.0
  main.rooms.active_room["timer"] = 8.0
  main.rooms.active_room["active"] = true
  main.rooms.active_room["done"] = false
  main.state.score = 0
  main.state.applause = 10.0
  main.state.overclock["meter"] = 0.0
  main.state.suspicion = 5.0

  var band: Dictionary = main.rooms._get_room_drift_band(main.rooms.active_room)
  main.world_player.global_position = Vector2(float(band.get("center", 0.0)), float(band.get("y", 0.0)))
  main.world_player.velocity = Vector2(-180.0, 0.0)
  main._sync_world_to_state(DT)

  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")

  if float(main.rooms.active_room.get("progress", 0.0)) >= 2.0:
    _fail("MAIN_DRIFT_WRONG_FAIL: progress_should_penalize")
    return
  if float(main.state.score) != 0.0:
    _fail("MAIN_DRIFT_WRONG_FAIL: score_should_not_change")
    return
  if absf(float(main.state.applause) - 10.0) > 0.02:
    _fail("MAIN_DRIFT_WRONG_FAIL: applause_should_not_change")
    return
  if float(main.state.overclock.get("meter", 0.0)) != 0.0:
    _fail("MAIN_DRIFT_WRONG_FAIL: overclock_should_not_change")
    return
  if float(main.state.suspicion) <= 5.0:
    _fail("MAIN_DRIFT_WRONG_FAIL: suspicion_not_awarded")
    return

  print("MAIN_DRIFT_WRONG_PASS")
  quit()

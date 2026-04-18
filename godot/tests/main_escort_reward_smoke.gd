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
  main.world_player.global_position = Vector2(7400.0, 386.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(DT)

  if str(main.rooms.active_room.get("id", "")) != "room_8":
    _fail("MAIN_ESCORT_REWARD_FAIL: escort_room")
    return

  main.rooms.active_room["escortX"] = float(main.rooms.active_room.get("x", 0.0)) + 120.0
  main.rooms.active_room["escortY"] = float(main.rooms.active_room.get("nodeY", 390.0))
  main.rooms.active_room["escortStability"] = 50.0
  main.rooms.active_room["progress"] = 1.0
  main.rooms.active_room["timer"] = 8.0
  main.rooms.active_room["active"] = true
  main.rooms.active_room["done"] = false
  main.state.score = 0
  main.state.applause = 10.0
  main.state.suspicion = 5.0

  main.world_player.global_position = Vector2(
    float(main.rooms.active_room.get("escortX", 0.0)),
    float(main.rooms.active_room.get("escortY", 390.0))
  )
  main.world_player.velocity = Vector2.ZERO
  main._sync_world_to_state(DT)

  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")

  if float(main.rooms.active_room.get("progress", 0.0)) <= 1.0:
    _fail("MAIN_ESCORT_REWARD_FAIL: progress_not_advanced")
    return
  if float(main.state.score) <= 0.0:
    _fail("MAIN_ESCORT_REWARD_FAIL: score_not_awarded")
    return
  if float(main.state.applause) <= 10.0:
    _fail("MAIN_ESCORT_REWARD_FAIL: applause_not_awarded")
    return
  if absf(float(main.state.suspicion) - 5.0) > 0.02:
    _fail("MAIN_ESCORT_REWARD_FAIL: suspicion_should_not_change")
    return

  print("MAIN_ESCORT_REWARD_PASS")
  quit()

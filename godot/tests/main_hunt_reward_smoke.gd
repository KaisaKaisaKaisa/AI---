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

  main.state.mode = "running"
  main.world_player.global_position = Vector2(5500.0, 386.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(DT)

  if str(main.rooms.active_room.get("id", "")) != "room_6":
    _fail("MAIN_HUNT_REWARD_FAIL: hunt_room")
    return

  main.boss_system.range_min_x = 999999.0
  main.rooms.active_room["huntMode"] = "trace"
  main.rooms.active_room["huntWindowed"] = false
  main.rooms.active_room["huntWindowOpen"] = 1
  main.rooms.active_room["huntRewardMul"] = 1.16
  main.rooms.active_room["progress"] = 1.0
  main.rooms.active_room["timer"] = 8.0
  main.state.score = 0
  main.state.applause = 10.0
  main.state.overclock["meter"] = 0.0

  var true_x := float(main.rooms.active_room.get("huntX", main.rooms.active_room.get("nodeX", 0.0)))
  var true_y := float(main.rooms.active_room.get("huntY", main.rooms.active_room.get("nodeY", 386.0)))
  main.world_player.global_position = Vector2(true_x, true_y)
  main.world_player.velocity = Vector2.ZERO
  main._sync_world_to_state(DT)

  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")

  if float(main.rooms.active_room.get("progress", 0.0)) <= 1.0:
    _fail("MAIN_HUNT_REWARD_FAIL: progress_not_advanced")
    return
  if float(main.state.score) <= 0.0:
    _fail("MAIN_HUNT_REWARD_FAIL: score_not_awarded")
    return
  if float(main.state.applause) <= 10.0:
    _fail("MAIN_HUNT_REWARD_FAIL: applause_not_awarded")
    return
  if float(main.state.overclock.get("meter", 0.0)) <= 0.0:
    _fail("MAIN_HUNT_REWARD_FAIL: overclock_not_awarded")
    return

  print("MAIN_HUNT_REWARD_PASS")
  quit()

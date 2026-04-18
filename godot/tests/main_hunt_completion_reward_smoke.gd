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
  main.world_player.global_position = Vector2(5500.0, 386.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(DT)

  if str(main.rooms.active_room.get("id", "")) != "room_6":
    _fail("MAIN_HUNT_COMPLETION_REWARD_FAIL: hunt_room")
    return

  main.rooms.active_room["huntMode"] = "trace"
  main.rooms.active_room["huntWindowed"] = false
  main.rooms.active_room["huntWindowOpen"] = 1
  main.rooms.active_room["huntRewardMul"] = 1.16
  main.rooms.active_room["target"] = 2.0
  main.rooms.active_room["progress"] = 0.7
  main.rooms.active_room["timer"] = 8.0
  main.rooms.active_room["active"] = true
  main.rooms.active_room["done"] = false
  main.rooms.active_room["huntBaseX"] = 5550.0
  main.rooms.active_room["huntBaseY"] = 520.0
  main.rooms.active_room["huntAmp"] = 0.0
  main.rooms.active_room["huntSpeed"] = 0.0
  main.rooms.active_room["huntPhase"] = 0.0
  main.chapters.current_index = 3
  main._last_chapter_index = 3
  main.state.chapter["index"] = 3
  main.state.score = 0
  main.state.applause = 10.0
  main.state.overclock["meter"] = 0.0

  var hunt_ctx: Dictionary = main.rooms.refresh_active_hunt_state()
  var true_target: Dictionary = hunt_ctx.get("trueTarget", {})
  var true_x := float(true_target.get("x", main.rooms.active_room.get("huntX", 5640.0)))
  var true_y := float(true_target.get("y", main.rooms.active_room.get("huntY", 386.0)))
  main.world_player.global_position = Vector2(true_x, true_y)
  main.world_player.velocity = Vector2.ZERO
  main._sync_world_to_state(DT)

  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")

  if not bool(main.rooms.rooms[5].get("done", false)):
    _fail("MAIN_HUNT_COMPLETION_REWARD_FAIL: room_not_completed")
    return
  if bool(main.rooms.rooms[5].get("active", true)):
    _fail("MAIN_HUNT_COMPLETION_REWARD_FAIL: room_still_active")
    return
  if int(main.state.score) != 586:
    _fail("MAIN_HUNT_COMPLETION_REWARD_FAIL: expected_score_586_got_%d" % int(main.state.score))
    return
  if absf(float(main.state.applause) - 14.95) > 0.02:
    _fail("MAIN_HUNT_COMPLETION_REWARD_FAIL: expected_applause_14_95_got_%f" % float(main.state.applause))
    return
  if absf(float(main.state.overclock.get("meter", 0.0)) - 22.2) > 0.02:
    _fail("MAIN_HUNT_COMPLETION_REWARD_FAIL: expected_overclock_22_2_got_%f" % float(main.state.overclock.get("meter", 0.0)))
    return

  print("MAIN_HUNT_COMPLETION_REWARD_PASS")
  quit()

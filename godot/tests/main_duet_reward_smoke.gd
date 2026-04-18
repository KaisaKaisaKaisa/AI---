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
  main.world_player.global_position = Vector2(4600.0, 386.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(DT)

  if str(main.rooms.active_room.get("id", "")) != "room_5":
    _fail("MAIN_DUET_REWARD_FAIL: duet_room")
    return

  main.rooms.active_room["duetActive"] = 0
  main.rooms.active_room["duetSwap"] = 10.0
  main.rooms.active_room["duetWindowOpen"] = 1
  main.rooms.active_room["duetWindowSpeed"] = 0.0
  main.rooms.active_room["duetPhase"] = PI * 0.5
  main.rooms.active_room["progress"] = 1.0
  main.rooms.active_room["timer"] = 8.0
  main.rooms.active_room["active"] = true
  main.rooms.active_room["done"] = false
  main.state.score = 0
  main.state.applause = 10.0
  main.state.suspicion = 5.0

  var active_pos: Dictionary = main.rooms._get_duet_active_position(main.rooms.active_room)
  main.world_player.global_position = Vector2(float(active_pos.get("x", 0.0)), float(active_pos.get("y", 0.0)))
  main.world_player.velocity = Vector2.ZERO
  main._sync_world_to_state(DT)

  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")

  if float(main.rooms.active_room.get("progress", 0.0)) <= 1.0:
    _fail("MAIN_DUET_REWARD_FAIL: progress_not_advanced")
    return
  if float(main.state.score) <= 0.0:
    _fail("MAIN_DUET_REWARD_FAIL: score_not_awarded")
    return
  if float(main.state.applause) <= 10.0:
    _fail("MAIN_DUET_REWARD_FAIL: applause_not_awarded")
    return
  if absf(float(main.state.suspicion) - 5.0) > 0.02:
    _fail("MAIN_DUET_REWARD_FAIL: suspicion_should_not_change_on_success")
    return

  print("MAIN_DUET_REWARD_PASS")
  quit()

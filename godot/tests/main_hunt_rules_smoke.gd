extends SceneTree

const DT := 1.0 / 60.0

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
    push_error("MAIN_HUNT_RULES_FAIL: hunt_room")
    quit()
    return

  main.rooms.active_room["huntMode"] = "twin"
  main.rooms.active_room["huntTrueIndex"] = 0
  var targets: Array = main.rooms._get_room_hunt_targets(main.rooms.active_room)
  if targets.size() != 2:
    push_error("MAIN_HUNT_RULES_FAIL: twin_targets")
    quit()
    return
  var decoy: Dictionary = targets[1]
  main.rooms.active_room["progress"] = 3.0
  main.world_player.global_position = Vector2(float(decoy.get("x", 0.0)), float(decoy.get("y", 0.0)))
  main.world_player.velocity = Vector2.ZERO
  main._sync_world_to_state(DT)
  var before := float(main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")
  if float(main.rooms.active_room.get("progress", 0.0)) >= before:
    push_error("MAIN_HUNT_RULES_FAIL: decoy_should_penalize")
    quit()
    return

  main.rooms.active_room["huntMode"] = "burst"
  main.rooms.active_room["huntWindowed"] = true
  main.rooms.active_room["huntWindowThreshold"] = 2.0
  main.rooms.active_room["progress"] = 2.0
  main.world_player.global_position = Vector2(float(main.rooms.active_room.get("huntX", main.rooms.active_room.get("nodeX", 0.0))), float(main.rooms.active_room.get("huntY", main.rooms.active_room.get("nodeY", 386.0))))
  main.world_player.velocity = Vector2.ZERO
  main._sync_world_to_state(DT)
  before = float(main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")
  if float(main.rooms.active_room.get("progress", 0.0)) >= before:
    push_error("MAIN_HUNT_RULES_FAIL: closed_window_should_penalize")
    quit()
    return

  print("MAIN_HUNT_RULES_PASS")
  quit()

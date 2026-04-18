extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  if not InputMap.has_action("interact"):
    push_error("MAIN_ROOM_INTERACTION_FAIL: action_missing")
    quit()
    return

  main.world_player.global_position.x = 2980.0
  main.world_player.global_position.y = 384.0
  main.state.mode = "running"
  main._update_game(1.0 / 60.0)

  if str(main.rooms.active_room.get("id", "")) != "room_3":
    push_error("MAIN_ROOM_INTERACTION_FAIL: relay_room")
    quit()
    return

  var before := float(main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  main._update_game(1.0 / 60.0)
  Input.action_release("interact")

  if float(main.rooms.active_room.get("progress", 0.0)) <= before:
    push_error("MAIN_ROOM_INTERACTION_FAIL: relay_progress")
    quit()
    return

  print("MAIN_ROOM_INTERACTION_PASS")
  quit()

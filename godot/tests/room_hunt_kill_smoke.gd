extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 5500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_6":
    push_error("ROOM_HUNT_KILL_FAIL: wrong_room")
    quit()
    return

  var before := float(room_system.active_room.get("progress", 0.0))
  room_system.add_kill()
  if float(room_system.active_room.get("progress", 0.0)) != before:
    push_error("ROOM_HUNT_KILL_FAIL: progress_changed")
    quit()
    return

  print("ROOM_HUNT_KILL_PASS")
  quit()

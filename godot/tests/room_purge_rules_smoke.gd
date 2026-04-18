extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 950.0, false)
  if str(room_system.active_room.get("id", "")) != "room_1":
    push_error("ROOM_PURGE_RULES_FAIL: purge_room")
    quit()
    return

  if float(room_system.active_room.get("timer", -1.0)) > 0.01:
    push_error("ROOM_PURGE_RULES_FAIL: purge_should_not_start_with_timer")
    quit()
    return

  room_system.update(20.0, 950.0, false)
  if bool(room_system.rooms[0].get("done", false)):
    push_error("ROOM_PURGE_RULES_FAIL: purge_should_not_timeout_fail")
    quit()
    return
  if not bool(room_system.rooms[0].get("active", false)):
    push_error("ROOM_PURGE_RULES_FAIL: purge_should_stay_active")
    quit()
    return

  room_system.add_kill()
  room_system.add_kill()
  room_system.add_kill()
  if not bool(room_system.rooms[0].get("done", false)):
    push_error("ROOM_PURGE_RULES_FAIL: purge_should_complete_on_kills")
    quit()
    return

  print("ROOM_PURGE_RULES_PASS")
  quit()

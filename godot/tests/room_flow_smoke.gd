extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 950.0, false)
  if not bool(room_system.active_room.get("active", false)):
    push_error("ROOM_FLOW_FAIL: purge_not_started")
    quit()
    return
  if str(room_system.active_room.get("id", "")) != "room_1":
    push_error("ROOM_FLOW_FAIL: purge_wrong_room")
    quit()
    return
  room_system.add_kill()
  room_system.add_kill()
  room_system.add_kill()
  if not bool(room_system.rooms[0].get("done", false)):
    push_error("ROOM_FLOW_FAIL: purge_not_completed")
    quit()
    return

  room_system.update(0.1, 2800.0, false)
  if str(room_system.active_room.get("id", "")) != "room_3":
    push_error("ROOM_FLOW_FAIL: relay_wrong_room")
    quit()
    return
  room_system.update(0.1, 2800.0, true)
  if float(room_system.active_room.get("progress", 0.0)) < 1.0:
    push_error("ROOM_FLOW_FAIL: relay_progress")
    quit()
    return

  room_system.update(0.1, 13550.0, false)
  if str(room_system.active_room.get("id", "")) != "room_13":
    push_error("ROOM_FLOW_FAIL: sprint_wrong_room")
    quit()
    return
  var before := float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 13550.0, false)
  if float(room_system.active_room.get("progress", 0.0)) != before:
    push_error("ROOM_FLOW_FAIL: sprint_should_not_auto_progress")
    quit()
    return

  print("ROOM_FLOW_PASS")
  quit()

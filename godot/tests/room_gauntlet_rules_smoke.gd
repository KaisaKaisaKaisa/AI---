extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 8500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_9":
    push_error("ROOM_GAUNTLET_RULES_FAIL: gauntlet_room")
    quit()
    return

  if str(room_system.active_room.get("gauntletRole", "")) != "lure":
    push_error("ROOM_GAUNTLET_RULES_FAIL: director_role")
    quit()
    return

  if int(room_system.active_room.get("gauntletNeed", 0)) != 6:
    push_error("ROOM_GAUNTLET_RULES_FAIL: gauntlet_need")
    quit()
    return

  if absf(float(room_system.active_room.get("timer", 0.0)) - 19.2) > 0.05:
    push_error("ROOM_GAUNTLET_RULES_FAIL: timer_init")
    quit()
    return

  if absf(float(room_system.active_room.get("gauntletTotal", 0.0)) - 19.3) > 0.05:
    push_error("ROOM_GAUNTLET_RULES_FAIL: total_init")
    quit()
    return

  if absf(float(room_system.active_room.get("spawnCd", 0.0)) - 0.566) > 0.06:
    push_error("ROOM_GAUNTLET_RULES_FAIL: spawn_cd_init")
    quit()
    return

  var need := int(room_system.active_room.get("gauntletNeed", 0))
  for _i in range(need):
    room_system.add_kill()
  if bool(room_system.rooms[8].get("done", false)):
    push_error("ROOM_GAUNTLET_RULES_FAIL: should_not_complete_before_timer")
    quit()
    return

  room_system.active_room["progress"] = float(need - 1)
  room_system.active_room["timer"] = 0.01
  room_system.update(0.2, 8500.0, false)
  if bool(room_system.rooms[8].get("done", false)):
    push_error("ROOM_GAUNTLET_RULES_FAIL: timeout_without_need_should_not_complete")
    quit()
    return
  if not bool(room_system.rooms[8].get("active", false)):
    push_error("ROOM_GAUNTLET_RULES_FAIL: timeout_without_need_should_stay_active")
    quit()
    return

  room_system.add_kill()
  room_system.update(0.05, 8500.0, false)
  if not bool(room_system.rooms[8].get("done", false)):
    push_error("ROOM_GAUNTLET_RULES_FAIL: timer_zero_and_need_met_should_complete")
    quit()
    return

  print("ROOM_GAUNTLET_RULES_PASS")
  quit()

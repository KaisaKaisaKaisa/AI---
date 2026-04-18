extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 4600.0, false)
  if str(room_system.active_room.get("id", "")) != "room_5":
    push_error("ROOM_DUET_RULES_FAIL: duet_room")
    quit()
    return

  room_system.active_room["duetActive"] = 0
  room_system.active_room["duetSwap"] = 10.0
  room_system.active_room["duetWindowSpeed"] = 0.0
  room_system.active_room["duetPhase"] = PI * 0.5
  var active_pos: Dictionary = room_system._get_duet_active_position(room_system.active_room)
  room_system.active_room["playerX"] = float(active_pos.get("x", 0.0))
  room_system.active_room["playerY"] = float(active_pos.get("y", 0.0))
  var progress_before := float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 4600.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_DUET_RULES_FAIL: near_active_should_gain_progress")
    quit()
    return

  room_system.active_room["progress"] = 2.0
  room_system.active_room["timer"] = 0.01
  room_system.active_room["duetHintCd"] = 0.0
  room_system.update(0.2, 4600.0, false)
  if bool(room_system.active_room.get("done", false)):
    push_error("ROOM_DUET_RULES_FAIL: timeout_should_not_fail_room")
    quit()
    return
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_DUET_RULES_FAIL: timeout_should_penalize")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_DUET_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_DUET_RULES_PASS")
  quit()

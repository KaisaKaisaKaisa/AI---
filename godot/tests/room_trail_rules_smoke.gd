extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 11500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_10":
    push_error("ROOM_TRAIL_RULES_FAIL: trail_room")
    quit()
    return

  room_system.active_room["trailRouteSpeed"] = 0.0
  room_system.active_room["trailPhase"] = 0.0
  room_system.active_room["trailWindowThreshold"] = -1.0
  room_system.active_room["trailStep"] = 0
  var trail_nodes: Array = room_system._get_room_trail_nodes(room_system.active_room)
  var expected_idx: int = room_system._get_trail_expected_index(room_system.active_room)
  var expected_node: Dictionary = trail_nodes[expected_idx]
  room_system.active_room["playerX"] = float(expected_node.get("x", 0.0))
  room_system.active_room["playerY"] = float(expected_node.get("y", 0.0))
  var progress_before := float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 11500.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_TRAIL_RULES_FAIL: near_expected_should_gain_progress")
    quit()
    return

  room_system.active_room["progress"] = 2.0
  room_system.active_room["trailStep"] = 2
  room_system.active_room["trailChain"] = 3.0
  room_system.active_room["trailTimeoutPenalty"] = 1.0
  room_system.active_room["timer"] = 0.01
  room_system.update(0.2, 11500.0, false)
  if bool(room_system.active_room.get("done", false)):
    push_error("ROOM_TRAIL_RULES_FAIL: timeout_should_not_fail_room")
    quit()
    return
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_TRAIL_RULES_FAIL: timeout_should_penalize_progress")
    quit()
    return
  if int(room_system.active_room.get("trailStep", 0)) >= 2:
    push_error("ROOM_TRAIL_RULES_FAIL: timeout_should_penalize_step")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_TRAIL_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_TRAIL_RULES_PASS")
  quit()

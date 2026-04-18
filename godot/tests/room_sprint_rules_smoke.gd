extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 13550.0, false)
  if str(room_system.active_room.get("id", "")) != "room_13":
    push_error("ROOM_SPRINT_RULES_FAIL: sprint_room")
    quit()
    return

  room_system.active_room["sprintTrackSpeed"] = 0.0
  room_system.active_room["sprintPhase"] = 0.0
  room_system.active_room["sprintWindowThreshold"] = -1.0
  room_system.active_room["sprintGateCd"] = 0.0
  room_system.active_room["sprintIdx"] = 0
  room_system.active_room["playerActionOn"] = false
  var nodes: Array = room_system._get_room_sprint_checkpoints(room_system.active_room)
  var expected_idx: int = room_system._get_sprint_expected_index(room_system.active_room)
  var expected_node: Dictionary = nodes[expected_idx]
  room_system.active_room["playerX"] = float(expected_node.get("x", 0.0))
  room_system.active_room["playerY"] = float(expected_node.get("y", 0.0))
  room_system.active_room["playerVx"] = 220.0
  var progress_before := float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 13550.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_SPRINT_RULES_FAIL: fast_near_expected_should_gain_progress")
    quit()
    return

  room_system.active_room["sprintTrackSpeed"] = 0.0
  room_system.active_room["sprintPhase"] = 0.0
  room_system.active_room["sprintWindowThreshold"] = -1.0
  room_system.active_room["sprintGateCd"] = 0.0
  room_system.active_room["sprintIdx"] = 0
  room_system.active_room["playerActionOn"] = false
  nodes = room_system._get_room_sprint_checkpoints(room_system.active_room)
  expected_idx = room_system._get_sprint_expected_index(room_system.active_room)
  expected_node = nodes[expected_idx]
  room_system.active_room["progress"] = 1.0
  room_system.active_room["playerX"] = float(expected_node.get("x", 0.0)) + 140.0
  room_system.active_room["playerY"] = float(expected_node.get("y", 0.0))
  room_system.active_room["playerVx"] = 100.0
  progress_before = float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 13550.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_SPRINT_RULES_FAIL: near_track_should_slowly_gain_progress")
    quit()
    return

  room_system.active_room["progress"] = 2.0
  room_system.active_room["sprintChain"] = 3.0
  room_system.active_room["sprintTimeoutPenalty"] = 1.0
  room_system.active_room["timer"] = 0.01
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  room_system.active_room["playerVx"] = 0.0
  room_system.update(0.2, 13550.0, false)
  if bool(room_system.active_room.get("done", false)):
    push_error("ROOM_SPRINT_RULES_FAIL: timeout_should_not_fail_room")
    quit()
    return
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_SPRINT_RULES_FAIL: timeout_should_penalize_progress")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_SPRINT_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_SPRINT_RULES_PASS")
  quit()

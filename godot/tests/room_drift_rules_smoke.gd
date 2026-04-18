extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 12250.0, false)
  if str(room_system.active_room.get("id", "")) != "room_11":
    push_error("ROOM_DRIFT_RULES_FAIL: drift_room")
    quit()
    return

  room_system.active_room["driftLaneSpeed"] = 0.0
  room_system.active_room["driftPhase"] = 0.0
  room_system.active_room["driftWindowThreshold"] = -1.0
  room_system.active_room["driftDir"] = 1
  room_system.active_room["driftSwap"] = 999.0
  room_system.active_room["playerActionOn"] = false
  var band: Dictionary = room_system._get_room_drift_band(room_system.active_room)
  room_system.active_room["playerX"] = float(band.get("center", 0.0))
  room_system.active_room["playerY"] = float(band.get("y", 0.0))
  room_system.active_room["playerVx"] = 180.0
  var progress_before := float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 12250.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_DRIFT_RULES_FAIL: aligned_on_lane_should_gain_progress")
    quit()
    return

  room_system.active_room["driftLaneSpeed"] = 0.0
  room_system.active_room["driftPhase"] = 0.0
  room_system.active_room["driftWindowThreshold"] = -1.0
  room_system.active_room["driftDir"] = 1
  room_system.active_room["driftSwap"] = 999.0
  room_system.active_room["playerActionOn"] = false
  band = room_system._get_room_drift_band(room_system.active_room)
  room_system.active_room["progress"] = 1.0
  room_system.active_room["playerX"] = float(band.get("center", 0.0))
  room_system.active_room["playerY"] = float(band.get("y", 0.0))
  room_system.active_room["playerVx"] = -180.0
  progress_before = float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 12250.0, false)
  if float(room_system.active_room.get("progress", 0.0)) >= progress_before:
    push_error("ROOM_DRIFT_RULES_FAIL: wrong_direction_should_penalize")
    quit()
    return

  room_system.active_room["progress"] = 2.0
  room_system.active_room["driftChain"] = 3.0
  room_system.active_room["driftTimeoutPenalty"] = 1.0
  room_system.active_room["timer"] = 0.01
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  room_system.active_room["playerVx"] = 0.0
  room_system.update(0.2, 12250.0, false)
  if bool(room_system.active_room.get("done", false)):
    push_error("ROOM_DRIFT_RULES_FAIL: timeout_should_not_fail_room")
    quit()
    return
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_DRIFT_RULES_FAIL: timeout_should_penalize_progress")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_DRIFT_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_DRIFT_RULES_PASS")
  quit()

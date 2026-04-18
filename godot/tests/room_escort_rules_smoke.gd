extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 7400.0, false)
  if str(room_system.active_room.get("id", "")) != "room_8":
    push_error("ROOM_ESCORT_RULES_FAIL: escort_room")
    quit()
    return

  room_system.active_room["escortX"] = float(room_system.active_room.get("x", 0.0)) + 30.0
  room_system.active_room["escortY"] = float(room_system.active_room.get("nodeY", 390.0))
  room_system.active_room["escortStability"] = 50.0
  room_system.active_room["playerActionOn"] = false
  room_system.active_room["playerX"] = float(room_system.active_room.get("escortX", 0.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("escortY", 0.0))
  var escort_x_before := float(room_system.active_room.get("escortX", 0.0))
  var stability_before := float(room_system.active_room.get("escortStability", 0.0))
  room_system.update(0.5, 7400.0, false)
  if float(room_system.active_room.get("escortX", 0.0)) <= escort_x_before:
    push_error("ROOM_ESCORT_RULES_FAIL: near_should_move_faster")
    quit()
    return
  if float(room_system.active_room.get("escortStability", 0.0)) <= stability_before:
    push_error("ROOM_ESCORT_RULES_FAIL: near_should_restore_stability")
    quit()
    return

  room_system.active_room["escortX"] = float(room_system.active_room.get("x", 0.0)) + 120.0
  room_system.active_room["escortY"] = float(room_system.active_room.get("nodeY", 390.0))
  room_system.active_room["escortStability"] = 40.0
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  stability_before = float(room_system.active_room.get("escortStability", 0.0))
  room_system.update(0.5, 7400.0, false)
  if float(room_system.active_room.get("escortStability", 0.0)) >= stability_before:
    push_error("ROOM_ESCORT_RULES_FAIL: far_should_lose_stability")
    quit()
    return

  room_system.active_room["escortX"] = float(room_system.active_room.get("x", 0.0)) + 220.0
  room_system.active_room["escortY"] = float(room_system.active_room.get("nodeY", 390.0))
  room_system.active_room["escortStability"] = 10.0
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  escort_x_before = float(room_system.active_room.get("escortX", 0.0))
  room_system.update(0.5, 7400.0, false)
  if float(room_system.active_room.get("escortX", 0.0)) >= escort_x_before:
    push_error("ROOM_ESCORT_RULES_FAIL: low_stability_should_push_back")
    quit()
    return

  room_system.active_room["escortX"] = float(room_system.active_room.get("x", 0.0)) + 220.0
  room_system.active_room["escortY"] = float(room_system.active_room.get("nodeY", 390.0))
  room_system.active_room["escortStability"] = 40.0
  room_system.active_room["timer"] = 0.01
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  stability_before = float(room_system.active_room.get("escortStability", 0.0))
  room_system.update(0.2, 7400.0, false)
  if bool(room_system.active_room.get("done", false)):
    push_error("ROOM_ESCORT_RULES_FAIL: timeout_should_not_fail_room")
    quit()
    return
  if float(room_system.active_room.get("escortStability", 0.0)) >= stability_before:
    push_error("ROOM_ESCORT_RULES_FAIL: timeout_should_penalize_stability")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_ESCORT_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_ESCORT_RULES_PASS")
  quit()

extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 5500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_6":
    push_error("ROOM_HUNT_RULES_FAIL: hunt_room")
    quit()
    return

  if str(room_system.active_room.get("huntMode", "")) != "twin":
    push_error("ROOM_HUNT_RULES_FAIL: default_mode_should_be_twin")
    quit()
    return

  var twin_targets: Array = room_system._get_room_hunt_targets(room_system.active_room)
  if twin_targets.size() != 2:
    push_error("ROOM_HUNT_RULES_FAIL: twin_should_have_two_targets")
    quit()
    return

  room_system.active_room["huntMode"] = "twin"
  room_system.active_room["huntTrueIndex"] = 0
  room_system.active_room["progress"] = 3.0
  room_system.active_room["playerX"] = float(twin_targets[1].get("x", 0.0))
  room_system.active_room["playerY"] = float(twin_targets[1].get("y", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) >= 3.0:
    push_error("ROOM_HUNT_RULES_FAIL: decoy_should_penalize")
    quit()
    return

  room_system.active_room["huntMode"] = "burst"
  room_system.active_room["huntWindowed"] = true
  room_system.active_room["huntWindowThreshold"] = 2.0
  room_system.active_room["progress"] = 2.0
  room_system._refresh_hunt_room_state(room_system.active_room)
  room_system.active_room["playerX"] = float(room_system.active_room.get("huntX", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("huntY", room_system.active_room.get("nodeY", 386.0)))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_HUNT_RULES_FAIL: closed_window_interact_should_penalize")
    quit()
    return

  room_system.active_room["huntMode"] = "trace"
  room_system.active_room["huntWindowed"] = false
  room_system.active_room["progress"] = 4.0
  room_system.active_room["timer"] = 0.01
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 260.0
  room_system.active_room["playerY"] = 0.0
  room_system.update(0.2, 5500.0, false)
  if float(room_system.active_room.get("progress", 0.0)) >= 4.0:
    push_error("ROOM_HUNT_RULES_FAIL: timeout_should_penalize")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_HUNT_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  room_system.active_room["huntMode"] = "trace"
  room_system.active_room["huntWindowed"] = false
  room_system.active_room["huntWindowOpen"] = 1
  room_system.active_room["huntGainBase"] = 0.68
  room_system.active_room["huntGainAction"] = 0.9
  room_system.active_room["huntEdgeGain"] = 0.14
  room_system.active_room["huntFarLoss"] = 0.052
  room_system.active_room["progress"] = 1.0
  room_system.active_room["timer"] = 8.0
  room_system.active_room["playerX"] = float(room_system.active_room.get("huntX", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("huntY", room_system.active_room.get("nodeY", 386.0)))
  room_system.active_room["playerVx"] = 0.0
  room_system._tick_room_progress(room_system.active_room, 0.3, false)
  if float(room_system.active_room.get("progress", 0.0)) <= 1.0:
    push_error("ROOM_HUNT_RULES_FAIL: near_true_target_should_auto_gain")
    quit()
    return

  print("ROOM_HUNT_RULES_PASS")
  quit()

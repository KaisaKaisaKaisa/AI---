extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 1900.0, false)
  if str(room_system.active_room.get("id", "")) != "room_2":
    push_error("ROOM_PRECISION_FAIL: seal_room")
    quit()
    return
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var seal_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != seal_before:
    push_error("ROOM_PRECISION_FAIL: seal_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 2800.0, false)
  if str(room_system.active_room.get("id", "")) != "room_3":
    push_error("ROOM_PRECISION_FAIL: relay_room")
    quit()
    return
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var relay_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != relay_before:
    push_error("ROOM_PRECISION_FAIL: relay_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 3700.0, false)
  if str(room_system.active_room.get("id", "")) != "room_4":
    push_error("ROOM_PRECISION_FAIL: cipher_room")
    quit()
    return
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var cipher_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != cipher_before:
    push_error("ROOM_PRECISION_FAIL: cipher_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 4600.0, false)
  if str(room_system.active_room.get("id", "")) != "room_5":
    push_error("ROOM_PRECISION_FAIL: duet_room")
    quit()
    return
  room_system.active_room["duetWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var duet_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != duet_before:
    push_error("ROOM_PRECISION_FAIL: duet_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 5500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_6":
    push_error("ROOM_PRECISION_FAIL: hunt_room")
    quit()
    return
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var hunt_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != hunt_before:
    push_error("ROOM_PRECISION_FAIL: hunt_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 6500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_7":
    push_error("ROOM_PRECISION_FAIL: weave_room")
    quit()
    return
  room_system.active_room["weaveWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var weave_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != weave_before:
    push_error("ROOM_PRECISION_FAIL: weave_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 11500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_10":
    push_error("ROOM_PRECISION_FAIL: trail_room")
    quit()
    return
  room_system.active_room["trailWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 200.0
  room_system.active_room["playerY"] = 0.0
  var trail_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != trail_before:
    push_error("ROOM_PRECISION_FAIL: trail_should_require_proximity")
    quit()
    return

  room_system.update(0.1, 12250.0, false)
  if str(room_system.active_room.get("id", "")) != "room_11":
    push_error("ROOM_PRECISION_FAIL: drift_room")
    quit()
    return
  room_system.active_room["driftWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("driftX", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("driftY", room_system.active_room.get("nodeY", 388.0)))
  room_system.active_room["playerVx"] = -160.0
  room_system.active_room["driftDir"] = 1
  var drift_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != drift_before:
    push_error("ROOM_PRECISION_FAIL: drift_should_require_direction")
    quit()
    return

  room_system.update(0.1, 13550.0, false)
  if str(room_system.active_room.get("id", "")) != "room_13":
    push_error("ROOM_PRECISION_FAIL: sprint_room")
    quit()
    return
  room_system.active_room["sprintWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("sprintX", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("sprintY", room_system.active_room.get("nodeY", 388.0)))
  room_system.active_room["playerVx"] = 0.0
  var sprint_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) != sprint_before:
    push_error("ROOM_PRECISION_FAIL: sprint_should_require_speed")
    quit()
    return

  print("ROOM_PRECISION_PASS")
  quit()

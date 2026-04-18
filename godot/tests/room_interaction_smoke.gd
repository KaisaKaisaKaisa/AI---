extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 1900.0, false)
  if str(room_system.active_room.get("id", "")) != "room_2":
    push_error("ROOM_INTERACTION_FAIL: seal_room")
    quit()
    return
  room_system.active_room["playerX"] = float(room_system.active_room.get("nodeX", 0.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("nodeY", 390.0))
  room_system.trigger_active_room_interaction()
  if not bool(room_system.rooms[1].get("done", false)):
    push_error("ROOM_INTERACTION_FAIL: seal_done")
    quit()
    return

  room_system.update(0.1, 2800.0, false)
  if str(room_system.active_room.get("id", "")) != "room_3":
    push_error("ROOM_INTERACTION_FAIL: relay_room")
    quit()
    return
  room_system.active_room["playerX"] = float(room_system.active_room.get("nodeX", 0.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("nodeY", 384.0))
  var relay_timer_before := float(room_system.active_room.get("timer", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= 0.0:
    push_error("ROOM_INTERACTION_FAIL: relay_progress")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) >= relay_timer_before:
    push_error("ROOM_INTERACTION_FAIL: relay_timer")
    quit()
    return

  room_system.update(0.1, 3700.0, false)
  if str(room_system.active_room.get("id", "")) != "room_4":
    push_error("ROOM_INTERACTION_FAIL: cipher_room")
    quit()
    return
  var cipher_count: int = max(2, int(room_system.active_room.get("target", 2)))
  var cipher_expected: int = room_system._get_cipher_expected_node_index(room_system.active_room)
  var cipher_node: Dictionary = room_system._get_room_cipher_node_position(room_system.active_room, cipher_expected, cipher_count)
  room_system.active_room["playerX"] = float(cipher_node.get("x", 0.0))
  room_system.active_room["playerY"] = float(cipher_node.get("y", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) < 1.0:
    push_error("ROOM_INTERACTION_FAIL: cipher_progress")
    quit()
    return
  if int(room_system.active_room.get("cipherStep", 0)) < 1:
    push_error("ROOM_INTERACTION_FAIL: cipher_step")
    quit()
    return

  room_system.update(0.1, 4600.0, false)
  if str(room_system.active_room.get("id", "")) != "room_5":
    push_error("ROOM_INTERACTION_FAIL: duet_room")
    quit()
    return
  room_system.active_room["duetWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("duetX1", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("duetY1", room_system.active_room.get("nodeY", 390.0)))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= 0.0:
    push_error("ROOM_INTERACTION_FAIL: duet_progress")
    quit()
    return

  room_system.update(0.1, 5500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_6":
    push_error("ROOM_INTERACTION_FAIL: hunt_room")
    quit()
    return
  room_system.active_room["huntWindowed"] = false
  room_system.active_room["playerX"] = float(room_system.active_room.get("huntX", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("huntY", room_system.active_room.get("nodeY", 386.0)))
  var hunt_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= hunt_before:
    push_error("ROOM_INTERACTION_FAIL: hunt_progress")
    quit()
    return

  room_system.update(0.1, 6500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_7":
    push_error("ROOM_INTERACTION_FAIL: weave_room")
    quit()
    return
  room_system.active_room["weaveWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("weaveX", room_system.active_room.get("nodeX", 0.0))) - float(room_system.active_room.get("weaveOffset", 0.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("weaveY", room_system.active_room.get("nodeY", 388.0)))
  var weave_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= weave_before:
    push_error("ROOM_INTERACTION_FAIL: weave_progress")
    quit()
    return

  room_system.update(0.1, 7400.0, false)
  if str(room_system.active_room.get("id", "")) != "room_8":
    push_error("ROOM_INTERACTION_FAIL: escort_room")
    quit()
    return
  room_system.active_room["escortStability"] = 40.0
  room_system.active_room["playerX"] = float(room_system.active_room.get("escortX", room_system.active_room.get("x", 0.0) + 30.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("escortY", room_system.active_room.get("nodeY", 390.0)))
  var escort_x_before := float(room_system.active_room.get("escortX", 0.0))
  var escort_stability_before := float(room_system.active_room.get("escortStability", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("escortX", 0.0)) <= escort_x_before:
    push_error("ROOM_INTERACTION_FAIL: escort_x")
    quit()
    return
  if float(room_system.active_room.get("escortStability", 0.0)) <= escort_stability_before:
    push_error("ROOM_INTERACTION_FAIL: escort_stability")
    quit()
    return

  room_system.update(0.1, 11500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_10":
    push_error("ROOM_INTERACTION_FAIL: trail_room")
    quit()
    return
  room_system.active_room["trailWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("trailX", room_system.active_room.get("nodeX", 0.0))) - float(room_system.active_room.get("trailSpread", 0.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("trailY", room_system.active_room.get("nodeY", 388.0)))
  var trail_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= trail_before:
    push_error("ROOM_INTERACTION_FAIL: trail_progress")
    quit()
    return

  room_system.update(0.1, 12250.0, false)
  if str(room_system.active_room.get("id", "")) != "room_11":
    push_error("ROOM_INTERACTION_FAIL: drift_room")
    quit()
    return
  room_system.active_room["driftWindowOpen"] = 1
  room_system.active_room["driftDir"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("driftX", room_system.active_room.get("nodeX", 0.0)))
  room_system.active_room["playerY"] = float(room_system.active_room.get("driftY", room_system.active_room.get("nodeY", 388.0)))
  room_system.active_room["playerVx"] = 160.0
  var drift_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= drift_before:
    push_error("ROOM_INTERACTION_FAIL: drift_progress")
    quit()
    return

  room_system.update(0.1, 13550.0, false)
  if str(room_system.active_room.get("id", "")) != "room_13":
    push_error("ROOM_INTERACTION_FAIL: sprint_room")
    quit()
    return
  room_system.active_room["sprintWindowOpen"] = 1
  room_system.active_room["playerX"] = float(room_system.active_room.get("sprintX", room_system.active_room.get("nodeX", 0.0))) - float(room_system.active_room.get("sprintSpread", 0.0))
  room_system.active_room["playerY"] = float(room_system.active_room.get("sprintY", room_system.active_room.get("nodeY", 388.0)))
  room_system.active_room["playerVx"] = 220.0
  var sprint_before := float(room_system.active_room.get("progress", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) <= sprint_before:
    push_error("ROOM_INTERACTION_FAIL: sprint_progress")
    quit()
    return

  print("ROOM_INTERACTION_PASS")
  quit()

extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 3700.0, false)
  if str(room_system.active_room.get("id", "")) != "room_4":
    push_error("ROOM_MODES_FAIL: cipher_room")
    quit()
    return
  if str(room_system.active_room.get("cipherRule", "")) == "":
    push_error("ROOM_MODES_FAIL: cipher_rule")
    quit()
    return
  if int(room_system.active_room.get("cipherOrder", []).size()) != int(room_system.active_room.get("target", 0)):
    push_error("ROOM_MODES_FAIL: cipher_order")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 18.0:
    push_error("ROOM_MODES_FAIL: cipher_timer")
    quit()
    return

  room_system.update(0.1, 4600.0, false)
  if str(room_system.active_room.get("id", "")) != "room_5":
    push_error("ROOM_MODES_FAIL: duet_room")
    quit()
    return
  if int(room_system.active_room.get("duetActive", -1)) < 0:
    push_error("ROOM_MODES_FAIL: duet_active")
    quit()
    return
  if float(room_system.active_room.get("duetSwap", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: duet_swap")
    quit()
    return
  if float(room_system.active_room.get("duetTotal", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: duet_total")
    quit()
    return

  room_system.update(0.1, 5500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_6":
    push_error("ROOM_MODES_FAIL: hunt_room")
    quit()
    return
  if str(room_system.active_room.get("huntMode", "")) == "":
    push_error("ROOM_MODES_FAIL: hunt_mode")
    quit()
    return
  if float(room_system.active_room.get("huntX", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: hunt_x")
    quit()
    return
  if float(room_system.active_room.get("huntY", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: hunt_y")
    quit()
    return

  room_system.update(0.1, 6500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_7":
    push_error("ROOM_MODES_FAIL: weave_room")
    quit()
    return
  if int(room_system.active_room.get("weaveActive", -1)) < 0:
    push_error("ROOM_MODES_FAIL: weave_active")
    quit()
    return
  if float(room_system.active_room.get("weaveSwap", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: weave_swap")
    quit()
    return
  if float(room_system.active_room.get("weaveTotal", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: weave_total")
    quit()
    return

  room_system.update(0.1, 7400.0, false)
  if str(room_system.active_room.get("id", "")) != "room_8":
    push_error("ROOM_MODES_FAIL: escort_room")
    quit()
    return
  if float(room_system.active_room.get("escortX", 0.0)) <= float(room_system.active_room.get("x", 0.0)):
    push_error("ROOM_MODES_FAIL: escort_x")
    quit()
    return
  if float(room_system.active_room.get("escortStability", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: escort_stability")
    quit()
    return

  room_system.update(0.1, 11500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_10":
    push_error("ROOM_MODES_FAIL: trail_room")
    quit()
    return
  if int(room_system.active_room.get("trailCount", 0)) < 3:
    push_error("ROOM_MODES_FAIL: trail_count")
    quit()
    return
  if float(room_system.active_room.get("trailTotal", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: trail_total")
    quit()
    return

  room_system.update(0.1, 12250.0, false)
  if str(room_system.active_room.get("id", "")) != "room_11":
    push_error("ROOM_MODES_FAIL: drift_room")
    quit()
    return
  if abs(int(room_system.active_room.get("driftDir", 0))) != 1:
    push_error("ROOM_MODES_FAIL: drift_dir")
    quit()
    return
  if float(room_system.active_room.get("driftTotal", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: drift_total")
    quit()
    return

  room_system.update(0.1, 13550.0, false)
  if str(room_system.active_room.get("id", "")) != "room_13":
    push_error("ROOM_MODES_FAIL: sprint_room")
    quit()
    return
  if int(room_system.active_room.get("sprintCheckCount", 0)) < 3:
    push_error("ROOM_MODES_FAIL: sprint_check_count")
    quit()
    return
  if float(room_system.active_room.get("sprintTotal", 0.0)) <= 0.0:
    push_error("ROOM_MODES_FAIL: sprint_total")
    quit()
    return

  print("ROOM_MODES_PASS")
  quit()

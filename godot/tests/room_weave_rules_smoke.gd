extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 6500.0, false)
  if str(room_system.active_room.get("id", "")) != "room_7":
    push_error("ROOM_WEAVE_RULES_FAIL: weave_room")
    quit()
    return

  room_system.active_room["weaveSwap"] = 10.0
  room_system.active_room["weaveWindowSpeed"] = 0.0
  room_system.active_room["weaveWindowThreshold"] = -1.0
  room_system.active_room["weavePhase"] = 0.0
  room_system.active_room["weaveActive"] = 0
  room_system.active_room["playerActionOn"] = false
  var weave_nodes: Array = room_system._get_room_weave_nodes(room_system.active_room)
  var active_node: Dictionary = weave_nodes[0]
  room_system.active_room["playerX"] = float(active_node.get("x", 0.0))
  room_system.active_room["playerY"] = float(active_node.get("y", 0.0))
  var progress_before := float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 6500.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_WEAVE_RULES_FAIL: near_active_should_gain_progress")
    quit()
    return

  room_system.active_room["weaveSwap"] = 10.0
  room_system.active_room["weaveWindowSpeed"] = 0.0
  room_system.active_room["weaveWindowThreshold"] = -1.0
  room_system.active_room["weavePhase"] = 0.0
  room_system.active_room["weaveActive"] = 0
  room_system.active_room["playerActionOn"] = false
  weave_nodes = room_system._get_room_weave_nodes(room_system.active_room)
  active_node = weave_nodes[0]
  room_system.active_room["progress"] = 1.0
  room_system.active_room["playerX"] = float(active_node.get("x", 0.0)) + 110.0
  room_system.active_room["playerY"] = float(active_node.get("y", 0.0))
  progress_before = float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 6500.0, false)
  if float(room_system.active_room.get("progress", 0.0)) <= progress_before:
    push_error("ROOM_WEAVE_RULES_FAIL: mid_range_should_slowly_gain_progress")
    quit()
    return

  room_system.active_room["weaveSwap"] = 10.0
  room_system.active_room["weaveWindowSpeed"] = 0.0
  room_system.active_room["weaveWindowThreshold"] = -1.0
  room_system.active_room["weavePhase"] = 0.0
  room_system.active_room["weaveActive"] = 0
  room_system.active_room["playerActionOn"] = false
  room_system.active_room["progress"] = 1.0
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  progress_before = float(room_system.active_room.get("progress", 0.0))
  room_system.update(0.5, 6500.0, false)
  if float(room_system.active_room.get("progress", 0.0)) >= progress_before:
    push_error("ROOM_WEAVE_RULES_FAIL: far_should_drain_progress")
    quit()
    return

  room_system.active_room["progress"] = 2.0
  room_system.active_room["weaveChain"] = 3.0
  room_system.active_room["weaveTimeoutPenalty"] = 1.0
  room_system.active_room["timer"] = 0.01
  room_system.active_room["playerX"] = float(room_system.active_room.get("x", 0.0)) - 220.0
  room_system.active_room["playerY"] = 0.0
  room_system.update(0.2, 6500.0, false)
  if bool(room_system.active_room.get("done", false)):
    push_error("ROOM_WEAVE_RULES_FAIL: timeout_should_not_fail_room")
    quit()
    return
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_WEAVE_RULES_FAIL: timeout_should_penalize_progress")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_WEAVE_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_WEAVE_RULES_PASS")
  quit()

extends SceneTree

const DT := 1.0 / 60.0

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")

  var trail_control = main_scene.instantiate()
  root.add_child(trail_control)
  await process_frame
  await process_frame
  trail_control.state.mode = "running"
  trail_control.world_player.global_position = Vector2(11580.0, 392.0)
  trail_control.world_player.velocity = Vector2.ZERO
  trail_control._update_game(DT)
  if str(trail_control.rooms.active_room.get("id", "")) != "room_10":
    push_error("MAIN_ROOM_PRECISION_FAIL: trail_room")
    quit()
    return
  trail_control.rooms.active_room["trailRouteSpeed"] = 0.0
  trail_control.rooms.active_room["trailPhase"] = 0.0
  trail_control.rooms.active_room["trailWindowThreshold"] = -1.0
  trail_control.world_player.global_position = Vector2(float(trail_control.rooms.active_room.get("x", 0.0)) - 180.0, 0.0)
  trail_control.world_player.velocity = Vector2.ZERO
  var trail_control_before := float(trail_control.rooms.active_room.get("progress", 0.0))
  trail_control._update_game(DT)
  var trail_control_after := float(trail_control.rooms.active_room.get("progress", 0.0))
  trail_control.queue_free()
  await process_frame

  var trail_main = main_scene.instantiate()
  root.add_child(trail_main)
  await process_frame
  await process_frame
  trail_main.state.mode = "running"
  trail_main.world_player.global_position = Vector2(11580.0, 392.0)
  trail_main.world_player.velocity = Vector2.ZERO
  trail_main._update_game(DT)
  if str(trail_main.rooms.active_room.get("id", "")) != "room_10":
    push_error("MAIN_ROOM_PRECISION_FAIL: trail_room")
    quit()
    return
  trail_main.rooms.active_room["trailRouteSpeed"] = 0.0
  trail_main.rooms.active_room["trailPhase"] = 0.0
  trail_main.rooms.active_room["trailWindowThreshold"] = -1.0
  trail_main.world_player.global_position = Vector2(float(trail_main.rooms.active_room.get("x", 0.0)) - 180.0, 0.0)
  trail_main.world_player.velocity = Vector2.ZERO
  var trail_before := float(trail_main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  trail_main._update_game(DT)
  Input.action_release("interact")
  var trail_after := float(trail_main.rooms.active_room.get("progress", 0.0))
  if absf((trail_after - trail_before) - (trail_control_after - trail_control_before)) > 0.0001:
    push_error("MAIN_ROOM_PRECISION_FAIL: trail_should_require_proximity")
    quit()
    return
  trail_main.rooms.active_room["trailRouteSpeed"] = 0.0
  trail_main.rooms.active_room["trailPhase"] = 0.0
  trail_main.rooms.active_room["trailWindowThreshold"] = -1.0
  var trail_nodes: Array = trail_main.rooms._get_room_trail_nodes(trail_main.rooms.active_room)
  var trail_idx: int = trail_main.rooms._get_trail_expected_index(trail_main.rooms.active_room)
  var trail_node: Dictionary = trail_nodes[trail_idx]
  trail_main.world_player.global_position = Vector2(float(trail_node.get("x", 0.0)), float(trail_node.get("y", 0.0)))
  trail_main.world_player.velocity = Vector2.ZERO
  trail_before = float(trail_main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  trail_main._update_game(DT)
  Input.action_release("interact")
  if float(trail_main.rooms.active_room.get("progress", 0.0)) <= trail_before:
    push_error("MAIN_ROOM_PRECISION_FAIL: trail_progress")
    quit()
    return
  trail_main.queue_free()
  await process_frame

  var drift_main = main_scene.instantiate()
  root.add_child(drift_main)
  await process_frame
  await process_frame
  drift_main.state.mode = "running"
  drift_main.world_player.global_position = Vector2(12320.0, 388.0)
  drift_main.world_player.velocity = Vector2.ZERO
  drift_main._update_game(DT)
  if str(drift_main.rooms.active_room.get("id", "")) != "room_11":
    push_error("MAIN_ROOM_PRECISION_FAIL: drift_room")
    quit()
    return
  drift_main.rooms.active_room["driftLaneSpeed"] = 0.0
  drift_main.rooms.active_room["driftPhase"] = 0.0
  drift_main.rooms.active_room["driftWindowThreshold"] = -1.0
  drift_main.rooms.active_room["driftDir"] = 1
  drift_main.rooms.active_room["driftSwap"] = 999.0
  var drift_band: Dictionary = drift_main.rooms._get_room_drift_band(drift_main.rooms.active_room)
  drift_main.world_player.global_position = Vector2(float(drift_band.get("center", 0.0)), float(drift_band.get("y", 0.0)))
  drift_main.world_player.velocity = Vector2(-160.0, 0.0)
  drift_main.rooms.active_room["progress"] = 1.0
  var drift_before := float(drift_main.rooms.active_room.get("progress", 0.0))
  drift_main._update_game(DT)
  var drift_control_after := float(drift_main.rooms.active_room.get("progress", 0.0))
  var drift_control_delta := drift_control_after - drift_before
  drift_main.rooms.active_room["driftLaneSpeed"] = 0.0
  drift_main.rooms.active_room["driftPhase"] = 0.0
  drift_main.rooms.active_room["driftWindowThreshold"] = -1.0
  drift_main.rooms.active_room["driftDir"] = 1
  drift_main.rooms.active_room["driftSwap"] = 999.0
  drift_main.rooms.active_room["progress"] = 1.0
  drift_band = drift_main.rooms._get_room_drift_band(drift_main.rooms.active_room)
  drift_main.world_player.global_position = Vector2(float(drift_band.get("center", 0.0)), float(drift_band.get("y", 0.0)))
  drift_main.world_player.velocity = Vector2(-160.0, 0.0)
  drift_before = float(drift_main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  drift_main._update_game(DT)
  Input.action_release("interact")
  if (float(drift_main.rooms.active_room.get("progress", 0.0)) - drift_before) >= drift_control_delta:
    push_error("MAIN_ROOM_PRECISION_FAIL: drift_should_require_direction")
    quit()
    return
  drift_main.rooms.active_room["driftLaneSpeed"] = 0.0
  drift_main.rooms.active_room["driftPhase"] = 0.0
  drift_main.rooms.active_room["driftWindowThreshold"] = -1.0
  drift_main.rooms.active_room["driftDir"] = 1
  drift_main.rooms.active_room["driftSwap"] = 999.0
  drift_band = drift_main.rooms._get_room_drift_band(drift_main.rooms.active_room)
  drift_main.world_player.global_position = Vector2(float(drift_band.get("center", 0.0)), float(drift_band.get("y", 0.0)))
  drift_main.world_player.velocity = Vector2(160.0, 0.0)
  drift_before = float(drift_main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  drift_main._update_game(DT)
  Input.action_release("interact")
  if float(drift_main.rooms.active_room.get("progress", 0.0)) <= drift_before:
    push_error("MAIN_ROOM_PRECISION_FAIL: drift_progress")
    quit()
    return
  drift_main.queue_free()
  await process_frame

  var sprint_main = main_scene.instantiate()
  root.add_child(sprint_main)
  await process_frame
  await process_frame
  sprint_main.state.mode = "running"
  sprint_main.world_player.global_position = Vector2(13550.0, 388.0)
  sprint_main.world_player.velocity = Vector2.ZERO
  sprint_main._update_game(DT)
  if str(sprint_main.rooms.active_room.get("id", "")) != "room_13":
    push_error("MAIN_ROOM_PRECISION_FAIL: sprint_room")
    quit()
    return
  sprint_main.rooms.active_room["sprintTrackSpeed"] = 0.0
  sprint_main.rooms.active_room["sprintPhase"] = 0.0
  sprint_main.rooms.active_room["sprintWindowThreshold"] = -1.0
  sprint_main.rooms.active_room["sprintGateCd"] = 0.0
  var sprint_nodes: Array = sprint_main.rooms._get_room_sprint_checkpoints(sprint_main.rooms.active_room)
  var sprint_idx: int = sprint_main.rooms._get_sprint_expected_index(sprint_main.rooms.active_room)
  var sprint_node: Dictionary = sprint_nodes[sprint_idx]
  sprint_main.world_player.global_position = Vector2(float(sprint_node.get("x", 0.0)), float(sprint_node.get("y", 0.0)))
  sprint_main.world_player.velocity = Vector2.ZERO
  var sprint_before := float(sprint_main.rooms.active_room.get("progress", 0.0))
  sprint_main._update_game(DT)
  var sprint_control_after := float(sprint_main.rooms.active_room.get("progress", 0.0))
  var sprint_control_delta := sprint_control_after - sprint_before
  sprint_main.rooms.active_room["sprintTrackSpeed"] = 0.0
  sprint_main.rooms.active_room["sprintPhase"] = 0.0
  sprint_main.rooms.active_room["sprintWindowThreshold"] = -1.0
  sprint_main.rooms.active_room["sprintGateCd"] = 0.0
  sprint_nodes = sprint_main.rooms._get_room_sprint_checkpoints(sprint_main.rooms.active_room)
  sprint_idx = sprint_main.rooms._get_sprint_expected_index(sprint_main.rooms.active_room)
  sprint_node = sprint_nodes[sprint_idx]
  sprint_main.world_player.global_position = Vector2(float(sprint_node.get("x", 0.0)), float(sprint_node.get("y", 0.0)))
  sprint_main.world_player.velocity = Vector2.ZERO
  sprint_before = float(sprint_main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  sprint_main._update_game(DT)
  Input.action_release("interact")
  if absf((float(sprint_main.rooms.active_room.get("progress", 0.0)) - sprint_before) - sprint_control_delta) > 0.0001:
    push_error("MAIN_ROOM_PRECISION_FAIL: sprint_should_require_speed")
    quit()
    return
  sprint_main.rooms.active_room["sprintTrackSpeed"] = 0.0
  sprint_main.rooms.active_room["sprintPhase"] = 0.0
  sprint_main.rooms.active_room["sprintWindowThreshold"] = -1.0
  sprint_main.rooms.active_room["sprintGateCd"] = 0.0
  sprint_nodes = sprint_main.rooms._get_room_sprint_checkpoints(sprint_main.rooms.active_room)
  sprint_idx = sprint_main.rooms._get_sprint_expected_index(sprint_main.rooms.active_room)
  sprint_node = sprint_nodes[sprint_idx]
  sprint_main.world_player.global_position = Vector2(float(sprint_node.get("x", 0.0)), float(sprint_node.get("y", 0.0)))
  sprint_main.world_player.velocity = Vector2(220.0, 0.0)
  sprint_before = float(sprint_main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  sprint_main._update_game(DT)
  Input.action_release("interact")
  if float(sprint_main.rooms.active_room.get("progress", 0.0)) <= sprint_before:
    push_error("MAIN_ROOM_PRECISION_FAIL: sprint_progress")
    quit()
    return
  sprint_main.queue_free()
  await process_frame

  print("MAIN_ROOM_PRECISION_PASS")
  quit()

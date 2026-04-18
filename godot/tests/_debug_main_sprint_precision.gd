extends SceneTree
const DT := 1.0 / 60.0
func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await process_frame
  await process_frame
  main.state.mode = "running"
  main.world_player.global_position = Vector2(13550.0, 388.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(DT)
  main.rooms.active_room["sprintTrackSpeed"] = 0.0
  main.rooms.active_room["sprintPhase"] = 0.0
  main.rooms.active_room["sprintWindowThreshold"] = -1.0
  main.rooms.active_room["sprintGateCd"] = 0.0
  var nodes: Array = main.rooms._get_room_sprint_checkpoints(main.rooms.active_room)
  var idx: int = main.rooms._get_sprint_expected_index(main.rooms.active_room)
  var node: Dictionary = nodes[idx]
  main.world_player.global_position = Vector2(float(node.get("x", 0.0)), float(node.get("y", 0.0)))
  main.world_player.velocity = Vector2(220.0, 0.0)
  var before := float(main.rooms.active_room.get("progress", 0.0))
  main._update_game(DT)
  var control_after := float(main.rooms.active_room.get("progress", 0.0))
  print("control before=", before, " after=", control_after, " delta=", control_after - before)
  main.rooms.active_room["sprintTrackSpeed"] = 0.0
  main.rooms.active_room["sprintPhase"] = 0.0
  main.rooms.active_room["sprintWindowThreshold"] = -1.0
  main.rooms.active_room["sprintGateCd"] = 0.0
  nodes = main.rooms._get_room_sprint_checkpoints(main.rooms.active_room)
  idx = main.rooms._get_sprint_expected_index(main.rooms.active_room)
  node = nodes[idx]
  main.world_player.global_position = Vector2(float(node.get("x", 0.0)), float(node.get("y", 0.0)))
  main.world_player.velocity = Vector2(220.0, 0.0)
  before = float(main.rooms.active_room.get("progress", 0.0))
  Input.action_press("interact")
  main._update_game(DT)
  Input.action_release("interact")
  var interact_after := float(main.rooms.active_room.get("progress", 0.0))
  print("interact before=", before, " after=", interact_after, " delta=", interact_after - before)
  print("gate=", main.rooms.active_room.get("sprintGateCd", 0.0), " idx=", main.rooms.active_room.get("sprintIdx", 0), " lap=", main.rooms.active_room.get("sprintLap", 0))
  quit()

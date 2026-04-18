extends SceneTree

func _init() -> void:
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  state.init_from_config({"level": {"groundY": 620, "worldWidth": 13800}}, {})
  state.player = {"x": 0, "y": 0, "w": 10, "h": 10}
  var cmds = renderer.build_commands(state)
  if cmds.size() == 0:
    push_error("RENDER_FIRST_SEGMENT_FAIL")
  else:
    print("RENDER_FIRST_SEGMENT_PASS")
  quit()

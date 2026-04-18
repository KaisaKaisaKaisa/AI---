extends SceneTree

func _init() -> void:
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var cmds = renderer.build_commands({"player": {"x": 10, "y": 20, "w": 40, "h": 50}})
  if cmds.size() == 0:
    push_error("RENDER_FAIL")
  else:
    print("RENDER_PASS")
  quit()

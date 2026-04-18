extends SceneTree

func _init() -> void:
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var cmds = renderer.build_commands({"player": {"x": 0, "y": 0, "w": 40, "h": 60}})
  if cmds.size() == 0:
    push_error("RENDER_SMOKE_FAIL")
  else:
    print("RENDER_SMOKE_PASS")
  quit()

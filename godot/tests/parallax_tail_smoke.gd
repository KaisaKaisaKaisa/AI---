extends SceneTree

func _init() -> void:
  var renderer_script = load("res://scripts/core/Renderer.gd")
  if renderer_script == null:
    push_error("PARALLAX_TAIL_SMOKE_RENDERER_LOAD_FAIL")
    quit()
    return

  var renderer = renderer_script.new()
  var state = load("res://scripts/core/GameState.gd").new()
  state.init_from_config({"level": {"groundY": 620, "worldWidth": 13800}}, {})
  state.player = {"x": 0, "y": 0, "w": 40, "h": 60}
  state.chapter.index = 5
  state.animTime = 2.4
  state.camX = 1720.0
  state.stageVitality = 74
  state.randomEvent = {"active": true, "id": "soulrain"}

  var cmds = renderer.build_commands(state)
  var has_grad_poly := false
  var has_grad_rect := false
  for cmd in cmds:
    if typeof(cmd) != TYPE_DICTIONARY:
      continue
    if cmd.get("type", "") == "grad_poly":
      has_grad_poly = true
    elif cmd.get("type", "") == "grad_rect":
      has_grad_rect = true

  if cmds.size() < 80 or not has_grad_rect or not has_grad_poly:
    push_error("PARALLAX_TAIL_SMOKE_FAIL")
  else:
    print("PARALLAX_TAIL_SMOKE_PASS")
  quit()

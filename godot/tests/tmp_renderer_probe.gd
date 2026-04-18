extends SceneTree
func _init() -> void:
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  state.init_from_config({"level": {"groundY": 620, "worldWidth": 13800}}, {})
  state.player = {"x": 0, "y": 0, "w": 40, "h": 60}
  state.chapter.index = 5
  state.animTime = 2.4
  state.camX = 1720.0
  state.stageVitality = 74
  state.randomEvent = {"active": true, "id": "soulrain"}
  var cmds = renderer.build_commands(state)
  var counts := {}
  for cmd in cmds:
    if typeof(cmd) != TYPE_DICTIONARY:
      continue
    var t = str(cmd.get("type", ""))
    counts[t] = int(counts.get(t, 0)) + 1
  print("CMD_TOTAL=", cmds.size())
  print("CMD_COUNTS=", counts)
  quit()

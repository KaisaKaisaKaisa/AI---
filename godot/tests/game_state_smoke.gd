extends SceneTree

func _init() -> void:
  var state = load("res://scripts/core/GameState.gd").new()
  state.init_from_config({"level": {"groundY": 620, "worldWidth": 13800}}, {})
  if state.player == null:
    push_error("GAME_STATE_FAIL: player missing")
  else:
    print("GAME_STATE_PASS")
  quit()

extends SceneTree

func _init() -> void:
  var loader = load("res://scripts/core/ConfigLoader.gd").new()
  loader.load_all()
  var state = load("res://scripts/core/GameState.gd").new()
  if not state.has_method("init_from_config"):
    push_error("STATE_MIRROR_FAIL: init_from_config missing")
    quit()
    return
  state.init_from_config(loader.game_config, loader.easy_tuning)
  if str(state.mode) != "intro":
    push_error("STATE_MIRROR_FAIL: mode")
  elif int(state.applause) != 82:
    push_error("STATE_MIRROR_FAIL: applause")
  elif int(state.suspicion) != 8:
    push_error("STATE_MIRROR_FAIL: suspicion")
  elif int(state.player.x) != 120:
    push_error("STATE_MIRROR_FAIL: player.x")
  else:
    print("STATE_MIRROR_PASS")
  quit()

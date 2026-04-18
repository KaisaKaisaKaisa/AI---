extends SceneTree

func _init() -> void:
  var diff = load("res://scripts/core/Difficulty.gd").new()
  var state = {"applause": 20.0, "suspicion": 10.0}
  diff.bind_state(state)
  diff.bind_config({"difficulty": {"lowApplauseThreshold": 35, "lowApplausePace": 1.45}})
  if diff.pace_factor() < 1.4:
    push_error("DIFF_FAIL")
  else:
    print("DIFF_PASS")
  quit()

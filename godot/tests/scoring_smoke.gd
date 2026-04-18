extends SceneTree

func _init() -> void:
  var scoring = load("res://scripts/core/Scoring.gd").new()
  var state = {"combo":0, "bestCombo":0, "multiplier":1.0, "comboScore":0, "comboPulse":0.0,
    "applause":50.0, "suspicion":10.0, "bossTrust":20.0, "result":true}
  scoring.bind_state(state)
  scoring.success(5, 2, 10)
  if state.combo != 1:
    push_error("SCORING_FAIL")
  else:
    print("SCORING_PASS")
  quit()

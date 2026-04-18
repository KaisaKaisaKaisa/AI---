extends SceneTree

func _init() -> void:
  var boss = load("res://scripts/core/BossDuel.gd").new()
  var state = {"bossTrust": 20, "combo": 0}
  boss.bind_state(state)
  boss.bind_config({"boss": {"phase1Need": 3}})
  boss.enter()
  if state.bossPhase != 1:
    push_error("BOSS_FAIL")
  else:
    print("BOSS_PASS")
  quit()

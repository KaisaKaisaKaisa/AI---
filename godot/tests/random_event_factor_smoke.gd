extends SceneTree

func _assert_close(actual: float, expected: float, label: String) -> bool:
  if absf(actual - expected) > 0.0001:
    push_error("RANDOM_EVENT_FACTOR_FAIL: %s expected %.4f got %.4f" % [label, expected, actual])
    return false
  return true

func _init() -> void:
  var events = load("res://scripts/RandomEventSystem.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  root.add_child(events)
  await events.ready

  events.bind_state(state)

  if not events.has_method("get_factor"):
    push_error("RANDOM_EVENT_FACTOR_FAIL: missing_get_factor")
    quit()
    return

  if not _assert_close(float(events.get_factor("score")), 1.0, "inactive_score"):
    quit()
    return
  if not _assert_close(float(events.get_factor("zeroNext")), 1.0, "inactive_zeroNext"):
    quit()
    return

  var expected := {
    "chaos": {"enemySpeed": 1.14, "hazardRate": 1.22, "applauseDrain": 1.02},
    "blessing": {"score": 1.22, "applauseDrain": 0.94},
    "hush": {"cardCd": 1.16, "spotlight": 0.74},
    "soulrain": {"soulGain": 1.45, "zeroNext": 0.84},
    "overheat": {"overclockGain": 1.35, "bossRate": 1.18},
    "duelverse": {"enemySpeed": 1.04, "score": 1.2, "applauseDrain": 0.96}
  }

  for id in expected.keys():
    events.active = true
    events.event_id = id
    for key in expected[id].keys():
      if not _assert_close(float(events.get_factor(key)), float(expected[id][key]), "%s_%s" % [id, key]):
        quit()
        return
    if not _assert_close(float(events.get_factor("unknown")), 1.0, "%s_unknown" % id):
      quit()
      return

  print("RANDOM_EVENT_FACTOR_PASS")
  quit()

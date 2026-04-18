extends SceneTree

func _init() -> void:
  var sys: Node = load("res://scripts/TimeFlowSystem.gd").new()
  if not sys.has_method("set_event_card_cd_mul"):
    push_error("TIMEFLOW_CARDCD_FAIL: missing_set_event_card_cd_mul")
    sys.queue_free()
    quit()
    return
  sys.set_event_card_cd_mul(1.16)
  if absf(float(sys.get_card_cd_mul()) - 1.16) > 0.001:
    push_error("TIMEFLOW_CARDCD_FAIL: expected_1.16_got_%.3f" % float(sys.get_card_cd_mul()))
    sys.queue_free()
    quit()
    return
  sys.force_overclock_for_test()
  if absf(float(sys.get_card_cd_mul()) - (0.58 * 1.16)) > 0.001:
    push_error("TIMEFLOW_CARDCD_FAIL: overclock_stack")
    sys.queue_free()
    quit()
    return
  sys.queue_free()
  print("TIMEFLOW_CARDCD_PASS")
  quit()

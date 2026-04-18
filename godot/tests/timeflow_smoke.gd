extends SceneTree

func _init():
  var ok := true
  if not InputMap.has_action("prime"):
    ok = false
  if not InputMap.has_action("overclock"):
    ok = false

  var boss_setting: Variant = ProjectSettings.get_setting("input/boss_counter")
  var has_r := false
  var has_q := false
  var has_f := false
  if boss_setting is Dictionary and boss_setting.has("events"):
    for d in boss_setting["events"]:
      if d is Dictionary:
        var keycode = int(d.get("keycode", -1))
        if keycode == KEY_R:
          has_r = true
        elif keycode == KEY_Q:
          has_q = true
        elif keycode == KEY_F:
          has_f = true
  if not has_r or has_q or has_f:
    ok = false

  var sys: Node = load("res://scripts/TimeFlowSystem.gd").new()
  sys._test_boot()
  sys.step(0.0, {"prime": true, "card": false, "overclock": false})
  if not sys.is_prime_active():
    ok = false
  if sys.get_time_scale() >= 0.3:
    ok = false
  sys.force_zero_for_test()
  sys.step(0.1, {"card": true})
  if sys.get_zero_queued() < 1:
    ok = false
  sys.force_overclock_for_test()
  var t := 0.0
  while t < 6.1:
    sys.step(0.1, {})
    t += 0.1
  if sys.is_overclock_active():
    ok = false

  sys.queue_free()

  if ok:
    print("TIMEFLOW_SMOKE_PASS")
  else:
    push_error("TIMEFLOW_SMOKE_FAIL")
  quit()

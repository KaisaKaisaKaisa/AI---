extends SceneTree

func _init() -> void:
  var events = load("res://scripts/RandomEventSystem.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  root.add_child(events)
  await events.ready

  events.bind_state(state)
  events.cooldown = 0.05
  events.update(0.1)
  if not events.active:
    push_error("RANDOM_EVENT_RULES_FAIL: should_start_after_cooldown")
    quit()
    return
  if str(events.event_id) not in ["chaos", "blessing", "hush", "soulrain", "overheat", "duelverse"]:
    push_error("RANDOM_EVENT_RULES_FAIL: invalid_event_id")
    quit()
    return
  if float(events.timer) <= 0.0:
    push_error("RANDOM_EVENT_RULES_FAIL: duration_missing")
    quit()
    return

  state.overclock = { "meter": 0.0 }
  state.stageVitality = 22.0
  state.combo = { "count": 5 }
  state.applause = 40.0
  state.player = { "x": 120.0, "y": 220.0, "w": 40.0 }
  state.particles = []
  events.active = true
  events.event_id = "duelverse"
  events.timer = 5.0
  events.update(1.0)
  if float(state.overclock["meter"]) < 4.5:
    push_error("RANDOM_EVENT_RULES_FAIL: duelverse_overclock_gain")
    quit()
    return
  if float(state.stageVitality) <= 22.0:
    push_error("RANDOM_EVENT_RULES_FAIL: duelverse_stage_vitality")
    quit()
    return
  if float(state.applause) <= 40.0:
    push_error("RANDOM_EVENT_RULES_FAIL: duelverse_applause_gain")
    quit()
    return

  events.active = true
  events.event_id = "chaos"
  events.timer = 0.05
  events.update(0.1)
  if events.active:
    push_error("RANDOM_EVENT_RULES_FAIL: should_end_when_timer_runs_out")
    quit()
    return
  if str(events.event_id) != "":
    push_error("RANDOM_EVENT_RULES_FAIL: should_clear_event_id_on_end")
    quit()
    return
  if float(events.cooldown) < 15.0 or float(events.cooldown) > 23.0:
    push_error("RANDOM_EVENT_RULES_FAIL: should_reset_cooldown_range")
    quit()
    return

  print("RANDOM_EVENT_RULES_PASS")
  quit()

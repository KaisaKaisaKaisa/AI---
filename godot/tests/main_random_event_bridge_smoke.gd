extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  main.state.mode = "running"
  main.state.combo["count"] = 5
  main.state.applause = 40.0
  main.state.stageVitality = 22.0
  main.state.overclock["meter"] = 0.0

  main.events.active = true
  main.events.event_id = "duelverse"
  main.events.timer = 5.0

  main._update_game(1.0)

  if float(main.state.overclock.get("meter", 0.0)) < 4.5:
    push_error("MAIN_RANDOM_EVENT_BRIDGE_FAIL: overclock_gain")
    quit()
    return
  if float(main.state.stageVitality) <= 22.0:
    push_error("MAIN_RANDOM_EVENT_BRIDGE_FAIL: vitality_gain")
    quit()
    return
  if float(main.state.applause) <= 40.0:
    push_error("MAIN_RANDOM_EVENT_BRIDGE_FAIL: applause_gain")
    quit()
    return
  if not bool(main.state.randomEvent.get("active", false)):
    push_error("MAIN_RANDOM_EVENT_BRIDGE_FAIL: state_event_active")
    quit()
    return
  if str(main.state.randomEvent.get("id", "")) != "duelverse":
    push_error("MAIN_RANDOM_EVENT_BRIDGE_FAIL: state_event_id")
    quit()
    return

  print("MAIN_RANDOM_EVENT_BRIDGE_PASS")
  quit()

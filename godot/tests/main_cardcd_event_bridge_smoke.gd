extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  main.state.mode = "running"
  main.state.prime["active"] = false
  main.state.zeroBurst["active"] = false
  main.state.overclock["active"] = false
  main.state.overclock["timer"] = 0.0
  main.state.overclock["meter"] = 0.0
  main.events.active = true
  main.events.event_id = "hush"

  main._update_game(0.1)

  if main.timeflow == null:
    push_error("MAIN_CARDCD_EVENT_FAIL: missing_timeflow")
    quit()
    return
  if absf(float(main.timeflow.get_card_cd_mul()) - 1.16) > 0.001:
    push_error("MAIN_CARDCD_EVENT_FAIL: hush_card_cd_mul")
    quit()
    return

  print("MAIN_CARDCD_EVENT_PASS")
  quit()

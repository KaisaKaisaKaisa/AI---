extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  if main.get_node_or_null("TimeFlow") == null:
    push_error("MAIN_TIMEFLOW_BRIDGE_FAIL: missing_timeflow_node")
    quit()
    return
  if main.world_player == null or main.world_player.timeflow == null:
    push_error("MAIN_TIMEFLOW_BRIDGE_FAIL: player_timeflow_unbound")
    quit()
    return

  main.state.mode = "running"
  main.state.prime["active"] = false
  main.state.zeroBurst["active"] = false
  main.state.zeroBurst["next"] = 10.0
  main.state.runMods["zeroNextMul"] = 1.0
  main.state.chapter["index"] = 0
  main.events.active = true
  main.events.event_id = "soulrain"

  main._update_game(1.0)

  var expected_zero_next := 10.0 - 1.0 / 0.84
  if absf(float(main.state.zeroBurst.get("next", 0.0)) - expected_zero_next) > 0.001:
    push_error("MAIN_TIMEFLOW_BRIDGE_FAIL: zero_next_factor")
    quit()
    return

  var expected_applause := 82.0 - 1.0 * 0.45 * 1.0 * 1.0 * 0.36 * 1.0
  if absf(float(main.state.applause) - expected_applause) > 0.001:
    push_error("MAIN_TIMEFLOW_BRIDGE_FAIL: applause_drain")
    quit()
    return

  print("MAIN_TIMEFLOW_BRIDGE_PASS")
  quit()

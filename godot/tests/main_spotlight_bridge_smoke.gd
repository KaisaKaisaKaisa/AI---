extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  main.state.mode = "running"
  main.state.applause = 20.0
  main.state.suspicion = 10.0
  main.state.combo["count"] = 0.0
  main.state.combo["timer"] = 0.0
  main.state.combo["best"] = 0.0
  main.state.combo["rank"] = "D"
  main.state.runMods["spotlightSuspicionMul"] = 1.5
  main.state.chapter["index"] = 1
  main.state.chapter["name"] = "第一章·追光走廊"
  main.state.chapter["spotlightMul"] = 1.12
  main.chapters.current_index = 1
  main._last_chapter_index = 1
  main.state.contract["active"] = true
  main.state.contract["type"] = "spotlight"
  main.state.contract["progress"] = 0.0
  main.state.contract["target"] = 4
  main.state.contract["timer"] = 14.0
  main.contracts.active = true
  main.contracts.type = "spotlight"
  main.contracts.progress = 0.0
  main.contracts.target = 4
  main.contracts.timer = 14.0

  main.events.active = true
  main.events.event_id = "hush"
  main.events.timer = 8.0
  main.state.randomEvent["active"] = true
  main.state.randomEvent["id"] = "hush"
  main.boss_system.range_min_x = 999999.0

  main.world_player.global_position = Vector2(1500.0, 520.0)
  main.world_player.velocity = Vector2.ZERO
  main.state.player["x"] = 1500.0
  main.state.player["y"] = 520.0
  main.state.player["w"] = 40.0
  main.state.player["h"] = 84.0
  main.state.spotlights = [
    {
      "x": 1520.0,
      "xMin": 1520.0,
      "xMax": 1520.0,
      "width": 120.0,
      "speed": 0.0,
      "phase": 0.0
    }
  ]
  main.state.inSpotlight = false
  main.state.spotlightTimer = 0.0

  main._update_game(1.0)

  if not bool(main.state.inSpotlight):
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: not_in_spotlight")
    return
  if absf(float(main.state.spotlightTimer) - 1.0) > 0.001:
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: spotlight_timer")
    return
  var expected_suspicion := 10.0 + 6.8 * 1.12 * 1.5 * 0.74 * 0.88
  if absf(float(main.state.suspicion) - expected_suspicion) > 0.02:
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: suspicion expected_%f got_%f" % [expected_suspicion, float(main.state.suspicion)])
    return
  if absf(float(main.contracts.progress) - 1.0) > 0.001:
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: contract_progress")
    return
  if absf(float(main.state.contract.get("progress", 0.0)) - 1.0) > 0.001:
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: state_contract_progress")
    return
  var expected_applause := 20.0 - (0.45 * 1.02 * 0.36) + 1.5
  if absf(float(main.state.applause) - expected_applause) > 0.02:
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: applause_gain expected_%f got_%f" % [expected_applause, float(main.state.applause)])
    return
  if int(main.state.combo.get("count", 0)) != 1:
    _fail("MAIN_SPOTLIGHT_BRIDGE_FAIL: combo_gain")
    return

  print("MAIN_SPOTLIGHT_BRIDGE_PASS")
  quit()

extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  var range_min: float = float(main.config_loader.game_config.get("level", {}).get("boss", {}).get("rangeMin", 1400.0))
  main.state.mode = "running"
  main.world_player.global_position = Vector2(range_min + 40.0, 520.0)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(1.0 / 60.0)

  if main.boss_system.boss == null:
    _fail("MAIN_HAZARDRATE_FAIL: boss_not_spawned")
    return

  main.state.bossStage["phase"] = 3
  main.state.bossStage["debrisCd"] = 1.0
  main.state.bossStage["collapseCd"] = 2.0
  main.state.bossStage["phase3NovaCd"] = 3.0
  main.state.bossStage["phase3BlinkCd"] = 4.0
  main.state.bossStage["collapsedCount"] = 0

  main.events.active = true
  main.events.event_id = "chaos"
  main.events.timer = 6.0
  main.state.randomEvent["active"] = true
  main.state.randomEvent["id"] = "chaos"

  main._update_game(1.0)

  var expected_mul: float = 1.22 * 0.38
  if absf(float(main.state.bossStage.get("debrisCd", 0.0)) - (1.0 - expected_mul)) > 0.001:
    _fail("MAIN_HAZARDRATE_FAIL: debris_cd")
    return
  if absf(float(main.state.bossStage.get("collapseCd", 0.0)) - (2.0 - expected_mul)) > 0.001:
    _fail("MAIN_HAZARDRATE_FAIL: collapse_cd")
    return
  if absf(float(main.state.bossStage.get("phase3NovaCd", 0.0)) - (3.0 - expected_mul)) > 0.001:
    _fail("MAIN_HAZARDRATE_FAIL: nova_cd")
    return
  if absf(float(main.state.bossStage.get("phase3BlinkCd", 0.0)) - (4.0 - expected_mul)) > 0.001:
    _fail("MAIN_HAZARDRATE_FAIL: blink_cd")
    return

  print("MAIN_HAZARDRATE_PASS")
  quit()

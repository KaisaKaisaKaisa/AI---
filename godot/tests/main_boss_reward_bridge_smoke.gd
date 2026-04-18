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
  main.world_player.global_position = Vector2(range_min + 40.0, 520)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(1.0 / 60.0)

  if main.boss_system.boss == null:
    _fail("MAIN_BOSS_REWARD_FAIL: boss_not_spawned")
    return

  main.contracts.active = true
  main.contracts.type = "kill"
  main.contracts.target = 4
  main.contracts.progress = 0.0
  main.contracts.timer = 12.0

  main.state.combo["count"] = 0.0
  main.state.combo["timer"] = 0.0
  main.state.combo["best"] = 0.0
  main.state.combo["rank"] = "D"
  main.state.score = 0
  main.state.applause = 10.0
  main.state.suspicion = 35.0
  main.state.overclock["meter"] = 0.0
  var expected_applause: float = 10.0 + 15.0 * float(main.state.chapter.get("killApplauseMul", 1.0))

  var boss = main.boss_system.boss
  boss.hp = 1
  main._on_player_slash_hit(boss)
  await process_frame

  if main.boss_system.boss != null:
    _fail("MAIN_BOSS_REWARD_FAIL: boss_not_defeated")
    return
  if float(main.contracts.progress) < 2.0:
    _fail("MAIN_BOSS_REWARD_FAIL: contract_not_advanced")
    return
  if float(main.state.combo.get("count", 0.0)) < 8.0:
    _fail("MAIN_BOSS_REWARD_FAIL: combo_not_added")
    return
  if int(main.state.score) != 1632:
    _fail("MAIN_BOSS_REWARD_FAIL: expected_score_1632_got_%d" % int(main.state.score))
    return
  if absf(float(main.state.applause) - expected_applause) > 0.01:
    _fail("MAIN_BOSS_REWARD_FAIL: applause_not_added")
    return
  if absf(float(main.state.suspicion) - 15.0) > 0.01:
    _fail("MAIN_BOSS_REWARD_FAIL: suspicion_not_reduced")
    return
  if absf(float(main.state.overclock.get("meter", 0.0)) - 40.0) > 0.01:
    _fail("MAIN_BOSS_REWARD_FAIL: expected_overclock_40_got_%f" % float(main.state.overclock.get("meter", 0.0)))
    return

  print("MAIN_BOSS_REWARD_PASS")
  quit()

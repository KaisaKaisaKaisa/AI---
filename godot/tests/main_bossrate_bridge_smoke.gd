extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _spawn_boss_main():
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  return main

func _init() -> void:
  var main = _spawn_boss_main()
  await main.ready

  var range_min: float = float(main.config_loader.game_config.get("level", {}).get("boss", {}).get("rangeMin", 1400.0))
  main.state.mode = "running"
  main.world_player.global_position = Vector2(range_min + 40.0, 520)
  main.world_player.velocity = Vector2.ZERO
  main._update_game(1.0 / 60.0)

  if main.boss_system.boss == null:
    _fail("MAIN_BOSSRATE_FAIL: boss_not_spawned")
    return

  var boss = main.boss_system.boss
  boss.start_counter_window()
  boss.bullet_timer = 3.0
  var counter_before := float(boss.counter_timer)
  var bullet_before := float(boss.bullet_timer)

  main.events.active = true
  main.events.event_id = "overheat"
  main.events.timer = 6.0
  main.state.randomEvent["active"] = true
  main.state.randomEvent["id"] = "overheat"
  main.state.chapter["flowBossMul"] = 1.0

  main._update_game(1.0)

  var boss_rate := 1.18 * 1.0 * 0.4
  var expected_counter: float = max(0.0, counter_before - 1.0 * boss_rate)
  var expected_bullet: float = max(0.0, bullet_before - 1.0 * boss_rate)

  if absf(float(boss.counter_timer) - expected_counter) > 0.001:
    _fail("MAIN_BOSSRATE_FAIL: counter_timer_expected_%f_got_%f" % [expected_counter, float(boss.counter_timer)])
    return
  if absf(float(boss.bullet_timer) - expected_bullet) > 0.001:
    _fail("MAIN_BOSSRATE_FAIL: bullet_timer_expected_%f_got_%f" % [expected_bullet, float(boss.bullet_timer)])
    return

  print("MAIN_BOSSRATE_PASS")
  quit()

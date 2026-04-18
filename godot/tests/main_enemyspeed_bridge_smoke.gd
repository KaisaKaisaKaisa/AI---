extends SceneTree

func _spawn_enemy(main, pos: Vector2):
  var enemy_scene = load("res://scenes/Enemy.tscn")
  var enemy = enemy_scene.instantiate()
  enemy.global_position = pos
  enemy.add_to_group("enemies")
  main.world.add_child(enemy)
  return enemy

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  main.state.mode = "running"
  main.world_player.global_position = Vector2(420.0, 520.0)
  main.world_player.velocity = Vector2.ZERO

  main.events.active = true
  main.events.event_id = "chaos"
  main.events.timer = 6.0
  main.state.randomEvent["active"] = true
  main.state.randomEvent["id"] = "chaos"
  main.state.chapter["flowEnemyMul"] = 1.0

  var enemy = _spawn_enemy(main, Vector2(260.0, 520.0))
  await process_frame

  var x_before: float = float(enemy.global_position.x)
  main._update_game(1.0)
  await process_frame

  var expected_mul: float = 1.14 * 1.0 * 0.48
  var expected_vx: float = float(enemy.chase_speed) * expected_mul

  if absf(absf(float(enemy.velocity.x)) - expected_vx) > 0.01:
    _fail("MAIN_ENEMYSPEED_FAIL: expected_abs_vx_%f_got_%f" % [expected_vx, absf(float(enemy.velocity.x))])
    return
  if float(enemy.velocity.x) <= 0.0:
    _fail("MAIN_ENEMYSPEED_FAIL: enemy_should_move_right")
    return
  if float(enemy.global_position.x) <= x_before:
    _fail("MAIN_ENEMYSPEED_FAIL: enemy_not_advanced_right")
    return

  print("MAIN_ENEMYSPEED_PASS")
  quit()

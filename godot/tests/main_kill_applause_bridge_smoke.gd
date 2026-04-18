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
  main.world_player.global_position = Vector2(5500, 520)
  main.state.player["x"] = 5500.0
  main.state.player["y"] = 520.0
  main._update_game(1.0 / 60.0)

  main.state.chapter["killApplauseMul"] = 1.5
  main.state.applause = 10.0
  main.state.score = 0
  main.state.souls = 0
  main.state.overclock["meter"] = 0.0
  main.state.combo["count"] = 0.0
  main.state.combo["timer"] = 0.0
  main.state.combo["best"] = 0.0
  main.state.combo["rank"] = "D"

  var enemy = _spawn_enemy(main, Vector2(5560, 520))
  enemy.hp = 1

  main._on_player_slash_hit(enemy)
  await process_frame

  if absf(float(main.state.applause) - 13.0) > 0.01:
    _fail("MAIN_KILL_APPLAUSE_FAIL: expected_13_got_%f" % float(main.state.applause))
    return

  print("MAIN_KILL_APPLAUSE_PASS")
  quit()

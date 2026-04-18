extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  if main.get("boss_system") == null:
    push_error("MAIN_BOSS_BRIDGE_FAIL: missing_boss_system")
    quit()
    return

  var range_min: float = float(main.config_loader.game_config.get("level", {}).get("boss", {}).get("rangeMin", 1400.0))
  main.state.mode = "running"
  main.world_player.global_position.x = range_min + 40.0
  main.world_player.velocity = Vector2.ZERO
  main._update_game(1.0 / 60.0)

  if main.boss_system.boss == null:
    push_error("MAIN_BOSS_BRIDGE_FAIL: boss_not_spawned")
    quit()
    return
  if not main.boss_system.active:
    push_error("MAIN_BOSS_BRIDGE_FAIL: boss_inactive")
    quit()
    return

  print("MAIN_BOSS_BRIDGE_PASS")
  quit()

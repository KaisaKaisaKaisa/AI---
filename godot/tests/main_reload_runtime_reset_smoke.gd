extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _spawn_enemy(main, pos: Vector2):
  var enemy_scene = load("res://scenes/Enemy.tscn")
  var enemy = enemy_scene.instantiate()
  enemy.global_position = pos
  enemy.add_to_group("enemies")
  main.world.add_child(enemy)
  return enemy

func _count_named_nodes(root: Node, node_name: String) -> int:
  var total := 0
  for node in root.find_children("*", "", true, false):
    if str(node.name) == node_name:
      total += 1
  return total

func _init() -> void:
  var main_scene := load("res://scenes/Main.tscn")
  if main_scene == null:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: scene_null")
    return

  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame

  var level_cfg: Dictionary = main.config_loader.game_config.get("level", {})
  var base_enemy_count: int = int(level_cfg.get("enemies", []).size())

  main.state.mode = "running"
  main.state.score = 999
  main.state.applause = 14.0
  main.state.suspicion = 41.0
  main.state.combo["count"] = 7.0
  main.state.combo["timer"] = 1.3
  main.state.prime["active"] = true
  main.state.prime["timer"] = 0.8
  main.state.zeroBurst["active"] = true
  main.state.zeroBurst["timer"] = 0.6
  main.state.zeroBurst["queuedShots"] = 3
  main.state.zeroBurst["chain"] = 2
  main.state.overclock["active"] = true
  main.state.overclock["timer"] = 2.2
  main.state.overclock["meter"] = 66.0
  main.state.randomEvent["active"] = true
  main.state.randomEvent["id"] = "chaos"
  main.state.randomEvent["timer"] = 5.0
  main.state.randomEvent["next"] = 1.0
  main.state.contract["active"] = true
  main.state.contract["type"] = "kill"
  main.state.contract["timer"] = 9.0
  main.state.contract["target"] = 3
  main.state.contract["progress"] = 2.0
  main.state.contract["reward"] = 260
  main.state.contract["next"] = 0.5
  main.state.bossStage["phase"] = 3
  main.state.bossStage["debrisCd"] = 3.0
  main.state.bossStage["collapseCd"] = 4.0
  main.state.bossStage["phase3NovaCd"] = 5.0
  main.state.bossStage["phase3BlinkCd"] = 6.0
  main.contracts.active = true
  main.contracts.type = "kill"
  main.contracts.timer = 9.0
  main.contracts.target = 3
  main.contracts.progress = 2.0
  main.contracts.reward = 260
  main.contracts.next = 0.5
  main.events.active = true
  main.events.event_id = "chaos"
  main.events.timer = 5.0
  main.events.cooldown = 1.0
  main.rooms.rooms[0]["started"] = true
  main.rooms.rooms[0]["active"] = true
  main.rooms.rooms[0]["done"] = true
  main.rooms.rooms[0]["progress"] = 99.0
  main.rooms.active_room = main.rooms.rooms[0]
  main.world_player.global_position = Vector2(2480.0, 410.0)
  main.world_player.velocity = Vector2(123.0, -45.0)
  Engine.time_scale = 0.06

  main.boss_system.range_min_x = 10.0
  main.boss_system.spawn_pos = Vector2(360.0, 520.0)
  main._update_game(1.0 / 60.0)
  await process_frame

  var extra_enemy = _spawn_enemy(main, Vector2(420.0, 520.0))
  var projectile_scene := load("res://scenes/Projectile.tscn")
  var boss_projectile_scene := load("res://scenes/BossProjectile.tscn")
  var projectile = projectile_scene.instantiate()
  projectile.position = Vector2(40.0, 40.0)
  main.add_child(projectile)
  var boss_projectile = boss_projectile_scene.instantiate()
  boss_projectile.position = Vector2(50.0, 50.0)
  main.add_child(boss_projectile)
  await process_frame

  if main.boss_system.boss == null:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: boss_not_spawned_for_setup")
    return
  if not is_instance_valid(extra_enemy):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: extra_enemy_setup_failed")
    return
  if _count_named_nodes(main, "Projectile") < 1:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: projectile_setup_failed")
    return

  main._reload_level_from_config()
  var velocity_after_reset: Vector2 = main.world_player.velocity
  await process_frame
  await process_frame

  if str(main.state.mode) != "running":
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: mode_%s" % str(main.state.mode))
    return
  if bool(main.state.pause):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: pause_not_cleared")
    return
  if int(main.state.score) != 0:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: score_not_reset")
    return
  if absf(float(main.state.applause) - 82.0) > 0.01:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: applause_not_reset")
    return
  if absf(float(main.state.suspicion) - 8.0) > 0.01:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: suspicion_not_reset")
    return
  if float(main.state.combo.get("count", 0.0)) != 0.0:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: combo_not_reset")
    return
  if bool(main.contracts.active):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: contract_still_active")
    return
  if bool(main.events.active):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: event_still_active")
    return
  if not main.rooms.active_room.is_empty():
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: active_room_not_cleared")
    return
  if bool(main.rooms.rooms[0].get("started", true)):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: room_started_not_reset")
    return
  if bool(main.state.prime.get("active", true)):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: prime_not_reset")
    return
  if bool(main.state.zeroBurst.get("active", true)):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: zero_not_reset")
    return
  if bool(main.state.overclock.get("active", true)):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: overclock_not_reset")
    return
  if absf(float(main.world_player.global_position.x) - 120.0) > 0.01:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: player_x_not_reset_%f" % float(main.world_player.global_position.x))
    return
  if velocity_after_reset.length() > 0.01:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: player_velocity_not_reset")
    return
  if absf(float(main.world_player.velocity.x)) > 0.01:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: player_x_velocity_not_reset")
    return
  if absf(Engine.time_scale - 1.0) > 0.001:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: time_scale_not_reset_%f" % Engine.time_scale)
    return
  if main.boss_system.boss != null or bool(main.boss_system.active):
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: boss_not_cleared")
    return
  if root.get_tree().get_nodes_in_group("enemies").size() != base_enemy_count:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: enemy_count_%d_expected_%d" % [root.get_tree().get_nodes_in_group("enemies").size(), base_enemy_count])
    return
  if _count_named_nodes(main, "Projectile") != 0:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: projectile_not_cleared")
    return
  if _count_named_nodes(main, "BossProjectile") != 0:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: boss_projectile_not_cleared")
    return
  if str(main.state.hint).find("热重载关卡") == -1:
    _fail("MAIN_RELOAD_RUNTIME_RESET_FAIL: reload_hint_missing")
    return

  print("MAIN_RELOAD_RUNTIME_RESET_PASS")
  quit()

extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _key_event(keycode: Key, pressed: bool = true) -> InputEventKey:
  var ev := InputEventKey.new()
  ev.keycode = keycode
  ev.pressed = pressed
  return ev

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
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: scene_null")
    return

  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame

  var level_cfg: Dictionary = main.config_loader.game_config.get("level", {})
  var base_enemy_count: int = int(level_cfg.get("enemies", []).size())
  var restart_before: int = int(main.get("_restart_requests"))

  main.state.mode = "running"
  main.state.pause = false
  main.state.score = 2001
  main.state.applause = 5.0
  main.state.suspicion = 65.0
  main.state.combo["count"] = 11.0
  main.state.prime["active"] = true
  main.state.zeroBurst["active"] = true
  main.contracts.active = true
  main.events.active = true
  main.events.event_id = "chaos"
  main.rooms.rooms[1]["started"] = true
  main.rooms.rooms[1]["active"] = true
  main.rooms.active_room = main.rooms.rooms[1]
  main.world_player.global_position = Vector2(3200.0, 388.0)
  main.world_player.velocity = Vector2(-90.0, 12.0)
  Engine.time_scale = 0.22

  main.boss_system.range_min_x = 10.0
  main.boss_system.spawn_pos = Vector2(380.0, 520.0)
  main.boss_system.update(1.0 / 60.0, main.world, main.world_player)
  await process_frame

  var extra_enemy = _spawn_enemy(main, Vector2(440.0, 520.0))
  var projectile_scene := load("res://scenes/Projectile.tscn")
  var projectile = projectile_scene.instantiate()
  projectile.position = Vector2(70.0, 40.0)
  main.add_child(projectile)
  await process_frame

  if main.boss_system.boss == null:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: boss_not_spawned_for_setup")
    return
  if not is_instance_valid(extra_enemy):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: extra_enemy_setup_failed")
    return

  main.state.mode = "win"
  main.state.pause = true

  main._unhandled_input(_key_event(KEY_R))
  var velocity_after_reset: Vector2 = main.world_player.velocity
  await process_frame
  await process_frame

  if int(main.get("_restart_requests")) != restart_before + 1:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: restart_counter_missing")
    return
  if str(main.state.mode) != "running":
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: mode_%s" % str(main.state.mode))
    return
  if bool(main.state.pause):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: pause_not_cleared")
    return
  if int(main.state.score) != 0:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: score_not_reset")
    return
  if absf(float(main.state.applause) - 82.0) > 0.01:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: applause_not_reset")
    return
  if absf(float(main.state.suspicion) - 8.0) > 0.01:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: suspicion_not_reset")
    return
  if float(main.state.combo.get("count", 0.0)) != 0.0:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: combo_not_reset")
    return
  if bool(main.contracts.active):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: contract_still_active")
    return
  if bool(main.events.active):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: event_still_active")
    return
  if not main.rooms.active_room.is_empty():
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: active_room_not_cleared")
    return
  if bool(main.state.prime.get("active", true)):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: prime_not_reset")
    return
  if bool(main.state.zeroBurst.get("active", true)):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: zero_not_reset")
    return
  if absf(float(main.world_player.global_position.x) - 120.0) > 0.01:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: player_x_not_reset_%f" % float(main.world_player.global_position.x))
    return
  if velocity_after_reset.length() > 0.01:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: player_velocity_not_reset")
    return
  if absf(float(main.world_player.velocity.x)) > 0.01:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: player_x_velocity_not_reset")
    return
  if absf(Engine.time_scale - 1.0) > 0.001:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: time_scale_not_reset_%f" % Engine.time_scale)
    return
  if main.boss_system.boss != null or bool(main.boss_system.active):
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: boss_not_cleared")
    return
  if root.get_tree().get_nodes_in_group("enemies").size() != base_enemy_count:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: enemy_count_%d_expected_%d" % [root.get_tree().get_nodes_in_group("enemies").size(), base_enemy_count])
    return
  if _count_named_nodes(main, "Projectile") != 0:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: projectile_not_cleared")
    return
  if main.hud.get_node("Root/IntroCard").visible:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: intro_visible")
    return
  if main.hud.get_node("Root/PosterOverlay").visible:
    _fail("MAIN_RESTART_RUNTIME_RESET_FAIL: poster_visible")
    return

  print("MAIN_RESTART_RUNTIME_RESET_PASS")
  quit()

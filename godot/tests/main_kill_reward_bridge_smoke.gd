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

  if str(main.rooms.active_room.get("id", "")) != "room_6":
    _fail("MAIN_KILL_REWARD_FAIL: room_6_not_active")
    return

  main.contracts.active = true
  main.contracts.type = "kill"
  main.contracts.target = 3
  main.contracts.progress = 0.0
  main.contracts.timer = 8.0

  main.events.active = true
  main.events.event_id = "soulrain"
  main.events.timer = 6.0
  main.state.randomEvent["active"] = true
  main.state.randomEvent["id"] = "soulrain"

  main.state.combo["count"] = 0.0
  main.state.combo["timer"] = 0.0
  main.state.combo["best"] = 0.0
  main.state.combo["rank"] = "D"
  main.state.score = 0
  main.state.souls = 0
  main.state.applause = 20.0
  main.state.overclock["meter"] = 0.0
  var room_progress_before := float(main.rooms.active_room.get("progress", 0.0))

  var enemy = _spawn_enemy(main, Vector2(5560, 520))
  enemy.hp = 1

  main._on_player_slash_hit(enemy)
  await process_frame

  if is_instance_valid(enemy):
    _fail("MAIN_KILL_REWARD_FAIL: enemy_not_killed")
    return
  if float(main.contracts.progress) < 1.0:
    _fail("MAIN_KILL_REWARD_FAIL: contract_kill_not_forwarded")
    return
  if absf(float(main.rooms.active_room.get("progress", 0.0)) - room_progress_before) > 0.001:
    _fail("MAIN_KILL_REWARD_FAIL: hunt_room_should_ignore_kill")
    return
  if float(main.state.combo.get("count", 0.0)) < 2.0:
    _fail("MAIN_KILL_REWARD_FAIL: combo_not_added")
    return
  if int(main.state.score) != 87:
    _fail("MAIN_KILL_REWARD_FAIL: expected_score_87_got_%d" % int(main.state.score))
    return
  if int(main.state.souls) != 3:
    _fail("MAIN_KILL_REWARD_FAIL: expected_souls_3_got_%d" % int(main.state.souls))
    return
  if absf(float(main.state.applause) - 22.0) > 0.01:
    _fail("MAIN_KILL_REWARD_FAIL: applause_not_added")
    return
  if absf(float(main.state.overclock.get("meter", 0.0)) - 10.0) > 0.01:
    _fail("MAIN_KILL_REWARD_FAIL: expected_overclock_10_got_%f" % float(main.state.overclock.get("meter", 0.0)))
    return

  print("MAIN_KILL_REWARD_PASS")
  quit()

extends SceneTree

func _spawn_enemy(main, pos: Vector2):
  var enemy_scene = load("res://scenes/Enemy.tscn")
  var enemy = enemy_scene.instantiate()
  enemy.global_position = pos
  enemy.add_to_group("enemies")
  main.world.add_child(enemy)
  return enemy

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  if main.world_player.projectile_scene == null:
    push_error("MAIN_COMBAT_BRIDGE_FAIL: missing_player_projectile_scene")
    quit()
    return

  main.state.mode = "running"
  main.world_player.global_position = Vector2(300, 520)

  var enemy_card = _spawn_enemy(main, Vector2(360, 520))
  var hp_before_card = int(enemy_card.hp)
  var projectile = main.player_projectile_scene.instantiate()
  main._on_player_card_fired(projectile)
  if projectile == null or not projectile.has_signal("hit_target"):
    push_error("MAIN_COMBAT_BRIDGE_FAIL: projectile_not_spawned")
    quit()
    return
  projectile.emit_signal("hit_target", enemy_card)
  if int(enemy_card.hp) >= hp_before_card:
    push_error("MAIN_COMBAT_BRIDGE_FAIL: card_damage_not_applied")
    quit()
    return
  if is_instance_valid(projectile):
    projectile.queue_free()

  var enemy_slash = _spawn_enemy(main, Vector2(332, 528))
  var hp_before_slash = int(enemy_slash.hp)
  main._on_player_slash_hit(enemy_slash)
  if int(enemy_slash.hp) >= hp_before_slash:
    push_error("MAIN_COMBAT_BRIDGE_FAIL: slash_damage_not_applied")
    quit()
    return
  if is_instance_valid(enemy_card):
    enemy_card.queue_free()
  if is_instance_valid(enemy_slash):
    enemy_slash.queue_free()

  print("MAIN_COMBAT_BRIDGE_PASS")
  quit()

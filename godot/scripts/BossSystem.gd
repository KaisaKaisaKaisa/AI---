extends Node

signal boss_started
signal boss_phase_changed(phase)
signal boss_counter_window
signal boss_execute_window
signal boss_counter_success
signal boss_execute_success
signal boss_counter_failed
signal boss_defeated
signal boss_status_changed(hp_ratio, text, visible)

var boss_scene := preload("res://scenes/Boss.tscn")
var projectile_scene := preload("res://scenes/BossProjectile.tscn")
var boss: Node = null
var active := false
var range_min_x := 1400.0
var spawn_pos := Vector2(1500, 520)
var posture := 0.0
var posture_max := 100.0
var status_lock := 0.0
var last_text := ""
var boss_rate_mul := 1.0

func update(delta: float, world: Node2D, player: CharacterBody2D) -> void:
  if not player:
    return
  if not active and player.global_position.x >= range_min_x:
    _spawn_boss(world)
  if boss != null:
    boss.boss_rate_mul = max(0.001, boss_rate_mul)
    if boss.has_method("step_simulation"):
      boss.step_simulation(delta)
  if status_lock > 0.0:
    status_lock = max(0.0, status_lock - delta)
  if boss and status_lock <= 0.0:
    _refresh_status()

func handle_inputs(counter_pressed: bool, execute_pressed: bool) -> void:
  if not boss:
    return
  if boss.in_counter_window() and counter_pressed:
    boss.on_counter_success()
  elif boss.in_execute_window() and execute_pressed:
    boss.on_execute_success()

func _spawn_boss(world: Node2D) -> void:
  boss = boss_scene.instantiate()
  boss.projectile_scene = projectile_scene
  boss.manual_drive = true
  boss.global_position = spawn_pos
  boss.add_to_group("bosses")
  world.add_child(boss)
  active = true
  boss.connect("phase_changed", _on_phase_changed)
  boss.connect("counter_window_opened", _on_counter_window)
  boss.connect("execute_window_opened", _on_execute_window)
  boss.connect("counter_success", _on_counter_success)
  boss.connect("execute_success", _on_execute_success)
  boss.connect("counter_failed", _on_counter_failed)
  boss.connect("posture_changed", _on_posture_changed)
  boss.connect("died", _on_boss_died)
  boss.connect("fired_projectile", _on_boss_projectile)
  emit_signal("boss_started")
  emit_signal("boss_status_changed", 1.0, "Boss 进入舞台", true)

func _on_phase_changed(phase: int) -> void:
  emit_signal("boss_phase_changed", phase)
  _lock_status("Boss 进入第二阶段", 0.8)

func _on_counter_window() -> void:
  emit_signal("boss_counter_window")
  _lock_status("反制窗口开启：R", 0.6)

func _on_execute_window() -> void:
  emit_signal("boss_execute_window")
  _lock_status("处决窗口开启：J/U/G", 0.6)

func _on_counter_success() -> void:
  emit_signal("boss_counter_success")
  _lock_status("反制成功", 0.6)

func _on_execute_success() -> void:
  emit_signal("boss_execute_success")
  _lock_status("处决成功", 0.6)

func _on_counter_failed() -> void:
  emit_signal("boss_counter_failed")
  _lock_status("反制失败：惩罚弹幕", 0.8)

func _on_posture_changed(value: float, max_value: float) -> void:
  posture = value
  posture_max = max_value

func _on_boss_projectile(projectile: Node) -> void:
  get_tree().current_scene.add_child(projectile)
  if projectile.has_signal("hit_player"):
    projectile.connect("hit_player", _on_player_hit)

func _on_player_hit(_player: Node) -> void:
  _lock_status("遭受攻击，怀疑上升", 0.6)

func _on_boss_died() -> void:
  emit_signal("boss_defeated")
  _lock_status("Boss 被击败", 1.0)
  boss = null

func _refresh_status() -> void:
  var text := "Boss 战斗中 · 姿态 %d/%d" % [int(posture), int(posture_max)]
  if text != last_text:
    emit_signal("boss_status_changed", _hp_ratio(), text, true)
    last_text = text

func _lock_status(text: String, lock_time: float = 0.6) -> void:
  status_lock = lock_time
  emit_signal("boss_status_changed", _hp_ratio(), text, true)
  last_text = text

func _hp_ratio() -> float:
  if boss != null and boss.get("hp") != null and boss.get("max_hp") != null:
    return float(boss.get("hp")) / max(1.0, float(boss.get("max_hp")))
  return 0.0


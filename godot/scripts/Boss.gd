extends CharacterBody2D

@export var show_debug_rects := false

@export var max_hp := 40
@export var move_speed := 90.0
@export var chase_speed := 140.0
@export var knockback_force := 260.0
@export var counter_window_time := 1.2
@export var execute_window_time := 1.0
@export var bullet_interval := 1.2
@export var bullet_speed_p1 := 260.0
@export var bullet_speed_p2 := 340.0
@export var phase2_threshold := 0.5
@export var stun_time := 0.6
@export var posture_max := 100.0
@export var posture_gain_hit := 8.0
@export var posture_gain_counter := 35.0
@export var execute_low_hp_threshold := 0.25
@export var dash_speed := 360.0

@export var projectile_scene: PackedScene
@export var boss_rate_mul := 1.0

var hp := 40
var phase := 1
var counter_timer := 0.0
var execute_timer := 0.0
var bullet_timer := 0.0
var stun_timer := 0.0
var facing := -1
var hurt_timer := 0.0
var posture := 0.0
var dash_timer := 0.0
var action_active := false
var manual_drive := false

enum ActionType { VOLLEY, AIM_SHOT, STEP_DASH, FEINT_COUNTER }
var current_action := ActionType.VOLLEY
var weights_p1 := {
  ActionType.VOLLEY: 0.35,
  ActionType.AIM_SHOT: 0.25,
  ActionType.STEP_DASH: 0.20,
  ActionType.FEINT_COUNTER: 0.20
}
var weights_p2 := {
  ActionType.VOLLEY: 0.30,
  ActionType.AIM_SHOT: 0.30,
  ActionType.STEP_DASH: 0.20,
  ActionType.FEINT_COUNTER: 0.20
}

signal phase_changed(phase)
signal counter_window_opened
signal execute_window_opened
signal counter_success
signal execute_success
signal died
signal fired_projectile(projectile)
signal posture_changed(value, max_value)
signal counter_failed

func _ready() -> void:
  hp = max_hp
  bullet_timer = bullet_interval
  if show_debug_rects:
    queue_redraw()

func _physics_process(delta: float) -> void:
  if manual_drive:
    return
  step_simulation(delta)

func step_simulation(delta: float) -> void:
  _update_timers(delta * max(0.001, boss_rate_mul))
  if dash_timer > 0.0:
    velocity.x = dash_speed * facing
  elif stun_timer > 0.0:
    velocity.x = move_toward(velocity.x, 0.0, 1200 * delta)
  else:
    _move_toward_player(delta)
  velocity.y += 1400.0 * delta
  move_and_slide()
  if show_debug_rects:
    queue_redraw()

func _update_timers(delta: float) -> void:
  if counter_timer > 0.0:
    counter_timer = max(0.0, counter_timer - delta)
  if execute_timer > 0.0:
    execute_timer = max(0.0, execute_timer - delta)
  if stun_timer > 0.0:
    stun_timer = max(0.0, stun_timer - delta)
  if hurt_timer > 0.0:
    hurt_timer = max(0.0, hurt_timer - delta)
  if dash_timer > 0.0:
    dash_timer = max(0.0, dash_timer - delta)
  if bullet_timer > 0.0:
    bullet_timer = max(0.0, bullet_timer - delta)

  if action_active:
    if current_action == ActionType.FEINT_COUNTER and counter_timer <= 0.0:
      emit_signal("counter_failed")
      _fire_bullets()
      action_active = false
      bullet_timer = bullet_interval
    elif current_action == ActionType.STEP_DASH and dash_timer <= 0.0:
      _fire_aim_shot()
      action_active = false
      bullet_timer = bullet_interval

  if not action_active and bullet_timer <= 0.0 and counter_timer <= 0.0 and execute_timer <= 0.0 and stun_timer <= 0.0:
    _choose_next_action()

func _move_toward_player(delta: float) -> void:
  var player: Node2D = _get_player()
  var dir: Vector2 = Vector2(facing, 0)
  if not player:
    return
  var dx := player.global_position.x - global_position.x
  facing = 1 if dx > 0 else -1
  var speed := chase_speed if phase >= 2 else move_speed
  velocity.x = move_toward(velocity.x, facing * speed, 800 * delta)

func _choose_next_action() -> void:
  current_action = _roll_action()
  match current_action:
    ActionType.VOLLEY:
      _fire_bullets()
      bullet_timer = bullet_interval
    ActionType.AIM_SHOT:
      _fire_aim_shot()
      bullet_timer = bullet_interval
    ActionType.STEP_DASH:
      dash_timer = 0.18
      action_active = true
    ActionType.FEINT_COUNTER:
      start_counter_window()
      action_active = true

func _roll_action() -> int:
  var weights: Dictionary = weights_p2 if phase >= 2 else weights_p1
  var total := 0.0
  for key in weights.keys():
    total += weights[key]
  var r := randf() * total
  var acc := 0.0
  for key in weights.keys():
    acc += weights[key]
    if r <= acc:
      return key
  return ActionType.VOLLEY

func start_counter_window() -> void:
  counter_timer = counter_window_time
  emit_signal("counter_window_opened")

func start_execute_window() -> void:
  execute_timer = execute_window_time
  emit_signal("execute_window_opened")

func in_counter_window() -> bool:
  return counter_timer > 0.0

func in_execute_window() -> bool:
  return execute_timer > 0.0

func apply_hit(damage: int, source_x: float) -> void:
  if hp <= 0:
    return
  hp -= damage
  var dir := -1 if source_x > global_position.x else 1
  velocity.x = dir * knockback_force
  velocity.y = -160.0
  hurt_timer = 0.12
  posture = clamp(posture + posture_gain_hit, 0.0, posture_max)
  emit_signal("posture_changed", posture, posture_max)
  if posture >= posture_max:
    posture = 0.0
    emit_signal("posture_changed", posture, posture_max)
    start_execute_window()
  if hp <= 0:
    emit_signal("died")
    queue_free()
    return
  var ratio := float(hp) / float(max_hp)
  if phase == 1 and ratio <= phase2_threshold:
    phase = 2
    emit_signal("phase_changed", phase)
    start_execute_window()
  _check_low_hp_execute()

func on_counter_success() -> void:
  counter_timer = 0.0
  action_active = false
  bullet_timer = bullet_interval
  posture = clamp(posture + posture_gain_counter, 0.0, posture_max)
  emit_signal("posture_changed", posture, posture_max)
  stun_timer = stun_time
  emit_signal("counter_success")
  if posture >= posture_max:
    posture = 0.0
    emit_signal("posture_changed", posture, posture_max)
    start_execute_window()
  else:
    start_execute_window()

func on_execute_success() -> void:
  posture = 0.0
  emit_signal("posture_changed", posture, posture_max)
  execute_timer = 0.0
  emit_signal("execute_success")

func _fire_bullets() -> void:
  if not projectile_scene:
    return
  var count := 3 if phase == 1 else 5
  var spread := 0.25 if phase == 1 else 0.45
  for i in count:
    var proj: Node2D = projectile_scene.instantiate()
    var angle: float = lerp(-spread, spread, float(i) / max(1.0, count - 1))
    var dir: Vector2 = Vector2(facing, 0).rotated(angle).normalized()
    proj.global_position = global_position + Vector2(facing * 32, -12)
    if "velocity" in proj:
      var speed: float = bullet_speed_p2 if phase >= 2 else bullet_speed_p1
      proj.velocity = dir * speed
    emit_signal("fired_projectile", proj)

func _fire_aim_shot() -> void:
  if not projectile_scene:
    return
  var proj: Node2D = projectile_scene.instantiate()
  var player: Node2D = _get_player()
  var dir: Vector2 = Vector2(facing, 0)
  if player:
    dir = (player.global_position - global_position).normalized()
  proj.global_position = global_position + Vector2(facing * 32, -12)
  var speed: float = bullet_speed_p2 if phase >= 2 else bullet_speed_p1
  if phase >= 2:
    speed *= 1.2
  if "velocity" in proj:
    proj.velocity = dir * speed
  emit_signal("fired_projectile", proj)

func _get_player() -> Node2D:
  var root := get_tree().current_scene
  if not root:
    return null
  return root.get_node_or_null("World/Player")

func _check_low_hp_execute() -> void:
  var ratio := float(hp) / float(max_hp)
  if ratio <= execute_low_hp_threshold and execute_timer <= 0.0:
    start_execute_window()

func _draw() -> void:
  if not show_debug_rects:
    return
  var color := Color(0.85, 0.45, 0.9, 1.0)
  if phase >= 2:
    color = Color(0.95, 0.35, 0.65, 1.0)
  if hurt_timer > 0.0:
    color = Color(1.0, 0.8, 0.85, 1.0)
  draw_rect(Rect2(Vector2.ZERO, Vector2(64, 80)), color)
  draw_rect(Rect2(Vector2(12, 14), Vector2(12, 12)), Color(0.2, 0.12, 0.2, 0.9))
  draw_rect(Rect2(Vector2(40, 14), Vector2(12, 12)), Color(0.2, 0.12, 0.2, 0.9))
  if in_counter_window():
    draw_rect(Rect2(Vector2(-8, -8), Vector2(80, 96)), Color(0.2, 0.9, 1.0, 0.35), false, 2.0)
  elif in_execute_window():
    draw_rect(Rect2(Vector2(-8, -8), Vector2(80, 96)), Color(1.0, 0.75, 0.2, 0.35), false, 2.0)

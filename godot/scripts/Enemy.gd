extends CharacterBody2D

@export var show_debug_rects := false

@export var max_hp := 3
@export var move_speed := 80.0
@export var chase_speed := 120.0
@export var patrol_range := 120.0
@export var knockback_force := 220.0

var hp := 3
var home_x := 0.0
var facing := -1
var hurt_timer := 0.0
var speed_mul := 1.0
var manual_drive := false
var player_ref: Node2D = null

signal died

func _ready() -> void:
  hp = max_hp
  home_x = global_position.x

func _physics_process(delta: float) -> void:
  if manual_drive:
    return
  step_simulation(delta)

func step_simulation(delta: float) -> void:
  if hurt_timer > 0.0:
    hurt_timer = max(0.0, hurt_timer - delta)
  var target := _get_player()
  var desired_speed := move_speed
  if target:
    var dx := target.global_position.x - global_position.x
    if abs(dx) < 260:
      desired_speed = chase_speed
      facing = 1 if dx > 0 else -1
  desired_speed *= max(0.001, speed_mul)
  var vx := desired_speed * facing
  if abs(global_position.x - home_x) > patrol_range and not target:
    facing *= -1
    vx = desired_speed * facing
  velocity.x = vx if hurt_timer <= 0.0 else move_toward(velocity.x, 0.0, 800 * delta)
  velocity.y += 1400.0 * delta
  move_and_slide()
  if show_debug_rects:
    queue_redraw()

func apply_hit(damage: int, source_x: float) -> void:
  if hp <= 0:
    return
  hp -= damage
  var dir := -1 if source_x > global_position.x else 1
  velocity.x = dir * knockback_force
  velocity.y = -180.0
  hurt_timer = 0.12
  if hp <= 0:
    emit_signal("died")
    queue_free()

func _get_player() -> Node2D:
  if player_ref != null and is_instance_valid(player_ref):
    return player_ref
  var root := get_tree().current_scene
  if not root:
    return null
  return root.get_node_or_null("World/Player")

func _draw() -> void:
  if not show_debug_rects:
    return
  var color := Color(1.0, 0.6, 0.75, 1.0) if hurt_timer > 0.0 else Color(0.92, 0.72, 1.0, 1.0)
  draw_rect(Rect2(Vector2.ZERO, Vector2(42, 56)), color)
  draw_rect(Rect2(Vector2(6, 8), Vector2(8, 8)), Color(0.2, 0.12, 0.2, 0.9))
  draw_rect(Rect2(Vector2(26, 8), Vector2(8, 8)), Color(0.2, 0.12, 0.2, 0.9))

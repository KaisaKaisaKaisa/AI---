extends CharacterBody2D

@export var show_debug_rects := false

const SIZE := Vector2(42, 56)
const GRAVITY := 1900.0
const MAX_SPEED := 280.0
const RUN_SPEED := 360.0
const ACCEL_GROUND := 1900.0
const ACCEL_AIR := 1250.0
const STOP_DRAG_GROUND := 15.0
const STOP_DRAG_AIR := 6.0
const JUMP_VELOCITY := -620.0
const COYOTE_TIME := 0.12
const JUMP_BUFFER := 0.12
const DASH_SPEED := 520.0
const DASH_TIME := 0.12
const DASH_COOLDOWN := 0.6
const CARD_COOLDOWN := 0.2
const SLASH_WINDUP := 0.06
const SLASH_ACTIVE := 0.12
const SLASH_RECOVER := 0.2

@export var projectile_scene: PackedScene

var facing := 1
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var jumps_left := 1
var dash_timer := 0.0
var dash_cooldown := 0.0
var drop_timer := 0.0
var card_cooldown := 0.0
var slash_timer := 0.0
var slash_state := 0
var timeflow: Node

signal card_fired(projectile)
signal slash_hit(enemy)

func _ready() -> void:
  if show_debug_rects:
    queue_redraw()

func _physics_process(delta: float) -> void:
  _update_timers(delta)
  _handle_drop_through(delta)
  _handle_attacks(delta)

  var on_floor := is_on_floor()
  if on_floor:
    coyote_timer = COYOTE_TIME
    jumps_left = 1
  else:
    coyote_timer = max(0.0, coyote_timer - delta)

  if Input.is_action_just_pressed("jump"):
    jump_buffer_timer = JUMP_BUFFER
  else:
    jump_buffer_timer = max(0.0, jump_buffer_timer - delta)

  if _should_jump(on_floor):
    _do_jump()
    jump_buffer_timer = 0.0

  var dash_pressed := Input.is_action_just_pressed("dash")
  if dash_pressed and dash_cooldown <= 0.0 and dash_timer <= 0.0:
    dash_timer = DASH_TIME
    dash_cooldown = DASH_COOLDOWN

  var axis := Input.get_action_strength("move_right") - Input.get_action_strength("move_left")
  if axis != 0.0:
    facing = 1 if axis > 0.0 else -1

  var move_mul := 1.0
  if timeflow and timeflow.has_method("get_move_mul"):
    move_mul = timeflow.get_move_mul()

  if dash_timer > 0.0:
    velocity.x = DASH_SPEED * facing * move_mul
    velocity.y = 0.0
  else:
    var running := Input.is_key_pressed(KEY_SHIFT)
    var max_speed := (RUN_SPEED if running else MAX_SPEED) * move_mul
    var accel := (ACCEL_GROUND if on_floor else ACCEL_AIR)
    var stop_drag := (STOP_DRAG_GROUND if on_floor else STOP_DRAG_AIR)

    if axis != 0.0:
      velocity.x = move_toward(velocity.x, axis * max_speed, accel * delta)
    else:
      velocity.x = move_toward(velocity.x, 0.0, stop_drag * 60.0 * delta)

    if not on_floor:
      velocity.y += GRAVITY * delta

  if Input.is_action_just_released("jump") and velocity.y < -200.0:
    velocity.y *= 0.5

  move_and_slide()
  if show_debug_rects:
    queue_redraw()

func _update_timers(delta: float) -> void:
  if dash_timer > 0.0:
    dash_timer = max(0.0, dash_timer - delta)
  if dash_cooldown > 0.0:
    dash_cooldown = max(0.0, dash_cooldown - delta)
  if card_cooldown > 0.0:
    card_cooldown = max(0.0, card_cooldown - delta)
  if slash_timer > 0.0:
    slash_timer = max(0.0, slash_timer - delta)
  if slash_timer <= 0.0 and slash_state != 0:
    slash_state = 0

func _should_jump(on_floor: bool) -> bool:
  if jump_buffer_timer <= 0.0:
    return false
  if on_floor or coyote_timer > 0.0:
    return true
  return jumps_left > 0

func _do_jump() -> void:
  if not is_on_floor() and coyote_timer <= 0.0:
    jumps_left = max(0, jumps_left - 1)
  velocity.y = JUMP_VELOCITY

func _handle_drop_through(delta: float) -> void:
  if Input.is_action_just_pressed("drop_down"):
    drop_timer = 0.2
  if drop_timer > 0.0:
    drop_timer = max(0.0, drop_timer - delta)
    set_collision_mask_value(2, false)
  else:
    set_collision_mask_value(2, true)

func _handle_attacks(delta: float) -> void:
  var block_card := false
  if timeflow and timeflow.has_method("is_card_input_blocked"):
    block_card = timeflow.is_card_input_blocked()

  var card_cd_mul := 1.0
  if timeflow and timeflow.has_method("get_card_cd_mul"):
    card_cd_mul = timeflow.get_card_cd_mul()

  if Input.is_action_just_pressed("attack_card") and card_cooldown <= 0.0 and not block_card:
    _fire_card()
    card_cooldown = CARD_COOLDOWN * card_cd_mul

  if Input.is_action_just_pressed("attack_slash") and slash_state == 0:
    slash_state = 1
    slash_timer = SLASH_WINDUP + SLASH_ACTIVE + SLASH_RECOVER

  if slash_state != 0:
    var elapsed := (SLASH_WINDUP + SLASH_ACTIVE + SLASH_RECOVER) - slash_timer
    if elapsed >= SLASH_WINDUP and elapsed <= (SLASH_WINDUP + SLASH_ACTIVE):
      _check_slash_hits()

func _fire_card() -> void:
  if not projectile_scene:
    return
  var projectile := projectile_scene.instantiate()
  var spawn_pos := global_position + Vector2(facing * 32, -10)
  projectile.global_position = spawn_pos
  if projectile.get("velocity") != null:
    projectile.set("velocity", Vector2(facing * 520.0, 0.0))
  var scene_root := get_tree().current_scene
  if scene_root == null:
    scene_root = get_tree().root
  scene_root.add_child(projectile)
  emit_signal("card_fired", projectile)

func _check_slash_hits() -> void:
  var hitbox := Rect2(global_position + Vector2(facing * 24, 8), Vector2(72, 48))
  if facing < 0:
    hitbox.position.x -= hitbox.size.x
  for enemy in get_tree().get_nodes_in_group("enemies"):
    if enemy and enemy is Node2D:
      var rect := Rect2(enemy.global_position, Vector2(42, 56))
      if hitbox.intersects(rect):
        emit_signal("slash_hit", enemy)

func _draw() -> void:
  if not show_debug_rects:
    return
  draw_rect(Rect2(Vector2.ZERO, SIZE), Color(0.6, 0.85, 1.0, 1.0))
  draw_rect(Rect2(Vector2(0, 0), Vector2(SIZE.x, 6)), Color(0.9, 0.95, 1.0, 1.0))
  if slash_state != 0:
    var color := Color(1.0, 0.8, 0.4, 0.4)
    var hitbox := Rect2(Vector2(facing * 24, 8), Vector2(72, 48))
    if facing < 0:
      hitbox.position.x -= hitbox.size.x
    draw_rect(hitbox, color, false, 2.0)

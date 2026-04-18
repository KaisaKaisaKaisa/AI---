extends Node

signal time_scale_changed(scale)
signal prime_state_changed(active, timer, cooldown)
signal overclock_state_changed(active, timer, meter)
signal zero_state_changed(active, timer, next_time, queued, chain)
signal prime_execute
signal zero_release(count)
signal overclock_echo
signal timeflow_prompt(text, lock_time)

const PRIME_DURATION := 1.3
const PRIME_COOLDOWN_SUCCESS := 4.8
const PRIME_COOLDOWN_TIMEOUT := 3.6
const PRIME_SLOW_BASE := 0.22

const OVERCLOCK_DURATION := 6.0
const OVERCLOCK_ECHO_FIRST := 0.12
const OVERCLOCK_ECHO_INTERVAL := 0.4

const ZERO_DURATION := 1.25
const ZERO_TIME_SCALE := 0.06
const ZERO_BASE_NEXT := 15.0
const ZERO_MIN_NEXT := 6.8
const ZERO_MAX_NEXT := 15.0
const ZERO_MAX_QUEUE := 8

var prime_active := false
var prime_timer := 0.0
var prime_cooldown := 0.0
var prime_slow_mul := 1.0

var overclock_active := false
var overclock_timer := 0.0
var overclock_meter := 0.0
var overclock_echo_timer := 0.0

var zero_active := false
var zero_timer := 0.0
var zero_next := ZERO_BASE_NEXT
var zero_next_mul := 1.0
var zero_queued := 0
var zero_chain := 0
var event_card_cd_mul := 1.0

var time_scale := 1.0

func _physics_process(delta: float) -> void:
  var current_scale: float = maxf(Engine.time_scale, 0.05)
  var real_dt: float = delta / current_scale
  var input_state: Dictionary = {
    "prime": Input.is_action_just_pressed("prime"),
    "overclock": Input.is_action_just_pressed("overclock"),
    "card": Input.is_action_just_pressed("attack_card")
  }
  step(real_dt, input_state)

func step(real_dt: float, input_state: Dictionary) -> void:
  _update_prime(real_dt, input_state)
  _update_overclock(real_dt, input_state)
  _update_zero(real_dt, input_state)
  _update_time_scale()

func _update_prime(real_dt: float, input_state: Dictionary) -> void:
  if prime_cooldown > 0.0:
    prime_cooldown = max(0.0, prime_cooldown - real_dt)
  if input_state.get("prime", false) and prime_cooldown <= 0.0 and not prime_active:
    prime_active = true
    prime_timer = PRIME_DURATION
    emit_signal("timeflow_prompt", "Prime：慢镜窗口", 0.8)
  if prime_active:
    prime_timer = max(0.0, prime_timer - real_dt)
    if input_state.get("card", false):
      prime_active = false
      prime_cooldown = PRIME_COOLDOWN_SUCCESS * prime_slow_mul
      emit_signal("prime_execute")
      emit_signal("timeflow_prompt", "Prime 执行：同步爆发", 0.8)
    elif prime_timer <= 0.0:
      prime_active = false
      prime_cooldown = PRIME_COOLDOWN_TIMEOUT * prime_slow_mul
      emit_signal("timeflow_prompt", "Prime 窗口结束", 0.6)
  emit_signal("prime_state_changed", prime_active, prime_timer, prime_cooldown)

func _update_overclock(real_dt: float, input_state: Dictionary) -> void:
  if input_state.get("overclock", false) and overclock_meter >= 100.0 and not overclock_active:
    overclock_active = true
    overclock_timer = OVERCLOCK_DURATION
    overclock_echo_timer = OVERCLOCK_ECHO_FIRST
    overclock_meter = 0.0
    emit_signal("timeflow_prompt", "超频启动", 0.8)
  if overclock_active:
    overclock_timer = max(0.0, overclock_timer - real_dt)
    overclock_echo_timer -= real_dt
    if overclock_echo_timer <= 0.0:
      overclock_echo_timer = OVERCLOCK_ECHO_INTERVAL
      emit_signal("overclock_echo")
    if overclock_timer <= 0.0:
      overclock_active = false
      emit_signal("timeflow_prompt", "超频结束", 0.6)
  emit_signal("overclock_state_changed", overclock_active, overclock_timer, overclock_meter)

func _update_zero(real_dt: float, input_state: Dictionary) -> void:
  if not prime_active and not zero_active:
    zero_next -= real_dt / maxf(0.001, zero_next_mul)
    if zero_next <= 0.0:
      zero_active = true
      zero_timer = ZERO_DURATION
      zero_queued = 0
      zero_chain += 1
      emit_signal("timeflow_prompt", "ZERO SECOND：狂按J叠加连发", 1.0)
  if zero_active:
    if input_state.get("card", false):
      zero_queued = clamp(zero_queued + 1, 0, ZERO_MAX_QUEUE)
    zero_timer = max(0.0, zero_timer - real_dt)
    if zero_timer <= 0.0:
      zero_active = false
      var n: int = zero_queued
      if n > 0:
        emit_signal("zero_release", n)
      else:
        zero_chain = max(0, zero_chain - 1)
        emit_signal("timeflow_prompt", "ZERO 窗口浪费：下一次更快", 0.9)
      zero_next = clamp(ZERO_BASE_NEXT - zero_chain * 0.85, ZERO_MIN_NEXT, ZERO_MAX_NEXT)
  emit_signal("zero_state_changed", zero_active, zero_timer, zero_next, zero_queued, zero_chain)

func _update_time_scale() -> void:
  var prime_scale: float = PRIME_SLOW_BASE * prime_slow_mul if prime_active else 1.0
  var zero_scale: float = ZERO_TIME_SCALE if zero_active else 1.0
  var next_scale: float = min(prime_scale, zero_scale)
  if absf(next_scale - time_scale) > 0.0001:
    time_scale = next_scale
    Engine.time_scale = time_scale
    emit_signal("time_scale_changed", time_scale)

func add_overclock(amount: float) -> void:
  overclock_meter = clamp(overclock_meter + amount, 0.0, 100.0)
  emit_signal("overclock_state_changed", overclock_active, overclock_timer, overclock_meter)

func set_event_card_cd_mul(value: float) -> void:
  event_card_cd_mul = maxf(0.001, value)

func is_card_input_blocked() -> bool:
  return zero_active or prime_active

func get_card_cd_mul() -> float:
  var base := 0.58 if overclock_active else 1.0
  return base * event_card_cd_mul

func get_move_mul() -> float:
  return 1.16 if overclock_active else 1.0

func get_time_scale() -> float:
  return time_scale

func is_prime_active() -> bool:
  return prime_active

func is_overclock_active() -> bool:
  return overclock_active

func get_zero_queued() -> int:
  return zero_queued

func _test_boot() -> void:
  prime_active = false
  prime_timer = 0.0
  prime_cooldown = 0.0
  overclock_active = false
  overclock_timer = 0.0
  overclock_meter = 100.0
  zero_active = false
  zero_timer = 0.0
  zero_next = 0.01
  zero_queued = 0
  zero_chain = 0
  event_card_cd_mul = 1.0
  time_scale = 1.0

func force_zero_for_test() -> void:
  zero_active = true
  zero_timer = ZERO_DURATION
  zero_queued = 0

func force_overclock_for_test() -> void:
  overclock_active = true
  overclock_timer = OVERCLOCK_DURATION
  overclock_echo_timer = OVERCLOCK_ECHO_INTERVAL

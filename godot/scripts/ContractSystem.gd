extends Node

const CONTRACT_LABEL := {
  "kill": "击倒干扰者",
  "watch": "收集手表",
  "spotlight": "保持追光演出",
  "combo": "堆叠连击"
}

const CONTRACT_ROLLS := [
  { "type": "kill", "target": 3, "timer": 18.0, "reward": 260 },
  { "type": "watch", "target": 4, "timer": 20.0, "reward": 240 },
  { "type": "spotlight", "target": 4, "timer": 14.0, "reward": 300 },
  { "type": "combo", "target": 10, "timer": 16.0, "reward": 280 }
]

var active := false
var timer := 0.0
var target := 0
var progress := 0.0
var type := ""
var reward := 0
var next := 12.0

var state = null
var event_system = null
var easy_tuning: Dictionary = {
  "contractTargetMul": 1.0,
  "contractTimerMul": 1.0,
  "contractFailMul": 1.0
}

signal contract_started(text)
signal contract_completed(text)
signal contract_failed(text)

func bind_state(s) -> void:
  state = s
  if state == null:
    return
  _ensure_state_shape()
  if state.contract != null:
    next = float(state.contract.get("next", next))
    active = bool(state.contract.get("active", active))
    type = str(state.contract.get("type", type))
    timer = float(state.contract.get("timer", timer))
    target = int(state.contract.get("target", target))
    progress = float(state.contract.get("progress", progress))
    reward = int(state.contract.get("reward", reward))
    _sync_state()

func bind_easy_tuning(tuning: Dictionary) -> void:
  easy_tuning = tuning.duplicate(true)

func bind_event_system(events) -> void:
  event_system = events

func update(dt: float) -> void:
  if not active:
    next = max(0.0, next - dt)
    if next <= 0.0:
      _roll_contract()
    _sync_state()
    return

  if type == "combo" and state != null:
    notify_progress("comboPeak", int(state.combo.get("count", 0)))
  timer = max(0.0, timer - dt)
  if progress >= float(target):
    _resolve_success()
  elif timer <= 0.0:
    _resolve_failure()
  _sync_state()

func notify_progress(action: String, amount = 1.0) -> void:
  if not active:
    return
  if action == type:
    progress = clamp(progress + float(amount), 0.0, float(target))
    _sync_state()
    return
  if type == "combo" and action == "comboPeak":
    progress = clamp(max(progress, float(amount)), 0.0, float(target))
    _sync_state()

func add_kill(amount: int = 1) -> void:
  notify_progress("kill", amount)

func add_watch(amount: int = 1) -> void:
  notify_progress("watch", amount)

func add_spotlight(amount: float) -> void:
  notify_progress("spotlight", amount)

func set_combo(value: int) -> void:
  notify_progress("comboPeak", value)

func start_kill_contract(target_kills: int, duration: float) -> void:
  active = true
  type = "kill"
  target = max(2, target_kills)
  timer = duration
  progress = 0.0
  reward = 260
  emit_signal("contract_started", "契约：击倒干扰者 %d 次" % target)
  _sync_state()

func start_combo_contract(target_combo: int, duration: float) -> void:
  active = true
  type = "combo"
  target = max(2, target_combo)
  timer = duration
  progress = 0.0
  reward = 280
  emit_signal("contract_started", "契约：堆叠连击 %d 次" % target)
  _sync_state()

func _roll_contract() -> void:
  var pick: Dictionary = CONTRACT_ROLLS[randi() % CONTRACT_ROLLS.size()]
  active = true
  type = str(pick.get("type", "kill"))
  target = max(2, int(round(float(pick.get("target", 2)) * float(easy_tuning.get("contractTargetMul", 1.0)))))
  timer = float(pick.get("timer", 16.0)) * float(easy_tuning.get("contractTimerMul", 1.0))
  progress = 0.0
  reward = int(pick.get("reward", 240))
  emit_signal("contract_started", "危机契约：%s %d 次，限时 %ds。" % [
    str(CONTRACT_LABEL.get(type, type)),
    target,
    int(round(timer))
  ])
  _sync_state()

func _resolve_success() -> void:
  var label := str(CONTRACT_LABEL.get(type, type))
  var reward_mul: float = 1.0
  if state != null:
    reward_mul *= float(state.runMods.get("contractRewardMul", 1.0))
    if bool(state.build.get("ruinOverture", false)):
      reward_mul *= 1.35
  if event_system != null and event_system.has_method("get_factor"):
    reward_mul *= float(event_system.get_factor("score"))
  var final_reward: int = int(round(float(reward) * reward_mul))
  active = false
  next = 17.0
  if state != null:
    state.score = int(state.score) + final_reward
    state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 28.0, 0.0, 100.0)
    state.rewind["charges"] = int(state.rewind.get("charges", 0)) + 1
    state.applause = clamp(float(state.applause) + 7.0, 0.0, 100.0)
    state.suspicion = clamp(float(state.suspicion) - 8.0, 0.0, 100.0)
  emit_signal("contract_completed", "契约达成：%s，获得时间电荷与高分奖励。" % label)
  _sync_state()

func _resolve_failure() -> void:
  var lost_type := type
  active = false
  next = 10.0
  if state != null:
    var fail_mul: float = float(state.runMods.get("contractFailMul", 1.0))
    if bool(state.build.get("ruinOverture", false)):
      fail_mul *= 1.2
    fail_mul *= float(easy_tuning.get("contractFailMul", 1.0))
    fail_mul *= _get_chapter_pressure_hurt()
    state.suspicion = clamp(float(state.suspicion) + 11.0 * fail_mul, 0.0, 100.0)
    state.applause = clamp(float(state.applause) - 6.0 * fail_mul, 0.0, 100.0)
  emit_signal("contract_failed", "契约失败：%s。观众开始失去耐心。" % str(CONTRACT_LABEL.get(lost_type, lost_type)))
  _sync_state()

func _get_chapter_pressure_hurt() -> float:
  var index: int = 0
  if state != null:
    index = int(state.chapter.get("index", 0))
  if index <= 0:
    return 0.76
  if index == 1:
    return 0.84
  if index == 2:
    return 0.92
  if index == 3:
    return 0.86
  if index == 4:
    return 0.94
  if index == 5:
    return 1.02
  if index == 6:
    return 1.1
  return 1.16

func _sync_state() -> void:
  if state == null:
    return
  _ensure_state_shape()
  state.contract["next"] = next
  state.contract["active"] = active
  state.contract["type"] = type
  state.contract["timer"] = timer
  state.contract["target"] = target
  state.contract["progress"] = progress
  state.contract["reward"] = reward

func _ensure_state_shape() -> void:
  if state == null:
    return
  if state.contract == null:
    state.contract = {
      "next": next,
      "active": active,
      "type": type,
      "timer": timer,
      "target": target,
      "progress": progress,
      "reward": reward
    }
  if state.runMods == null:
    state.runMods = {
      "contractRewardMul": 1.0,
      "contractFailMul": 1.0
    }
  else:
    if not state.runMods.has("contractRewardMul"):
      state.runMods["contractRewardMul"] = 1.0
    if not state.runMods.has("contractFailMul"):
      state.runMods["contractFailMul"] = 1.0
  if state.build == null:
    state.build = { "ruinOverture": false }
  elif not state.build.has("ruinOverture"):
    state.build["ruinOverture"] = false
  if state.overclock == null:
    state.overclock = { "meter": 0.0 }
  elif not state.overclock.has("meter"):
    state.overclock["meter"] = 0.0
  if state.rewind == null:
    state.rewind = { "charges": 0 }
  elif not state.rewind.has("charges"):
    state.rewind["charges"] = 0
  if state.chapter == null:
    state.chapter = { "index": 0 }
  elif not state.chapter.has("index"):
    state.chapter["index"] = 0
  if state.combo == null:
    state.combo = { "count": 0 }
  elif not state.combo.has("count"):
    state.combo["count"] = 0
  if state.score == null:
    state.score = 0
  if state.applause == null:
    state.applause = 0.0
  if state.suspicion == null:
    state.suspicion = 0.0

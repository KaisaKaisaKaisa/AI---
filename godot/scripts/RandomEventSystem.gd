extends Node

const RANDOM_EVENT_DEFS := [
  { "id": "chaos", "name": "Chaos Night", "desc": "Enemy and hazard pressure rises.", "dur": 12.0 },
  { "id": "blessing", "name": "Applause Tide", "desc": "Score gain is boosted.", "dur": 10.0 },
  { "id": "hush", "name": "Silent Curtain", "desc": "Casting slows down but exposure eases.", "dur": 11.0 },
  { "id": "soulrain", "name": "Soul Rain", "desc": "Soul gain and Zero cadence improve.", "dur": 12.0 },
  { "id": "overheat", "name": "Stage Overheat", "desc": "Overclock gain and boss pressure rise together.", "dur": 10.0 },
  { "id": "duelverse", "name": "Duel Verse", "desc": "Enemies are fiercer, but score and applause are kinder.", "dur": 10.0 }
]

const EVENT_FACTORS := {
  "chaos": {
    "enemySpeed": 1.14,
    "hazardRate": 1.22,
    "applauseDrain": 1.02
  },
  "blessing": {
    "score": 1.22,
    "applauseDrain": 0.94
  },
  "hush": {
    "cardCd": 1.16,
    "spotlight": 0.74
  },
  "soulrain": {
    "soulGain": 1.45,
    "zeroNext": 0.84
  },
  "overheat": {
    "overclockGain": 1.35,
    "bossRate": 1.18
  },
  "duelverse": {
    "enemySpeed": 1.04,
    "score": 1.2,
    "applauseDrain": 0.96
  }
}

var active := false
var timer := 0.0
var cooldown := 14.0
var event_id := ""
var state = null

signal event_started(text)
signal event_ended(text)

func bind_state(s) -> void:
  state = s
  if state == null:
    return
  _ensure_state_shape()
  active = bool(state.randomEvent.get("active", active))
  event_id = str(state.randomEvent.get("id", event_id))
  timer = float(state.randomEvent.get("timer", timer))
  cooldown = float(state.randomEvent.get("next", cooldown))
  _sync_state()

func update(dt: float) -> void:
  if not active:
    cooldown = max(0.0, cooldown - dt)
    if cooldown <= 0.0:
      _start_random_event()
    _sync_state()
    return

  if event_id == "duelverse":
    _tick_duelverse(dt)

  timer = max(0.0, timer - dt)
  if timer <= 0.0:
    var ended := _get_event_def(event_id)
    active = false
    event_id = ""
    cooldown = 15.0 + randf() * 8.0
    emit_signal("event_ended", "Random event ended: %s" % str(ended.get("name", "Calm")))
  _sync_state()

func get_factor(key: String) -> float:
  if not active:
    return 1.0
  var event_factors: Dictionary = EVENT_FACTORS.get(event_id, {})
  return float(event_factors.get(key, 1.0))

func _start_random_event() -> void:
  var pick: Dictionary = RANDOM_EVENT_DEFS[randi() % RANDOM_EVENT_DEFS.size()]
  active = true
  event_id = str(pick.get("id", "chaos"))
  timer = float(pick.get("dur", 10.0))
  emit_signal("event_started", "Random event: %s | %s" % [
    str(pick.get("name", event_id)),
    str(pick.get("desc", ""))
  ])
  _sync_state()

func _tick_duelverse(dt: float) -> void:
  if state == null:
    return
  _ensure_state_shape()
  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + dt * 4.5, 0.0, 100.0)
  state.stageVitality = clamp(float(state.stageVitality) + dt * 0.9, 0.0, 100.0)
  if int(state.combo.get("count", 0)) >= 4:
    state.applause = clamp(float(state.applause) + dt * 0.9, 0.0, 100.0)

func _get_event_def(id: String) -> Dictionary:
  for item in RANDOM_EVENT_DEFS:
    if str(item.get("id", "")) == id:
      return item
  return {}

func _ensure_state_shape() -> void:
  if state == null:
    return
  if state.randomEvent == null:
    state.randomEvent = {
      "active": active,
      "id": event_id,
      "timer": timer,
      "next": cooldown
    }
  if state.overclock == null:
    state.overclock = { "meter": 0.0 }
  elif not state.overclock.has("meter"):
    state.overclock["meter"] = 0.0
  if state.combo == null:
    state.combo = { "count": 0 }
  elif not state.combo.has("count"):
    state.combo["count"] = 0
  if state.player == null:
    state.player = { "x": 120.0, "y": 0.0, "w": 40.0 }
  else:
    if not state.player.has("x"):
      state.player["x"] = 120.0
    if not state.player.has("y"):
      state.player["y"] = 0.0
    if not state.player.has("w"):
      state.player["w"] = 40.0
  if state.stageVitality == null:
    state.stageVitality = 22.0
  if state.applause == null:
    state.applause = 0.0

func _sync_state() -> void:
  if state == null:
    return
  _ensure_state_shape()
  state.randomEvent["active"] = active
  state.randomEvent["id"] = event_id
  state.randomEvent["timer"] = timer
  state.randomEvent["next"] = cooldown
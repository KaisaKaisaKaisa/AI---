extends Node

const ROOM_DEFS := [
  { "id": "room_1", "x": 900.0, "w": 420.0, "type": "purge", "target": 3, "visualTag": "pastoral", "visualLock": true, "nodeX": null, "nodeY": null, "timerMax": 16.0, "chapterIndex": 0 },
  { "id": "room_2", "x": 1850.0, "w": 420.0, "type": "seal", "target": 1, "nodeX": 2050.0, "nodeY": 390.0, "visualTag": "tech", "visualLock": true, "timerMax": 18.0, "chapterIndex": 1 },
  { "id": "room_3", "x": 2750.0, "w": 460.0, "type": "relay", "target": 9, "nodeX": 2980.0, "nodeY": 384.0, "timerMax": 18.0, "chapterIndex": 1 },
  { "id": "room_4", "x": 3600.0, "w": 460.0, "type": "cipher", "target": 3, "nodeX": 3820.0, "nodeY": 386.0, "timerMax": 18.0, "chapterIndex": 2 },
  { "id": "room_5", "x": 4500.0, "w": 480.0, "type": "duet", "target": 8, "nodeX": 4740.0, "nodeY": 390.0, "visualTag": "pastoral", "visualLock": true, "timerMax": 18.0, "chapterIndex": 3 },
  { "id": "room_6", "x": 5400.0, "w": 480.0, "type": "hunt", "target": 8, "nodeX": 5640.0, "nodeY": 386.0, "timerMax": 18.0, "chapterIndex": 3 },
  { "id": "room_7", "x": 6400.0, "w": 480.0, "type": "weave", "target": 8, "nodeX": 6640.0, "nodeY": 388.0, "visualTag": "tech", "visualLock": true, "timerMax": 18.0, "chapterIndex": 4 },
  { "id": "room_8", "x": 7300.0, "w": 500.0, "type": "escort", "target": 8, "nodeX": 7560.0, "nodeY": 390.0, "visualTag": "pastoral", "visualLock": true, "timerMax": 18.0, "chapterIndex": 5 },
  { "id": "room_9", "x": 8400.0, "w": 520.0, "type": "gauntlet", "target": 6, "visualTag": "tech", "visualLock": true, "nodeX": null, "nodeY": null, "timerMax": 18.0, "chapterIndex": 6 },
  { "id": "room_10", "x": 11420.0, "w": 560.0, "type": "trail", "target": 10, "nodeX": 11640.0, "nodeY": 392.0, "visualTag": "pastoral", "visualLock": true, "timerMax": 18.0, "chapterIndex": 7 },
  { "id": "room_11", "x": 12160.0, "w": 520.0, "type": "drift", "target": 9, "nodeX": 12340.0, "nodeY": 388.0, "visualTag": "tech", "visualLock": true, "timerMax": 18.0, "chapterIndex": 7 },
  { "id": "room_12", "x": 12840.0, "w": 520.0, "type": "purge", "target": 9, "visualTag": "afterglow", "visualLock": true, "nodeX": null, "nodeY": null, "timerMax": 18.0, "chapterIndex": 7 },
  { "id": "room_13", "x": 13420.0, "w": 480.0, "type": "sprint", "target": 8, "nodeX": 13620.0, "nodeY": 384.0, "visualTag": "afterglow", "visualLock": true, "timerMax": 18.0, "chapterIndex": 7 }
]

var rooms: Array = []
var active_room: Dictionary = {}
var player_context := {
  "x": 0.0,
  "y": 0.0,
  "vx": 0.0,
  "vy": 0.0,
  "actionOn": false
}

signal room_started(room)
signal room_completed(room)
signal room_failed(room)

func _init() -> void:
  _reset_rooms()

func _ready() -> void:
  if rooms.is_empty():
    _reset_rooms()

func update(dt: float, player_x: float, on_relay_action: bool) -> void:
  player_context["x"] = player_x
  active_room = {}
  for room in rooms:
    if bool(room.get("done", false)):
      continue
    var left: float = float(room.get("x", 0.0))
    var right: float = left + float(room.get("w", 0.0))
    var in_room: bool = player_x >= left + 20.0 and player_x <= right - 20.0
    if in_room and not bool(room.get("active", false)) and not bool(room.get("started", false)):
      room["active"] = true
      room["started"] = true
      room["progress"] = 0.0
      room["timer"] = float(room.get("timerMax", 18.0))
      _init_room_mode(room)
      emit_signal("room_started", room)
    if bool(room.get("active", false)):
      active_room = room
      room["modeClock"] = float(room.get("modeClock", 0.0)) + dt
      room["timer"] = max(0.0, float(room.get("timer", 0.0)) - dt)
      if float(room.get("timer", 0.0)) <= 0.0:
        if str(room.get("type", "")) in ["hunt", "cipher", "duet", "trail", "weave", "escort", "drift", "sprint", "gauntlet", "purge"]:
          _tick_room_progress(room, dt, on_relay_action)
          if bool(room.get("done", false)):
            continue
          if float(room.get("timer", 0.0)) > 0.0:
            continue
          if str(room.get("type", "")) in ["gauntlet", "purge"]:
            continue
        room["done"] = true
        room["active"] = false
        emit_signal("room_failed", room)
        continue
      _tick_room_progress(room, dt, on_relay_action)

func add_kill() -> void:
  if active_room.is_empty():
    return
  var room_type := str(active_room.get("type", ""))
  if room_type == "purge":
    active_room["progress"] = float(active_room.get("progress", 0.0)) + 1.0
    if _room_passed(active_room):
      _complete_room(active_room)
  elif room_type == "gauntlet":
    var need: float = float(max(2, int(active_room.get("gauntletNeed", active_room.get("target", 2)))))
    active_room["progress"] = min(need, float(active_room.get("progress", 0.0)) + 1.0)
    if _room_passed(active_room):
      _complete_room(active_room)

func set_player_context(x: float, y: float, vx: float, vy: float, action_on: bool = false) -> void:
  player_context["x"] = x
  player_context["y"] = y
  player_context["vx"] = vx
  player_context["vy"] = vy
  player_context["actionOn"] = action_on

func trigger_active_room_interaction() -> void:
  if active_room.is_empty():
    return
  if not bool(active_room.get("active", false)):
    return
  match str(active_room.get("type", "")):
    "seal":
      _trigger_seal_interaction(active_room)
    "relay":
      _trigger_relay_interaction(active_room)
    "cipher":
      _trigger_cipher_interaction(active_room)
    "duet":
      _trigger_duet_interaction(active_room)
    "hunt":
      _trigger_hunt_interaction(active_room)
    "weave":
      _trigger_weave_interaction(active_room)
    "escort":
      _trigger_escort_interaction(active_room)
    "trail":
      _trigger_trail_interaction(active_room)
    "drift":
      _trigger_drift_interaction(active_room)
    "sprint":
      _trigger_sprint_interaction(active_room)
    _:
      pass

func refresh_active_duet_state() -> Dictionary:
  if active_room.is_empty():
    return {}
  if str(active_room.get("type", "")) != "duet":
    return {}
  _refresh_duet_room_state(active_room)
  var active_pos: Dictionary = _get_duet_active_position(active_room)
  return {
    "activePos": active_pos,
    "distance": _distance(
      _room_player_x(active_room),
      _room_player_y(active_room),
      float(active_pos.get("x", 0.0)),
      float(active_pos.get("y", 0.0))
    ),
    "windowOpen": float(active_room.get("duetWindowOpen", 0.0)) > 0.5
  }

func get_active_escort_distance() -> float:
  if active_room.is_empty():
    return 99999.0
  if str(active_room.get("type", "")) != "escort":
    return 99999.0
  return _distance(
    _room_player_x(active_room),
    _room_player_y(active_room),
    float(active_room.get("escortX", float(active_room.get("x", 0.0)) + 30.0)),
    float(active_room.get("escortY", float(active_room.get("nodeY", 390.0))))
  )

func refresh_active_weave_state() -> Dictionary:
  if active_room.is_empty():
    return {}
  if str(active_room.get("type", "")) != "weave":
    return {}
  _refresh_weave_room_state(active_room)
  var nodes: Array = _get_room_weave_nodes(active_room)
  var active_slot: int = 1 if int(active_room.get("weaveActive", 0)) == 1 else 0
  var nearest_slot := -1
  var nearest_dist := 99999.0
  for i in range(nodes.size()):
    var node: Dictionary = nodes[i]
    var dist: float = _distance(
      _room_player_x(active_room),
      _room_player_y(active_room),
      float(node.get("x", 0.0)),
      float(node.get("y", 0.0))
    )
    if dist < nearest_dist:
      nearest_dist = dist
      nearest_slot = i
  return {
    "nodes": nodes,
    "activeSlot": active_slot,
    "nearestSlot": nearest_slot,
    "nearestDist": nearest_dist,
    "windowOpen": float(active_room.get("weaveWindowOpen", 0.0)) > 0.5
  }

func refresh_active_trail_state() -> Dictionary:
  if active_room.is_empty():
    return {}
  if str(active_room.get("type", "")) != "trail":
    return {}
  _refresh_trail_room_state(active_room)
  var nodes: Array = _get_room_trail_nodes(active_room)
  var expected_slot: int = _get_trail_expected_index(active_room)
  var nearest_slot := -1
  var nearest_dist := 99999.0
  for i in range(nodes.size()):
    var node: Dictionary = nodes[i]
    var dist: float = _distance(
      _room_player_x(active_room),
      _room_player_y(active_room),
      float(node.get("x", 0.0)),
      float(node.get("y", 0.0))
    )
    if dist < nearest_dist:
      nearest_dist = dist
      nearest_slot = i
  return {
    "nodes": nodes,
    "expectedSlot": expected_slot,
    "nearestSlot": nearest_slot,
    "nearestDist": nearest_dist,
    "windowOpen": float(active_room.get("trailWindowOpen", 0.0)) > 0.5
  }

func refresh_active_drift_state() -> Dictionary:
  if active_room.is_empty():
    return {}
  if str(active_room.get("type", "")) != "drift":
    return {}
  _refresh_drift_room_state(active_room)
  var band: Dictionary = _get_room_drift_band(active_room)
  var player_x: float = _room_player_x(active_room)
  var player_y: float = _room_player_y(active_room)
  var near_band: bool = (
    player_x >= float(band.get("x1", 0.0)) - 18.0
    and player_x <= float(band.get("x2", 0.0)) + 18.0
    and absf(player_y - float(band.get("y", 0.0))) < 82.0
  )
  var move_dir := 0
  var vx: float = _room_player_vx(active_room)
  if absf(vx) > 14.0:
    move_dir = 1 if vx > 0.0 else -1
  return {
    "band": band,
    "nearBand": near_band,
    "moveDir": move_dir,
    "driftDir": int(active_room.get("driftDir", 1)),
    "windowOpen": float(active_room.get("driftWindowOpen", 0.0)) > 0.5
  }

func refresh_active_sprint_state() -> Dictionary:
  if active_room.is_empty():
    return {}
  if str(active_room.get("type", "")) != "sprint":
    return {}
  _refresh_sprint_room_state(active_room)
  var nodes: Array = _get_room_sprint_checkpoints(active_room)
  var expected_slot: int = _get_sprint_expected_index(active_room)
  var nearest_slot := -1
  var nearest_dist := 99999.0
  for i in range(nodes.size()):
    var node: Dictionary = nodes[i]
    var dist: float = _distance(
      _room_player_x(active_room),
      _room_player_y(active_room),
      float(node.get("x", 0.0)),
      float(node.get("y", 0.0))
    )
    if dist < nearest_dist:
      nearest_dist = dist
      nearest_slot = i
  return {
    "nodes": nodes,
    "expectedSlot": expected_slot,
    "nearestSlot": nearest_slot,
    "nearestDist": nearest_dist,
    "speedNorm": clamp(absf(_room_player_vx(active_room)) / 330.0, 0.0, 1.2),
    "gateCd": float(active_room.get("sprintGateCd", 0.0)),
    "windowOpen": float(active_room.get("sprintWindowOpen", 0.0)) > 0.5
  }

func _tick_room_progress(room: Dictionary, dt: float, on_relay_action: bool) -> void:
  var room_type := str(room.get("type", ""))
  match room_type:
    "gauntlet":
      _tick_gauntlet_room(room, dt)
    "survive":
      room["progress"] = float(room.get("progress", 0.0)) + dt
    "relay":
      if on_relay_action:
        room["progress"] = float(room.get("progress", 0.0)) + 1.0
    "cipher":
      _tick_cipher_room(room, dt)
    "duet":
      _tick_duet_room(room, dt)
    "hunt":
      _tick_hunt_room(room, dt)
    "weave":
      _tick_weave_room(room, dt)
    "escort":
      _tick_escort_room(room, dt)
    "trail":
      _tick_trail_room(room, dt)
    "drift":
      _tick_drift_room(room, dt)
    "sprint":
      _tick_sprint_room(room, dt)
    _:
      pass
  if _room_passed(room):
    _complete_room(room)

func _complete_room(room: Dictionary) -> void:
  if bool(room.get("done", false)):
    return
  room["done"] = true
  room["active"] = false
  emit_signal("room_completed", room)

func _trigger_seal_interaction(room: Dictionary) -> void:
  var node_x: float = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
  var node_y: float = float(room.get("nodeY", 388.0))
  if _distance(_room_player_x(room), _room_player_y(room), node_x, node_y) >= 72.0:
    return
  room["progress"] = float(room.get("target", 1.0))
  _complete_room(room)

func _trigger_relay_interaction(room: Dictionary) -> void:
  var relay: Dictionary = _get_room_relay_point(room)
  var player_x: float = _room_player_x(room)
  var player_y: float = _room_player_y(room)
  if _distance(player_x, player_y, float(relay.get("x", 0.0)), float(relay.get("y", 0.0))) >= 88.0:
    return
  room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + 1.25)
  room["relayPulse"] = max(float(room.get("relayPulse", 0.0)), 1.2)
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 0.75)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _trigger_cipher_interaction(room: Dictionary) -> void:
  var target: int = max(1, int(room.get("target", 1)))
  var count: int = max(2, target)
  var expected_idx: int = _get_cipher_expected_node_index(room)
  var nodes: Array = []
  for i in range(count):
    nodes.append(_get_room_cipher_node_position(room, i, count))
  var nearest_idx: int = _get_nearest_node_index(nodes, _room_player_x(room), _room_player_y(room), 82.0)
  if nearest_idx < 0:
    return
  if nearest_idx == expected_idx:
    if bool(room.get("cipherWindow", false)) and not _get_cipher_window_open(room):
      var miss_penalty: int = max(1, int(room.get("cipherMissPenalty", 1)))
      var setback: int = max(0, int(room.get("cipherStep", 0)) - miss_penalty)
      room["cipherStep"] = setback
      room["progress"] = float(setback)
      room["cipherPulse"] = max(float(room.get("cipherPulse", 0.0)), 1.2)
      room["cipherWindowPulse"] = max(float(room.get("cipherWindowPulse", 0.0)), 1.08)
      return

    var next_progress: float = min(float(target), float(room.get("progress", 0.0)) + 1.0)
    room["progress"] = next_progress
    room["cipherStep"] = int(floor(next_progress))
    room["cipherPulse"] = max(float(room.get("cipherPulse", 0.0)), 1.25)
    var timer_cost: float = 1.4 if bool(room.get("cipherWindow", false)) else 1.25
    room["timer"] = max(0.0, float(room.get("timer", 0.0)) - timer_cost)
    if bool(room.get("cipherWindow", false)):
      room["cipherWindowPulse"] = max(float(room.get("cipherWindowPulse", 0.0)), 1.05)
    if next_progress >= float(target):
      _complete_room(room)
    return

  var wrong_penalty: int = max(1, int(room.get("cipherMissPenalty", 1)))
  var fallback: float = max(0.0, float(room.get("progress", 0.0)) - float(wrong_penalty))
  room["progress"] = fallback
  room["cipherStep"] = int(floor(fallback))
  room["cipherPulse"] = max(float(room.get("cipherPulse", 0.0)), 1.1)
  if bool(room.get("cipherWindow", false)):
    room["cipherWindowPulse"] = max(float(room.get("cipherWindowPulse", 0.0)), 0.82)

func _trigger_duet_interaction(room: Dictionary) -> void:
  var active_pos: Dictionary = _get_duet_active_position(room)
  if _distance(_room_player_x(room), _room_player_y(room), float(active_pos.get("x", 0.0)), float(active_pos.get("y", 0.0))) >= 88.0:
    return
  if float(room.get("duetWindowOpen", 0.0)) > 0.5:
    room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + 1.35)
    room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 1.2)
    room["duetPulse"] = max(float(room.get("duetPulse", 0.0)), 1.12)
  else:
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 0.6)
    room["duetPulse"] = max(float(room.get("duetPulse", 0.0)), 0.95)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _refresh_duet_room_state(room: Dictionary) -> void:
  var wave: float = sin(float(room.get("modeClock", 0.0)) * float(room.get("duetWindowSpeed", 2.7)) + float(room.get("duetPhase", 0.0)))
  room["duetWindowOpen"] = 1 if wave > float(room.get("duetWindowThreshold", 0.18)) else 0

func _trigger_hunt_interaction(room: Dictionary) -> void:
  _refresh_hunt_room_state(room)
  var targets: Array = _get_room_hunt_targets(room)
  var nearest_idx: int = _get_nearest_node_index(targets, _room_player_x(room), _room_player_y(room), 90.0)
  if nearest_idx < 0:
    return
  var nearest: Dictionary = targets[nearest_idx]
  if not bool(nearest.get("isTrue", true)):
    var decoy_penalty: float = max(0.18, float(room.get("huntDecoyPenalty", 0.5)) * 0.34)
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - decoy_penalty)
    room["huntPulse"] = max(float(room.get("huntPulse", 0.0)), 0.95)
    return
  var windowed: bool = bool(room.get("huntWindowed", false))
  var open: bool = float(room.get("huntWindowOpen", 1.0)) > 0.5
  if windowed and not open:
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 0.22)
    room["huntPulse"] = max(float(room.get("huntPulse", 0.0)), 0.95)
    return

  var gain: float = 1.62 if windowed else 1.45
  room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + gain)
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - (1.05 if windowed else 0.95))
  room["huntPulse"] = max(float(room.get("huntPulse", 0.0)), 1.16)
  room["huntShift"] = max(float(room.get("huntShift", 0.0)), 0.9)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _trigger_weave_interaction(room: Dictionary) -> void:
  var nodes: Array = _get_room_weave_nodes(room)
  var nearest_idx: int = _get_nearest_node_index(nodes, _room_player_x(room), _room_player_y(room), 92.0)
  if nearest_idx < 0:
    return
  var active_slot: int = 1 if int(room.get("weaveActive", 0)) == 1 else 0
  if nearest_idx != active_slot:
    var wrong_penalty: float = max(0.45, float(room.get("weaveWrongPenalty", 0.72)))
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - wrong_penalty)
    room["weaveChain"] = max(0.0, float(room.get("weaveChain", 0.0)) - 1.1)
    room["weavePulse"] = max(float(room.get("weavePulse", 0.0)), 1.06)
    return
  if float(room.get("weaveWindowOpen", 1.0)) <= 0.5:
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 0.2)
    room["weaveChain"] = max(0.0, float(room.get("weaveChain", 0.0)) - 0.45)
    room["weavePulse"] = max(float(room.get("weavePulse", 0.0)), 0.94)
    return

  var chain: float = clamp(float(room.get("weaveChain", 0.0)), 0.0, 8.0)
  var gain: float = 1.42 + min(0.82, chain * 0.12)
  room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + gain)
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 1.02)
  room["weaveChain"] = clamp(chain + 1.3, 0.0, 8.0)
  room["weavePulse"] = max(float(room.get("weavePulse", 0.0)), 1.14)
  room["weaveSwap"] = max(float(room.get("weaveSwap", 0.0)), 0.86)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _trigger_escort_interaction(room: Dictionary) -> void:
  if _distance(_room_player_x(room), _room_player_y(room), float(room.get("escortX", float(room.get("x", 0.0)) + 30.0)), float(room.get("escortY", float(room.get("nodeY", 390.0)))) ) >= 96.0:
    return
  room["escortStability"] = clamp(float(room.get("escortStability", 0.0)) + 18.0, 0.0, 100.0)
  var next_x: float = float(room.get("escortX", float(room.get("x", 0.0)) + 30.0)) + 22.0
  room["escortX"] = clamp(next_x, float(room.get("x", 0.0)) + 30.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
  var route_ratio: float = clamp((float(room.get("escortX", 0.0)) - (float(room.get("x", 0.0)) + 30.0)) / max(18.0, float(room.get("w", 0.0)) - 64.0), 0.0, 1.0)
  room["progress"] = clamp(route_ratio * float(room.get("target", 1.0)), 0.0, float(room.get("target", 1.0)))
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 0.7)
  room["escortPulse"] = max(float(room.get("escortPulse", 0.0)), 1.1)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _trigger_trail_interaction(room: Dictionary) -> void:
  var player_x: float = _room_player_x(room)
  var player_y: float = _room_player_y(room)
  var nodes: Array = _get_room_trail_nodes(room)
  var expected_idx: int = _get_trail_expected_index(room)
  var nearest_idx: int = _get_nearest_node_index(nodes, player_x, player_y, 92.0)
  if nearest_idx < 0:
    return
  if nearest_idx != expected_idx:
    var miss_penalty: float = max(0.45, float(room.get("trailMissPenalty", 0.75)))
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - miss_penalty)
    room["trailStep"] = max(0, int(room.get("trailStep", 0)) - 1)
    room["trailChain"] = max(0.0, float(room.get("trailChain", 0.0)) - 1.2)
    room["trailPulse"] = max(float(room.get("trailPulse", 0.0)), 1.02)
    return
  if float(room.get("trailWindowOpen", 1.0)) <= 0.5:
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 0.18)
    room["trailChain"] = max(0.0, float(room.get("trailChain", 0.0)) - 0.5)
    room["trailPulse"] = max(float(room.get("trailPulse", 0.0)), 0.95)
    return

  var chain: float = clamp(float(room.get("trailChain", 0.0)), 0.0, 9.0)
  var gain: float = 1.36 + min(0.86, chain * 0.1)
  room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + gain)
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 0.98)
  room["trailStep"] = max(0, int(room.get("trailStep", 0)) + 1)
  room["trailChain"] = clamp(chain + 1.28, 0.0, 9.0)
  room["trailPulse"] = max(float(room.get("trailPulse", 0.0)), 1.16)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _trigger_drift_interaction(room: Dictionary) -> void:
  var player_x: float = _room_player_x(room)
  var player_y: float = _room_player_y(room)
  var band: Dictionary = _get_room_drift_band(room)
  var near_band: bool = player_x >= float(band.get("x1", 0.0)) - 18.0 and player_x <= float(band.get("x2", 0.0)) + 18.0 and absf(player_y - float(band.get("y", 0.0))) < 82.0
  if not near_band:
    return
  var vx: float = _room_player_vx(room)
  var move_dir: int = 0
  if absf(vx) > 14.0:
    move_dir = 1 if vx > 0.0 else -1
  if move_dir == 0:
    return
  if move_dir != int(room.get("driftDir", 1)):
    var wrong_penalty: float = max(0.42, float(room.get("driftWrongPenalty", 0.72)))
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - wrong_penalty)
    room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - 1.2)
    room["driftPulse"] = max(float(room.get("driftPulse", 0.0)), 1.04)
    return
  if float(room.get("driftWindowOpen", 1.0)) <= 0.5:
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 0.16)
    room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - 0.5)
    room["driftPulse"] = max(float(room.get("driftPulse", 0.0)), 0.95)
    return

  var chain: float = clamp(float(room.get("driftChain", 0.0)), 0.0, 9.0)
  var gain: float = 1.42 + min(0.88, chain * 0.1)
  room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + gain)
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 0.98)
  room["driftChain"] = clamp(chain + 1.26, 0.0, 9.0)
  room["driftPulse"] = max(float(room.get("driftPulse", 0.0)), 1.16)
  room["driftSwap"] = max(float(room.get("driftSwap", 0.0)), 0.84)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _trigger_sprint_interaction(room: Dictionary) -> void:
  var player_x: float = _room_player_x(room)
  var player_y: float = _room_player_y(room)
  var nodes: Array = _get_room_sprint_checkpoints(room)
  var expected_idx: int = _get_sprint_expected_index(room)
  var nearest_idx: int = _get_nearest_node_index(nodes, player_x, player_y, 94.0)
  if nearest_idx < 0:
    return
  if nearest_idx != expected_idx:
    var wrong_penalty: float = max(0.4, float(room.get("sprintWrongPenalty", 0.66)))
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - wrong_penalty)
    room["sprintChain"] = max(0.0, float(room.get("sprintChain", 0.0)) - 1.2)
    room["sprintPulse"] = max(float(room.get("sprintPulse", 0.0)), 1.05)
    return
  var speed_norm: float = clamp(absf(_room_player_vx(room)) / 330.0, 0.0, 1.2)
  if speed_norm < 0.15:
    return
  if float(room.get("sprintGateCd", 0.0)) > 0.0:
    return
  if float(room.get("sprintWindowOpen", 1.0)) <= 0.5:
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 0.12)
    room["sprintChain"] = max(0.0, float(room.get("sprintChain", 0.0)) - 0.45)
    room["sprintPulse"] = max(float(room.get("sprintPulse", 0.0)), 0.96)
    return

  var chain: float = clamp(float(room.get("sprintChain", 0.0)), 0.0, 10.0)
  var gain: float = 1.52 + min(0.96, chain * 0.11)
  room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + gain)
  room["timer"] = max(0.0, float(room.get("timer", 0.0)) - 1.08)
  room["sprintIdx"] = max(0, int(room.get("sprintIdx", 0)) + 1)
  if int(room.get("sprintIdx", 0)) >= max(3, int(room.get("sprintCheckCount", 3))):
    room["sprintIdx"] = 0
    room["sprintLap"] = max(0, int(room.get("sprintLap", 0)) + 1)
    room["progress"] = min(float(room.get("target", 1.0)), float(room.get("progress", 0.0)) + 0.88 + min(0.54, chain * 0.08))
  room["sprintChain"] = clamp(chain + 1.32, 0.0, 10.0)
  room["sprintGateCd"] = 0.2
  room["sprintPulse"] = max(float(room.get("sprintPulse", 0.0)), 1.2)
  if float(room.get("progress", 0.0)) >= float(room.get("target", 1.0)):
    _complete_room(room)

func _room_passed(room: Dictionary) -> bool:
  match str(room.get("type", "")):
    "gauntlet":
      var need: float = float(max(2, int(room.get("gauntletNeed", room.get("target", 2)))))
      return float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) >= need
    _:
      return float(room.get("progress", 0.0)) >= float(room.get("target", 1.0))

func _init_room_mode(room: Dictionary) -> void:
  var room_type := str(room.get("type", ""))
  room["modeClock"] = 0.0
  match room_type:
    "purge":
      room["timer"] = 0.0
      room["miniBossSpawned"] = false
    "gauntlet":
      room["gauntletRole"] = _pick_gauntlet_director_role(room)
      var director: Dictionary = _get_gauntlet_director_spec(room)
      room["gauntletNeed"] = max(2, int(round(float(room.get("target", 2)) * float(director.get("needMul", 1.0)))))
      room["timer"] = (8.8 + float(room.get("gauntletNeed", room.get("target", 2))) * 1.75) * float(director.get("timeMul", 1.0))
      room["gauntletTotal"] = float(room.get("timer", 0.0))
      room["spawnCd"] = float(director.get("spawnMin", 0.82)) * 0.9
      room["gauntletPulse"] = 1.02
      room["gauntletHintCd"] = 0.0
    "relay":
      room["relayPulse"] = 1.05
      room["timer"] = 7.4
    "cipher":
      room["cipherStep"] = 0
      room["cipherPulse"] = 1.05
      room["cipherWindowPulse"] = 0.0
      room["cipherRule"] = "forward"
      room["cipherRuleLabel"] = "顺序译码"
      room["cipherRuleShort"] = "顺序"
      room["cipherRuleHint"] = ""
      room["cipherRuleColor"] = "#aee9ff"
      room["cipherRuleIcon"] = "interrupt"
      room["cipherWindow"] = false
      room["cipherWindowPhase"] = 0.0
      room["cipherWindowSpeed"] = 2.9
      room["cipherWindowThreshold"] = 0.16
      room["cipherMissPenalty"] = 1
      room["cipherTimeoutPenalty"] = 1
      room["cipherRewardMul"] = 1.0
      room["cipherOrder"] = _build_cipher_order(int(room.get("target", 0)))
      room["timer"] = 15.4 + float(room.get("target", 0)) * 2.1
      var cipher_rule: Dictionary = _get_cipher_rule_spec(room)
      var cipher_seed: int = int(cipher_rule.get("seed", 0))
      room["cipherRule"] = str(cipher_rule.get("id", "forward"))
      room["cipherRuleLabel"] = str(cipher_rule.get("label", room.get("cipherRuleLabel", "")))
      room["cipherRuleShort"] = str(cipher_rule.get("shortLabel", room.get("cipherRuleShort", "")))
      room["cipherRuleHint"] = str(cipher_rule.get("hint", room.get("cipherRuleHint", "")))
      room["cipherRuleColor"] = str(cipher_rule.get("color", room.get("cipherRuleColor", "#aee9ff")))
      room["cipherRuleIcon"] = str(cipher_rule.get("icon", room.get("cipherRuleIcon", "interrupt")))
      room["cipherMissPenalty"] = int(cipher_rule.get("missPenalty", room.get("cipherMissPenalty", 1)))
      room["cipherTimeoutPenalty"] = int(cipher_rule.get("timeoutPenalty", room.get("cipherTimeoutPenalty", 1)))
      room["cipherRewardMul"] = float(cipher_rule.get("rewardMul", room.get("cipherRewardMul", 1.0)))
      room["cipherOrder"] = _build_cipher_order(
        int(room.get("target", 0)),
        str(cipher_rule.get("orderMode", "forward")),
        int(cipher_rule.get("variant", 0))
      )
      room["cipherWindow"] = bool(cipher_rule.get("window", false))
      room["cipherWindowPhase"] = fposmod(float(cipher_seed) * 0.73, TAU)
      room["cipherWindowSpeed"] = float(cipher_rule.get("windowSpeed", room.get("cipherWindowSpeed", 2.9)))
      room["cipherWindowThreshold"] = float(cipher_rule.get("windowThreshold", room.get("cipherWindowThreshold", 0.16)))
      room["timer"] = (15.4 + float(room.get("target", 0)) * 2.1) * float(cipher_rule.get("timeMul", 1.0))
      room["progress"] = 0.0
      room["cipherHintCd"] = 0.0
      room["cipherWindowPulse"] = 0.85 if bool(room.get("cipherWindow", false)) else 0.0
    "duet":
      room["duetPhase"] = 1.2
      room["duetSwap"] = 2.4
      room["duetActive"] = 0
      room["duetPulse"] = 1.05
      room["duetHintCd"] = 0.0
      room["duetWindowOpen"] = 1
      room["duetWindowSpeed"] = 2.7
      room["duetWindowThreshold"] = 0.18
      room["duetX1"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.34)) - max(40.0, float(room.get("w", 0.0)) * 0.12)
      room["duetY1"] = float(room.get("nodeY", 386.0))
      room["duetX2"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.66)) + max(40.0, float(room.get("w", 0.0)) * 0.12)
      room["duetY2"] = float(room.get("nodeY", 386.0))
      room["duetTotal"] = 14.8 + float(room.get("target", 0)) * 1.7
      room["timer"] = float(room["duetTotal"])
    "hunt":
      room["huntMode"] = "trace"
      room["huntLabel"] = "定轨追猎"
      room["huntShort"] = "定轨"
      room["huntHint"] = ""
      room["huntWindowed"] = false
      room["huntWindowOpen"] = 1
      room["huntWindowSpeed"] = 2.95
      room["huntWindowThreshold"] = 0.16
      room["huntTrueIndex"] = 0
      room["huntDecoyPhase"] = 1.2
      room["huntDecoyAmp"] = max(40.0, float(room.get("w", 0.0)) * 0.2)
      room["huntGainBase"] = 0.66
      room["huntGainAction"] = 0.9
      room["huntEdgeGain"] = 0.14
      room["huntFarLoss"] = 0.055
      room["huntTimeoutPenalty"] = 0.75
      room["huntDecoyPenalty"] = 0.5
      room["huntRewardMul"] = 1.1
      room["huntSpawnMin"] = 1.05
      room["huntSpawnMax"] = 1.72
      room["huntTotal"] = 15.2 + float(room.get("target", 0)) * 1.48
      room["timer"] = float(room["huntTotal"])
      room["huntShift"] = 1.1
      room["huntBaseX"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
      room["huntBaseY"] = float(room.get("nodeY", 386.0))
      room["huntAmp"] = max(50.0, float(room.get("w", 0.0)) * 0.24)
      room["huntSpeed"] = 1.84
      room["huntPhase"] = 1.2
      room["huntX"] = float(room["huntBaseX"])
      room["huntY"] = float(room["huntBaseY"])
      room["huntPulse"] = 1.08
      room["huntHintCd"] = 0.0
      var hunt_spec_override: Dictionary = _get_hunt_mode_spec(_pick_room_hunt_mode(room))
      room["huntMode"] = str(hunt_spec_override.get("id", "trace"))
      room["huntLabel"] = str(hunt_spec_override.get("label", room.get("huntLabel", "")))
      room["huntShort"] = str(hunt_spec_override.get("short", room.get("huntShort", "")))
      room["huntHint"] = str(hunt_spec_override.get("hint", room.get("huntHint", "")))
      room["huntWindowed"] = bool(hunt_spec_override.get("windowed", false))
      room["huntWindowOpen"] = 0 if bool(room.get("huntWindowed", false)) else 1
      room["huntWindowSpeed"] = float(hunt_spec_override.get("windowSpeed", 2.95))
      room["huntWindowThreshold"] = float(hunt_spec_override.get("windowThreshold", 0.16))
      room["huntGainBase"] = float(hunt_spec_override.get("gainBase", room.get("huntGainBase", 0.68)))
      room["huntGainAction"] = float(hunt_spec_override.get("gainAction", room.get("huntGainAction", 0.9)))
      room["huntEdgeGain"] = float(hunt_spec_override.get("edgeGain", room.get("huntEdgeGain", 0.14)))
      room["huntFarLoss"] = float(hunt_spec_override.get("farLoss", room.get("huntFarLoss", 0.052)))
      room["huntTimeoutPenalty"] = float(hunt_spec_override.get("timeoutPenalty", room.get("huntTimeoutPenalty", 0.68)))
      room["huntDecoyPenalty"] = float(hunt_spec_override.get("decoyPenalty", room.get("huntDecoyPenalty", 0.45)))
      room["huntRewardMul"] = float(hunt_spec_override.get("rewardMul", room.get("huntRewardMul", 1.08)))
      room["huntSpawnMin"] = float(hunt_spec_override.get("spawnMin", room.get("huntSpawnMin", 1.08)))
      room["huntSpawnMax"] = float(hunt_spec_override.get("spawnMax", room.get("huntSpawnMax", 1.72)))
      room["huntTotal"] = (15.2 + float(room.get("target", 0)) * 1.48) * (0.96 if str(room.get("huntMode", "")) == "burst" else 1.0)
      room["timer"] = float(room["huntTotal"])
      room["huntShift"] = float(hunt_spec_override.get("shiftMin", 1.9))
      room["huntAmp"] = max(50.0, float(room.get("w", 0.0)) * 0.24) * float(hunt_spec_override.get("ampMul", 1.0))
      room["huntSpeed"] = float(hunt_spec_override.get("speedMin", 1.45))
    "weave":
      room["weaveTotal"] = 14.6 + float(room.get("target", 0)) * 1.36
      room["timer"] = float(room["weaveTotal"])
      room["weaveX"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
      room["weaveY"] = float(room.get("nodeY", 388.0))
      room["weaveOffset"] = max(56.0, float(room.get("w", 0.0)) * 0.18)
      room["weaveSpeed"] = 1.9
      room["weavePhase"] = 1.2
      room["weaveActive"] = 0
      room["weaveSwap"] = 1.4
      room["weavePulse"] = 1.05
      room["weaveHintCd"] = 0.0
      room["weaveWindowOpen"] = 1
      room["weaveWindowSpeed"] = 2.9
      room["weaveWindowThreshold"] = 0.14
      room["weaveChain"] = 0.0
      room["weaveWrongPenalty"] = 0.72
      room["weaveTimeoutPenalty"] = 0.95
      room["weaveRewardMul"] = 1.1
    "escort":
      room["timer"] = 18.6 + float(room.get("target", 0)) * 1.45
      room["spawnCd"] = 0.78
      room["escortX"] = float(room.get("x", 0.0)) + 30.0
      room["escortY"] = float(room.get("nodeY", 390.0))
      room["escortStability"] = 100.0
      room["escortPulse"] = 1.05
      room["escortHintCd"] = 0.0
    "trail":
      room["trailTotal"] = 15.0 + float(room.get("target", 0)) * 1.32
      room["timer"] = float(room["trailTotal"])
      room["trailX"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
      room["trailY"] = float(room.get("nodeY", 388.0))
      room["trailSpread"] = max(50.0, float(room.get("w", 0.0)) * 0.22)
      room["trailCount"] = 3
      room["trailStep"] = 0
      room["trailWindowSpeed"] = 2.7
      room["trailWindowThreshold"] = 0.12
      room["trailWindowOpen"] = 1
      room["trailRouteSpeed"] = 1.45
      room["trailPhase"] = 1.2
      room["trailChain"] = 0.0
      room["trailMissPenalty"] = 0.75
      room["trailTimeoutPenalty"] = 0.92
      room["trailRewardMul"] = 1.1
      room["trailPulse"] = 1.04
    "drift":
      room["driftTotal"] = 14.8 + float(room.get("target", 0)) * 1.28
      room["timer"] = float(room["driftTotal"])
      room["driftX"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
      room["driftY"] = float(room.get("nodeY", 388.0))
      room["driftSpan"] = max(52.0, float(room.get("w", 0.0)) * 0.2)
      room["driftDir"] = 1
      room["driftSwap"] = 1.35
      room["driftWindowSpeed"] = 2.8
      room["driftWindowThreshold"] = 0.12
      room["driftWindowOpen"] = 1
      room["driftLaneSpeed"] = 1.5
      room["driftPhase"] = 1.2
      room["driftChain"] = 0.0
      room["driftWrongPenalty"] = 0.72
      room["driftTimeoutPenalty"] = 0.92
      room["driftRewardMul"] = 1.1
      room["driftPulse"] = 1.04
    "sprint":
      room["sprintTotal"] = 15.6 + float(room.get("target", 0)) * 1.22
      room["timer"] = float(room["sprintTotal"])
      room["sprintX"] = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
      room["sprintY"] = float(room.get("nodeY", 388.0))
      room["sprintSpread"] = max(62.0, float(room.get("w", 0.0)) * 0.24)
      room["sprintCheckCount"] = 3
      room["sprintIdx"] = 0
      room["sprintLap"] = 0
      room["sprintLaps"] = max(2, int(round(float(room.get("target", 8)) * 0.26)))
      room["sprintWindowSpeed"] = 2.86
      room["sprintWindowThreshold"] = 0.1
      room["sprintWindowOpen"] = 1
      room["sprintTrackSpeed"] = 1.42
      room["sprintPhase"] = 1.2
      room["sprintChain"] = 0.0
      room["sprintGateCd"] = 0.0
      room["sprintWrongPenalty"] = 0.66
      room["sprintTimeoutPenalty"] = 0.9
      room["sprintRewardMul"] = 1.14
      room["sprintPulse"] = 1.08
    _:
      pass

func _reset_rooms() -> void:
  rooms.clear()
  for def in ROOM_DEFS:
    var room: Dictionary = def.duplicate(true)
    room["active"] = false
    room["started"] = false
    room["done"] = false
    room["progress"] = 0.0
    room["timer"] = float(room.get("timerMax", 18.0))
    rooms.append(room)

func _build_cipher_order(target: int, mode: String = "forward", variant: int = 0) -> Array:
  var count: int = max(2, target)
  var order: Array = []
  if mode == "reverse":
    for i in range(count - 1, -1, -1):
      order.append(i)
    return order
  if mode == "zigzag":
    var left := 0
    var right := count - 1
    var pick_left := true
    while left <= right:
      if pick_left:
        order.append(left)
        left += 1
      else:
        order.append(right)
        right -= 1
      pick_left = not pick_left
    return order
  if mode == "skip" or mode == "parity":
    var start: int = abs(variant) % 2
    for i in range(start, count, 2):
      order.append(i)
    for i in range(1 - start, count, 2):
      order.append(i)
    return order
  if mode == "window":
    var inner_mode := "zigzag" if abs(variant) % 2 == 0 else "parity"
    return _build_cipher_order(count, inner_mode, variant)
  for i in range(count):
    order.append(i)
  return order

func _get_cipher_rule_spec(room: Dictionary) -> Dictionary:
  var chapter_idx: int = clamp(int(room.get("chapterIndex", 0)), 0, 7)
  var seed: int = abs(int(float(room.get("x", 0.0)) * 0.013 + float(room.get("w", 0.0)) * 0.009 + float(chapter_idx) * 17.0))
  if chapter_idx <= 1:
    return {
      "seed": seed,
      "id": "forward",
      "orderMode": "forward",
      "variant": 0,
      "label": "顺序译码",
      "shortLabel": "顺序",
      "hint": "按从左到右顺序激活节点。",
      "icon": "interrupt",
      "color": "#aee9ff",
      "missPenalty": 1,
      "timeoutPenalty": 1,
      "timeMul": 1.08,
      "rewardMul": 1.0,
      "window": false,
      "windowSpeed": 2.4,
      "windowThreshold": 0.24
    }
  if chapter_idx == 2:
    return {
      "seed": seed,
      "id": "reverse",
      "orderMode": "reverse",
      "variant": seed % 2,
      "label": "逆序译码",
      "shortLabel": "逆序",
      "hint": "按从右到左顺序激活节点。",
      "icon": "dodge",
      "color": "#bde4ff",
      "missPenalty": 1,
      "timeoutPenalty": 1,
      "timeMul": 1.02,
      "rewardMul": 1.04,
      "window": false,
      "windowSpeed": 2.45,
      "windowThreshold": 0.24
    }
  if chapter_idx == 3:
    return {
      "seed": seed,
      "id": "zigzag",
      "orderMode": "zigzag",
      "variant": seed % 2,
      "label": "折返译码",
      "shortLabel": "折返",
      "hint": "左右交替激活高亮节点。",
      "icon": "zone",
      "color": "#c7d6ff",
      "missPenalty": 1,
      "timeoutPenalty": 1,
      "timeMul": 0.98,
      "rewardMul": 1.08,
      "window": false,
      "windowSpeed": 2.5,
      "windowThreshold": 0.24
    }
  if chapter_idx == 4:
    return {
      "seed": seed,
      "id": "skip",
      "orderMode": "skip",
      "variant": seed % 2,
      "label": "跳码译码",
      "shortLabel": "跳码",
      "hint": "按隔位顺序激活节点（奇偶分组）。",
      "icon": "clear",
      "color": "#bfe7ff",
      "missPenalty": 1,
      "timeoutPenalty": 1,
      "timeMul": 0.96,
      "rewardMul": 1.11,
      "window": false,
      "windowSpeed": 2.55,
      "windowThreshold": 0.24
    }
  if chapter_idx == 5:
    var even_first: bool = seed % 2 == 0
    return {
      "seed": seed,
      "id": "parity",
      "orderMode": "parity",
      "variant": seed % 2,
      "label": "奇偶译码·偶先" if even_first else "奇偶译码·奇先",
      "shortLabel": "偶先" if even_first else "奇先",
      "hint": "先激活偶数位，再激活奇数位。" if even_first else "先激活奇数位，再激活偶数位。",
      "icon": "interrupt",
      "color": "#ace7ff",
      "missPenalty": 1,
      "timeoutPenalty": 1,
      "timeMul": 0.95,
      "rewardMul": 1.13,
      "window": false,
      "windowSpeed": 2.6,
      "windowThreshold": 0.24
    }
  return {
    "seed": seed,
    "id": "window",
    "orderMode": "window",
    "variant": seed % 2,
    "label": "脉冲窗译码",
    "shortLabel": "脉冲窗",
    "hint": "在节点脉冲开窗时激活当前节点。",
    "icon": "zone",
    "color": "#9fe8ff",
    "missPenalty": 1,
    "timeoutPenalty": 1,
    "timeMul": 0.95,
    "rewardMul": 1.2,
    "window": true,
    "windowSpeed": 2.95,
    "windowThreshold": 0.16
  }

func _tick_cipher_room(room: Dictionary, dt: float) -> void:
  var target: float = float(room.get("target", 1.0))
  room["progress"] = clamp(float(room.get("cipherStep", room.get("progress", 0.0))), 0.0, target)
  room["cipherHintCd"] = max(0.0, float(room.get("cipherHintCd", 0.0)) - dt)
  if bool(room.get("cipherWindow", false)):
    var window_open: bool = _get_cipher_window_open(room)
    room["cipherWindowPulse"] = max(float(room.get("cipherWindowPulse", 0.0)), 0.9 if window_open else 0.35)
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < target:
    var timeout_penalty: int = max(1, int(room.get("cipherTimeoutPenalty", 1)))
    var setback: int = max(0, int(room.get("cipherStep", 0)) - timeout_penalty)
    room["timer"] = 7.2 + target * 0.95
    room["cipherStep"] = setback
    room["progress"] = float(setback)
    room["cipherPulse"] = max(float(room.get("cipherPulse", 0.0)), 1.12)

func _tick_duet_room(room: Dictionary, dt: float) -> void:
  room["duetSwap"] = max(0.0, float(room.get("duetSwap", 0.0)) - dt)
  if float(room.get("duetSwap", 0.0)) <= 0.0:
    room["duetSwap"] = 2.35
    room["duetActive"] = 1 if int(room.get("duetActive", 0)) == 0 else 0
    room["duetPulse"] = max(float(room.get("duetPulse", 0.0)), 0.95)
  var wave: float = sin(float(room.get("modeClock", 0.0)) * float(room.get("duetWindowSpeed", 2.7)) + float(room.get("duetPhase", 0.0)))
  room["duetWindowOpen"] = 1 if wave > float(room.get("duetWindowThreshold", 0.18)) else 0
  var active_pos: Dictionary = _get_duet_active_position(room)
  var dist: float = _distance(_room_player_x(room), _room_player_y(room), float(active_pos.get("x", 0.0)), float(active_pos.get("y", 0.0)))
  var gain := 0.0
  if dist < 92.0:
    gain += dt * (0.86 if float(room.get("duetWindowOpen", 0.0)) > 0.5 else 0.32)
  else:
    gain -= dt * 0.07
  room["progress"] = clamp(float(room.get("progress", 0.0)) + gain, 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = 6.2 + float(room.get("target", 1.0)) * 0.6
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - 1.0)
    room["duetPulse"] = max(float(room.get("duetPulse", 0.0)), 1.05)

func _tick_hunt_room(room: Dictionary, dt: float) -> void:
  var hunt_spec: Dictionary = _get_hunt_mode_spec(str(room.get("huntMode", "trace")))
  var clock: float = float(room.get("modeClock", 0.0))
  room["huntShift"] = max(0.0, float(room.get("huntShift", 0.0)) - dt)
  if float(room.get("huntShift", 0.0)) <= 0.0:
    room["huntShift"] = float(hunt_spec.get("shiftMin", 1.9))
    room["huntBaseX"] = clamp(float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
    room["huntBaseY"] = float(room.get("nodeY", 386.0))
    room["huntAmp"] = max(44.0, min(112.0, float(room.get("w", 0.0)) * 0.24)) * float(hunt_spec.get("ampMul", 1.0))
    room["huntSpeed"] = float(hunt_spec.get("speedMin", 1.45))
    if bool(hunt_spec.get("twin", false)):
      room["huntTrueIndex"] = 1 if int(room.get("huntTrueIndex", 0)) == 0 else 0
    room["huntDecoyPhase"] = float(room.get("huntDecoyPhase", 1.2)) + 1.4
    room["huntPulse"] = max(float(room.get("huntPulse", 0.0)), 1.06)
  var base_x: float = float(room.get("huntBaseX", room.get("nodeX", 0.0)))
  var base_y: float = float(room.get("huntBaseY", room.get("nodeY", 386.0)))
  var amp: float = float(room.get("huntAmp", 56.0))
  var speed: float = float(room.get("huntSpeed", 1.84))
  var phase: float = float(room.get("huntPhase", 0.0))
  room["huntX"] = base_x + sin(clock * speed + phase) * amp
  room["huntY"] = base_y + sin(clock * (speed * 1.9) + phase * 0.65) * 14.0
  if bool(room.get("huntWindowed", false)):
    var wave: float = sin(
      clock * float(room.get("huntWindowSpeed", 2.95))
      + phase * 0.72
      + float(room.get("huntTrueIndex", 0)) * 0.9
    )
    room["huntWindowOpen"] = 1 if wave > float(room.get("huntWindowThreshold", 0.16)) else 0
  else:
    room["huntWindowOpen"] = 1
  var hunt_ctx: Dictionary = _build_hunt_context(room)
  var true_target: Dictionary = hunt_ctx.get("trueTarget", {})
  var nearest: Dictionary = hunt_ctx.get("nearest", {})
  var nearest_dist: float = float(hunt_ctx.get("nearestDist", 99999.0))
  var gain := 0.0
  if nearest_dist < 92.0:
    if bool(nearest.get("isTrue", true)):
      var window_mul := 1.0
      if bool(room.get("huntWindowed", false)):
        window_mul = 1.0 if float(room.get("huntWindowOpen", 0.0)) > 0.5 else 0.35
      gain += dt * float(room.get("huntGainBase", 0.68)) * window_mul
    else:
      gain -= dt * float(room.get("huntDecoyPenalty", 0.5)) * 0.34
    room["huntPulse"] = max(float(room.get("huntPulse", 0.0)), 0.86)
  elif nearest_dist < 138.0:
    gain += dt * 0.02
  else:
    gain -= dt * float(room.get("huntFarLoss", 0.052))
  room["progress"] = clamp(float(room.get("progress", 0.0)) + gain, 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = (6.4 + float(room.get("target", 1.0)) * 0.6) * (0.94 if str(room.get("huntMode", "")) == "burst" else 1.0)
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - float(room.get("huntTimeoutPenalty", 0.78)))
    room["huntPulse"] = max(float(room.get("huntPulse", 0.0)), 1.04)

func refresh_active_hunt_state() -> Dictionary:
  if active_room.is_empty():
    return {}
  if str(active_room.get("type", "")) != "hunt":
    return {}
  _refresh_hunt_room_state(active_room)
  return _build_hunt_context(active_room)

func _refresh_hunt_room_state(room: Dictionary) -> void:
  if str(room.get("type", "")) != "hunt":
    return
  var clock: float = float(room.get("modeClock", 0.0))
  var base_x: float = float(room.get("huntBaseX", room.get("nodeX", 0.0)))
  var base_y: float = float(room.get("huntBaseY", room.get("nodeY", 386.0)))
  var amp: float = float(room.get("huntAmp", 56.0))
  var speed: float = float(room.get("huntSpeed", 1.84))
  var phase: float = float(room.get("huntPhase", 0.0))
  room["huntX"] = base_x + sin(clock * speed + phase) * amp
  room["huntY"] = base_y + sin(clock * (speed * 1.9) + phase * 0.65) * 14.0
  if bool(room.get("huntWindowed", false)):
    var wave: float = sin(
      clock * float(room.get("huntWindowSpeed", 2.95))
      + phase * 0.72
      + float(room.get("huntTrueIndex", 0)) * 0.9
    )
    room["huntWindowOpen"] = 1 if wave > float(room.get("huntWindowThreshold", 0.16)) else 0
  else:
    room["huntWindowOpen"] = 1
  var hunt_ctx: Dictionary = _build_hunt_context(room)
  var true_target: Dictionary = hunt_ctx.get("trueTarget", {})
  room["huntX"] = float(true_target.get("x", room.get("huntX", 0.0)))
  room["huntY"] = float(true_target.get("y", room.get("huntY", 0.0)))

func _build_hunt_context(room: Dictionary) -> Dictionary:
  var targets: Array = _get_room_hunt_targets(room)
  var true_target: Dictionary = targets[0] if not targets.is_empty() else {}
  var nearest: Dictionary = targets[0] if not targets.is_empty() else {}
  var nearest_dist := 99999.0
  for target in targets:
    var dist: float = _distance(_room_player_x(room), _room_player_y(room), float(target.get("x", 0.0)), float(target.get("y", 0.0)))
    if dist < nearest_dist:
      nearest_dist = dist
      nearest = target
    if bool(target.get("isTrue", false)):
      true_target = target
  return {
    "targets": targets,
    "trueTarget": true_target,
    "nearest": nearest,
    "nearestDist": nearest_dist
  }

func _tick_weave_room(room: Dictionary, dt: float) -> void:
  room["weaveHintCd"] = max(0.0, float(room.get("weaveHintCd", 0.0)) - dt)
  room["spawnCd"] = max(0.0, float(room.get("spawnCd", 0.0)) - dt)
  room["weaveSwap"] = max(0.0, float(room.get("weaveSwap", 0.0)) - dt)
  if float(room.get("weaveSwap", 0.0)) <= 0.0:
    room["weaveSwap"] = 1.25
    room["weaveActive"] = 1 if int(room.get("weaveActive", 0)) == 0 else 0
    room["weavePulse"] = max(float(room.get("weavePulse", 0.0)), 0.98)
    room["weaveChain"] = max(0.0, float(room.get("weaveChain", 0.0)) - 0.45)
  var active_slot: int = 1 if int(room.get("weaveActive", 0)) == 1 else 0
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("weaveWindowSpeed", 2.9))
    + float(room.get("weavePhase", 0.0)) * 0.9
    + float(active_slot) * 1.12
  )
  room["weaveWindowOpen"] = 1 if wave > float(room.get("weaveWindowThreshold", 0.14)) else 0
  var nodes: Array = _get_room_weave_nodes(room)
  var active_node: Dictionary = nodes[active_slot]
  var idle_node: Dictionary = nodes[0 if active_slot == 1 else 1]
  var d_active: float = _distance(_room_player_x(room), _room_player_y(room), float(active_node.get("x", 0.0)), float(active_node.get("y", 0.0)))
  var d_idle: float = _distance(_room_player_x(room), _room_player_y(room), float(idle_node.get("x", 0.0)), float(idle_node.get("y", 0.0)))
  var action_on: bool = _room_player_action_on(room)
  var gain := 0.0
  if d_active < 92.0:
    var open_mul: float = 1.0 if float(room.get("weaveWindowOpen", 0.0)) > 0.5 else 0.38
    var chain_gain: float = min(0.44, float(room.get("weaveChain", 0.0)) * 0.06)
    gain += dt * ((0.68 + (0.92 if action_on else 0.0)) * open_mul + chain_gain)
    if action_on and float(room.get("weaveWindowOpen", 0.0)) <= 0.5:
      gain -= dt * 0.08
    room["weavePulse"] = max(float(room.get("weavePulse", 0.0)), 0.92)
    room["weaveChain"] = clamp(
      float(room.get("weaveChain", 0.0)) + dt * (1.8 if action_on and float(room.get("weaveWindowOpen", 0.0)) > 0.5 else 0.52),
      0.0,
      8.0
    )
  elif d_active < 132.0:
    gain += dt * (0.14 if action_on else 0.03)
    room["weaveChain"] = max(0.0, float(room.get("weaveChain", 0.0)) - dt * 0.38)
  else:
    gain -= dt * 0.062
    room["weaveChain"] = max(0.0, float(room.get("weaveChain", 0.0)) - dt * 0.8)
  if d_idle < 88.0 and float(room.get("weaveWindowOpen", 0.0)) <= 0.5 and action_on:
    gain -= dt * 0.14
  room["progress"] = clamp(float(room.get("progress", 0.0)) + gain, 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = 6.6 + float(room.get("target", 1.0)) * 0.56
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - float(room.get("weaveTimeoutPenalty", 0.95)))
    room["weaveChain"] = max(0.0, float(room.get("weaveChain", 0.0)) - 1.4)
    room["weavePulse"] = max(float(room.get("weavePulse", 0.0)), 1.06)

func _refresh_weave_room_state(room: Dictionary) -> void:
  var active_slot: int = 1 if int(room.get("weaveActive", 0)) == 1 else 0
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("weaveWindowSpeed", 2.9))
    + float(room.get("weavePhase", 0.0)) * 0.9
    + float(active_slot) * 1.12
  )
  room["weaveWindowOpen"] = 1 if wave > float(room.get("weaveWindowThreshold", 0.14)) else 0

func _tick_gauntlet_room(room: Dictionary, dt: float) -> void:
  var director: Dictionary = _get_gauntlet_director_spec(room)
  var need: float = float(max(2, int(room.get("gauntletNeed", room.get("target", 2)))))
  room["gauntletNeed"] = int(need)
  room["progress"] = min(float(room.get("progress", 0.0)), need)
  room["spawnCd"] = max(0.0, float(room.get("spawnCd", 0.0)) - dt)
  if float(room.get("spawnCd", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < need:
    var total: float = max(0.5, float(room.get("gauntletTotal", 1.0)))
    var urgency: float = clamp(1.0 - float(room.get("timer", 0.0)) / total, 0.0, 1.0)
    var interval_lerp: float = clamp(
      urgency * 0.7 + (float(room.get("progress", 0.0)) / max(1.0, need)) * 0.3,
      0.0,
      1.0
    )
    var spawn_max: float = float(director.get("spawnMax", 1.34))
    var spawn_min: float = float(director.get("spawnMin", 0.82))
    room["spawnCd"] = clamp(spawn_max + (spawn_min - spawn_max) * interval_lerp, 0.42, 2.2)
    room["gauntletPulse"] = max(float(room.get("gauntletPulse", 0.0)), 1.02)

func _tick_escort_room(room: Dictionary, dt: float) -> void:
  room["escortHintCd"] = max(0.0, float(room.get("escortHintCd", 0.0)) - dt)
  room["spawnCd"] = max(0.0, float(room.get("spawnCd", 0.0)) - dt)
  room["escortY"] = float(room.get("nodeY", 390.0)) + sin(float(room.get("modeClock", 0.0)) * 2.3 + float(room.get("x", 0.0)) * 0.01) * 4.0
  var dist: float = _distance(_room_player_x(room), _room_player_y(room), float(room.get("escortX", float(room.get("x", 0.0)) + 30.0)), float(room.get("escortY", float(room.get("nodeY", 390.0)))))
  var near: bool = dist < 108.0
  var action_on: bool = _room_player_action_on(room)
  var base_speed: float = 34.0 + float(room.get("chapterIndex", 0)) * 4.5 + (11.0 if action_on else 0.0) if near else 8.0
  room["escortX"] = clamp(float(room.get("escortX", float(room.get("x", 0.0)) + 30.0)) + base_speed * dt, float(room.get("x", 0.0)) + 30.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
  if near:
    room["escortStability"] = clamp(float(room.get("escortStability", 100.0)) + dt * (7.0 + (2.4 if action_on else 0.0)), 0.0, 100.0)
  else:
    room["escortStability"] = clamp(float(room.get("escortStability", 100.0)) - dt * 9.4, 0.0, 100.0)
  var route_ratio: float = clamp((float(room.get("escortX", 0.0)) - (float(room.get("x", 0.0)) + 30.0)) / max(18.0, float(room.get("w", 0.0)) - 64.0), 0.0, 1.0)
  room["progress"] = clamp(route_ratio * float(room.get("target", 1.0)), 0.0, float(room.get("target", 1.0)))
  if float(room.get("escortStability", 0.0)) < 24.0:
    room["escortX"] = clamp(float(room.get("escortX", 0.0)) - dt * 28.0, float(room.get("x", 0.0)) + 30.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
    room["escortPulse"] = max(float(room.get("escortPulse", 0.0)), 0.96)
    route_ratio = clamp((float(room.get("escortX", 0.0)) - (float(room.get("x", 0.0)) + 30.0)) / max(18.0, float(room.get("w", 0.0)) - 64.0), 0.0, 1.0)
    room["progress"] = clamp(route_ratio * float(room.get("target", 1.0)), 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = 7.4 + float(room.get("target", 1.0)) * 0.52
    room["escortStability"] = clamp(float(room.get("escortStability", 0.0)) - 22.0, 0.0, 100.0)

func _tick_trail_room(room: Dictionary, dt: float) -> void:
  room["trailHintCd"] = max(0.0, float(room.get("trailHintCd", 0.0)) - dt)
  room["spawnCd"] = max(0.0, float(room.get("spawnCd", 0.0)) - dt)
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("trailWindowSpeed", 2.7))
    + float(room.get("trailPhase", 0.0)) * 0.84
    + float(room.get("trailStep", 0)) * 0.95
  )
  room["trailWindowOpen"] = 1 if wave > float(room.get("trailWindowThreshold", 0.12)) else 0
  var nodes: Array = _get_room_trail_nodes(room)
  var expected_idx: int = _get_trail_expected_index(room)
  var expected_node: Dictionary = nodes[expected_idx]
  var dist: float = _distance(_room_player_x(room), _room_player_y(room), float(expected_node.get("x", 0.0)), float(expected_node.get("y", 0.0)))
  var action_on: bool = _room_player_action_on(room)
  var gain := 0.0
  if dist < 98.0:
    gain += dt * (
      (0.58 if float(room.get("trailWindowOpen", 0.0)) > 0.5 else 0.26)
      + (0.62 if action_on and float(room.get("trailWindowOpen", 0.0)) > 0.5 else 0.0)
    )
    if action_on and float(room.get("trailWindowOpen", 0.0)) <= 0.5:
      gain -= dt * 0.06
    room["trailChain"] = clamp(float(room.get("trailChain", 0.0)) + dt * (1.62 if action_on and float(room.get("trailWindowOpen", 0.0)) > 0.5 else 0.44), 0.0, 9.0)
    room["trailPulse"] = max(float(room.get("trailPulse", 0.0)), 0.9)
  elif dist < 146.0:
    gain += dt * (0.1 if action_on else 0.03)
    room["trailChain"] = max(0.0, float(room.get("trailChain", 0.0)) - dt * 0.34)
  else:
    gain -= dt * 0.064
    room["trailChain"] = max(0.0, float(room.get("trailChain", 0.0)) - dt * 0.76)
  room["progress"] = clamp(float(room.get("progress", 0.0)) + gain, 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = 6.8 + float(room.get("target", 1.0)) * 0.52
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - float(room.get("trailTimeoutPenalty", 0.92)))
    room["trailStep"] = max(0, int(room.get("trailStep", 0)) - 1)
    room["trailChain"] = max(0.0, float(room.get("trailChain", 0.0)) - 1.6)
    room["trailPulse"] = max(float(room.get("trailPulse", 0.0)), 1.02)

func _refresh_trail_room_state(room: Dictionary) -> void:
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("trailWindowSpeed", 2.7))
    + float(room.get("trailPhase", 0.0)) * 0.84
    + float(room.get("trailStep", 0)) * 0.95
  )
  room["trailWindowOpen"] = 1 if wave > float(room.get("trailWindowThreshold", 0.12)) else 0

func _refresh_drift_room_state(room: Dictionary) -> void:
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("driftWindowSpeed", 2.8))
    + float(room.get("driftPhase", 0.0)) * 0.9
    + (1.3 if int(room.get("driftDir", 1)) == -1 else 0.0)
  )
  room["driftWindowOpen"] = 1 if wave > float(room.get("driftWindowThreshold", 0.12)) else 0

func _refresh_sprint_room_state(room: Dictionary) -> void:
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("sprintWindowSpeed", 2.86))
    + float(room.get("sprintPhase", 0.0)) * 0.82
    + float(room.get("sprintIdx", 0)) * 0.92
  )
  room["sprintWindowOpen"] = 1 if wave > float(room.get("sprintWindowThreshold", 0.1)) else 0

func _tick_drift_room(room: Dictionary, dt: float) -> void:
  room["driftHintCd"] = max(0.0, float(room.get("driftHintCd", 0.0)) - dt)
  room["spawnCd"] = max(0.0, float(room.get("spawnCd", 0.0)) - dt)
  room["driftSwap"] = max(0.0, float(room.get("driftSwap", 0.0)) - dt)
  if float(room.get("driftSwap", 0.0)) <= 0.0:
    room["driftSwap"] = 1.35
    room["driftDir"] = -1 if int(room.get("driftDir", 1)) == 1 else 1
    room["driftPulse"] = max(float(room.get("driftPulse", 0.0)), 0.98)
    room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - 0.45)
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("driftWindowSpeed", 2.8))
    + float(room.get("driftPhase", 0.0)) * 0.9
    + (1.3 if int(room.get("driftDir", 1)) == -1 else 0.0)
  )
  room["driftWindowOpen"] = 1 if wave > float(room.get("driftWindowThreshold", 0.12)) else 0
  var band: Dictionary = _get_room_drift_band(room)
  var on_lane: bool = (
    _room_player_x(room) >= float(band.get("x1", 0.0))
    and _room_player_x(room) <= float(band.get("x2", 0.0))
    and absf(_room_player_y(room) - float(band.get("y", 0.0))) < 76.0
  )
  var move_dir: int = 0
  if absf(_room_player_vx(room)) > 14.0:
    move_dir = 1 if _room_player_vx(room) > 0.0 else -1
  var align: bool = move_dir != 0 and move_dir == int(room.get("driftDir", 1))
  var action_on: bool = _room_player_action_on(room)
  var gain := 0.0
  if on_lane:
    var speed_gain: float = clamp(absf(_room_player_vx(room)) / 230.0, 0.0, 0.56)
    if align:
      var open_mul: float = 1.0 if float(room.get("driftWindowOpen", 0.0)) > 0.5 else 0.45
      gain += dt * (
        (0.62 + speed_gain + (0.42 if action_on else 0.0)) * open_mul
        + min(0.34, float(room.get("driftChain", 0.0)) * 0.05)
      )
      if action_on and float(room.get("driftWindowOpen", 0.0)) <= 0.5:
        gain -= dt * 0.05
      room["driftChain"] = clamp(float(room.get("driftChain", 0.0)) + dt * (1.42 if float(room.get("driftWindowOpen", 0.0)) > 0.5 else 0.46), 0.0, 9.0)
    elif move_dir != 0:
      gain -= dt * float(room.get("driftWrongPenalty", 0.72)) * 0.34
      room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - dt * 0.96)
    else:
      gain += dt * 0.06
      room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - dt * 0.22)
    room["driftPulse"] = max(float(room.get("driftPulse", 0.0)), 0.88)
  else:
    gain -= dt * 0.07
    room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - dt * 0.74)
  room["progress"] = clamp(float(room.get("progress", 0.0)) + gain, 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = 6.6 + float(room.get("target", 1.0)) * 0.54
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - float(room.get("driftTimeoutPenalty", 0.92)))
    room["driftChain"] = max(0.0, float(room.get("driftChain", 0.0)) - 1.5)
    room["driftPulse"] = max(float(room.get("driftPulse", 0.0)), 1.02)

func _tick_sprint_room(room: Dictionary, dt: float) -> void:
  room["sprintHintCd"] = max(0.0, float(room.get("sprintHintCd", 0.0)) - dt)
  room["spawnCd"] = max(0.0, float(room.get("spawnCd", 0.0)) - dt)
  room["sprintGateCd"] = max(0.0, float(room.get("sprintGateCd", 0.0)) - dt)
  var wave: float = sin(
    float(room.get("modeClock", 0.0)) * float(room.get("sprintWindowSpeed", 2.86))
    + float(room.get("sprintPhase", 0.0)) * 0.82
    + float(room.get("sprintIdx", 0)) * 0.92
  )
  room["sprintWindowOpen"] = 1 if wave > float(room.get("sprintWindowThreshold", 0.1)) else 0
  var nodes: Array = _get_room_sprint_checkpoints(room)
  var expected_idx: int = _get_sprint_expected_index(room)
  var expected_node: Dictionary = nodes[expected_idx]
  var speed_norm: float = clamp(absf(_room_player_vx(room)) / 330.0, 0.0, 1.2)
  var dist: float = _distance(_room_player_x(room), _room_player_y(room), float(expected_node.get("x", 0.0)), float(expected_node.get("y", 0.0)))
  var near_track: bool = absf(_room_player_y(room) - float(expected_node.get("y", 0.0))) < 92.0
  var action_on: bool = _room_player_action_on(room)
  var gain := 0.0
  if dist < 94.0 and near_track and speed_norm > 0.12 and float(room.get("sprintGateCd", 0.0)) <= 0.0:
    var open_mul: float = 1.0 if float(room.get("sprintWindowOpen", 0.0)) > 0.5 else 0.5
    gain += dt * (
      (0.64 + speed_norm * 0.52 + (0.24 if action_on else 0.0)) * open_mul
      + min(0.32, float(room.get("sprintChain", 0.0)) * 0.05)
    )
    room["sprintChain"] = clamp(float(room.get("sprintChain", 0.0)) + dt * (1.46 if float(room.get("sprintWindowOpen", 0.0)) > 0.5 else 0.56), 0.0, 10.0)
    room["sprintPulse"] = max(float(room.get("sprintPulse", 0.0)), 0.92)
    room["sprintGateCd"] = 0.24
    room["sprintIdx"] = max(0, int(room.get("sprintIdx", 0)) + 1)
    if int(room.get("sprintIdx", 0)) >= max(3, int(room.get("sprintCheckCount", 3))):
      room["sprintIdx"] = 0
      room["sprintLap"] = max(0, int(room.get("sprintLap", 0)) + 1)
      gain += 0.9 + min(0.6, float(room.get("sprintChain", 0.0)) * 0.08)
  elif near_track:
    gain += dt * (0.08 + speed_norm * 0.28)
    room["sprintChain"] = max(0.0, float(room.get("sprintChain", 0.0)) - dt * 0.36)
  else:
    gain -= dt * 0.07
    room["sprintChain"] = max(0.0, float(room.get("sprintChain", 0.0)) - dt * 0.78)
  room["progress"] = clamp(float(room.get("progress", 0.0)) + gain, 0.0, float(room.get("target", 1.0)))
  if float(room.get("timer", 0.0)) <= 0.0 and float(room.get("progress", 0.0)) < float(room.get("target", 1.0)):
    room["timer"] = 6.8 + float(room.get("target", 1.0)) * 0.5
    room["progress"] = max(0.0, float(room.get("progress", 0.0)) - float(room.get("sprintTimeoutPenalty", 0.9)))
    room["sprintChain"] = max(0.0, float(room.get("sprintChain", 0.0)) - 1.6)
    room["sprintPulse"] = max(float(room.get("sprintPulse", 0.0)), 1.04)

func _room_player_x(room: Dictionary) -> float:
  return float(room.get("playerX", player_context.get("x", 0.0)))

func _room_player_y(room: Dictionary) -> float:
  return float(room.get("playerY", player_context.get("y", 0.0)))

func _room_player_vx(room: Dictionary) -> float:
  return float(room.get("playerVx", player_context.get("vx", 0.0)))

func _room_player_action_on(room: Dictionary) -> bool:
  return bool(room.get("playerActionOn", player_context.get("actionOn", false)))

func _pick_gauntlet_director_role(room: Dictionary) -> String:
  var idx: int = clamp(int(room.get("chapterIndex", 0)), 0, 7)
  var seed: int = abs(int(float(room.get("x", 0.0)) * 0.011 + float(room.get("w", 0.0)) * 0.021 + float(idx) * 23.0))
  if idx <= 1:
    return "conservative"
  if idx == 2:
    return "lure" if seed % 4 == 0 else "conservative"
  if idx == 3:
    return "lure" if seed % 2 == 0 else "aggressive"
  if idx == 4:
    return "conservative" if seed % 3 == 0 else "aggressive"
  if idx == 5:
    return "aggressive" if seed % 2 == 0 else "lure"
  var roles := ["aggressive", "lure", "conservative"]
  return str(roles[seed % roles.size()])

func _get_gauntlet_director_spec(room_or_role, chapter_index: int = -1) -> Dictionary:
  var role: String = "conservative"
  var idx: int = 0
  if typeof(room_or_role) == TYPE_STRING:
    role = str(room_or_role)
    idx = clamp(chapter_index if chapter_index >= 0 else 0, 0, 7)
  else:
    role = str(room_or_role.get("gauntletRole", "conservative"))
    idx = clamp(int(room_or_role.get("chapterIndex", 0)), 0, 7)

  var aggressive_boost: float = float(idx) / 6.0
  var specs := {
    "conservative": {
      "id": "conservative",
      "name": "保守型",
      "shortName": "保守",
      "icon": "zone",
      "color": "#b8d9ff",
      "hint": "稳扎稳打：清理轻型敌人，控制站位。",
      "spawnMin": 1.1,
      "spawnMax": 1.8,
      "sentinelChance": 0.18,
      "hexerChance": 0.08,
      "hazardMul": 0.8,
      "needMul": 0.95,
      "timeMul": 1.16,
      "rewardMul": 1.0
    },
    "aggressive": {
      "id": "aggressive",
      "name": "激进型",
      "shortName": "激进",
      "icon": "clear",
      "color": "#ffbeaa",
      "hint": "高压突击：刷新更快，优先打断高威胁单位。",
      "spawnMin": 0.58,
      "spawnMax": 1.08,
      "sentinelChance": 0.35,
      "hexerChance": 0.2,
      "hazardMul": 1.16,
      "needMul": 1.08,
      "timeMul": 0.92,
      "rewardMul": 1.2
    },
    "lure": {
      "id": "lure",
      "name": "诱导型",
      "shortName": "诱导",
      "icon": "interrupt",
      "color": "#d6c0ff",
      "hint": "引诱换位：敌群从两侧补位，频繁转向穿插。",
      "spawnMin": 0.82,
      "spawnMax": 1.34,
      "sentinelChance": 0.24,
      "hexerChance": 0.2,
      "hazardMul": 1.02,
      "needMul": 1.02,
      "timeMul": 1.0,
      "rewardMul": 1.1
    }
  }
  var spec: Dictionary = specs.get(role, specs["conservative"]).duplicate(true)
  spec["spawnMin"] = clamp(float(spec.get("spawnMin", 0.82)) - aggressive_boost * 0.08, 0.42, 2.2)
  spec["spawnMax"] = clamp(float(spec.get("spawnMax", 1.34)) - aggressive_boost * 0.1, 0.62, 2.6)
  spec["hazardMul"] = clamp(float(spec.get("hazardMul", 1.0)) + aggressive_boost * 0.08, 0.72, 1.32)
  return spec

func _get_room_trail_nodes(room: Dictionary) -> Array:
  var count: int = max(3, int(room.get("trailCount", 3)))
  var center_x: float = float(room.get("trailX", room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5)))
  var base_y: float = float(room.get("trailY", room.get("nodeY", 388.0)))
  var spread: float = float(room.get("trailSpread", max(54.0, float(room.get("w", 0.0)) * 0.22)))
  var route_speed: float = float(room.get("trailRouteSpeed", 1.45))
  var phase: float = float(room.get("trailPhase", 0.0))
  var route_shift: float = sin(float(room.get("modeClock", 0.0)) * route_speed + phase) * max(9.0, float(room.get("w", 0.0)) * 0.04)
  var nodes: Array = []
  for i in range(count):
    var ratio: float = 0.5 if count <= 1 else float(i) / float(count - 1)
    var x: float = clamp(center_x - spread + ratio * spread * 2.0 + route_shift, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
    var y: float = base_y + sin(float(room.get("modeClock", 0.0)) * (1.85 + float(i) * 0.16) + phase * 0.7 + float(i) * 0.92) * 8.0
    nodes.append({ "slot": i, "x": x, "y": y })
  return nodes

func _get_trail_expected_index(room: Dictionary) -> int:
  var count: int = max(3, int(room.get("trailCount", 3)))
  var step: int = max(0, int(room.get("trailStep", 0)))
  return 0 if count <= 0 else step % count

func _get_room_drift_band(room: Dictionary) -> Dictionary:
  var center_x: float = float(room.get("driftX", room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5)))
  var base_y: float = float(room.get("driftY", room.get("nodeY", 388.0)))
  var lane_speed: float = float(room.get("driftLaneSpeed", 1.5))
  var phase: float = float(room.get("driftPhase", 0.0))
  var drift: float = sin(float(room.get("modeClock", 0.0)) * lane_speed + phase) * max(10.0, float(room.get("w", 0.0)) * 0.04)
  var center: float = clamp(center_x + drift, float(room.get("x", 0.0)) + 36.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 36.0)
  var half: float = float(room.get("driftSpan", max(54.0, float(room.get("w", 0.0)) * 0.2)))
  var y: float = base_y + sin(float(room.get("modeClock", 0.0)) * 1.9 + phase * 0.7) * 7.0
  return {
    "x1": clamp(center - half, float(room.get("x", 0.0)) + 28.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 44.0),
    "x2": clamp(center + half, float(room.get("x", 0.0)) + 44.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 28.0),
    "y": y,
    "center": center
  }

func _get_room_sprint_checkpoints(room: Dictionary) -> Array:
  var count: int = max(3, int(room.get("sprintCheckCount", 3)))
  var center_x: float = float(room.get("sprintX", room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5)))
  var base_y: float = float(room.get("sprintY", room.get("nodeY", 388.0)))
  var spread: float = float(room.get("sprintSpread", max(62.0, float(room.get("w", 0.0)) * 0.24)))
  var lane_speed: float = float(room.get("sprintTrackSpeed", 1.42))
  var phase: float = float(room.get("sprintPhase", 0.0))
  var shift: float = sin(float(room.get("modeClock", 0.0)) * lane_speed + phase) * max(10.0, float(room.get("w", 0.0)) * 0.04)
  var nodes: Array = []
  for i in range(count):
    var ratio: float = 0.5 if count <= 1 else float(i) / float(count - 1)
    var x: float = clamp(center_x - spread + ratio * spread * 2.0 + shift, float(room.get("x", 0.0)) + 30.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 30.0)
    var y: float = base_y + sin(float(room.get("modeClock", 0.0)) * (1.9 + float(i) * 0.16) + phase * 0.74 + float(i) * 0.82) * 8.0
    nodes.append({ "slot": i, "x": x, "y": y })
  return nodes

func _get_sprint_expected_index(room: Dictionary) -> int:
  var count: int = max(3, int(room.get("sprintCheckCount", 3)))
  var idx: int = max(0, int(room.get("sprintIdx", 0)))
  return 0 if count <= 0 else idx % count

func _get_nearest_node_index(nodes: Array, px: float, py: float, max_dist: float) -> int:
  var nearest_idx := -1
  var nearest_dist := max_dist
  for i in range(nodes.size()):
    var node: Dictionary = nodes[i]
    var dx: float = px - float(node.get("x", 0.0))
    var dy: float = py - float(node.get("y", 0.0))
    var dist: float = sqrt(dx * dx + dy * dy)
    if dist < nearest_dist:
      nearest_dist = dist
      nearest_idx = i
  return nearest_idx

func _get_room_relay_point(room: Dictionary) -> Dictionary:
  return {
    "x": float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5)),
    "y": float(room.get("nodeY", 386.0))
  }

func _get_room_cipher_node_position(room: Dictionary, index: int, total: int) -> Dictionary:
  var count: int = max(2, total)
  var idx: int = clamp(index, 0, count - 1)
  var spacing: float = max(54.0, min(102.0, (float(room.get("w", 0.0)) - 64.0) / max(1.0, float(count - 1))))
  var center_x: float = float(room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5))
  var start_x: float = center_x - spacing * float(count - 1) * 0.5
  var x: float = clamp(start_x + float(idx) * spacing, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
  var base_y: float = float(room.get("nodeY", 388.0))
  var y: float = base_y + sin(float(room.get("modeClock", 0.0)) * 1.7 + float(room.get("x", 0.0)) * 0.007 + float(idx) * 0.9) * 9.0
  return { "x": x, "y": y }

func _get_duet_active_position(room: Dictionary) -> Dictionary:
  var phase: float = float(room.get("duetPhase", 0.0))
  var clock: float = float(room.get("modeClock", 0.0))
  var ax: float = float(room.get("duetX1", 0.0)) + sin(clock * 1.6 + phase) * 6.0
  var ay: float = float(room.get("duetY1", 0.0)) + sin(clock * 2.2 + phase * 0.4) * 8.0
  var bx: float = float(room.get("duetX2", 0.0)) + sin(clock * 1.55 + phase + 1.4) * 6.0
  var by: float = float(room.get("duetY2", 0.0)) + sin(clock * 2.1 + phase * 0.5 + 1.2) * 8.0
  return { "x": ax, "y": ay } if int(room.get("duetActive", 0)) == 0 else { "x": bx, "y": by }

func _get_room_hunt_targets(room: Dictionary) -> Array:
  var base_x: float = float(room.get("huntBaseX", room.get("nodeX", 0.0)))
  var base_y: float = float(room.get("huntBaseY", room.get("nodeY", 386.0)))
  var amp: float = float(room.get("huntAmp", 56.0))
  var speed: float = float(room.get("huntSpeed", 1.84))
  var phase: float = float(room.get("huntPhase", 0.0))
  var clock: float = float(room.get("modeClock", 0.0))
  var primary_x: float = clamp(base_x + sin(clock * speed + phase) * amp, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0)
  var primary_y: float = base_y + sin(clock * (speed * 1.9) + phase * 0.65) * 14.0
  var primary := {
    "slot": 0,
    "x": primary_x,
    "y": primary_y,
    "isTrue": true
  }
  if str(room.get("huntMode", "trace")) != "twin":
    return [primary]
  var center: float = float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5
  var decoy_phase: float = float(room.get("huntDecoyPhase", phase + 1.4))
  var decoy_amp: float = float(room.get("huntDecoyAmp", max(42.0, float(room.get("w", 0.0)) * 0.2)))
  var mirror_x: float = center - (primary_x - center) + sin(clock * (speed * 1.34) + decoy_phase) * decoy_amp * 0.16
  var mirror_y: float = base_y + sin(clock * (speed * 2.08) + decoy_phase * 0.7) * 12.0
  var decoy := {
    "slot": 1,
    "x": clamp(mirror_x, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0),
    "y": mirror_y,
    "isTrue": false
  }
  if int(room.get("huntTrueIndex", 0)) == 1:
    primary["isTrue"] = false
    decoy["isTrue"] = true
  return [primary, decoy]

func _get_hunt_mode_spec(mode: String = "trace") -> Dictionary:
  var specs := {
    "trace": {
      "id": "trace",
      "label": "trace",
      "short": "trace",
      "hint": "",
      "shiftMin": 1.9,
      "shiftMax": 2.8,
      "ampMul": 1.0,
      "speedMin": 1.45,
      "speedMax": 1.88,
      "spawnMin": 1.08,
      "spawnMax": 1.72,
      "gainBase": 0.68,
      "gainAction": 0.9,
      "edgeGain": 0.14,
      "farLoss": 0.052,
      "timeoutPenalty": 0.68,
      "decoyPenalty": 0.45,
      "rewardMul": 1.08,
      "windowed": false,
      "windowSpeed": 2.95,
      "windowThreshold": 0.16,
      "twin": false
    },
    "twin": {
      "id": "twin",
      "label": "twin",
      "short": "twin",
      "hint": "",
      "shiftMin": 1.6,
      "shiftMax": 2.45,
      "ampMul": 1.06,
      "speedMin": 1.58,
      "speedMax": 2.04,
      "spawnMin": 0.98,
      "spawnMax": 1.56,
      "gainBase": 0.64,
      "gainAction": 0.86,
      "edgeGain": 0.12,
      "farLoss": 0.058,
      "timeoutPenalty": 0.78,
      "decoyPenalty": 0.58,
      "rewardMul": 1.14,
      "windowed": false,
      "windowSpeed": 2.95,
      "windowThreshold": 0.16,
      "twin": true
    },
    "burst": {
      "id": "burst",
      "label": "burst",
      "short": "burst",
      "hint": "",
      "shiftMin": 1.18,
      "shiftMax": 1.92,
      "ampMul": 1.15,
      "speedMin": 1.82,
      "speedMax": 2.36,
      "spawnMin": 0.92,
      "spawnMax": 1.38,
      "gainBase": 0.58,
      "gainAction": 1.04,
      "edgeGain": 0.11,
      "farLoss": 0.066,
      "timeoutPenalty": 0.88,
      "decoyPenalty": 0.5,
      "rewardMul": 1.16,
      "windowed": true,
      "windowSpeed": 3.08,
      "windowThreshold": 0.14,
      "twin": false
    }
  }
  return specs.get(mode, specs["trace"])

func _pick_room_hunt_mode(room: Dictionary) -> String:
  var chapter_idx: int = clamp(int(room.get("chapterIndex", 0)), 0, 7)
  if chapter_idx <= 2:
    return "trace"
  if chapter_idx <= 4:
    return "twin"
  return "burst"

func _get_room_weave_nodes(room: Dictionary) -> Array:
  var center: float = float(room.get("weaveX", room.get("nodeX", float(room.get("x", 0.0)) + float(room.get("w", 0.0)) * 0.5)))
  var base_y: float = float(room.get("weaveY", room.get("nodeY", 388.0)))
  var offset: float = float(room.get("weaveOffset", max(56.0, float(room.get("w", 0.0)) * 0.18)))
  var speed: float = float(room.get("weaveSpeed", 1.9))
  var phase: float = float(room.get("weavePhase", 0.0))
  var clock: float = float(room.get("modeClock", 0.0))
  var drift: float = sin(clock * speed + phase) * max(8.0, min(18.0, float(room.get("w", 0.0)) * 0.04))
  var wobble_a: float = sin(clock * 2.15 + phase * 0.8) * 8.0
  var wobble_b: float = sin(clock * 2.05 + phase * 0.8 + 1.25) * 8.0
  return [
    {
      "slot": 0,
      "x": clamp(center - offset + drift, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0),
      "y": base_y + wobble_a
    },
    {
      "slot": 1,
      "x": clamp(center + offset - drift, float(room.get("x", 0.0)) + 34.0, float(room.get("x", 0.0)) + float(room.get("w", 0.0)) - 34.0),
      "y": base_y + wobble_b
    }
  ]

func _distance(x1: float, y1: float, x2: float, y2: float) -> float:
  var dx: float = x1 - x2
  var dy: float = y1 - y2
  return sqrt(dx * dx + dy * dy)

func _get_cipher_expected_node_index(room: Dictionary) -> int:
  var target: int = max(2, int(room.get("target", 2)))
  var order: Array = room.get("cipherOrder", [])
  if order.size() != target:
    var rule_spec: Dictionary = _get_cipher_rule_spec(room)
    order = _build_cipher_order(target, str(rule_spec.get("orderMode", "forward")), int(rule_spec.get("variant", 0)))
  var max_index: int = max(0, order.size() - 1)
  var step: int = int(clamp(int(room.get("cipherStep", int(room.get("progress", 0)))), 0, max_index))
  return int(order[step])

func _get_cipher_window_open(room: Dictionary) -> bool:
  if not bool(room.get("cipherWindow", false)):
    return true
  var clock: float = float(room.get("modeClock", 0.0))
  var speed: float = float(room.get("cipherWindowSpeed", 2.9))
  var phase_seed: float = float(room.get("cipherWindowPhase", 0.0))
  var threshold: float = float(room.get("cipherWindowThreshold", 0.16))
  var wave: float = sin(clock * speed + phase_seed)
  return wave > threshold

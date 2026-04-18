extends SceneTree

func _init() -> void:
  var contract = load("res://scripts/ContractSystem.gd").new()
  var events = load("res://scripts/RandomEventSystem.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  root.add_child(contract)
  root.add_child(events)
  await contract.ready
  await events.ready

  contract.bind_state(state)
  events.bind_state(state)
  state.randomEvent["active"] = true
  state.randomEvent["id"] = "blessing"
  events.bind_state(state)

  contract.active = true
  contract.type = "kill"
  contract.target = 3
  contract.progress = 3
  contract.reward = 260
  contract.timer = 5.0
  state.score = 0

  if not contract.has_method("bind_event_system"):
    push_error("CONTRACT_EVENT_SCORE_FAIL: missing_bind_event_system")
    quit()
    return

  contract.bind_event_system(events)
  contract.update(0.1)

  if int(state.score) != 317:
    push_error("CONTRACT_EVENT_SCORE_FAIL: expected_317_got_%d" % int(state.score))
    quit()
    return

  print("CONTRACT_EVENT_SCORE_PASS")
  quit()

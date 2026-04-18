extends SceneTree

func _init() -> void:
  var contract = load("res://scripts/ContractSystem.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  root.add_child(contract)
  await contract.ready
  contract.bind_state(state)
  contract.bind_easy_tuning({
    "contractTargetMul": 0.44,
    "contractTimerMul": 2.05,
    "contractFailMul": 0.32
  })

  contract.update(12.1)
  if not contract.active:
    push_error("CONTRACT_RULES_FAIL: should_roll_after_cooldown")
    quit()
    return
  if str(contract.type) not in ["kill", "watch", "spotlight", "combo"]:
    push_error("CONTRACT_RULES_FAIL: invalid_type")
    quit()
    return
  if int(contract.target) < 2:
    push_error("CONTRACT_RULES_FAIL: target_scaled")
    quit()
    return
  if float(contract.timer) <= 0.0:
    push_error("CONTRACT_RULES_FAIL: timer_scaled")
    quit()
    return
  if int(contract.reward) <= 0:
    push_error("CONTRACT_RULES_FAIL: reward_missing")
    quit()
    return

  contract.active = true
  contract.type = "combo"
  contract.target = 10
  contract.progress = 0
  contract.notify_progress("comboPeak", 6)
  contract.notify_progress("comboPeak", 4)
  if int(contract.progress) != 6:
    push_error("CONTRACT_RULES_FAIL: combo_should_keep_peak")
    quit()
    return
  contract.notify_progress("comboPeak", 12)
  if int(contract.progress) != 10:
    push_error("CONTRACT_RULES_FAIL: combo_should_clamp_to_target")
    quit()
    return

  contract.active = true
  contract.type = "watch"
  contract.target = 4
  contract.progress = 0
  contract.notify_progress("watch", 2)
  if int(contract.progress) != 2:
    push_error("CONTRACT_RULES_FAIL: watch_progress")
    quit()
    return

  state.score = 0
  state.applause = 50.0
  state.suspicion = 20.0
  state.overclock["meter"] = 0.0
  state.rewind["charges"] = 0
  state.runMods["contractRewardMul"] = 1.0
  state.runMods["contractFailMul"] = 1.0
  state.build["ruinOverture"] = false

  contract.active = true
  contract.type = "kill"
  contract.target = 3
  contract.progress = 3
  contract.reward = 260
  contract.timer = 5.0
  contract.update(0.1)
  if contract.active:
    push_error("CONTRACT_RULES_FAIL: success_should_end_contract")
    quit()
    return
  if int(contract.next) != 17:
    push_error("CONTRACT_RULES_FAIL: success_next_cd")
    quit()
    return
  if int(state.score) != 260:
    push_error("CONTRACT_RULES_FAIL: success_score")
    quit()
    return
  if float(state.applause) < 57.0:
    push_error("CONTRACT_RULES_FAIL: success_applause")
    quit()
    return
  if float(state.suspicion) > 12.0:
    push_error("CONTRACT_RULES_FAIL: success_suspicion")
    quit()
    return
  if float(state.overclock["meter"]) < 28.0:
    push_error("CONTRACT_RULES_FAIL: success_overclock")
    quit()
    return
  if int(state.rewind["charges"]) != 1:
    push_error("CONTRACT_RULES_FAIL: success_rewind")
    quit()
    return

  state.applause = 50.0
  state.suspicion = 20.0
  state.runMods["contractFailMul"] = 1.0
  state.build["ruinOverture"] = false
  contract.active = true
  contract.type = "watch"
  contract.target = 4
  contract.progress = 1
  contract.reward = 240
  contract.timer = 0.05
  contract.update(0.1)
  if contract.active:
    push_error("CONTRACT_RULES_FAIL: fail_should_end_contract")
    quit()
    return
  if int(contract.next) != 10:
    push_error("CONTRACT_RULES_FAIL: fail_next_cd")
    quit()
    return
  if float(state.suspicion) <= 20.0:
    push_error("CONTRACT_RULES_FAIL: fail_should_raise_suspicion")
    quit()
    return
  if float(state.applause) >= 50.0:
    push_error("CONTRACT_RULES_FAIL: fail_should_reduce_applause")
    quit()
    return

  print("CONTRACT_RULES_PASS")
  contract.queue_free()
  quit()

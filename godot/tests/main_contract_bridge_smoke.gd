extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  main.state.mode = "running"
  main.state.combo["count"] = 7
  main.contracts.active = true
  main.contracts.type = "combo"
  main.contracts.target = 10
  main.contracts.progress = 0.0
  main.contracts.timer = 8.0

  main._update_game(1.0 / 60.0)

  if int(main.contracts.progress) != 7:
    push_error("MAIN_CONTRACT_BRIDGE_FAIL: combo_peak_not_forwarded")
    quit()
    return
  if float(main.state.contract.get("progress", 0.0)) != float(main.contracts.progress):
    push_error("MAIN_CONTRACT_BRIDGE_FAIL: state_contract_progress_not_synced")
    quit()
    return

  print("MAIN_CONTRACT_BRIDGE_PASS")
  quit()

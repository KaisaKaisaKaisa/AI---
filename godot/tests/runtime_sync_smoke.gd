extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  var player = main.get_node("World/Player")
  player.global_position.x = 1520.0
  player.velocity.x = 220.0

  main.state.mode = "running"
  main._update_game(1.0 / 60.0)

  if absf(float(main.state.player.x) - float(player.global_position.x)) > 0.1:
    push_error("RUNTIME_SYNC_FAIL: player_x")
    quit()
    return
  if float(main.state.camX) <= 0.0:
    push_error("RUNTIME_SYNC_FAIL: camX")
    quit()
    return
  if int(main.state.chapter.index) != 1:
    push_error("RUNTIME_SYNC_FAIL: chapter_index")
    quit()
    return

  print("RUNTIME_SYNC_PASS")
  quit()

extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  if main_scene == null:
    push_error("MAIN_SCENE_LOAD_FAIL")
    quit()
    return
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  if main.chapters == null or main.rooms == null or main.contracts == null or main.events == null:
    push_error("SYSTEM_NULL_DETECTED")
    quit()
    return

  main._process(0.016)
  print("MAIN_BOOT_OK")
  quit()

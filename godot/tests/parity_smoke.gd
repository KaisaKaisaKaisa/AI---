extends SceneTree

func _init() -> void:
  var main = load("res://scenes/Main.tscn").instantiate()
  get_root().add_child(main)
  for i in range(5):
    await process_frame
  print("PARITY_SMOKE_PASS")
  main.queue_free()
  await process_frame
  quit()

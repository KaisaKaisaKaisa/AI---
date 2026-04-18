extends SceneTree

func _init() -> void:
  var inp = load("res://scripts/core/InputBuffer.gd").new()
  inp.set_down("KeyJ", true)
  if not inp.consume_pressed("KeyJ"):
    push_error("INPUT_BUFFER_FAIL")
  elif inp.consume_pressed("KeyJ"):
    push_error("INPUT_BUFFER_FAIL: not cleared")
  else:
    print("INPUT_BUFFER_PASS")
  quit()

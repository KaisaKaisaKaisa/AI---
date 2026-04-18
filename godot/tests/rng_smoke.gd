extends SceneTree

func _init() -> void:
  var rng = load("res://scripts/core/Rng.gd").new()
  var v = rng.rand()
  if v < 0.0 or v >= 1.0:
    push_error("RNG_FAIL")
  else:
    print("RNG_PASS")
  quit()

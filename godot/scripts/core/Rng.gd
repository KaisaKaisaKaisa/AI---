extends RefCounted

var _rng := RandomNumberGenerator.new()

func _init() -> void:
  _rng.randomize()

func rand() -> float:
  # Emulate Math.random(): [0,1)
  return _rng.randf()

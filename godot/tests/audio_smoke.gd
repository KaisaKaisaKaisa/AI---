extends SceneTree

func _init() -> void:
  var audio = load("res://scripts/core/AudioSystem.gd").new()
  audio.step(0.1)
  print("AUDIO_PASS")
  quit()

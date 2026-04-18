extends SceneTree

func _init() -> void:
  var loader = load("res://scripts/core/ConfigLoader.gd").new()
  loader.load_all()
  if loader.game_config.get("level").get("worldWidth") != 13800:
    push_error("CONFIG_LOADER_FAIL: worldWidth mismatch")
  else:
    print("CONFIG_LOADER_PASS")
  quit()

extends RefCounted

var game_config: Dictionary = {}
var easy_tuning: Dictionary = {}
var external_configs: Dictionary = {}

func load_all() -> void:
  game_config = _load_json("res://data/game_config.json")
  easy_tuning = _load_json("res://data/easy_tuning.json")
  external_configs = _load_json("res://data/external_configs.json")

func _load_json(path: String) -> Dictionary:
  var file := FileAccess.open(path, FileAccess.READ)
  if file == null:
    push_error("CONFIG_LOADER_MISSING: %s" % path)
    return {}
  var text := file.get_as_text()
  var parsed = JSON.parse_string(text)
  if typeof(parsed) != TYPE_DICTIONARY:
    push_error("CONFIG_LOADER_PARSE_FAIL: %s" % path)
    return {}
  return parsed

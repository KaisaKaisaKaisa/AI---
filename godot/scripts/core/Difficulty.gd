extends RefCounted

var state: Dictionary
var config: Dictionary

func bind_state(s: Dictionary) -> void:
  state = s

func bind_config(c: Dictionary) -> void:
  config = c

func _cfg() -> Dictionary:
  if config:
    return config.get("difficulty", {})
  return {}

func pace_factor() -> float:
  var cfg: Dictionary = _cfg()
  var low: float = float(cfg.get("lowApplauseThreshold", 35))
  var high: float = float(cfg.get("highApplauseThreshold", 80))
  var low_p: float = float(cfg.get("lowApplausePace", 1.45))
  var high_p: float = float(cfg.get("highApplausePace", 1.1))
  var mid_p: float = float(cfg.get("midPace", 1.25))
  if float(state.applause) < low:
    return low_p
  if float(state.applause) > high:
    return high_p
  return mid_p

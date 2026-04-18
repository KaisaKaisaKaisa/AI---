extends RefCounted

var state: Dictionary
var config: Dictionary

func bind_state(s: Dictionary) -> void:
  state = s

func bind_config(c: Dictionary) -> void:
  config = c

func _boss_cfg() -> Dictionary:
  if config:
    return config.get("boss", {})
  return {}

func enter() -> void:
  var b: Dictionary = _boss_cfg()
  state.bossCursor = 0.16
  state.bossDir = 1
  state.bossTarget = 0.5
  state.bossHits = 0
  state.bossNeed = b.get("phase1Need", 3)
  state.bossPhase = 1

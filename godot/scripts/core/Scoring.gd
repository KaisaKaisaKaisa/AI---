extends RefCounted

var state: Dictionary
var config: Dictionary

func bind_state(s: Dictionary) -> void:
  state = s

func bind_config(c: Dictionary) -> void:
  config = c

func _cfg() -> Dictionary:
  if config:
    return config.get("scoring", {})
  return {}

func add_combo() -> void:
  var cfg: Dictionary = _cfg()
  var per_combo: float = float(cfg.get("multiplierPerCombo", 0.12))
  var max_extra: float = float(cfg.get("maxExtraMultiplier", 1.5))
  var pulse: float = float(cfg.get("comboPulse", 0.8))
  state.combo = int(state.combo) + 1
  state.bestCombo = max(int(state.bestCombo), int(state.combo))
  state.multiplier = 1.0 + min(max_extra, float(state.combo) * per_combo)
  state.comboPulse = pulse

func break_combo(allow_soft: bool) -> void:
  var cfg: Dictionary = _cfg()
  var guard_min: int = int(cfg.get("softGuardMinCombo", 4))
  var keep_ratio: float = float(cfg.get("softGuardKeepRatio", 0.55))
  var keep_min: int = int(cfg.get("softGuardKeepMin", 1))
  var per_combo: float = float(cfg.get("multiplierPerCombo", 0.12))
  var max_extra: float = float(cfg.get("maxExtraMultiplier", 1.5))
  if allow_soft and not bool(state.get("comboGuardUsed", false)) and int(state.combo) >= guard_min:
    state.comboGuardUsed = true
    state.combo = max(keep_min, int(floor(float(state.combo) * keep_ratio)))
    state.multiplier = 1.0 + min(max_extra, float(state.combo) * per_combo)
    state.comboPulse = float(cfg.get("softGuardPulse", 0.45))
    return
  state.combo = 0
  state.multiplier = 1.0

func add_score(base: int) -> void:
  state.comboScore = int(state.comboScore) + int(round(float(base) * float(state.multiplier)))

func success(applause_gain: float, suspicion_drop: float, score: int) -> void:
  var cfg: Dictionary = _cfg()
  var combo_bonus: float = float(cfg.get("comboBonusPerStreak", 0.3))
  add_combo()
  state.applause = float(state.applause) + float(applause_gain) + floor(float(state.combo) * combo_bonus)
  state.suspicion = float(state.suspicion) - abs(float(suspicion_drop))
  add_score(score)

func mistake(applause_loss: float, suspicion_gain: float, allow_soft: bool = false) -> void:
  break_combo(allow_soft)
  state.applause = float(state.applause) - abs(float(applause_loss))
  state.suspicion = float(state.suspicion) + abs(float(suspicion_gain))

func compute_final_score() -> int:
  var cfg: Dictionary = _cfg()
  var w: Dictionary = cfg.get("finalWeights", {})
  var total: float = 0.0
  total += float(state.comboScore) * float(w.get("comboScore", 1))
  total += float(state.applause) * float(w.get("applause", 8))
  total -= float(state.suspicion) * float(w.get("suspicion", 5))
  total += float(state.bossTrust) * float(w.get("bossTrust", 6))
  if bool(state.result):
    total += float(w.get("successBonus", 260))
  else:
    total += float(w.get("failBonus", 70))
  total += float(state.bestCombo) * float(w.get("bestCombo", 16))
  return int(round(total))

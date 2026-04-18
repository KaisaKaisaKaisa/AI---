extends Node

var score := 0
var combo := 0
var applause := 82.0
var suspicion := 8.0
var score_mul := 1.0
var applause_mul := 1.0
var suspicion_mul := 1.0

signal resource_changed
signal combo_changed
signal hint_requested(text, lock_time)

func apply_hit(points: int, applause_delta: float, suspicion_delta: float) -> void:
  score += int(points * score_mul)
  combo += 1
  applause = clamp(applause + applause_delta * applause_mul, 0.0, 100.0)
  suspicion = clamp(suspicion + suspicion_delta * suspicion_mul, 0.0, 100.0)
  emit_signal("resource_changed")
  emit_signal("combo_changed")

func apply_miss(penalty: float) -> void:
  combo = 0
  suspicion = clamp(suspicion + penalty * suspicion_mul, 0.0, 100.0)
  applause = clamp(applause - penalty * 0.6 * applause_mul, 0.0, 100.0)
  emit_signal("resource_changed")
  emit_signal("combo_changed")

func request_hint(text: String, lock_time: float = 0.0) -> void:
  emit_signal("hint_requested", text, lock_time)

extends RefCounted

var bgm_timer := 0.0
var bgm_step := 0.18

func step(dt: float) -> void:
  bgm_timer += dt
  if bgm_timer >= bgm_step:
    bgm_timer = 0.0

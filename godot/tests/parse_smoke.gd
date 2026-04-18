extends SceneTree

func _init():
  var ok := true
  var main_script = load("res://scripts/Main.gd")
  if main_script == null:
    ok = false
  var hud_scene = load("res://scenes/HUD.tscn")
  if hud_scene == null:
    ok = false

  if ok:
    print("PARSE_SMOKE_PASS")
  else:
    push_error("PARSE_SMOKE_FAIL")
  quit()

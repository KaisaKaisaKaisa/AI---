extends SceneTree

func _init() -> void:
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var state = {
    "player": {
      "x": 120,
      "y": 520,
      "w": 46,
      "h": 76,
      "vx": 0,
      "vy": 0,
      "onGround": true,
      "facing": 1,
      "lastMoveFacing": 1,
      "attackAnimTimer": 0,
      "slashTimer": 0,
      "castPoseTimer": 0,
      "hurtAnimTimer": 0,
      "dashTimer": 0,
      "animRunBlend": 0,
      "animCycle": 0
    },
    "animTime": 0.0,
    "frameDt": 1.0 / 60.0,
    "invuln": 0.0
  }
  var cmds = renderer.build_commands(state)
  var has_textured_cmd := false
  for cmd in cmds:
    var cmd_type := str(cmd.get("type", ""))
    if cmd.has("tex") and cmd_type in ["tex", "grad_rect", "grad_poly"]:
      has_textured_cmd = true
      break
  if not has_textured_cmd:
    push_error("RENDER_TEX_FAIL")
  else:
    print("RENDER_TEX_PASS")
  quit()

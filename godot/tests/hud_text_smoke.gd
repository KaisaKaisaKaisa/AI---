extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var scene = load("res://scenes/HUD.tscn")
  if scene == null:
    _fail("HUD_TEXT_SMOKE_FAIL: scene_null")
    return

  var hud = scene.instantiate()
  root.add_child(hud)
  await hud.ready

  var intro_text: RichTextLabel = hud.get_node("Root/IntroCard/IntroContent/IntroText")
  var intro_list: RichTextLabel = hud.get_node("Root/IntroCard/IntroContent/IntroList")
  var poster_text: RichTextLabel = hud.get_node("Root/PosterOverlay/PosterBoard/PosterContent/PosterText")
  var poster_list: RichTextLabel = hud.get_node("Root/PosterOverlay/PosterBoard/PosterContent/PosterList")

  var fields := {
    "intro_text": intro_text.text,
    "intro_list": intro_list.text,
    "poster_text": poster_text.text,
    "poster_list": poster_list.text,
  }

  for key in fields.keys():
    var value: String = fields[key]
    if value.find("\\n") != -1:
      _fail("HUD_TEXT_SMOKE_FAIL: literal_newline_%s" % key)
      return
    if value.find("? ") != -1:
      _fail("HUD_TEXT_SMOKE_FAIL: placeholder_prefix_%s" % key)
      return

  print("HUD_TEXT_SMOKE_PASS")
  quit()

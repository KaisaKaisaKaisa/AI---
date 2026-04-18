extends SceneTree

func _init() -> void:
  var f = FileAccess.open("res://scenes/GameCanvas.tscn", FileAccess.READ)
  if f == null:
    push_error("TSN_OPEN_FAIL")
    quit()
    return
  var txt = f.get_as_text()
  if txt.length() >= 1:
    print("TSN_FIRST_CHAR:", txt[0])
    print("TSN_PREFIX:", txt.substr(0, 12))
  else:
    print("TSN_EMPTY")
  quit()

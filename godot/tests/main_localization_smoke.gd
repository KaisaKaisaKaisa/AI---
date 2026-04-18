extends SceneTree

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  var text := FileAccess.get_file_as_string("res://scripts/Main.gd")
  if text.is_empty():
    _fail("MAIN_LOCALIZATION_FAIL: empty_source")
    return

  var forbidden := [
    "Chapter pulse %d",
    "Chapter shift:",
    "Room started:",
    "Room completed:",
    "Room failed:"
  ]
  for item in forbidden:
    if text.find(item) != -1:
      _fail("MAIN_LOCALIZATION_FAIL: forbidden_text_%s" % item)
      return

  var required := [
    "完美跃迁",
    "强势跃迁",
    "稳定跃迁",
    "安全跃迁",
    "章节切换：",
    "房间开始：",
    "房间完成：",
    "房间失败："
  ]
  for item in required:
    if text.find(item) == -1:
      _fail("MAIN_LOCALIZATION_FAIL: missing_text_%s" % item)
      return

  print("MAIN_LOCALIZATION_PASS")
  quit()

extends SceneTree

const FORBIDDEN_PATHS := [
  "res://scripts/Main.gd.bak_indent_before_fix",
  "res://.tmp_spotlight_err.txt",
  "res://.tmp_spotlight_out.txt",
  "res://tmp_main_room_precision_trace.txt"
]

const FORBIDDEN_TOKENS := [
  "????",
  "瀹岀編璺冭縼",
  "寮哄娍璺冭縼",
  "绋冲畾璺冭縼",
  "瀹夊叏璺冭縼"
]

func _fail(msg: String) -> void:
  push_error(msg)
  quit()

func _init() -> void:
  for path in FORBIDDEN_PATHS:
    if FileAccess.file_exists(path):
      _fail("PROJECT_TEXT_INTEGRITY_FAIL: stale_file_%s" % path)
      return

  var targets := _collect_sources("res://scripts")
  targets.append_array(_collect_sources("res://scenes"))

  for path in targets:
    var text := FileAccess.get_file_as_string(path)
    for token in FORBIDDEN_TOKENS:
      if text.find(token) != -1:
        _fail("PROJECT_TEXT_INTEGRITY_FAIL: token_%s_in_%s" % [token, path])
        return

  print("PROJECT_TEXT_INTEGRITY_PASS")
  quit()

func _collect_sources(root_path: String) -> Array[String]:
  var out: Array[String] = []
  _walk_dir(root_path, out)
  return out

func _walk_dir(path: String, out: Array[String]) -> void:
  var dir := DirAccess.open(path)
  if dir == null:
    return
  dir.list_dir_begin()
  while true:
    var name := dir.get_next()
    if name == "":
      break
    if name.begins_with("."):
      continue
    var child := path.path_join(name)
    if dir.current_is_dir():
      _walk_dir(child, out)
    elif child.ends_with(".gd") or child.ends_with(".tscn") or child.ends_with(".tres") or child.ends_with(".cfg") or child.ends_with(".md"):
      out.append(child)
  dir.list_dir_end()

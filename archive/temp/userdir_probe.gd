extends SceneTree

func _init() -> void:
  print("user_data_dir=", OS.get_user_data_dir())
  print("user://=", ProjectSettings.globalize_path("user://"))
  var dir := DirAccess.open("user://")
  print("dir_open=", dir != null)
  print("dir_open_err=", DirAccess.get_open_error())
  if dir:
    var err := dir.make_dir_recursive("logs")
    print("mkdir logs err=", err)
    var test_path := "user://logs/_probe_write.txt"
    var f := FileAccess.open(test_path, FileAccess.WRITE)
    print("file_open=", f != null, " err=", FileAccess.get_open_error())
    if f:
      f.store_line("ok")
      f.flush()
      f.close()
  quit()

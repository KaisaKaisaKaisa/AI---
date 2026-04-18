extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  if main_scene == null:
    push_error("RENDER_CAPTURE_FAIL: main_scene_null")
    quit()
    return

  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready
  await process_frame
  await process_frame
  await process_frame
  await process_frame
  await process_frame

  if main.has_method("_process"):
    main._process(1.0 / 60.0)
  if main.has_method("_render"):
    main._render()
  await process_frame

  var image = root.get_viewport().get_texture().get_image()
  if image == null:
    push_error("RENDER_CAPTURE_FAIL: image_null")
    quit()
    return

  var out_path := ProjectSettings.globalize_path("user://render_capture.png")
  var err := image.save_png(out_path)
  if err != OK:
    push_error("RENDER_CAPTURE_FAIL: save_png_%d" % err)
    quit()
    return

  print("RENDER_CAPTURE_PASS:%s" % out_path)
  quit()

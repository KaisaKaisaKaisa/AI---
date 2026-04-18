extends SceneTree

func _init() -> void:
  var chapter_system = load("res://scripts/ChapterSystem.gd").new()
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(chapter_system)
  root.add_child(room_system)
  await chapter_system.ready
  await room_system.ready

  if chapter_system.chapters.size() != 8:
    push_error("CHAPTER_ROOM_DEFS_FAIL: chapter_count")
    quit()
    return
  if room_system.rooms.size() != 13:
    push_error("CHAPTER_ROOM_DEFS_FAIL: room_count")
    quit()
    return
  if int(chapter_system.chapters[1].get("x", -1)) != 1400:
    push_error("CHAPTER_ROOM_DEFS_FAIL: chapter_x")
    quit()
    return
  if str(room_system.rooms[0].get("id", "")) != "room_1":
    push_error("CHAPTER_ROOM_DEFS_FAIL: first_room")
    quit()
    return
  if int(room_system.rooms[8].get("x", -1)) != 8400:
    push_error("CHAPTER_ROOM_DEFS_FAIL: room9_x")
    quit()
    return
  if str(room_system.rooms[12].get("id", "")) != "room_13":
    push_error("CHAPTER_ROOM_DEFS_FAIL: last_room")
    quit()
    return

  print("CHAPTER_ROOM_DEFS_PASS")
  quit()

extends SceneTree

func _init() -> void:
  var room_system = load("res://scripts/RoomSystem.gd").new()
  root.add_child(room_system)
  await room_system.ready

  room_system.update(0.1, 3700.0, false)
  if str(room_system.active_room.get("id", "")) != "room_4":
    push_error("ROOM_CIPHER_RULES_FAIL: cipher_room")
    quit()
    return

  room_system.active_room["chapterIndex"] = 2
  room_system._init_room_mode(room_system.active_room)
  if str(room_system.active_room.get("cipherRule", "")) != "reverse":
    push_error("ROOM_CIPHER_RULES_FAIL: chapter2_should_reverse")
    quit()
    return
  if room_system._get_cipher_expected_node_index(room_system.active_room) != 2:
    push_error("ROOM_CIPHER_RULES_FAIL: reverse_expected_index")
    quit()
    return

  room_system.active_room["chapterIndex"] = 3
  room_system._init_room_mode(room_system.active_room)
  if str(room_system.active_room.get("cipherRule", "")) != "zigzag":
    push_error("ROOM_CIPHER_RULES_FAIL: chapter3_should_zigzag")
    quit()
    return
  var zigzag_order: Array = room_system.active_room.get("cipherOrder", [])
  if zigzag_order.size() != 3 or int(zigzag_order[0]) != 0 or int(zigzag_order[1]) != 2 or int(zigzag_order[2]) != 1:
    push_error("ROOM_CIPHER_RULES_FAIL: zigzag_order")
    quit()
    return

  room_system.active_room["chapterIndex"] = 4
  room_system._init_room_mode(room_system.active_room)
  if str(room_system.active_room.get("cipherRule", "")) != "skip":
    push_error("ROOM_CIPHER_RULES_FAIL: chapter4_should_skip")
    quit()
    return

  room_system.active_room["chapterIndex"] = 5
  room_system._init_room_mode(room_system.active_room)
  if str(room_system.active_room.get("cipherRule", "")) != "parity":
    push_error("ROOM_CIPHER_RULES_FAIL: chapter5_should_parity")
    quit()
    return

  room_system.active_room["chapterIndex"] = 7
  room_system._init_room_mode(room_system.active_room)
  if str(room_system.active_room.get("cipherRule", "")) != "window":
    push_error("ROOM_CIPHER_RULES_FAIL: chapter7_should_window")
    quit()
    return
  if not bool(room_system.active_room.get("cipherWindow", false)):
    push_error("ROOM_CIPHER_RULES_FAIL: window_rule_should_enable_window")
    quit()
    return

  room_system.active_room["cipherRule"] = "reverse"
  room_system.active_room["cipherOrder"] = [2, 1, 0]
  room_system.active_room["cipherStep"] = 1
  room_system.active_room["progress"] = 1.0
  room_system.active_room["cipherMissPenalty"] = 1
  var wrong_node: Dictionary = room_system._get_room_cipher_node_position(room_system.active_room, 0, 3)
  room_system.active_room["playerX"] = float(wrong_node.get("x", 0.0))
  room_system.active_room["playerY"] = float(wrong_node.get("y", 0.0))
  room_system.trigger_active_room_interaction()
  if float(room_system.active_room.get("progress", 0.0)) >= 1.0:
    push_error("ROOM_CIPHER_RULES_FAIL: wrong_node_should_penalize")
    quit()
    return

  room_system.active_room["cipherRule"] = "window"
  room_system.active_room["cipherOrder"] = [0, 2, 1]
  room_system.active_room["cipherStep"] = 2
  room_system.active_room["progress"] = 2.0
  room_system.active_room["cipherTimeoutPenalty"] = 1
  room_system.active_room["timer"] = 0.01
  room_system.update(0.2, 3700.0, false)
  if float(room_system.active_room.get("progress", 0.0)) >= 2.0:
    push_error("ROOM_CIPHER_RULES_FAIL: timeout_should_penalize")
    quit()
    return
  if float(room_system.active_room.get("timer", 0.0)) <= 0.2:
    push_error("ROOM_CIPHER_RULES_FAIL: timeout_should_reset_timer")
    quit()
    return

  print("ROOM_CIPHER_RULES_PASS")
  quit()

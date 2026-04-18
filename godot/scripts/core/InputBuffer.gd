extends RefCounted

var keys := {}
var pressed := {}

func set_down(code: String, down: bool) -> void:
  keys[code] = down
  if down:
    pressed[code] = true

func is_down(code: String) -> bool:
  return keys.get(code, false)

func consume_pressed(code: String) -> bool:
  if pressed.get(code, false):
    pressed[code] = false
    return true
  return false

func clear_pressed() -> void:
  pressed.clear()

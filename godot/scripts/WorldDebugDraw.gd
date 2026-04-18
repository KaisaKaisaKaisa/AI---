@tool
extends Node2D

@export var show_debug_rects := false

const TILE_SIZE := Vector2(64, 64)
const GROUND_Y := 600.0
const PLATFORM_Y := 450.0

func _draw() -> void:
  if not show_debug_rects:
    return
  draw_rect(Rect2(Vector2(-400, GROUND_Y), Vector2(2600, 200)), Color(0.12, 0.16, 0.24, 1.0))
  draw_rect(Rect2(Vector2(520, PLATFORM_Y), Vector2(260, 16)), Color(0.16, 0.22, 0.32, 1.0))

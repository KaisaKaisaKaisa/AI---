extends RefCounted

var commands: Array = []

var fill_style := Color(1, 1, 1, 1)
var stroke_style := Color(1, 1, 1, 1)
var global_alpha := 1.0
var line_width := 1.0
var line_dash: Array = []
var line_dash_offset := 0.0

var _path: Array = []
var _path_closed := false

func clear() -> void:
  commands.clear()
  _path.clear()
  _path_closed = false

func begin_path() -> void:
  _path.clear()
  _path_closed = false

func move_to(x: float, y: float) -> void:
  _path.append(Vector2(x, y))

func line_to(x: float, y: float) -> void:
  _path.append(Vector2(x, y))

func close_path() -> void:
  _path_closed = true

func set_line_dash(arr: Array) -> void:
  line_dash = arr.duplicate()

func fill_rect(x: float, y: float, w: float, h: float) -> void:
  commands.append({
    "type": "rect",
    "rect": Rect2(Vector2(x, y), Vector2(w, h)),
    "color": _apply_alpha(fill_style),
    "alpha": 1.0
  })

func arc(cx: float, cy: float, r: float, a0: float, a1: float) -> void:
  commands.append({
    "type": "arc",
    "cx": cx,
    "cy": cy,
    "r": r,
    "a0": a0,
    "a1": a1,
    "color": _apply_alpha(fill_style),
    "line_width": line_width,
    "stroke": false
  })

func ellipse(cx: float, cy: float, rx: float, ry: float, rot: float, a0: float, a1: float) -> void:
  commands.append({
    "type": "ellipse",
    "cx": cx,
    "cy": cy,
    "rx": rx,
    "ry": ry,
    "rot": rot,
    "a0": a0,
    "a1": a1,
    "color": _apply_alpha(fill_style),
    "line_width": line_width,
    "stroke": false
  })

func fill() -> void:
  if _path.size() < 2:
    return
  commands.append({
    "type": "poly",
    "points": _path.duplicate(),
    "closed": _path_closed,
    "color": _apply_alpha(fill_style),
    "stroke": false,
    "line_width": line_width
  })

func stroke() -> void:
  if _path.size() < 2:
    return
  commands.append({
    "type": "poly",
    "points": _path.duplicate(),
    "closed": _path_closed,
    "color": _apply_alpha(stroke_style),
    "stroke": true,
    "line_width": line_width,
    "line_dash": line_dash.duplicate(),
    "line_dash_offset": line_dash_offset
  })

func _apply_alpha(c: Color) -> Color:
  return Color(c.r, c.g, c.b, c.a * global_alpha)

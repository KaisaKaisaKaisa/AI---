extends RefCounted

var type := ""
var rect := Rect2()
var color := Color()
var texture: Texture2D
var src_rect := Rect2()
var flip_h := false
var flip_v := false
var rotation := 0.0
var alpha := 1.0

static func rect_cmd(r: Rect2, c: Color, a: float = 1.0) -> Dictionary:
  return {
    "type": "rect",
    "rect": r,
    "color": c,
    "alpha": a
  }

static func tex_cmd(tex: Texture2D, dst: Rect2, src: Rect2, a: float = 1.0, flip_h := false, flip_v := false, rot := 0.0) -> Dictionary:
  return {
    "type": "tex",
    "tex": tex,
    "rect": dst,
    "src": src,
    "alpha": a,
    "flip_h": flip_h,
    "flip_v": flip_v,
    "rot": rot
  }

static func grad_rect_cmd(tex: Texture2D, dst: Rect2, a: float = 1.0) -> Dictionary:
  return {
    "type": "grad_rect",
    "tex": tex,
    "rect": dst,
    "alpha": a
  }

static func grad_poly_cmd(tex: Texture2D, points: Array, a: float = 1.0, uvs: Array = []) -> Dictionary:
  return {
    "type": "grad_poly",
    "tex": tex,
    "points": points,
    "uvs": uvs,
    "alpha": a
  }



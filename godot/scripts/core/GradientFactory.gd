extends RefCounted

const _TEX_W := 128
const _TEX_H := 128

func make_linear_texture(p0: Vector2, p1: Vector2, stops: Array, colors: Array, tex_w: int = _TEX_W, tex_h: int = _TEX_H) -> Texture2D:
  if stops.size() == 0 or colors.size() == 0 or stops.size() != colors.size():
    return null
  var img := Image.create(tex_w, tex_h, false, Image.FORMAT_RGBA8)
  var dir: Vector2 = p1 - p0
  var denom: float = max(0.0001, dir.length_squared())
  # Sample gradient along p0->p1 direction in local 0..1 space
  for y in range(tex_h):
    var fy := float(y) / float(tex_h - 1)
    for x in range(tex_w):
      var fx := float(x) / float(tex_w - 1)
      var p: Vector2 = Vector2(fx, fy)
      var t: float = clamp(((p - p0).dot(dir)) / denom, 0.0, 1.0)
      var c: Color = _sample_gradient(t, stops, colors)
      img.set_pixel(x, y, c)
  return ImageTexture.create_from_image(img)

func make_radial_texture(center: Vector2, inner_r: float, outer_r: float, stops: Array, colors: Array, tex_w: int = _TEX_W, tex_h: int = _TEX_H) -> Texture2D:
  if stops.size() == 0 or colors.size() == 0 or stops.size() != colors.size():
    return null
  var img := Image.create(tex_w, tex_h, false, Image.FORMAT_RGBA8)
  # center is in normalized 0..1 texture space
  var cx: float = center.x * float(tex_w - 1)
  var cy: float = center.y * float(tex_h - 1)
  for y in range(tex_h):
    for x in range(tex_w):
      var dx: float = float(x) - cx
      var dy: float = float(y) - cy
      var dist: float = sqrt(dx * dx + dy * dy)
      var t: float = clamp((dist - inner_r) / max(1.0, outer_r - inner_r), 0.0, 1.0)
      var c: Color = _sample_gradient(t, stops, colors)
      img.set_pixel(x, y, c)
  return ImageTexture.create_from_image(img)

func _sample_gradient(t: float, stops: Array, colors: Array) -> Color:
  if t <= float(stops[0]):
    return colors[0]
  for i in range(1, stops.size()):
    var s0: float = float(stops[i - 1])
    var s1: float = float(stops[i])
    if t <= s1:
      var f: float = (t - s0) / max(0.0001, s1 - s0)
      return colors[i - 1].lerp(colors[i], f)
  return colors[colors.size() - 1]



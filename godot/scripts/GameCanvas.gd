extends Node2D

var commands: Array = []

func set_commands(cmds: Array) -> void:
  commands = cmds
  queue_redraw()

func _draw() -> void:
  for cmd in commands:
    if not cmd.has("type"):
      continue
    _draw_command(cmd)

func _draw_command(cmd: Dictionary) -> bool:
  var t = cmd.type
  if t == "xform_push":
    var pos := Vector2(cmd.get("pos", Vector2.ZERO))
    var scale := Vector2(cmd.get("scale", Vector2.ONE))
    draw_set_transform(pos, 0.0, scale)
    return true
  elif t == "xform_pop":
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    return true
  if t == "rect":
    var col: Color = cmd.color
    var a := float(cmd.get("alpha", 1.0))
    draw_rect(cmd.rect, Color(col.r, col.g, col.b, a))
    return true
  elif t == "tex":
    var tex: Texture2D = cmd.tex
    if tex == null:
      return false
    var dst: Rect2 = cmd.rect
    var src: Rect2 = cmd.src
    var a := float(cmd.get("alpha", 1.0))
    var flip_h := bool(cmd.get("flip_h", false))
    var flip_v := bool(cmd.get("flip_v", false))
    var rot := float(cmd.get("rot", 0.0))
    var need_xform := absf(rot) > 0.0001 or flip_h or flip_v
    if need_xform:
      var scale := Vector2(-1.0 if flip_h else 1.0, -1.0 if flip_v else 1.0)
      draw_set_transform(dst.position + dst.size * 0.5, rot, scale)
      var local_dst := Rect2(-dst.size * 0.5, dst.size)
      draw_texture_rect_region(tex, local_dst, src, Color(1, 1, 1, a), false)
      draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    else:
      draw_texture_rect_region(tex, dst, src, Color(1, 1, 1, a), false)
    return true
  elif t == "grad_rect":
    var gtex: Texture2D = cmd.tex
    if gtex == null:
      return false
    var grect: Rect2 = cmd.rect
    var ga := float(cmd.get("alpha", 1.0))
    draw_texture_rect(gtex, grect, false, Color(1, 1, 1, ga))
    return true
  elif t == "grad_poly":
    var ptex: Texture2D = cmd.tex
    if ptex == null:
      return false
    var pts: Array = cmd.points
    if pts.size() < 3:
      return false
    var ga2 := float(cmd.get("alpha", 1.0))
    var uvs: Array = cmd.get("uvs", [])
    if uvs.size() == pts.size():
      draw_polygon(PackedVector2Array(pts), PackedColorArray([Color(1, 1, 1, ga2)]), PackedVector2Array(uvs), ptex)
    else:
      draw_polygon(PackedVector2Array(pts), PackedColorArray([Color(1, 1, 1, ga2)]), PackedVector2Array(), ptex)
    return true
  elif t == "poly":
    var pts2: Array = cmd.points
    if pts2.size() < 2:
      return false
    var col2: Color = cmd.color
    var lw := float(cmd.get("line_width", 1.0))
    var closed := bool(cmd.get("closed", false))
    var is_stroke := bool(cmd.get("stroke", false))
    var pv := PackedVector2Array(pts2)
    if is_stroke:
      if closed:
        draw_polyline(pv + PackedVector2Array([pv[0]]), Color(col2.r, col2.g, col2.b, col2.a), lw)
      else:
        draw_polyline(pv, Color(col2.r, col2.g, col2.b, col2.a), lw)
    else:
      if pts2.size() >= 3:
        draw_polygon(pv, PackedColorArray([Color(col2.r, col2.g, col2.b, col2.a)]))
    return true
  elif t == "arc":
    var col3: Color = cmd.color
    var lw2 := float(cmd.get("line_width", 1.0))
    var is_stroke2 := bool(cmd.get("stroke", false))
    var cx := float(cmd.get("cx", 0.0))
    var cy := float(cmd.get("cy", 0.0))
    var r := float(cmd.get("r", 1.0))
    var a0 := float(cmd.get("a0", 0.0))
    var a1 := float(cmd.get("a1", 0.0))
    if is_stroke2:
      draw_arc(Vector2(cx, cy), r, a0, a1, 32, Color(col3.r, col3.g, col3.b, col3.a), lw2)
    else:
      draw_circle(Vector2(cx, cy), r, Color(col3.r, col3.g, col3.b, col3.a))
    return true
  elif t == "ellipse":
    var col4: Color = cmd.color
    var lw3 := float(cmd.get("line_width", 1.0))
    var is_stroke3 := bool(cmd.get("stroke", false))
    var cx2 := float(cmd.get("cx", 0.0))
    var cy2 := float(cmd.get("cy", 0.0))
    var rx := float(cmd.get("rx", 1.0))
    var ry := float(cmd.get("ry", 1.0))
    var rot2 := float(cmd.get("rot", 0.0))
    var a0b := float(cmd.get("a0", 0.0))
    var a1b := float(cmd.get("a1", 0.0))
    # Approximate ellipse by scaling a circle in local space
    draw_set_transform(Vector2(cx2, cy2), rot2, Vector2(rx, ry))
    if is_stroke3:
      draw_arc(Vector2.ZERO, 1.0, a0b, a1b, 48, Color(col4.r, col4.g, col4.b, col4.a), lw3 / max(0.001, max(rx, ry)))
    else:
      draw_circle(Vector2.ZERO, 1.0, Color(col4.r, col4.g, col4.b, col4.a))
    draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
    return true
  return false



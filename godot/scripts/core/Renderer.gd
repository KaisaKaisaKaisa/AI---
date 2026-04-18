extends RefCounted

const RenderCommands = preload("res://scripts/core/RenderCommands.gd")
const GradientFactory = preload("res://scripts/core/GradientFactory.gd")

const TWO_PI := PI * 2.0
const DEFAULT_STAGE_W := 1280.0
const DEFAULT_STAGE_H := 720.0
const DEFAULT_GROUND_Y := 620.0

const _CHAPTER_DEFS := [
	{"x": 0, "id": "chapter_0"},
	{"x": 1400, "id": "chapter_1"},
	{"x": 2800, "id": "chapter_2"},
	{"x": 4200, "id": "chapter_3"},
	{"x": 5600, "id": "chapter_4"},
	{"x": 7000, "id": "chapter_5"},
	{"x": 8600, "id": "chapter_6"},
	{"x": 9800, "id": "chapter_7"}
]

const _SCENE_STYLES := [
	{"skyTop": "#18212b", "skyMid": "#1f2a37", "skyBot": "#131a23", "fogNear": "rgba(92,116,142,0.3)", "fogBand": "rgba(146,178,206,0.11)", "neonA": "rgba(86,226,255,0.03)", "neonB": "rgba(255,107,184,0.04)", "neonC": "rgba(99,120,255,0.03)"},
	{"skyTop": "#1a2430", "skyMid": "#202c3b", "skyBot": "#141c28", "fogNear": "rgba(96,122,150,0.32)", "fogBand": "rgba(150,184,212,0.12)", "neonA": "rgba(92,232,255,0.04)", "neonB": "rgba(246,120,194,0.05)", "neonC": "rgba(109,136,255,0.04)"},
	{"skyTop": "#1a1f2e", "skyMid": "#20253a", "skyBot": "#131827", "fogNear": "rgba(88,108,138,0.33)", "fogBand": "rgba(142,176,206,0.12)", "neonA": "rgba(88,224,255,0.05)", "neonB": "rgba(255,116,186,0.06)", "neonC": "rgba(106,126,255,0.05)"},
	{"skyTop": "#171d2a", "skyMid": "#1b2233", "skyBot": "#111827", "fogNear": "rgba(84,106,136,0.34)", "fogBand": "rgba(138,212,234,0.13)", "neonA": "rgba(86,226,255,0.07)", "neonB": "rgba(255,107,184,0.08)", "neonC": "rgba(99,120,255,0.07)"},
	{"skyTop": "#161a27", "skyMid": "#1a2032", "skyBot": "#101523", "fogNear": "rgba(80,102,132,0.35)", "fogBand": "rgba(142,214,236,0.13)", "neonA": "rgba(84,232,255,0.08)", "neonB": "rgba(255,112,178,0.09)", "neonC": "rgba(104,128,255,0.08)"},
	{"skyTop": "#151823", "skyMid": "#191d2f", "skyBot": "#0e1220", "fogNear": "rgba(78,98,128,0.36)", "fogBand": "rgba(150,220,242,0.14)", "neonA": "rgba(92,236,255,0.09)", "neonB": "rgba(255,122,182,0.1)", "neonC": "rgba(110,132,255,0.09)"},
	{"skyTop": "#130f1d", "skyMid": "#1a1426", "skyBot": "#100d1b", "fogNear": "rgba(90,96,132,0.38)", "fogBand": "rgba(255,190,154,0.15)", "neonA": "rgba(124,246,255,0.11)", "neonB": "rgba(255,136,204,0.12)", "neonC": "rgba(130,148,255,0.11)"},
	{"skyTop": "#120c1a", "skyMid": "#1a1226", "skyBot": "#0b0a14", "fogNear": "rgba(122,88,148,0.42)", "fogBand": "rgba(255,182,230,0.18)", "neonA": "rgba(110,246,230,0.12)", "neonB": "rgba(255,122,210,0.14)", "neonC": "rgba(176,132,255,0.13)"}
]

var _gradients := GradientFactory.new()
var _linear_cache: Dictionary = {}
var _radial_cache: Dictionary = {}


func build_commands(state) -> Array:
	var commands: Array = []
	_render_parallax(commands, state)
	return commands


func _render_parallax(commands: Array, state) -> void:
	_draw_base(commands, state)
	_draw_structures(commands, state)
	_draw_overlays(commands, state)


func _draw_base(commands: Array, state) -> void:
	var stage: Vector2 = _get_stage_size()
	var w: float = stage.x
	var ground_y: float = _get_ground_y(state)
	var chap: int = _get_chapter_index(state)
	var style: Dictionary = _get_style(chap)
	var cam_x: float = float(_get_field(state, "camX", 0.0))
	var t: float = float(_get_field(state, "animTime", 0.0))
	var far_shift: float = cam_x * 0.14
	var mid_shift: float = cam_x * 0.33
	var near_shift: float = cam_x * 0.52

	_add_grad_rect(
		commands,
		Rect2(Vector2.ZERO, stage),
		_get_linear_tex(
			Vector2(0.5, 0.0),
			Vector2(0.5, 1.0),
			[0.0, 0.45, 1.0],
			[_color(style["skyTop"]), _color(style["skyMid"]), _color(style["skyBot"])]
		),
		1.0
	)

	var moon_x: float = w * 0.78 - fposmod(cam_x * 0.04, w + 180.0)
	var moon_y: float = 96.0 + sin(t * 0.2) * 6.0
	var moon_r: float = 36.0 if chap >= 5 else 30.0
	_add_disc_gradient(
		commands,
		Vector2(moon_x, moon_y),
		moon_r + 24.0,
		6.0 / max(1.0, moon_r + 24.0),
		[
			_color("rgba(220,236,255,0.72)") if chap >= 4 else _color("rgba(214,230,248,0.62)"),
			_color("rgba(188,214,245,0.18)") if chap >= 4 else _color("rgba(182,206,236,0.16)"),
			_color("rgba(160,186,216,0)")
		],
		[0.0, 0.6, 1.0]
	)
	_add_arc(commands, Vector2(moon_x, moon_y), moon_r, 0.0, TWO_PI, _color("rgba(214,230,255,0.45)") if chap >= 4 else _color("rgba(204,220,242,0.38)"), false)
	if chap >= 4:
		_add_arc(commands, Vector2(moon_x + 10.0, moon_y - 4.0), moon_r + 10.0, PI * 0.15, PI * 1.55, _color("rgba(126,234,255,0.162)"), true, 1.4)

	for layer in range(3):
		var y_base: float = 120.0 + float(layer) * 56.0
		var speed: float = 0.05 + float(layer) * 0.04
		for i in range(9):
			var x: float = float(i) * 220.0 - fposmod(cam_x * speed + t * 24.0, 220.0)
			var y: float = y_base + sin(float(i) * 0.8 + t * (0.45 + float(layer) * 0.15)) * (8.0 + float(layer) * 3.0)
			_add_disc_gradient(
				commands,
				Vector2(x, y),
				86.0 + float(layer) * 12.0,
				12.0 / max(1.0, 86.0 + float(layer) * 12.0),
				[
					_color("rgba(198,228,255,0.075)"),
					_color("rgba(198,228,255,0.02)"),
					_color("rgba(198,228,255,0)")
				],
				[0.0, 0.45, 1.0]
			)

	for i in range(28):
		var drift_x: float = fposmod(float(i) * 77.0 + t * (12.0 + float(i % 4) * 4.0) + cam_x * 0.18, w + 80.0) - 40.0
		var drift_y: float = 70.0 + fposmod(float(i) * 23.0, 320.0) + sin(t * 1.1 + float(i)) * 7.0
		var drift_color: Color = _color("rgba(136,246,255,0.45)") if chap >= 4 and i % 3 == 0 else (_color("rgba(206,166,255,0.4)") if chap >= 4 else _color("rgba(186,204,226,0.36)"))
		_add_rect(commands, Rect2(Vector2(drift_x, drift_y), Vector2(2.0 if i % 2 == 0 else 1.0, 1.0)), _alpha(drift_color, 0.24 if chap >= 4 else 0.16))

	for i in range(8):
		var x_far: float = float(i) * 260.0 - fposmod(far_shift, 260.0)
		var y_far: float = 190.0 + sin((float(i) + t * 0.4 + cam_x * 0.001) * 1.2) * 18.0
		_add_arc(commands, Vector2(x_far, y_far), 120.0, 0.0, TWO_PI, _color("rgba(110,130,160,0.2)"), false)

	for i in range(12):
		var x_mid: float = float(i) * 200.0 - fposmod(mid_shift, 200.0)
		var h_mid: float = 140.0 + float(i % 3) * 35.0
		_add_rect(commands, Rect2(Vector2(x_mid, ground_y - h_mid), Vector2(110.0, h_mid)), _color("rgba(55,73,102,0.34)"))
		if i % 4 == 0:
			_add_rect(commands, Rect2(Vector2(x_mid + 24.0, ground_y - h_mid - 46.0), Vector2(16.0, 46.0)), _color("rgba(55,73,102,0.34)"))
			_add_rect(commands, Rect2(Vector2(x_mid + 18.0, ground_y - h_mid - 54.0), Vector2(28.0, 8.0)), _color("rgba(55,73,102,0.34)"))

	for i in range(14):
		var x_near: float = float(i) * 160.0 - fposmod(near_shift, 160.0)
		var h_near: float = 80.0 + float(i % 4) * 24.0
		_add_rect(commands, Rect2(Vector2(x_near, ground_y - h_near), Vector2(90.0, h_near)), _color("rgba(40,52,78,0.48)"))

	if chap >= 2:
		for i in range(8):
			var x_cloud: float = float(i) * 220.0 - fposmod(cam_x * 0.2 + t * 14.0, 220.0)
			var y_cloud: float = 148.0 + float(i) * 24.0 + sin(t * 0.9 + float(i) * 0.8) * 6.0
			_add_ellipse(commands, Vector2(x_cloud, y_cloud), 76.0 + float(i % 3) * 8.0, 18.0 + float(i % 2) * 5.0, _alpha(_color("rgba(170,210,255,0.3)") if chap >= 5 else _color("rgba(156,186,214,0.26)"), 0.12 + sin(t * 0.85) * 0.03))

	for i in range(10):
		var base_x: float = float(i) * 240.0 - fposmod(cam_x * 0.24 + t * 4.0, 240.0)
		var ridge_h: float = 72.0 + float(i % 3) * 18.0 + sin(t * 0.9 + float(i) * 0.7) * 6.0
		_add_poly(
			commands,
			[
				Vector2(base_x - 30.0, ground_y - 8.0),
				Vector2(base_x + 20.0, ground_y - ridge_h),
				Vector2(base_x + 90.0, ground_y - ridge_h * 0.65),
				Vector2(base_x + 156.0, ground_y - ridge_h - 18.0),
				Vector2(base_x + 210.0, ground_y - 10.0)
			],
			_color("rgba(24,30,40,0.56)") if chap <= 1 else _color("rgba(20,27,39,0.6)"),
			false
		)


func _draw_structures(commands: Array, state) -> void:
	var stage: Vector2 = _get_stage_size()
	var w: float = stage.x
	var ground_y: float = _get_ground_y(state)
	var chap: int = _get_chapter_index(state)
	var cam_x: float = float(_get_field(state, "camX", 0.0))
	var t: float = float(_get_field(state, "animTime", 0.0))

	for i in range(1, _CHAPTER_DEFS.size()):
		var def = _CHAPTER_DEFS[i]
		var lx: float = float(def["x"]) + 280.0 - cam_x * 0.58
		if lx < -240.0 or lx > w + 240.0:
			continue
		var kind: int = i % 3
		var h_base: float = 150.0 + float(i) * 10.0
		var alpha_mul: float = 0.18 + float(i % 2) * 0.03
		var landmark_color: Color = _alpha(_color("rgba(70,88,118,0.9)") if kind == 0 else (_color("rgba(78,86,128,0.9)") if kind == 1 else _color("rgba(66,96,124,0.9)")), alpha_mul)
		if kind == 0:
			_add_poly(
				commands,
				[
					Vector2(lx - 70.0, ground_y - 8.0),
					Vector2(lx - 24.0, ground_y - h_base * 0.62),
					Vector2(lx + 8.0, ground_y - h_base),
					Vector2(lx + 32.0, ground_y - h_base * 0.58),
					Vector2(lx + 70.0, ground_y - 8.0)
				],
				landmark_color,
				false
			)
			_add_rect(commands, Rect2(Vector2(lx - 12.0, ground_y - h_base * 0.58), Vector2(24.0, h_base * 0.58)), landmark_color)
		elif kind == 1:
			_add_rect(commands, Rect2(Vector2(lx - 26.0, ground_y - h_base), Vector2(52.0, h_base)), landmark_color)
			_add_rect(commands, Rect2(Vector2(lx - 42.0, ground_y - h_base - 20.0), Vector2(84.0, 20.0)), landmark_color)
			_add_arc(commands, Vector2(lx, ground_y - h_base + 38.0), 18.0, 0.0, TWO_PI, landmark_color, false)
			_add_rect(commands, Rect2(Vector2(lx - 2.0, ground_y - h_base + 24.0), Vector2(4.0, 14.0)), _alpha(_color("rgba(168,196,236,0.42)"), alpha_mul))
			_add_rect(commands, Rect2(Vector2(lx - 7.0, ground_y - h_base + 36.0), Vector2(14.0, 4.0)), _alpha(_color("rgba(168,196,236,0.42)"), alpha_mul))
		else:
			_add_poly(
				commands,
				[
					Vector2(lx, ground_y - h_base),
					Vector2(lx + 34.0, ground_y - h_base * 0.28),
					Vector2(lx + 14.0, ground_y - 10.0),
					Vector2(lx - 14.0, ground_y - 10.0),
					Vector2(lx - 34.0, ground_y - h_base * 0.28)
				],
				landmark_color,
				false
			)
			_add_poly(
				commands,
				[
					Vector2(lx - 10.0, ground_y - h_base * 0.7),
					Vector2(lx + 8.0, ground_y - h_base * 0.46),
					Vector2(lx - 6.0, ground_y - h_base * 0.32)
				],
				_alpha(_color("rgba(164,236,255,0.34)"), alpha_mul),
				true,
				2.0
			)

	if chap >= 1:
		var spire_alpha: float = 0.16 + sin(t * 0.5) * 0.03
		for i in range(7):
			var lx2: float = float(i) * 260.0 - fposmod(cam_x * 0.22 + t * 6.0, 260.0)
			var ly2: float = ground_y - 220.0 - float(i % 3) * 16.0
			_add_poly(
				commands,
				[
					Vector2(lx2 - 28.0, ly2 + 120.0),
					Vector2(lx2 - 18.0, ly2 + 20.0),
					Vector2(lx2 - 4.0, ly2),
					Vector2(lx2 + 4.0, ly2),
					Vector2(lx2 + 18.0, ly2 + 20.0),
					Vector2(lx2 + 28.0, ly2 + 120.0)
				],
				_alpha(_color("rgba(52,66,90,0.8)"), spire_alpha),
				false
			)
			_add_rect(commands, Rect2(Vector2(lx2 - 2.0, ly2 + 26.0), Vector2(4.0, 36.0)), _alpha(_color("rgba(52,66,90,0.8)"), spire_alpha))

	if chap >= 4:
		var deco_alpha: float = 0.18 + sin(t * 1.2) * 0.03
		for i in range(5):
			var bx: float = float(i) * 320.0 - fposmod(cam_x * 0.26 + t * 14.0, 320.0)
			var by: float = 140.0 + float(i) * 46.0
			_add_poly(
				commands,
				[
					Vector2(bx - 40.0, by - 22.0),
					Vector2(bx - 8.0, by + 12.0),
					Vector2(bx + 32.0, by - 10.0),
					Vector2(bx + 58.0, by + 18.0)
				],
				_alpha(_color("rgba(128,238,255,0.55)") if i % 2 == 0 else _color("rgba(212,154,255,0.52)"), deco_alpha),
				true,
				2.0
			)
			_add_ellipse(commands, Vector2(bx + 10.0, by + 8.0), 36.0, 10.0, _alpha(_color("rgba(168,228,255,0.08)"), deco_alpha))

	var bird_color: Color = _color("rgba(198,222,255,0.32)") if chap >= 4 else _color("rgba(170,196,220,0.24)")
	for i in range(9):
		var bx2: float = float(i) * 170.0 - fposmod(cam_x * 0.3 + t * 52.0, 170.0)
		var by2: float = 116.0 + float(i % 3) * 18.0 + sin(t * 2.0 + float(i) * 0.7) * 9.0
		var wing: float = 5.0 + float(i % 2) * 2.0
		_add_poly(commands, [Vector2(bx2 - wing, by2), Vector2(bx2, by2 - 3.5), Vector2(bx2 + wing, by2)], bird_color, true, 1.6)

	if chap >= 2:
		var streak_alpha: float = 0.16 + sin(t * 2.3) * 0.04
		for i in range(7):
			var sx: float = float(i) * 260.0 - fposmod(cam_x * 0.41 + t * 36.0, 260.0)
			var sy: float = 86.0 + float(i) * 34.0 + sin(t * 1.6 + float(i)) * 8.0
			_add_poly(
				commands,
				[
					Vector2(sx, sy),
					Vector2(sx + 28.0, sy + 10.0),
					Vector2(sx + 66.0, sy - 4.0),
					Vector2(sx + 90.0, sy + 8.0)
				],
				_alpha(_color("rgba(118,240,255,0.55)") if chap >= 3 else _color("rgba(154,194,255,0.45)"), streak_alpha),
				true,
				2.0
			)

	if chap <= 3:
		var hull_alpha: float = 0.12 + sin(t * 0.7) * 0.03
		for i in range(6):
			var ix: float = float(i) * 300.0 - fposmod(cam_x * 0.18 + t * 8.0, 300.0)
			var iy: float = 152.0 + float(i % 2) * 26.0
			_add_poly(
				commands,
				[
					Vector2(ix - 44.0, iy + 34.0),
					Vector2(ix - 16.0, iy - 6.0),
					Vector2(ix + 26.0, iy + 2.0),
					Vector2(ix + 48.0, iy + 40.0)
				],
				_alpha(_color("rgba(45,58,78,0.72)"), hull_alpha),
				false
			)

	if chap >= 4:
		var ribbon_alpha: float = 0.11 + sin(t * 1.3) * 0.025
		for i in range(6):
			var rx: float = float(i) * 260.0 - fposmod(cam_x * 0.27 + t * 18.0, 260.0)
			var ry: float = 116.0 + float(i) * 34.0
			var mid_color: Color = _alpha(_color("rgba(126,238,255,0.6)") if i % 2 == 0 else _color("rgba(255,160,218,0.58)"), ribbon_alpha)
			_add_ribbon(
				commands,
				Vector2(rx - 62.0, ry + sin(t * 1.4 + float(i)) * 8.0),
				Vector2(rx, ry - 20.0 + sin(t * 1.7 + float(i)) * 6.0),
				Vector2(rx + 64.0, ry + sin(t * 1.5 + float(i) * 0.6) * 9.0),
				4.0,
				mid_color
			)

	if chap >= 3:
		var ring_alpha: float = 0.08 + sin(t * 1.05) * 0.02
		for i in range(6):
			var cx: float = float(i) * 300.0 - fposmod(cam_x * 0.23 + t * 12.0, 300.0)
			var cy: float = 138.0 + float(i) * 30.0
			var ring_inner: Color = _alpha(_color("rgba(182,236,255,0.5)") if i % 2 == 0 else _color("rgba(255,188,224,0.46)"), ring_alpha)
			_add_disc_gradient(commands, Vector2(cx, cy), 28.0, 4.0 / 28.0, [ring_inner, _alpha(ring_inner, 0.25), _alpha(ring_inner, 0.0)], [0.0, 0.45, 1.0])
			_add_arc(commands, Vector2(cx, cy), 12.0 + float(i % 3) * 3.0, 0.0, TWO_PI, _alpha(_color("rgba(176,228,255,0.36)") if i % 2 == 0 else _color("rgba(246,182,224,0.34)"), ring_alpha), true, 1.2)

	if chap <= 1:
		var pad_alpha: float = 0.14 + sin(t * 0.95) * 0.04
		for i in range(5):
			var px: float = float(i) * 340.0 - fposmod(cam_x * 0.19 + t * 9.0, 340.0)
			var py: float = ground_y - 128.0 - float(i % 2) * 14.0
			_add_rect(commands, Rect2(Vector2(px - 34.0, py), Vector2(68.0, 16.0)), _alpha(_color("rgba(38,48,66,0.82)"), pad_alpha))
			_add_rect(commands, Rect2(Vector2(px - 22.0, py - 12.0), Vector2(44.0, 12.0)), _alpha(_color("rgba(24,31,44,0.86)"), pad_alpha))
			_add_rect(commands, Rect2(Vector2(px - 26.0, py + 16.0), Vector2(8.0, 3.0)), _alpha(_color("rgba(78,96,122,0.54)"), pad_alpha))
			_add_rect(commands, Rect2(Vector2(px + 18.0, py + 16.0), Vector2(8.0, 3.0)), _alpha(_color("rgba(78,96,122,0.54)"), pad_alpha))
			_add_poly(
				commands,
				[
					Vector2(px - 10.0, py - 18.0),
					Vector2(px, py - 28.0),
					Vector2(px + 12.0, py - 20.0)
				],
				_alpha(_color("rgba(152,196,228,0.46)"), pad_alpha),
				true,
				1.4
			)
	elif chap <= 4:
		var tower_alpha: float = 0.12 + sin(t * 1.15) * 0.03
		for i in range(7):
			var wx: float = float(i) * 220.0 - fposmod(cam_x * 0.23 + t * 5.0, 220.0)
			var wy: float = 96.0 + float(i % 3) * 26.0
			_add_rect(commands, Rect2(Vector2(wx - 26.0, wy - 8.0), Vector2(52.0, 70.0)), _alpha(_color("rgba(28,36,52,0.84)"), tower_alpha))
			_add_rect(commands, Rect2(Vector2(wx - 22.0, wy - 4.0), Vector2(44.0, 62.0)), _alpha(_color("rgba(74,92,118,0.5)"), tower_alpha))
			_add_poly(
				commands,
				[
					Vector2(wx - 16.0, wy + 52.0),
					Vector2(wx - 4.0, wy + 14.0),
					Vector2(wx + 8.0, wy + 24.0),
					Vector2(wx + 16.0, wy + 8.0),
					Vector2(wx + 16.0, wy + 52.0)
				],
				_alpha(_color("rgba(156,222,255,0.26)") if i % 2 == 0 else _alpha(_color("rgba(198,160,246,0.24)"), 1.0), tower_alpha),
				false
			)

	if chap <= 2:
		var post_alpha: float = 0.12 + sin(t * 1.1) * 0.03
		for i in range(4):
			var px2: float = float(i) * 360.0 - fposmod(cam_x * 0.16 + t * 7.0, 360.0)
			var py2: float = ground_y - 106.0 - float(i % 2) * 8.0
			_add_rect(commands, Rect2(Vector2(px2 - 20.0, py2 - 20.0), Vector2(40.0, 20.0)), _alpha(_color("rgba(30,38,50,0.78)"), post_alpha))
			_add_rect(commands, Rect2(Vector2(px2 - 6.0, py2 - 44.0), Vector2(12.0, 24.0)), _alpha(_color("rgba(30,38,50,0.78)"), post_alpha))
			_add_rect(commands, Rect2(Vector2(px2 - 16.0, py2 - 17.0), Vector2(32.0, 3.0)), _alpha(_color("rgba(86,104,130,0.5)"), post_alpha))
			_add_rect(commands, Rect2(Vector2(px2 - 2.0, py2 - 40.0), Vector2(4.0, 10.0)), _alpha(_color("rgba(180,214,244,0.25)"), post_alpha))

	if chap >= 2 and chap <= 4:
		var gate_alpha: float = 0.12 + sin(t * 1.7) * 0.03
		for i in range(6):
			var gx: float = float(i) * 240.0 - fposmod(cam_x * 0.25 + t * 8.0, 240.0)
			var gy: float = 110.0 + float(i % 3) * 28.0
			_add_rect(commands, Rect2(Vector2(gx - 20.0, gy - 10.0), Vector2(40.0, 52.0)), _alpha(_color("rgba(34,42,60,0.8)"), gate_alpha))
			_add_poly(
				commands,
				[
					Vector2(gx, gy - 2.0),
					Vector2(gx + 12.0, gy + 18.0),
					Vector2(gx, gy + 36.0),
					Vector2(gx - 12.0, gy + 18.0)
				],
				_alpha(_color("rgba(146,218,255,0.25)") if i % 2 == 0 else _alpha(_color("rgba(208,168,255,0.22)"), 1.0), gate_alpha),
				false
			)

	if chap >= 4:
		var shard_alpha: float = 0.16 + sin(t * 1.8) * 0.04
		for i in range(6):
			var fx: float = float(i) * 300.0 - fposmod(cam_x * 0.34 + t * 22.0, 300.0)
			var fy: float = 78.0 + float(i % 4) * 44.0 + sin(t * 1.2 + float(i) * 0.6) * 6.0
			_add_poly(
				commands,
				[
					Vector2(fx - 36.0, fy - 16.0),
					Vector2(fx - 8.0, fy + 8.0),
					Vector2(fx + 14.0, fy - 6.0),
					Vector2(fx + 34.0, fy + 20.0)
				],
				_alpha(_color("rgba(130,240,255,0.62)") if i % 2 == 0 else _alpha(_color("rgba(255,168,222,0.58)"), 1.0), shard_alpha),
				true,
				1.8
			)
			_add_ellipse(commands, Vector2(fx + 2.0, fy + 6.0), 34.0, 9.0, _alpha(_color("rgba(166,224,255,0.1)"), shard_alpha))

	if chap >= 5:
		var core_alpha: float = 0.13 + sin(t * 2.1) * 0.03
		for i in range(5):
			var core_x: float = float(i) * 320.0 - fposmod(cam_x * 0.29 + t * 16.0, 320.0)
			var core_y: float = 92.0 + float(i) * 40.0
			var core_color: Color = _alpha(_color("rgba(134,240,255,0.56)") if i % 2 == 0 else _alpha(_color("rgba(255,170,224,0.54)"), 1.0), core_alpha)
			_add_arc(commands, Vector2(core_x, core_y), 18.0 + float(i % 3) * 5.0, 0.0, TWO_PI, core_color, true, 1.6)
			_add_arc(commands, Vector2(core_x, core_y), 7.0 + float(i % 2) * 3.0, 0.0, TWO_PI, core_color, true, 1.6)
			_add_poly(commands, [Vector2(core_x - 26.0, core_y - 2.0), Vector2(core_x + 26.0, core_y + 2.0)], core_color, true, 1.6)

	if chap <= 2:
		var lamp_alpha: float = 0.14 + sin(t * 0.8) * 0.03
		for i in range(5):
			var lamp_x: float = float(i) * 300.0 - fposmod(cam_x * 0.18 + t * 11.0, 300.0)
			var lamp_y: float = ground_y - 88.0 - float(i % 2) * 6.0
			_add_rect(commands, Rect2(Vector2(lamp_x - 18.0, lamp_y - 10.0), Vector2(36.0, 12.0)), _alpha(_color("rgba(28,36,50,0.8)"), lamp_alpha))
			_add_rect(commands, Rect2(Vector2(lamp_x - 4.0, lamp_y - 26.0), Vector2(8.0, 16.0)), _alpha(_color("rgba(28,36,50,0.8)"), lamp_alpha))
			_add_arc(commands, Vector2(lamp_x, lamp_y - 22.0), 7.0, 0.0, TWO_PI, _color("rgba(188,226,255,0.8)") if i % 2 == 0 else _color("rgba(214,194,255,0.75)"), false)

	if chap >= 3 and chap <= 5:
		var sigil_alpha: float = 0.12 + sin(t * 1.6) * 0.03
		for i in range(4):
			var sx3: float = float(i) * 340.0 - fposmod(cam_x * 0.23 + t * 6.0, 340.0)
			var sy3: float = 124.0 + float(i % 2) * 36.0
			var sigil_color: Color = _alpha(_color("rgba(152,220,255,0.26)") if i % 2 == 0 else _alpha(_color("rgba(214,176,255,0.24)"), 1.0), sigil_alpha)
			_add_rect(commands, Rect2(Vector2(sx3 - 24.0, sy3 - 12.0), Vector2(48.0, 64.0)), _alpha(_color("rgba(30,40,58,0.82)"), sigil_alpha))
			_add_arc(commands, Vector2(sx3, sy3 + 18.0), 12.0, 0.0, TWO_PI, sigil_color, false)
			_add_rect(commands, Rect2(Vector2(sx3 - 1.5, sy3 + 6.0), Vector2(3.0, 24.0)), sigil_color)
			_add_rect(commands, Rect2(Vector2(sx3 - 10.0, sy3 + 17.0), Vector2(20.0, 3.0)), sigil_color)

	if chap <= 2:
		var arch_alpha: float = 0.1 + sin(t * 0.9) * 0.02
		for i in range(5):
			var ax: float = float(i) * 320.0 - fposmod(cam_x * 0.18 + t * 7.0, 320.0)
			var ay: float = ground_y - 118.0 - float(i % 2) * 12.0
			_add_rect(commands, Rect2(Vector2(ax - 30.0, ay + 12.0), Vector2(60.0, 8.0)), _alpha(_color("rgba(28,38,52,0.82)"), arch_alpha))
			_add_rect(commands, Rect2(Vector2(ax - 24.0, ay - 36.0), Vector2(10.0, 48.0)), _alpha(_color("rgba(28,38,52,0.82)"), arch_alpha))
			_add_rect(commands, Rect2(Vector2(ax + 14.0, ay - 36.0), Vector2(10.0, 48.0)), _alpha(_color("rgba(28,38,52,0.82)"), arch_alpha))
			_add_rect(commands, Rect2(Vector2(ax - 24.0, ay - 40.0), Vector2(48.0, 6.0)), _alpha(_color("rgba(28,38,52,0.82)"), arch_alpha))
			_add_arc(commands, Vector2(ax, ay - 16.0), 12.0, PI, TWO_PI, _alpha(_color("rgba(152,188,220,0.36)"), arch_alpha), true, 1.2)

	if chap >= 3 and chap <= 5:
		var seal_alpha: float = 0.095 + sin(t * 1.2) * 0.02
		for i in range(5):
			var rx2: float = float(i) * 280.0 - fposmod(cam_x * 0.22 + t * 8.0, 280.0)
			var ry2: float = 118.0 + float(i % 3) * 36.0
			var seal_color: Color = _alpha(_color("rgba(146,220,255,0.3)") if i % 2 == 0 else _alpha(_color("rgba(210,172,255,0.28)"), 1.0), seal_alpha)
			_add_rect(commands, Rect2(Vector2(rx2 - 22.0, ry2 - 8.0), Vector2(44.0, 58.0)), _alpha(_color("rgba(30,40,58,0.84)"), seal_alpha))
			_add_arc(commands, Vector2(rx2, ry2 + 18.0), 12.0, 0.0, TWO_PI, seal_color, true, 1.3)
			_add_poly(commands, [Vector2(rx2 - 10.0, ry2 + 18.0), Vector2(rx2 + 10.0, ry2 + 18.0)], seal_color, true, 1.3)
			_add_poly(commands, [Vector2(rx2, ry2 + 8.0), Vector2(rx2, ry2 + 28.0)], seal_color, true, 1.3)

	if chap >= 5:
		var tri_alpha: float = 0.085 + sin(t * 1.45) * 0.02
		for i in range(4):
			var vx: float = float(i) * 340.0 - fposmod(cam_x * 0.27 + t * 10.0, 340.0)
			var vy: float = 92.0 + float(i) * 48.0
			var tri_color: Color = _alpha(_color("rgba(132,236,255,0.32)") if i % 2 == 0 else _alpha(_color("rgba(255,168,224,0.3)"), 1.0), tri_alpha)
			_add_poly(
				commands,
				[
					Vector2(vx, vy - 24.0),
					Vector2(vx + 22.0, vy + 56.0),
					Vector2(vx - 22.0, vy + 56.0)
				],
				_alpha(_color("rgba(26,36,54,0.86)"), tri_alpha),
				false
			)
			_add_poly(commands, [Vector2(vx - 8.0, vy + 4.0), Vector2(vx + 8.0, vy + 22.0)], tri_color, true, 1.4)
			_add_poly(commands, [Vector2(vx + 8.0, vy + 4.0), Vector2(vx - 8.0, vy + 22.0)], tri_color, true, 1.4)

	if chap <= 2:
		var marker_alpha: float = 0.08 + sin(t * 0.75) * 0.015
		for i in range(6):
			var mx: float = float(i) * 260.0 - fposmod(cam_x * 0.16 + t * 6.0, 260.0)
			var my: float = ground_y - 94.0 - float(i % 3) * 7.0
			_add_rect(commands, Rect2(Vector2(mx - 12.0, my - 22.0), Vector2(24.0, 22.0)), _alpha(_color("rgba(26,34,48,0.86)"), marker_alpha))
			_add_rect(commands, Rect2(Vector2(mx - 4.0, my - 36.0), Vector2(8.0, 14.0)), _alpha(_color("rgba(26,34,48,0.86)"), marker_alpha))
			_add_arc(commands, Vector2(mx, my - 18.0), 7.0, PI, TWO_PI, _alpha(_color("rgba(150,184,216,0.26)"), marker_alpha), true, 1.1)

	if chap >= 3 and chap <= 5:
		var fan_alpha: float = 0.078 + sin(t * 1.05) * 0.016
		for i in range(5):
			var fan_x: float = float(i) * 300.0 - fposmod(cam_x * 0.21 + t * 7.0, 300.0)
			var fan_y: float = 102.0 + float(i % 2) * 44.0
			var fan_points: Array = [
				Vector2(fan_x - 28.0, fan_y - 12.0),
				Vector2(fan_x + 28.0, fan_y - 12.0),
				Vector2(fan_x + 58.0, fan_y + 56.0),
				Vector2(fan_x - 58.0, fan_y + 56.0)
			]
			var fan_mid: Color = _alpha(_color("rgba(142,220,255,0.25)") if i % 2 == 0 else _alpha(_color("rgba(214,174,255,0.23)"), 1.0), fan_alpha)
			_add_grad_poly(
				commands,
				fan_points,
				_get_linear_tex(
					Vector2(0.5, 0.0),
					Vector2(0.5, 1.0),
					[0.0, 0.48, 1.0],
					[_color("rgba(255,255,255,0)"), fan_mid, _color("rgba(255,255,255,0)")]
				),
				_bbox_uvs(fan_points),
				1.0
			)

	if chap >= 5:
		var halo_alpha: float = 0.072 + sin(t * 1.22) * 0.015
		for i in range(4):
			var hx: float = float(i) * 360.0 - fposmod(cam_x * 0.24 + t * 9.0, 360.0)
			var hy: float = 86.0 + float(i) * 50.0
			var halo_color: Color = _alpha(_color("rgba(132,236,255,0.3)") if i % 2 == 0 else _alpha(_color("rgba(255,170,224,0.28)"), 1.0), halo_alpha)
			_add_arc(commands, Vector2(hx, hy), 22.0, 0.0, TWO_PI, halo_color, true, 1.4)
			_add_poly(commands, [Vector2(hx - 16.0, hy + 2.0), Vector2(hx + 16.0, hy - 2.0)], halo_color, true, 1.4)


func _draw_overlays(commands: Array, state) -> void:
	var stage: Vector2 = _get_stage_size()
	var w: float = stage.x
	var h: float = stage.y
	var ground_y: float = _get_ground_y(state)
	var chap: int = _get_chapter_index(state)
	var style: Dictionary = _get_style(chap)
	var cam_x: float = float(_get_field(state, "camX", 0.0))
	var t: float = float(_get_field(state, "animTime", 0.0))
	var vitality: float = clamp(float(_get_field(state, "stageVitality", 0.0)) / 100.0, 0.0, 1.0)

	if chap >= 1:
		_add_grad_rect(
			commands,
			Rect2(Vector2(0.0, ground_y - 30.0), Vector2(w, 54.0)),
			_get_linear_tex(
				Vector2(0.5, 0.0),
				Vector2(0.5, 1.0),
				[0.0, 0.55, 1.0],
				[
					_color("rgba(255,255,255,0)"),
					_color("rgba(130,228,255,0.12)") if chap >= 4 else _color("rgba(150,198,238,0.1)"),
					_color("rgba(255,255,255,0)")
				]
			),
			1.0
		)

	_add_grad_rect(
		commands,
		Rect2(Vector2(0.0, ground_y - 120.0), Vector2(w, h - ground_y + 120.0)),
		_get_linear_tex(
			Vector2(0.5, 0.0),
			Vector2(0.5, 1.0),
			[0.0, 1.0],
			[_color("rgba(140,168,190,0)"), _color(style["fogNear"])]
		),
		1.0
	)

	for i in range(3):
		var band_y: float = ground_y - 168.0 + float(i) * 42.0 + sin(t * (0.5 + float(i) * 0.2)) * 6.0
		_add_grad_rect(
			commands,
			Rect2(Vector2(0.0, band_y - 14.0), Vector2(w, 36.0)),
			_get_linear_tex(
				Vector2(0.5, 0.0),
				Vector2(0.5, 1.0),
				[0.0, 0.45, 1.0],
				[
					_color("rgba(162,196,224,0)"),
					_color("rgba(140,214,236,0.13)") if chap >= 3 else _color(style["fogBand"]),
					_color("rgba(102,126,148,0)")
				]
			),
			1.0
		)

	if chap >= 1:
		var cloud_alpha: float = 0.09 + sin(t * 0.9) * 0.02
		for i in range(6):
			var cloud_x: float = float(i) * 300.0 - fposmod(cam_x * 0.12 + t * 10.0, 300.0)
			var cloud_y: float = 136.0 + float(i % 3) * 32.0 + sin(t * 0.8 + float(i) * 0.7) * 6.0
			var cloud_points: Array = _ellipse_points(Vector2(cloud_x, cloud_y), 68.0 + float(i % 2) * 12.0, 14.0 + float(i % 3) * 2.0, 24)
			var cloud_mid: Color = _alpha(_color("rgba(178,228,255,0.4)") if chap >= 4 else _color("rgba(158,190,224,0.36)"), cloud_alpha)
			_add_grad_poly(
				commands,
				cloud_points,
				_get_linear_tex(
					Vector2(0.0, 0.5),
					Vector2(1.0, 0.5),
					[0.0, 0.5, 1.0],
					[_color("rgba(174,206,232,0)"), cloud_mid, _color("rgba(174,206,232,0)")]
				),
				_bbox_uvs(cloud_points),
				1.0
			)

	if chap >= 4:
		var haze_alpha: float = 0.075 + sin(t * 1.45) * 0.02
		for i in range(5):
			var haze_x: float = float(i) * 260.0 - fposmod(cam_x * 0.3 + t * 18.0, 260.0)
			var haze_mid: Color = _alpha(_color("rgba(124,236,255,0.22)") if i % 2 == 0 else _color("rgba(255,166,224,0.2)"), haze_alpha)
			_add_grad_rect(
				commands,
				Rect2(Vector2(haze_x - 22.0, 80.0), Vector2(44.0, ground_y - 60.0)),
				_get_linear_tex(
					Vector2(0.5, 0.0),
					Vector2(0.5, 1.0),
					[0.0, 0.46, 1.0],
					[_color("rgba(255,255,255,0)"), haze_mid, _color("rgba(255,255,255,0)")]
				),
				1.0
			)

	if chap >= 5:
		var arc_alpha: float = 0.12 + sin(t * 1.2) * 0.03
		for i in range(4):
			var ax: float = float(i) * 340.0 - fposmod(cam_x * 0.26 + t * 12.0, 340.0)
			var ay: float = 98.0 + float(i) * 52.0
			var arc_color: Color = _alpha(_color("rgba(134,238,255,0.58)") if i % 2 == 0 else _alpha(_color("rgba(255,170,226,0.54)"), 1.0), arc_alpha)
			_add_poly(commands, _quad_points(Vector2(ax - 32.0, ay + 26.0), Vector2(ax + 8.0, ay - 18.0), Vector2(ax + 34.0, ay + 20.0), 12), arc_color, true, 1.8)
			_add_poly(
				commands,
				[
					Vector2(ax - 18.0, ay + 28.0),
					Vector2(ax - 2.0, ay + 6.0),
					Vector2(ax + 16.0, ay + 24.0)
				],
				arc_color,
				true,
				1.8
			)

	var random_event = _get_field(state, "randomEvent", {})
	if bool(_get_field(random_event, "active", false)):
		var event_id: String = str(_get_field(random_event, "id", ""))
		var event_color: Color = _color("rgba(255,196,124,0.18)") if event_id == "duelverse" else (_color("rgba(255,122,166,0.16)") if event_id == "chaos" else (_color("rgba(126,234,255,0.16)") if event_id == "soulrain" else _color("rgba(174,198,255,0.14)")))
		var beam_pulse: float = 0.08 + max(0.0, sin(t * 5.2)) * 0.06
		var beam_tex: Texture2D = _get_linear_tex(
			Vector2(0.5, 0.0),
			Vector2(0.5, 1.0),
			[0.0, 0.25, 1.0],
			[_color("rgba(255,255,255,0)"), event_color, _color("rgba(255,255,255,0)")]
		)
		for i in range(4):
			var beam_x: float = (float(i) + 0.5) * (w / 4.0) + sin(t * (0.9 + float(i) * 0.22)) * 32.0
			var beam_points: Array = [
				Vector2(beam_x - 18.0, 0.0),
				Vector2(beam_x + 18.0, 0.0),
				Vector2(beam_x + 120.0, ground_y + 10.0),
				Vector2(beam_x - 120.0, ground_y + 10.0)
			]
			_add_grad_poly(commands, beam_points, beam_tex, _bbox_uvs(beam_points), beam_pulse + float(i) * 0.015)

	var neon_left: Color = _rgba(86.0, 226.0, 255.0, 0.06 + vitality * 0.08) if chap >= 3 else _color(style["neonA"])
	var neon_mid: Color = _rgba(255.0, 107.0, 184.0, 0.07 + vitality * 0.09) if chap >= 3 else _color(style["neonB"])
	var neon_right: Color = _rgba(99.0, 120.0, 255.0, 0.06 + vitality * 0.08) if chap >= 3 else _color(style["neonC"])
	_add_grad_rect(commands, Rect2(Vector2.ZERO, stage), _get_linear_tex(Vector2(0.0, 0.5), Vector2(1.0, 0.5), [0.0, 0.5, 1.0], [neon_left, neon_mid, neon_right]), 1.0)

	if vitality > 0.3:
		var act_band: Color = _rgba(255.0, 202.0, 150.0, 0.06 + vitality * 0.07) if chap >= 5 else _rgba(178.0, 220.0, 255.0, 0.05 + vitality * 0.06)
		_add_grad_rect(
			commands,
			Rect2(Vector2(0.0, ground_y - 290.0), Vector2(w, 220.0)),
			_get_linear_tex(
				Vector2(0.5, 0.0),
				Vector2(0.5, 1.0),
				[0.0, 0.5, 1.0],
				[_color("rgba(255,255,255,0)"), act_band, _color("rgba(255,255,255,0)")]
			),
			1.0
		)

	if chap >= 3:
		var scan_alpha: float = 0.08 if chap >= 5 else 0.055
		var scan_color: Color = _alpha(_color("rgba(255,148,204,0.42)") if chap >= 5 else _color("rgba(132,232,255,0.34)"), scan_alpha)
		for y in range(20, int(h), 24):
			var wobble: float = sin(t * 1.8 + float(y) * 0.04) * 12.0
			_add_rect(commands, Rect2(Vector2(-20.0 + wobble, float(y)), Vector2(w + 40.0, 1.0)), scan_color)


func _get_stage_size() -> Vector2:
	return Vector2(
		float(ProjectSettings.get_setting("display/window/size/viewport_width", DEFAULT_STAGE_W)),
		float(ProjectSettings.get_setting("display/window/size/viewport_height", DEFAULT_STAGE_H))
	)


func _get_ground_y(state) -> float:
	var goal = _get_field(state, "goal", {})
	if _has_field(goal, "y"):
		return float(_get_field(goal, "y", DEFAULT_GROUND_Y - 220.0)) + 220.0
	return DEFAULT_GROUND_Y


func _get_chapter_index(state) -> int:
	var chapter = _get_field(state, "chapter", {})
	return clamp(int(_get_field(chapter, "index", 0)), 0, _SCENE_STYLES.size() - 1)


func _get_style(chap: int) -> Dictionary:
	return _SCENE_STYLES[clamp(chap, 0, _SCENE_STYLES.size() - 1)]


func _get_linear_tex(p0: Vector2, p1: Vector2, stops: Array, colors: Array) -> Texture2D:
	var key := "lin|%s|%s|%s|%s" % [str(p0), str(p1), str(stops), str(colors)]
	if not _linear_cache.has(key):
		_linear_cache[key] = _gradients.make_linear_texture(p0, p1, stops, colors)
	return _linear_cache[key]


func _get_radial_tex(center: Vector2, inner_r: float, outer_r: float, stops: Array, colors: Array) -> Texture2D:
	var key := "rad|%s|%s|%s|%s|%s" % [str(center), str(inner_r), str(outer_r), str(stops), str(colors)]
	if not _radial_cache.has(key):
		_radial_cache[key] = _gradients.make_radial_texture(center, inner_r, outer_r, stops, colors)
	return _radial_cache[key]


func _get_field(container, key: String, fallback):
	if container == null:
		return fallback
	if container is Dictionary:
		return container.get(key, fallback)
	if container is Object:
		for item in container.get_property_list():
			if str(item.get("name", "")) == key:
				var value = container.get(key)
				return fallback if value == null else value
	return fallback


func _has_field(container, key: String) -> bool:
	if container == null:
		return false
	if container is Dictionary:
		return container.has(key)
	if container is Object:
		for item in container.get_property_list():
			if str(item.get("name", "")) == key:
				return true
	return false


func _rgba(r: float, g: float, b: float, a: float) -> Color:
	return Color(r / 255.0, g / 255.0, b / 255.0, a)


func _color(text) -> Color:
	var s := str(text).strip_edges()
	if s.begins_with("rgba("):
		var p := s.trim_prefix("rgba(").trim_suffix(")").split(",", false)
		if p.size() == 4:
			return _rgba(float(p[0]), float(p[1]), float(p[2]), float(p[3]))
	if s.begins_with("rgb("):
		var p2 := s.trim_prefix("rgb(").trim_suffix(")").split(",", false)
		if p2.size() == 3:
			return _rgba(float(p2[0]), float(p2[1]), float(p2[2]), 1.0)
	return Color.from_string(s, Color(1.0, 1.0, 1.0, 1.0))


func _alpha(c: Color, a: float) -> Color:
	return Color(c.r, c.g, c.b, c.a * a)


func _add_rect(commands: Array, rect: Rect2, color: Color) -> void:
	commands.append({
		"type": "rect",
		"rect": rect,
		"color": Color(color.r, color.g, color.b, 1.0),
		"alpha": color.a
	})


func _add_poly(commands: Array, points: Array, color: Color, stroke: bool, line_width: float = 1.0) -> void:
	commands.append({
		"type": "poly",
		"points": points,
		"closed": not stroke,
		"color": color,
		"stroke": stroke,
		"line_width": line_width
	})


func _add_arc(commands: Array, center: Vector2, radius: float, a0: float, a1: float, color: Color, stroke: bool, line_width: float = 1.0) -> void:
	commands.append({
		"type": "arc",
		"cx": center.x,
		"cy": center.y,
		"r": radius,
		"a0": a0,
		"a1": a1,
		"color": color,
		"line_width": line_width,
		"stroke": stroke
	})


func _add_ellipse(commands: Array, center: Vector2, rx: float, ry: float, color: Color) -> void:
	commands.append({
		"type": "ellipse",
		"cx": center.x,
		"cy": center.y,
		"rx": rx,
		"ry": ry,
		"rot": 0.0,
		"a0": 0.0,
		"a1": TWO_PI,
		"color": color,
		"line_width": 1.0,
		"stroke": false
	})


func _add_grad_rect(commands: Array, rect: Rect2, tex: Texture2D, alpha: float = 1.0) -> void:
	commands.append(RenderCommands.grad_rect_cmd(tex, rect, alpha))


func _add_grad_poly(commands: Array, points: Array, tex: Texture2D, uvs: Array, alpha: float = 1.0) -> void:
	commands.append(RenderCommands.grad_poly_cmd(tex, points, alpha, uvs))


func _disc_points(center: Vector2, radius: float, segments: int = 20) -> Array:
	var pts: Array = []
	for i in range(segments):
		var a := TWO_PI * float(i) / float(segments)
		pts.append(center + Vector2(cos(a), sin(a)) * radius)
	return pts


func _disc_uvs(points: Array, center: Vector2, radius: float) -> Array:
	var uvs: Array = []
	for p in points:
		uvs.append(Vector2(
			0.5 + (p.x - center.x) / (radius * 2.0),
			0.5 + (p.y - center.y) / (radius * 2.0)
		))
	return uvs


func _quad_points(p0: Vector2, p1: Vector2, p2: Vector2, segments: int = 14) -> Array:
	var pts: Array = []
	for i in range(segments + 1):
		var t := float(i) / float(segments)
		var omt := 1.0 - t
		pts.append(omt * omt * p0 + 2.0 * omt * t * p1 + t * t * p2)
	return pts


func _ellipse_points(center: Vector2, rx: float, ry: float, segments: int = 24) -> Array:
	var pts: Array = []
	for i in range(segments):
		var a := TWO_PI * float(i) / float(segments)
		pts.append(center + Vector2(cos(a) * rx, sin(a) * ry))
	return pts


func _bbox_uvs(points: Array) -> Array:
	if points.is_empty():
		return []
	var min_x: float = points[0].x
	var max_x: float = points[0].x
	var min_y: float = points[0].y
	var max_y: float = points[0].y
	for p in points:
		min_x = min(min_x, p.x)
		max_x = max(max_x, p.x)
		min_y = min(min_y, p.y)
		max_y = max(max_y, p.y)
	var span_x: float = max(1.0, max_x - min_x)
	var span_y: float = max(1.0, max_y - min_y)
	var uvs: Array = []
	for p in points:
		uvs.append(Vector2((p.x - min_x) / span_x, (p.y - min_y) / span_y))
	return uvs


func _add_disc_gradient(commands: Array, center: Vector2, radius: float, inner_ratio: float, colors: Array, stops: Array) -> void:
	var points: Array = _disc_points(center, radius, 24)
	var uvs: Array = _disc_uvs(points, center, radius)
	var tex: Texture2D = _get_radial_tex(Vector2(0.5, 0.5), 64.0 * inner_ratio, 64.0, stops, colors)
	_add_grad_poly(commands, points, tex, uvs, 1.0)


func _add_ribbon(commands: Array, p0: Vector2, p1: Vector2, p2: Vector2, width: float, mid_color: Color) -> void:
	var curve: Array = _quad_points(p0, p1, p2, 16)
	var left: Array = []
	var right: Array = []
	var left_uvs: Array = []
	var right_uvs: Array = []
	var total_len: float = 0.0
	for i in range(curve.size() - 1):
		total_len += curve[i].distance_to(curve[i + 1])
	var walk: float = 0.0
	for i in range(curve.size()):
		var cur: Vector2 = curve[i]
		var tangent: Vector2
		if i == 0:
			tangent = curve[1] - cur
		elif i == curve.size() - 1:
			tangent = cur - curve[i - 1]
		else:
			tangent = curve[i + 1] - curve[i - 1]
		if tangent.length() <= 0.0001:
			tangent = Vector2.RIGHT
		var normal: Vector2 = tangent.normalized().orthogonal() * (width * 0.5)
		var u: float = 0.0 if total_len <= 0.0001 else walk / total_len
		left.append(cur + normal)
		right.append(cur - normal)
		left_uvs.append(Vector2(u, 0.0))
		right_uvs.append(Vector2(u, 1.0))
		if i < curve.size() - 1:
			walk += cur.distance_to(curve[i + 1])
	var points: Array = left.duplicate()
	var uvs: Array = left_uvs.duplicate()
	for i in range(right.size() - 1, -1, -1):
		points.append(right[i])
		uvs.append(right_uvs[i])
	var tex: Texture2D = _get_linear_tex(
		Vector2(0.0, 0.5),
		Vector2(1.0, 0.5),
		[0.0, 0.5, 1.0],
		[_alpha(mid_color, 0.0), mid_color, _alpha(mid_color, 0.0)]
	)
	_add_grad_poly(commands, points, tex, uvs, 1.0)

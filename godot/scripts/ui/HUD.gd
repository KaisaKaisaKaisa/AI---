extends CanvasLayer

signal start_requested
signal poster_continue_requested

@onready var root: Control = $Root
@onready var intro_card: Control = $Root/IntroCard
@onready var poster_overlay: Control = $Root/PosterOverlay
@onready var poster_button: Button = $Root/IntroCard/IntroContent/IntroActions/PosterButton
@onready var start_button: Button = $Root/IntroCard/IntroContent/IntroActions/StartButton
@onready var poster_continue_button: Button = $Root/PosterOverlay/PosterBoard/PosterContent/PosterContinue
@onready var applause_bar: TextureProgressBar = $Root/HudBottom/ApplauseBox/ApplauseBar
@onready var suspicion_bar: TextureProgressBar = $Root/HudBottom/SuspicionBox/SuspicionBar
@onready var progress_bar: TextureProgressBar = $Root/HudBottom/ProgressBox/ProgressBar
@onready var hint_label: Label = $Root/Hint
var boss_lock := 0.0

var hint_lock := 0.0

func _ready() -> void:
  _apply_bar_style(applause_bar, Color(0.49, 0.88, 0.65, 1.0))
  _apply_bar_style(suspicion_bar, Color(0.94, 0.53, 0.53, 1.0))
  _apply_bar_style(progress_bar, Color(0.55, 0.75, 0.98, 1.0))
  set_bars(82.0, 8.0, 0.0)
  if poster_overlay:
    poster_overlay.visible = false
  if poster_button and not poster_button.pressed.is_connected(_on_poster_button_pressed):
    poster_button.pressed.connect(_on_poster_button_pressed)
  if start_button and not start_button.pressed.is_connected(_on_start_button_pressed):
    start_button.pressed.connect(_on_start_button_pressed)
  if poster_continue_button and not poster_continue_button.pressed.is_connected(_on_poster_continue_pressed):
    poster_continue_button.pressed.connect(_on_poster_continue_pressed)

func _process(delta: float) -> void:
  if hint_lock > 0.0:
    hint_lock = max(0.0, hint_lock - delta)
  if boss_lock > 0.0:
    boss_lock = max(0.0, boss_lock - delta)

func set_bars(applause: float, suspicion: float, progress: float) -> void:
  applause_bar.value = clamp(applause, 0.0, 100.0)
  suspicion_bar.value = clamp(suspicion, 0.0, 120.0)
  progress_bar.value = clamp(progress, 0.0, 100.0)

func set_hint(text: String, lock_time: float = 0.0) -> void:
  if hint_lock > 0.0:
    return
  hint_label.text = text
  hint_lock = max(lock_time, 0.0)

func set_room_status(text: String) -> void:
  set_hint(text, 0.6)

func set_contract_status(text: String) -> void:
  set_hint(text, 0.6)

func set_event_status(text: String) -> void:
  set_hint(text, 0.6)

func set_boss_prompt(text: String, lock_time: float = 0.0) -> void:
  if boss_lock > 0.0:
    return
  hint_label.text = text
  boss_lock = max(lock_time, 0.0)

func show_intro(show: bool) -> void:
  intro_card.visible = show

func show_poster(show: bool) -> void:
  poster_overlay.visible = show

func _on_poster_button_pressed() -> void:
  show_poster(true)

func _on_start_button_pressed() -> void:
  emit_signal("start_requested")

func _on_poster_continue_pressed() -> void:
  show_poster(false)
  emit_signal("poster_continue_requested")

func _apply_bar_style(bar: TextureProgressBar, fill_color: Color) -> void:
  bar.min_value = 0.0
  bar.max_value = 100.0
  bar.step = 0.1
  var bar_size: Vector2 = bar.custom_minimum_size
  var tex_w: int = max(2, int(bar_size.x))
  var tex_h: int = max(2, int(bar_size.y))
  var under := _make_tex(Color(0.0, 0.0, 0.0, 0.45), tex_w, tex_h)
  var over := _make_tex(Color(1.0, 1.0, 1.0, 0.12), tex_w, tex_h)
  var fill := _make_tex(fill_color, tex_w, tex_h)
  bar.texture_under = under
  bar.texture_progress = fill
  bar.texture_over = over

func _make_tex(color: Color, width: int = 2, height: int = 2) -> Texture2D:
  var img := Image.create(width, height, false, Image.FORMAT_RGBA8)
  img.fill(color)
  return ImageTexture.create_from_image(img)

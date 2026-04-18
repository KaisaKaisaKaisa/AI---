extends CanvasLayer

@onready var applause_bar: TextureProgressBar = $ApplauseBar
@onready var suspicion_bar: TextureProgressBar = $SuspicionBar
@onready var progress_bar: TextureProgressBar = $ProgressBar
@onready var hint_label: Label = $HintLabel
@onready var boss_label: Label = $BossLabel
@onready var prime_bar: TextureProgressBar = $PrimeBar
@onready var overclock_bar: TextureProgressBar = $OverclockBar
@onready var zero_bar: TextureProgressBar = $ZeroBar
@onready var timeflow_label: Label = $TimeflowLabel
@onready var boss_prompt_label: Label = $BossPromptLabel

var hint_lock := 0.0
var timeflow_lock := 0.0
var boss_lock := 0.0

func _ready() -> void:
  _apply_bar_style(applause_bar, Color(0.36, 0.82, 1.0, 1.0))
  _apply_bar_style(suspicion_bar, Color(1.0, 0.42, 0.56, 1.0))
  _apply_bar_style(progress_bar, Color(0.72, 0.92, 0.66, 1.0))
  _apply_bar_style(prime_bar, Color(0.64, 0.7, 1.0, 1.0))
  _apply_bar_style(overclock_bar, Color(0.45, 0.95, 1.0, 1.0))
  _apply_bar_style(zero_bar, Color(1.0, 0.78, 0.32, 1.0))
  set_bars(82.0, 8.0, 0.0)
  hint_label.text = "点击开始后进入舞台。"

func _process(delta: float) -> void:
  if hint_lock > 0.0:
    hint_lock = max(0.0, hint_lock - delta)
  if timeflow_lock > 0.0:
    timeflow_lock = max(0.0, timeflow_lock - delta)
  if boss_lock > 0.0:
    boss_lock = max(0.0, boss_lock - delta)

func set_bars(applause: float, suspicion: float, progress: float) -> void:
  applause_bar.value = clamp(applause, 0.0, 100.0)
  suspicion_bar.value = clamp(suspicion, 0.0, 100.0)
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

func set_timeflow_status(prime_active: bool, prime_timer: float, prime_cooldown: float,
    over_active: bool, over_timer: float, over_meter: float,
    zero_active: bool, zero_timer: float, zero_next: float, zero_queued: int,
    prime_cd_max: float = 4.8, zero_next_max: float = 15.0) -> void:
  var prime_total := 1.3
  var prime_cd_max_value := prime_cd_max
  var prime_value := 0.0
  if prime_active:
    prime_value = clamp(prime_timer / prime_total * 100.0, 0.0, 100.0)
  else:
    prime_value = clamp((prime_cd_max_value - prime_cooldown) / prime_cd_max_value * 100.0, 0.0, 100.0)
  prime_bar.value = prime_value

  if over_active:
    overclock_bar.value = clamp(over_timer / 6.0 * 100.0, 0.0, 100.0)
  else:
    overclock_bar.value = clamp(over_meter, 0.0, 100.0)

  if zero_active:
    zero_bar.value = clamp(zero_timer / 1.25 * 100.0, 0.0, 100.0)
  else:
    zero_bar.value = clamp((zero_next_max - zero_next) / max(0.1, zero_next_max) * 100.0, 0.0, 100.0)

func set_timeflow_prompt(text: String, lock_time: float = 0.0) -> void:
  if timeflow_lock > 0.0:
    return
  timeflow_label.text = text
  timeflow_lock = max(lock_time, 0.0)

func set_boss_prompt(text: String, lock_time: float = 0.0) -> void:
  if boss_lock > 0.0:
    return
  boss_prompt_label.text = text
  boss_lock = max(lock_time, 0.0)

func _apply_bar_style(bar: TextureProgressBar, fill_color: Color) -> void:
  bar.min_value = 0.0
  bar.max_value = 100.0
  bar.step = 0.1
  var under := _make_tex(Color(0.08, 0.1, 0.16, 0.75))
  var over := _make_tex(Color(1.0, 1.0, 1.0, 0.12))
  var fill := _make_tex(fill_color)
  bar.texture_under = under
  bar.texture_progress = fill
  bar.texture_over = over

func _make_tex(color: Color) -> Texture2D:
  var img := Image.create(2, 2, false, Image.FORMAT_RGBA8)
  img.fill(color)
  return ImageTexture.create_from_image(img)

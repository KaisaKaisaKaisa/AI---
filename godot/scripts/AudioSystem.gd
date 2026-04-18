extends Node

const CROSSFADE_TIME := 1.0
const SFX_POOL_SIZE := 6

var music_a: AudioStreamPlayer
var music_b: AudioStreamPlayer
var ui_player: AudioStreamPlayer
var sfx_pool: Array[AudioStreamPlayer] = []
var active_music_a := true
var target_pitch := 1.0

var bank := {
  "music_intro": "res://audio/music_intro.ogg",
  "music_stage": "res://audio/music_stage.ogg",
  "music_boss": "res://audio/music_boss.ogg",
  "music_result": "res://audio/music_result.ogg",
  "sfx_hit": "res://audio/sfx_hit.wav",
  "sfx_miss": "res://audio/sfx_miss.wav",
  "ui_counter": "res://audio/ui_counter.wav",
  "ui_execute": "res://audio/ui_execute.wav",
  "ui_fail": "res://audio/ui_fail.wav",
  "ui_event": "res://audio/ui_event.wav"
}

func _ready() -> void:
  music_a = _make_player("Music")
  music_b = _make_player("Music")
  ui_player = _make_player("UI")
  for _i in SFX_POOL_SIZE:
    sfx_pool.append(_make_player("SFX"))

func _process(delta: float) -> void:
  _apply_pitch(music_a, delta)
  _apply_pitch(music_b, delta)

func play_music(id: String) -> void:
  var stream := _load_stream(bank.get(id, ""))
  if not stream:
    return
  var incoming := music_a if not active_music_a else music_b
  var outgoing := music_b if not active_music_a else music_a
  incoming.stream = stream
  incoming.volume_db = -80.0
  incoming.play()
  _crossfade(outgoing, incoming)
  active_music_a = !active_music_a

func play_sfx(id: String) -> void:
  var stream := _load_stream(bank.get(id, ""))
  if not stream:
    return
  for player in sfx_pool:
    if not player.playing:
      player.stream = stream
      player.play()
      return

func play_ui(id: String) -> void:
  var stream := _load_stream(bank.get(id, ""))
  if not stream:
    return
  ui_player.stream = stream
  ui_player.play()

func set_time_scale(scale: float) -> void:
  target_pitch = clamp(scale, 0.08, 1.0)

func _apply_pitch(player: AudioStreamPlayer, delta: float) -> void:
  if not player:
    return
  player.pitch_scale = lerp(player.pitch_scale, target_pitch, min(1.0, delta * 6.0))

func _crossfade(outgoing: AudioStreamPlayer, incoming: AudioStreamPlayer) -> void:
  var tween := create_tween()
  tween.tween_property(outgoing, "volume_db", -80.0, CROSSFADE_TIME)
  tween.parallel().tween_property(incoming, "volume_db", -6.0, CROSSFADE_TIME)
  tween.tween_callback(func(): outgoing.stop())

func _make_player(bus: String) -> AudioStreamPlayer:
  var p := AudioStreamPlayer.new()
  p.bus = bus
  p.autoplay = false
  p.stream_paused = false
  add_child(p)
  return p

func _load_stream(path: String) -> AudioStream:
  if path == "":
    return null
  if not ResourceLoader.exists(path):
    return null
  return load(path)

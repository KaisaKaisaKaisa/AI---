extends Node

const FIXED_DT := 1.0 / 60.0
const VIEW_W := 1280.0
const CAMERA_EASE := 6.8

var acc := 0.0
var last_time := 0.0
var _reset_grace_timer := 0.0

var config_loader
var state
var input_buffer
var renderer
var hud
var chapters
var rooms
var contracts
var events
var timeflow
var boss_system
var _last_chapter_index := -1
var _reload_requests := 0
var _restart_requests := 0
var player_projectile_scene := preload("res://scenes/Projectile.tscn")
var enemy_scene := preload("res://scenes/Enemy.tscn")

@onready var world := $World
@onready var game_canvas := $GameCanvas
@onready var world_player: CharacterBody2D = $World/Player
@onready var world_camera: Camera2D = $World/Camera2D

func _ready() -> void:
  config_loader = load("res://scripts/core/ConfigLoader.gd").new()
  config_loader.load_all()
  state = load("res://scripts/core/GameState.gd").new()
  state.init_from_config(config_loader.game_config, config_loader.easy_tuning)
  state.pause = false

  input_buffer = load("res://scripts/core/InputBuffer.gd").new()
  renderer = load("res://scripts/core/Renderer.gd").new()
  chapters = load("res://scripts/ChapterSystem.gd").new()
  rooms = load("res://scripts/RoomSystem.gd").new()
  contracts = load("res://scripts/ContractSystem.gd").new()
  events = load("res://scripts/RandomEventSystem.gd").new()
  timeflow = load("res://scripts/TimeFlowSystem.gd").new()
  boss_system = load("res://scripts/BossSystem.gd").new()
  timeflow.name = "TimeFlow"
  boss_system.name = "BossSystem"
  timeflow.set_physics_process(false)
  add_child(timeflow)
  add_child(boss_system)
  add_child(chapters)
  add_child(rooms)
  add_child(contracts)
  add_child(events)

  hud = $HUD
  if hud and hud.has_signal("start_requested") and not hud.start_requested.is_connected(_on_hud_start_requested):
	hud.start_requested.connect(_on_hud_start_requested)
  if hud and hud.has_signal("poster_continue_requested") and not hud.poster_continue_requested.is_connected(_on_hud_poster_continue_requested):
	hud.poster_continue_requested.connect(_on_hud_poster_continue_requested)
  if contracts and contracts.has_method("bind_state"):
	contracts.bind_state(state)
  if contracts and contracts.has_method("bind_easy_tuning"):
	contracts.bind_easy_tuning(config_loader.easy_tuning)
  if contracts and contracts.has_method("bind_event_system"):
	contracts.bind_event_system(events)
  if events and events.has_method("bind_state"):
	events.bind_state(state)
  if world_player != null:
	world_player.timeflow = timeflow
	world_player.projectile_scene = player_projectile_scene
	if world_player.has_signal("card_fired"):
	  world_player.connect("card_fired", _on_player_card_fired)
	if world_player.has_signal("slash_hit"):
	  world_player.connect("slash_hit", _on_player_slash_hit)
  if timeflow and timeflow.has_signal("timeflow_prompt"):
	timeflow.connect("timeflow_prompt", _on_timeflow_prompt)
  if boss_system and boss_system.has_signal("boss_status_changed"):
	boss_system.connect("boss_status_changed", _on_boss_status_changed)
  if boss_system and boss_system.has_signal("boss_defeated"):
	boss_system.connect("boss_defeated", _on_boss_defeated)
  _sync_timeflow_from_state()
  chapters.connect("chapter_changed", _on_chapter_changed)
  rooms.connect("room_started", _on_room_started)
  rooms.connect("room_completed", _on_room_completed)
  rooms.connect("room_failed", _on_room_failed)
  contracts.connect("contract_started", _on_contract_started)
  contracts.connect("contract_completed", _on_contract_completed)
  contracts.connect("contract_failed", _on_contract_failed)
  events.connect("event_started", _on_event_started)
  events.connect("event_ended", _on_event_ended)

  _reset_boss_system_from_config()
  _apply_state_to_world_player()
  _reset_chapter_runtime()
  _reset_room_runtime()
  _sync_system_state()
  _last_chapter_index = int(state.chapter.index)
  _apply_mode_to_runtime()
  if hud:
	if hud.has_method("show_intro"):
	  hud.show_intro(str(state.mode) == "intro")
	if hud.has_method("show_poster"):
	  hud.show_poster(str(state.mode) == "poster")
  last_time = Time.get_ticks_msec() / 1000.0

func _process(_delta: float) -> void:
  var now = Time.get_ticks_msec() / 1000.0
  var dt = clamp(now - last_time, 0.0, 0.05)
  last_time = now
  state.frameDt = dt
  state.hintLock = max(0.0, float(state.hintLock) - dt)
  acc += dt
  while acc >= FIXED_DT:
	_update_game(FIXED_DT)
	acc -= FIXED_DT
  _render()

func _unhandled_input(event: InputEvent) -> void:
  if state == null:
	return
  if not (event is InputEventKey):
	return
  var key_event := event as InputEventKey
  if not key_event.pressed or key_event.echo:
	return

  if str(state.mode) == "poster":
	if key_event.keycode == KEY_ENTER or key_event.keycode == KEY_KP_ENTER:
	  _start_run()
	  get_viewport().set_input_as_handled()
	return

  if key_event.keycode == KEY_L or event.is_action_pressed("reload_level"):
	if str(state.mode) != "intro":
	  _reload_level_from_config()
	  get_viewport().set_input_as_handled()
	return

  if key_event.keycode == KEY_R or event.is_action_pressed("restart"):
	if str(state.mode) == "win" or str(state.mode) == "lose":
	  _restart_from_end_state()
	  get_viewport().set_input_as_handled()
	return

  if str(state.mode) == "running" and (key_event.keycode == KEY_P or event.is_action_pressed("pause")):
	state.pause = not bool(state.pause)
	state.hint = "已暂停，按 P 继续。" if bool(state.pause) else "继续演出。"
	state.hintLock = 0.8
	_apply_mode_to_runtime()
	get_viewport().set_input_as_handled()

func _update_game(dt: float) -> void:
  _sync_world_to_state(dt)
  if _reset_grace_timer > 0.0:
	_reset_grace_timer = max(0.0, _reset_grace_timer - dt)
	return
  if state.mode != "running" or bool(state.pause):
	return

  state.impactFlash = max(0.0, float(state.impactFlash) - dt * 3.6)
  if float(state.hitStop) > 0.0:
	state.hitStop = max(0.0, float(state.hitStop) - dt)
	state.animTime = float(state.animTime) + dt * 0.18
	return

  _step_timeflow(dt)
  var prime_scale: float = 1.0
  if bool(state.prime.active):
	prime_scale = 0.22 * float(state.runMods.primeSlowMul)
  var zero_scale: float = 1.0
  if bool(state.zeroBurst.active):
	zero_scale = 0.06

  var sim_dt: float = dt * min(prime_scale, zero_scale)
  state.animTime = float(state.animTime) + sim_dt
  _apply_runtime_decay(sim_dt)
  _update_spotlights(sim_dt)
  state.camShake = max(0.0, float(state.camShake) - sim_dt * 2.8)
  _update_camera(sim_dt)
  _update_systems(sim_dt)

func _on_hud_start_requested() -> void:
  if state == null or hud == null:
	return
  state.mode = "poster"
  state.hint = "请先阅读演出海报，点击“继续游戏”后开始。"
  state.hintLock = 0.8
  if hud.has_method("show_intro"):
	hud.show_intro(false)
  if hud.has_method("show_poster"):
	hud.show_poster(true)
  _apply_mode_to_runtime()

func _start_run() -> void:
  if state == null:
	return
  _perform_full_runtime_reset("演出开始：标准演出已载入。")

func _on_hud_poster_continue_requested() -> void:
  _start_run()

func _reload_level_from_config() -> void:
  _reload_requests += 1
  _perform_full_runtime_reset("已按当前参数热重载关卡。")

func _restart_from_end_state() -> void:
  _restart_requests += 1
  _perform_full_runtime_reset("演出重新开始。")

func _apply_mode_to_runtime() -> void:
  if world_player:
	var play_enabled: bool = str(state.mode) == "running" and not bool(state.pause)
	world_player.set_physics_process(play_enabled)
	if not play_enabled:
	  world_player.velocity = Vector2.ZERO

func _perform_full_runtime_reset(hint_text: String) -> void:
  state = _build_fresh_running_state()
  _rebind_state_to_runtime()
  _clear_dynamic_runtime_nodes()
  _reset_boss_system_from_config()
  _reset_chapter_runtime()
  _reset_room_runtime()
  _spawn_level_enemies()
  _apply_state_to_world_player()
  _reset_timeflow_runtime()
  state.mode = "running"
  state.pause = false
  state.hint = hint_text
  state.hintLock = 0.6
  _reset_grace_timer = 0.05
  _sync_world_to_state(0.0)
  _sync_system_state()
  _last_chapter_index = int(state.chapter.index)
  _refresh_hud_mode()
  _reset_hud_runtime()
  _apply_mode_to_runtime()
  _update_hud()

func _build_fresh_running_state():
  var fresh_state = load("res://scripts/core/GameState.gd").new()
  fresh_state.init_from_config(config_loader.game_config, config_loader.easy_tuning)
  var old_run_cycle := 0
  var old_deck: Array = []
  var old_choice = null
  if state != null:
	old_run_cycle = int(state.runCycle)
	if old_run_cycle > 0:
	  old_deck = state.directorDeck.duplicate(true)
	  if state.cardChoice is Dictionary:
		old_choice = state.cardChoice.duplicate(true)
	  else:
		old_choice = state.cardChoice
  fresh_state.runCycle = old_run_cycle
  fresh_state.mode = "running"
  fresh_state.pause = false
  var level_cfg: Dictionary = config_loader.game_config.get("level", {})
  var time_mul: float = float(config_loader.easy_tuning.get("timeMul", 1.0))
  fresh_state.timeLeft = int(round(float(level_cfg.get("timerSec", 720.0)) * time_mul))
  if old_run_cycle > 0:
	fresh_state.completionBoost = true
	fresh_state.applause = min(100.0, float(fresh_state.applause) + 6.0)
	fresh_state.suspicion = max(0.0, float(fresh_state.suspicion) - 4.0)
	fresh_state.timeLeft = int(round(float(fresh_state.timeLeft) * 1.05))
	fresh_state.directorDeck = old_deck
	fresh_state.cardChoice = old_choice
  else:
	fresh_state.completionBoost = false
	fresh_state.directorDeck = []
	fresh_state.cardChoice = null
  fresh_state.chapterRemixSeed = randf() * PI * 2.0
  return fresh_state

func _rebind_state_to_runtime() -> void:
  if contracts and contracts.has_method("bind_state"):
	contracts.bind_state(state)
  if contracts and contracts.has_method("bind_easy_tuning"):
	contracts.bind_easy_tuning(config_loader.easy_tuning)
  if contracts and contracts.has_method("bind_event_system"):
	contracts.bind_event_system(events)
  if events and events.has_method("bind_state"):
	events.bind_state(state)
  _sync_timeflow_from_state()

func _reset_chapter_runtime() -> void:
  if chapters == null:
	return
  chapters.current_index = 0
  var chapter_def: Dictionary = chapters.get_current_def()
  chapters.chapter_name = str(chapter_def.get("name", ""))
  chapters.chapter_desc = str(chapter_def.get("desc", chapters.chapter_name))
  state.chapter["index"] = 0
  state.chapter["name"] = str(chapter_def.get("name", state.chapter.get("name", "")))
  state.chapter["titleTimer"] = 0.0
  state.chapter["crosslinkTimer"] = 0.0

func _reset_room_runtime() -> void:
  if rooms == null:
	return
  if rooms.has_method("_reset_rooms"):
	rooms._reset_rooms()
  rooms.active_room = {}
  if rooms.has_method("set_player_context"):
	rooms.set_player_context(float(state.player.get("x", 0.0)), float(state.player.get("y", 0.0)), 0.0, 0.0, false)

func _reset_timeflow_runtime() -> void:
  Engine.time_scale = 1.0
  if timeflow == null:
	return
  timeflow.time_scale = 1.0
  timeflow.prime_active = false
  timeflow.prime_timer = 0.0
  timeflow.prime_cooldown = float(state.prime.get("cooldown", 0.0))
  timeflow.overclock_active = false
  timeflow.overclock_timer = 0.0
  timeflow.overclock_meter = float(state.overclock.get("meter", 0.0))
  timeflow.overclock_echo_timer = 0.0
  timeflow.zero_active = false
  timeflow.zero_timer = 0.0
  timeflow.zero_next = float(state.zeroBurst.get("next", 16.0))
  timeflow.zero_queued = 0
  timeflow.zero_chain = int(state.zeroBurst.get("chain", 0))
  if timeflow.has_method("set_event_card_cd_mul"):
	timeflow.set_event_card_cd_mul(_get_event_card_cd_mul())
  _sync_timeflow_to_state()

func _reset_boss_system_from_config() -> void:
  if boss_system == null:
	return
  if boss_system.boss != null and is_instance_valid(boss_system.boss):
	boss_system.boss.queue_free()
  boss_system.boss = null
  boss_system.active = false
  boss_system.posture = 0.0
  boss_system.posture_max = 100.0
  boss_system.status_lock = 0.0
  boss_system.last_text = ""
  boss_system.boss_rate_mul = 1.0
  var level_cfg: Dictionary = config_loader.game_config.get("level", {})
  var boss_cfg: Dictionary = level_cfg.get("boss", {})
  var ground_y: float = float(level_cfg.get("groundY", 620.0))
  boss_system.range_min_x = float(boss_cfg.get("rangeMin", 1400.0))
  boss_system.spawn_pos = Vector2(
	float(boss_cfg.get("x", 1500.0)),
	ground_y - float(boss_cfg.get("yOffset", 110.0))
  )

func _clear_dynamic_runtime_nodes() -> void:
  var tree := get_tree()
  if tree == null:
	return
  for enemy in tree.get_nodes_in_group("enemies"):
	if enemy != null and is_instance_valid(enemy):
	  enemy.queue_free()
  for boss in tree.get_nodes_in_group("bosses"):
	if boss != null and is_instance_valid(boss):
	  boss.queue_free()
  var current_scene: Node = tree.current_scene
  if current_scene == null:
	current_scene = self
  for node in current_scene.find_children("*", "", true, false):
	if node == null or not is_instance_valid(node):
	  continue
	var script = node.get_script()
	if script == null:
	  continue
	var script_path := str(script.resource_path)
	if script_path == "res://scripts/Projectile.gd" or script_path == "res://scripts/BossProjectile.gd":
	  node.queue_free()

func _spawn_level_enemies() -> void:
  if world == null:
	return
  var level_cfg: Dictionary = config_loader.game_config.get("level", {})
  var enemy_defs: Array = level_cfg.get("enemies", [])
  for enemy_def in enemy_defs:
	if not (enemy_def is Dictionary):
	  continue
	var enemy = enemy_scene.instantiate()
	enemy.global_position = Vector2(float(enemy_def.get("x", 0.0)), float(enemy_def.get("y", 0.0)))
	enemy.add_to_group("enemies")
	var vx: float = absf(float(enemy_def.get("vx", 80.0)))
	enemy.move_speed = max(40.0, vx)
	enemy.chase_speed = max(enemy.move_speed, vx * 1.5)
	var min_x: float = float(enemy_def.get("minX", enemy.global_position.x - 60.0))
	var max_x: float = float(enemy_def.get("maxX", enemy.global_position.x + 60.0))
	enemy.home_x = float(enemy_def.get("x", enemy.global_position.x))
	enemy.patrol_range = max(40.0, absf(max_x - min_x) * 0.5)
	world.add_child(enemy)

func _apply_state_to_world_player() -> void:
  if world_player == null or state == null:
	return
  var player: Dictionary = state.player
  world_player.global_position = Vector2(float(player.get("x", 120.0)), float(player.get("y", 0.0)))
  world_player.velocity = Vector2(float(player.get("vx", 0.0)), float(player.get("vy", 0.0)))
  world_player.facing = int(player.get("facing", 1))
  world_player.coyote_timer = 0.0
  world_player.jump_buffer_timer = 0.0
  world_player.jumps_left = 1
  world_player.dash_timer = 0.0
  world_player.dash_cooldown = 0.0
  world_player.drop_timer = 0.0
  world_player.card_cooldown = 0.0
  world_player.slash_timer = 0.0
  world_player.slash_state = 0
  world_player.set_collision_mask_value(2, true)
  if world_camera:
	state.camX = 0.0
	world_camera.global_position = Vector2(VIEW_W * 0.5, world_player.global_position.y)

func _refresh_hud_mode() -> void:
  if hud == null:
	return
  if hud.has_method("show_intro"):
	hud.show_intro(str(state.mode) == "intro")
  if hud.has_method("show_poster"):
	hud.show_poster(str(state.mode) == "poster")

func _reset_hud_runtime() -> void:
  if hud == null:
	return
  hud.hint_lock = 0.0
  hud.boss_lock = 0.0
  if hud.has_method("set_hint"):
	hud.set_hint(str(state.hint), float(state.hintLock))

func _update_camera(dt: float) -> void:
  if world_player == null:
	return
  var world_w: float = float(state.goal.x) + 140.0
  var look_ahead: float = float(world_player.velocity.x) * 0.2
  var target: float = clamp(float(world_player.global_position.x) - VIEW_W * 0.35 + look_ahead, 0.0, max(0.0, world_w - VIEW_W))
  state.camX = float(state.camX) + (target - float(state.camX)) * min(1.0, dt * CAMERA_EASE)
  if world_camera:
	world_camera.global_position.x = state.camX + VIEW_W * 0.5
	world_camera.global_position.y = world_player.global_position.y

func _update_systems(dt: float) -> void:
  var player_x: float = float(state.player.get("x", 0.0))
  var interact_pressed: bool = Input.is_action_just_pressed("interact")
  var player_action_on: bool = (
	float(state.player.get("attackAnimTimer", 0.0)) > 0.01
	or float(state.player.get("castPoseTimer", 0.0)) > 0.01
	or float(state.player.get("slashTimer", 0.0)) > 0.01
	or float(state.player.get("dashTimer", 0.0)) > 0.01
  )
  if chapters:
	chapters.update(player_x)
  _update_chapter_events(dt)
  _update_enemies(dt)
  _update_boss_stage(dt)
  if rooms:
	if rooms.has_method("set_player_context"):
	  rooms.set_player_context(
		float(state.player.get("x", 0.0)),
		float(state.player.get("y", 0.0)),
		float(state.player.get("vx", 0.0)),
		float(state.player.get("vy", 0.0)),
		player_action_on
	  )
	if interact_pressed:
	  var active_room_type := str(rooms.active_room.get("type", ""))
	  if active_room_type == "hunt":
		_on_player_hunt_interact()
	  elif active_room_type == "duet":
		_on_player_duet_interact()
	  elif active_room_type == "escort":
		_on_player_escort_interact()
	  elif active_room_type == "weave":
		_on_player_weave_interact()
	  elif active_room_type == "trail":
		_on_player_trail_interact()
	  elif active_room_type == "drift":
		_on_player_drift_interact()
	  elif active_room_type == "sprint":
		_on_player_sprint_interact()
	  elif rooms.has_method("trigger_active_room_interaction"):
		rooms.trigger_active_room_interaction()
	rooms.update(dt, player_x, false)
  if contracts:
	contracts.update(dt)
  if events:
	events.update(dt)
  if boss_system:
	boss_system.boss_rate_mul = _get_boss_rate_mul()
	boss_system.update(
	  dt,
	  world,
	  world_player
	)
	boss_system.handle_inputs(
	  Input.is_action_just_pressed("boss_counter"),
	  Input.is_action_just_pressed("boss_execute")
	)
  _sync_system_state()

func _step_timeflow(real_dt: float) -> void:
  if timeflow == null:
	return
  _sync_timeflow_from_state()
  timeflow.prime_slow_mul = float(state.runMods.get("primeSlowMul", 1.0))
  timeflow.zero_next_mul = _get_zero_next_mul()
  if timeflow.has_method("set_event_card_cd_mul"):
	timeflow.set_event_card_cd_mul(_get_event_card_cd_mul())
  timeflow.step(real_dt, {
	"prime": Input.is_action_just_pressed("prime"),
	"overclock": Input.is_action_just_pressed("overclock"),
	"card": Input.is_action_just_pressed("attack_card")
  })
  _sync_timeflow_to_state()

func _sync_timeflow_from_state() -> void:
  if timeflow == null or state == null:
	return
  timeflow.prime_active = bool(state.prime.get("active", false))
  timeflow.prime_timer = float(state.prime.get("timer", 0.0))
  timeflow.prime_cooldown = float(state.prime.get("cooldown", 0.0))
  timeflow.prime_slow_mul = float(state.runMods.get("primeSlowMul", 1.0))
  timeflow.overclock_active = bool(state.overclock.get("active", false))
  timeflow.overclock_timer = float(state.overclock.get("timer", 0.0))
  timeflow.overclock_meter = float(state.overclock.get("meter", 0.0))
  timeflow.overclock_echo_timer = float(state.overclock.get("echoTimer", 0.0))
  timeflow.zero_active = bool(state.zeroBurst.get("active", false))
  timeflow.zero_timer = float(state.zeroBurst.get("timer", 0.0))
  timeflow.zero_next = float(state.zeroBurst.get("next", 15.0))
  timeflow.zero_queued = int(state.zeroBurst.get("queuedShots", 0))
  timeflow.zero_chain = int(state.zeroBurst.get("chain", 0))
  timeflow.zero_next_mul = _get_zero_next_mul()

func _sync_timeflow_to_state() -> void:
  if timeflow == null or state == null:
	return
  state.prime["active"] = bool(timeflow.prime_active)
  state.prime["timer"] = float(timeflow.prime_timer)
  state.prime["cooldown"] = float(timeflow.prime_cooldown)
  state.overclock["active"] = bool(timeflow.overclock_active)
  state.overclock["timer"] = float(timeflow.overclock_timer)
  state.overclock["meter"] = float(timeflow.overclock_meter)
  state.overclock["echoTimer"] = float(timeflow.overclock_echo_timer)
  state.zeroBurst["active"] = bool(timeflow.zero_active)
  state.zeroBurst["timer"] = float(timeflow.zero_timer)
  state.zeroBurst["next"] = float(timeflow.zero_next)
  state.zeroBurst["queuedShots"] = int(timeflow.zero_queued)
  state.zeroBurst["chain"] = int(timeflow.zero_chain)

func _get_zero_next_mul() -> float:
  var chapter_mul := 1.0
  if chapters:
	var chapter_def: Dictionary = chapters.get_current_def()
	chapter_mul = float(chapter_def.get("zeroNextMul", 1.0))
  var run_mul := float(state.runMods.get("zeroNextMul", 1.0))
  var event_mul := 1.0
  if events and events.has_method("get_factor"):
	event_mul = float(events.get_factor("zeroNext"))
  return max(0.001, chapter_mul * run_mul * event_mul)

func _get_event_card_cd_mul() -> float:
  if events and events.has_method("get_factor"):
	return max(0.001, float(events.get_factor("cardCd")))
  return 1.0

func _get_enemy_speed_mul() -> float:
  var event_mul := 1.0
  if events and events.has_method("get_factor"):
	event_mul = float(events.get_factor("enemySpeed"))
  var chapter_mul := float(state.chapter.get("flowEnemyMul", 1.0))
  var easy_mul := float(config_loader.easy_tuning.get("enemySpeedMul", 1.0))
  return max(0.001, event_mul * chapter_mul * easy_mul)

func _get_hazard_rate_mul() -> float:
  var event_mul := 1.0
  if events and events.has_method("get_factor"):
	event_mul = float(events.get_factor("hazardRate"))
  var easy_mul := float(config_loader.easy_tuning.get("hazardRateMul", 1.0))
  return max(0.001, event_mul * easy_mul)

func _get_boss_rate_mul() -> float:
  var event_mul := 1.0
  if events and events.has_method("get_factor"):
	event_mul = float(events.get_factor("bossRate"))
  var chapter_mul := float(state.chapter.get("flowBossMul", 1.0))
  var easy_mul := float(config_loader.easy_tuning.get("bossRateMul", 1.0))
  return max(0.001, event_mul * chapter_mul * easy_mul)

func _get_spotlight_mul() -> float:
  var chapter_mul := float(state.chapter.get("spotlightMul", 1.0))
  var event_mul := 1.0
  if events and events.has_method("get_factor"):
	event_mul = float(events.get_factor("spotlight"))
  return max(0.001, chapter_mul * event_mul)

func _get_chapter_pressure_spotlight() -> float:
  var index: int = int(state.chapter.get("index", 0))
  if index <= 0:
	return 0.82
  if index == 1:
	return 0.88
  if index == 2:
	return 0.94
  if index == 3:
	return 0.90
  if index == 4:
	return 0.93
  if index == 5:
	return 0.94
  return 0.95

func _update_spotlights(dt: float) -> void:
  if state == null:
	return
  var player_w: float = float(state.player.get("w", 46.0))
  var player_h: float = float(state.player.get("h", 76.0))
  var px: float = float(state.player.get("x", 0.0)) + player_w * 0.5
  var py: float = float(state.player.get("y", 0.0)) + player_h * 0.5
  var ground_y: float = float(config_loader.game_config.get("level", {}).get("groundY", 600.0))
  state.inSpotlight = false
  for i in range(state.spotlights.size()):
	var spot = state.spotlights[i]
	if not (spot is Dictionary):
	  continue
	var phase: float = float(spot.get("phase", 0.0)) + dt * float(spot.get("speed", 0.0))
	var t: float = (sin(phase) + 1.0) * 0.5
	var x_min: float = float(spot.get("xMin", spot.get("x", 0.0)))
	var x_max: float = float(spot.get("xMax", spot.get("x", x_min)))
	var x: float = lerpf(x_min, x_max, t)
	spot["phase"] = phase
	spot["x"] = x
	state.spotlights[i] = spot
	var in_x: bool = absf(px - x) <= float(spot.get("width", 0.0)) * 0.5
	var in_y: bool = py < ground_y + 20.0
	if in_x and in_y:
	  state.inSpotlight = true
  if bool(state.inSpotlight):
	var prev: float = float(state.spotlightTimer)
	state.spotlightTimer = prev + dt
	var spike: float = 0.6 if bool(state.prime.get("active", false)) else 1.0
	state.suspicion = clamp(
	  float(state.suspicion)
	  + dt
	  * 6.8
	  * spike
	  * _get_spotlight_mul()
	  * float(state.runMods.get("spotlightSuspicionMul", 1.0))
	  * _get_chapter_pressure_spotlight(),
	  0.0,
	  100.0
	)
	state.applause = clamp(float(state.applause) + dt * 1.5, 0.0, 100.0)
	if contracts and contracts.has_method("add_spotlight"):
	  contracts.add_spotlight(dt)
	if int(floor(prev * 2.0)) != int(floor(float(state.spotlightTimer) * 2.0)):
	  _add_combo(1.0, 1.1)
  else:
	state.spotlightTimer = max(0.0, float(state.spotlightTimer) - dt * 1.8)

func _apply_runtime_decay(sim_dt: float) -> void:
  if sim_dt <= 0.0:
	return
  var primeflow_penalty := 1.0
  for card in state.directorDeck:
	if card is Dictionary and str(card.get("id", "")) == "primeflow":
	  primeflow_penalty = 1.24
	  break
  var event_applause_mul := 1.0
  if events and events.has_method("get_factor"):
	event_applause_mul = float(events.get_factor("applauseDrain"))
  var easy_mul := float(config_loader.easy_tuning.get("applauseDrainMul", 1.0))
  state.applause = clamp(
	float(state.applause)
	- sim_dt
	* 0.45
	* primeflow_penalty
	* float(state.chapter.get("applauseDrainMul", 1.0))
	* event_applause_mul
	* easy_mul,
	0.0,
	100.0
  )

func _sync_world_to_state(_dt: float) -> void:
  if state == null or world_player == null:
	return
  var player: Dictionary = state.player
  player["x"] = float(world_player.global_position.x)
  player["y"] = float(world_player.global_position.y)
  player["vx"] = float(world_player.velocity.x)
  player["vy"] = float(world_player.velocity.y)
  player["onGround"] = world_player.is_on_floor()
  player["facing"] = int(world_player.get("facing") if world_player.get("facing") != null else 1)
  player["cardCooldown"] = float(world_player.card_cooldown)
  player["castPoseTimer"] = float(world_player.card_cooldown)
  player["dashTimer"] = float(world_player.dash_timer)
  player["slashTimer"] = float(world_player.slash_timer)
  player["attackAnimTimer"] = float(world_player.card_cooldown)
  state.player = player

func _sync_system_state() -> void:
  if chapters:
	var chapter_def: Dictionary = chapters.get_current_def()
	state.chapter.index = int(chapters.current_index if chapters.current_index >= 0 else 0)
	state.chapter.name = str(chapter_def.get("name", state.chapter.name))
	state.chapter.autoCrosslink = float(chapter_def.get("autoCrosslink", state.chapter.autoCrosslink))
	state.chapter.applauseDrainMul = float(chapter_def.get("applauseDrainMul", state.chapter.applauseDrainMul))
	state.chapter.spotlightMul = float(chapter_def.get("spotlightMul", state.chapter.get("spotlightMul", 1.0)))
	state.chapter.killApplauseMul = float(chapter_def.get("killApplauseMul", state.chapter.get("killApplauseMul", 1.0)))
  if rooms:
	state.chapterRooms = rooms.rooms
  if contracts:
	state.contract.active = contracts.active
	state.contract.type = contracts.type
	state.contract.timer = contracts.timer
	state.contract.target = contracts.target
	state.contract.progress = contracts.progress
	state.contract.reward = contracts.reward
	state.contract.next = contracts.next
  if events:
	state.randomEvent.active = events.active
	state.randomEvent.id = events.event_id
	state.randomEvent.timer = events.timer
	state.randomEvent.next = events.cooldown

func _update_chapter_events(dt: float) -> void:
  var current_index: int = int(state.chapter.index)
  if current_index != _last_chapter_index:
	_enter_chapter(current_index, _last_chapter_index)
	_last_chapter_index = current_index
  state.chapter.titleTimer = max(0.0, float(state.chapter.titleTimer) - dt)
  state.chapter.crossPulseTimer = max(0.0, float(state.chapter.crossPulseTimer) - dt)
  if float(state.chapter.autoCrosslink) > 0.0:
	state.chapter.crosslinkTimer = float(state.chapter.crosslinkTimer) + dt
	if float(state.chapter.crosslinkTimer) >= float(state.chapter.autoCrosslink):
	  state.chapter.crosslinkTimer = 0.0
	  state.crosslinkMode = 1 if int(state.crosslinkMode) == 0 else 0
  if int(state.chapter.index) >= 3 and state.soulWisps.size() < 5:
	for i in range(5):
	  state.soulWisps.append({
		"x": float(state.player.x) + 180.0 + float(i) * 44.0,
		"y": 300.0 + float(i % 2) * 40.0,
		"vx": 26.0 + float(i) * 2.0,
		"life": 15.0
	  })

func _enter_chapter(new_index: int, prev_index: int) -> void:
  if chapters == null:
	return
  var chapter_def: Dictionary = chapters.get_current_def()
  var crossing_forward: bool = new_index > prev_index
  state.chapter.index = new_index
  state.chapter.name = str(chapter_def.get("name", state.chapter.name))
  state.chapter.titleTimer = 3.0
  state.chapter.autoCrosslink = float(chapter_def.get("autoCrosslink", 0.0))
  state.chapter.crosslinkTimer = 0.0
  state.chapter.applauseDrainMul = float(chapter_def.get("applauseDrainMul", 1.0))
  state.chapter.spotlightMul = float(chapter_def.get("spotlightMul", 1.0))
  state.chapter.killApplauseMul = float(chapter_def.get("killApplauseMul", 1.0))
  state.chapter.cueId = ""
  state.chapter.cueTimer = 0.0
  state.chapter.cuePulse = 0.0
  state.chapter.cueNext = 999.0
  state.chapter.cueScoreStart = state.score
  state.chapter.cueComboPeak = state.combo.count
  state.chapter.variantId = ""
  state.chapter.variantName = ""
  state.chapter.variantDesc = ""
  state.chapter.variantColor = "#b9c8dd"
  state.chapter.variantBannerTimer = 0.0
  state.chapter.variantEventTimer = 0.0
  state.chapter.variantEventPulse = 0.0
  state.chapter.variantEventLabel = ""
  state.chapter.variantEventColor = "#b9c8dd"
  state.chapter.directorId = ""
  state.chapter.directorName = ""
  state.chapter.directorDesc = ""
  state.chapter.directorIcon = "zone"
  state.chapter.directorColor = "#b9c8dd"
  state.chapter.directorFactors = null
  state.chapter.directorStep = 0
  state.chapter.directorTimer = 0.0
  state.chapter.directorBaseTimer = 0.0
  state.chapter.directorNext = 0.0
  state.chapter.directorPulse = 0.0
  state.chapter.introFocusTimer = 0.0
  state.chapter.introFocusX = 0.0
  state.chapter.introFocusY = 0.0
  state.chapter.introLabel = ""
  state.chapter.introSub = ""
  state.chapter.introHints = []
  state.chapter.settlementTimer = 0.0
  state.chapter.settlementTitle = ""
  state.chapter.settlementDesc = ""
  state.chapter.settlementColor = "#d7e7ff"
  state.chapter.assistId = ""
  state.chapter.assistName = ""
  state.chapter.assistIcon = "zone"
  state.chapter.assistColor = "#b9c8dd"
  state.chapter.assistCd = 0.0
  state.chapter.assistPulse = 0.0
  state.chapter.assistLabel = ""
  state.chapter.beatStep = 0
  state.chapter.beatPulse = 0.0
  state.chapter.beatLabel = ""
  state.chapter.beatColor = "#b9c8dd"
  state.chapter.crossPulseTimer = 0.0
  state.chapter.crossPulseX = 0.0
  state.chapter.crossPulseColor = "#b9c8dd"
  state.chapter.crossPulseTier = 0
  state.chapter.crossPulseLabel = ""
  state.stageVitality = clamp(float(state.stageVitality) + 4.0 + min(7.0, float(new_index)), 0.0, 100.0)

  if new_index >= 3 and state.soulWisps.is_empty():
	for i in range(5):
	  state.soulWisps.append({
		"x": float(state.player.x) + 180.0 + float(i) * 44.0,
		"y": 300.0 + float(i % 2) * 40.0,
		"vx": 26.0 + float(i) * 2.0,
		"life": 15.0
	  })

  if crossing_forward:
	var combo_count: int = max(0, int(state.combo.count))
	var tier := 0
	if combo_count >= 14:
	  tier = 3
	elif combo_count >= 9:
	  tier = 2
	elif combo_count >= 5:
	  tier = 1
	state.chapter.crossPulseTimer = 2.2
	state.chapter.crossPulseX = float(chapter_def.get("x", 0.0))
	state.chapter.crossPulseColor = "#d3dee8" if new_index < 2 else ("#a8e6ff" if new_index < 4 else ("#c2d4ff" if new_index < 6 else "#ffd2a8"))
	state.chapter.crossPulseTier = tier
	state.chapter.crossPulseLabel = "完美跃迁" if tier >= 3 else ("强势跃迁" if tier >= 2 else ("稳定跃迁" if tier >= 1 else "安全跃迁"))
	state.camShake = max(float(state.camShake), 0.06 + float(tier) * 0.03)
	state.stageVitality = clamp(float(state.stageVitality) + 1.0 + float(tier) * 1.6, 0.0, 100.0)
	state.applause = clamp(float(state.applause) + 1.2 + float(tier) * 1.1, 0.0, 100.0)
	state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 5.0 + float(tier) * 4.0, 0.0, 100.0)
	state.hint = "章节切换：" + str(state.chapter.name)

func _on_chapter_changed(index: int, name: String, desc: String) -> void:
  state.chapter.index = index
  state.chapter.name = name
  state.hint = desc
  if hud and hud.has_method("set_hint"):
	hud.set_hint(desc, 0.8)

func _on_room_started(room: Dictionary) -> void:
  if hud and hud.has_method("set_room_status"):
	hud.set_room_status("房间完成：" + str(room.get("id", "")))

func _on_room_completed(room: Dictionary) -> void:
  _apply_room_completion_reward(room)
  if hud and hud.has_method("set_room_status"):
	hud.set_room_status("房间失败：" + str(room.get("id", "")))

func _on_room_failed(room: Dictionary) -> void:
  if hud and hud.has_method("set_room_status"):
	hud.set_room_status("房间开始：" + str(room.get("id", "")))

func _on_contract_started(text: String) -> void:
  if hud and hud.has_method("set_contract_status"):
	hud.set_contract_status(text)

func _on_contract_completed(text: String) -> void:
  if hud and hud.has_method("set_contract_status"):
	hud.set_contract_status(text)

func _on_contract_failed(text: String) -> void:
  if hud and hud.has_method("set_contract_status"):
	hud.set_contract_status(text)

func _on_event_started(text: String) -> void:
  state.randomEvent.active = true
  state.randomEvent.id = events.event_id
  if hud and hud.has_method("set_event_status"):
	hud.set_event_status(text)

func _on_event_ended(text: String) -> void:
  state.randomEvent.active = false
  state.randomEvent.id = ""
  if hud and hud.has_method("set_event_status"):
	hud.set_event_status(text)

func _on_timeflow_prompt(text: String, lock_time: float) -> void:
  if hud == null:
	return
  if hud.has_method("set_timeflow_prompt"):
	hud.set_timeflow_prompt(text, lock_time)
  elif hud.has_method("set_hint"):
	hud.set_hint(text, lock_time)

func _on_boss_status_changed(_hp_ratio: float, text: String, visible: bool) -> void:
  if not visible or hud == null:
	return
  if hud.has_method("set_boss_prompt"):
	hud.set_boss_prompt(text, 0.6)
  elif hud.has_method("set_hint"):
	hud.set_hint(text, 0.6)

func _on_player_card_fired(projectile: Node) -> void:
  if projectile == null:
	return
  if projectile.has_signal("hit_target"):
	projectile.connect("hit_target", _on_player_projectile_hit)

func _on_player_projectile_hit(target: Node) -> void:
  _apply_player_damage(target, 1)

func _on_player_slash_hit(target: Node) -> void:
  _apply_player_damage(target, 1)

func _on_player_hunt_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "hunt":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var hunt_ctx: Dictionary = {}
  if rooms.has_method("refresh_active_hunt_state"):
	hunt_ctx = rooms.refresh_active_hunt_state()
  var nearest_dist: float = float(hunt_ctx.get("nearestDist", 99999.0))
  var nearest: Dictionary = hunt_ctx.get("nearest", {})
  var window_open: bool = float(rooms.active_room.get("huntWindowOpen", 1.0)) > 0.5
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  if nearest_dist < 90.0:
	if not bool(nearest.get("isTrue", true)):
	  state.suspicion = clamp(float(state.suspicion) + 0.48, 0.0, 100.0)
	elif not (bool(rooms.active_room.get("huntWindowed", false)) and not window_open) and after_progress > before_progress:
	  _award_score(int(round(185.0 * float(rooms.active_room.get("huntRewardMul", 1.1)))), true)
	  state.applause = clamp(float(state.applause) + 0.95, 0.0, 100.0)
	  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 6.2, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _on_player_duet_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "duet":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var duet_ctx: Dictionary = {}
  if rooms.has_method("refresh_active_duet_state"):
	duet_ctx = rooms.refresh_active_duet_state()
  var distance_to_active: float = float(duet_ctx.get("distance", 99999.0))
  var window_open: bool = bool(duet_ctx.get("windowOpen", float(rooms.active_room.get("duetWindowOpen", 0.0)) > 0.5))
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  if distance_to_active < 88.0:
	if window_open and after_progress > before_progress:
	  _award_score(190, true)
	  state.applause = clamp(float(state.applause) + 1.1, 0.0, 100.0)
	elif not window_open and after_progress < before_progress:
	  state.suspicion = clamp(float(state.suspicion) + 0.45, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _on_player_escort_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "escort":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var escort_distance := 99999.0
  if rooms.has_method("get_active_escort_distance"):
	escort_distance = float(rooms.get_active_escort_distance())
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  if escort_distance < 96.0 and after_progress > before_progress:
	_award_score(170, true)
	state.applause = clamp(float(state.applause) + 0.85, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _on_player_weave_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "weave":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var weave_ctx: Dictionary = {}
  if rooms.has_method("refresh_active_weave_state"):
	weave_ctx = rooms.refresh_active_weave_state()
  var nearest_dist: float = float(weave_ctx.get("nearestDist", 99999.0))
  var nearest_slot: int = int(weave_ctx.get("nearestSlot", -1))
  var active_slot: int = int(weave_ctx.get("activeSlot", 0))
  var window_open: bool = bool(weave_ctx.get("windowOpen", float(rooms.active_room.get("weaveWindowOpen", 0.0)) > 0.5))
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  if nearest_dist < 92.0:
	if nearest_slot != active_slot and nearest_slot >= 0:
	  state.suspicion = clamp(float(state.suspicion) + 0.5, 0.0, 100.0)
	elif window_open and after_progress > before_progress:
	  _award_score(int(round(196.0 * float(rooms.active_room.get("weaveRewardMul", 1.1)))), true)
	  state.applause = clamp(float(state.applause) + 1.0, 0.0, 100.0)
	  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 6.4, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _on_player_trail_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "trail":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var trail_ctx: Dictionary = {}
  if rooms.has_method("refresh_active_trail_state"):
	trail_ctx = rooms.refresh_active_trail_state()
  var nearest_dist: float = float(trail_ctx.get("nearestDist", 99999.0))
  var nearest_slot: int = int(trail_ctx.get("nearestSlot", -1))
  var expected_slot: int = int(trail_ctx.get("expectedSlot", 0))
  var window_open: bool = bool(trail_ctx.get("windowOpen", float(rooms.active_room.get("trailWindowOpen", 0.0)) > 0.5))
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  if nearest_dist < 92.0:
	if nearest_slot != expected_slot and nearest_slot >= 0:
	  state.suspicion = clamp(float(state.suspicion) + 0.46, 0.0, 100.0)
	elif window_open and after_progress > before_progress:
	  _award_score(int(round(188.0 * float(rooms.active_room.get("trailRewardMul", 1.1)))), true)
	  state.applause = clamp(float(state.applause) + 0.92, 0.0, 100.0)
	  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 5.8, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _on_player_drift_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "drift":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var drift_ctx: Dictionary = {}
  if rooms.has_method("refresh_active_drift_state"):
	drift_ctx = rooms.refresh_active_drift_state()
  var near_band: bool = bool(drift_ctx.get("nearBand", false))
  var move_dir: int = int(drift_ctx.get("moveDir", 0))
  var drift_dir: int = int(drift_ctx.get("driftDir", 1))
  var window_open: bool = bool(drift_ctx.get("windowOpen", float(rooms.active_room.get("driftWindowOpen", 0.0)) > 0.5))
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  if near_band:
	if move_dir != 0 and move_dir != drift_dir and after_progress < before_progress:
	  state.suspicion = clamp(float(state.suspicion) + 0.42, 0.0, 100.0)
	elif move_dir != 0 and move_dir == drift_dir and window_open and after_progress > before_progress:
	  _award_score(int(round(192.0 * float(rooms.active_room.get("driftRewardMul", 1.1)))), true)
	  state.applause = clamp(float(state.applause) + 0.96, 0.0, 100.0)
	  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 6.0, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _on_player_sprint_interact() -> void:
  if rooms == null or rooms.active_room.is_empty():
	return
  if str(rooms.active_room.get("type", "")) != "sprint":
	return
  var before_progress: float = float(rooms.active_room.get("progress", 0.0))
  var before_done: bool = bool(rooms.active_room.get("done", false))
  var before_lap: int = int(rooms.active_room.get("sprintLap", 0))
  var sprint_ctx: Dictionary = {}
  if rooms.has_method("refresh_active_sprint_state"):
	sprint_ctx = rooms.refresh_active_sprint_state()
  var nearest_dist: float = float(sprint_ctx.get("nearestDist", 99999.0))
  var nearest_slot: int = int(sprint_ctx.get("nearestSlot", -1))
  var expected_slot: int = int(sprint_ctx.get("expectedSlot", 0))
  var speed_norm: float = float(sprint_ctx.get("speedNorm", 0.0))
  var gate_cd: float = float(sprint_ctx.get("gateCd", float(rooms.active_room.get("sprintGateCd", 0.0))))
  var window_open: bool = bool(sprint_ctx.get("windowOpen", float(rooms.active_room.get("sprintWindowOpen", 0.0)) > 0.5))
  rooms.trigger_active_room_interaction()
  var after_progress: float = float(rooms.active_room.get("progress", 0.0))
  var after_done: bool = bool(rooms.active_room.get("done", false))
  var after_lap: int = int(rooms.active_room.get("sprintLap", 0))
  if nearest_dist < 94.0:
	if nearest_slot != expected_slot and nearest_slot >= 0:
	  state.suspicion = clamp(float(state.suspicion) + 0.42, 0.0, 100.0)
	elif speed_norm >= 0.15 and gate_cd <= 0.0 and window_open and after_progress > before_progress:
	  _award_score(int(round(198.0 * float(rooms.active_room.get("sprintRewardMul", 1.14)))), true)
	  if after_lap > before_lap:
		_award_score(104, true)
		state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 3.2, 0.0, 100.0)
	  state.applause = clamp(float(state.applause) + 1.02, 0.0, 100.0)
	  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 6.8, 0.0, 100.0)
  if after_done and not before_done:
	_sync_system_state()

func _apply_player_damage(target: Node, damage: int) -> void:
  if target == null or world_player == null:
	return
  _ensure_damage_target_registered(target)
  if target.has_method("apply_hit"):
	target.apply_hit(damage, float(world_player.global_position.x))

func _apply_room_completion_reward(room: Dictionary) -> void:
  if room == null:
	return
  var room_type: String = str(room.get("type", ""))
  var reward_mul := 1.0
  match room_type:
	"gauntlet":
	  if rooms and rooms.has_method("_get_gauntlet_director_spec"):
		reward_mul = float(rooms._get_gauntlet_director_spec(room).get("rewardMul", 1.0))
	"cipher":
	  reward_mul = max(1.0, float(room.get("cipherRewardMul", 1.0)))
	"duet":
	  reward_mul = 1.08
	"escort":
	  reward_mul = 1.1
	"hunt":
	  reward_mul = max(1.0, float(room.get("huntRewardMul", 1.1)))
	"weave":
	  reward_mul = max(1.0, float(room.get("weaveRewardMul", 1.1)))
	"trail":
	  reward_mul = max(1.0, float(room.get("trailRewardMul", 1.1)))
	"drift":
	  reward_mul = max(1.0, float(room.get("driftRewardMul", 1.1)))
	"sprint":
	  reward_mul = max(1.0, float(room.get("sprintRewardMul", 1.14)))
	_:
	  reward_mul = 1.0
  _award_score(int(round((240.0 + float(room.get("target", 0.0)) * 40.0) * reward_mul)), true)
  state.applause = clamp(float(state.applause) + 4.0, 0.0, 100.0)
  state.overclock["meter"] = clamp(float(state.overclock.get("meter", 0.0)) + 16.0, 0.0, 100.0)

func _update_enemies(dt: float) -> void:
  if world == null:
	return
  var enemy_speed_mul := _get_enemy_speed_mul()
  for enemy in get_tree().get_nodes_in_group("enemies"):
	if enemy == null or not is_instance_valid(enemy):
	  continue
	if enemy.has_method("step_simulation"):
	  enemy.manual_drive = true
	  enemy.speed_mul = enemy_speed_mul
	  enemy.player_ref = world_player
	  enemy.step_simulation(dt)

func _update_boss_stage(dt: float) -> void:
  if state == null or state.bossStage == null:
	return
  var phase: int = int(state.bossStage.get("phase", 0))
  if phase <= 0:
	return
  var hazard_mul := _get_hazard_rate_mul()
  state.bossStage["debrisCd"] = max(0.0, float(state.bossStage.get("debrisCd", 0.0)) - dt * hazard_mul)
  state.bossStage["collapseCd"] = max(0.0, float(state.bossStage.get("collapseCd", 0.0)) - dt * hazard_mul)
  if phase >= 3:
	state.bossStage["phase3NovaCd"] = max(0.0, float(state.bossStage.get("phase3NovaCd", 0.0)) - dt * hazard_mul)
	state.bossStage["phase3BlinkCd"] = max(0.0, float(state.bossStage.get("phase3BlinkCd", 0.0)) - dt * hazard_mul)

func _ensure_damage_target_registered(target: Node) -> void:
  if target == null:
	return
  if target.is_in_group("kill_bridge_registered"):
	return
  if target.has_signal("died"):
	target.connect("died", _on_enemy_died.bind(target))
  target.add_to_group("kill_bridge_registered")

func _on_enemy_died(target: Node) -> void:
  if target != null and target.is_in_group("bosses"):
	return
  if contracts and contracts.has_method("add_kill"):
	contracts.add_kill(1)
  if rooms and rooms.has_method("add_kill"):
	rooms.add_kill()
  _add_combo(2.0, 1.7)
  _award_score(80, true)
  state.souls = int(state.souls) + _calc_soul_gain(2.0, 1)
  state.applause = clamp(float(state.applause) + 2.0 * _get_kill_applause_mul(), 0.0, 100.0)

func _on_boss_defeated() -> void:
  if contracts and contracts.has_method("add_kill"):
	contracts.add_kill(2)
  _add_combo(8.0, 3.0)
  _award_score(1200, true)
  state.applause = clamp(float(state.applause) + 15.0 * _get_kill_applause_mul(), 0.0, 100.0)
  state.suspicion = clamp(float(state.suspicion) - 20.0, 0.0, 100.0)

func _add_combo(amount: float = 1.0, extend: float = 1.25) -> void:
  var count: float = clamp(float(state.combo.get("count", 0.0)) + amount, 0.0, 99.0)
  state.combo["count"] = count
  state.combo["timer"] = max(float(state.combo.get("timer", 0.0)), extend)
  state.combo["best"] = max(float(state.combo.get("best", 0.0)), count)
  state.combo["rank"] = _get_style_rank(count)
  state.overclock["meter"] = clamp(
	float(state.overclock.get("meter", 0.0)) + amount * 5.0 * _get_overclock_gain_mul(),
	0.0,
	100.0
  )
  if contracts and contracts.has_method("set_combo"):
	contracts.set_combo(int(floor(count)))

func _award_score(base: int, combo_scaling: bool = true) -> int:
  var combo_mul := 1.0
  if combo_scaling:
	combo_mul = 1.0 + min(1.8, float(state.combo.get("count", 0.0)) * 0.045)
  var total: float = round(
	float(base)
	* combo_mul
	* float(state.runMods.get("scoreMul", 1.0))
	* float(state.chapter.get("flowScoreMul", 1.0))
	* _get_score_event_mul()
  )
  state.score = int(state.score) + int(total)
  return int(total)

func _calc_soul_gain(base: float, min_gain: int = 1) -> int:
  var total: float = round(base * float(state.runMods.get("soulGainMul", 1.0)) * _get_soul_gain_mul())
  return max(min_gain, int(total))

func _get_soul_gain_mul() -> float:
  if events and events.has_method("get_factor"):
	return max(0.001, float(events.get_factor("soulGain")))
  return 1.0

func _get_overclock_gain_mul() -> float:
  if events and events.has_method("get_factor"):
	return max(0.001, float(events.get_factor("overclockGain")))
  return 1.0

func _get_score_event_mul() -> float:
  if events and events.has_method("get_factor"):
	return max(0.001, float(events.get_factor("score")))
  return 1.0

func _get_kill_applause_mul() -> float:
  return max(0.001, float(state.chapter.get("killApplauseMul", 1.0)))

func _get_style_rank(combo_count: float) -> String:
  if combo_count >= 28.0:
	return "SSS"
  if combo_count >= 20.0:
	return "SS"
  if combo_count >= 14.0:
	return "S"
  if combo_count >= 9.0:
	return "A"
  if combo_count >= 5.0:
	return "B"
  if combo_count >= 2.0:
	return "C"
  return "D"

func _render() -> void:
  if game_canvas:
	var cmds = renderer.build_commands(state)
	game_canvas.set_commands(cmds)
  _update_hud()

func _update_hud() -> void:
  if hud == null:
	return
  if hud.has_method("set_bars"):
	var progress: float = clamp(float(state.player.x) / max(1.0, float(state.goal.x)), 0.0, 1.0) * 100.0
	hud.set_bars(float(state.applause), float(state.suspicion), progress)
  if hud.has_method("set_timeflow_status"):
	hud.set_timeflow_status(
	  bool(state.prime.get("active", false)),
	  float(state.prime.get("timer", 0.0)),
	  float(state.prime.get("cooldown", 0.0)),
	  bool(state.overclock.get("active", false)),
	  float(state.overclock.get("timer", 0.0)),
	  float(state.overclock.get("meter", 0.0)),
	  bool(state.zeroBurst.get("active", false)),
	  float(state.zeroBurst.get("timer", 0.0)),
	  float(state.zeroBurst.get("next", 15.0)),
	  int(state.zeroBurst.get("queuedShots", 0)),
	  4.8 * float(state.runMods.get("primeSlowMul", 1.0)),
	  15.0
	)
  if hud.has_method("set_hint") and str(state.hint) != "":
	hud.set_hint(str(state.hint), float(state.hintLock))

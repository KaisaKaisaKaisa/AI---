extends SceneTree

func _init() -> void:
  var main_scene = load("res://scenes/Main.tscn")
  var main = main_scene.instantiate()
  root.add_child(main)
  await main.ready

  var player = main.get_node("World/Player")
  player.global_position.x = 4300.0
  player.velocity.x = 260.0

  main.state.mode = "running"
  main.state.combo.count = 10
  main.state.chapter.index = 1
  main.state.chapter.name = "第一章·追光走廊"
  main.state.chapter.titleTimer = 0.0
  main.state.chapter.crossPulseTimer = 0.0
  main.state.chapter.crossPulseTier = 0
  main.state.chapter.crossPulseLabel = ""
  main.state.stageVitality = 22.0
  main.state.overclock.meter = 0.0
  main.state.applause = 82.0
  main.state.soulWisps.clear()

  main._update_game(1.0 / 60.0)

  if int(main.state.chapter.index) != 3:
    push_error("CHAPTER_EVENTS_FAIL: chapter_index")
    quit()
    return
  if float(main.state.chapter.titleTimer) <= 0.0:
    push_error("CHAPTER_EVENTS_FAIL: title_timer")
    quit()
    return
  if float(main.state.chapter.crossPulseTimer) <= 0.0:
    push_error("CHAPTER_EVENTS_FAIL: cross_pulse_timer")
    quit()
    return
  if int(main.state.chapter.crossPulseTier) < 2:
    push_error("CHAPTER_EVENTS_FAIL: cross_pulse_tier")
    quit()
    return
  if str(main.state.chapter.crossPulseLabel) == "":
    push_error("CHAPTER_EVENTS_FAIL: cross_pulse_label")
    quit()
    return
  if float(main.state.stageVitality) <= 22.0:
    push_error("CHAPTER_EVENTS_FAIL: vitality")
    quit()
    return
  if float(main.state.overclock.meter) <= 0.0:
    push_error("CHAPTER_EVENTS_FAIL: overclock")
    quit()
    return
  if main.state.soulWisps.size() < 5:
    push_error("CHAPTER_EVENTS_FAIL: soul_wisps")
    quit()
    return

  print("CHAPTER_EVENTS_PASS")
  quit()

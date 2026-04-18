extends Node

const CHAPTER_DEFS := [
  { "x": 0.0, "name": "序章·控场预热", "autoCrosslink": 0.0, "applauseDrainMul": 1.0, "zeroNextMul": 1.0, "spotlightMul": 1.0, "killApplauseMul": 1.0, "desc": "舞台预热，控场开幕。" },
  { "x": 1400.0, "name": "第一章·追光走廊", "autoCrosslink": 0.0, "applauseDrainMul": 1.02, "zeroNextMul": 0.95, "spotlightMul": 1.12, "killApplauseMul": 1.12, "desc": "追光收束，压迫抬升。" },
  { "x": 2800.0, "name": "第二章·错线机关", "autoCrosslink": 5.4, "applauseDrainMul": 1.05, "zeroNextMul": 0.9, "spotlightMul": 1.06, "killApplauseMul": 1.0, "desc": "线路错位，机关切拍。" },
  { "x": 4200.0, "name": "第三章·冥门前厅", "autoCrosslink": 4.6, "applauseDrainMul": 1.08, "zeroNextMul": 0.86, "spotlightMul": 1.12, "killApplauseMul": 1.0, "desc": "冥门开启，魂流加压。" },
  { "x": 5600.0, "name": "第四章·墓园回廊", "autoCrosslink": 4.1, "applauseDrainMul": 1.1, "zeroNextMul": 0.78, "spotlightMul": 1.14, "killApplauseMul": 1.12, "desc": "墓园回响，节奏更冷。" },
  { "x": 7000.0, "name": "第五章·失序台阶", "autoCrosslink": 3.7, "applauseDrainMul": 1.12, "zeroNextMul": 0.72, "spotlightMul": 1.18, "killApplauseMul": 1.0, "desc": "失序上扬，断章逼近。" },
  { "x": 8600.0, "name": "终章·零秒终幕", "autoCrosslink": 3.1, "applauseDrainMul": 1.14, "zeroNextMul": 0.66, "spotlightMul": 1.22, "killApplauseMul": 1.0, "desc": "零秒终幕，高压收束。" },
  { "x": 9800.0, "name": "续演·幽焰回廊", "autoCrosslink": 2.7, "applauseDrainMul": 1.2, "zeroNextMul": 0.6, "spotlightMul": 1.28, "killApplauseMul": 1.18, "desc": "幽焰续演，回廊再启。" }
]

var chapters: Array = []
var current_index := -1
var chapter_name := ""
var chapter_desc := ""

signal chapter_changed(index, name, desc)

func _init() -> void:
  chapters = CHAPTER_DEFS.duplicate(true)

func _ready() -> void:
  if chapters.is_empty():
    chapters = CHAPTER_DEFS.duplicate(true)

func update(player_x: float) -> void:
  var idx := _find_chapter_index(player_x)
  if idx != current_index:
    current_index = idx
    if idx >= 0 and idx < chapters.size():
      var chapter: Dictionary = chapters[idx]
      chapter_name = str(chapter.get("name", ""))
      chapter_desc = str(chapter.get("desc", chapter_name))
      emit_signal("chapter_changed", idx, chapter_name, chapter_desc)

func get_current_def() -> Dictionary:
  if current_index >= 0 and current_index < chapters.size():
    return chapters[current_index]
  return chapters[0] if not chapters.is_empty() else {}

func _find_chapter_index(px: float) -> int:
  for i in range(chapters.size() - 1, -1, -1):
    var c: Dictionary = chapters[i]
    if px >= float(c.get("x", 0.0)):
      return i
  return 0 if not chapters.is_empty() else -1

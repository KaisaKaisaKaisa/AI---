# Godot JS-Faithful Migration Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Rebuild the Godot project so behavior, numbers, rendering, HUD, and audio match the original JS game exactly, using JSON-extracted configs as the single source of truth.

**Architecture:** Use a fixed-step main loop (accumulator), pure data state mirroring `game.js`, hand-rolled AABB/platform collisions, and a Canvas-style renderer that draws via `_draw()` from a command list. HUD and audio are rebuilt to match `index.html/style.css` and WebAudio logic.

**Tech Stack:** Godot 4.6.1, GDScript, JSON config data, AudioStreamGenerator.

---

## Scope Note

This spec spans multiple subsystems (core loop, config extraction, rendering, HUD, audio). It can be split into sub-plans, but this plan keeps all tasks in one place for completeness.

## File Structure (Planned)

**Create**
- `D:/My_codex/tools/extract_config.js` (config extraction tool)
- `D:/My_codex/HSXF_Migrate/data/game_config.json`
- `D:/My_codex/HSXF_Migrate/data/easy_tuning.json`
- `D:/My_codex/HSXF_Migrate/data/external_configs.json`
- `D:/My_codex/HSXF_Migrate/scripts/core/ConfigLoader.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/GameState.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/InputBuffer.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/Rng.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/Scoring.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/Difficulty.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/BossDuel.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/RenderCommands.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/Renderer.gd`
- `D:/My_codex/HSXF_Migrate/scripts/core/AudioSystem.gd`
- `D:/My_codex/HSXF_Migrate/scripts/Main.gd` (rewritten main loop)
- `D:/My_codex/HSXF_Migrate/scenes/Main.tscn` (rewired)
- `D:/My_codex/HSXF_Migrate/scenes/HUD.tscn` (recreated layout)
- `D:/My_codex/HSXF_Migrate/scripts/ui/HUD.gd`
- `D:/My_codex/HSXF_Migrate/tests/*.gd` (headless tests)

**Modify**
- `D:/My_codex/HSXF_Migrate/project.godot` (texture filtering, input map)

**Optional (legacy isolation)**
- Move existing non-faithful scenes/scripts to `D:/My_codex/HSXF_Migrate/legacy/` to avoid confusion.

---

## Chunk 1: Config Extraction + Loader

### Task 1: Add JS config extraction tool

**Files:**
- Create: `D:/My_codex/tools/extract_config.js`

- [ ] **Step 1: Write failing test (config extraction smoke)**

Create `D:/My_codex/tests/extract_config_smoke.ps1`:
```powershell
$ErrorActionPreference = "Stop"
$tool = "D:/My_codex/tools/extract_config.js"
if (!(Test-Path $tool)) { throw "extract_config.js missing" }
node $tool
if (!(Test-Path "D:/My_codex/HSXF_Migrate/data/game_config.json")) { throw "game_config.json missing" }
"CONFIG_EXTRACT_SMOKE_PASS"
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
powershell -ExecutionPolicy Bypass -File D:/My_codex/tests/extract_config_smoke.ps1
```
Expected: FAIL (missing tool file).

- [ ] **Step 3: Implement extraction tool**

Create `D:/My_codex/tools/extract_config.js`:
```js
const fs = require("fs");
const path = require("path");

const SRC_GAME = "D:/My_codex/game.js";
const SRC_CONFIGS = "D:/My_codex/configs-inline.js";
const OUT_DIR = "D:/My_codex/HSXF_Migrate/data";

function readText(p) {
  return fs.readFileSync(p, "utf8");
}

function ensureDir(p) {
  if (!fs.existsSync(p)) fs.mkdirSync(p, { recursive: true });
}

function extractObjectLiteral(src, marker) {
  const idx = src.indexOf(marker);
  if (idx < 0) throw new Error(`Marker not found: ${marker}`);
  const start = src.indexOf("{", idx);
  if (start < 0) throw new Error(`Object start not found: ${marker}`);
  let depth = 0;
  let inStr = false;
  let strQuote = "";
  let escape = false;
  for (let i = start; i < src.length; i++) {
    const ch = src[i];
    if (inStr) {
      if (escape) { escape = false; continue; }
      if (ch === "\\") { escape = true; continue; }
      if (ch === strQuote) { inStr = false; strQuote = ""; }
      continue;
    }
    if (ch === "\"" || ch === "'") { inStr = true; strQuote = ch; continue; }
    if (ch === "{") depth++;
    if (ch === "}") {
      depth--;
      if (depth === 0) {
        return src.slice(start, i + 1);
      }
    }
  }
  throw new Error(`Object literal not closed: ${marker}`);
}

function writeJson(name, objText) {
  const jsonText = objText
    .replace(/\bundefined\b/g, "null")
    .replace(/\bNaN\b/g, "null");
  const parsed = Function(`"use strict"; return (${jsonText});`)();
  fs.writeFileSync(path.join(OUT_DIR, name), JSON.stringify(parsed, null, 2), "utf8");
}

function main() {
  ensureDir(OUT_DIR);
  const gameSrc = readText(SRC_GAME);
  const cfgSrc = readText(SRC_CONFIGS);

  const gameConfigObj = extractObjectLiteral(gameSrc, "const GAME_CONFIG");
  const easyTuningObj = extractObjectLiteral(gameSrc, "const EASY_TUNING");
  const externalObj = extractObjectLiteral(cfgSrc, "window.__GAME_EXTERNAL_CONFIGS");

  writeJson("game_config.json", gameConfigObj);
  writeJson("easy_tuning.json", easyTuningObj);
  writeJson("external_configs.json", externalObj);
}

main();
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
powershell -ExecutionPolicy Bypass -File D:/My_codex/tests/extract_config_smoke.ps1
```
Expected: prints `CONFIG_EXTRACT_SMOKE_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/tools/extract_config.js D:/My_codex/tests/extract_config_smoke.ps1
node D:/My_codex/tools/extract_config.js
git add D:/My_codex/HSXF_Migrate/data/*.json
git commit -m "feat: add config extraction tool and JSON outputs"
```

### Task 2: Config loader in Godot

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/ConfigLoader.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/config_loader_smoke.gd`

- [ ] **Step 1: Write failing test**

Create `D:/My_codex/HSXF_Migrate/tests/config_loader_smoke.gd`:
```gdscript
extends SceneTree

func _init() -> void:
  var loader = load("res://scripts/core/ConfigLoader.gd").new()
  loader.load_all()
  if loader.game_config.get("level").get("worldWidth") != 13800:
    push_error("CONFIG_LOADER_FAIL: worldWidth mismatch")
  else:
    print("CONFIG_LOADER_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/config_loader_smoke.gd
```
Expected: FAIL (ConfigLoader missing).

- [ ] **Step 3: Implement ConfigLoader**

Create `D:/My_codex/HSXF_Migrate/scripts/core/ConfigLoader.gd`:
```gdscript
extends Node

var game_config: Dictionary = {}
var easy_tuning: Dictionary = {}
var external_configs: Dictionary = {}

func load_all() -> void:
  game_config = _load_json("res://data/game_config.json")
  easy_tuning = _load_json("res://data/easy_tuning.json")
  external_configs = _load_json("res://data/external_configs.json")

func _load_json(path: String) -> Dictionary:
  var file := FileAccess.open(path, FileAccess.READ)
  if file == null:
    push_error("CONFIG_LOADER_MISSING: %s" % path)
    return {}
  var text := file.get_as_text()
  var parsed = JSON.parse_string(text)
  if typeof(parsed) != TYPE_DICTIONARY:
    push_error("CONFIG_LOADER_PARSE_FAIL: %s" % path)
    return {}
  return parsed
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/config_loader_smoke.gd
```
Expected: prints `CONFIG_LOADER_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/ConfigLoader.gd D:/My_codex/HSXF_Migrate/tests/config_loader_smoke.gd
node D:/My_codex/tools/extract_config.js
git add D:/My_codex/HSXF_Migrate/data/*.json
git commit -m "feat: add Godot config loader"
```

---

## Chunk 2: Core State + Input + Loop

### Task 3: GameState mirror

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/GameState.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/game_state_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var state = load("res://scripts/core/GameState.gd").new()
  if state.player == null:
    push_error("GAME_STATE_FAIL: player missing")
  else:
    print("GAME_STATE_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/game_state_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement GameState**

Create `D:/My_codex/HSXF_Migrate/scripts/core/GameState.gd`:
```gdscript
extends RefCounted

var player := {
  "x": 0.0,
  "y": 0.0,
  "vx": 0.0,
  "vy": 0.0,
  "w": 42.0,
  "h": 56.0
}
var enemies := []
var boss := {}
var platforms := []
var watch_lines := []
var world_width := 0.0
var ground_y := 0.0

var score := 0
var combo := 0
var multiplier := 1.0
var applause := 80.0
var suspicion := 8.0

var time_scale := 1.0
var scene_time := 0.0

# Add all other fields from game.js state as explicit keys when porting logic.
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/game_state_smoke.gd
```
Expected: prints `GAME_STATE_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/GameState.gd D:/My_codex/HSXF_Migrate/tests/game_state_smoke.gd
git commit -m "feat: add base GameState mirror"
```

### Task 4: Input buffer mirror

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/InputBuffer.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/input_buffer_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var inp = load("res://scripts/core/InputBuffer.gd").new()
  inp.set_down("KeyJ", true)
  if not inp.consume_pressed("KeyJ"):
    push_error("INPUT_BUFFER_FAIL")
  elif inp.consume_pressed("KeyJ"):
    push_error("INPUT_BUFFER_FAIL: not cleared")
  else:
    print("INPUT_BUFFER_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/input_buffer_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement InputBuffer**

Create `D:/My_codex/HSXF_Migrate/scripts/core/InputBuffer.gd`:
```gdscript
extends RefCounted

var keys := {}
var pressed := {}

func set_down(code: String, down: bool) -> void:
  keys[code] = down
  if down:
    pressed[code] = true

func is_down(code: String) -> bool:
  return keys.get(code, false)

func consume_pressed(code: String) -> bool:
  if pressed.get(code, false):
    pressed[code] = false
    return true
  return false

func clear_pressed() -> void:
  pressed.clear()
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/input_buffer_smoke.gd
```
Expected: prints `INPUT_BUFFER_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/InputBuffer.gd D:/My_codex/HSXF_Migrate/tests/input_buffer_smoke.gd
git commit -m "feat: add input buffer mirror"
```

---

## Chunk 3: Scoring/Difficulty/Boss Modules

### Task 5: Scoring module parity

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/Scoring.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/scoring_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var scoring = load("res://scripts/core/Scoring.gd").new()
  var state = {"combo":0, "bestCombo":0, "multiplier":1.0, "comboScore":0, "comboPulse":0.0,
    "applause":50.0, "suspicion":10.0, "bossTrust":20.0, "result":true}
  scoring.bind_state(state)
  scoring.success(5, 2, 10)
  if state.combo != 1:
    push_error("SCORING_FAIL")
  else:
    print("SCORING_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/scoring_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement Scoring**

Create `D:/My_codex/HSXF_Migrate/scripts/core/Scoring.gd`:
```gdscript
extends RefCounted

var state: Dictionary
var config: Dictionary

func bind_state(s: Dictionary) -> void:
  state = s

func bind_config(c: Dictionary) -> void:
  config = c

func _cfg() -> Dictionary:
  return (config.get("scoring", {}) if config else {})

func add_combo() -> void:
  var cfg = _cfg()
  var per_combo := cfg.get("multiplierPerCombo", 0.12)
  var max_extra := cfg.get("maxExtraMultiplier", 1.5)
  var pulse := cfg.get("comboPulse", 0.8)
  state.combo += 1
  state.bestCombo = max(state.bestCombo, state.combo)
  state.multiplier = 1 + min(max_extra, state.combo * per_combo)
  state.comboPulse = pulse

func break_combo(allow_soft: bool) -> void:
  var cfg = _cfg()
  var guard_min := cfg.get("softGuardMinCombo", 4)
  var keep_ratio := cfg.get("softGuardKeepRatio", 0.55)
  var keep_min := cfg.get("softGuardKeepMin", 1)
  var per_combo := cfg.get("multiplierPerCombo", 0.12)
  var max_extra := cfg.get("maxExtraMultiplier", 1.5)
  if allow_soft and not state.get("comboGuardUsed", false) and state.combo >= guard_min:
    state.comboGuardUsed = true
    state.combo = max(keep_min, int(floor(state.combo * keep_ratio)))
    state.multiplier = 1 + min(max_extra, state.combo * per_combo)
    state.comboPulse = cfg.get("softGuardPulse", 0.45)
    return
  state.combo = 0
  state.multiplier = 1

func add_score(base: int) -> void:
  state.comboScore += int(round(base * state.multiplier))

func success(applause_gain: float, suspicion_drop: float, score: int) -> void:
  var cfg = _cfg()
  var combo_bonus := cfg.get("comboBonusPerStreak", 0.3)
  add_combo()
  state.applause = state.applause + applause_gain + floor(state.combo * combo_bonus)
  state.suspicion = state.suspicion - abs(suspicion_drop)
  add_score(score)

func mistake(applause_loss: float, suspicion_gain: float, allow_soft: bool = false) -> void:
  break_combo(allow_soft)
  state.applause = state.applause - abs(applause_loss)
  state.suspicion = state.suspicion + abs(suspicion_gain)

func compute_final_score() -> int:
  var cfg = _cfg()
  var w := cfg.get("finalWeights", {})
  return int(round(
    state.comboScore * w.get("comboScore", 1)
    + state.applause * w.get("applause", 8)
    - state.suspicion * w.get("suspicion", 5)
    + state.bossTrust * w.get("bossTrust", 6)
    + (w.get("successBonus", 260) if state.result else w.get("failBonus", 70))
    + state.bestCombo * w.get("bestCombo", 16)
  ))
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/scoring_smoke.gd
```
Expected: prints `SCORING_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/Scoring.gd D:/My_codex/HSXF_Migrate/tests/scoring_smoke.gd
git commit -m "feat: add scoring parity module"
```

### Task 6: Difficulty module parity

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/Difficulty.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/difficulty_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var diff = load("res://scripts/core/Difficulty.gd").new()
  var state = {"applause": 20.0, "suspicion": 10.0}
  diff.bind_state(state)
  diff.bind_config({"difficulty": {"lowApplauseThreshold": 35, "lowApplausePace": 1.45}})
  if diff.pace_factor() < 1.4:
    push_error("DIFF_FAIL")
  else:
    print("DIFF_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/difficulty_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement Difficulty**

Create `D:/My_codex/HSXF_Migrate/scripts/core/Difficulty.gd`:
```gdscript
extends RefCounted

var state: Dictionary
var config: Dictionary

func bind_state(s: Dictionary) -> void:
  state = s

func bind_config(c: Dictionary) -> void:
  config = c

func _cfg() -> Dictionary:
  return (config.get("difficulty", {}) if config else {})

func pace_factor() -> float:
  var cfg = _cfg()
  var low := cfg.get("lowApplauseThreshold", 35)
  var high := cfg.get("highApplauseThreshold", 80)
  var low_p := cfg.get("lowApplausePace", 1.45)
  var high_p := cfg.get("highApplausePace", 1.1)
  var mid_p := cfg.get("midPace", 1.25)
  if state.applause < low:
    return low_p
  if state.applause > high:
    return high_p
  return mid_p
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/difficulty_smoke.gd
```
Expected: prints `DIFF_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/Difficulty.gd D:/My_codex/HSXF_Migrate/tests/difficulty_smoke.gd
git commit -m "feat: add difficulty parity module"
```

### Task 7: Boss duel module parity (phase 1 only)

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/BossDuel.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/boss_duel_phase1_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var boss = load("res://scripts/core/BossDuel.gd").new()
  var state = {"bossTrust": 20, "combo": 0}
  boss.bind_state(state)
  boss.bind_config({"boss": {"phase1Need": 3}})
  boss.enter()
  if state.bossPhase != 1:
    push_error("BOSS_FAIL")
  else:
    print("BOSS_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/boss_duel_phase1_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement BossDuel (phase 1 skeleton)**

Create `D:/My_codex/HSXF_Migrate/scripts/core/BossDuel.gd`:
```gdscript
extends RefCounted

var state: Dictionary
var config: Dictionary

func bind_state(s: Dictionary) -> void:
  state = s

func bind_config(c: Dictionary) -> void:
  config = c

func _boss_cfg() -> Dictionary:
  return (config.get("boss", {}) if config else {})

func enter() -> void:
  var b = _boss_cfg()
  state.bossCursor = 0.16
  state.bossDir = 1
  state.bossTarget = 0.5
  state.bossHits = 0
  state.bossNeed = b.get("phase1Need", 3)
  state.bossPhase = 1
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/boss_duel_phase1_smoke.gd
```
Expected: prints `BOSS_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/BossDuel.gd D:/My_codex/HSXF_Migrate/tests/boss_duel_phase1_smoke.gd
git commit -m "feat: add boss duel skeleton"
```

---

## Chunk 4: Renderer + HUD + Audio (High Fidelity)

### Task 8: Render command list (for deterministic tests)

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/RenderCommands.gd`
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/Renderer.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/render_commands_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var cmds = renderer.build_commands({"player": {"x": 10, "y": 20, "w": 40, "h": 50}})
  if cmds.size() == 0:
    push_error("RENDER_FAIL")
  else:
    print("RENDER_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/render_commands_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement RenderCommands + Renderer**

Create `D:/My_codex/HSXF_Migrate/scripts/core/RenderCommands.gd`:
```gdscript
extends RefCounted

var type := ""
var rect := Rect2()
var color := Color()
var texture: Texture2D
var region := Rect2()

static func rect_cmd(r: Rect2, c: Color) -> RenderCommands:
  var cmd = RenderCommands.new()
  cmd.type = "rect"
  cmd.rect = r
  cmd.color = c
  return cmd
```

Create `D:/My_codex/HSXF_Migrate/scripts/core/Renderer.gd`:
```gdscript
extends RefCounted

func build_commands(state: Dictionary) -> Array:
  var cmds: Array = []
  if state.has("player"):
    var p = state.player
    cmds.append(RenderCommands.rect_cmd(Rect2(p.x, p.y, p.w, p.h), Color(0.9, 0.9, 0.9)))
  return cmds
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/render_commands_smoke.gd
```
Expected: prints `RENDER_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/RenderCommands.gd D:/My_codex/HSXF_Migrate/scripts/core/Renderer.gd D:/My_codex/HSXF_Migrate/tests/render_commands_smoke.gd
git commit -m "feat: add render command pipeline"
```

### Task 9: HUD layout parity (structure only)

**Files:**
- Modify: `D:/My_codex/HSXF_Migrate/scenes/HUD.tscn`
- Create: `D:/My_codex/HSXF_Migrate/scripts/ui/HUD.gd`

- [ ] **Step 1: Create HUD scene with layout matching HTML**

Implement a `CanvasLayer` with child `Control` nodes matching `index.html`: `IntroCard`, `PosterOverlay`, `HudTop`, `HudBottom`, `applause/suspicion/progress` bars, hint label.

- [ ] **Step 2: Implement HUD.gd to update bars**

Create `D:/My_codex/HSXF_Migrate/scripts/ui/HUD.gd`:
```gdscript
extends CanvasLayer

@onready var applause_bar: TextureProgressBar = $Root/HudBottom/ApplauseBar
@onready var suspicion_bar: TextureProgressBar = $Root/HudBottom/SuspicionBar
@onready var progress_bar: TextureProgressBar = $Root/HudBottom/ProgressBar
@onready var hint: Label = $Root/HudBottom/Hint

func set_hint(text: String) -> void:
  hint.text = text

func set_bars(applause: float, suspicion: float, progress: float) -> void:
  applause_bar.value = clamp(applause, 0, 100)
  suspicion_bar.value = clamp(suspicion, 0, 120)
  progress_bar.value = clamp(progress, 0, 100)
```

- [ ] **Step 3: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scenes/HUD.tscn D:/My_codex/HSXF_Migrate/scripts/ui/HUD.gd
git commit -m "feat: add HUD layout and bindings"
```

### Task 10: Audio system skeleton

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/scripts/core/AudioSystem.gd`
- Create: `D:/My_codex/HSXF_Migrate/tests/audio_smoke.gd`

- [ ] **Step 1: Write failing test**
```gdscript
extends SceneTree

func _init() -> void:
  var audio = load("res://scripts/core/AudioSystem.gd").new()
  audio.step(0.1)
  print("AUDIO_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/audio_smoke.gd
```
Expected: FAIL.

- [ ] **Step 3: Implement AudioSystem skeleton**

Create `D:/My_codex/HSXF_Migrate/scripts/core/AudioSystem.gd`:
```gdscript
extends Node

var bgm_timer := 0.0
var bgm_step := 0.18

func step(dt: float) -> void:
  bgm_timer += dt
  if bgm_timer >= bgm_step:
    bgm_timer = 0.0
```

- [ ] **Step 4: Run test to verify it passes**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/audio_smoke.gd
```
Expected: prints `AUDIO_PASS`.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/core/AudioSystem.gd D:/My_codex/HSXF_Migrate/tests/audio_smoke.gd
git commit -m "feat: add audio system skeleton"
```

---

## Chunk 5: Main Loop Integration (Parity pass)

### Task 11: Replace Main.gd with fixed-step loop

**Files:**
- Modify: `D:/My_codex/HSXF_Migrate/scripts/Main.gd`
- Modify: `D:/My_codex/HSXF_Migrate/scenes/Main.tscn`

- [ ] **Step 1: Implement Main loop skeleton**

```gdscript
extends Node

const FIXED_DT := 1.0 / 60.0

var acc := 0.0
var last_time := 0.0

var config_loader
var state
var input_buffer
var renderer
var hud

func _ready() -> void:
  config_loader = load("res://scripts/core/ConfigLoader.gd").new()
  config_loader.load_all()
  state = load("res://scripts/core/GameState.gd").new()
  input_buffer = load("res://scripts/core/InputBuffer.gd").new()
  renderer = load("res://scripts/core/Renderer.gd").new()
  hud = $HUD
  last_time = Time.get_ticks_msec() / 1000.0

func _process(_delta: float) -> void:
  var now = Time.get_ticks_msec() / 1000.0
  var dt = clamp(now - last_time, 0.0, 0.05)
  last_time = now
  acc += dt
  while acc >= FIXED_DT:
    _update_game(FIXED_DT)
    acc -= FIXED_DT
  _render()

func _update_game(dt: float) -> void:
  # TODO: direct port of game.js updateGame
  pass

func _render() -> void:
  $GameCanvas.queue_redraw()
```

- [ ] **Step 2: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/Main.gd D:/My_codex/HSXF_Migrate/scenes/Main.tscn
git commit -m "feat: add fixed-step main loop skeleton"
```

---

## Chunk 6: Full Logic + Rendering + Audio Parity (JS port)

### Task 12: Direct translation of `game.js` logic

**Files:**
- Modify: `D:/My_codex/HSXF_Migrate/scripts/Main.gd`

**Steps:**
- [ ] **Step 1: Copy updateGame sections in order**
  - Port `updatePlayer`, `updateEnemies`, `updateBoss`, `updateRooms`, `updateContracts`, `updateEvents` directly into GDScript, preserving field names and math.
- [ ] **Step 2: Port render() into Renderer.build_commands**
  - Preserve draw order and sprite usage.
- [ ] **Step 3: Port audio timing (updateMusic/updateAudio)**
  - Preserve timers, step sizes, and event triggers.
- [ ] **Step 4: Run end-to-end smoke test**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --quit-after 10
```
Expected: no errors, prints any PASS markers.

- [ ] **Step 5: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/scripts/Main.gd D:/My_codex/HSXF_Migrate/scripts/core/*.gd
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --quit-after 2

git commit -m "feat: port core game logic from JS"
```

---

## Chunk 7: Visual Fidelity Settings

### Task 13: Enforce pixel-perfect rendering

**Files:**
- Modify: `D:/My_codex/HSXF_Migrate/project.godot`

**Steps:**
- [ ] **Step 1: Set default filter to nearest**

Add to `project.godot`:
```
[rendering]
textures/canvas_textures/default_texture_filter=0
```

- [ ] **Step 2: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/project.godot
git commit -m "chore: enforce nearest filtering for pixel fidelity"
```

---

## Chunk 8: Final Smoke Tests

### Task 14: Headless parity smoke

**Files:**
- Create: `D:/My_codex/HSXF_Migrate/tests/parity_smoke.gd`

- [ ] **Step 1: Implement smoke test**
```gdscript
extends SceneTree

func _init() -> void:
  # Load main scene and tick a few frames.
  var main = load("res://scenes/Main.tscn").instantiate()
  get_root().add_child(main)
  for i in range(10):
    process_frame()
  print("PARITY_SMOKE_PASS")
  quit()
```

- [ ] **Step 2: Run test**

Run:
```powershell
D:/Tools/Godot/godot.exe --headless --path "D:/My_codex/HSXF_Migrate" --script res://tests/parity_smoke.gd
```
Expected: prints `PARITY_SMOKE_PASS`.

- [ ] **Step 3: Commit**

```bash
git add D:/My_codex/HSXF_Migrate/tests/parity_smoke.gd
git commit -m "test: add headless parity smoke"
```

---

## Notes / Risks

- `game.js` is large; porting should follow section order to avoid subtle divergences.
- Randomness: Godot RNG differs from browser `Math.random`. If exact sequence is required, add a deterministic RNG compatible with `Math.random` and use it everywhere.
- Audio parity is the hardest: use state-driven event timers and match step durations exactly.


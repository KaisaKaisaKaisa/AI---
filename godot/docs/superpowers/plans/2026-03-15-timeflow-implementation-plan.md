# Timeflow (Prime / Overclock / Zero Second) Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement Prime / Overclock / Zero Second with global time scaling, synchronized HUD and BGM rate, and correct input mapping in Godot 4.6.1.

**Architecture:** Add a TimeFlowSystem node that owns time-scale state and uses real (unscaled) dt for timers. Main wires TimeFlowSystem to Player, HUD, AudioSystem, and spawns volley cards for Prime/Zero. Player consults TimeFlowSystem to block/modify card input and apply overclock multipliers.

**Tech Stack:** Godot 4.6.1, GDScript

---

## Constraints / Notes
- No git repo in this workspace; cannot create a dedicated worktree or commit.
- Plan-document-reviewer prompt file not found; automated plan review loop cannot be executed.
- Godot CLI may be unavailable; include manual test steps if headless runs are not possible.

## File Structure (Create / Modify)
- Create: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/TimeFlowSystem.gd`
- Create: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/tests/timeflow_smoke.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/Main.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/Player.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/HUD.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scenes/HUD.tscn`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/AudioSystem.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/BossSystem.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/project.godot`

---

## Chunk 1: TimeFlowSystem Core + Input Map

### Task 1: Update Input Map and Boss Counter Prompt (@game-architect)

**Files:**
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/project.godot`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/BossSystem.gd`

- [ ] **Step 1: Write the failing test**

Create a minimal verification script (to be executed later) that asserts InputMap contains `prime`, `overclock`, and `boss_counter` uses `R` only.

```gdscript
# res://tests/timeflow_smoke.gd (placeholder for now)
```

- [ ] **Step 2: Run test to verify it fails**

Run (if CLI available):
`godot --headless --script res://tests/timeflow_smoke.gd`

Expected: FAIL (actions not present yet).

- [ ] **Step 3: Write minimal implementation**

Edit `project.godot`:
- Add actions `prime` (Q) and `overclock` (F)
- Change `boss_counter` events to only include `R`

Edit `BossSystem.gd` prompt text:
- Counter prompt to “反制：R” or “反制窗口开启：R”

- [ ] **Step 4: Run test to verify it passes**

Run (if CLI available):
`godot --headless --script res://tests/timeflow_smoke.gd`

Expected: PASS for InputMap checks.

- [ ] **Step 5: Commit**

Skip (no git repo).

### Task 2: Implement TimeFlowSystem Core (@game-architect)

**Files:**
- Create: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/TimeFlowSystem.gd`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/tests/timeflow_smoke.gd`

- [ ] **Step 1: Write the failing test**

Add a smoke test that instantiates TimeFlowSystem, calls a pure `step(real_dt, input_state)` API, and verifies:
- Prime activation sets time_scale to ~0.22
- Zero activation sets time_scale to ~0.06 and queues shots
- Overclock activation lasts 6 seconds real time

```gdscript
# res://tests/timeflow_smoke.gd
extends SceneTree

func _init():
  var sys = load("res://scripts/TimeFlowSystem.gd").new()
  sys._test_boot()
  # Prime
  sys.step(0.0, {"prime": true, "card": false, "overclock": false})
  assert(sys.is_prime_active())
  assert(sys.get_time_scale() < 0.3)
  # Zero
  sys.force_zero_for_test()
  sys.step(0.1, {"card": true})
  assert(sys.get_zero_queued() >= 1)
  # Overclock duration
  sys.force_overclock_for_test()
  var t := 0.0
  while t < 6.1:
    sys.step(0.1, {})
    t += 0.1
  assert(!sys.is_overclock_active())
  print("TIMEFLOW_SMOKE_PASS")
  quit()
```

- [ ] **Step 2: Run test to verify it fails**

Run (if CLI available):
`godot --headless --script res://tests/timeflow_smoke.gd`

Expected: FAIL (TimeFlowSystem missing).

- [ ] **Step 3: Write minimal implementation**

Create `TimeFlowSystem.gd` with:
- State: prime, overclock, zero, time_scale
- `step(real_dt, input_state)` pure update function
- `_physics_process` computes `real_dt = delta / max(Engine.time_scale, 0.05)` and calls `step` with live input
- Signals: `time_scale_changed`, `prime_state_changed`, `overclock_state_changed`, `zero_state_changed`, `prime_execute`, `zero_release`, `overclock_echo`
- Debug helpers for test only: `_test_boot`, `force_zero_for_test`, `force_overclock_for_test` (guarded by `Engine.is_editor_hint()` or a `const TEST_MODE = true` local flag)

- [ ] **Step 4: Run test to verify it passes**

Run (if CLI available):
`godot --headless --script res://tests/timeflow_smoke.gd`

Expected: prints `TIMEFLOW_SMOKE_PASS` and exits cleanly.

- [ ] **Step 5: Commit**

Skip (no git repo).

**Plan review loop:** plan-document-reviewer unavailable; proceed without automated review.

---

## Chunk 2: Game Integration (Main/Player/HUD/Audio)

### Task 3: Wire TimeFlowSystem in Main (@game-architect)

**Files:**
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/Main.gd`

- [ ] **Step 1: Write the failing test**

Update smoke test to call Main and verify that TimeFlowSystem signals are connected (manual check in editor if CLI unavailable).

- [ ] **Step 2: Run test to verify it fails**

Open `Main.tscn` in Godot and run: expected no timeflow updates yet.

- [ ] **Step 3: Write minimal implementation**

- Instantiate `TimeFlowSystem` in `_ready`, add_child
- Set `timeflow.physics_process_priority = -10` so it runs before Player
- Set `player.timeflow = timeflow`
- Connect signals to HUD and AudioSystem
- Implement callbacks to spawn card volleys for Prime/Zero and to spawn auto-echo for Overclock
- Add overclock meter gains in `_on_projectile_hit`, `_on_slash_hit`, `_on_enemy_died`, and contract/room success events

- [ ] **Step 4: Run test to verify it passes**

Manual: run scene, press Q and see time slow; Zero triggers automatically; F activates overclock if meter full.

- [ ] **Step 5: Commit**

Skip (no git repo).

### Task 4: Player Input Blocking and Multipliers (@game-architect)

**Files:**
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/Player.gd`

- [ ] **Step 1: Write the failing test**

Extend smoke test to call Player `_handle_attacks` with timeflow blocking to ensure no card is fired during Zero.

- [ ] **Step 2: Run test to verify it fails**

Manual: during Zero window, press J and observe card incorrectly fires (expected fail before fix).

- [ ] **Step 3: Write minimal implementation**

- Add `var timeflow: Node` with a small interface:
  - `is_card_input_blocked()`
  - `get_card_cd_mul()`
  - `get_move_mul()`
- In `_handle_attacks`, guard card firing when timeflow blocks
- Apply `card_cd_mul` to `CARD_COOLDOWN`
- Apply `move_mul` to max speed (and optionally dash speed) when overclock is active

- [ ] **Step 4: Run test to verify it passes**

Manual: during Zero, J only queues; after Zero ends, volley fires. Overclock increases move speed / reduces card cooldown.

- [ ] **Step 5: Commit**

Skip (no git repo).

### Task 5: HUD Timeflow Bars and Prompts (@game-architect)

**Files:**
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scenes/HUD.tscn`
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/HUD.gd`

- [ ] **Step 1: Write the failing test**

Manual: confirm no Prime/Overclock/Zero bars exist and prompts overlap.

- [ ] **Step 2: Run test to verify it fails**

Open HUD scene and verify missing bars (expected fail).

- [ ] **Step 3: Write minimal implementation**

- Add `PrimeBar`, `OverclockBar`, `ZeroBar` TextureProgressBars (top-right)
- Add `TimeflowLabel` for current window text (Prime/Zero)
- Add `BossPromptLabel` if missing to avoid overlapping timeflow prompt
- Extend HUD.gd with:
  - `set_timeflow_status(prime, overclock, zero)`
  - `set_timeflow_prompt(text, lock_time)`
  - `set_boss_prompt(text, lock_time)`
- Ensure boss prompt and timeflow prompt are in separate positions.

- [ ] **Step 4: Run test to verify it passes**

Manual: Prime/Zero shows bars and prompt; boss prompt does not overlap.

- [ ] **Step 5: Commit**

Skip (no git repo).

### Task 6: Audio time-scale sync (@game-architect)

**Files:**
- Modify: `D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移/scripts/AudioSystem.gd`

- [ ] **Step 1: Write the failing test**

Manual: during Prime/Zero, BGM pitch does not change (expected fail).

- [ ] **Step 2: Run test to verify it fails**

Run the game and observe no pitch change.

- [ ] **Step 3: Write minimal implementation**

- Add `target_pitch` and `_process(delta)` to smooth pitch changes
- Add `set_time_scale(scale)` method; compute `target_pitch = clamp(scale, 0.08, 1.0)`
- Apply pitch to `music_a` and `music_b` players

- [ ] **Step 4: Run test to verify it passes**

Manual: Prime/Zero slows BGM; returns to normal after.

- [ ] **Step 5: Commit**

Skip (no git repo).

**Plan review loop:** plan-document-reviewer unavailable; proceed without automated review.

---

## Manual Test Checklist (post-implementation)
1. Q triggers Prime; J during window spawns 3-card volley; cooldown set (4.8s/3.6s).
2. Zero auto triggers ~15s; J queues shots; volley fires on end.
3. Overclock meter fills; F triggers 6s echo cards at 0.4s cadence.
4. Engine time slows during Prime/Zero; HUD anim and BGM pitch scale down.
5. Boss counter key is R and prompt shows “反制：R”.

---

**Plan review steps** are skipped due to missing `plan-document-reviewer-prompt.md` in this environment.

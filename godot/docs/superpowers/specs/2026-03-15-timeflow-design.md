# Timeflow (Prime / Overclock / Zero Second) Migration Design

Date: 2026-03-15
Project: 幻时戏法_迁移
Scope: Godot 4.6.1 migration of Prime / Overclock / Zero Second with global time scaling.

## Goals
- Implement Prime, Overclock, and Zero Second in Godot with behavior aligned to the original JS logic.
- Prime/Zero affect global time scale, including gameplay, HUD animations, and BGM rate.
- Zero Second triggers automatically by countdown and allows queued card shots (J only).
- Keep input mapping: Q=Prime, F=Overclock, R=Boss Counter (counter moved off Q/F).
- Preserve performance and avoid deep engine-side changes.

## Non-Goals
- Full balance pass for all combat/chapter systems.
- Re-implement every JS tuning modifier (cards, blessings, chapter factors) in this iteration.
- Multiplayer or network synchronization.

## Current Context
- Godot project root: D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移
- Core systems exist: Combat, BossSystem, Chapter/Room/Contract/Events, AudioSystem.
- Player movement and attack are in scripts/Player.gd.
- Input map currently binds boss_counter to Q/F; must be moved to R.

## Architecture
### New System
- scripts/TimeFlowSystem.gd
  - Owns Prime/Overclock/Zero Second state.
  - Computes and applies global time scale via Engine.time_scale.
  - Uses real (unscaled) dt for internal timers to avoid slow-motion extending windows.
  - Emits signals for HUD and Audio updates.

### Integration
- Main.gd
  - Instantiates TimeFlowSystem and connects signals.
  - For Prime/Zero executions, spawns card volleys (synchronized firing).
  - Routes time-scale changes to AudioSystem and HUD.
- Player.gd
  - Respects “card input override” during Zero Second (counts J presses only).
  - Overclock affects movement/cooldowns by modifiers provided by TimeFlowSystem.
- AudioSystem.gd
  - Adjusts BGM pitch_scale to match time_scale (clamped and smoothed).
  - SFX remains unscaled.
- HUD.gd
  - Shows Prime/Overclock/Zero gauges and timers.
  - Ensures boss prompts do not overlap with timeflow prompts.

## State Model (TimeFlowSystem)
- prime: { active, timer, cooldown, slow_mul }
- overclock: { active, timer, meter, echo_timer }
- zero: { active, timer, next, queued_shots, chain }
- time_scale: float (min of prime/zero scaling, else 1.0)
- real_dt: delta / max(time_scale, 0.05)

## Parameters (Aligned to JS)
- Prime
  - Trigger: Q, if cooldown <= 0 and not active.
  - Duration: 1.3s (real dt)
  - Time scale: 0.22 * primeSlowMul
  - Execute: J during window spawns 3 cards, sets cooldown 4.8s
  - Timeout: cooldown 3.6s
- Overclock
  - Trigger: F when meter >= 100
  - Duration: 6s
  - Echo: auto card every 0.4s (first after 0.12s)
  - Movement multiplier: 1.16
  - Card cooldown multiplier: 0.58
- Zero Second
  - Auto countdown (base 15s), next reduced by chain; clamp 6.8~15
  - Duration: 1.25s
  - Time scale: 0.06
  - During zero: J increments queued_shots up to 8
  - On end: release queued shots as a volley; if 0, chain--

## Input Map Changes
- boss_counter -> R
- Q -> Prime
- F -> Overclock
- Zero does not require a trigger key (auto)

## Time Scale and Audio
- Engine.time_scale set each frame by TimeFlowSystem.
- AudioSystem BGM pitch_scale = clamp(time_scale, 0.08, 1.0), smoothed by lerp.
- HUD animations use scaled delta (engine time), matching visual slow motion.

## Risks and Mitigations
- Risk: Time scale affects timers unintentionally.
  - Mitigation: Use real_dt in TimeFlowSystem for Prime/Zero/Overclock timers.
- Risk: Input overlap with boss counter.
  - Mitigation: Remap boss_counter to R, update prompts.
- Risk: Audio nodes missing.
  - Mitigation: Guarded calls in AudioSystem.

## Test Plan (Manual)
1. Press Q: time slows; press J during window spawns 3 cards; cooldown applied.
2. Let Zero Second trigger automatically; press J multiple times; volley fires on end.
3. Fill Overclock meter; press F; auto card echoes; movement and card CD feel faster.
4. BGM pitch slows during Prime/Zero; returns to normal after.
5. Boss counter uses R and does not conflict with Q/F.

## Open Items
- Source of Overclock meter gain in Godot (hook into Combat signals or staged rewards).
- Prime/Zero UI placements in HUD and exact visual style.

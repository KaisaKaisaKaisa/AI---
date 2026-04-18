# ART STYLE GUIDE

## Visual Direction
- Style: retro theater pixel art.
- Mood: warm stage light + dark curtain contrast.
- Goal: gameplay readability first, decoration second.

## Pixel Rules
- Base render: `320x180` internal canvas, then upscale to `960x540`.
- Character frame size: `16x24` pixels.
- World props: `20x16` (or nearby multiples of 2).
- Keep all sprite coordinates integer-aligned.

## Palette
- Background wall: `#1f2335 #2c3148 #383f5a`
- Floor: `#5d4132 #6a4a37`
- Curtain: `#661524`
- Stage trim: `#a47a4d`
- Outline: `#0f1016`
- Avoid random colors outside this family unless for gameplay cues.

## Character Assets
- Roles: `mage`, `crowd`, `boss`
- Animation sets per role:
  - `idle`: 4 frames (includes subtle blink)
  - `walk`: 4 frames (simple leg/arm swap)
- Always keep a strong silhouette (hat shape for mage, crown line for boss).

## UI Readability
- Interactive targets must have at least one non-color cue:
  - proximity marker (`E`)
  - pulsing outline
- HUD colors:
  - applause: green/gold
  - suspicion: yellow/red
  - combo: cyan
  - boss trust: violet

## Naming Convention
- Use: `[type]_[object]_[variant]_[state]`
- Examples:
  - `spr_mage_idle_01`
  - `spr_boss_walk_03`
  - `prop_hat_stage_a`

## Pipeline Notes
- Current project uses generated in-code sprites (no external PNG atlas yet).
- If moving to external assets later:
  1. Draw in Aseprite at 1x.
  2. Export role sheet by animation row.
  3. Keep frame dimensions fixed per role.
  4. Integrate through a single atlas loader file.

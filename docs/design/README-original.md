# 幻时戏法：剧场增强版（3D 单机）

## 运行方式
1. 直接双击 `index.html`。
2. 点击“进入剧场”开始演出。
3. 默认从 CDN 加载 Three.js 进入真实 WebGL 渲染；若网络不可用会自动回退基础渲染。

## 核心玩法
- 8 段流程：确认手表类型 -> 展示 -> 预告 -> 两段铺垫 -> 手法误导 -> 确认 -> Boss -> 异地重现。
- 双压力系统：`观众掌声` 与 `怀疑值`。
- Boss 观众模式：额外节拍对抗，影响结算分与最终压力。
- 连击评分：连续成功提升倍率并强化最终得分。
- 新手保护：关键判定窗口更宽、超时惩罚更轻、各阶段计时更充裕。
- 运行架构：`固定时间步 UPDATE + 渲染分离`，输入采用动作映射层（便于后续手柄/重映射扩展）。
- 架构迭代 A：`scoring.js` / `difficulty.js` / `boss-duel.js` 已从主文件拆分。

## 3D 升级点
- Three.js 真实 WebGL 渲染（PBR 材质、聚光灯、体积感舞台光效）。
- 第三人称 3D 相机与舞台渲染（舞台网格、角色体块、道具立体化）。
- 基础 3D 碰撞与边界限制（角色不会穿出舞台）。
- 距离简化渲染（简单 LOD 思路：远处减少侧面绘制）。
- 粒子系统：成功/失败/Boss 节拍/结算都会触发对应粒子反馈。
- 观众席动态反应：掌声、连击和失误会影响观众动作与舞台光氛围。

## Boss 增强
- 一阶段：传统节拍命中（紫色窗口）。
- 二阶段：光束扫场反击（两侧安全区命中），提升信服度后进入最终重现。
- 平衡补丁：Boss 二阶段降速与轻惩罚；新增每局一次连击软保护；高怀疑时触发动态保底补时。
- 数据化平衡：自动记录阶段超时热点、失败原因、Boss 二阶段命中率，并在结算页给出调参建议（本地存储）。

## 音频系统
- 分类总线：`Master / Music / SFX / Ambient / UI / Voice`。
- 自适应音乐：按状态切换 `Menu / Stage / Tension / Boss / Result`。
- 事件 Ducking：关键音效触发时自动压低音乐。
- 音量设置自动保存在浏览器本地存储。

## 操作
- `WASD` / 方向键：移动
- `E`：互动（展示 / 封存 / 最终揭示）
- `空格`：节拍与手法操作
- `1/2/3/4`：快速切换 Shader 预设
- `Q/E`：循环切换 Shader 预设（演出中 `E` 保留互动，不会被切换抢占）
- 鼠标：点击选项与确认观众
- `R`：热更新外部配置（不中断当前对局）

## Iteration B: External Configs
- Runtime now supports optional external JSON overrides in `./configs/`:
  - `game-balance.json`
  - `props.json`
  - `audio-patterns.json`
- Boot flow attempts to load these files via `fetch` with timeout and safe fallback.
- If files are missing or blocked (for example `file://` mode in some browsers), the game keeps using built-in defaults.
- HUD hit windows and boss safe zones now render from config values, matching gameplay logic.

## Iteration C: Hot Reload + Weighted Boss
- Press `R` during gameplay to hot-reload external configs without refreshing the page.
- Optional auto hot-reload is supported via `balance.hotReload` (`enabled`, `intervalSec`, `autoInMenu`, `showHintOnAuto`).
- Boss now supports weighted mode selection and runtime-tunable mode modifiers:
  - `balance.boss.modeWeights`
  - `balance.boss.modeModifiers`
- Crowd reaction rendering is now data-driven through `balance.crowd`.

## Iteration D: Animation Shader (Toon)
- Added stylized animation-shader pipeline for key actors/props in WebGL mode:
  - 3-tone toon shading (`MeshToonMaterial` + quantized gradient map)
  - Inverted-hull outline
  - Rim light (Fresnel-style, shader patch)
- All parameters are data-driven in `balance.animationShader` and support runtime hot reload.
- Intro card now exposes preset switching (`Basic Anime / Advanced Illustration / Stylized Sketch / Cyber VFX`).
- Added in-session shader tuning panel (non-persistent): enable toggle + ToonSteps/Rim/Outline/Sketch/Glow sliders + reset-to-preset.

## Iteration E: Shader JSON + Preset Light Link
- Added `Copy Current Shader JSON` / `Apply Pasted JSON` controls in the shader panel:
  - Export serializes the current effective shader config (preset + runtime tuning).
  - Import validates JSON and applies it immediately for the current session.
- `balance.animationShader` now supports:
  - `autoLightLink` (enable/disable shader-to-light linkage)
  - `lights` profile (`keyMul`, `fillMul`, `rimMul`, `bossBeamMul`, and optional light colors)
- Preset-linked lighting is now applied in WebGL runtime:
  - When linked, key/fill/rim/boss beam intensities and colors follow the active shader profile.
  - When disabled, stage light colors fall back to the original scene baseline.

## Iteration F: Camera Stability + Scroll Guard
- Added stable third-person camera tuning via `balance.camera`:
  - `followDistance`, `followHeight`, `lookDistance`
  - `positionLerp`, `rotationLerp`
  - `fixedYawDeg`, `yawFollowMove`, `yawFollowSpeed`, `yawDeadzoneDeg`
- Added camera preset system with hot switch (`C`) via:
  - `balance.cameraPreset`
  - `balance.cameraPresets.steady / balanced / cinematic`
- Added visual camera preset dropdown (`镜头预设`) on intro card, synchronized with runtime config and `C` hot switch.
- Camera now follows player translation stably and rotates toward movement direction with deadzone + speed cap, reducing WASD jitter.
- Input guard now blocks browser scrolling during gameplay:
  - Keyboard: `Space` / arrow keys default scroll behavior prevented.
  - Pointer: `wheel` and `touchmove` are prevented inside the game shell while in-run.

## Iteration G: Map Design Pass (Hub + Landmarks)
- Added map design runtime config in `balance.mapDesign` (supports hot reload).
- Stage now includes hub-style decorative structures:
  - Side stalls
  - Stage gate/arch
- Added animated 3D landmark beacons (spectator, bag, stage, reveal props, boss stage).
- Added HUD objective navigator card with dynamic target name + distance.
- All map design elements gracefully fallback in non-WebGL rendering.

## Iteration H: Zone + Portal Navigation
- Added simple map zone awareness (left wing / center / right wing / backstage), displayed in HUD navigator.
- Added portal pads (`F` key) for fast relocation to:
  - Spectator area
  - Bag area
  - Reveal area
- Portal system is data-driven in `balance.mapDesign`:
  - `portalPads`
  - `portalRange`
  - `portalCooldownSec`
- Added portal hint labels in scene overlay and animated portal rings in WebGL mode.

## Iteration I: Lobby Voting Pads + Stage Themes
- Added lobby voting pads (`E` interaction) to switch stage theme during early flow.
- Added 3 stage themes:
  - Classic
  - Neon
  - Vintage
- Theme changes now affect:
  - Fallback (non-WebGL) sky/stage colors
  - WebGL stage materials, scene fog/background, and light multipliers/tints
- Added vote pad hints and active-theme feedback in HUD navigator.
- Config keys in `balance.mapDesign`:
  - `votingPads`
  - `voteInteractRange`
  - `voteCooldownSec`
  - `defaultTheme`

## Iteration J: Cinematic Map Upgrade (Audience Tiers + Stage Layers)
- Reworked map scene with stronger theater composition inspired by lobby/hub flow patterns:
  - Center aisle and trim lines to guide player movement
  - Multi-layer audience seating tiers (side + back) for depth
  - Proscenium pillars, side wings, and backstage framing
  - Display pedestals and stage footlights for focal accents
- Theme system now includes richer scene palette fields (aisle, seats, wings, trims, lights), so `classic/neon/vintage` feel more distinct.
- WebGL and fallback renderer now share the same map decor layout generator to keep visual parity.
- Crowd placement in WebGL now follows audience tier spawn points with per-tier base heights.
- New optional map config switches in `balance.mapDesign`:
  - `decorAisle`
  - `decorAudienceTiers`
  - `decorPedestals`
  - `decorBackstageProps`
  - `decorLightingRigs`

## Iteration K: Map Collision + Theme-Exclusive Landmarks
- Added map static collision volumes so character movement feels grounded in the upgraded theater:
  - Audience seating tiers are now blocked
  - Side wing / backstage frame has collision boundaries
  - Front pedestals are solid
- Added theme-exclusive landmark sets (`classic / neon / vintage`), each with dedicated landmark positions and colors.
- Theme landmarks are now rendered in both:
  - WebGL (as animated beacons)
  - Fallback renderer (as stylized low-poly landmark props)
- New optional config switches in `balance.mapDesign`:
  - `themeLandmarks`
  - `mapCollision`
  - `collisionAudienceTiers`
  - `collisionBackstage`
  - `collisionPedestals`

## Iteration L: Theme Landmark Particle Styles
- Added theme-specific landmark particle styles in WebGL:
  - `classic`: warm gold sparks
  - `neon`: high-energy cyan electric glints
  - `vintage`: slower amber dust glow
- Particle pipeline now supports per-particle gravity and drag, so different FX styles have distinct motion.
- Existing gameplay FX (`good/bad/stage/boss/win`) are now routed through a shared world-space particle emitter for consistent tuning.
- Fallback renderer now shows lightweight orbiting glow particles around theme landmarks for non-WebGL mode.
- New optional config switches in `balance.mapDesign`:
  - `themeLandmarkFx`
  - `themeLandmarkFxRate`
  - `themeLandmarkFxIntensity`

## Iteration M: View Mode Toggle + Character Arm/Face Upgrade
- Added camera view mode switching (`V` key):
  - `auto`: switches to first-person while moving, returns to third-person when idle
  - `third`: fixed third-person follow
  - `first`: fixed first-person
- First-person camera parameters are now configurable in `balance.camera`:
  - `firstPersonEyeHeight`
  - `firstPersonLookDistance`
  - `firstPersonPositionLerp`
  - `firstPersonRotationLerp`
- During first-person mode, local player rig is hidden in WebGL to avoid clipping.
- Character models upgraded:
  - Added clearer upper/lower arm + hand parts in WebGL rigs
  - Added animated facial expression components (eyes, brows, mouth) for player, spectator, boss, and crowd
  - Fallback renderer also now draws visible arms and simple dynamic face expression.
- Watch type confirmation stage now suppresses voting-pad theme text to reduce distraction.

## Iteration N: First-Person Casting Hands + Smooth Movement + 120° Mouse Look
- First-person mode now shows casting hands only (WebGL camera-attached hand rig), while hiding the full local body mesh.
- First-person hands upgraded to shoulder-elbow-wrist layered motion with IK-like bending solve for smoother casting poses.
- Added casting energy arc between both hands in first-person:
  - WebGL: dynamic beam core + jittering arc nodes
  - Fallback: animated quadratic arc + spark dots
- Added lightweight first-person hand overlay fallback for non-WebGL mode.
- WASD movement now uses acceleration/deceleration smoothing instead of abrupt speed switching.
- Added movement tuning config:
  - `balance.movement.accel`
  - `balance.movement.decel`
  - `balance.movement.turnLerp`
- Added mouse-drag camera yaw control with 120° total range (±60°), with smooth interpolation.
- Mouse-look is enabled during active gameplay scenes and disabled in click-heavy UI scenes (watch type / memory / confirmation).

## Iteration O: Casting Charge Tiers
- Added casting charge tiers (base / mid / high) while holding `Space` in movement-enabled stages.
- Charge level now drives first-person casting visuals:
  - hand glow color/intensity
  - arc color/intensity and jitter amplitude
  - release pulse burst on key-up
- Added on-screen charge bar + tier label in HUD during movement stages.
- Added charge SFX cues for tier-up and release.

## Iteration P: High-Tier Recovery + Camera Impact
- Added high-tier charge exclusive recovery motion after release:
  - first-person arms pull back and settle with stronger shoulder/elbow recoil
- Added short camera impact on release:
  - stronger impact for high-tier release
  - includes brief pitch kick and lateral shake
- Recovery and camera impact decay quickly to avoid long control disturbance.

## Iteration Q: Facing Sync + Hand Detail + Release Fireworks
- Improved actor facing sync in fallback renderer:
  - player model now rotates with movement heading during WASD movement
  - spectator/audience/boss facing is now more directionally readable
- Improved first-person hand detail:
  - added thumb/finger meshes and wrist band details
  - finger curl now reacts to charge/recovery state
- Added release fireworks on charge key-up:
  - medium release: lighter burst
  - high-tier release: larger multi-burst fireworks

## Runtime Notes (2026-03)
- `file://` mode now skips `fetch` config loading to avoid CORS errors.
- Optional inline config bootstrap file: `configs-inline.js`.
- Quality presets added:
  - `G` to cycle `performance / balanced / ultra`
  - setting persists via `localStorage`
- Pause/Resume:
  - `P` to pause/resume gameplay
- Best compatibility:
  - Use `http://` or `https://` for full external config hot-reload.
  - In `file://` mode, built-in and inline configs are used.

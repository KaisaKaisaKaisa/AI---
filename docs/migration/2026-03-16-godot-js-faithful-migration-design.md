# 2026-03-16-godot-js-faithful-migration-design

## 目标与验收

1. 行为与数值完全对齐 `D:\My_codex\game.js` + `scoring.js / difficulty.js / boss-duel.js / configs-inline.js`，不引入任何新玩法或改动。
2. 画面尺寸与缩放等同 JS Canvas（含 `imageSmoothingEnabled=false` 的锐利像素效果）。
3. HUD/提示/UI 位置、字号、颜色、层级尽量复刻 `index.html + style.css`。
4. 音频按 WebAudio 的合成逻辑复刻（节拍与事件音一致），不使用替代音频文件。
5. 配置来源：`GAME_CONFIG` 与 `configs-inline.js` 解析为 JSON，Godot 运行时加载作为唯一数值来源，避免手抄偏差。

## 设计概览

采用“单主循环 + 纯数据状态 + 手工碰撞 + Canvas 式绘制”的架构，最大限度保持 JS 结构与行为一致，避免 Godot 物理系统引入偏差。

## 场景树与模块

- `Main` (Node): 主循环脚本 `Main.gd`，负责固定步长更新、调度各系统、驱动渲染与 HUD 刷新。
- `GameCanvas` (Node2D): 世界渲染，重写 `_draw()`，按 JS `render()` 顺序绘制。
- `HUD` (CanvasLayer + Control): 复刻 `index.html/style.css` 的 UI 布局。
- `Audio` (Node): 复刻 WebAudio 的节拍/事件音系统。

**原则**
- 不使用 Godot 物理组件进行移动与碰撞，完全按 JS AABB/平台修正逻辑实现。
- 固定步长逻辑：`FIXED_DT = 1/60` + accumulator + clamp dt。
- 数据驱动：所有数值来自 JSON 配置文件。

## 配置与数据加载

- `game.js` 中的 `GAME_CONFIG` 与 `EASY_TUNING`、`configs-inline.js` 中的 `window.__GAME_EXTERNAL_CONFIGS` 统一提取为 JSON。
- Godot 启动时一次性加载并缓存为唯一数值来源。
- 统一 UTF-8 编码，避免中文乱码。

## 主循环与逻辑层

- 复刻 JS `loop()`：
  - `dt = clamp(now - last, 0, 0.05)`
  - `acc += dt; while acc >= FIXED_DT: updateGame(FIXED_DT); updateMusic(FIXED_DT * timeScale); acc -= FIXED_DT`
  - 渲染与 HUD 刷新分离。

- 逻辑模块结构：
  - `GameState.gd`：JS `state` 的完整镜像。
  - `Scoring.gd`：等价 `scoring.js`。
  - `Difficulty.gd`：等价 `difficulty.js`。
  - `BossDuel.gd`：等价 `boss-duel.js`。
  - `Main.gd`：严格按 JS `updateGame()` 顺序调用。

- 输入处理：`Input` 映射到 JS `keys/pressed`，保留 `consumePressed` 逻辑。

## 碰撞与平台

- 完全按 JS 的 AABB 及平台修正逻辑实现。
- 平台与地面数据来自 `GAME_CONFIG.level.platforms`。
- 单向平台、下落判定逻辑对齐 JS。
- 角色与敌人包围盒尺寸完全使用 JS 的 `w/h`。

## 渲染复刻

- 在 `GameCanvas._draw()` 中按 JS `render()` 顺序绘制。
- 坐标与相机逻辑严格沿用 JS。
- 禁用纹理过滤与缩放平滑，匹配 `imageSmoothingEnabled=false`。

## HUD 复刻

- 使用 `Control` 节点复刻 `index.html + style.css` 的布局、字体、颜色与层级。
- HUD 只读取状态，不引入逻辑分叉。

## 音频复刻

- 使用 Godot `AudioStreamGenerator` 复刻 WebAudio 合成式 BGM/事件音。
- `updateMusic()` 与事件音逻辑与 JS 保持一致。

## 验收方式

- 逐段对照：数值表、逻辑流程、UI/画面布局、音频触发点。
- 命令行运行对比关键状态输出。
- 最终以 JS 版实际体验为基准。

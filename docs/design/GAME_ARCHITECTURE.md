# 幻时戏法（WebGL）系统架构蓝图 v1

## 1. 架构目标
- 面向浏览器单机（Three.js + Canvas HUD）的可持续迭代架构。
- 支持快速调参与内容扩展（新 Boss 模式、新道具、新关卡流程）。
- 将当前单文件 `game.js` 演进为“基础层 + 领域层 + 数据层 +表现层”。

## 2. 范式选择（混合）
基于 `game-architect` 建议采用混合范式：

- `DDD（领域驱动）`：用于高规则复杂度模块。
  - 演出流程状态机（watchType -> ... -> result）
  - Boss 双阶段规则、评分与连击规则、怀疑值规则
- `Data-Driven（数据驱动）`：用于高频可调内容。
  - 关卡参数、判定窗口、时长、收益/惩罚、音频模式参数
  - 道具配置与重现点配置
- `Process/Event（过程 + 事件）`：用于跨系统编排。
  - Update Loop / Event Bus / Telemetry 汇总与 UI 展示

## 3. 分层与模块
## 3.1 Foundation（基础层）
- `ModuleCenter`：模块生命周期（init/activate/deactivate/dispose）。
- `EventBus`：跨模块事件解耦。
- `Timer/Scheduler`：延迟与周期任务。
- `InputActionMap`：动作映射（已落地）。
- `TelemetryStore`：本地统计持久化（已落地）。
- `AudioBus`：主总线/子总线与 ducking（已落地）。

## 3.2 Domain（领域层）
- `RunSession`：单局状态聚合（score/applause/suspicion/combo 等）。
- `StageFlow`：流程状态机与阶段跳转。
- `BossDuel`：Boss Phase1/Phase2 规则。
- `ScoringService`：连击、倍率、结算分计算。
- `DifficultyService`：动态补时、判定窗口、惩罚修正。

## 3.3 Data（数据层）
- `configs/game-balance.json`：时长/窗口/速度/惩罚参数。
- `configs/props.json`：道具与重现点定义。
- `configs/audio-patterns.json`：音乐模式参数。
- `configs/stage-script.json`：流程脚本定义（可选，后续引入）。

## 3.4 Presentation（表现层）
- `WebGLRenderer`：Three.js 舞台、灯光、角色、粒子。
- `OverlayRenderer`：2D HUD 与交互引导。
- `UIController`：开始卡、结果卡、音量控制面板。

## 4. 时序与数据流
固定步循环（已落地）：

1. Input：读取动作状态（`actionDown/actionPressed`）
2. Update(60Hz)：`StageFlow -> Domain Rules -> Telemetry/Audios`
3. Render：`WebGLRenderer` 与 `OverlayRenderer`

事件流建议：

- `RUN_STARTED`
- `SCENE_CHANGED`
- `BOSS_PHASE_CHANGED`
- `COMBO_CHANGED`
- `TIMER_TIMEOUT`
- `RUN_ENDED`
- `TELEMETRY_SAVED`

## 5. 当前痛点与重构优先级
当前主要问题是 `game.js` 体量过大（6w+ 行级别复杂度感知），状态/渲染/音频/输入耦合在同一文件。

优先级按风险最小化执行：

1. 先拆“纯逻辑模块”
  - `scoring.js`
  - `difficulty.js`
  - `boss-duel.js`
2. 再拆“基础服务模块”
  - `event-bus.js`
  - `telemetry.js`
  - `input-actions.js`
3. 最后拆“渲染表现模块”
  - `renderer-webgl.js`
  - `renderer-overlay.js`

## 6. 性能与稳定性约束
- 预算目标：60 FPS，主线程单帧 16.67ms 内。
- 避免每帧新对象分配，粒子/临时对象维持池化。
- Boss/误导阶段判定逻辑保持固定步，禁止与渲染帧率耦合。
- Telemetry 仅在关键节点写入本地存储，避免频繁 IO。

## 7. 演进路线（3 次迭代）
## 迭代 A（结构拆分）
- 输出：模块目录与 import 关系跑通，行为不变。
- 验收：玩法一致、分数一致、Boss 关手感一致。

## 迭代 B（数据化）
- 输出：主要平衡参数迁移到 `configs/*.json`。
- 验收：不改代码可调 Boss2 窗口/速度/惩罚。

## 迭代 C（扩展能力）
- 输出：多 Boss 模板、剧情分支、可插拔关卡脚本。
- 验收：新增 Boss 行为不改核心领域逻辑。

## 8. 与当前版本对齐结论
- 当前版本已具备两项正确底座：
  - 固定步更新循环
  - 输入动作抽象层
- 下一步最佳投入不是继续堆功能，而是“先拆模块 + 参数外置”。


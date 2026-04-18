# drawParallax 后半段迁移 Implementation Plan

> **For agentic workers:** REQUIRED: Use superpowers:subagent-driven-development (if subagents available) or superpowers:executing-plans to implement this plan. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** 将 `drawParallax()` 后半段按原 JS 顺序与数值完整迁移到 Godot 渲染管线，并在窗口缩放下保持一致视觉。

**Architecture:** 在 `Renderer` 内继续使用 CanvasCompat 命令流，将后半段元素逐段转换为 draw 命令；渐变通过纹理与 UV 映射实现，缩放通过 transform push/pop 统一处理。

**Tech Stack:** Godot 4.6.1, GDScript, CanvasItem 绘制

---

## File Structure

- Modify: `scripts/core/Renderer.gd`
  - 追加 `drawParallax` 后半段逻辑
  - 增加默认 `CHAPTER_DEFS` 内置数据（若 state 未提供）
  - 增加曲线带状多边形与 UV 生成辅助函数
- Modify: `scripts/core/GradientFactory.gd`
  - 支持任意方向线性渐变与任意中心径向渐变
- Modify: `scripts/core/RenderCommands.gd`
  - `grad_poly` 支持 `uvs`
- Modify: `scripts/GameCanvas.gd`
  - 渐变多边形 UV 透传
  - transform push/pop 支持
- Create: `tests/parallax_tail_smoke.gd`
  - 运行后打印 PASS（验证无异常且命令数量增长）

---

## Chunk 1: 渐变与变换基础

### Task 1: 渐变纹理与变换支持

**Files:**
- Modify: `scripts/core/GradientFactory.gd`
- Modify: `scripts/core/RenderCommands.gd`
- Modify: `scripts/GameCanvas.gd`
- Test: `tests/parallax_tail_smoke.gd`

- [ ] **Step 1: 写测试（先失败）**

在 `tests/parallax_tail_smoke.gd` 里，实例化 Renderer + GameState，调用 `build_commands`，断言能找到 `grad_poly` 且无异常。

```gdscript
extends SceneTree

func _init():
  var renderer = load("res://scripts/core/Renderer.gd").new()
  var state = load("res://scripts/core/GameState.gd").new()
  state.init_from_config({}, {})
  state.chapter.index = 4
  state.animTime = 2.0
  state.camX = 120.0
  var cmds = renderer.build_commands(state)
  assert(cmds.size() > 0)
  print("PASS")
  quit()
```

- [ ] **Step 2: 运行测试确认失败**

Run: `D:/Tools/Godot/godot.exe --headless --path "D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移" --script res://tests/parallax_tail_smoke.gd`
Expected: FAIL（因为后半段尚未迁移 / grad_poly 不存在或渲染异常）

- [ ] **Step 3: 最小实现**

- 线性渐变支持任意 `p0/p1` 投影
- 径向渐变支持中心点与归一化半径
- `grad_poly` 传递 `uvs`
- `GameCanvas` 支持 `xform_push`/`xform_pop`

- [ ] **Step 4: 运行测试确认通过**

同上命令，Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add scripts/core/GradientFactory.gd scripts/core/RenderCommands.gd scripts/GameCanvas.gd tests/parallax_tail_smoke.gd
git commit -m "feat: add gradient mapping and transform support"
```

---

## Chunk 2: parallax 后半段迁移（上半部分）

### Task 2: 章节云层/山脊/地标/符号

**Files:**
- Modify: `scripts/core/Renderer.gd`
- Test: `tests/parallax_tail_smoke.gd`

- [ ] **Step 1: 写测试（先失败）**

在 smoke 测试中增加对 `ctx.global_alpha` 重置与命令数量的断言（例如命令数 > 200）。

- [ ] **Step 2: 运行测试确认失败**

Run: `D:/Tools/Godot/godot.exe --headless --path "D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移" --script res://tests/parallax_tail_smoke.gd`
Expected: FAIL

- [ ] **Step 3: 实现 drawParallax 后半段前 50%**

迁移范围：
- `chap >= 2` 椭圆云层
- 山脊剪影
- 章节地标（依赖 CHAPTER_DEFS）
- chap>=1 远景构筑轮廓
- chap>=4 电弧/翼线/斜线装饰
- chap>=2 斜线流光

- [ ] **Step 4: 运行测试确认通过**

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add scripts/core/Renderer.gd tests/parallax_tail_smoke.gd
git commit -m "feat: port parallax tail part 1"
```

---

## Chunk 3: parallax 后半段迁移（下半部分）

### Task 3: 霓虹/雾带/事件光束/活力覆盖

**Files:**
- Modify: `scripts/core/Renderer.gd`
- Test: `tests/parallax_tail_smoke.gd`

- [ ] **Step 1: 写测试（先失败）**

增加对 `randomEvent` 与 `stageVitality` 的覆盖验证（mock 状态，命令数应显著增加）。

- [ ] **Step 2: 运行测试确认失败**

Run: 同上
Expected: FAIL

- [ ] **Step 3: 实现 drawParallax 后半段剩余内容**

迁移范围：
- chap 分支结构（<=1/<=2/<=4/<=5/>=5）
- 地面光泽带（sheen）
- 近地雾带 + 三层雾带
- 随机事件光束
- 活力霓虹覆盖 + 活力 band
- chap>=3 扫描线

- [ ] **Step 4: 运行测试确认通过**

Expected: PASS

- [ ] **Step 5: Commit**

```bash
git add scripts/core/Renderer.gd tests/parallax_tail_smoke.gd
git commit -m "feat: complete parallax tail render"
```

---

## Chunk 4: 本地运行验证

### Task 4: 画面对齐验证

**Files:**
- Modify: `scripts/core/Renderer.gd`（若需小修）

- [ ] **Step 1: 启动 Godot**

Run: `D:/Tools/Godot/godot.exe --path "D:/Godot_游戏项目/幻时戏法/幻时戏法_迁移"`

- [ ] **Step 2: 观察天空/雾带/霓虹层次**

- [ ] **Step 3: 若出现明显偏差，回到 Task 2/3 调整并提交**

---

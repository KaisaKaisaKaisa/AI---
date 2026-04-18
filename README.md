# AI游戏作品-幻时戏法

《幻时戏法》项目整理仓库，包含两个主要交付物：

- `web/`：浏览器版游戏工程。
- `godot/`：Godot 迁移工程的自包含副本。

## 目录结构

- `web/`
  - `index.html`、`game.js`、`style.css`
  - `assets/` 资源
  - `configs/` 外部 JSON 配置
  - `vendor/three/` 本地 Three.js 依赖
  - `tools/`、`tests/` 辅助脚本
- `godot/`
  - Godot 迁移版本工程
- `docs/design/`
  - 原始设计、架构、美术文档
- `docs/migration/`
  - Godot 迁移与仓库整理计划
- `archive/`
  - 日志、临时脚本、压缩包、本地运行态归档
- `manifests/`
  - 整理前后清单快照

## 运行

### Web 版本

1. 进入 `web/` 目录。
2. 可直接打开 `index.html`，或使用本地静态服务器启动。
3. 如需导出配置到 Godot，运行：

```powershell
pwsh ./web/tests/extract_config_smoke.ps1
```

### Godot 版本

1. 用 Godot 打开 `godot/project.godot`。
2. 运行主场景或对应 smoke tests。

## 备注

- `archive/` 中内容主要用于追溯和本地恢复，不建议直接纳入主开发流程。
- `context7/` 等外部/嵌套仓库未并入本仓库，以保持主项目边界清晰。

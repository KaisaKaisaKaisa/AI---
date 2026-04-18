from __future__ import annotations

import os
import re
import shutil
from pathlib import Path


ROOT = Path(__file__).resolve().parents[2]
WEB_ROOT = ROOT / "web"
PROJECT = ROOT / "godot"
ASSETS_ROOT = PROJECT / "assets"


def copy_assets() -> None:
    src_cyber = WEB_ROOT / "assets" / "characters" / "cyber"
    dst_cyber = ASSETS_ROOT / "characters" / "cyber"
    dst_cyber.mkdir(parents=True, exist_ok=True)
    shutil.copytree(src_cyber, dst_cyber, dirs_exist_ok=True)

    src_previews = WEB_ROOT / "assets" / "kenney" / "modular-space-kit" / "Previews"
    dst_previews = ASSETS_ROOT / "kenney" / "modular-space-kit" / "Previews"
    dst_previews.mkdir(parents=True, exist_ok=True)
    shutil.copytree(src_previews, dst_previews, dirs_exist_ok=True)


def write_file(path: Path, content: str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(content, encoding="utf-8")


def update_enemy_scene() -> None:
    path = PROJECT / "scenes" / "Enemy.tscn"
    content = """[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scripts/Enemy.gd" id=1]
[ext_resource type="Texture2D" path="res://assets/characters/cyber/enemy/zombie_idle.png" id=2]

[sub_resource type="RectangleShape2D" id=1]
size = Vector2(42, 56)

[node name="Enemy" type="CharacterBody2D"]
script = ExtResource(1)
collision_layer = 1
collision_mask = 1

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource(2)
scale = Vector2(0.1, 0.1)
z_index = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource(1)
"""
    write_file(path, content)


def update_boss_scene() -> None:
    path = PROJECT / "scenes" / "Boss.tscn"
    content = """[gd_scene load_steps=3 format=3]

[ext_resource type="Script" path="res://scripts/Boss.gd" id=1]
[ext_resource type="Texture2D" path="res://assets/characters/cyber/boss/adventurer_idle.png" id=2]

[sub_resource type="RectangleShape2D" id=1]
size = Vector2(64, 80)

[node name="Boss" type="CharacterBody2D"]
script = ExtResource(1)
collision_layer = 1
collision_mask = 1

[node name="Sprite2D" type="Sprite2D" parent="."]
texture = ExtResource(2)
scale = Vector2(0.1, 0.1)
z_index = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="."]
shape = SubResource(1)
"""
    write_file(path, content)


def update_world_scene() -> None:
    path = PROJECT / "scenes" / "World.tscn"
    content = """[gd_scene load_steps=7 format=3]

[ext_resource type="Script" path="res://scripts/Player.gd" id=1]
[ext_resource type="Script" path="res://scripts/WorldDebugDraw.gd" id=2]
[ext_resource type="Texture2D" path="res://assets/characters/cyber/hero/soldier_idle.png" id=3]
[ext_resource type="Texture2D" path="res://assets/kenney/modular-space-kit/Previews/template-floor.png" id=4]

[sub_resource type="RectangleShape2D" id=1]
size = Vector2(42, 56)

[sub_resource type="RectangleShape2D" id=2]
size = Vector2(2600, 200)

[sub_resource type="RectangleShape2D" id=3]
size = Vector2(260, 16)

[node name="World" type="Node2D"]
script = ExtResource(2)

[node name="Ground" type="StaticBody2D" parent="."]
collision_layer = 1
collision_mask = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="Ground"]
position = Vector2(900, 700)
shape = SubResource(2)

[node name="GroundSprite" type="Sprite2D" parent="Ground"]
position = Vector2(900, 700)
texture = ExtResource(4)
region_enabled = true
region_rect = Rect2(0, 0, 2600, 200)
texture_repeat = 2
z_index = -1

[node name="Platform" type="StaticBody2D" parent="."]
collision_layer = 2
collision_mask = 2

[node name="CollisionShape2D" type="CollisionShape2D" parent="Platform"]
position = Vector2(650, 458)
shape = SubResource(3)
one_way_collision = true
one_way_collision_margin = 12.0

[node name="PlatformSprite" type="Sprite2D" parent="Platform"]
position = Vector2(650, 458)
texture = ExtResource(4)
region_enabled = true
region_rect = Rect2(0, 0, 260, 16)
texture_repeat = 2
z_index = -1

[node name="Player" type="CharacterBody2D" parent="."]
position = Vector2(160, 520)
script = ExtResource(1)
collision_layer = 1
collision_mask = 3

[node name="Sprite2D" type="Sprite2D" parent="Player"]
texture = ExtResource(3)
scale = Vector2(0.1, 0.1)
z_index = 1

[node name="CollisionShape2D" type="CollisionShape2D" parent="Player"]
shape = SubResource(1)

[node name="Camera2D" type="Camera2D" parent="."]
position = Vector2(160, 520)
current = true
smoothing_enabled = true
smoothing_speed = 6.0
"""
    write_file(path, content)


def guard_debug_draw(path: Path) -> None:
    raw = path.read_bytes()
    text = raw.decode("utf-8-sig", errors="replace")
    lines = text.splitlines()

    has_flag = any(re.match(r"\s*(?:@export\s+)?var\s+show_debug_rects\b", line) for line in lines)
    if not has_flag:
      insert_at = 0
      for idx, line in enumerate(lines):
          if line.lstrip().startswith("extends "):
              insert_at = idx + 1
              break
      lines = lines[:insert_at] + ["", "@export var show_debug_rects := false"] + lines[insert_at:]

    new_lines: list[str] = []
    for line in lines:
        if line.strip() == "queue_redraw()":
            prev = new_lines[-1].strip() if new_lines else ""
            if prev != "if show_debug_rects:":
                indent = line[: len(line) - len(line.lstrip())]
                new_lines.append(f"{indent}if show_debug_rects:")
                new_lines.append(f"{indent}  queue_redraw()")
            else:
                new_lines.append(line)
        else:
            new_lines.append(line)
    lines = new_lines

    final_lines: list[str] = []
    i = 0
    while i < len(lines):
        line = lines[i]
        final_lines.append(line)
        if re.match(r"\s*func _draw\(\)\s*->\s*void:\s*$", line):
            next_line = lines[i + 1] if i + 1 < len(lines) else ""
            if "if not show_debug_rects" not in next_line:
                indent = line[: len(line) - len(line.lstrip())] + "  "
                final_lines.append(f"{indent}if not show_debug_rects:")
                final_lines.append(f"{indent}  return")
        i += 1

    path.write_text("\n".join(final_lines) + "\n", encoding="utf-8")


def update_scripts() -> None:
    guard_debug_draw(PROJECT / "scripts" / "Player.gd")
    guard_debug_draw(PROJECT / "scripts" / "Enemy.gd")
    guard_debug_draw(PROJECT / "scripts" / "Boss.gd")
    guard_debug_draw(PROJECT / "scripts" / "WorldDebugDraw.gd")


def main() -> None:
    copy_assets()
    update_enemy_scene()
    update_boss_scene()
    update_world_scene()
    update_scripts()


if __name__ == "__main__":
    main()

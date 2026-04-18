from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "godot" / "scripts" / "Main.gd"


def normalize_lines(text: str) -> list[str]:
    lines = text.splitlines()
    return [line.replace("\t", "  ").rstrip() for line in lines]


def indent(line: str, level: int) -> str:
    return "  " * level + line.lstrip()


def rewrite(lines: list[str]) -> list[str]:
    out: list[str] = []
    mode = None

    for line in lines:
        stripped = line.lstrip()

        if stripped.startswith("func _process("):
            mode = "process"
            out.append(indent(stripped, 0))
            continue
        if stripped.startswith("func _apply_event_modifiers("):
            mode = "apply"
            out.append(indent(stripped, 0))
            continue
        if stripped.startswith("func _spawn_enemy("):
            mode = "other"
            out.append(indent(stripped, 0))
            continue

        if stripped.startswith("func "):
            mode = "other"
            out.append(indent(stripped, 0))
            continue

        if mode == "process":
            if stripped == "":
                out.append("")
                continue
            if stripped.startswith("if Input.is_action_just_pressed(\"pause\")"):
                out.append(indent(stripped, 1))
                continue
            if stripped.startswith("get_tree().paused"):
                out.append(indent(stripped, 2))
                continue
            if stripped.startswith("if get_tree().paused:"):
                out.append(indent(stripped, 2))
                continue
            if stripped == "else:":
                out.append(indent(stripped, 2))
                continue
            if stripped.startswith("_on_hint_requested("):
                out.append(indent(stripped, 3))
                continue
            if stripped.startswith("if Input.is_action_just_pressed(\"restart\")"):
                out.append(indent(stripped, 1))
                continue
            if stripped.startswith("if Input.is_action_just_pressed(\"reload_level\")"):
                out.append(indent(stripped, 1))
                continue
            if stripped in ("get_tree().paused = false", "get_tree().reload_current_scene()", "return"):
                out.append(indent(stripped, 2))
                continue
            if stripped.startswith("if player and camera:"):
                out.append(indent(stripped, 1))
                continue
            if stripped.startswith("var target:") or stripped.startswith("camera.global_position") or stripped.startswith("var progress:") or stripped.startswith("_update_hud("):
                out.append(indent(stripped, 2))
                continue
            if stripped.startswith("if chapters:") or stripped.startswith("if rooms:") or stripped.startswith("if contracts:") or stripped.startswith("if events:"):
                out.append(indent(stripped, 1))
                continue
            if stripped.startswith("chapters.update(") or stripped.startswith("rooms.update(") or stripped.startswith("contracts.update(") or stripped.startswith("events.update("):
                out.append(indent(stripped, 2))
                continue
            if stripped.startswith("boss_system.update(") or stripped.startswith("boss_system.handle_inputs(") or stripped.startswith("_apply_event_modifiers("):
                out.append(indent(stripped, 1))
                continue

            out.append(indent(stripped, 1))
            continue

        if mode == "apply":
            if stripped == "":
                out.append("")
                continue
            if stripped.startswith("if events.active:"):
                out.append(indent(stripped, 1))
                continue
            if stripped.startswith("if events.event_id == \"chaos\":") or stripped.startswith("elif events.event_id == \"blessing\":") or stripped.startswith("else:"):
                out.append(indent(stripped, 2))
                continue
            if stripped.startswith("combat.score_mul") or stripped.startswith("combat.suspicion_mul") or stripped.startswith("combat.applause_mul"):
                out.append(indent(stripped, 3))
                continue

            out.append(indent(stripped, 2))
            continue

        if mode == "other":
            if stripped == "":
                out.append("")
                continue
            if stripped.startswith("if "):
                out.append(indent(stripped, 1))
                continue
            if stripped.startswith("elif ") or stripped.startswith("else:"):
                out.append(indent(stripped, 1))
                continue
            out.append(indent(stripped, 1))
            continue

        out.append(line)

    final: list[str] = []
    for line in out:
        if line.lstrip().startswith("func "):
            final.append("func " + line.lstrip()[5:])
        else:
            final.append(line)

    return final


def main() -> None:
    text = SOURCE.read_text(encoding="utf-8", errors="replace")
    lines = normalize_lines(text)
    fixed = rewrite(lines)
    SOURCE.write_text("\n".join(fixed) + "\n", encoding="utf-8")


if __name__ == "__main__":
    main()

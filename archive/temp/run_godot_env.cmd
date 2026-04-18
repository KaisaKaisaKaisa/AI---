@echo off
set "APPDATA=C:\Users\Administrator\AppData\Roaming"
set "LOCALAPPDATA=C:\Users\Administrator\AppData\Local"
set "USERPROFILE=C:\Users\Administrator"
"D:\Tools\Godot\godot.exe" --headless --path "D:\Godot_游戏项目\幻时戏法\幻时戏法_迁移" --script "res://tests/userdir_probe.gd" --log-file "D:\My_codex\godot_userdir6.log"

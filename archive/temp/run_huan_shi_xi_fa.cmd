@echo off
setlocal
set "APPDATA=D:\My_codex\AppData\Roaming"
set "LOCALAPPDATA=D:\My_codex\AppData\Local"
if not exist "%APPDATA%" mkdir "%APPDATA%"
if not exist "%LOCALAPPDATA%" mkdir "%LOCALAPPDATA%"
"D:\Tools\Godot\godot.exe" --path "D:\My_codex\HSXF_Migrate"
endlocal

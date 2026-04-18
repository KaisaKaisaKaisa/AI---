$ErrorActionPreference = "Stop"

$tool = Join-Path $PSScriptRoot "..\\tools\\extract_config.js"
if (!(Test-Path $tool)) { throw "extract_config.js missing" }

node $tool

$out = Join-Path $PSScriptRoot "..\\..\\godot\\data\\game_config.json"
if (!(Test-Path $out)) { throw "game_config.json missing" }

"CONFIG_EXTRACT_SMOKE_PASS"

const fs = require("fs");
const path = require("path");

const WEB_ROOT = path.resolve(__dirname, "..");
const REPO_ROOT = path.resolve(WEB_ROOT, "..");
const GODOT_ROOT = path.resolve(REPO_ROOT, "godot");
const SRC_GAME = path.join(WEB_ROOT, "game.js");
const SRC_CONFIGS = path.join(WEB_ROOT, "configs-inline.js");
const OUT_DIR = path.join(GODOT_ROOT, "data");

function readText(p) {
  return fs.readFileSync(p, "utf8");
}

function ensureDir(p) {
  if (!fs.existsSync(p)) fs.mkdirSync(p, { recursive: true });
}

function extractObjectLiteral(src, marker) {
  const idx = src.indexOf(marker);
  if (idx < 0) throw new Error(`Marker not found: ${marker}`);
  const start = src.indexOf("{", idx);
  if (start < 0) throw new Error(`Object start not found: ${marker}`);
  let depth = 0;
  let inStr = false;
  let strQuote = "";
  let escape = false;
  for (let i = start; i < src.length; i++) {
    const ch = src[i];
    if (inStr) {
      if (escape) { escape = false; continue; }
      if (ch === "\\") { escape = true; continue; }
      if (ch === strQuote) { inStr = false; strQuote = ""; }
      continue;
    }
    if (ch === "\"" || ch === "'") { inStr = true; strQuote = ch; continue; }
    if (ch === "{") depth++;
    if (ch === "}") {
      depth--;
      if (depth === 0) {
        return src.slice(start, i + 1);
      }
    }
  }
  throw new Error(`Object literal not closed: ${marker}`);
}

function writeJson(name, objText) {
  const jsonText = objText
    .replace(/\bundefined\b/g, "null")
    .replace(/\bNaN\b/g, "null");
  const sandbox = {
    W: 1280,
    H: 720
  };
  const parsed = Function("sandbox", `"use strict"; const W = sandbox.W; const H = sandbox.H; return (${jsonText});`)(sandbox);
  fs.writeFileSync(path.join(OUT_DIR, name), JSON.stringify(parsed, null, 2), "utf8");
}

function main() {
  ensureDir(OUT_DIR);
  const gameSrc = readText(SRC_GAME);
  const cfgSrc = readText(SRC_CONFIGS);

  const gameConfigObj = extractObjectLiteral(gameSrc, "const GAME_CONFIG");
  const easyTuningObj = extractObjectLiteral(gameSrc, "const EASY_TUNING");
  const externalObj = extractObjectLiteral(cfgSrc, "window.__GAME_EXTERNAL_CONFIGS");

  writeJson("game_config.json", gameConfigObj);
  writeJson("easy_tuning.json", easyTuningObj);
  writeJson("external_configs.json", externalObj);
}

main();

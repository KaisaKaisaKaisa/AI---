(function initBossDuelModule(global) {
  "use strict";

  function createBossDuelService(state, config) {
    function bossCfg() { return (config && config.boss) || {}; }
    function phase1Cfg() { return bossCfg().phase1 || {}; }
    function phase2Cfg() { return bossCfg().phase2 || {}; }
    function modeWeightsCfg() { return bossCfg().modeWeights || {}; }
    function modeModifiersCfg() { return bossCfg().modeModifiers || {}; }

    function pickWeightedMode(weights, fallback) {
      if (!weights || typeof weights !== "object") return fallback || "steady";
      const keys = Object.keys(weights).filter((k) => typeof weights[k] === "number" && weights[k] > 0);
      if (!keys.length) return fallback || "steady";
      let total = 0;
      for (const k of keys) total += weights[k];
      if (total <= 0) return fallback || keys[0];
      let r = Math.random() * total;
      for (const k of keys) {
        r -= weights[k];
        if (r <= 0) return k;
      }
      return keys[keys.length - 1];
    }

    function modeMod(id) {
      const all = modeModifiersCfg();
      if (!id || !all || typeof all !== "object") return {};
      return all[id] || {};
    }

    function modeLabel(id) {
      const mod = modeMod(id);
      return mod.label || id || "steady";
    }

    function wrapAngle(a) {
      while (a > Math.PI) a -= Math.PI * 2;
      while (a < -Math.PI) a += Math.PI * 2;
      return a;
    }

    function initPhase2State(deps) {
      const p2 = phase2Cfg();
      state.boss2Sweep = 0.5;
      state.boss2Dir = 1;
      state.boss2Hits = 0;
      state.boss2Counters = 0;
      state.boss2CounterNeed = Math.max(1, Math.floor(p2.counterNeed != null ? p2.counterNeed : 2));
      state.boss2CoreWindowMax = Math.max(0.45, p2.coreWindowDuration != null ? p2.coreWindowDuration : 1.5);
      state.boss2CoreWindow = 0;
      state.boss2CoreCooldown = Math.max(0.25, p2.coreWindowCooldown != null ? p2.coreWindowCooldown : 1.2);
      state.boss2HazardAngle = 0;
      state.boss2HazardHalfWidth = deps.clamp((p2.hazardHalfWidthDeg != null ? p2.hazardHalfWidthDeg : 26) * Math.PI / 180, 0.16, 1.1);
    }

    function enter(deps) {
      const b = bossCfg();
      const w = modeWeightsCfg();
      state.bossCursor = 0.16;
      state.bossDir = 1;
      state.bossTarget = 0.5;
      state.bossHits = 0;
      state.bossNeed = b.phase1Need != null ? b.phase1Need : 3;
      state.bossPhase = 1;
      state.boss2Need = b.phase2Need != null ? b.phase2Need : 2;
      initPhase2State(deps);
      state.bossModePhase1 = pickWeightedMode(w.phase1, "steady");
      state.bossModePhase2 = pickWeightedMode(w.phase2, "steady");
      state.bossTrust = deps.clamp(state.bossTrust, 15, 100);
      deps.setTimer(b.phase1Timer != null ? b.phase1Timer : 24);
      deps.setHint(`Boss 一阶段(${modeLabel(state.bossModePhase1)})：在紫色命中区按 J，累计命中。`);
    }

    function update(dt, deps) {
      if (state.bossPhase === 1) {
        const b = bossCfg();
        const p1 = phase1Cfg();
        const m1 = modeMod(state.bossModePhase1);
        const targetOscSpeed = p1.targetOscSpeed != null ? p1.targetOscSpeed : 1.1;
        const targetOscAmp = p1.targetOscAmp != null ? p1.targetOscAmp : 0.09;
        const cursorBaseSpeed = p1.cursorBaseSpeed != null ? p1.cursorBaseSpeed : 0.5;
        const cursorDiffScale = p1.cursorDiffScale != null ? p1.cursorDiffScale : 0.14;
        const hitGap = p1.hitGap != null ? p1.hitGap : 0.2;
        const successTrustBase = p1.successTrustBase != null ? p1.successTrustBase : 18;
        const successTrustComboScale = p1.successTrustComboScale != null ? p1.successTrustComboScale : 2;
        const failTrustPenalty = p1.failTrustPenalty != null ? p1.failTrustPenalty : 4;
        const phase2TrustThreshold = p1.phase2TrustThreshold != null ? p1.phase2TrustThreshold : 80;
        const phase2TimerOnSuccess = b.phase2TimerOnSuccess != null ? b.phase2TimerOnSuccess : 18;
        const phase2TimerOnTimeout = b.phase2TimerOnTimeout != null ? b.phase2TimerOnTimeout : 16;
        const timeoutTrustThreshold = p1.timeoutTrustThreshold != null ? p1.timeoutTrustThreshold : 55;
        const cursorSpeedMul = m1.cursorSpeed != null ? m1.cursorSpeed : 1;
        const hitGapMul = m1.hitGap != null ? m1.hitGap : 1;
        const hitGapEff = deps.clamp(hitGap * hitGapMul, 0.06, 0.45);

        state.bossTarget = 0.5 + Math.sin(state.sceneTime * targetOscSpeed) * targetOscAmp;
        state.bossCursor += state.bossDir * (cursorBaseSpeed + state.watchDifficulty * cursorDiffScale) * cursorSpeedMul * dt;
        if (state.bossCursor >= 1) { state.bossCursor = 1; state.bossDir = -1; }
        if (state.bossCursor <= 0) { state.bossCursor = 0; state.bossDir = 1; }

        if (deps.consumePerform()) {
          const gap = Math.abs(state.bossCursor - state.bossTarget);
          if (gap < hitGapEff) {
            state.bossHits += 1;
            state.bossTrust = deps.clamp(state.bossTrust + successTrustBase + state.combo * successTrustComboScale, 0, 100);
            deps.success(7, 2, 32);
            deps.emitFx("boss", "boss", 20);
            deps.playSfx("boss");
          } else {
            state.bossTrust = deps.clamp(state.bossTrust - failTrustPenalty, 0, 100);
            deps.mistake(1, 4);
          }
        }

        if (state.bossHits >= state.bossNeed || state.bossTrust >= phase2TrustThreshold) {
          state.bossPhase = 2;
          initPhase2State(deps);
          deps.markReachedBoss2();
          deps.setTimer(phase2TimerOnSuccess);
          deps.success(8, 3, 34);
          deps.emitFx("boss", "boss", 26);
          deps.setHint(`Boss 二阶段(${modeLabel(state.bossModePhase2)})：站位避开危险扇区，等“核心窗口”亮起后按 J 反制。`);
          return;
        }

        if (deps.timedOut("boss_phase1")) {
          if (state.bossTrust < timeoutTrustThreshold) deps.mistake(2, 6);
          else deps.success(4, 2, 18);
          state.bossPhase = 2;
          initPhase2State(deps);
          deps.markReachedBoss2();
          deps.setTimer(phase2TimerOnTimeout);
          deps.setHint(`Boss 二阶段(${modeLabel(state.bossModePhase2)})：稳住走位，等待核心窗口并按 J 反制。`);
        }
        return;
      }

      const p2 = phase2Cfg();
      const m2 = modeMod(state.bossModePhase2);
      const sweepBaseSpeed = p2.sweepBaseSpeed != null ? p2.sweepBaseSpeed : 0.74;
      const sweepDiffScale = p2.sweepDiffScale != null ? p2.sweepDiffScale : 0.18;
      const dangerStart = p2.dangerStart != null ? p2.dangerStart : 0.52;
      const dangerSuspicionScale = p2.dangerSuspicionScale != null ? p2.dangerSuspicionScale : 2;
      const safeEdge = p2.safeEdge != null ? p2.safeEdge : 0.24;
      const successTrustBase = p2.successTrustBase != null ? p2.successTrustBase : 16;
      const successTrustComboScale = p2.successTrustComboScale != null ? p2.successTrustComboScale : 1.5;
      const failTrustPenalty = p2.failTrustPenalty != null ? p2.failTrustPenalty : 5;
      const revealTrustThreshold = p2.revealTrustThreshold != null ? p2.revealTrustThreshold : 92;
      const timeoutTrustThreshold = p2.timeoutTrustThreshold != null ? p2.timeoutTrustThreshold : 68;
      const sweepSpeedMul = m2.sweepSpeed != null ? m2.sweepSpeed : 1;
      const safeEdgeEff = deps.clamp(safeEdge * (m2.safeEdge != null ? m2.safeEdge : 1), 0.06, 0.45);
      const dangerStartEff = deps.clamp(dangerStart * (m2.dangerStart != null ? m2.dangerStart : 1), 0, 1);
      const hazardRotateSpeed = (p2.hazardRotateSpeed != null ? p2.hazardRotateSpeed : 0.7) * (m2.sweepSpeed != null ? m2.sweepSpeed : 1);
      const counterTrustBonus = p2.counterTrustBonus != null ? p2.counterTrustBonus : 5;
      const counterScoreBonus = p2.counterScoreBonus != null ? p2.counterScoreBonus : 12;
      const counterNeed = Math.max(1, Math.floor(state.boss2CounterNeed || 2));
      const safetyTime = Math.max(0, state.bossArenaSafetyTime || 0);
      const safetyMul = safetyTime > 0 ? 0.45 : 1;

      state.boss2Sweep += state.boss2Dir * (sweepBaseSpeed + state.watchDifficulty * sweepDiffScale) * sweepSpeedMul * dt;
      if (state.boss2Sweep >= 1) { state.boss2Sweep = 1; state.boss2Dir = -1; }
      if (state.boss2Sweep <= 0) { state.boss2Sweep = 0; state.boss2Dir = 1; }
      const centerDanger = 1 - Math.abs(state.boss2Sweep - 0.5) * 2;
      deps.adjustStats(0, Math.max(0, centerDanger - dangerStartEff) * dangerSuspicionScale * safetyMul * dt);
      state.boss2HazardAngle = wrapAngle(state.boss2HazardAngle + hazardRotateSpeed * dt);

      const bx = state.bossPos && Number.isFinite(state.bossPos.x) ? state.bossPos.x : 0;
      const bz = state.bossPos && Number.isFinite(state.bossPos.z) ? state.bossPos.z : 9;
      const px = Number.isFinite(state.player.x) ? state.player.x : 0;
      const pz = Number.isFinite(state.player.z) ? state.player.z : 0;
      const playerAngle = Math.atan2(px - bx, pz - bz);
      const arcGap = Math.abs(wrapAngle(playerAngle - state.boss2HazardAngle));
      const inHazardArcRaw = arcGap < (state.boss2HazardHalfWidth || (Math.PI * 0.2));
      const inHazardArc = inHazardArcRaw && safetyTime <= 0;
      if (inHazardArc) deps.adjustStats(0, (p2.hazardSuspicionPerSec != null ? p2.hazardSuspicionPerSec : 1.4) * dt);

      state.boss2CoreCooldown = Math.max(0, (state.boss2CoreCooldown || 0) - dt);
      if ((state.boss2CoreWindow || 0) <= 0 && state.boss2CoreCooldown <= 0) {
        state.boss2CoreWindow = state.boss2CoreWindowMax;
        state.boss2CoreCooldown = Math.max(0.5, (p2.coreWindowCooldown != null ? p2.coreWindowCooldown : 1.2) + Math.random() * 1.1);
        deps.setHint("Boss 核心暴露：窗口开启，立即按 J 反制。");
      }
      state.boss2CoreWindow = Math.max(0, (state.boss2CoreWindow || 0) - dt);

      if (deps.consumePerform()) {
        const safe = safetyTime > 0 || state.boss2Sweep < safeEdgeEff || state.boss2Sweep > (1 - safeEdgeEff);
        const inCounterWindow = (state.boss2CoreWindow || 0) > 0;
        if (safe && inCounterWindow && !inHazardArc) {
          deps.telemetryBoss2Shot(true);
          state.boss2Hits += 1;
          state.boss2Counters = Math.min(counterNeed + 2, (state.boss2Counters || 0) + 1);
          state.bossTrust = deps.clamp(state.bossTrust + successTrustBase + state.combo * successTrustComboScale, 0, 100);
          state.bossTrust = deps.clamp(state.bossTrust + counterTrustBonus, 0, 100);
          deps.success(8, 3, 40 + counterScoreBonus);
          deps.emitFx("boss", "boss", 24);
          deps.playSfx("boss");
          state.boss2CoreWindow = 0;
          deps.setHint(`反制成功 ${state.boss2Counters}/${counterNeed}，继续等待下一次核心窗口。`);
        } else {
          deps.telemetryBoss2Shot(false);
          state.bossTrust = deps.clamp(state.bossTrust - failTrustPenalty, 0, 100);
          deps.mistake(1, 5, true);
          if (safe && !inCounterWindow) deps.setHint("时机过早：需要在核心窗口亮起时反制。");
          else if (inHazardArc) deps.setHint("你处于危险扇区，先走位再反制。");
        }
      }

      if ((state.boss2Counters || 0) >= counterNeed || state.bossTrust >= revealTrustThreshold || state.boss2Hits >= state.boss2Need + 1) {
        deps.success(12, 5, 52);
        deps.emitFx("win", "boss", 30);
        deps.setScene("reveal");
        return;
      }

      if (deps.timedOut("boss_phase2")) {
        if (state.boss2Hits >= 1 || state.bossTrust >= timeoutTrustThreshold) deps.success(5, 2, 26);
        else deps.mistake(2, 6, true);
        deps.setScene("reveal");
      }
    }

    return { enter, update };
  }

  global.GameBossDuel = { createBossDuelService };
}(window));

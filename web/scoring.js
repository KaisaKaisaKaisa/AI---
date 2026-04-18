(function initScoringModule(global) {
  "use strict";

  function createScoringService(state, deps, config) {
    const clamp = deps.clamp;
    const adjustStats = deps.adjustStats;
    const playSfx = deps.playSfx;
    const emitFx = deps.emitFx;
    const setHint = deps.setHint;

    function addScore(base) {
      state.comboScore += Math.round(base * state.multiplier);
    }

    function scoringCfg() { return (config && config.scoring) || {}; }

    function addCombo() {
      const cfg = scoringCfg();
      const perCombo = cfg.multiplierPerCombo != null ? cfg.multiplierPerCombo : 0.12;
      const maxExtra = cfg.maxExtraMultiplier != null ? cfg.maxExtraMultiplier : 1.5;
      const pulse = cfg.comboPulse != null ? cfg.comboPulse : 0.8;
      const comboCueEvery = cfg.comboCueEvery != null ? cfg.comboCueEvery : 4;
      state.combo += 1;
      state.bestCombo = Math.max(state.bestCombo, state.combo);
      state.multiplier = 1 + Math.min(maxExtra, state.combo * perCombo);
      state.comboPulse = pulse;
      if (state.combo > 0 && state.combo % comboCueEvery === 0) playSfx("combo");
    }

    function breakCombo(allowSoftGuard) {
      const cfg = scoringCfg();
      const guardMinCombo = cfg.softGuardMinCombo != null ? cfg.softGuardMinCombo : 4;
      const keepRatio = cfg.softGuardKeepRatio != null ? cfg.softGuardKeepRatio : 0.55;
      const keepMinCombo = cfg.softGuardKeepMin != null ? cfg.softGuardKeepMin : 1;
      const keepPulse = cfg.softGuardPulse != null ? cfg.softGuardPulse : 0.45;
      const perCombo = cfg.multiplierPerCombo != null ? cfg.multiplierPerCombo : 0.12;
      const maxExtra = cfg.maxExtraMultiplier != null ? cfg.maxExtraMultiplier : 1.5;
      if (allowSoftGuard && !state.comboGuardUsed && state.combo >= guardMinCombo) {
        state.comboGuardUsed = true;
        state.combo = Math.max(keepMinCombo, Math.floor(state.combo * keepRatio));
        state.multiplier = 1 + Math.min(maxExtra, state.combo * perCombo);
        state.comboPulse = keepPulse;
        setHint("连击护符触发：本次失误仅部分保留连击。");
        return;
      }
      state.combo = 0;
      state.multiplier = 1;
    }

    function crowdReact(power) {
      const cfg = scoringCfg();
      const maxPulse = cfg.maxCrowdPulse != null ? cfg.maxCrowdPulse : 2.4;
      state.crowdPulse = clamp(state.crowdPulse + power, 0, maxPulse);
    }

    function success(applauseGain, suspicionDrop, score) {
      const cfg = scoringCfg();
      const comboBonus = cfg.comboBonusPerStreak != null ? cfg.comboBonusPerStreak : 0.3;
      const crowdGain = cfg.crowdGainOnSuccess != null ? cfg.crowdGainOnSuccess : 0.32;
      const fxBase = cfg.successFxBase != null ? cfg.successFxBase : 16;
      const fxComboScale = cfg.successFxComboScale != null ? cfg.successFxComboScale : 2;
      const fxComboCap = cfg.successFxComboCap != null ? cfg.successFxComboCap : 20;
      addCombo();
      adjustStats(applauseGain + Math.floor(state.combo * comboBonus), -Math.abs(suspicionDrop));
      addScore(score);
      crowdReact(crowdGain);
      emitFx("good", "player", fxBase + Math.min(fxComboCap, state.combo * fxComboScale));
      playSfx("good");
    }

    function mistake(applauseLoss, suspicionGain, allowSoftGuard) {
      const cfg = scoringCfg();
      const crowdGain = cfg.crowdGainOnMistake != null ? cfg.crowdGainOnMistake : 0.12;
      const fxCount = cfg.mistakeFxCount != null ? cfg.mistakeFxCount : 12;
      breakCombo(!!allowSoftGuard);
      adjustStats(-Math.abs(applauseLoss), Math.abs(suspicionGain));
      crowdReact(crowdGain);
      emitFx("bad", "player", fxCount);
      playSfx("bad");
    }

    function computeFinalScore() {
      const cfg = scoringCfg();
      const w = cfg.finalWeights || {};
      const comboWeight = w.comboScore != null ? w.comboScore : 1;
      const applauseWeight = w.applause != null ? w.applause : 8;
      const suspicionWeight = w.suspicion != null ? w.suspicion : 5;
      const bossTrustWeight = w.bossTrust != null ? w.bossTrust : 6;
      const successBonus = w.successBonus != null ? w.successBonus : 260;
      const failBonus = w.failBonus != null ? w.failBonus : 70;
      const bestComboWeight = w.bestCombo != null ? w.bestCombo : 16;
      return Math.round(
        state.comboScore * comboWeight
        + state.applause * applauseWeight
        - state.suspicion * suspicionWeight
        + state.bossTrust * bossTrustWeight
        + (state.result ? successBonus : failBonus)
        + state.bestCombo * bestComboWeight
      );
    }

    return {
      addScore,
      addCombo,
      breakCombo,
      crowdReact,
      success,
      mistake,
      computeFinalScore
    };
  }

  global.GameScoring = { createScoringService };
}(window));

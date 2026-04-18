(function initDifficultyModule(global) {
  "use strict";

  function createDifficultyService(state, deps, config) {
    const clamp = deps.clamp;
    function diffCfg() { return (config && config.difficulty) || {}; }

    function paceFactor() {
      const cfg = diffCfg();
      const lowApplause = cfg.lowApplauseThreshold != null ? cfg.lowApplauseThreshold : 35;
      const highApplause = cfg.highApplauseThreshold != null ? cfg.highApplauseThreshold : 80;
      const lowPace = cfg.lowApplausePace != null ? cfg.lowApplausePace : 1.45;
      const highPace = cfg.highApplausePace != null ? cfg.highApplausePace : 1.1;
      const midPace = cfg.midPace != null ? cfg.midPace : 1.25;
      if (state.applause < lowApplause) return lowPace;
      if (state.applause > highApplause) return highPace;
      return midPace;
    }

    function setTimer(seconds, dynamic) {
      state.timerLimit = seconds * paceFactor();
      state.timerLeft = state.timerLimit;
      state.dynamicPace = dynamic !== false;
    }

    function clearTimer() {
      state.timerLimit = null;
      state.timerLeft = null;
      state.dynamicPace = false;
    }

    function updateTimer(dt) {
      const cfg = diffCfg();
      const timerDrainScale = cfg.timerDrainScale != null ? cfg.timerDrainScale : 0.9;
      const lowApplause = cfg.lowApplauseThreshold != null ? cfg.lowApplauseThreshold : 35;
      const highApplause = cfg.highApplauseThreshold != null ? cfg.highApplauseThreshold : 85;
      const lowApplauseBonus = cfg.lowApplauseBonus != null ? cfg.lowApplauseBonus : 0.4;
      const highApplausePenalty = cfg.highApplausePenalty != null ? cfg.highApplausePenalty : 0.1;
      const highSuspicion = cfg.highSuspicionThreshold != null ? cfg.highSuspicionThreshold : 85;
      const highSuspicionBonus = cfg.highSuspicionBonus != null ? cfg.highSuspicionBonus : 0.16;
      const criticalSuspicion = cfg.criticalSuspicionThreshold != null ? cfg.criticalSuspicionThreshold : 100;
      const criticalSuspicionBonus = cfg.criticalSuspicionBonus != null ? cfg.criticalSuspicionBonus : 0.08;
      const maxExtendRatio = cfg.maxExtendRatio != null ? cfg.maxExtendRatio : 1.62;
      if (state.timerLeft == null) return false;
      state.timerLeft -= dt * timerDrainScale;
      if (state.dynamicPace) {
        if (state.applause < lowApplause) state.timerLeft += dt * lowApplauseBonus;
        if (state.applause > highApplause) state.timerLeft -= dt * highApplausePenalty;
        if (state.suspicion > highSuspicion) state.timerLeft += dt * highSuspicionBonus;
        if (state.suspicion > criticalSuspicion) state.timerLeft += dt * criticalSuspicionBonus;
        state.timerLeft = clamp(state.timerLeft, -999, state.timerLimit * maxExtendRatio);
      }
      return state.timerLeft <= 0;
    }

    return {
      paceFactor,
      setTimer,
      clearTimer,
      updateTimer
    };
  }

  global.GameDifficulty = { createDifficultyService };
}(window));

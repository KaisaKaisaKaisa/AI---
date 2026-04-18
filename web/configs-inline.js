window.__GAME_EXTERNAL_CONFIGS = {
  "balance": {
    "difficulty": {
      "lowApplauseThreshold": 35,
      "highApplauseThreshold": 80,
      "lowApplausePace": 1.45,
      "highApplausePace": 1.1,
      "midPace": 1.25,
      "timerDrainScale": 0.9,
      "lowApplauseBonus": 0.4,
      "highApplausePenalty": 0.1,
      "highSuspicionThreshold": 85,
      "highSuspicionBonus": 0.16,
      "criticalSuspicionThreshold": 100,
      "criticalSuspicionBonus": 0.08,
      "maxExtendRatio": 1.62
    },
    "scoring": {
      "multiplierPerCombo": 0.12,
      "maxExtraMultiplier": 1.5,
      "comboPulse": 0.8,
      "comboCueEvery": 4,
      "softGuardMinCombo": 4,
      "softGuardKeepRatio": 0.55,
      "softGuardKeepMin": 1,
      "softGuardPulse": 0.45,
      "maxCrowdPulse": 2.4,
      "comboBonusPerStreak": 0.3,
      "crowdGainOnSuccess": 0.32,
      "crowdGainOnMistake": 0.12,
      "successFxBase": 16,
      "successFxComboScale": 2,
      "successFxComboCap": 20,
      "mistakeFxCount": 12,
      "finalWeights": {
        "comboScore": 1,
        "applause": 8,
        "suspicion": 5,
        "bossTrust": 6,
        "successBonus": 260,
        "failBonus": 70,
        "bestCombo": 16
      }
    },
    "boss": {
      "phase1Need": 3,
      "phase2Need": 2,
      "phase1Timer": 24,
      "phase2TimerOnSuccess": 18,
      "phase2TimerOnTimeout": 16,
      "modeWeights": {
        "phase1": {
          "steady": 0.56,
          "aggressive": 0.29,
          "trick": 0.15
        },
        "phase2": {
          "steady": 0.45,
          "aggressive": 0.35,
          "trick": 0.2
        }
      },
      "modeModifiers": {
        "steady": {
          "label": "绋冲仴",
          "cursorSpeed": 1,
          "hitGap": 1,
          "sweepSpeed": 1,
          "safeEdge": 1,
          "dangerStart": 1
        },
        "aggressive": {
          "label": "鍘嬭揩",
          "cursorSpeed": 1.18,
          "hitGap": 0.9,
          "sweepSpeed": 1.15,
          "safeEdge": 0.88,
          "dangerStart": 0.96
        },
        "trick": {
          "label": "杩锋儜",
          "cursorSpeed": 0.92,
          "hitGap": 1.08,
          "sweepSpeed": 0.94,
          "safeEdge": 1.1,
          "dangerStart": 1.05
        }
      },
      "phase1": {
        "targetOscSpeed": 1.1,
        "targetOscAmp": 0.09,
        "cursorBaseSpeed": 0.5,
        "cursorDiffScale": 0.14,
        "hitGap": 0.2,
        "successTrustBase": 18,
        "successTrustComboScale": 2,
        "failTrustPenalty": 4,
        "phase2TrustThreshold": 80,
        "timeoutTrustThreshold": 55
      },
      "phase2": {
        "sweepBaseSpeed": 0.74,
        "sweepDiffScale": 0.18,
        "safeEdge": 0.24,
        "dangerStart": 0.52,
        "dangerSuspicionScale": 2,
        "successTrustBase": 16,
        "successTrustComboScale": 1.5,
        "failTrustPenalty": 5,
        "revealTrustThreshold": 92,
        "timeoutTrustThreshold": 68
      }
    },
    "stageTimers": {
      "showcase": 28,
      "forecast": 24,
      "padding1": 20,
      "padding2": 24,
      "misdirection": 30,
      "confirmation": 18,
      "reveal": 28
    },
    "watchTypes": [
      {
        "label": "机械表",
        "difficulty": 0.78,
        "reveal": "envelope"
      },
      {
        "label": "石英表",
        "difficulty": 0.84,
        "reveal": "hat"
      },
      {
        "label": "智能表",
        "difficulty": 0.9,
        "reveal": "flower"
      }
    ],
    "thresholds": {
      "suspicionFail": 118,
      "showcaseHold": 1.4
    },
    "forecast": {
      "baseSpeed": 0.55,
      "difficultyScale": 0.26,
      "hitMin": 0.35,
      "hitMax": 0.65
    },
    "padding1": {
      "memorizeTime": 2.5
    },
    "padding2": {
      "interactDistance": 1.5,
      "sealHold": 1.2,
      "toMisdirectionDelay": 0.6
    },
    "misdirection": {
      "swaySpeed": 1.2,
      "swayAmplitude": 0.12,
      "randomNoise": 0.02,
      "focusControlSpeed": 0.62,
      "suspicionScale": 6.8,
      "performGap": 0.22,
      "performGain": 58,
      "performApplauseGain": 0.5,
      "performPenalty": 2.6
    },
    "reveal": {
      "interactDistance": 1.6
    },
    "mapDesign": {
      "enabled": true,
      "webglDecor": true,
      "showLandmarks": true,
      "focusObjectiveOnly": false,
      "landmarkBobAmp": 0.12,
      "landmarkBobSpeed": 2.2,
      "objectivePulseSpeed": 3.2,
      "objectiveBoost": 0.9,
      "hudNavigator": true,
      "portalPads": true,
      "portalRange": 1.45,
      "portalCooldownSec": 0.9,
      "votingPads": true,
      "voteInteractRange": 1.35,
      "voteCooldownSec": 0.5,
      "defaultTheme": "classic",
      "themeLandmarks": true,
      "themeLandmarkFx": true,
      "themeLandmarkFxRate": 1,
      "themeLandmarkFxIntensity": 1,
      "mapCollision": true,
      "collisionPadding": 0.14,
      "collisionPasses": 4,
      "collisionAudienceTiers": true,
      "collisionBackstage": true,
      "collisionPedestals": true,
      "decorAisle": true,
      "decorAudienceTiers": true,
      "decorPedestals": true,
      "decorBackstageProps": true,
      "decorLightingRigs": true,
      "decorStalls": true,
      "decorGate": true
    },
    "cameraPreset": "balanced",
    "cameraPresets": {
      "steady": {
        "followDistance": 6.6,
        "followHeight": 3.45,
        "lookDistance": 1.4,
        "positionLerp": 4.4,
        "rotationLerp": 5.4,
        "fixedYawDeg": 0,
        "yawFollowMove": false,
        "yawFollowSpeed": 0.8,
        "yawDeadzoneDeg": 12
      },
      "stream": {
        "followDistance": 6.8,
        "followHeight": 3.5,
        "lookDistance": 1.35,
        "positionLerp": 3.6,
        "rotationLerp": 4.4,
        "fixedYawDeg": 0,
        "yawFollowMove": false,
        "yawFollowSpeed": 0.9,
        "yawDeadzoneDeg": 18,
        "firstPersonPositionLerp": 6.4,
        "firstPersonRotationLerp": 7.8,
        "kickScale": 0.18,
        "kickYawScale": 0.12
      },
      "balanced": {
        "followDistance": 6.4,
        "followHeight": 3.35,
        "lookDistance": 1.45,
        "positionLerp": 4.2,
        "rotationLerp": 4.8,
        "fixedYawDeg": 0,
        "yawFollowMove": false,
        "yawFollowSpeed": 1.1,
        "yawDeadzoneDeg": 14
      },
      "cinematic": {
        "followDistance": 7.2,
        "followHeight": 3.7,
        "lookDistance": 1.7,
        "positionLerp": 2.6,
        "rotationLerp": 3.2,
        "fixedYawDeg": 0,
        "yawFollowMove": true,
        "yawFollowSpeed": 1.1,
        "yawDeadzoneDeg": 20
      }
    },
    "camera": {
      "followDistance": 6.4,
      "followHeight": 3.35,
      "lookDistance": 1.45,
      "positionLerp": 4.2,
      "rotationLerp": 4.4,
      "fixedYawDeg": 0,
      "yawFollowMove": true,
      "yawFollowSpeed": 1.35,
      "yawDeadzoneDeg": 12,
      "firstPersonEyeHeight": 1.6,
      "firstPersonLookDistance": 2.6,
      "firstPersonPositionLerp": 7.8,
      "firstPersonRotationLerp": 9.8,
      "kickScale": 1,
      "kickYawScale": 1,
      "mouseSensitivity": 0.5,
      "mousePitchSensitivity": 0.46,
      "mouseInputClampPx": 24,
      "jumpFollow": 0.34,
      "lookJumpFollow": 0.52
    },
    "movement": {
      "accel": 16,
      "decel": 20,
      "turnLerp": 11.8,
      "sideTurnRateDegPerSec": 195,
      "sideTapBoost": 1.18,
      "sideTurnBoost": 1.12,
      "sideOnlyForwardThreshold": 0.32,
      "sideTurnForwardThreshold": 0.42,
      "runMultiplier": 1.33,
      "airControl": 0.56,
      "controlYawLerp": 9.8,
      "reverseBrake": 14
    },
    "performCharge": {
      "tier1": 0.28,
      "tier2": 0.88,
      "fullTime": 1.6,
      "decaySpeed": 3
    },
    "animationShader": {
      "enabled": true,
      "preset": "advanced_illustration",
      "toonSteps": 3,
      "rim": {
        "strength": 0.22,
        "power": 2.4,
        "color": "#9fc3ff"
      },
      "outline": {
        "width": 0.04,
        "color": "#171a24",
        "applyToCrowd": false,
        "applyToProps": true
      },
      "sketch": {
        "strength": 0,
        "scale": 8
      },
      "glow": {
        "strength": 0.03,
        "color": "#8fb8ff",
        "speed": 1.7,
        "materialBoost": 1.08
      },
      "autoLightLink": true,
      "lights": {
        "keyMul": 1.1,
        "fillMul": 1.02,
        "rimMul": 1.08,
        "bossBeamMul": 1,
        "keyColor": "#ffe6c6",
        "fillColor": "#9dd5ff",
        "rimColor": "#ffb7e1",
        "bossBeamColor": "#c39aff"
      }
    },
    "crowd": {
      "energyApplauseScale": 1,
      "energyPulseScale": 0.75,
      "energyMin": 0.12,
      "energyMax": 1.8,
      "bobSpeed": 2.5,
      "bobAmplitude": 0.04,
      "rotateSpeed": 1.7,
      "rotateAmplitude": 0.18,
      "armBase": -0.35,
      "armEnergyScale": 0.55,
      "armSwingSpeed": 2.2,
      "armSwingAmplitude": 0.15,
      "legSwingSpeed": 3.1,
      "legSwingAmplitude": 0.06,
      "accentPulseBase": 0.08,
      "accentPulseAmplitude": 0.05,
      "accentPulseSpeed": 3.4,
      "nearRevealDistance": 1.6,
      "rimBase": 0.58,
      "rimComboScale": 0.03,
      "rimMax": 2.3
    },
    "hotReload": {
      "enabled": true,
      "intervalSec": 7,
      "autoInMenu": false,
      "showHintOnAuto": true
    },
    "arcade": {
      "enabled": true,
      "maxTargets": 5,
      "spawnInterval": 2.6,
      "targetLifeSec": 13,
      "targetSpeed": 0.95,
      "hitRadius": 0.88,
      "scoreBase": 18,
      "xpPerHit": 22,
      "chainWindowSec": 2.8,
      "feverTrigger": 6,
      "feverDurationSec": 8,
      "feverScoreMul": 1.4,
      "feverApplauseMul": 1.25
    },
    "interference": {
      "enabled": true,
      "maxAgents": 4,
      "spawnInterval": 5.8,
      "speed": 1.8,
      "leakRadius": 1.5,
      "leakSuspicionPerSec": 2.2,
      "lifeSec": 15
    },
    "director": {
      "enabled": true,
      "baseCooldown": 11.5,
      "intensityScale": 1
    }
  },
  "props": {
    "defaultRevealSpot": "envelope",
    "revealProps": [
      {
        "id": "envelope",
        "label": "信封",
        "x": -5,
        "z": 10.2
      },
      {
        "id": "hat",
        "label": "礼帽",
        "x": 0,
        "z": 10.4
      },
      {
        "id": "flower",
        "label": "花瓶",
        "x": 5,
        "z": 10.2
      }
    ]
  },
  "audio": {
    "menu": [
      262,
      0,
      330,
      0,
      392,
      0,
      330,
      0
    ],
    "stage": [
      220,
      0,
      247,
      262,
      0,
      247,
      220,
      0
    ],
    "tension": [
      196,
      220,
      247,
      262,
      247,
      220,
      196,
      0
    ],
    "boss": [
      196,
      196,
      0,
      247,
      262,
      247,
      220,
      0
    ],
    "win": [
      392,
      494,
      587,
      784,
      0,
      587,
      494,
      392
    ],
    "lose": [
      247,
      220,
      196,
      175,
      165,
      175,
      196,
      0
    ]
  }
};

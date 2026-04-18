extends RefCounted

# Mirror of JS state in game.js. Use init_from_config() to populate values.

func init_from_config(game_config: Dictionary, easy_tuning: Dictionary) -> void:
  var ground_y = float(game_config.get("level", {}).get("groundY", 600))
  var world_w = float(game_config.get("level", {}).get("worldWidth", 13800))
  var player_hp = float(easy_tuning.get("playerHp", 10))

  mode = "intro"
  runCycle = 0
  completionBoost = false
  camX = 0
  camShake = 0
  hitStop = 0
  impactFlash = 0
  applause = 82
  suspicion = 8
  score = 0
  watchesFound = 0
  watchTotal = 0
  timeLeft = 210
  invuln = 0
  hint = ""
  hintLock = 0
  pause = false
  animTime = 0
  frameDt = 1.0 / 60.0
  ambientFxTimer = 0
  weatherFxTimer = 0
  playerOcclusionAlpha = 1
  coyote = 0
  jumpBuffer = 0
  cards = []
  particles = []
  slashFx = []
  weatherParticles = []
  platforms = []
  gates = []
  crosslinkNodes = []
  altars = []
  echoSigils = []
  fusionRitualNodes = []
  enemies = []
  watches = []
  boss = null
  crosslinkMode = 0
  spellIndex = 0
  spellLoadout = ["split", "pierce", "heavy"]
  combatStyle = "arcane"
  perks = {
    "swift": false,
    "rebound": false,
    "guard": false
  }
  challenge = {
    "started": false,
    "active": false,
    "timer": 0,
    "kills": 0
  }
  prime = {
    "active": false,
    "timer": 0,
    "cooldown": 0
  }
  zeroBurst = {
    "next": 16,
    "active": false,
    "timer": 0,
    "queuedShots": 0,
    "chain": 0
  }
  combo = {
    "count": 0,
    "timer": 0,
    "best": 0,
    "rank": "D"
  }
  directorDeck = []
  runMods = {
    "cardCdMul": 1,
    "cardSpeedMul": 1,
    "scoreMul": 1,
    "damageMul": 1,
    "gravityMul": 1,
    "jumpMul": 1,
    "shotSuspicion": 0,
    "primeCdMul": 1,
    "primeSlowMul": 1,
    "dashCdMul": 1,
    "spotlightSuspicionMul": 1,
    "soulGainMul": 1,
    "contractRewardMul": 1,
    "contractFailMul": 1,
    "zeroNextMul": 1,
    "cardPierceBonus": 0
  }
  build = {
    "arcaneEngine": false,
    "reaperWaltz": false,
    "ruinOverture": false,
    "frozenCrown": false,
    "silentApplause": false
  }
  cardShrines = []
  cardChoice = null
  spotlights = []
  inSpotlight = false
  spotlightTimer = 0
  overclock = {
    "meter": 0,
    "active": false,
    "timer": 0,
    "echoTimer": 0
  }
  reaperBurst = {
    "meter": 0,
    "cooldown": 0
  }
  rewind = {
    "charges": 1,
    "anchorX": 120,
    "cooldown": 0
  }
  contract = {
    "next": 12,
    "active": false,
    "type": "",
    "timer": 0,
    "target": 0,
    "progress": 0,
    "reward": 0
  }
  miniEvent = {
    "active": false,
    "id": "",
    "name": "",
    "type": "",
    "timer": 0,
    "progress": 0,
    "target": 0,
    "rewardScore": 0,
    "rewardTime": 0,
    "rewardApplause": 0,
    "color": "#b9d8ff",
    "next": 6,
    "pulse": 0
  }
  chapter = {
    "index": 0,
    "name": "序章",
    "titleTimer": 0,
    "autoCrosslink": 0,
    "crosslinkTimer": 0,
    "applauseDrainMul": 1,
    "spotlightMul": 1,
    "cueId": "",
    "cueTimer": 0,
    "cueNext": 6,
    "cuePulse": 0,
    "cueScoreStart": 0,
    "cueComboPeak": 0,
    "variantId": "",
    "variantName": "",
    "variantDesc": "",
    "variantColor": "#b9c8dd",
    "variantBannerTimer": 0,
    "variantEventTimer": 0,
    "variantEventPulse": 0,
    "variantEventLabel": "",
    "variantEventColor": "#b9c8dd",
    "directorId": "",
    "directorName": "",
    "directorDesc": "",
    "directorIcon": "zone",
    "directorColor": "#b9c8dd",
    "directorFactors": null,
    "directorStep": 0,
    "directorTimer": 0,
    "directorBaseTimer": 0,
    "directorNext": 0,
    "directorPulse": 0,
    "introFocusTimer": 0,
    "introFocusX": 0,
    "introFocusY": 0,
    "introLabel": "",
    "introSub": "",
    "introHints": [],
    "settlementTimer": 0,
    "settlementTitle": "",
    "settlementDesc": "",
    "settlementColor": "#d7e7ff",
    "assistId": "",
    "assistName": "",
    "assistIcon": "zone",
    "assistColor": "#b9c8dd",
    "assistCd": 0,
    "assistPulse": 0,
    "assistLabel": "",
    "beatStep": 0,
    "beatPulse": 0,
    "beatLabel": "",
    "beatColor": "#b9c8dd",
    "flowTimer": 0,
    "flowEnemyMul": 1,
    "flowHazardMul": 1,
    "flowBossMul": 1,
    "flowScoreMul": 1,
    "flowLabel": "",
    "flowColor": "#b9c8dd",
    "crossPulseTimer": 0,
    "crossPulseX": 0,
    "crossPulseColor": "#b9c8dd",
    "crossPulseTier": 0,
    "crossPulseLabel": ""
  }
  chapterVariantPicks = []
  chapterRooms = []
  randomEvent = {
    "active": false,
    "id": "",
    "timer": 0,
    "next": 14
  }
  tutorial = {
    "step": 0,
    "done": false,
    "jumpSeen": false,
    "castSeen": false,
    "timer": 0,
    "guideBoardTimer": 15,
    "guideBoardDismissed": false,
    "guideBoardPulse": 0
  }
  stageVitality = 22
  souls = 0
  soulWisps = []
  soulDoor = null
  elites = []
  stageHazards = []
  bossStage = {
    "phase": 0,
    "debrisCd": 0,
    "collapseCd": 0,
    "collapsedCount": 0,
    "phase3NovaCd": 0,
    "phase3BlinkCd": 0
  }
  setPieces = []
  chapterSetEvents = []
  chapterOathTrials = []
  chapterOathState = {
    "activeId": "",
    "chapterIndex": 0,
    "name": "",
    "desc": "",
    "color": "#bfe8ff",
    "type": "",
    "enemyMode": "",
    "bossMode": "",
    "progress": 0,
    "target": 0,
    "timer": 0,
    "total": 0,
    "pulse": 0,
    "warned": false
  }
  chapterDirective = {
    "active": false,
    "chapterIndex": 0,
    "title": "",
    "desc": "",
    "color": "#bfe8ff",
    "setTarget": 1,
    "setProgress": 0,
    "pulseTarget": 1,
    "pulseProgress": 0,
    "timer": 0,
    "total": 0,
    "rewarded": false,
    "pulse": 0
  }
  fusionCadence = {
    "chapterIndex": 0,
    "chain": 0,
    "best": 0,
    "timer": 0,
    "window": 4.8,
    "rewardStep": 0,
    "pulse": 0,
    "title": "融合连锁"
  }
  fusionEscort = {
    "chapterIndex": 0,
    "meter": 0,
    "active": false,
    "timer": 0,
    "tick": 0,
    "cooldown": 0,
    "cooldownMax": 0,
    "pulse": 0,
    "lastClearC": 0,
    "lastClearH": 0
  }
  safetyNet = {
    "cooldown": 0,
    "pulse": 0,
    "flash": 0,
    "lastClearC": 0,
    "lastClearH": 0
  }
  hitAssist = {
    "window": 0,
    "streak": 0,
    "pulse": 0,
    "hintCd": 0
  }
  fusionRelics = []
  fusionRelicSetBonusClaimed = false
  chapterPulseNodes = []
  chapterPulseRewardsClaimed = []
  chapterMilestones = []
  chapterMilestoneRewardsClaimed = []
  chapterMasteryRewardsClaimed = []
  chapterRouteTrials = []
  chapterRouteProgress = []
  chapterRouteRewardsClaimed = []
  chapterCompletionShown = []
  chapterCinematic = {
    "timer": 0,
    "total": 0,
    "title": "",
    "desc": "",
    "color": "#d7e7ff"
  }
  zoneRelays = []
  fusionRitualBlessing = {
    "active": false,
    "type": "",
    "color": "#cfe8ff",
    "timer": 0,
    "total": 0,
    "tick": 0,
    "strength": 1,
    "x": 0,
    "y": ground_y - 16,
    "chapterIndex": 0
  }
  chapterMechanics = {
    "chapterIndex": 0,
    "eventTimer": 0,
    "pulse": 0,
    "lightPulse": 0,
    "eventId": "",
    "eventLabel": "",
    "hintCd": 0,
    "waveSerial": 0,
    "enemySlow": 0,
    "spotAssist": 0,
    "switchWave": 0,
    "soulVeil": 0,
    "terrorWave": 0,
    "riftSurge": 0,
    "finaleGrace": 0,
    "encounterCd": 0,
    "encounterPulse": 0
  }
  chapterTerrain = {
    "chapterIndex": 0,
    "id": "",
    "name": "",
    "desc": "",
    "color": "#bfe8ff",
    "color2": "#d8ecff",
    "moveMul": 1,
    "gravityMul": 1,
    "pulse": 0,
    "lanePulse": 0,
    "laneActive": false,
    "laneCell": -999,
    "prevCell": -999,
    "lanePhase": 0,
    "tick": 0,
    "hintCd": 0
  }
  riftEvent = {
    "active": false,
    "next": 18,
    "timer": 0,
    "x": 0,
    "y": 0,
    "fireCd": 0
  }
  fusionRiftTrial = {
    "active": false,
    "next": 9.5,
    "timer": 0,
    "total": 0,
    "x": 0,
    "y": ground_y - 10,
    "baseX": 0,
    "radius": 150,
    "progress": 0,
    "target": 20,
    "chapterIndex": 0,
    "id": "",
    "name": "",
    "desc": "",
    "color": "#bfe8ff",
    "tick": 0,
    "pulse": 0,
    "hintCd": 0,
    "comboSeed": 0,
    "clearC": 0,
    "clearH": 0,
    "streak": 0
  }
  pilgrimProcession = {
    "active": false,
    "next": 12,
    "timer": 0,
    "total": 0,
    "x": 0,
    "y": ground_y - 8,
    "vx": 0,
    "progress": 0,
    "target": 20,
    "chapterIndex": 0,
    "id": "",
    "name": "",
    "desc": "",
    "color": "#c8e8ff",
    "radius": 120,
    "pulse": 0,
    "hintCd": 0,
    "tick": 0,
    "streak": 0,
    "escortTime": 0,
    "clearC": 0,
    "clearH": 0
  }
  doorSigilRush = {
    "active": false,
    "next": 14,
    "timer": 0,
    "total": 0,
    "chapterIndex": 0,
    "id": "",
    "name": "",
    "desc": "",
    "color": "#cfe8ff",
    "target": 3,
    "index": 0,
    "radius": 58,
    "pulse": 0,
    "hintCd": 0,
    "streak": 0,
    "sigils": [],
    "clearC": 0,
    "clearH": 0
  }
  graveDuel = {
    "active": false,
    "next": 16,
    "timer": 0,
    "total": 0,
    "chapterIndex": 0,
    "id": "",
    "name": "",
    "desc": "",
    "color": "#d7e8ff",
    "x": 0,
    "y": ground_y - 14,
    "radius": 124,
    "progress": 0,
    "target": 16,
    "pulse": 0,
    "hintCd": 0,
    "tick": 0,
    "streak": 0,
    "clearC": 0,
    "clearH": 0,
    "lastSlashGain": 0,
    "lastDashGain": 0
  }
  echoChamber = {
    "active": false,
    "next": 18,
    "timer": 0,
    "total": 0,
    "chapterIndex": 0,
    "id": "",
    "name": "",
    "desc": "",
    "color": "#d8ebff",
    "x": 0,
    "y": ground_y - 16,
    "radius": 132,
    "progress": 0,
    "target": 14,
    "pulse": 0,
    "hintCd": 0,
    "beatTimer": 0,
    "beatWindow": 0,
    "actionCd": 0,
    "phaseDir": 1,
    "misses": 0,
    "clearC": 0,
    "clearH": 0,
    "streak": 0
  }
  fusionEventChain = {
    "count": 0,
    "best": 0,
    "timer": 0,
    "pulse": 0,
    "lastName": "",
    "lastColor": "#cfe8ff"
  }
  chapterRemixCount = 0
  chapterRemixSeed = 0
  goal = { "x": world_w - 140, "y": ground_y - 220, "w": 18, "h": 220 }
  player = {
    "x": 120,
    "y": ground_y - 76,
    "w": 46,
    "h": 76,
    "vx": 0,
    "vy": 0,
    "facing": 1,
    "lastMoveFacing": 1,
    "onGround": false,
    "jumpCount": 0,
    "maxJumps": 2,
    "hp": player_hp,
    "inputAxis": 0,
    "cardCooldown": 0,
    "castPoseTimer": 0,
    "dashCd": 0,
    "dashTimer": 0,
    "slashCd": 0,
    "slashTimer": 0,
    "attackAnimTimer": 0,
    "attackPhase": 0,
    "hurtAnimTimer": 0,
    "hurtDir": 1,
    "animRunBlend": 0,
    "animCycle": 0,
    "landImpactTimer": 0,
    "dropThroughTimer": 0,
    "turboTimer": 0
  }

# Properties are created dynamically by init_from_config.
var mode
var runCycle
var completionBoost
var camX
var camShake
var hitStop
var impactFlash
var applause
var suspicion
var score
var watchesFound
var watchTotal
var timeLeft
var invuln
var hint
var hintLock
var pause
var animTime
var frameDt
var ambientFxTimer
var weatherFxTimer
var playerOcclusionAlpha
var coyote
var jumpBuffer
var cards
var particles
var slashFx
var weatherParticles
var platforms
var gates
var crosslinkNodes
var altars
var echoSigils
var fusionRitualNodes
var enemies
var watches
var boss
var crosslinkMode
var spellIndex
var spellLoadout
var combatStyle
var perks
var challenge
var prime
var zeroBurst
var combo
var directorDeck
var runMods
var build
var cardShrines
var cardChoice
var spotlights
var inSpotlight
var spotlightTimer
var overclock
var reaperBurst
var rewind
var contract
var miniEvent
var chapter
var chapterVariantPicks
var chapterRooms
var randomEvent
var tutorial
var stageVitality
var souls
var soulWisps
var soulDoor
var elites
var stageHazards
var bossStage
var setPieces
var chapterSetEvents
var chapterOathTrials
var chapterOathState
var chapterDirective
var fusionCadence
var fusionEscort
var safetyNet
var hitAssist
var fusionRelics
var fusionRelicSetBonusClaimed
var chapterPulseNodes
var chapterPulseRewardsClaimed
var chapterMilestones
var chapterMilestoneRewardsClaimed
var chapterMasteryRewardsClaimed
var chapterRouteTrials
var chapterRouteProgress
var chapterRouteRewardsClaimed
var chapterCompletionShown
var chapterCinematic
var zoneRelays
var fusionRitualBlessing
var chapterMechanics
var chapterTerrain
var riftEvent
var fusionRiftTrial
var pilgrimProcession
var doorSigilRush
var graveDuel
var echoChamber
var fusionEventChain
var chapterRemixCount
var chapterRemixSeed
var goal
var player

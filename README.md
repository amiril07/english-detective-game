# Tag Quest - The Detective's Interrogation (UI + Flame world)

Drop-in files for `my_detective_game`:

1. Copy `lib/`, `assets/` and `pubspec.yaml` (or merge the `flame` dependencies plus the asset/font folders).
2. `flutter pub get && flutter run` (landscape device/emulator).

Structure
- `lib/main.dart`  app shell + screen navigation (menu -> level select -> game)
- `lib/app/game_settings.dart`  in-memory music / SFX preferences
- `lib/app/level_progress.dart`  persistent per-level best stars + best score (`shared_preferences`)
- `lib/ui/screens/main_menu_screen.dart`  title screen with Play / Settings / Exit plaques
- `lib/ui/screens/level_select_screen.dart`  world-map level select with best-star sashes (all three levels playable, Level 3 tagged as the boss case)
- `lib/ui/screens/game_screen.dart`  hosts the Flame `GameWidget` + overlays for a chosen level
- `lib/game/detective_game.dart`  FlameGame, 1920x1080 fixed-resolution camera, state machine, HP/pressure/evidence, screen shake
- `lib/game/components/suspect_component.dart`  4 stances, pop / hit flash / tremble / slump
- `lib/game/overlays/hud_overlay.dart`  HP + Evidence bars, pressure meter + mood, Case button, menu button
- `lib/game/overlays/dialogue_and_choices_overlay.dart`  dialogue boxes, 2x2 choices, tactical pills
- `lib/ui/overlays/dialogue_box_overlay.dart`  crayon dialogue frame + portrait bounce + tap-to-skip
- `lib/ui/widgets/dynamic_typewriter_text.dart`  stance-driven typewriter (jitter, pauses, `*emphasis*`)
- `lib/audio/interrogation_audio_controller.dart`  looping main theme, speech blips, expression vocals, ducking, impact SFX, adaptive BGM
- `lib/audio/menu_music_controller.dart`  looping Pink Panther theme for the main menu + level select (stops while a case runs)
- `lib/game/overlays/cutscene_overlay.dart`  opening video played before the briefing
- `lib/game/overlays/case_intro_overlay.dart`  level briefing shown before the first question
- `lib/game/overlays/case_file_modal.dart`  Case File
- `lib/game/overlays/result_overlay.dart`  win / lose + Play Again / Menu
- `lib/game/data/case_01.dart`  built-in case "The Back-Alley Vault Job" (5 turns + branching)
- `lib/game/data/case_02.dart`  harder case "The Crooked Badge" (6 turns, new suspect + background + opening video)
- `lib/game/data/case_03.dart`  boss case "The Grand Reserve Job" (8 turns, composure decay, the old-friend twist, full Context & Evidence Reading metadata)
- `lib/game/models/evidence_models.dart`  evidence option + pick-result payloads
- `lib/game/data/evidence_deck.dart`  pure three-card builder (one match + two authored decoys)
- `lib/game/overlays/evidence_pick_view.dart`  claim banner, exhibit cards and the pick verdict panel
- `assets/images/main menu ui/`  main-menu parchment, Play / Settings / Exit plaques
- `assets/images/level ui/`  world-map level background + Level 1/2/3 plaques
- `assets/fonts/`  Special Elite (display) + Courier Prime (body)

Screens & navigation
- **Main menu** (`assets/images/main menu ui/`): **Play** opens the level select,
  **Settings** opens a music / SFX toggle panel, **Exit** confirms and closes the
  app (`SystemNavigator.pop`; on web it explains how to close the tab).
- **Level select** (`assets/images/level ui/`): all three levels launch the
  built-in cases; Level 3 is the boss case and wears a red **PLAY BOSS**
  plaque. The **Back** chip returns to the main menu. After clearing a case,
  its plaque gains a star sash showing the **best star rating** (up to 3) and
  the **best mastery score** reached, persisted across app restarts.
- **In game**: the HUD home button (and the result screen's **Menu** button)
  leave the interrogation and return to the main menu, disposing the current
  game so the next launch starts fresh.
- **Progress**: only closed cases are saved, and each level keeps the highest
  stars and highest score independently, so a replay can never lower a record.

Cases
- **Level 1 - The Back-Alley Vault Job** (5 turns, confession at 100): the
  masked thief from the opening heist cutscene, in the original office.
- **Level 2 - The Crooked Badge** (6 turns, confession at 160): a corrupt
  detective interrogated in the precinct office. It uses its own background
  (`assets/images/background/level 2.png`), its own five suspect expressions
  (`assets/images/characters/Detektif ...`), and its own opening video
  (`assets/video/Case02_Heist_Busted_no_voice.mp4`). It raises the difficulty
  with negative statements, `there is/are`, modals, `nobody`, and past
  continuous tag questions.
- **Level 3 - The Grand Reserve Job** (8 turns, confession at 240, **BOSS**):
  nine hundred gold bars vanish from the country's largest money vault, and the
  tunnel was dug by the detective's oldest friend, Marcus "Mack" Vale. Boss
  tuning: eight turns, a 240 confession gate, a laughing alternate after every
  slip, and **composure decay** - he shakes off 5 pressure at the start of
  every turn. It uses `assets/images/background/level 3.png` and the five
  `Detektif Noir ...` expressions.
- Each `CaseData` can override `backgroundAsset`, `cutsceneAsset`,
  `confessThreshold`, `pressureDecayPerTurn`, `boss`, `spriteAssets`, and
  `portraitAssets`; unset fields fall back to the shared Level 1 art and tuning.


Scoring: a correct tag no longer deals pressure directly. Off-Topic -5 /
Wrong -10 pressure (Wrong also -1 HP); the evidence pick that follows is what
presses him. Case-Optimal answers make that pick hit harder.

### Evidence picks

Every turn now ends with an evidence pick:

- After the reaction line the game deals **three exhibits**. Exactly one proves
  the active claim (the turn's `targetEvidence`); the other two are authored
  `evidenceDecoys`, so a wrong pick is always plausible.
- **Right pick:** +40 pressure, plus +10 when the preceding answer was
  Case-Optimal.
- **Perfect match:** an Optimal answer and an open Pressure Window add +25 more
  (75 total) and trigger the old Critical Break juice.
- **Wrong pick:** no pressure. On the boss case he also shakes off 10 pressure
  (composure).
- The HUD's evidence bar fills one segment per correct pick.

The card flourish (`assets/audio/sfx/Drawing Playing Cards Sound Effect.mp3`)
plays as a soft hover cue whenever the pointer lands on an exhibit - pressing a
card itself is silent. It runs on a dedicated player at low volume, restarts on
every fresh hover, and fades out inside its one-second cap so hovers never
stack or clip.

### Case flow and branching

- On first launch the level opens with its **opening cutscene** when it has
  one: Level 1 plays `assets/video/Thief_Heist_Busted_new_detective.mp4`,
  Level 2 plays `assets/video/Case02_Heist_Busted_no_voice.mp4`, and Level 3
  plays `assets/video/Case03_The_Grand_Reserve_Job_EPIC.mp4`, all with
  `video_player`, then the case briefing. Skip is always available, and a
  failed/unsupported video falls straight through to the briefing.
- Every level opens on a **case briefing** overlay (briefing + alibi only).
  Press **Start Interrogation** to begin; the briefing reappears on restart.
  Boss Level 3 adds a **TRAP WARNING** screen between the briefing and the
  first question.
- Level 1 has **5 questions**. The Case File during play still shows the
  briefing, alibi, tag rules and evidence - hints were removed.
- **Branching:** an Optimal or Partial answer keeps the main path. An
  Off-Topic or Wrong answer switches the next question to an alternate
  variant where the thief laughs at you - the laughing art becomes his main
  speaking sprite and dialogue portrait, not a corner sticker.
- Each case has its own confession threshold and length (Level 1: 100 / 5
  questions, Level 2: 160 / 6, Level 3 boss: 240 / 8). Lose only when HP hits
  0, or when the questions run out without a confession.
- Each of the four answers carries its own reaction line, coaching note and
  suspect expression.

### Boss case (Level 3)

- **Composure decay** - a boss case sets `pressureDecayPerTurn`; Level 3 uses
  **5**, so the suspect shakes off that much pressure at the start of every
  turn after the first. The HUD's animated bar shows the drop, and the Case
  File lists it under the tag rules.
- **Boss styling** - `CaseData.boss` turns the level plaque into a red
  **PLAY BOSS** tag, adds a **BOSS CASE** chip to the briefing and labels the
  HUD meter **BOSS PRESSURE**.
- **Boss tuning** - 8 questions, confession at **240**, and a laughing
  alternate after every slip. A flawless 8/8 run scores 285 after decay, so
  the player needs at least six Case-Optimal answers (or Intimidate value) to
  break him.

### Context & Evidence Reading (Level 3)

The boss case does not score grammar alone. Every option is judged on two axes:

- **Grammar** (`TagGrade`) still decides the raw pressure tier.
- **Case context** (`TagEvaluationStatus`) decides whether the tag actually
  attacks the claim under interrogation:

| Status | Meaning | Pressure tier |
| --- | --- | --- |
| `caseOptimal` | Correct grammar, on the active claim, backed by the evidence | Optimal (+40) |
| `grammarValidOnly` | Grammar is fine, but it chases a red herring / only echoes the claim | Partial (+20) |
| `trickyTrapFail` | Fell for a tricky grammar pattern in that sentence | Off-Topic (-5) |
| `polarityOrAuxErr` | Wrong polarity, auxiliary, tense or tag pronoun | Wrong (-10) |

How the case teaches it:

- Each turn declares an **ACTIVE TARGET**: `targetType` (time alibi, location
  alibi, access denial, evidence contradiction, logical contradiction, motive),
  the one-sentence `targetClaim`, the backing `targetEvidence`, and a
  `contextNote`.
- The choice screen keeps the prompt and answers clean: the claim hint is not
  shown above the question, so the player must read the Case File.
- Before the first boss question, a **TRAP WARNING** screen explains the bait
  tags and the claim/evidence rule.
- The Case File gains an **ACTIVE TARGET** block and highlights the backing
  evidence card with an **ACTIVE** stamp.
- After answering, the reaction chip shows the context verdict, a one-line
  `contextReason`, and the grammar trap family.

All five `TrickyPatternType` families are used in the boss case:
`standardAux`, `negativeAdverb` ("hardly"), `imperativeRequest`
("Put the report down..., will you?"), `indefiniteSubject`
("someone/nobody" -> they), and `haveMainVsAux`
("You still **have** a master key, don't you?" vs "You **have** seen...").

Levels 1-2 omit the context metadata and keep their original grammar-only
scoring: an untagged option derives its status from its `TagGrade`.

### High-skill combat

- **Pressure Window** - opens once suspect pressure reaches 65% of the
  confession threshold. The suspect sprite gives a subtle shimmer/tremble tell
  while it is open.
- **Critical Break** - Intimidate + Case-Optimal while the window is open:
  2.5x pressure, `+300` mastery, and a stance advance
  (Hesitant -> Panicked -> Confessed). Runs the full impact juice: 60 ms
  hitstop, ~300 ms camera shake, sting SFX, screen flash and a scale pop.
- **Counter-Punish** - Intimidate + Wrong/Off-Topic: double HP loss, an
  error/scoff sting and a shaking HP bar; the suspect regains composure.
- The thief's laughing expression (`SuspectStance.laughing`) is used as his
  main sprite and portrait during the alternate question that follows a
  Wrong/Off-Topic answer.

### Dynamic audio, voice and typewriter juice

The dialogue box types each line with a cadence that follows the suspect's
stance (`TypewriterCadence`):

| Stance | Type speed | Punctuation | Shake |
| --- | --- | --- | --- |
| skeptical (Calm/Smug/Laughing) | 42 ms | - | none |
| nervous (Hesitant) | 35 ms | 180 ms | 0.8 px on `*emphasis*` words |
| panicked | 22 ms | short breath | 1.5 px on text + frame |
| sad (Confessed) | 65 ms | 320 ms sentence end | none |

- Tapping while a line is typing skips to the end (and stops the voice); it can
  never select an answer by accident. Tap again to advance.
- `InterrogationAudioController` fires speech blips every 2-3 letters with
  speaker/stance playback rates (detective 0.95, skeptical 0.90, nervous
  1.02 +/- 0.04, panicked 1.15 +/- 0.06, sad 0.80). Expression vocals and
  recorded voice lines duck the blips and the tension bed automatically.
- The portrait and the stage sprite micro-bob on every typed letter.
- A looping main theme (`assets/audio/backsound/background_music.mp4`) plays
  under the whole interrogation and dips gently under dialogue lines.
- Past 65% pressure, a heartbeat + tension loop fade in and speed up as the
  suspect panics (and fade back out if pressure drops).
- Placeholder audio lives in `assets/audio/`; replace those WAVs with your own
  recordings and the game picks them up by path. `dart run
  tool/generate_audio.dart` regenerates the placeholders.

### Mastery rating

The end-of-case screen shows a Mastery Score (0-1000) and Rank S/A/B/C,
scored from Case-Optimal accuracy (400), remaining HP (200), evidence accuracy
(100), perfect matches (300 each, capped at 1000) and a no-wrong-pick bonus
(50, minus 25 per wrong pick). Badges: **Sharp Eye**, **Bluff Breaker**,
**Perfect Case**, **Iron Nerve**, and **Evidence Reader** - win the boss case
without a single context miss (both `grammarValidOnly` and `trickyTrapFail`
count as misses).

## Suspect behaviour

The suspect's pressure, mood and stance are authored per turn in
`lib/game/data/case_01.dart` and driven directly by the interrogation logic -
there is no AI service, model, API key or network dependency; the game stays
fully offline. The old bluff-prediction layer and Read Suspect skill were
removed in favour of the transparent pressure system.

Each turn has an authored mood (Calm, Smug, Laughing, Nervous, Angry, Scared,
Desperate). It drives the HUD mood label and the sprite stance, and shifts after
each answer based on the tag grade and the pressure the suspect is under.

Gameplay effects:
- Intimidate + Case-Optimal inside the Pressure Window is a Critical Break:
  2.5x pressure, an immediate stance advance and the full impact juice.
- Intimidate + Wrong/Off-Topic is a Counter-Punish: double HP loss, an error /
  scoff sting and a shaking HP bar while the suspect recovers composure.

## Python system

The Python/ONNX pipeline was removed. For suggested Python roles that fit this
game (content validation, analytics, optional pronunciation service), see
`docs/sistem-python.md`.

## Suspect voice (expression SFX)

There is no text-to-speech engine and no AI voice. Each spoken line opens with a
short, non-verbal vocal SFX chosen from the speaker's current expression, and
the pitched typewriter blips carry the rest of the line underneath it.

- `InterrogationAudioController.expressionSfx` maps the speaker + stance to a
  sample: detective `voice_detective.wav`; calm `voice_calm.wav`, laughing
  `voice_laugh.wav`, hesitant `voice_nervous.wav`, panicked `voice_panicked.wav`,
  confessed `voice_sad.wav`.
- `DetectiveGame.beginSpokenLine` triggers the expression vocal when the
  dialogue box appears and ducks the blips for the length of the sample.
  Skipping, advancing, restarting or leaving the game stops the line.
- `InterrogationAudioController.playLineWithJuice` still accepts an optional
  `voiceAssetOrUrl`, so a real recorded line can override the expression SFX
  without touching the UI.

Missing audio assets simply stay silent; the dialogue still works. Replace the
`assets/audio/sfx/voice_*.wav` files with your own recordings to change a
character's expression sound.

## Background music

Two separate loops:

- **Main menu + level select** - `MenuMusicController` loops
  `assets/audio/backsound/Detective Theme Song  Pink Panther Theme.mp3`
  (note the two spaces) across both shell screens. It starts on launch, retries
  on the first pointer-down if the browser blocked autoplay, follows the
  Settings music toggle, and stops when a case starts. On returning to the menu
  it starts again from the top.
- **Interrogation** - the case runs over
  `assets/audio/backsound/background_music.mp4`, looped for the whole level.
  Swap either file (keep the name) to change the mood. Keep the folder in
  `pubspec.yaml` under `assets:`.
- `InterrogationAudioController.startMusic()` is called when the player taps
  **Start Interrogation** (a user gesture, so the browser's autoplay policy is
  satisfied) and safely re-uses the same player if it is already playing.
- The theme sits at `musicVolume` (0.32) and dips to 55% while a dialogue line
  or expression vocal is playing, then returns. The adaptive tension bed and
  heartbeat still layer on top past 65% pressure.
- `stopMusic()` silences it; `dispose()` stops and releases the player when the
  game is torn down.

Asset notes
- `frame_dialogue.png` = your wood panel mirrored (portrait slot on the left).
- `frame_choice.png` / `frame_strip.png` = same panel rebuilt as a slot-less frame at button/strip proportions.
- `portrait_detective.png` was cropped from your reference screenshot (low-res); swap in a proper avatar when you have one.
- Fonts: `SpecialElite-Regular.ttf` (Apache 2.0) for display text and
  `CourierPrime-*.ttf` (SIL OFL) for body text. Licenses are in
  `assets/fonts/`.

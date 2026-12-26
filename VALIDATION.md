# Sunken Reach v30.0.0 validation

**All 24 suites passed with 14,195 assertions.** Godot 4.7.2.stable.official.ed1daf0bf
ran the checks with isolated XDG profiles.
The [aggregate report](docs/qa/v30/test_results.json) and [individual logs](docs/qa/v30)
record each exit code and assertion count. The [illustrated guide](previews/v30/sunken_reach.png)
shows the new party, their skills, and the six routes with their bosses.

## Campaign, combat and saves

- The [Sunken Reach checks](docs/qa/v30/sunken_reach_v30_check.log) exercise
  touch navigation, both skill details for each hero, party swaps, MP costs,
  cooldowns, release timing, projectile impact, response charges, pause, upgrades,
  mixed parties, revival, and all six stages. Each objective fits the combat header.
- A schema 4 save from the v27.2/v29 layout keeps 20 hero ranks, 40 skill
  ranks, 30 stage results, a reordered party, wallet and options including muted
  skill sounds. The new slots start at zero. The earlier
  [compatibility suite](docs/qa/v30/v27_compatibility_check.log) also covers
  v26 and the two published winter migrations.
- Camp practice clears Wrecklight Shore with the four base heroes on Auto.
  The run took 171.5 simulated seconds and ended with 5,173 HP.
  Leaving practice preserves the save file byte for byte, including the player's
  selected party, currency and stage results.
- The campaign fixture uses the four seafarers with 12 hero upgrades each and
  rank 2 skills. It checks sequential unlocks, full encounters, boss specials,
  stage rewards, duplicate result handling and persistence. The independent
  [campaign regression](docs/qa/v30/campaign_reactions_v24_check.log) uses an
  earlier party to play through all 36 chapters.
- [Roster checks](docs/qa/v30/heroes_menu_check.log) cover all 24 cards, role
  filters, name and level sorting, training costs, caps, party edits and reloads.
  Earlier reaction, animation, boss, wolf, travel and regional checks remain in
  the full run.

## Music and effects

The [audio suite](docs/qa/v30/audio_v30_check.log) checks four loops, two
single-play endings, the seven general effects and all eight seafaring samples.
It reads stereo frames from Godot's Master bus with the Dummy audio driver.
It verifies audible output across a loop boundary, silence on pause and mute,
normal pitch at ×2, saved preferences, boss and result transitions, and one
alert per actionable threat. A stress test plays all eight spatial cues with
boss music and general effects to check the final limiter.

The Sunken Reach suite checks that actual casts and responses send one cue
each and remain silent during windup and pause. The earlier skill showcase
passed 3,125 assertions. The [Options screen](previews/v30/audio_options.png)
was inspected in a native 864 × 1536 Compatibility render. The four edited
music loops were also decoded and auditioned across their joins.

## Presentation and art

[Desktop captures](previews/v30/capture_results.json) cover 24 native 864 × 1536
PNGs, including the guide, Camp, Campaign, Heroes, the party picker, six first
encounters, the final boss, pause, reduced motion and six scenery scroll checks.
The capture tool checks that drawing preserves the simulation and that panorama
previews stay inside their gutters. The renderer was OpenGL Compatibility on
Mesa llvmpipe. The virtual display reported unsupported VSync control.

The [actor display check](docs/qa/v30/display_actor_check.json) passed 1,282
assertions. It compared actual Godot renders of every pose with an empty
background. All 1,022 poses rendered, comprising 54 existing actors with 18
poses each and ten new actors with five each. The seafarers' impact tips use
separate atlas rectangles to avoid picking up adjacent fallen poses.

The asset builder and 21 Python tests passed. The catalog contains 64 actors,
48 skill icons, 24 portraits and 60 environment layers. The [v29 audit](docs/qa/v30/v29_preservation.json)
verified the original mappings and 392 tracked source and runtime images against
`944c7b9`. The [skill comparison](docs/qa/v30/skill_roster.log) checks the 40
earlier skills across four modes and 8,640 simulation ticks. The eight sea
skills use the shared battle and response effects. Their gameplay checks are
in the Sunken Reach suite.

## Reproduction

Import the project in Godot 4.7.2 before running the command-line checks.

```sh
python3 tools/build_assets.py --check
python3 -m unittest discover -s tools -p 'test_build_assets.py'
python3 tools/run_checks.py --godot /absolute/path/to/godot --output docs/qa/v30
python3 tools/skill_showcase/roster.py --check --godot /absolute/path/to/godot
godot --headless --audio-driver Dummy --script res://tools/skill_showcase/check.gd
```

Run the following checks with a graphical display. The temporary profile keeps
the desktop captures isolated from normal saves.

```sh
profile="$(mktemp -d)"
export XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache"
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 864x1536 --script res://tools/capture_sunken_reach_v30.gd
godot --path . --rendering-method gl_compatibility --audio-driver Dummy --resolution 864x1536 --script res://tools/display_actor_check.gd -- --output="$profile/actors"
```

Testing covered desktop simulation, the engine's stereo mix and software
rendering. Mobile and Web exports, device performance, endurance and physical
speaker playback remain untested.
No gameplay recording or export was produced. The [v27.2 report](docs/art/history/validation_v27_2.md)
is preserved with the earlier QA history.

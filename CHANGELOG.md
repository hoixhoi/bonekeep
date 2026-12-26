# v30.0.0 — Sunken Reach

- Added chapters 31–36, from Wrecklight Shore to The Abyssal Throne. Each chapter has its own scenery, encounters, boss fight and rewards.
- Added Corsair, Tidecaller, Pearlkeeper and Harpooner with eight skills. Their right responses provide timed dodge, interruption, recovery/revival and guard. Frostfall retains its two MP/cooldown skills per hero.
- Added five ordinary sea monsters and Thalassar, the Abyss Sovereign, new sprite atlases, portraits, skill icons, six panoramas and matching road crops. Preserved earlier artwork and recorded new source hashes.
- Integrated v29 history and retained its repaired animation atlases, chibi presentation, roster menus and filters, portrait framing, reaction HUD, and cinematic effects/spatial sound for the existing forty skills.
- Expanded the campaign to 36 stages, 24 heroes and 48 skill slots. Existing IDs, schema 4, save directory, wallet, upgrades, selected party and preferences—including Skill sounds—remain intact. New slots start at zero.
- Added a reward-free Sunken Reach camp practice run with the fixed base party, while retaining Frostfall practice and the Stage 1 trial.
- Added original music for Camp, the road, Sunken Reach and boss fights, plus victory and defeat cues. Added menu and battle effects, a timed response alert and spatial audio for all eight sea skills. Music, general effects and skill sounds have independent saved controls.
- Added isolated-save coverage and desktop capture tools for the expansion. See `VALIDATION.md` and `docs/qa/v30` for executed checks and limitations.

# v27.2.0 — restore v26 continuity

- Integrated the complete v26 history, retaining Boss effects, wolf fire/awakening, campaign reactions, Inferno Bastion and Sky Ruins.
- Appended Frostfall as stages 25–30, with Frostfall Keep at chapter 28 and winter heroes at IDs 16–19. Existing v26 hero, skill and stage IDs remain intact; totals are thirty stages, twenty heroes and forty skill slots.
- Added explicit migration for published 27.0.0/27.1.0 schema-4 saves, while preserving v26 save entries and padding new winter slots. Wallet, preferences and the save directory remain unchanged.
- Combined campaign/training navigation and party selection across all five regions. Retained both winter MP skills alongside existing heroes' charge-based right responses.
- Retained the refined sixteen-pose winter art, motion, menu sizing and layered snow scenery. Corrected evidence uses docs/qa/v27_corrected and previews/v27_corrected; see VALIDATION.md for actual results.

- Validation: all 21 suites pass 5,368 assertions; 32 desktop PNGs pass draw/save checks. Inferno/Sky journey outcomes match the final v26 logs exactly.

# v27.1.0 — Frostfall animation and scenery refinement

- Expanded all ten winter actors from five to sixteen authored poses, with distinct walks, attack/cast phases, hurt, fall, defeat and victory. Existing portraits, skill icons and original artwork are retained.
- Added foot-anchored breathing, walking weight, floating creature motion, attack anticipation/recovery and a Sky Vault arc. These are render-only transforms; combat positions, release timing, damage and saves retain their existing behavior.
- Replaced the six winter panorama crops with individual high-resolution scenes, a dedicated snow road and transparent foreground. Aspect-preserving layers, bounded landmark parallax and two depths of snowfall improve scene depth.
- Corrected menu hero sizing using reviewed visible bounds, keeping animation gutters from shrinking camp, training and party previews.
- Reduce Motion disables decorative body transforms and freezes snow. All fourteen suites pass 3,159 assertions, with 224 targeted follow-up assertions and thirty desktop PNGs. Original v27 QA history is retained; see `VALIDATION.md` for scope.

# v27.0.0 — Frostfall expansion

- Added chapters 13–18, including chapter 16 Frostfall Keep, explicit encounter waves, six boss encounters, rewards and sequential unlocks.
- Added Dragoon, Rune Witch, Bard and Trapper with eight functional skills, upgrades, Auto support, revival, frost control and a scaling party attack buff.
- Added original winter sprite atlases, portraits, skill icons, six panoramas and scrolling snow scenery; retained every original artwork file unchanged.
- Expanded hero training and party selection to twelve heroes and campaign navigation to three chapters. Camp now offers a reward-free Frostfall practice run and the existing Stage 1 trial.
- Preserved save schema, wallet, old upgrades, party and preferences while extending hero/skill/stage arrays. Practice leaves saved bytes untouched.
- Godot 4.7.2 validation: 1,571 assertions across twelve suites, asset consistency/source preservation and fourteen desktop-rendered PNGs. Mobile/Web exports were not tested.

# v26.0.0 — Sky Ruins

- Added stages 19–24: Cloudstep Approach, Harpy Aerie, Astral Observatory, Gale Bridge, Aegis Foundry and Sky Ruins, with authored waves, six bosses, rewards and sequential unlocks.
- Added Valkyrie, Monk, Alchemist and Sniper with eight skills and their four response roles: Aegis Wing/Sidestep, Chi Guard/Guard, Elixir Mist/Recover and Suppress Fire/Disrupt.
- Added dedicated hero and enemy animation sheets, portraits, skill icons, six floating-citadel environments and a stone floor; all earlier artwork is retained.
- Expanded campaign/training to four regions and party selection to sixteen heroes. Existing save arrays append four hero ranks, eight skill ranks and six stars while retaining schema 4 and prior progress.
- Added isolated-save regression, preview and Compatibility capture tools. Actual validation results are recorded in VALIDATION.md.

# v25.0.0 — Inferno Bastion

- Added stages 13–18: Ashen Approach, Ember Gorge, Cinderbridge, Charred Sanctum, Demon Gate and Inferno Bastion, with authored waves, six boss encounters, rewards and unlocks.
- Added Samurai, Frost Mage, Priest and Beast Tamer, their eight skills, sixteen-pose sprite sheets, portraits and icons. Their right responses provide Guard, Disrupt, Recover and Sidestep with themed effects and a spirit-wolf counter.
- Added four Inferno enemy types, a demon boss sheet, six scenery crops, a lava floor and a spectral wolf effect. Preserved earlier art and source metadata; new raw images and hashes live under art_source/inferno.
- Expanded menus to three campaign/hero regions and a twelve-hero picker. Save arrays append four ranks, eight skills and six stars while preserving existing values, IDs and schema 4.
- Added isolated-save Inferno regression, interactive preview and Compatibility capture tools; retained v24 behavior checks and historical artifacts. No audio, recording, export or ZIP is included.

# v24.0.0 — reaction combat across the campaign

- All twelve normal stages now use the reaction combat controller through `campaign_battle.tscn`, with the saved four-of-eight party, permanent upgrades and options. Camp/Campaign no longer expose TEST STAGE.
- Right-side responses follow hero identity and party order: Warrior/Paladin Guard, Wizard/Gunner Disrupt, Cleric/Druid Recover, Ranger/Rogue Sidestep. Ordinary skills retain their MP/cooldown/upgrade IDs; responses use two charges. Heroes training now shows the matching response names and charge/power behavior.
- Retained authored roads, waves, monster rosters, Boss skins/HP/basic damage, rewards and save schema. Ordinary enemies gain kind-based response specials; Stage 1 Fenfang uses the fixed four-move cycle with campaign-scaled special damage. These changes alter campaign special-attack timing and balance.
- Stages 2–12 retain their original Boss payloads, projectile/status/ward/dive/phase behavior, 9.5-second special cooldown and campaign enrage rate, with telegraphed Guard/Disrupt/Sidestep responses and protection captured into projectile damage.
- Existing warning/success UI, actual landing recoil/rise/travel, Boss presentation, 3D responses and wolf fire/awakening now run in normal campaign battles. Added campaign integration coverage to the full check runner and seven native Compatibility PNG fixtures for normal stages; results are in `VALIDATION.md`, `docs/qa/v24/` and `previews/v24/`.
- No new assets, audio, gameplay recordings, exported builds or ZIP. Historical v23 handoff/validation and presentation artifacts remain available.

# v20.0.0-test1 — Boss presentation and Perfect impact

- Stage 1 Fenfang: original-art arrival cut-in (1.25 s), once-only enrage cue (0.85 s), bounded foot-anchored anticipation for all four moves, and defeat cue (0.95 s) alongside the existing fall/results sequence.
- Arrival and enrage freeze the complete combat clock safely. Perfect outcomes hold whole frames for about 70 ms; queued skill presses revalidate on resume with no duplicate costs. Presentation clocks stay readable at x2 and freeze on pause.
- Deterministic world-only horizontal shake is capped at 6 pixels / 0.35 s; the logical camera is restored before HUD drawing. Controls and response prompts remain stable.
- Reduce Motion disables shake, hitstop, body transforms and cut-in slide, retaining static Boss cues. One shot at a time, once per phase, four buffered hero inputs maximum, no extra render targets.
- Preserves v19 art/FX, actual landing and 2x retreat, response-right mapping, original warnings, all combat values, targeting, fixed cycles, enrage multipliers, rewards and save schema. Other campaign controllers are unchanged.
- Seven focused suites pass 376 assertions, including 60 new live v20 checks. Full Auto/manual presentation-on/off comparisons match combat outcomes and simulated time; 12 real-renderer PNGs confirm camera/position restoration. No new gameplay video.

# v19.0.0-test1 — remaining response effects

- Stage 1 successful Sidestep now records the heroes' actual outgoing positions as short sprite snapshots with slim wind curves. One whiff trace remains at the attack's vacated target; old hit rings on unharmed heroes are suppressed.
- Actual Recover/Revive releases create mint/gold real-3D ground seals, split behind/in front of the recipient, with a rising ring and six orbiting lights. Revive adds a distinct glimmer. Recipient death removes any lingering healing halo; zero healing produces none.
- Failed hero/Disrupt enemy knockdowns emit dust, a shallow ground shock and four debris particles once, after the 0.16-second retreat reaches its real landing. Ordinary fatal falls also emit once; fatal response falls do not double-trigger. Fallen sprite width determines particle spread.
- Reused the two v18 3D passes; added no render targets. Caps: four 3D events, twelve 2D events, three short snapshots per hero. All use the battle clock for pause/x2, expire automatically, clear on reset and honor Reduce Motion.
- Original art, v18 Guard/Disrupt, actual landing positions, 2x retreat, gameplay values, original-four party, response-right controls and existing prompts are preserved. No new sound/music, tutorial waves, v16/v20 work, or gameplay video.
- Six targeted suites pass 316 assertions, including 53 new effect checks. Eight real-renderer PNG stills and complete source/art preservation evidence are included.

# v18.0.0-test1 — combined v17 motion and v18 3D responses

- Stage 1 original four heroes and ordinary monsters: foot-anchored anticipation, release/contact weight, recovery, brace, sidestep and hit/rise presentation. Existing atlases are unchanged; damage/release timing remains authoritative.
- Real 3D gold convex Guard shield and blue/violet Disrupt torus/shattered rune sectors, rendered through two transparent orthographic SubViewports behind/in front of the 2D cast. Only successful responses create these meshes.
- Guard follows the protected hero. Disrupt starts at the actual visible casting point; the short connecting beam starts at Wizard's staff and shares the same endpoint. Shattered sectors remain at impact while the enemy retreats.
- Four simultaneous events maximum, bounded lifetimes, reset cleanup, idle render suspension, shared pause/x2 clock, and reduced decorative motion with Reduce Motion.
- Retained v15 real landing positions, v14 2x retreat and continuous wave travel. Also retain an enemy's displayed windup foot when interruption removes the special pose, eliminating that small origin jump.
- Preserved original artwork, response-right controls, existing warning/success UI, damage/charges/cooldowns, save schema and other campaign stages. v16/v19/v20 are not included. No gameplay video.
- Updated historical response/travel assertions to the approved actual-position rule; new presentation checks and renderer stills are included in v18 QA.

# v15.0.0-test1 — keep knockdown landing positions

- Stage 1 only: failed hero hits and interrupted monsters now retreat through actual combat coordinates over the existing 0.16-second motion; recovering actors keep that displacement.
- Removed the late recoil return for knockdowns. Rendering no longer adds a second knockdown offset, and the current visible edge-limited foot is retained as the real landing point.
- Fallen/rising response actors are excluded from same-team separation until their recovery ends. Normal chasing and v14 between-wave walking then start from their actual landing positions.
- Recover commits the visible body's location before revival, then stands up there without easing to the old anchor.
- Preserved the v14 retreat multiplier, durations, response UI, success prompts, damage, charge timings, save format, artwork and the shared campaign/Fighter scripts.
- User explicitly requested no tests. No Godot execution, import, gameplay/animation/regression checks, new tests, screenshots or video were performed. Existing QA logs, checks and previews remain as historical v14 material; old return-to-anchor assertions need updating before a future test run.

# v14.0.0-test1 — longer retreat and continuous travel

- Doubled Stage 1 full-step response recoil using a 2.0 multiplier after the original height clamp: 34–48 becomes 68–96 canvas pixels. Applies to successful enemy Disrupt, party Sidestep and failed-hit hero knockdown.
- Replaced the old ahead-of-formation travel wait in both battle controllers with movement tied to the road's actual per-frame advance. Heroes keep walking from their combat positions and reform vertically within their movement-speed budget.
- Camera tracking now considers living party bounds during travel as well as combat. Route markers, recovery rests, roots, casts, death and pause/x2 continue to govern movement.
- Added 77 travel/retreat checks. The complete reaction run checks all three wave transitions and the boss approach: 2,796 eligible hero samples, zero frozen samples. Eight suites total 1,109 passing assertions.
- Added real v13/v14 engine still comparisons. Preserved original textures, catalog, skill mappings, charges, damage values and save format. No gameplay video.

# v13.0.0-test1 — tested response animation fixes

- Successful party evasion preserves ally casts already in flight, including Recover; movement no longer silently consumes a heal charge without healing.
- HP-zero death poses take priority over temporary evade/walk and guard/stun visuals.
- Revival starts at the fallen body's rendered position and eases back to the combat anchor.
- On-screen reaction/death sprites stay within viewport margins, including the wide Cleric/Wizard fallen poses and enemies beside the right edge. Combat positions and source pivots are unchanged.
- Added 83 input/animation lifecycle assertions and a reusable seven-suite runner with isolated save profiles. All 1,032 assertions pass in Godot 4.7.2; 31 engine still captures and two contact sheets are included.
- Retained every v12 project path, exact production/source artwork and catalog, shared campaign controllers, response input mapping, damage values, charges and save format. No gameplay video.

# v12.0.0-test1 — right-side responses and result animations

- Stage 1: all four response buttons occupy the right column; ordinary skills occupy the left. Tap hitboxes, warning key labels and keyboard keys use the same display-to-logical mapping (responses 2/4/6/8).
- Added a persistent RESPONSE label alongside existing charge and warning indicators.
- Disrupt success pushes the monster backward, shows knockdown, then returns it to its anchor.
- Guard and Sidestep success now include monster recoil/stun for normal as well as Perfect responses. Sidestep also steps all living heroes backward and returns them.
- Failed special attacks that actually reduce HP knock affected heroes backward/down; surviving heroes recover automatically. HP-zero death and revival remain separate.
- Recoil timing follows pause/x2. Shadows and health bars follow the rendered position; world positions are not permanently displaced.
- Preserved v7/v11 actor and environment assets, logical skill IDs, charges, damage values, Perfect windows, save format, and stages 2–12.
- First revision delivery requested by the user. Gameplay, visual, regression and balance tests are deferred; previous v11 results are historical only. No gameplay video.

# v11.0.0-test1 — v7 artwork restoration and asset organization

- Restored the exact four new hero, four cave enemy and six cave boss PNGs from the original v7.0.0 archive, with its 16-pose mappings and grounded anchors.
- Restored dedicated v7 hero portrait crops. Original 10-pose actor pixels and mappings are preserved.
- Replaced the fixed 0–9 frame limit with catalog-driven poses. Boss visual skins select the correct layout independently of their combat kind.
- Kept ranged basic attacks on weapon poses while retaining all existing damage / projectile release timing.
- Organized production characters, UI and environments; preserved all retired images and raw sources under art_source with .gdignore.
- Introduced one canonical assets/catalog.json and reproducible animation, UI and environment data generation. Retired commands now route to the safe catalog build.
- Unified integer skill crops, icon dimensions, pixel frames and response art. Removed unused texture preloads.
- Preserved v10 warnings, NOW highlights, success feedback, response timing, charges, auto targeting, all twelve stages, progression and save format.
- No gameplay video; validation uses automated checks and still screenshots.

# v10.0.0-test1 — clear reaction prompts

- Stage 1 now shows one attack warning with an impact countdown, recommended response and PREPARE / NOW timing.
- The corresponding response button is highlighted; active responses and unavailable charges are identified without consuming extra input.
- Guard, Disrupt, Sidestep, Recover and Revive show immediate success feedback only after their actual combat effects resolve. Failed and wrong responses never show success.
- Perfect responses report the opening, early blocks report mitigation, and healing reports actual HP restored.
- Recent heavy damage and downed allies offer a recovery cue between enemy windups.
- Pause freezes prompt time. At x2, warnings follow combat time while success feedback remains readable for 1.3 real seconds.
- Combat rules, balance, artwork, animation, automatic targeting and remaining campaign stages are unchanged from v9.
- Added 35 UI behavior checks and updated the still-screenshot utility. No gameplay video.

# v9.0.0-test1 — verified repack

- Rebuilt the archive from the complete v8.0.0-test1 project after finding the earlier ZIP incomplete.
- Losslessly recompressed all PNG assets for the upload size limit; decoded image pixels are unchanged from v8.0.0-test1.
- Gameplay logic, hero/enemy art, animation and balance are unchanged from v8.0.0-test1.
- All 104 manifest-listed project files are included. No gameplay video.

# v8.0.0-test1 — first-stage reaction combat

- Stage 1 only: original four heroes, automatic targeting, two-charge response skills.
- Three fixed teaching encounters; four-move boss loop and enrage below 40% HP.
- Movement-based telegraphs, configurable windup/freeze timing, interrupt/block recoil and hero response effects.
- No combat answer prompts or manual target selection in the trial.
- Pre-battle briefing, trial shortcut and post-battle response statistics.
- Existing twelve-stage campaign, new heroes and saves retained; stage 1 uses baseline test stats.
- No gameplay video; graphical playback still needs local verification.

# v7.0.0 — character animation redesign
- Rebuilt Paladin, Rogue, Druid and Gunner with individual ten-pose action sheets.
- Rebuilt cave golem, bat, mushroom and wraith animations.
- Six unique boss designs: Shardbreaker, Spore Matriarch, Drowned Oracle, Echo Queen, Lantern Warden and Crystal Regent.
- Isolated poses prevent adjacent-frame fragments; grounded pivots preserve placement.
- Boss visual skins are independent of combat types; existing skills, saves, upgrades and stage behavior remain compatible.
- Original generated sources and reproducible frame extraction tool included.
- No gameplay video.

# 6.0.0 — 29 September 2026

- Complete six-stage Crystal Caverns chapter (stages 7–12), following the original six Windridge stages.
- Crystal Caverns, Fungal Depths, Sunken Sanctum, Echoing Chasm, Lantern Ruins, and Crystal Heart each have a distinct panorama, authored encounters, boss, and rewards.
- Four independent cave scenery depths with camera-driven parallax.
- New boss patterns: Echo Queen's dive, Lantern Warden's shield/tether, and Crystal Regent's two-phase barrage. Shardbreaker now combines a melee shockwave with ranged shards.
- Campaign displays all six cavern stages, with twelve-stage and 36-star totals.
- All eight heroes, sixteen skills, party selection, upgrades and save data retained.
- Druid Auto mode now correctly uses Rejuvenate, including revival.
- Paladin/Rogue boss targeting uses the same range when enabling and casting a skill.
- v4's former application save folder is imported only when no current save exists; v5's nine-stage saves expand without losing their results, wallet, party or upgrades.
- Version appears in the ZIP filename, project settings, Camp, and VERSION.txt.
- Still-image previews included. No gameplay video.

The starting source was the recovered versioned v5 backup. The complete six-stage
cave chapter is new relative to the original v4 six-stage campaign; three cave
routes and the four additional heroes were recovered from v5.

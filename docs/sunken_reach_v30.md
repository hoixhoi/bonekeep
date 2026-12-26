# Sunken Reach — v30

Sunken Reach follows Frostfall as chapters **31–36**, taking the party from a
sunset wreck coast into the ocean's deepest ruins. Its six environments use
different palettes to highlight a broken lighthouse, living coral arches,
a moonlit bell tower, a glowing trench, an ivory temple and an abyssal throne.
The expansion keeps the campaign's automatic movement and targeting, readable
reaction warnings and skill releases tied to the action frame.

[View the illustrated guide to the four heroes and six bosses](../previews/v30/sunken_reach.png)

## Routes and monsters

| Chapter | Route | Encounters | Boss | Signature move |
|---|---|---:|---|---|
| 31 | Wrecklight Shore | 3 | Clackjaw, the Wreckbreaker | Keel Crush |
| 32 | Coral Labyrinth | 3 | Voltfin, the Reef Current | Arcing Surge |
| 33 | Bellwreck Harbor | 4 | Captain Hollowtide | Dead Man's Bell |
| 34 | Lantern Trench | 4 | Luma, the Deep Lantern | Lantern Bloom |
| 35 | Pearl Citadel | 4 | Nacre, the Pearl Warden | Shellfall |
| 36 | The Abyssal Throne | 5 | Thalassar, Abyss Sovereign | Crushing Depths / The Final Tide |

The ordinary roster contains Reef Crab, Lantern Eel, Drowned Mariner, Tide Jelly
and Shell Golem. Their attacks include crushing claws, fast lunges,
anchor strikes, interruptible pulses and heavy shell blows.
Thalassar has a separate octopus-like royal design. Stage waves mix these roles.
The final route ends its ordinary encounters with a Shell Golem, Tide Jelly and
Drowned Mariner before the Sovereign arrives.

Chapter 31 unlocks after chapter 30. Later stages unlock sequentially and keep
the existing first-clear/replay reward rules. The shared reaction system applies
defensive protection at release, including to projectiles that are still in
flight. Earlier Boss values and behavior remain unchanged.

## Heroes and skills

| Hero | Combat identity | Left skill (MP / cooldown) | Right response |
|---|---|---|---|
| Corsair | Fast sabre duelist | Broadside · 28 MP / 7 s | Slipstream · party dodge |
| Tidecaller | Ranged water arcanist | Riptide · 36 MP / 9 s | Undertow · interrupt and root |
| Pearlkeeper | Pearl-lantern support | Pearl Mend · 38 MP / 10 s | Lifeline · heal/revive and shield |
| Harpooner | Armored diver with harpoon | Anchor Shot · 30 MP / 8 s | Reef Guard · party guard |

At base skill power, Broadside deals 240 primary damage and 95 splash damage to
nearby foes. Riptide deals 205 primary and 80 splash damage, rooting enemies for
1.5 seconds (0.55 seconds for a Boss). Pearl Mend heals each living ally for up
to 185 HP. Lifeline handles revival. Anchor Shot deals 285 damage and roots for 2.4
seconds (0.8 seconds for a Boss). Saved ranks scale skill power through the
existing progression formula. MP is paid once on cast. Damage and healing wait
for release or projectile impact.

Right responses use two charges and no MP. Slipstream, Undertow, Lifeline and
Reef Guard recharge in 10, 11, 12 and 11 simulation seconds respectively. Their
shared timing and **PREPARE → NOW → SUCCESS** behavior remain unchanged.
Undertow cancels an interruptible windup and applies a brief nearby root.
Lifeline heals or revives the weakest/fallen ally for a base 220 HP plus the
existing recent-injury bonus, adding a 55-point shield capped at 160 at base
power. Revival uses the actual fallen position. Reef Guard and Slipstream retain
the existing Perfect protection windows and feedback.

The new heroes can join any unlocked stage, including earlier regions. Mixed
parties keep the response system of each hero. Frostfall retains both MP
skills and the other regions use charges for the right response. Keys 1/2 through 7/8 follow party
slots. The response remains in the right column.

## Practice and presentation

Camp's **TRY SUNKEN REACH** launches chapter 31 with the fixed base seafaring
party even before campaign unlock. It includes natural travel, all three
encounters and the Boss. It gives no rewards and preserves player save bytes,
party, upgrades, wallet, preferences and stage results. Frostfall practice and
the original Stage 1 trial remain accessible separately.

The branch retains v29's roster filters/detail panels, party-slot selection,
repaired old animation sheets, portrait framing, reaction HUD and existing
forty-skill cinematic effects/audio. Skill sounds and Reduce motion remain
persistent options. The new source art supplies five poses for each of ten new
actors, with explicit semantic aliases. Scenery uses bounded panorama drift,
matching scrolling road crops and decorative bubbles that freeze with Reduce
Motion. See [the source notes](../art_source/sunken_reach/README.md).

## Music and sound

The new instrumental music and effects were generated with OpenAI Sound.
Music was edited at phrase boundaries, crossfaded for looping, matched to
about −19 LUFS and encoded as 48 kHz stereo Ogg Vorbis. The game crossfades
themes over 0.75 seconds and keeps the tempo constant at both battle speeds.

| Music | When it plays | Playback |
|---|---|---|
| Camp | Camp, Heroes, Campaign selection and Options | 36 s loop |
| Road | Chapters 1–30, Frostfall practice and the Stage 1 trial | 48 s loop |
| Sunken Reach | Chapters 31–36 and sea practice | 50 s loop |
| Boss | Boss introduction through the fight | 33⅓ s loop |
| Victory and defeat | Results, including practice | 3.6 s or 3.8 s, once |

The seven general effects cover menu taps, upgrades and perfect responses,
basic melee strikes, hits, bow releases, boss roars and timed warnings.
The warning sounds once per enemy threat when its prompt reads **NOW**.
Recovery prompts and unavailable responses stay quiet. Each general effect
has a single voice to keep simultaneous hits from piling up.

The eight new skill cues use 48 kHz mono WAVs placed in the 3D battlefield.
Slipstream and Reef Guard sound when the charge is spent. Anchor Shot
sounds at launch and Riptide splashes on impact. Broadside, Undertow,
Pearl Mend and Lifeline sound once per successful release. Pause freezes
music, general effects, spatial voices and their reflections together.
See the [audio controls](../previews/v30/audio_options.png).

## Integration contract

| Data | New zero-based IDs | Previous IDs preserved |
|---|---|---|
| Heroes | 20–23 | 0–19 |
| Skills | 40–47 | 0–39 |
| Stages | 30–35 | 0–29 |
| Ordinary enemies | 26–30 | 0–25 |

Save schema 4 and the application directory remain unchanged. v27.2/v29 saves
append four hero ranks, eight skill ranks and six stage results as zero. All
stored prior values and options remain intact. The explicit 27.0.0/27.1.0
Frostfall ID migration still applies only to those exact releases.

`sunken_reach_v30_check` exercises actual casts, response costs, pauses, mixed
parties, menu access, migration, full routes, practice isolation and duplicate
reward prevention. `capture_sunken_reach_v30.gd` produces stills for visual
review. Actual execution results and platform limitations belong to
[VALIDATION.md](../VALIDATION.md). Earlier previews remain available under
`previews/v29`.

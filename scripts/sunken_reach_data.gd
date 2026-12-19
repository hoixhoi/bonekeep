extends RefCounted
## v30 append-only expansion. Existing campaign and save IDs remain authoritative.
const HERO_OFFSET = 20
const SKILL_OFFSET = 40
const STAGE_OFFSET = 30
const ENEMY_OFFSET = 26
const PRACTICE_STAGE = STAGE_OFFSET
const HERO_NAMES = ["Corsair", "Tidecaller", "Pearlkeeper", "Harpooner"]
const HERO_KINDS = ["corsair", "tidecaller", "pearlkeeper", "harpooner"]
const HP = [1540, 1260, 1400, 1820]
const MP = [160, 260, 280, 170]
const ATTACK = [66, 58, 34, 62]
const LEVEL = [28, 27, 27, 28]
const RATE = [1.15, 1.65, 1.85, 1.55]
const REACH = [108.0, 360.0, 315.0, 420.0]
const MOVE = [142.0, 115.0, 112.0, 105.0]
const HEIGHT = [151.0, 158.0, 155.0, 158.0]
const COLORS = [Color("#ffb18c"), Color("#65e5e5"), Color("#ffe2bd"), Color("#eac075")]
const ROLES = ["DUELIST • SABRE", "ARCANIST • TIDES", "SUPPORT • PEARLS", "DEFENDER • HARPOON"]
const HERO_NOTES = ["No crown. No master. Only the open sea.", "Even the deepest current can change course.", "A little light can bring a sailor home.", "Plant your feet. Hold against the tide."]
const SKILL_NAMES = ["Broadside", "Slipstream", "Riptide", "Undertow", "Pearl Mend", "Lifeline", "Anchor Shot", "Reef Guard"]
const SKILL_LINES = [["Broadside", ""], ["Slipstream", ""], ["Riptide", ""], ["Undertow", ""], ["Pearl", "Mend"], ["Lifeline", ""], ["Anchor", "Shot"], ["Reef", "Guard"]]
const SKILL_NOTES = [["Sabre strike + nearby splash", "Timed party dodge"], ["Water burst + area root", "Interrupt + short root"], ["Heal every living ally", "Heal / revive + pearl shield"], ["Heavy harpoon + root", "Timed party guard"]]
const COST = [28.0, 0.0, 36.0, 0.0, 38.0, 0.0, 30.0, 0.0]
const COOLDOWN = [7.0, 10.0, 9.0, 11.0, 10.0, 12.0, 8.0, 11.0]
const SKILL_REACH = [185.0, 900.0, 520.0, 600.0, 900.0, 900.0, 600.0, 900.0]
const ENEMY_TYPES = ["reef_crab", "lantern_eel", "drowned_mariner", "tide_jelly", "shell_golem"]
const ENEMY_HP = [620, 390, 490, 420, 760]
const ENEMY_DAMAGE = [48, 42, 47, 43, 55]
const ENEMY_RATE = [2.8, 1.8, 2.4, 2.9, 3.1]
const ENEMY_HEIGHT = [142.0, 167.0, 192.0, 185.0, 248.0]
const LENGTHS = [3300.0, 3600.0, 3900.0, 4200.0, 4550.0, 4900.0]
const SCENES = ["shore", "coral", "harbor", "trench", "citadel", "throne"]
const STAGES = [
	{"name":"Wrecklight Shore", "region":"THE LAST SAFE HARBOR", "description":"Follow the broken lighthouse into the rising tide.", "level":43, "waves":3, "hp":2.65, "damage":1.65, "roster":[26,28,27], "coins":2850, "gems":42, "tint":Color.WHITE},
	{"name":"Coral Labyrinth", "region":"THE LIVING REEF", "description":"Trace a path through coral arches and electric shoals.", "level":44, "waves":3, "hp":2.75, "damage":1.70, "roster":[27,26,29], "coins":3100, "gems":44, "tint":Color.WHITE},
	{"name":"Bellwreck Harbor", "region":"THE DROWNED FLEET", "description":"Silence the bell that calls the lost crews home.", "level":45, "waves":4, "hp":2.85, "damage":1.75, "roster":[28,26,30,27], "coins":3350, "gems":46, "tint":Color.WHITE},
	{"name":"Lantern Trench", "region":"BELOW THE LAST LIGHT", "description":"Follow the living lanterns across the dark ravine.", "level":46, "waves":4, "hp":2.95, "damage":1.80, "roster":[29,27,28], "coins":3650, "gems":48, "tint":Color.WHITE},
	{"name":"Pearl Citadel", "region":"THE SUBMERGED SANCTUARY", "description":"Wake the pearl gates and break their shellbound guards.", "level":47, "waves":4, "hp":3.05, "damage":1.85, "roster":[30,29,26,28], "coins":4000, "gems":50, "tint":Color.WHITE},
	{"name":"The Abyssal Throne", "region":"THE CROWN BENEATH", "description":"Defy the Sovereign. Return the stolen dawn.", "level":48, "waves":5, "hp":3.20, "damage":1.92, "roster":[26,27,28,29,30], "coins":4600, "gems":60, "tint":Color.WHITE}
]
const ENCOUNTERS = [
	[[26,28,26], [28,27,26,28], [26,28,27,26,28]],
	[[27,26,27], [29,27,26,27], [27,29,26,29,27]],
	[[28,26,28], [28,27,28,26], [30,28,26,28], [28,30,28,27,26]],
	[[29,27,29], [27,29,27,28], [29,29,28,27], [27,29,28,29,27]],
	[[30,26,29], [26,30,28,29], [30,29,26,30], [30,28,29,26,30]],
	[[26,27,28], [29,28,26,27], [30,29,27,28], [26,30,28,29,27], [30,29,28]]
]
const BOSSES = [
	{"kind":"reef_crab", "name":"Clackjaw, the Wreckbreaker", "move":"KEEL CRUSH", "hp":12800, "damage":103, "height":227.0, "reach":125.0, "rate":2.8, "tint":Color.WHITE},
	{"kind":"lantern_eel", "name":"Voltfin, the Reef Current", "move":"ARCING SURGE", "hp":13700, "damage":108, "height":236.0, "reach":310.0, "rate":2.2, "tint":Color.WHITE},
	{"kind":"drowned_mariner", "name":"Captain Hollowtide", "move":"DEAD MAN'S BELL", "hp":14700, "damage":112, "height":250.0, "reach":145.0, "rate":2.6, "tint":Color.WHITE},
	{"kind":"tide_jelly", "name":"Luma, the Deep Lantern", "move":"LANTERN BLOOM", "hp":15800, "damage":116, "height":260.0, "reach":330.0, "rate":2.8, "tint":Color.WHITE},
	{"kind":"shell_golem", "name":"Nacre, the Pearl Warden", "move":"SHELLFALL", "hp":17100, "damage":122, "height":295.0, "reach":150.0, "rate":3.0, "tint":Color.WHITE},
	{"kind":"abyss_sovereign", "name":"Thalassar, Abyss Sovereign", "move":"CRUSHING DEPTHS", "enraged_move":"THE FINAL TIDE", "hp":19200, "damage":130, "height":320.0, "reach":320.0, "rate":2.7, "tint":Color.WHITE}
]

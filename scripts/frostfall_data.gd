extends RefCounted
## v27 expansion. IDs append to the existing campaign, hero and skill lists.
const HERO_OFFSET = 16
const SKILL_OFFSET = 32
const STAGE_OFFSET = 24
const ENEMY_OFFSET = 21
const PRACTICE_STAGE = STAGE_OFFSET+3
const HERO_NAMES = ["Dragoon", "Rune Witch", "Bard", "Trapper"]
const HERO_KINDS = ["dragoon", "rune_witch", "bard", "trapper"]
const HP = [1680, 1240, 1420, 1300]
const MP = [120, 260, 200, 150]
const ATTACK = [62, 54, 32, 56]
const LEVEL = [25, 24, 23, 23]
const RATE = [1.45, 1.65, 1.85, 1.15]
const REACH = [132.0, 355.0, 310.0, 410.0]
const MOVE = [123.0, 113.0, 111.0, 122.0]
const HEIGHT = [163.0, 151.0, 155.0, 146.0]
const COLORS = [Color("#8be5ff"), Color("#c796ff"), Color("#acff83"), Color("#90dfff")]
const ROLES = ["LANCER • MELEE", "RUNES • CONTROL", "MUSIC • SUPPORT", "HUNTER • RANGED"]
const HERO_NOTES = ["A glacial spear. An unbroken oath.", "Write winter's end in frost and starlight.", "Brave hearts shine beyond winter.", "Track the horde. Spring the perfect trap."]
const SKILL_NAMES = ["Glacier Thrust", "Sky Vault", "Frost Sigil", "Hex Burst", "Healing Hymn", "Valor Anthem", "Piercing Bolt", "Frost Snare"]
const SKILL_LINES = [["Glacier", "Thrust"], ["Sky", "Vault"], ["Frost", "Sigil"], ["Hex", "Burst"], ["Healing", "Hymn"], ["Valor", "Anthem"], ["Piercing", "Bolt"], ["Frost", "Snare"]]
const SKILL_NOTES = [["Spear strike + icy splash", "Vault strike + evasion"], ["Frost damage + root", "Rune blast + brief stun"], ["Revive + healing over time", "Party attack buff for 6s"], ["Pierce up to three foes", "Ice damage + area root"]]
const COST = [24.0, 32.0, 30.0, 42.0, 32.0, 36.0, 24.0, 30.0]
const COOLDOWN = [7.0, 11.0, 9.0, 12.0, 9.0, 14.0, 7.0, 11.0]
const SKILL_REACH = [180.0, 380.0, 470.0, 530.0, 900.0, 900.0, 560.0, 475.0]
const ENEMY_TYPES = ["snow_yeti", "ice_wraith", "frost_drake", "snow_wolf", "ice_slime"]
const ENEMY_HP = [590, 410, 510, 390, 265]
const ENEMY_DAMAGE = [48, 40, 46, 37, 30]
const ENEMY_RATE = [2.7, 2.8, 2.3, 1.8, 2.5]
const ENEMY_HEIGHT = [232.0, 185.0, 208.0, 152.0, 105.0]
const LENGTHS = [3200.0, 3500.0, 3750.0, 4000.0, 4250.0, 4600.0]
const STAGES = [
	{"name":"Snowbound Approach", "region":"THE NORTHERN MARCH", "description":"Follow the aurora into the frozen north.", "level":35, "waves":3, "hp":2.35, "damage":1.45, "roster":[24,25,21], "coins":1650, "gems":26, "tint":Color.WHITE},
	{"name":"Frozen Causeway", "region":"THE GLASSWATER", "description":"Cross the ice before the drakes descend.", "level":36, "waves":3, "hp":2.45, "damage":1.50, "roster":[23,25,24,21], "coins":1800, "gems":28, "tint":Color.WHITE},
	{"name":"Whispering Pines", "region":"THE HUSHED WOOD", "description":"Silence the spirits beneath the snow.", "level":37, "waves":4, "hp":2.55, "damage":1.55, "roster":[22,24,21,25], "coins":1950, "gems":30, "tint":Color.WHITE},
	{"name":"Frostfall Keep", "region":"THE FROZEN LEGION", "description":"Break the frozen legion!", "level":38, "waves":4, "hp":2.65, "damage":1.60, "roster":[21,22,23,24,25], "coins":2150, "gems":32, "tint":Color.WHITE},
	{"name":"Crown of Winter", "region":"THE AURORA SUMMIT", "description":"Climb beyond the reach of the blizzard.", "level":40, "waves":4, "hp":2.80, "damage":1.68, "roster":[21,23,24,22], "coins":2350, "gems":34, "tint":Color.WHITE},
	{"name":"Heart of the Blizzard", "region":"THE EVERFROST THRONE", "description":"End the long winter. Bring back the dawn.", "level":42, "waves":5, "hp":3.00, "damage":1.78, "roster":[21,22,23,24,25], "coins":2700, "gems":40, "tint":Color.WHITE}
]
const ENCOUNTERS = [
	[[24,25,24], [21,24,25,24], [21,24,21,25,24]],
	[[23,25,23], [24,23,25,23], [21,23,24,25,23]],
	[[22,24,22], [21,22,25,24], [22,22,24,21], [21,22,24,22,25]],
	[[21,24,25], [23,22,24,25], [21,21,22,23,25], [21,23,22,24,25,21]],
	[[21,24,21], [23,21,24,23], [21,22,23,24,21], [21,23,21,22,23,24]],
	[[24,25,22], [21,23,22,25], [23,21,24,22,25], [21,22,23,21,24,25], [21,23,22,21,23,22]]
]
const BOSSES = [
	{"kind":"snow_wolf", "skin":"snow_wolf", "name":"Snowfang, the White Hunter", "move":"WINTER POUNCE", "hp":7400, "damage":76, "height":204.0, "reach":110.0, "rate":2.2, "tint":Color.WHITE},
	{"kind":"frost_drake", "skin":"frost_drake", "name":"Rimewing, the Ice Drake", "move":"SHARDSTORM", "hp":8100, "damage":79, "height":247.0, "reach":290.0, "rate":2.5, "tint":Color.WHITE},
	{"kind":"ice_wraith", "skin":"ice_wraith", "name":"The Pale Cantor", "move":"FROZEN REQUIEM", "hp":8800, "damage":82, "height":231.0, "reach":335.0, "rate":2.6, "tint":Color.WHITE},
	{"kind":"frost_king", "skin":"frost_king", "name":"The Frost King", "move":"GLACIAL SUNDER", "enraged_move":"WRATH OF WINTER", "hp":9880, "damage":88, "height":300.0, "reach":148.0, "rate":2.7, "tint":Color.WHITE},
	{"kind":"snow_yeti", "skin":"snow_yeti", "name":"Hailstone, the Summit Warden", "move":"AVALANCHE", "hp":10800, "damage":94, "height":267.0, "reach":140.0, "rate":2.8, "tint":Color.WHITE},
	{"kind":"frost_king", "skin":"frost_king", "name":"Borealis, the Eternal", "move":"WHITEOUT", "enraged_move":"ETERNAL WINTER", "hp":12400, "damage":102, "height":315.0, "reach":305.0, "rate":2.5, "tint":Color.WHITE}
]

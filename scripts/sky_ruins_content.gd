extends RefCounted
## v26 append-only content. Earlier hero, skill, stage and enemy IDs stay stable.
const HERO_NAMES = ["Valkyrie", "Monk", "Alchemist", "Sniper"]
const HERO_HP = [764, 828, 660, 716]
const HERO_MP = [120, 100, 152, 128]
const HERO_ATTACK = [42, 44, 31, 43]
const HERO_LEVEL = [21, 20, 20, 19]
const STAGES = [
	{"name":"Cloudstep Approach", "region":"THE FLOATING FRONTIER", "description":"Climb the broken road above the sunset clouds.", "level":41, "waves":3, "hp":1.85, "damage":1.30, "roster":[16,17,16,17], "coins":3000, "gems":42, "tint":Color.WHITE},
	{"name":"Harpy Aerie", "region":"THE WINGED WATCH", "description":"Clear the harpies from the abandoned sky towers.", "level":42, "waves":3, "hp":1.95, "damage":1.35, "roster":[17,16,17,19], "coins":3250, "gems":44, "tint":Color.WHITE},
	{"name":"Astral Observatory", "region":"THE CRYSTAL HORIZON", "description":"Close the arcane eyes watching from the stars.", "level":43, "waves":4, "hp":2.05, "damage":1.40, "roster":[18,16,18,17,19], "coins":3500, "gems":46, "tint":Color.WHITE},
	{"name":"Gale Bridge", "region":"THE SUNDERED CROSSING", "description":"Cross the shattered arches through the living gale.", "level":44, "waves":4, "hp":2.15, "damage":1.45, "roster":[19,17,19,16,18], "coins":3800, "gems":48, "tint":Color.WHITE},
	{"name":"Aegis Foundry", "region":"THE GOLDEN SENTINELS", "description":"Break the ancient machines guarding the citadel.", "level":45, "waves":4, "hp":2.25, "damage":1.50, "roster":[20,16,18,20,17], "coins":4200, "gems":50, "tint":Color.WHITE},
	{"name":"Sky Ruins", "region":"THE THUNDER CITADEL", "description":"Hold the floating citadel!", "level":46, "waves":5, "hp":2.35, "damage":1.55, "roster":[16,17,18,19,20,17], "coins":4800, "gems":60, "tint":Color.WHITE}
]
# Indices append to battle.gd's original sixteen ordinary enemy definitions.
const ENCOUNTERS = [
	[[16,17,16], [17,16,17,16], [16,17,16,17,16]],
	[[17,17,16], [17,19,17,16], [17,17,19,16,17]],
	[[18,16,17], [16,18,18,17], [18,19,16,18], [18,16,17,18,19]],
	[[19,17,19], [17,19,16,19], [19,18,17,19,16], [19,17,19,18,16]],
	[[20,16,18], [16,20,17,20], [20,18,16,20,17], [20,20,18,17,16]],
	[[16,17,18], [19,16,17,20], [18,20,19,17,16], [20,17,18,19,20], [16,17,18,19,20,17]]
]
const LENGTHS = [3400.0, 3650.0, 3900.0, 4250.0, 4650.0, 5100.0]
const BOSSES = [
	{"kind":"gargoyle", "name":"Gravemantle, the Stone Wing", "move":"SKYFALL CRUSH", "hp":11800, "damage":70, "height":244.0, "reach":138.0, "rate":2.7, "tint":Color(0.87,0.91,1.0)},
	{"kind":"harpy", "name":"Aella, the Aerie Queen", "move":"TEMPEST DIVE", "hp":12600, "damage":73, "height":222.0, "reach":130.0, "rate":2.4, "tint":Color(1.0,0.87,1.0)},
	{"kind":"arcane_eye", "name":"The Astral Witness", "move":"ASTRAL CONVERGENCE", "hp":13500, "damage":76, "height":231.0, "reach":330.0, "rate":2.7, "tint":Color.WHITE},
	{"kind":"whirlwind", "name":"Zephyr, the Unbound Gale", "move":"GALE SURGE", "hp":14600, "damage":79, "height":239.0, "reach":125.0, "rate":2.4, "tint":Color(0.85,1.0,1.0)},
	{"kind":"brass_automaton", "name":"Aegis, the Citadel Warden", "move":"AURIC SHOCKWAVE", "hp":15800, "damage":82, "height":283.0, "reach":155.0, "rate":2.8, "tint":Color.WHITE},
	{"kind":"storm_dragon", "name":"Vaelthrax, the Storm Crown", "move":"THUNDERBOLT VOLLEY", "enraged_move":"HEAVEN'S RUPTURE", "hp":18200, "damage":86, "height":344.0, "reach":340.0, "rate":2.7, "tint":Color.WHITE}
]

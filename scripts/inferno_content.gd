extends RefCounted
## v25 append-only content. Existing hero, skill and stage IDs remain stable.
const HERO_NAMES = ["Samurai", "Frost Mage", "Priest", "Beast Tamer"]
const HERO_HP = [892, 604, 680, 716]
const HERO_MP = [100, 420, 380, 280]
const HERO_ATTACK = [41, 35, 25, 34]
const HERO_LEVEL = [22, 20, 20, 19]
const STAGES = [
	{"name":"Ashen Approach", "region":"THE BURNING MARCH", "description":"Drive the flame imps from the ruined road.", "level":35, "waves":3, "hp":1.65, "damage":1.10, "roster":[12,13,12,15], "coins":1650, "gems":26, "tint":Color.WHITE},
	{"name":"Ember Gorge", "region":"THE MOLTEN RIFT", "description":"Outrun the hounds along the lava falls.", "level":36, "waves":3, "hp":1.75, "damage":1.16, "roster":[15,13,12,15], "coins":1800, "gems":28, "tint":Color.WHITE},
	{"name":"Cinderbridge", "region":"THE CHAINED CROSSING", "description":"Break the drakes above the shattered bridge.", "level":37, "waves":3, "hp":1.85, "damage":1.22, "roster":[14,12,14,15], "coins":1950, "gems":30, "tint":Color.WHITE},
	{"name":"Charred Sanctum", "region":"THE ASHEN CATHEDRAL", "description":"Quench the molten heart of the fallen shrine.", "level":38, "waves":4, "hp":1.95, "damage":1.28, "roster":[13,12,13,14,15], "coins":2150, "gems":32, "tint":Color.WHITE},
	{"name":"Demon Gate", "region":"THE OBSIDIAN RAMPART", "description":"Breach the gates beneath the burning banners.", "level":39, "waves":4, "hp":2.05, "damage":1.34, "roster":[15,14,12,15,13], "coins":2400, "gems":34, "tint":Color.WHITE},
	{"name":"Inferno Bastion", "region":"THE INFERNAL THRONE", "description":"Break through the demon guard!", "level":40, "waves":5, "hp":2.15, "damage":1.40, "roster":[12,14,15,13,14,15], "coins":2800, "gems":40, "tint":Color.WHITE}
]
const ENCOUNTERS = [
	[[12,13,12], [13,12,15,12], [12,15,13,12,13]],
	[[15,13,15], [12,15,13,15], [15,15,12,13,15]],
	[[14,12,14], [12,14,15,14], [14,14,12,15,12]],
	[[13,12,13], [13,14,12,13], [12,13,15,13,14], [13,14,13,15,12]],
	[[15,12,14], [14,15,12,15], [15,13,14,12,15], [14,15,15,13,12,14]],
	[[12,13,15], [14,12,13,14], [15,14,12,15,13], [14,15,13,12,14], [15,14,12,13,14,15]]
]
const LENGTHS = [3000.0, 3250.0, 3500.0, 3800.0, 4100.0, 4500.0]
const BOSSES = [
	{"kind":"flame_imp", "name":"Pyreclaw, the Firebrand", "move":"CINDER VOLLEY", "hp":7100, "damage":58, "height":205.0, "reach":290.0, "rate":2.6, "tint":Color(1.0,0.85,0.65)},
	{"kind":"hellhound", "name":"Vark, the Ashen Fang", "move":"HELLFIRE POUNCE", "hp":7600, "damage":62, "height":201.0, "reach":115.0, "rate":2.3, "tint":Color.WHITE},
	{"kind":"fire_drake", "name":"Cindervex, the Winged Pyre", "move":"DRAGON BREATH", "hp":8200, "damage":64, "height":244.0, "reach":320.0, "rate":2.7, "tint":Color.WHITE},
	{"kind":"lava_slime", "name":"The Molten Heart", "move":"MAGMA ERUPTION", "hp":8900, "damage":66, "height":185.0, "reach":280.0, "rate":2.8, "tint":Color(1.0,0.85,0.7)},
	{"kind":"infernal_tyrant", "name":"Kharon, the Gate Warden", "move":"OBSIDIAN SLAM", "hp":9700, "damage":70, "height":292.0, "reach":145.0, "rate":2.7, "tint":Color(0.85,0.83,1.0)},
	{"kind":"infernal_tyrant", "name":"Azhgor, the Infernal Tyrant", "move":"BASTION BREAKER", "enraged_move":"INFERNO COLLAPSE", "hp":11200, "damage":74, "height":334.0, "reach":155.0, "rate":2.6, "tint":Color.WHITE}
]

static func hero_kind(name: String) -> String:
	return name.to_lower().replace(" ", "_")

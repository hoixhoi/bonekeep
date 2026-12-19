extends RefCounted
## Shared response roles. Seconds are simulation time: pause freezes them and x2 scales them.
const RESPONSE_SLOT = [1, 1, 0, 0, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1, 1]
const RESPONSES = [0, 1, 2, 3, 0, 3, 2, 1, 0, 1, 2, 3, 3, 0, 2, 1, -1, -1, -1, -1, 3, 1, 2, 0]
# Winter heroes keep both authored MP/cooldown skills; -1 means no charge response.
const ENEMY_MOVES = {"orc":"slam", "skeleton":"slam", "goblin":"rend", "wolf":"pounce", "necromancer":"howl", "slime":"rend", "golem":"slam", "bat":"pounce", "mushroom":"howl", "wraith":"howl", "flame_imp":"howl", "lava_slime":"rend", "hellhound":"pounce", "fire_drake":"howl", "infernal_tyrant":"slam", "gargoyle":"slam", "harpy":"pounce", "arcane_eye":"howl", "whirlwind":"pounce", "brass_automaton":"slam", "storm_dragon":"howl", "snow_yeti":"slam", "ice_wraith":"howl", "frost_drake":"howl", "snow_wolf":"pounce", "ice_slime":"rend", "frost_king":"slam", "reef_crab":"slam", "lantern_eel":"pounce", "drowned_mariner":"rend", "tide_jelly":"howl", "shell_golem":"slam", "abyss_sovereign":"howl"}
const BOSS_MOVES = ["pounce", "slam", "slam", "howl", "howl", "howl", "slam", "howl", "howl", "pounce", "howl", "howl", "howl", "pounce", "howl", "slam", "slam", "slam", "slam", "pounce", "howl", "pounce", "slam", "howl", "pounce", "howl", "howl", "slam", "slam", "howl", "slam", "pounce", "rend", "howl", "slam", "howl"]
const CHARGE_TIME = [11.0, 11.0, 12.0, 10.0]
const NAMES = ["Guard", "Disrupt", "Recover", "Sidestep"]
# Logical skill IDs stay unchanged. All responses are displayed on the right.
const RESPONSE_STUN = 0.65
const PERFECT_STUN = 1.35
const HERO_EVADE_TIME = 0.5
const HERO_KNOCKDOWN_TIME = 0.7
const RETREAT_DISTANCE_SCALE = 2.0
const CYCLE = ["slam", "howl", "pounce", "rend"]
const MOVES = {
	"slam": {"windup":1.8, "hold":0.65, "recovery":1.25, "damage":82, "reply":"guard", "interruptible":false, "blockable":true, "dodgeable":true},
	"howl": {"windup":2.15, "hold":0.8, "recovery":1.15, "damage":69, "reply":"disrupt", "interruptible":true, "blockable":false, "dodgeable":false},
	"pounce": {"windup":1.65, "hold":0.55, "recovery":1.3, "damage":86, "reply":"evade", "interruptible":false, "blockable":false, "dodgeable":true},
	"rend": {"windup":1.8, "hold":0.65, "recovery":1.25, "damage":95, "reply":"heal", "interruptible":false, "blockable":true, "dodgeable":true}
}

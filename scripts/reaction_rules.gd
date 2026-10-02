extends RefCounted
## Stage 1 only. Seconds are simulation time: pause freezes them and x2 scales them.
const RESPONSE_SLOT = [1, 1, 0, 0]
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

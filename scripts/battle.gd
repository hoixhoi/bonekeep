extends Node2D
signal battle_finished(victory: bool, report: Dictionary)
signal menu_requested
## Small Heroes: Windridge Pass. All coordinates use the 864 x 1536 canvas.

const Frost = preload("res://scripts/frostfall_data.gd")
const Sunken = preload("res://scripts/sunken_reach_data.gd")
const Inferno = preload("res://scripts/inferno_content.gd")
const SkyContent = preload("res://scripts/sky_ruins_content.gd")
const Ui = preload("res://scripts/ui_assets.gd")
const CHARACTERS = Ui.CAMP_CAST
const GOLD = Color("#e8c47c")
const PALE = Color("#f3edd6")
const NAVY = Color("#081526")
const HERO_NAMES = ["Warrior", "Wizard", "Cleric", "Ranger", "Paladin", "Rogue", "Druid", "Gunner"] + Inferno.HERO_NAMES + SkyContent.HERO_NAMES + Frost.HERO_NAMES + Sunken.HERO_NAMES
const HERO_KINDS = ["warrior", "wizard", "cleric", "ranger", "paladin", "rogue", "druid", "gunner", "samurai", "frost_mage", "priest", "beast_tamer", "valkyrie", "monk", "alchemist", "sniper"] + Frost.HERO_KINDS + Sunken.HERO_KINDS
const HERO_MAX_HP = [452, 320, 310, 336, 562, 428, 466, 396] + Inferno.HERO_HP + SkyContent.HERO_HP + Frost.HP + Sunken.HP
const HERO_MAX_MP = [100.0, 160.0, 140.0, 120.0, 100.0, 120.0, 140.0, 120.0] + [100.0, 420.0, 380.0, 280.0] + [120.0, 100.0, 152.0, 128.0] + Frost.MP + Sunken.MP
const HERO_LEVELS = [18, 18, 17, 18, 20, 19, 19, 18] + Inferno.HERO_LEVEL + SkyContent.HERO_LEVEL + Frost.LEVEL + Sunken.LEVEL
const HERO_POS = [Vector2(135, 507), Vector2(103, 662), Vector2(102, 815), Vector2(170, 936)]
const HERO_HEIGHTS = [145.0, 154.0, 164.0, 147.0]
const HERO_DAMAGE = [28, 23, 13, 21, 33, 25, 22, 30] + Inferno.HERO_ATTACK + SkyContent.HERO_ATTACK + Frost.ATTACK + Sunken.ATTACK
const HERO_RATE = [1.35, 1.6, 1.9, 1.04, 1.55, 0.95, 1.65, 1.25] + [1.15, 1.65, 1.85, 1.25] + [1.25, 1.10, 1.70, 1.45] + Frost.RATE + Sunken.RATE
const HERO_COLORS = [Color("#ffc876"), Color("#7cdaff"), Color("#80ff67"), Color("#beff77"), Color("#ffe384"), Color("#b990ff"), Color("#96ff75"), Color("#ffad6e")] + [Color("#ff6d62"), Color("#74daff"), Color("#ffdb73"), Color("#8bebb6")] + [Color("#85dcff"), Color("#ffd260"), Color("#9af64e"), Color("#ff796c")] + Frost.COLORS + Sunken.COLORS
# Atlas regions preserve the generated alpha; no characters are baked into the scene.
const REGIONS = {
	"warrior": Rect2(21, 146, 426, 264), "wizard": Rect2(451, 124, 311, 274),
	"cleric": Rect2(797, 100, 319, 309), "ranger": Rect2(1148, 134, 339, 277),
	"orc": Rect2(1494, 44, 466, 376), "goblin": Rect2(46, 506, 303, 239),
	"skeleton": Rect2(435, 480, 269, 262), "wolf": Rect2(771, 528, 438, 226),
	"necromancer": Rect2(1271, 415, 310, 339), "slime": Rect2(1710, 606, 202, 140)
}
const SKILL_NAMES = ["Power Slash", "Shield Bash", "Fireball", "Thunder", "Heal", "Holy Shield", "Rain Arrow", "Multi Shot", "Holy Smite", "Divine Barrier", "Swift Strike", "Shadow Step", "Nature's Wrath", "Rejuvenate", "Buckshot", "Grenade"] + ["Blade Storm", "Guard Stance", "Ice Lance", "Blizzard", "Holy Light", "Sanctuary", "Whip Lash", "Summon Fang"] + ["Sky Pierce", "Aegis Wing", "Meteor Fist", "Chi Guard", "Acid Flask", "Elixir Mist", "Piercing Shot", "Suppress Fire"] + Frost.SKILL_NAMES + Sunken.SKILL_NAMES
const SKILL_LINES = [["Power", "Slash"], ["Shield", "Bash"], ["Fireball", ""], ["Thunder", ""], ["Heal", ""], ["Holy", "Shield"], ["Rain", "Arrow"], ["Multi", "Shot"], ["Holy", "Smite"], ["Divine", "Barrier"], ["Swift", "Strike"], ["Shadow", "Step"], ["Nature's", "Wrath"], ["Rejuve-", "nate"], ["Buckshot", ""], ["Grenade", ""]] + [["Blade", "Storm"], ["Guard", "Stance"], ["Ice Lance", ""], ["Blizzard", ""], ["Holy", "Light"], ["Sanctuary", ""], ["Whip", "Lash"], ["Summon", "Fang"]] + [["Sky", "Pierce"], ["Aegis", "Wing"], ["Meteor", "Fist"], ["Chi", "Guard"], ["Acid", "Flask"], ["Elixir", "Mist"], ["Piercing", "Shot"], ["Suppress", "Fire"]] + Frost.SKILL_LINES + Sunken.SKILL_LINES
const COST = [24.0, 18.0, 32.0, 42.0, 30.0, 36.0, 28.0, 20.0, 28.0, 36.0, 22.0, 30.0, 30.0, 34.0, 24.0, 38.0] + [28.0, 0.0, 38.0, 0.0, 40.0, 0.0, 26.0, 0.0] + [28.0, 0.0, 24.0, 0.0, 30.0, 0.0, 32.0, 0.0] + Frost.COST + Sunken.COST
const COOLDOWN = [8.0, 10.0, 8.0, 13.0, 10.0, 12.0, 11.0, 7.0, 8.0, 13.0, 6.0, 11.0, 9.0, 12.0, 7.0, 11.0] + [8.0, 11.0, 9.0, 11.0, 12.0, 12.0, 7.0, 10.0] + [8.0, 10.0, 7.0, 11.0, 9.0, 12.0, 9.0, 11.0] + Frost.COOLDOWN + Sunken.COOLDOWN
const ENEMY_TYPES = ["orc", "goblin", "skeleton", "wolf", "skeleton", "necromancer", "slime", "slime", "golem", "bat", "mushroom", "wraith"] + ["flame_imp", "lava_slime", "fire_drake", "hellhound"] + ["gargoyle", "harpy", "arcane_eye", "whirlwind", "brass_automaton"] + Frost.ENEMY_TYPES + Sunken.ENEMY_TYPES
const ENEMY_POS = [Vector2(615, 529), Vector2(580, 653), Vector2(779, 604), Vector2(585, 809), Vector2(703, 738), Vector2(773, 835), Vector2(657, 932), Vector2(764, 901)]
const ENEMY_HEIGHT = [224.0, 134.0, 150.0, 140.0, 146.0, 197.0, 82.0, 74.0, 233.0, 130.0, 162.0, 183.0] + [150.0, 115.0, 225.0, 190.0] + [236.0, 210.0, 176.0, 185.0, 235.0] + Frost.ENEMY_HEIGHT + Sunken.ENEMY_HEIGHT
const ENEMY_HP = [380, 165, 175, 235, 175, 230, 90, 90, 390, 175, 280, 260] + [290, 360, 420, 390] + [440, 350, 340, 360, 520] + Frost.ENEMY_HP + Sunken.ENEMY_HP
const ENEMY_DAMAGE = [34, 18, 21, 25, 21, 22, 12, 12, 33, 23, 25, 27] + [32, 34, 40, 38] + [39, 35, 37, 35, 43] + Frost.ENEMY_DAMAGE + Sunken.ENEMY_DAMAGE
const ENEMY_RATE = [2.7, 2.3, 2.6, 1.8, 2.6, 3.0, 2.6, 2.8, 2.5, 1.7, 2.8, 2.5] + [2.3, 2.8, 2.6, 1.95] + [2.65, 1.95, 2.6, 2.25, 2.9] + Frost.ENEMY_RATE + Sunken.ENEMY_RATE

const Fighter = preload("res://scripts/fighter.gd")
const FrostMotion = preload("res://scripts/frostfall_motion.gd")
const RoadStage = preload("res://scripts/road_stage.gd")
const Projectile = preload("res://scripts/projectile.gd")
const World = preload("res://scripts/parallax_world.gd")
const FORMATION = [Vector2(310,718),Vector2(170,637),Vector2(92,844),Vector2(172,797)]
const TRAVEL_SPEED = 96.0
const REACH = [92.0,345.0,295.0,390.0,102.0,86.0,330.0,390.0] + [105.0, 360.0, 310.0, 275.0] + [138.0, 96.0, 345.0, 440.0] + Frost.REACH + Sunken.REACH
const MOVE = [125.0,113.0,110.0,120.0,112.0,157.0,114.0,118.0] + [132.0, 113.0, 110.0, 125.0] + [130.0, 139.0, 115.0, 119.0] + Frost.MOVE + Sunken.MOVE
const ACTOR_HEIGHT = [143.0,145.0,155.0,137.0,158.0,137.0,158.0,137.0] + [148.0, 150.0, 158.0, 145.0] + [163.0, 151.0, 148.0, 149.0] + Frost.HEIGHT + Sunken.HEIGHT
const SKILL_REACH = [125.0,116.0,455.0,530.0,900.0,900.0,580.0,475.0,139.0,900.0,122.0,370.0,490.0,900.0,480.0,490.0] + [205.0, 900.0, 525.0, 530.0, 900.0, 900.0, 385.0, 900.0] + [540.0, 900.0, 185.0, 900.0, 500.0, 900.0, 620.0, 600.0] + Frost.SKILL_REACH + Sunken.SKILL_REACH
var road = RoadStage.new()
var stage_id := 0
var max_waves := 2
var managed_run := false
var practice_run := false
var report_sent := false
var result_reward := ""
var run_stars := 0
var hero_max_hp: Array[int] = []
var hero_max_mp: Array[float] = []
var hero_levels: Array[int] = []
var hero_damage: Array[int] = []
var heroes: Array[Dictionary] = []
var enemies: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var floaties: Array[Dictionary] = []
var projectiles: Array[Dictionary] = []
var boss: Dictionary = {}
var state := "ready"
var paused := false
var auto_mode := false
var speed := 1
var wave := 0
var coins := 1284
var gems := 36
var clock := 0.0
var battle_time := 0.0
var selected_id := -1
var auto_timer := 0.0
var notice := ""
var notice_time := 0.0
var notice_priority := 0.0
var wave_max_hp := 1
var camera_x := 0.0
var next_enemy_id := 100
var finishing := 0.0
var stats := {"melee_hits":0,"projectile_hits":0,"projectiles_fired":0,"boss_specials":0,"encounters":0}

func _ready() -> void:
	coins = Progress.coins
	gems = Progress.gems
	auto_mode = Progress.auto_enabled
	speed = Progress.default_speed
	reset_game()

func reset_game() -> void:
	stage_id = clampi(stage_id,0,Progress.STAGES.size()-1)
	max_waves = Progress.STAGES[stage_id]["waves"]
	road.configure(stage_id,max_waves)
	for collection in [heroes,enemies,effects,floaties,projectiles,hero_max_hp,hero_max_mp,hero_levels,hero_damage]:
		collection.clear()
	boss = {}
	for i in range(4):
		var practice_offset: int = Sunken.HERO_OFFSET if stage_id >= Sunken.STAGE_OFFSET else Frost.HERO_OFFSET
		var roster: int = practice_offset+i if practice_run else Progress.party[i]
		hero_max_hp.append(HERO_MAX_HP[roster] if practice_run else Progress.hero_hp(roster))
		hero_max_mp.append(float(HERO_MAX_MP[roster]) if practice_run else Progress.hero_mp(roster))
		hero_levels.append(HERO_LEVELS[roster] if practice_run else Progress.hero_level(roster))
		hero_damage.append(HERO_DAMAGE[roster] if practice_run else Progress.hero_attack(roster))
		var h: Dictionary = Fighter.make(i,HERO_KINDS[roster],true,FORMATION[i],hero_max_hp[i],hero_damage[i],REACH[roster],MOVE[roster],HERO_RATE[roster],ACTOR_HEIGHT[roster])
		h["hero_index"] = roster
		h["mp"] = hero_max_mp[i]
		heroes.append(h)
	state = "ready"
	paused = false
	wave = 0
	clock = 0
	battle_time = 0
	camera_x = 0
	next_enemy_id = 100
	selected_id = -1
	report_sent = false
	run_stars = 0
	result_reward = ""
	finishing = 0
	notice_priority = 0
	auto_timer = 0
	for key in stats: stats[key] = 0
	_notice("REACH THE END OF THE STAGE • DEFEAT THE BOSS",3)
	queue_redraw()

func start_battle() -> void:
	if state == "ready":
		state = "battle"
		_notice("YOUR JOURNEY BEGINS",2)

func _process(delta: float) -> void:
	if paused:
		return
	var remaining := minf(delta,0.25) * speed
	while remaining > 0.00001:
		var dt := minf(remaining,1.0 / 30.0)
		_step(dt)
		remaining -= dt
	queue_redraw()

func _step(dt: float) -> void:
	clock += dt
	notice_time = maxf(0,notice_time - dt)
	notice_priority = maxf(0,notice_priority - dt)
	for collection in [effects,floaties]:
		for i in range(collection.size()-1,-1,-1):
			collection[i]["life"] -= dt
			if collection[i]["life"] <= 0: collection.remove_at(i)
	if state == "finishing":
		finishing += dt
		for u in enemies: Fighter.tick(u,dt)
		if finishing >= 1.15:
			state = "won"
			road.boss_defeated = true
			road.phase = "cleared"
			for h in heroes:
				if h["hp"] > 0: Fighter.state(h,"victory")
			_save_progress()
			_finish_run(true)
		return
	if state != "battle":
		return
	battle_time += dt
	var route_step := 0.0
	if road.phase == "travel":
		var before_distance: float = road.distance
		var event: String = road.step(dt,TRAVEL_SPEED)
		route_step = maxf(0,road.distance-before_distance)
		if event == "encounter": _spawn_encounter()
		elif event == "boss": _spawn_boss()
	_update_camera(dt)
	for h in heroes:
		if h["hp"] > 0:
			h["mp"] = minf(hero_max_mp[h["id"]],h["mp"] + 5.0*dt)
	for h in heroes:
		if h.get("valor_time",0.0) > 0:
			h["valor_time"] = maxf(0,h["valor_time"]-dt)
	for u in heroes + enemies:
		if Fighter.tick(u,dt):
			_release_action(u)
		_tick_acid(u,dt)
		_tick_elixir(u,dt)
		if u["hero"] and u["hp"] > 0 and u["regen_time"] > 0:
			u["regen_time"] = maxf(0,u["regen_time"]-dt)
			u["regen_tick"] -= dt
			if u["regen_tick"] <= 0:
				u["regen_tick"] = 1.0
				u["hp"] = mini(u["max_hp"],u["hp"]+u.get("regen_amount",14))
		if u["hp"] <= 0 or Fighter.busy(u):
			continue
		if u["hero"] and road.phase == "travel":
			_travel_hero(u,route_step,dt)
			continue
		var target := _target(u)
		if target.is_empty():
			Fighter.state(u,"idle")
			continue
		var distance: float = u["pos"].distance_to(target["pos"])
		if u["boss"]:
			u["special_cd"] -= dt
			if u["hp"] < u["max_hp"] * 0.4 and not u["enraged"]:
				u["enraged"] = true
				u["rate"] *= 0.82
				_notice("%s IS ENRAGED!" % RoadStage.BOSSES[stage_id]["name"].to_upper(),2)
			if u["special_cd"] <= 0 and distance < 580:
				Fighter.attack(u,target["id"],-1,true)
				u["special_cd"] = 9.5
				var boss_data: Dictionary = RoadStage.BOSSES[stage_id]
				var move_name: String = boss_data.get("enraged_move",boss_data["move"]) if u["enraged"] else boss_data["move"]
				_notice("WATCH OUT • " + move_name,1.2,true)
				continue
		if distance > _reach(u,target):
			var direction: Vector2 = (u["pos"]-target["pos"]).normalized()
			_move(u,target["pos"] + direction * (_reach(u,target)-6),dt)
		else:
			Fighter.state(u,"idle")
			if u["timer"] <= 0:
				Fighter.attack(u,target["id"])
	_separate(heroes,dt)
	_separate(enemies,dt)
	_tick_projectiles(dt)
	if not boss.is_empty() and boss["hp"] <= 0:
		state = "finishing"
		projectiles.clear()
		return
	if _party_hp() <= 0:
		state = "lost"
		projectiles.clear()
		_save_progress()
		_finish_run(false)
		return
	if road.phase == "encounter" and _enemy_hp() <= 0:
		road.finish_encounter()
		selected_id = -1
		projectiles.clear()
		for i in range(4):
			if heroes[i]["hp"] > 0:
				heroes[i]["hp"] = mini(hero_max_hp[i],heroes[i]["hp"] + roundi(hero_max_hp[i]*0.12))
				heroes[i]["mp"] = minf(hero_max_mp[i],heroes[i]["mp"]+20)
				Fighter.state(heroes[i],"idle")
		_notice("ROAD CLEAR • KEEP MOVING",1.8)
		_save_progress()
	if auto_mode:
		auto_timer -= dt
		if auto_timer <= 0:
			_auto_cast()
			auto_timer = 0.25

func _update_camera(dt: float) -> void:
	var desired: float = road.distance
	var lead := -INF
	var rear := INF
	for h in heroes:
		if h["hp"] > 0:
			lead = maxf(lead,h["pos"].x)
			rear = minf(rear,h["pos"].x)
	if lead > -INF:
		desired = maxf(desired,minf(lead-480,rear-85))
	# The camera never scrolls backward when the party reforms after a fight.
	camera_x = move_toward(camera_x,maxf(camera_x,desired),110*dt)

func _reach(u: Dictionary, target: Dictionary) -> float:
	return u["reach"] + (36.0 if target["boss"] and u["reach"] < 160 else 0.0)

func _travel_hero(u: Dictionary, route_step: float, dt: float) -> void:
	# March with the road from the current combat position; an old formation
	# destination must never make an already-ahead hero stand still.
	if u["root"]>0 or u["move_speed"]<=0:
		Fighter.state(u,"idle")
		return
	var before: Vector2=u["pos"]
	var budget: float=maxf(0,u["move_speed"])*dt
	var forward: float=minf(route_step,budget)
	var vertical: float=sqrt(maxf(0,budget*budget-forward*forward))
	var next := Vector2(before.x+forward,move_toward(before.y,FORMATION[u["id"]].y,vertical))
	next.x=clampf(next.x,camera_x+48,camera_x+1100)
	next.y=clampf(next.y,605,885)
	u["pos"]=next
	Fighter.state(u,"walk" if next.distance_to(before)>0.03 else "idle")

func _move(u: Dictionary, destination: Vector2, dt: float) -> void:
	if u["root"] > 0:
		Fighter.state(u,"idle")
		return
	var before: Vector2 = u["pos"]
	var next: Vector2 = before.move_toward(destination,u["move_speed"]*dt)
	next.y = clampf(next.y,605,885)
	next.x = clampf(next.x,camera_x+48,camera_x+1100)
	u["pos"] = next
	Fighter.state(u,"walk" if next.distance_to(before) > 0.03 else "idle")

func _separate(units: Array[Dictionary], dt: float) -> void:
	for i in range(units.size()):
		if units[i]["hp"] <= 0: continue
		for j in range(i+1,units.size()):
			if units[j]["hp"] <= 0: continue
			var a: Vector2 = units[i]["pos"]
			var b: Vector2 = units[j]["pos"]
			var delta := a-b
			if delta.length() < 66:
				var direction := delta.normalized() if delta.length() > 0.1 else Vector2(0,1)
				var push := direction * (66-delta.length()) * minf(0.5,dt*4)
				units[i]["pos"] = a+push
				units[j]["pos"] = b-push

func _spawn_encounter() -> void:
	enemies.clear()
	wave = road.next_encounter
	stats["encounters"] += 1
	var stage: Dictionary = Progress.STAGES[stage_id]
	var roster: Array = stage["roster"]
	if stage_id >= Sunken.STAGE_OFFSET:
		roster = Sunken.ENCOUNTERS[stage_id-Sunken.STAGE_OFFSET][wave-1]
	elif stage_id >= Frost.STAGE_OFFSET:
		roster = Frost.ENCOUNTERS[stage_id-Frost.STAGE_OFFSET][wave-1]
	elif stage_id >= 18:
		roster = SkyContent.ENCOUNTERS[stage_id-18][wave-1]
	elif stage_id >= 12:
		roster = Inferno.ENCOUNTERS[stage_id-12][wave-1]
	elif stage_id >= 6:
		roster = Progress.CAVE_ENCOUNTERS[stage_id-6][wave-1]
	var count := mini(roster.size(),mini(6,3 + (stage_id+1)/2))
	wave_max_hp = 0
	for i in range(count):
		var source: int = roster[i if stage_id >= 6 else (i+(wave-1)*2) % roster.size()]
		var hp := roundi(ENEMY_HP[source] * stage["hp"] * (0.72+0.1*wave))
		var kind: String = ENEMY_TYPES[source]
		var reach := 315.0 if kind in ["necromancer","mushroom","wraith","flame_imp","fire_drake","arcane_eye","whirlwind","ice_wraith","frost_drake","lantern_eel","tide_jelly"] else (100.0 if kind in ["golem","gargoyle","brass_automaton","snow_yeti","shell_golem"] else (91.0 if kind in ["orc","wolf","hellhound","snow_wolf"] else 75.0))
		var pos := Vector2(camera_x+925+(i/3)*130,[675,797,866,623,752,838][i])
		var e: Dictionary = Fighter.make(next_enemy_id,kind,false,pos,hp,roundi(ENEMY_DAMAGE[source]*stage["damage"]*0.88),reach,112 if kind in ["bat","harpy","whirlwind","frost_drake","lantern_eel"] else (98 if kind == "hellhound" else (88 if kind in ["wolf","snow_wolf"] else 72)),ENEMY_RATE[source],ENEMY_HEIGHT[source]*0.73)
		enemies.append(e)
		next_enemy_id += 1
		wave_max_hp += hp
	_notice("ENCOUNTER %d / %d • ENEMIES APPROACH" % [wave,max_waves],2)

func _spawn_boss() -> void:
	enemies.clear()
	selected_id = -1
	var data: Dictionary = RoadStage.BOSSES[stage_id]
	boss = Fighter.make(next_enemy_id,data["kind"],false,Vector2(camera_x+1040,745),data["hp"],data["damage"],data["reach"],66,data["rate"],data["height"])
	boss["boss"] = true
	boss["skin"] = data.get("skin",data["kind"])
	boss["special_cd"] = 5.0
	boss["tint"] = Color.WHITE if data.has("skin") else data["tint"]
	boss["timer"] = 1.0
	enemies.append(boss)
	next_enemy_id += 1
	wave_max_hp = boss["max_hp"]
	_notice("BOSS • " + data["name"].to_upper(),3,true)

func _target(u: Dictionary, range_limit: float = INF) -> Dictionary:
	var choices: Array[Dictionary] = enemies if u["hero"] else heroes
	var nearest: Dictionary = {}
	var best := INF
	for target in choices:
		if target["hp"] <= 0: continue
		var distance: float = u["pos"].distance_to(target["pos"])
		if distance > range_limit: continue
		if u["hero"] and target["id"] == selected_id and distance <= u["reach"]:
			return target
		if distance < best:
			best = distance
			nearest = target
	return nearest

func _find_unit(id: int) -> Dictionary:
	for u in heroes + enemies:
		if u["id"] == id: return u
	return {}

func _release_action(u: Dictionary) -> void:
	if u["hp"] <= 0: return
	if u["state"] == "special":
		_boss_special(u)
		return
	if u["skill"] >= 0:
		_release_skill(u,u["skill"])
		return
	var target := _find_unit(u["target"])
	if target.is_empty() or target["hp"] <= 0: return
	var damage: int = roundi(u["damage"] * (1.0+u.get("valor_bonus",0.25) if u.get("valor_time",0.0) > 0 else 1.0))
	var color: Color = HERO_COLORS[u["hero_index"]] if u["hero"] else (Color("#86e7ff") if stage_id >= Frost.STAGE_OFFSET else (Color("#ff943e") if u.kind in ["flame_imp","fire_drake"] else (Color("#7bdcff") if u.kind in ["storm_dragon","whirlwind"] else Color("#ef80c7"))))
	if u["reach"] > 160:
		var kind := "arrow" if u["kind"] in ["ranger","trapper"] else ("pellet" if u["kind"] in ["gunner","sniper"] else ("fireball" if u.kind in ["flame_imp","fire_drake"] else ("storm" if u.kind == "storm_dragon" else ("dark" if not u["hero"] else "bolt"))))
		_launch(u,target,damage,kind,color)
	elif u["pos"].distance_to(target["pos"]) <= _reach(u,target)+14:
		stats["melee_hits"] += 1
		_hurt(target,damage,color)
		_fx("slash" if u["hero"] else "enemy_hit",u["pos"]+Vector2(0,-70),target["pos"]+Vector2(0,-65),color,0.3)

func _launch(owner: Dictionary, target: Dictionary, damage: int, kind: String, color: Color, skill: int = -1) -> void:
	projectiles.append(Projectile.make(owner,target,damage,kind,color,skill))
	stats["projectiles_fired"] += 1

func _tick_projectiles(dt: float) -> void:
	for i in range(projectiles.size()-1,-1,-1):
		var shot: Dictionary = projectiles[i]
		var target := _find_unit(shot["target"])
		if Projectile.step(shot,target,dt):
			if not target.is_empty() and target["hp"] > 0:
				stats["projectile_hits"] += 1
				_projectile_hit(shot,target)
				_fx("impact",target["pos"]+Vector2(0,-60),target["pos"]+Vector2(0,-60),shot["color"],0.3)
				if shot["skill"] == 2:
					for other in enemies:
						if other["hp"] > 0 and other["id"] != target["id"] and other["pos"].distance_to(target["pos"]) < 150:
							_hurt(other,_skill_value(2,38),Color("#ffa65a"))
				if shot["skill"] == 12:
					target["root"] = 0.7 if target["boss"] else 2.4
					if not _uses_projectile_mesh(shot):
						_fx("heal",target["pos"],target["pos"]+Vector2(0,-58),Color("#8eff5c"),0.5)
				if shot["skill"] == 15:
					_fx("cleave",target["pos"],target["pos"],Color("#ff9f44"),0.55)
					for other in enemies:
						if other["hp"] > 0 and other["id"] != target["id"] and other["pos"].distance_to(target["pos"]) < 165:
							_hurt(other,_skill_value(15,65),Color("#ffac61"))
			projectiles.remove_at(i)
		elif shot["life"] <= 0:
			projectiles.remove_at(i)

func _projectile_hit(shot: Dictionary, target: Dictionary) -> void:
	_hurt(target,shot["damage"],shot["color"])
	if shot.skill == 42:
		for other in enemies:
			if other.hp <= 0 or other.pos.distance_to(target.pos) > 165: continue
			if other.id != target.id: _hurt(other,_skill_value(42,80),shot.color)
			other.root = maxf(other.root,0.55 if other.boss else 1.5)
		_fx("tide",target.pos,target.pos+Vector2(0,-60),shot.color,0.75)
	elif shot.skill == 46 and target.hp > 0:
		target.root = maxf(target.root,0.8 if target.boss else 2.4)
		_fx("snare",target.pos,target.pos+Vector2(0,-45),shot.color,0.65)
	if shot.skill == 18 and target.hp > 0:
		target.root = maxf(target.root, 0.65 if target.boss else 1.8)
		_fx("ice_burst", target.pos, target.pos + Vector2(0,-65), shot.color, 0.65)
	elif shot.skill == 28:
		_apply_acid(target,28)
		_fx("acid",target.pos,target.pos+Vector2(0,-55),shot.color,0.8)
		for other in enemies:
			if other.hp > 0 and other.id != target.id and other.pos.distance_to(target.pos) < 150:
				_hurt(other,_skill_value(28,70),shot.color)
				_apply_acid(other,28)
	elif shot.skill == 30:
		var origin: Vector2 = shot.pierce_origin
		var axis: Vector2 = (target.pos-origin).normalized()
		for other in enemies:
			var offset: Vector2 = other.pos-target.pos
			if other.hp > 0 and other.id != target.id and offset.dot(axis) > 0 and offset.dot(axis) <= 280 and absf(offset.cross(axis)) <= 65:
				_hurt(other,_skill_value(30,115),shot.color)
				_fx("rifle",target.pos+Vector2(0,-65),other.pos+Vector2(0,-65),shot.color,0.25)

func _apply_acid(target: Dictionary, skill: int) -> void:
	if target.hp <= 0: return
	# Refresh one bounded three-tick effect; repeated flasks never stack timers.
	target.acid_ticks = 3
	target.acid_tick = 1.0
	target.acid_damage = _skill_value(skill,20)

func _tick_acid(u: Dictionary, dt: float) -> void:
	if u.hp <= 0 or u.get("acid_ticks",0) <= 0: return
	u.acid_tick -= dt
	if u.acid_tick <= 0.00001:
		u.acid_tick += 1.0
		u.acid_ticks -= 1
		_hurt(u,u.acid_damage,Color("#a7f54e"))
		_fx("acid",u.pos,u.pos+Vector2(0,-45),Color("#a7f54e"),0.3)

func _tick_elixir(u: Dictionary, dt: float) -> void:
	if u.get("elixir_ticks",0) <= 0: return
	if u.hp <= 0:
		u.elixir_ticks = 0
		return
	u.elixir_tick -= dt
	if u.elixir_tick <= 0.00001:
		u.elixir_tick += 1.0
		u.elixir_ticks -= 1
		u.hp = mini(u.max_hp,u.hp+u.elixir_amount)
		_fx("elixir",u.pos,u.pos+Vector2(0,-55),Color("#a7f54e"),0.25)

func _hurt(u: Dictionary, damage: int, color: Color) -> void:
	if u["hp"] <= 0: return
	if u["evade"] > 0:
		_float(u["pos"]+Vector2(0,-u["height"]*0.65),"DODGE",Color("#d5a8ff"))
		return
	var blocked: int = mini(u["shield"],damage)
	u["shield"] -= blocked
	var taken := damage-blocked
	u["hp"] = maxi(0,u["hp"]-taken)
	u["flash"] = 0.13
	u["hurt"] = 0.19
	_float(u["pos"]+Vector2(0,-u["height"]*0.65),"-%d" % taken if taken > 0 else "BLOCK",color)
	if u["hp"] <= 0:
		Fighter.state(u,"down" if u["hero"] else "dead")
		u["dead_time"] = 0
		u["skill"] = -1
		if not u["hero"] and not u["rewarded"] and not practice_run:
			coins = mini(999999,coins + (90+stage_id*25 if u["boss"] else 18+stage_id*3))
			u["rewarded"] = true

func _boss_special(u: Dictionary) -> void:
	if stage_id >= Sunken.STAGE_OFFSET:
		stats["boss_specials"] += 1
		_sunken_boss_special(u)
		return
	if stage_id >= Frost.STAGE_OFFSET:
		stats["boss_specials"] += 1
		_frost_boss_special(u)
		return
	stats["boss_specials"] += 1
	var color := Color("#c886ff")
	if stage_id >= 18:
		_sky_boss_special(u)
		return
	if stage_id >= 12:
		_inferno_boss_special(u)
		return
	if stage_id <= 2:
		var target := _find_unit(u["target"])
		if not target.is_empty() and target["hp"] > 0:
			if stage_id == 0:
				u["pos"] = target["pos"] + Vector2(88,-14)
			for h in heroes:
				if h["hp"] > 0 and h["pos"].distance_to(u["pos"]) < (190 if stage_id == 2 else 145):
					_hurt(h,roundi(u["damage"]*1.8),Color("#ffb574"))
			_fx("cleave",u["pos"]+Vector2(-100,-50),u["pos"],GOLD,0.7)
	elif stage_id == 6:
		# Shardbreaker pressures the front line, then throws shards at the rear.
		for h in heroes:
			if h["hp"] <= 0: continue
			if h["pos"].distance_to(u["pos"]) < 205:
				_hurt(h,roundi(u["damage"]*1.45),Color("#8ef4ff"))
			else:
				_launch(u,h,roundi(u["damage"]*0.7),"dark",Color("#8ef4ff"))
		_fx("cleave",u["pos"]+Vector2(-70,-30),u["pos"],Color("#8ef4ff"),0.7)
	elif stage_id == 7:
		for h in heroes:
			if h["hp"] > 0:
				_launch(u,h,roundi(u["damage"]*0.9),"dark",Color("#c892ff"))
				h["root"] = maxf(h["root"],1.25)
		_fx("ward",u["pos"],u["pos"]+Vector2(0,-100),color,0.8)
	elif stage_id == 9:
		# The Echo Queen dives onto the most distant living hero.
		var farthest: Dictionary = {}
		var distance := -1.0
		for h in heroes:
			if h["hp"] > 0 and h["pos"].distance_to(u["pos"]) > distance:
				distance = h["pos"].distance_to(u["pos"])
				farthest = h
		if not farthest.is_empty():
			u["pos"] = farthest["pos"] + Vector2(102,-18)
			for h in heroes:
				if h["hp"] > 0 and h["pos"].distance_to(u["pos"]) < 172:
					_hurt(h,roundi(u["damage"]*1.4),Color("#e1a4ff"))
					h["stun"] = maxf(h["stun"],0.45)
			_fx("cleave",u["pos"]+Vector2(-70,-45),u["pos"],Color("#e1a4ff"),0.7)
	elif stage_id == 10:
		# A brief ward protects the keeper while it tethers the weakest ally.
		u["shield"] = mini(250,u["shield"]+180)
		var weakest: Dictionary = {}
		for h in heroes:
			if h["hp"] > 0 and (weakest.is_empty() or float(h["hp"])/h["max_hp"] < float(weakest["hp"])/weakest["max_hp"]):
				weakest = h
		if not weakest.is_empty():
			for i in range(2):
				_launch(u,weakest,roundi(u["damage"]*0.75),"dark",Color("#8fffc4"))
				projectiles.back()["pos"] += Vector2(0,-i*80)
				projectiles.back()["previous"] = projectiles.back()["pos"]
		_fx("ward",u["pos"],u["pos"]+Vector2(0,-100),Color("#8fffc4"),0.8)
	elif stage_id == 11:
		# Below 40% health the Regent trades its ward for a stronger barrage.
		if not u["enraged"]:
			u["shield"] = mini(300,u["shield"]+180)
		for h in heroes:
			if h["hp"] <= 0: continue
			_launch(u,h,roundi(u["damage"]*(1.2 if u["enraged"] else 0.9)),"dark",Color("#e0a1ff"))
			if u["enraged"] and h["pos"].distance_to(u["pos"]) < 220:
				_hurt(h,roundi(u["damage"]*0.55),Color("#e0a1ff"))
		_fx("cleave",u["pos"]+Vector2(-90,-40),u["pos"],Color("#e0a1ff"),0.75)
	else:
		for h in heroes:
			if h["hp"] > 0:
				_launch(u,h,roundi(u["damage"]*1.1),"dark",Color("#84e2ff") if stage_id in [3,6,8] else color)
		_fx("ward",u["pos"],u["pos"]+Vector2(0,-100),color,0.8)

func _inferno_boss_special(u: Dictionary) -> void:
	var fire := Color("#ff943e")
	match stage_id:
		12, 14: # Imp volleys / dragon breath can be interrupted before release.
			for h in heroes:
				if h.hp > 0:
					_launch(u, h, roundi(u.damage * (1.25 if stage_id == 14 else 1.05)), "fireball", fire)
			_fx("cleave", u.pos + Vector2(-90,-90), u.pos + Vector2(-260,-55), fire, 0.65)
		13: # The hound leaps onto the back line; Sidestep avoids the impact.
			var farthest: Dictionary = {}
			for h in heroes:
				if h.hp > 0 and (farthest.is_empty() or h.pos.distance_to(u.pos) > farthest.pos.distance_to(u.pos)):
					farthest = h
			if not farthest.is_empty():
				u.pos = farthest.pos + Vector2(104,-12)
				for h in heroes:
					if h.hp > 0 and h.pos.distance_to(u.pos) < 190:
						_hurt(h, roundi(u.damage * 1.65), fire)
				_fx("cleave", u.pos + Vector2(-70,-55), farthest.pos, fire, 0.65)
		15: # Eruption hits the party through the shared block/dodge context.
			for h in heroes:
				if h.hp > 0:
					_hurt(h, roundi(u.damage * 1.15), fire)
					_fx("eruption", h.pos, h.pos + Vector2(0,-100), fire, 0.8)
		16, 17:
			for h in heroes:
				if h.hp <= 0: continue
				if h.pos.distance_to(u.pos) < 245:
					_hurt(h, roundi(u.damage * 1.7), fire)
				else:
					_launch(u, h, roundi(u.damage * (1.15 if u.enraged and stage_id == 17 else 0.75)), "fireball", fire)
				if u.enraged and stage_id == 17:
					_fx("eruption", h.pos, h.pos + Vector2(0,-100), fire, 0.75)
			_fx("cleave", u.pos + Vector2(-110,-50), u.pos, fire, 0.8)

func _sky_boss_special(u: Dictionary) -> void:
	var storm := Color("#7bdcff")
	match stage_id:
		18: # A stone-wing shockwave: Guard and Aegis Wing both protect.
			for h in heroes:
				if h.hp > 0:
					_hurt(h,roundi(u.damage*1.2),storm)
					_fx("impact",h.pos,h.pos+Vector2(0,-45),storm,0.65)
			_fx("cleave",u.pos+Vector2(-95,-55),u.pos,storm,0.7)
		19: # The matriarch dives toward the farthest living ally.
			var farthest: Dictionary = {}
			for h in heroes:
				if h.hp > 0 and (farthest.is_empty() or h.pos.distance_to(u.pos) > farthest.pos.distance_to(u.pos)):
					farthest = h
			if not farthest.is_empty():
				u.pos = farthest.pos+Vector2(105,-16)
				for h in heroes:
					if h.hp > 0 and h.pos.distance_to(u.pos) < 205:
						_hurt(h,roundi(u.damage*1.6),Color("#da9cff"))
				_fx("aegis_wing",u.pos,u.pos+Vector2(-80,-65),Color("#da9cff"),0.7)
		20: # The eye's interruptible arcane bolts travel to their real targets.
			for h in heroes:
				if h.hp > 0:
					_launch(u,h,roundi(u.damage*1.15),"dark",Color("#d79cff"))
			_fx("ward",u.pos,u.pos+Vector2(0,-100),Color("#d79cff"),0.7)
		21: # A party-wide gale, dodgeable without moving heroes artificially.
			for h in heroes:
				if h.hp > 0:
					_hurt(h,roundi(u.damage*1.15),storm)
					_fx("gale",h.pos,h.pos+Vector2(0,-90),storm,0.7)
		22: # Front-line hammer plus rear-line energy fire uses shared protection.
			for h in heroes:
				if h.hp <= 0: continue
				if h.pos.distance_to(u.pos) < 240:
					_hurt(h,roundi(u.damage*1.6),Color("#ffd171"))
				else:
					_launch(u,h,roundi(u.damage*0.85),"storm",storm)
			_fx("meteor",u.pos+Vector2(-55,-35),u.pos+Vector2(-120,-45),Color("#ffd171"),0.7)
		23: # Interrupt the lightning breath; enrage strengthens only this payload.
			for h in heroes:
				if h.hp > 0:
					_launch(u,h,roundi(u.damage*(1.4 if u.enraged else 1.1)),"storm",storm)
			_fx("thunder",u.pos+Vector2(-60,-u.height*0.65),u.pos+Vector2(-310,-60),storm,0.65)

func _frost_boss_special(u: Dictionary) -> void:
	var ice := Color("#86e7ff")
	var power := 1.25 if u["enraged"] else 1.0
	match stage_id:
		24:
			var target := _target(u)
			if target.is_empty(): return
			u["pos"] = target["pos"] + Vector2(104,-12)
			for h in heroes:
				if h["hp"] > 0 and h["pos"].distance_to(u["pos"]) < 195:
					_hurt(h,roundi(u["damage"]*1.6*power),ice)
			_fx("frost",u["pos"],target["pos"],ice,0.7)
		26:
			u["shield"] = mini(420,u["shield"]+300)
			for h in heroes:
				if h["hp"] > 0:
					_launch(u,h,roundi(u["damage"]*1.05*power),"dark",ice)
					h["root"] = maxf(h["root"],1.1)
			_fx("sigil",u["pos"],u["pos"]+Vector2(0,-80),ice,0.8)
		27,28:
			if stage_id == 28: u["shield"] = mini(480,u["shield"]+260)
			for h in heroes:
				if h["hp"] <= 0: continue
				if h["pos"].distance_to(u["pos"]) < 245:
					_hurt(h,roundi(u["damage"]*1.65*power),ice)
				else:
					_launch(u,h,roundi(u["damage"]*0.85*power),"dark",ice)
			_fx("frost",u["pos"],u["pos"]+Vector2(-120,-40),ice,0.85)
		_:
			for h in heroes:
				if h["hp"] <= 0: continue
				_launch(u,h,roundi(u["damage"]*1.05*power),"dark",ice)
				if stage_id == 29 and u["enraged"]:
					_launch(u,h,roundi(u["damage"]*0.45),"dark",Color("#c9abff"))
			_fx("sigil",u["pos"],u["pos"]+Vector2(0,-110),ice,0.85)

func _sunken_boss_special(u: Dictionary) -> void:
	var sea := Color("#64e5dc")
	var power := 1.12 if u.enraged else 1.0
	var target := _target(u)
	match stage_id - Sunken.STAGE_OFFSET:
		0, 4: # Wreckbreaker / Warden: heavy contact and a nearby shockwave.
			if target.is_empty(): return
			for h in heroes:
				if h.hp > 0 and h.pos.distance_to(target.pos) < 195:
					_hurt(h,roundi(u.damage*1.65*power),sea)
			_fx("meteor",u.pos,target.pos,sea,0.75)
		1: # Voltfin's surge follows each living hero; dodge at release.
			for h in heroes:
				if h.hp > 0: _launch(u,h,roundi(u.damage*1.15*power),"bolt",sea)
		2: # The captain's anchor pins the nearest hero.
			if target.is_empty(): return
			_hurt(target,roundi(u.damage*1.8*power),Color("#ffb18c"))
			target.root = maxf(target.root,1.3)
			_fx("whip",u.pos+Vector2(0,-90),target.pos,Color("#ffb18c"),0.7)
		3: # Luma pulses across the party with a brief root.
			for h in heroes:
				if h.hp <= 0: continue
				_hurt(h,roundi(u.damage*1.05*power),Color("#d59aff"))
				h.root = maxf(h.root,0.8)
				_fx("tide",u.pos,h.pos,Color("#d59aff"),0.8)
		5: # The Sovereign's fan of ink intensifies on enrage.
			for h in heroes:
				if h.hp > 0:
					_launch(u,h,roundi(u.damage*1.25*power),"dark",Color("#c995f5"))
			_fx("tide",u.pos,u.pos+Vector2(-120,-60),Color("#c995f5"),0.9)

func _skill_value(skill: int, amount: int) -> int:
	return amount if practice_run else roundi(amount*Progress.skill_power(skill))

func _skill_range(skill: int) -> float:
	return SKILL_REACH[skill] + (36.0 if skill in [0,1,8,10,16,26,32,40] and road.phase == "boss" else 0.0)

func can_cast(hero: int, slot: int) -> bool:
	if hero < 0 or hero > 3 or slot < 0 or slot > 1: return false
	var h: Dictionary = heroes[hero]
	var id: int = h["hero_index"]*2+slot
	if state != "battle" or paused or h["hp"] <= 0 or h["cd"][slot] > 0 or h["mp"] < COST[id]: return false
	if h["stun"] > 0 or h["state"] in ["cast","revive"]: return false
	return id in [4,5,9,13,20,36,37,44] or not _target(h,_skill_range(id)).is_empty()

func use_skill(hero: int, slot: int, feedback: bool = true) -> bool:
	if not can_cast(hero,slot):
		if feedback and state == "battle" and not paused:
			_notice("Skill needs a living hero, MP, cooldown and a target in range.",1.2)
		return false
	var h: Dictionary = heroes[hero]
	var id: int = h["hero_index"]*2+slot
	var target := _target(h,_skill_range(id))
	h["mp"] -= COST[id]
	h["cd"][slot] = COOLDOWN[id]
	Fighter.attack(h,target.get("id",-1),id)
	_notice(SKILL_NAMES[id],0.8)
	queue_redraw()
	return true

func _release_skill(h: Dictionary, id: int) -> void:
	var target := _find_unit(h["target"])
	if id not in [4,5,9,13,20,36,37,44] and (target.is_empty() or target["hp"] <= 0):
		target = _target(h,_skill_range(id))
	var color: Color = HERO_COLORS[h["hero_index"]]
	match id:
		0,1:
			if target.is_empty() or h["pos"].distance_to(target["pos"]) > SKILL_REACH[id]+12+(36 if target["boss"] else 0): return
			_hurt(target,_skill_value(id,95 if id == 0 else 52),GOLD)
			_fx("cleave",h["pos"]+Vector2(30,-65),target["pos"]+Vector2(0,-60),GOLD,0.55)
			if id == 0:
				for other in enemies:
					if other["hp"] > 0 and other["id"] != target["id"] and other["pos"].distance_to(target["pos"]) < 150:
						_hurt(other,_skill_value(id,40),GOLD)
			else:
				target["stun"] = 0.7 if target["boss"] else 2.3
				h["shield"] = mini(_skill_value(id,180),h["shield"]+_skill_value(id,85))
		2:
			if not target.is_empty(): _launch(h,target,_skill_value(id,110),"fireball",Color("#ffaf58"),id)
		3:
			for e in enemies:
				if e["hp"] > 0 and h["pos"].distance_to(e["pos"]) <= SKILL_REACH[id]:
					_hurt(e,_skill_value(id,60),color)
					e["stun"] = 0.35 if e["boss"] else 1.2
					_fx("thunder",e["pos"]+Vector2(-20,-250),e["pos"]+Vector2(0,-55),color,0.55)
		4:
			for ally in heroes:
				var down: bool = ally["hp"] <= 0
				var amount := mini(_skill_value(id,85),ally["max_hp"]-ally["hp"])
				ally["hp"] += amount
				if down and amount > 0:
					ally["dead_time"] = 0
					ally["stun"] = 0
					ally["skill"] = -1
					Fighter.state(ally,"revive")
				if amount > 0: _float(ally["pos"]+Vector2(0,-100),"+%d" % amount,Color("#96ff83"))
				_fx("heal",ally["pos"],ally["pos"]+Vector2(0,-70),Color("#95ff7b"),0.9)
		5:
			for ally in heroes:
				if ally["hp"] > 0:
					ally["shield"] = mini(_skill_value(id,180),ally["shield"]+_skill_value(id,65))
					_fx("ward",ally["pos"],ally["pos"]+Vector2(0,-65),GOLD,0.8)
		6,7:
			var hits := 0
			for e in enemies:
				if e["hp"] > 0 and h["pos"].distance_to(e["pos"]) <= SKILL_REACH[id]:
					_launch(h,e,_skill_value(id,38 if id == 6 else 48),"arrow",color,id)
					if id == 6:
						projectiles.back()["pos"] = e["pos"] + Vector2(-150,-300)
						projectiles.back()["previous"] = projectiles.back()["pos"]
					hits += 1
					if id == 7 and hits >= 3: break
		8,10:
			if target.is_empty() or h["pos"].distance_to(target["pos"]) > SKILL_REACH[id]+46: return
			_hurt(target,_skill_value(id,115 if id == 8 else 64),color)
			_fx("cleave",h["pos"]+Vector2(15,-60),target["pos"]+Vector2(0,-60),color,0.5)
			if id == 8:
				for e in enemies:
					if e["hp"] > 0 and e["id"] != target["id"] and e["pos"].distance_to(target["pos"]) < 145:
						_hurt(e,_skill_value(id,44),GOLD)
				for ally in heroes:
					if ally["hp"] > 0: ally["hp"] = mini(ally["max_hp"],ally["hp"]+_skill_value(id,22))
			else:
				if target["hp"] > 0: _hurt(target,_skill_value(id,64),color)
		9:
			for ally in heroes:
				if ally["hp"] > 0:
					ally["shield"] = mini(_skill_value(id,230),ally["shield"]+_skill_value(id,95))
					_fx("ward",ally["pos"],ally["pos"]+Vector2(0,-72),GOLD,0.8)
		11:
			if target.is_empty(): return
			h["pos"].x = maxf(h["pos"].x,minf(target["pos"].x-76,camera_x+930))
			h["pos"].y = target["pos"].y
			h["evade"] = 1.4
			_fx("slash",h["pos"],target["pos"]+Vector2(0,-75),color,0.5)
			_hurt(target,_skill_value(id,88),color)
		12:
			if not target.is_empty(): _launch(h,target,_skill_value(id,92),"vine",Color("#a6ff70"),id)
		13:
			for ally in heroes:
				var down: bool = ally["hp"] <= 0
				var amount := mini(_skill_value(id,70),ally["max_hp"]-ally["hp"])
				ally["hp"] += amount
				if down and amount > 0:
					ally["dead_time"] = 0
					ally["stun"] = 0
					Fighter.state(ally,"revive")
				ally["regen_time"] = 4.0
				ally["regen_tick"] = 1.0
				ally["regen_amount"] = _skill_value(id,14)
				_fx("heal",ally["pos"],ally["pos"]+Vector2(0,-70),Color("#8fff70"),0.8)
		14:
			var available: Array[Dictionary] = []
			for e in enemies:
				if e["hp"] > 0 and h["pos"].distance_to(e["pos"]) <= SKILL_REACH[id]: available.append(e)
			for pellet in range(3):
				if available.is_empty(): break
				_launch(h,available[pellet%available.size()],_skill_value(id,38),"pellet",color,id)
		15:
			if not target.is_empty(): _launch(h,target,_skill_value(id,125),"grenade",Color("#ffa76f"),id)
		16: # Blade Storm: a red arc cuts the nearby enemy line.
			for e in enemies:
				if e.hp > 0 and h.pos.distance_to(e.pos) <= _skill_range(id) + 30:
					_hurt(e, _skill_value(id, 155), color)
					_fx("cleave", h.pos + Vector2(20,-65), e.pos + Vector2(0,-60), color, 0.65)
		18:
			if not target.is_empty(): _launch(h, target, _skill_value(id, 180), "ice_lance", color, id)
		20: # Holy Light heals living allies; Sanctuary owns revival.
			for ally in heroes:
				if ally.hp <= 0: continue
				var amount := mini(_skill_value(id, 105), ally.max_hp - ally.hp)
				ally.hp += amount
				if amount > 0: _float(ally.pos + Vector2(0,-100), "+%d" % amount, color)
				_fx("holy_light", ally.pos, ally.pos + Vector2(0,-70), color, 0.85)
		22:
			if target.is_empty() or h.pos.distance_to(target.pos) > _skill_range(id) + 30: return
			_hurt(target, _skill_value(id, 130), color)
			target.root = maxf(target.root, 0.5 if target.boss else 1.5)
			_fx("whip", h.pos + Vector2(20,-60), target.pos + Vector2(0,-65), color, 0.55)
		24:
			if not target.is_empty(): _launch(h,target,_skill_value(id,185),"sky_spear",color,id)
		26:
			if target.is_empty() or h.pos.distance_to(target.pos) > _skill_range(id)+30: return
			_hurt(target,_skill_value(id,165),color)
			_fx("meteor",h.pos+Vector2(25,-65),target.pos+Vector2(0,-60),color,0.55)
			for other in enemies:
				if other.hp > 0 and other.id != target.id and other.pos.distance_to(target.pos) < 155:
					_hurt(other,_skill_value(id,85),color)
		28:
			if not target.is_empty(): _launch(h,target,_skill_value(id,125),"acid_flask",color,id)
		30:
			if not target.is_empty():
				_launch(h,target,_skill_value(id,205),"piercing",color,id)
				projectiles.back().pierce_origin = h.pos

		32,33:
			if target.is_empty(): return
			if id == 33:
				h["pos"].x = clampf(target["pos"].x-118,camera_x+48,camera_x+1100)
				h["pos"].y = clampf(target["pos"].y,605,885)
				h["evade"] = 1.6
			if h["pos"].distance_to(target["pos"]) > _skill_range(id)+20: return
			_hurt(target,_skill_value(id,205 if id == 32 else 245),color)
			if id == 33:
				_fx("vault_impact",h["pos"]+Vector2(10,-70),target["pos"]+Vector2(0,-65),Color("#78e7ff"),0.35)
			else:
				_fx("lance",h["pos"]+Vector2(10,-70),target["pos"]+Vector2(0,-65),color,0.55)
			if id == 32:
				for e in enemies:
					if e["hp"] > 0 and e != target and e["pos"].distance_to(target["pos"]) < 150:
						_hurt(e,_skill_value(id,85),color)
		34,35,39:
			if target.is_empty(): return
			var radius := 190.0 if id == 35 else 155.0
			for e in enemies:
				if e["hp"] <= 0 or e["pos"].distance_to(target["pos"]) > radius or h["pos"].distance_to(e["pos"]) > _skill_range(id): continue
				_hurt(e,_skill_value(id,180 if id == 35 else (120 if id == 34 else 90)),color)
				if e["hp"] <= 0: continue
				if id == 35:
					e["stun"] = maxf(e["stun"],0.45 if e["boss"] else 1.25)
				else:
					e["root"] = maxf(e["root"],0.8 if e["boss"] else (3.0 if id == 39 else 2.2))
			_fx("snare" if id == 39 else "sigil",h["pos"]+Vector2(0,-65),target["pos"]+Vector2(0,-45),Color("#c58aff") if id == 35 else Color("#8be5ff"),0.85)
		36:
			for ally in heroes:
				var down: bool = ally["hp"] <= 0
				var amount := mini(_skill_value(id,165),ally["max_hp"]-ally["hp"])
				ally["hp"] += amount
				if down and amount > 0:
					ally["dead_time"] = 0
					ally["stun"] = 0
					ally["root"] = 0
					ally["skill"] = -1
					Fighter.state(ally,"revive")
				ally["regen_time"] = 4.0
				ally["regen_tick"] = 1.0
				ally["regen_amount"] = _skill_value(id,24)
				if amount > 0: _float(ally["pos"]+Vector2(0,-100),"+%d" % amount,color)
			_fx("healing_hymn",h.pos,h.pos,Color("#8ff9bd"),0.85)
			effects.back()["caster"] = h.id
		37:
			var bonus := 0.25 * (1.0 if practice_run else Progress.skill_power(id))
			for ally in heroes:
				if ally["hp"] <= 0: continue
				ally["valor_time"] = 6.0
				ally["valor_bonus"] = bonus
				_fx("music",ally["pos"],ally["pos"]+Vector2(0,-85),GOLD,1.0)
			_notice("VALOR ANTHEM • PARTY ATTACK +%d%%" % roundi(bonus*100),1.8)
		38:
			var available: Array[Dictionary] = []
			for e in enemies:
				if e["hp"] > 0 and h["pos"].distance_to(e["pos"]) <= _skill_range(id): available.append(e)
			available.sort_custom(func(a,b): return h["pos"].distance_squared_to(a["pos"]) < h["pos"].distance_squared_to(b["pos"]))
			for i in range(mini(3,available.size())):
				_launch(h,available[i],_skill_value(id,150),"arrow",color,id)
		40: # Broadside: a fast sabre strike and tightly bounded splash.
			if target.is_empty() or h.pos.distance_to(target.pos) > _skill_range(id)+30: return
			_hurt(target,_skill_value(id,240),color)
			_fx("cleave",h.pos+Vector2(15,-65),target.pos+Vector2(0,-65),color,0.55)
			for e in enemies:
				if e.hp > 0 and e.id != target.id and e.pos.distance_to(target.pos) < 145:
					_hurt(e,_skill_value(id,95),color)
		42:
			if not target.is_empty(): _launch(h,target,_skill_value(id,205),"bolt",color,id)
		44: # Lifeline owns revival; Pearl Mend only heals living allies.
			for ally in heroes:
				if ally.hp <= 0: continue
				var amount := mini(_skill_value(id,185),ally.max_hp-ally.hp)
				ally.hp += amount
				if amount > 0: _float(ally.pos+Vector2(0,-100),"+%d" % amount,color)
				_fx("pearl",ally.pos,ally.pos+Vector2(0,-70),color,0.85)
		46:
			if not target.is_empty(): _launch(h,target,_skill_value(id,285),"arrow",color,id)

func _auto_frost_cast() -> bool:
	for slot in range(heroes.size()):
		if heroes[slot]["hero_index"] == 18 and _party_max()-_party_hp() > _skill_value(36,80):
			if use_skill(slot,0,false): return true
	if road.phase == "travel": return false
	for slot in range(heroes.size()):
		if heroes[slot]["hero_index"] == 18 and heroes[slot].get("valor_time",0.0) <= 0:
			if use_skill(slot,1,false): return true
	for slot in [1,3,0,2]:
		if heroes[slot]["hero_index"] < Frost.HERO_OFFSET or heroes[slot]["hero_index"] >= Sunken.HERO_OFFSET or heroes[slot]["hero_index"] == 18: continue
		for skill in range(2):
			if use_skill(slot,skill,false): return true
	return false

func _auto_cast() -> void:
	if _auto_frost_cast(): return
	for slot in range(4):
		var roster: int = heroes[slot]["hero_index"]
		var healing_slot := 1 if roster == 6 else 0
		var heal_id: int = roster*2+healing_slot
		if roster in [2,6] and _party_max()-_party_hp() > _skill_value(heal_id,80) and use_skill(slot,healing_slot,false): return
	if road.phase == "travel": return
	var shields := 0
	for h in heroes: shields += h["shield"]
	if shields < 60:
		for slot in range(4):
			if heroes[slot]["hero_index"] in [2,4] and use_skill(slot,1,false): return
	for slot in [1,3,0,2]:
		if heroes[slot]["hero_index"] >= Frost.HERO_OFFSET: continue
		for skill in range(2):
			if heroes[slot]["hero_index"] in [2,4,6] and skill == 1: continue
			if use_skill(slot,skill,false): return

func _party_hp() -> int:
	var total := 0
	for h in heroes: total += h["hp"]
	return total
func _party_max() -> int:
	var total := 0
	for value in hero_max_hp: total += value
	return total
func _enemy_hp() -> int:
	var total := 0
	for e in enemies: total += e["hp"]
	return total

func _save_progress() -> void:
	if practice_run: return
	Progress.coins = clampi(coins,0,999999)
	Progress.gems = clampi(gems,0,99999)
	Progress.auto_enabled = auto_mode
	Progress.default_speed = speed
	Progress.save_progress()

func _finish_run(victory: bool) -> void:
	if report_sent: return
	report_sent = true
	if victory:
		run_stars = 1
		var all_standing := true
		for h in heroes:
			if h["hp"] <= 0: all_standing = false
		if all_standing:
			run_stars += 1
			if _party_hp() >= _party_max()*0.7: run_stars += 1
	battle_finished.emit(victory,{"stage":stage_id,"stars":run_stars,"seconds":battle_time})

func _screen(world: Vector2) -> Vector2:
	return world-Vector2(camera_x,0)

func _notice(value: String, duration: float = 1.0, priority: bool = false) -> void:
	if not priority and notice_priority > 0: return
	if priority: notice_priority = duration
	notice = value
	notice_time = duration


func _float(pos: Vector2, value: String, color: Color) -> void:
	# Combine hits landing together so multi-target skills remain readable.
	if value.begins_with("-"):
		for other in floaties:
			if other["origin"].distance_to(pos) < 6.0 and other["life"] > 0.65 and str(other["text"]).begins_with("-"):
				other["text"] = "-%d" % (str(other["text"]).substr(1).to_int() + value.substr(1).to_int())
				other["life"] = 0.9
				return
	var lift := 0.0
	for other in floaties:
		if other["pos"].distance_to(pos) < 70.0 and other["life"] > 0.3:
			lift += 24.0
	floaties.append({"origin": pos, "pos": pos - Vector2(0, minf(lift, 72.0)), "text": value, "color": color, "life": 0.9})


func _fx(kind: String, start: Vector2, end: Vector2, color: Color, duration: float = 0.6) -> void:
	effects.append({"kind": kind, "a": start, "b": end, "color": color, "life": duration, "total": duration})


func _skill_rect(hero: int, slot: int) -> Rect2:
	return Rect2(16 + hero * 214 + slot * 98, 1234, 89, 94)


func _shadow(foot: Vector2, radius: float) -> void:
	draw_set_transform(foot + Vector2(0, -3), 0.0, Vector2(1.0, 0.22))
	draw_circle(Vector2.ZERO, radius, Color(0.03, 0.03, 0.07, 0.4))
	draw_set_transform(Vector2.ZERO)


func _draw_shield(pos: Vector2, radius: float, color: Color) -> void:
	var points := PackedVector2Array([pos + Vector2(-radius * 0.58, -radius), pos + Vector2(radius * 0.58, -radius), pos + Vector2(radius * 0.65, 0), pos + Vector2(0, radius * 0.75), pos + Vector2(-radius * 0.65, 0), pos + Vector2(-radius * 0.58, -radius)])
	draw_polyline(points, color, 4.0)


func _badge(pos: Vector2, cloth: Color, skull: bool) -> void:
	var p := PackedVector2Array([pos + Vector2(-33, -42), pos + Vector2(33, -42), pos + Vector2(30, 20), pos + Vector2(0, 46), pos + Vector2(-30, 20)])
	draw_colored_polygon(p, cloth)
	p.append(p[0])
	draw_polyline(p, GOLD, 3)
	if skull:
		draw_circle(pos + Vector2(0, -13), 20, Color("#cecdd4"))
		draw_rect(Rect2(pos + Vector2(-12, 0), Vector2(24, 17)), Color("#cecdd4"))
		for x in [-10, 9]:
			draw_circle(pos + Vector2(x, -12), 5, NAVY)
		for x in [-7, 0, 7]:
			draw_line(pos + Vector2(x, 6), pos + Vector2(x, 16), NAVY, 3)
	else:
		var lion := PackedVector2Array([Vector2(-4, -26), Vector2(8, -29), Vector2(16, -21), Vector2(8, -13), Vector2(9, -5), Vector2(18, -9), Vector2(24, -7), Vector2(22, -1), Vector2(12, 2), Vector2(15, 14), Vector2(23, 21), Vector2(17, 24), Vector2(6, 16), Vector2(1, 5), Vector2(-1, 16), Vector2(-7, 27), Vector2(-18, 27), Vector2(-16, 22), Vector2(-8, 19), Vector2(-12, 4), Vector2(-16, -3), Vector2(-23, 0), Vector2(-27, -7), Vector2(-24, -11), Vector2(-14, -8), Vector2(-6, -17), Vector2(-9, -23)])
		for i in range(lion.size()):
			lion[i] += pos
		draw_colored_polygon(lion, GOLD)
		draw_arc(pos + Vector2(-15, -15), 13, -2.8, 1.6, 16, GOLD, 4)
		draw_rect(Rect2(pos + Vector2(7, -23), Vector2(3, 3)), NAVY)


func _draw_cards() -> void:
	for i in range(4):
		var x := 7.0 + i * 214.0
		var h: Dictionary = heroes[i]
		_frame(Rect2(x, 1064, 208, 328), GOLD)
		draw_rect(Rect2(x + 8, 1083, 88, 138), Color("#122642"))
		var portrait: Dictionary = Fighter.portrait(h["kind"])
		draw_texture_rect_region(portrait["texture"],Rect2(x + 9,1084,85,136),portrait["region"],Color.WHITE if h["hp"] > 0 else Color(0.4,0.4,0.5))
		_text(HERO_NAMES[h["hero_index"]], Vector2(x + 107, 1101), 14 if h.hero_index in [9,11] else (18 if h.hero_index >= 8 else 20), GOLD)
		_text("Lv. %d" % hero_levels[i], Vector2(x + 109, 1139), 20, PALE)
		_bar(Rect2(x + 108, 1150, 89, 18), h["hp"], hero_max_hp[i], Color("#51df3d"), true)
		_text("HP", Vector2(x + 108, 1194), 17, Color("#b3e8f9"))
		_text("%d/%d" % [h["hp"], hero_max_hp[i]], Vector2(x + 135, 1194), 13 if hero_max_hp[i] >= 1000 else 16, PALE)
		_text("MP", Vector2(x + 108, 1217), 17, Color("#6addff"))
		_text("%d/%d" % [floori(h["mp"]), hero_max_mp[i]], Vector2(x + 135, 1217), 16, PALE)
		for slot in range(2):
			var id: int = h["hero_index"] * 2 + slot
			var rect := _skill_rect(i, slot)
			_draw_skill_icon(id,rect)
			if h["hp"] <= 0:
				draw_rect(rect, Color(0, 0.02, 0.07, 0.73))
				_center("DOWN", Rect2(rect.position + Vector2(0, 28), Vector2(89, 35)), 22, PALE)
			elif h["cd"][slot] > 0:
				var fraction: float = h["cd"][slot] / COOLDOWN[id]
				draw_rect(Rect2(rect.position, Vector2(rect.size.x, rect.size.y * fraction)), Color(0.005, 0.015, 0.04, 0.76))
				_center(str(ceili(h["cd"][slot])), Rect2(rect.position + Vector2(0, 24), Vector2(89, 43)), 32, PALE)
			elif h["mp"] < COST[id]:
				draw_rect(rect, Color(0.01, 0.02, 0.08, 0.65))
				_center("LOW MP", Rect2(rect.position + Vector2(0, 28), Vector2(89, 35)), 18, Color("#83ddff"))
			draw_rect(Rect2(rect.end - Vector2(40, 21), Vector2(38, 19)), Color(0.01, 0.04, 0.12, 0.9))
			_center(str(int(COST[id])), Rect2(rect.end - Vector2(40, 24), Vector2(37, 22)), 17, Color("#7de9ff"))
			_center(SKILL_LINES[id][0], Rect2(rect.position.x - 2, 1336, 94, 28), 18 if h.hero_index >= 8 else 20, PALE)
			_center(SKILL_LINES[id][1], Rect2(rect.position.x - 2, 1362, 94, 24), 18 if h.hero_index >= 8 else 21, PALE)


func _draw_skill_icon(id: int, rect: Rect2) -> void:
	_frame(rect,GOLD)
	draw_texture_rect(Ui.SKILLS[id],rect.grow(-9),false)


func _frame(rect: Rect2, border: Color = GOLD, fill: Color = NAVY) -> void:
	draw_rect(rect, Color("#020810"))
	draw_rect(rect.grow(-4), border)
	draw_rect(rect.grow(-7), Color("#4d4137"))
	draw_rect(rect.grow(-10), fill)
	draw_rect(rect.grow(-13), Color(border.r, border.g, border.b, 0.36), false, 1)
	for pos in [rect.position + Vector2(8, 8), Vector2(rect.end.x - 8, rect.position.y + 8), rect.end - Vector2(8, 8), Vector2(rect.position.x + 8, rect.end.y - 8)]:
		draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -6), pos + Vector2(6, 0), pos + Vector2(0, 6), pos + Vector2(-6, 0)]), border)
		draw_rect(Rect2(pos - Vector2(2, 2), Vector2(4, 4)), NAVY)


func _bar(rect: Rect2, current: float, maximum: float, color: Color, framed: bool = false) -> void:
	draw_rect(rect.grow(3 if framed else 2), Color("#020608"))
	if framed:
		draw_rect(rect.grow(1), Color("#a6aba3"), false, 2)
	draw_rect(rect, Color("#17212b"))
	var width := maxf(0.0, (rect.size.x - 4) * clampf(current / maxf(1.0, maximum), 0.0, 1.0))
	draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(width, rect.size.y - 4)), color)
	if width > 0:
		draw_rect(Rect2(rect.position + Vector2(2, 2), Vector2(width, maxf(2, (rect.size.y - 4) * 0.28))), color.lightened(0.21))


func _number(value: int) -> String:
	var result := str(value)
	var index := result.length() - 3
	while index > 0:
		result = result.insert(index, ",")
		index -= 3
	return result


func _text(value: String, baseline: Vector2, size: int, color: Color, outline: int = 2) -> void:
	draw_string_outline(ThemeDB.fallback_font, baseline, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0.0, 0.0, 0.03, color.a))
	draw_string(ThemeDB.fallback_font, baseline, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _center(value: String, rect: Rect2, size: int, color: Color, outline: int = 2) -> void:
	var y := rect.position.y + (rect.size.y + size * 0.72) * 0.5
	draw_string_outline(ThemeDB.fallback_font, Vector2(rect.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, outline, Color(0.0, 0.0, 0.03, color.a))
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, color)


func _effect_foot(ally: Dictionary) -> Vector2:
	return _screen(ally.pos)

func _hymn_foot(ally: Dictionary) -> Vector2:
	var foot := _effect_foot(ally)
	if ally.skill == 33 and ally.state == "cast" and not ally.released:
		foot += _frost_motion(ally).ground_offset
	return foot

func _draw_healing_hymn(caster_id: int, elapsed: float, mint: Color) -> void:
	var bard := _find_unit(caster_id)
	if bard.is_empty(): return
	var harp := _hymn_foot(bard) + Vector2(0.19,-0.67)*float(bard.height)
	var gold := Color("#ffe89b",mint.a)
	for ally in heroes:
		if ally.hp <= 0: continue
		var foot := _hymn_foot(ally)
		if ally.id != caster_id and bard.hp > 0 and not Progress.reduce_motion:
			var string := PackedVector2Array()
			var end := foot + Vector2(0,-20)
			for step in range(13):
				var fraction := step/12.0
				var bend := sin(PI*fraction) * (14.0 + 9.0*sin(TAU*fraction - elapsed*5.0))
				string.append(harp.lerp(end,fraction) + Vector2(0,bend))
			draw_polyline(string,Color("#785727",mint.a*0.85),6)
			draw_polyline(string,gold,3)
		# Ground rings and crosses also carry the feedback by themselves in Reduce Motion.
		var ring := PackedVector2Array()
		for step in range(25):
			ring.append(foot + Vector2.from_angle(TAU*step/24.0)*Vector2(32,8))
		draw_polyline(ring,Color("#164d43",mint.a),6)
		draw_polyline(ring,mint,3)
		var cross := foot + Vector2(12,-13)
		draw_line(cross-Vector2(9,0),cross+Vector2(9,0),Color("#164d43",mint.a),10)
		draw_line(cross-Vector2(0,9),cross+Vector2(0,9),Color("#164d43",mint.a),10)
		draw_line(cross-Vector2(8,0),cross+Vector2(8,0),mint,6)
		draw_line(cross-Vector2(0,8),cross+Vector2(0,8),mint,6)

func _draw_effects() -> void:
	for fx in effects:
		var t: float = 1.0 - fx["life"] / fx["total"]
		var a: Vector2 = _screen(fx["a"])
		var b: Vector2 = _screen(fx["b"])
		var color: Color = fx["color"]
		color.a = minf(1.0, fx["life"] * 5.0)
		if Progress.reduce_motion and fx.kind in ["aegis_wing","meteor","chi_guard","acid","elixir","rifle","gale"]:
			t = 0.35
		var pos := a.lerp(b, minf(1.0, t * 1.6))
		match fx["kind"]:
			"vault_impact":
				var size := 14.0 if Progress.reduce_motion else lerpf(23.0,7.0,t)
				draw_line(a,b,Color("#183855",color.a),7)
				draw_line(a,b,color,4)
				draw_line(a.lerp(b,0.62),b,Color("#fff0b1",color.a),2)
				var spark := PackedVector2Array([b+Vector2.LEFT*size,b+Vector2(-4,-3),b+Vector2.UP*size*0.75,b+Vector2(4,-3),
					b+Vector2.RIGHT*size,b+Vector2(4,3),b+Vector2.DOWN*size*0.75,b+Vector2(-4,3)])
				draw_colored_polygon(spark,Color("#fff0b1",color.a))
			"healing_hymn":
				_draw_healing_hymn(fx.caster,t,color)
			"aegis_wing":
				for side in [-1.0,1.0]:
					for feather in range(5):
						var tip := b+Vector2(side*(32+feather*13),-42+feather*12)
						draw_line(b+Vector2(side*12,18),tip,Color(color,color.a*0.25),12)
						draw_line(b+Vector2(side*12,18),tip,color,4)
			"meteor", "chi_guard":
				draw_line(a,b,Color(color,color.a*0.25),23)
				draw_arc(b,27+t*30,0,TAU,28,color,5)
				draw_arc(b,37+t*38,0,TAU,28,Color(color,color.a*0.4),3)
				if fx.kind == "meteor": draw_circle(b,12*(1-t),PALE)
			"acid", "elixir":
				for drop in range(9):
					var seed := float(drop)*2.4
					var spot := b+Vector2(cos(seed)*(18+t*52),sin(seed)*(13+t*20)-t*22)
					draw_circle(spot,6+float(drop%3),Color(color,color.a*0.55))
					draw_circle(spot-Vector2(2,2),2,color)
			"rifle":
				draw_line(a,b,Color(color,color.a*0.2),15)
				draw_line(a,b,color,5)
				draw_line(a,b,Color(PALE,color.a),2)
			"suppress_fire":
				var normal := a.direction_to(b).orthogonal()
				var spread := minf(12.0, a.distance_to(b) * 0.10)
				for shot in range(-1, 2):
					var offset := normal * (spread * shot)
					var start := a + offset * 0.08
					var end := b + offset
					draw_line(start, end, Color(Color("#701c33"), color.a), 5)
					draw_line(start, end, color, 3)
					draw_line(start, end, Color(Color("#fff0bd"), color.a), 1)
				draw_rect(Rect2(a.round() - Vector2(3, 3), Vector2(6, 6)), Color(PALE, color.a))
			"cast_break":
				var radius := 19.0 if Progress.reduce_motion else lerpf(26.0, 12.0, t)
				for ray in range(4):
					var dir := Vector2.from_angle(0.45 + ray * PI * 0.5)
					var tip := b + dir * radius
					draw_line(b, tip, Color(Color("#532775"), color.a), 7)
					draw_line(b, tip, color, 4)
					draw_line(b, b + dir * radius * 0.55, Color(PALE, color.a), 2)
				draw_rect(Rect2(b.round() - Vector2(3, 3), Vector2(6, 6)), Color(PALE, color.a))
			"gale":
				for ring in range(4):
					var c := b+Vector2(sin(t*5+ring)*8,ring*20)
					draw_arc(c,18+ring*9,-0.4+t*3,PI*1.6+t*3,24,color,3)
			"holy_light":
				draw_arc(b, 47 + t * 18, 0, TAU, 32, color, 3)
				draw_arc(b, 54 + t * 18, 0, TAU, 32, Color(color, color.a * 0.3), 8)
				draw_rect(Rect2(b - Vector2(5,25), Vector2(10,50)), color)
				draw_rect(Rect2(b - Vector2(23,5), Vector2(46,10)), color)
				for j in range(6):
					var star := b + Vector2.from_angle(j * TAU / 6) * (55 + t * 22)
					draw_line(star-Vector2(0,5),star+Vector2(0,5),color,2)
					draw_line(star-Vector2(5,0),star+Vector2(5,0),color,2)
			"ice_burst":
				for j in range(6):
					var ray := Vector2.from_angle(j * TAU / 6)
					draw_line(b, b + ray * (32 + t * 40), color, 3)
					var point := b + ray * (23 + t * 25)
					draw_line(point, point - ray.rotated(0.7) * 14, color, 3)
					draw_line(point, point - ray.rotated(-0.7) * 14, color, 3)
			"whip":
				var rope := PackedVector2Array()
				for j in range(19):
					var f := j / 18.0
					rope.append(a.lerp(b, f) + Vector2(0, sin(f * TAU - t * 5) * 30 * sin(f * PI)))
				draw_polyline(rope, Color(color, color.a * 0.25), 9)
				draw_polyline(rope, color, 3)
			"fang":
				_draw_spirit_wolf(pos + Vector2(0,-35), color)
			"eruption":
				for j in range(5):
					var base := a + Vector2((j-2)*19,0)
					var height := (55 + 35 * sin(j*2.0)) * sin(t*PI)
					draw_colored_polygon(PackedVector2Array([base-Vector2(13,0),base+Vector2(0,-height),base+Vector2(13,0)]), color)
			"lance":
				var tip := a.lerp(b,minf(1.0,t*2.5))
				var dir := (b-a).normalized()
				draw_line(a,tip,Color(color,0.2*color.a),25)
				draw_line(a,tip,color,7)
				draw_line(a,tip,Color(PALE,color.a),2)
				draw_colored_polygon(PackedVector2Array([tip+dir*25,tip-dir*14+dir.orthogonal()*15,tip-dir*6,tip-dir*14-dir.orthogonal()*15]),color)
			"sigil", "frost", "snare", "tide":
				var radius := 42.0+t*30.0
				draw_arc(b,radius,0,TAU,36,color,3)
				draw_arc(b,radius*0.78,0,TAU,36,Color(color,0.5*color.a),2)
				for j in range(6):
					var spoke := Vector2.from_angle(j*TAU/6+t*0.4)
					if fx["kind"] == "snare":
						draw_colored_polygon(PackedVector2Array([b+spoke*radius,b+spoke*(radius+22)+spoke.orthogonal()*8,b+spoke*(radius+22)-spoke.orthogonal()*8]),color)
					else:
						draw_line(b,b+spoke*radius,color,3)
						draw_line(b+spoke*radius*0.6,b+spoke*radius*0.35+spoke.orthogonal()*12,color,2)
						draw_line(b+spoke*radius*0.6,b+spoke*radius*0.35-spoke.orthogonal()*12,color,2)
			"music":
				for j in range(4):
					var note := b+Vector2(-45+j*30,sin(j*1.4)*20-t*48)
					draw_circle(note,6,color)
					draw_line(note+Vector2(5,0),note+Vector2(5,-26),color,3)
					draw_line(note+Vector2(5,-26),note+Vector2(17,-21),color,4)
			"slash", "cleave":
				var center := a + Vector2(40, 0)
				var radius := 67.0 if fx["kind"] == "cleave" else 46.0
				draw_arc(center, radius, -1.3 + t * 0.8, 1.4 + t * 0.8, 26, Color(color.r, color.g, color.b, color.a * 0.24), 24.0)
				draw_arc(center, radius, -1.3 + t * 0.8, 1.4 + t * 0.8, 26, color, 8.0)
				draw_arc(center, radius - 5, -1.3 + t * 0.8, 1.4 + t * 0.8, 26, Color(1, 1, 0.8, color.a), 3.0)
			"arrow":
				var dir := (b - a).normalized()
				draw_line(pos - dir * 90, pos, Color(color.r, color.g, color.b, 0.25 * color.a), 10.0)
				draw_line(pos - dir * 57, pos, color, 3.0)
				draw_line(pos - dir * 24, pos, PALE, 3.0)
				draw_colored_polygon(PackedVector2Array([pos + dir * 10, pos - dir * 8 + dir.orthogonal() * 5, pos - dir * 8 - dir.orthogonal() * 5]), PALE)
			"bolt", "spark", "fireball", "dark":
				var radius := 21.0 if fx["kind"] == "fireball" else 13.0
				draw_line(a, pos, Color(color.r, color.g, color.b, color.a * 0.2), 12.0)
				draw_circle(pos, radius * 1.8, Color(color.r, color.g, color.b, color.a * 0.15))
				draw_circle(pos, radius, color)
				draw_circle(pos, radius * 0.5, Color(1, 1, 0.95, color.a))
				for j in range(5):
					var spark := pos + Vector2(sin(j * 1.7 + clock * 13), cos(j * 2.1 + clock * 9)) * (radius + 17)
					draw_rect(Rect2(spark, Vector2(4, 4)), color)
			"thunder":
				var pts := PackedVector2Array([a, a.lerp(b, 0.28) + Vector2(19, 0), a.lerp(b, 0.48) + Vector2(-18, 0), a.lerp(b, 0.7) + Vector2(14, 0), b])
				draw_polyline(pts, Color(color.r, color.g, color.b, color.a * 0.25), 19.0)
				draw_polyline(pts, color, 7.0)
				draw_polyline(pts, Color(1, 1, 1, color.a), 2.0)
			"heal", "pearl":
				for j in range(4):
					var center := b + Vector2(sin(j * 2.1) * 57, 50 - t * 65 + cos(j * 2.0) * 42)
					draw_rect(Rect2(center - Vector2(4, 14), Vector2(8, 28)), color)
					draw_rect(Rect2(center - Vector2(14, 4), Vector2(28, 8)), color)
			"ward":
				_draw_shield(b, 56 + t * 15, color)
			"impact":
				draw_arc(b, 8 + t * 25, 0, TAU, 16, color, 4)
			"enemy_hit":
				draw_line(b + Vector2(-19, -24), b + Vector2(19, 24), Color(1, 0.35, 0.3, color.a), 4.0)
	for f in floaties:
		if not Progress.show_damage:
			continue
		var pos: Vector2 = _screen(f["pos"]) + Vector2(0, -(0.9 - f["life"]) * 40.0)
		var color: Color = f["color"]
		color.a = minf(1.0, f["life"] * 2.0)
		_center(f["text"], Rect2(pos - Vector2(62, 20), Vector2(124, 40)), 30, color, 3)



func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode in [KEY_SPACE,KEY_ESCAPE]: _toggle_pause()
		elif event.keycode == KEY_A: auto_mode = not auto_mode
		elif event.keycode == KEY_F: speed = 2 if speed == 1 else 1
		elif event.keycode >= KEY_1 and event.keycode <= KEY_8:
			var id: int = event.keycode-KEY_1
			use_skill(id/2,id%2)
		elif event.keycode == KEY_ENTER: _primary_action()
		queue_redraw()
		return
	var pos := Vector2(-999,-999)
	if event is InputEventScreenTouch and event.pressed: pos = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT: pos = event.position
	else: return
	if Rect2(780,0,84,88).has_point(pos):
		_toggle_pause()
	elif paused:
		if Rect2(290,520,284,72).has_point(pos): paused = false
		elif managed_run and Rect2(290,615,284,72).has_point(pos):
			menu_requested.emit()
			return
	elif Rect2(16,1410,184,94).has_point(pos): auto_mode = not auto_mode
	elif Rect2(688,1410,162,94).has_point(pos): speed = 2 if speed == 1 else 1
	elif Rect2(255,1405,361,116).has_point(pos): _primary_action()
	elif state == "battle":
		for h in range(4):
			for slot in range(2):
				if _skill_rect(h,slot).grow(4).has_point(pos):
					use_skill(h,slot)
					queue_redraw()
					return
		var sorted := enemies.duplicate()
		sorted.sort_custom(func(a,b): return a["pos"].y > b["pos"].y)
		for e in sorted:
			if e["hp"] > 0 and _selection_rect(e).has_point(pos):
				selected_id = e["id"]
				_notice("FOCUS • " + (RoadStage.BOSSES[stage_id]["name"] if e["boss"] else str(e["kind"]).capitalize()),1)
				break
	queue_redraw()

func _primary_action() -> void:
	if state == "ready": start_battle()
	elif state in ["won","lost"]:
		if managed_run: menu_requested.emit()
		else: reset_game()

func _toggle_pause() -> void:
	if state in ["battle","finishing"]: paused = not paused
	queue_redraw()

func _draw() -> void:
	_draw_world()
	_draw_actors()
	_draw_projectiles()
	_draw_effects()
	World.draw_front(self,camera_x,Progress.STAGES[stage_id]["tint"],Rect2(0,0,864,949),stage_id)
	if stage_id >= Sunken.STAGE_OFFSET: World.draw_bubbles(self,clock,Progress.reduce_motion)
	elif stage_id >= Frost.STAGE_OFFSET: World.draw_snow(self,clock,Progress.reduce_motion)
	_draw_top()
	_draw_party_bar()
	_draw_cards()
	_draw_controls()
	if notice_time > 0 and state not in ["won","lost"]:
		var alpha := minf(1,notice_time*2)
		draw_rect(Rect2(74,283,716,47),Color(0.015,0.04,0.09,0.88*alpha))
		_center(notice,Rect2(85,289,694,35),21,Color(1,0.87,0.63,alpha))
	if state in ["won","lost"]: _draw_result()
	if paused:
		draw_rect(Rect2(0,82,864,866),Color(0,0.015,0.04,0.69))
		_frame(Rect2(213,370,438,376 if managed_run else 270),GOLD)
		_center("PAUSED",Rect2(240,405,384,54),42,GOLD)
		_center("The road can wait.",Rect2(241,470,382,34),23,PALE)
		_frame(Rect2(290,520,284,72),GOLD,Color("#17384d"))
		_center("RESUME",Rect2(295,535,274,39),29,GOLD)
		if managed_run:
			_frame(Rect2(290,615,284,72),GOLD)
			_center("RETURN TO CAMP",Rect2(295,630,274,39),24,PALE)
			_center("Practice • no rewards" if practice_run else "Earned coins are kept.",Rect2(231,703,400,28),20,PALE)

func _draw_world() -> void:
	var tint: Color = Progress.STAGES[stage_id]["tint"]
	World.draw_back(self,camera_x,tint,Rect2(0,0,864,949),stage_id)
	if road.fraction() > 0.87:
		var arena := Vector2(road.length+790-camera_x,773)
		draw_set_transform(arena,0,Vector2(1,0.28))
		draw_circle(Vector2.ZERO,168,Color(0.38,0.27,0.6,0.15))
		draw_arc(Vector2.ZERO,168,0,TAU,48,Color(0.83,0.65,0.96,0.35),3)
		draw_arc(Vector2.ZERO,146,0,TAU,48,Color(0.83,0.65,0.96,0.22),2)
		for i in range(8):
			var v := Vector2.from_angle(i*TAU/8)
			draw_line(v*148,v*174,Color(0.83,0.65,0.96,0.4),4)
		draw_set_transform(Vector2.ZERO)
	World.draw_hud_backdrop(self,stage_id)

func _frost_motion(u: Dictionary) -> Dictionary:
	var kind: String = u.get("skin",u["kind"])
	var walk_frames: int = Fighter.atlas[kind]["poses"]["walk"].size()
	var motion := FrostMotion.sample(u,clock,Progress.reduce_motion,walk_frames)
	if motion["vault_progress"] > 0:
		# Preview the existing Sky Vault landing; the release event still owns pos.
		var target := _find_unit(u["target"])
		if target.is_empty() or target["hp"] <= 0:
			target = _target(u,_skill_range(33))
		if not target.is_empty():
			var landing := Vector2(clampf(target["pos"].x-118,camera_x+48,camera_x+1100),clampf(target["pos"].y,605,885))
			motion["ground_offset"] = (landing-u["pos"])*motion["vault_progress"]
			motion["offset"] += motion["ground_offset"]
	return motion

func _draw_vault_trail(foot: Vector2, motion: Dictionary) -> void:
	var progress: float = motion.vault_progress
	if progress <= 0.02: return
	var path := PackedVector2Array()
	for step in range(17):
		var fraction := step/16.0
		var rise := FrostMotion.VAULT_HEIGHT*sin(PI*progress*fraction)
		path.append(foot + motion.ground_offset*fraction - Vector2(0,rise))
	draw_polyline(path,Color("#173f5e"),8)
	draw_polyline(path,Color("#58dafa"),5)
	draw_polyline(path,Color("#fff2b4"),2)
	for ray in [Vector2(-17,-12),Vector2(-6,-23),Vector2(14,-15)]:
		draw_line(foot,foot+ray,Color("#ffe89b"),3)

func _selection_rect(u: Dictionary) -> Rect2:
	# The legacy scene accepts target clicks. Artwork repairs must not change
	# which enemy an existing click selects, including overlapping silhouettes.
	var actor: Dictionary = Fighter.atlas[u.get("skin",u["kind"])]
	var reference: Dictionary = actor.get("visibility_reference",{})
	if reference.is_empty(): return _sprite_rect(u)
	var index := Fighter.frame(u,Progress.reduce_motion,reference.poses)
	var box: Array = actor.derivation.original_frames[index]
	var anchor: Array = actor.derivation.original_pivots[index]
	var scale_factor: float = u.height/float(reference.base_height)
	var pivot := Vector2(anchor[0],anchor[1])
	var local := Rect2(-pivot*scale_factor,Vector2(box[2],box[3])*scale_factor)
	var foot := _screen(u["pos"])
	if FrostMotion.applies(u):
		return FrostMotion.transform(foot,_frost_motion(u))*local
	return Rect2(foot+local.position,local.size)

func _sprite_rect(u: Dictionary) -> Rect2:
	var data: Dictionary = Fighter.sprite(u.get("skin",u["kind"]),Fighter.frame(u,Progress.reduce_motion))
	var source: Rect2 = data["region"]
	var scale_factor: float = u["height"]/data["base_height"]
	var foot := _screen(u["pos"])
	var pivot: Vector2 = data.get("pivot",Vector2(source.size.x*0.5,source.size.y))
	if FrostMotion.applies(u):
		return FrostMotion.transform(foot,_frost_motion(u))*Rect2(-pivot*scale_factor,source.size*scale_factor)
	return Rect2(foot-pivot*scale_factor,source.size*scale_factor)

func _draw_actors() -> void:
	var units := heroes+enemies
	units.sort_custom(func(a,b): return a["pos"].y < b["pos"].y)
	for u in units:
		var alive: bool = u["hp"] > 0
		if not u["hero"] and not alive and u["dead_time"] > 1.3: continue
		var pos := _screen(u["pos"])
		if pos.x < -250 or pos.x > 1130: continue
		var data: Dictionary = Fighter.sprite(u.get("skin",u["kind"]),Fighter.frame(u,Progress.reduce_motion))
		var rect := _sprite_rect(u)
		var winter := FrostMotion.applies(u)
		var motion := _frost_motion(u) if winter else {}
		var tint: Color = u.get("tint",Color.WHITE)
		if not alive:
			tint = Color(0.68,0.68,0.76,0.75 if u["hero"] else clampf(1.3-u["dead_time"],0,1))
		elif u["flash"] > 0: tint = tint.lightened(0.25)
		elif not winter and u["state"] == "idle" and not Progress.reduce_motion:
			rect.position.y += sin(clock*2.2+u["id"])*1.1
		var shadow_radius := 62.0 if u["boss"] else 39.0
		if winter:
			_shadow(pos+motion["ground_offset"],shadow_radius*motion["shadow_scale"])
			_draw_vault_trail(pos,motion)
		else:
			_shadow(pos,shadow_radius)
		if selected_id == u["id"] and alive:
			draw_set_transform(pos,0,Vector2(1,0.32))
			draw_arc(Vector2.ZERO,52,0,TAU,30,GOLD,4)
			draw_set_transform(Vector2.ZERO)
		if winter:
			var sprite_scale: float = u["height"]/data["base_height"]
			var local_rect := Rect2(-data["pivot"]*sprite_scale,data["region"].size*sprite_scale)
			draw_set_transform_matrix(FrostMotion.transform(pos,motion))
			draw_texture_rect_region(data["texture"],local_rect,data["region"],tint)
			draw_set_transform(Vector2.ZERO)
		else:
			Fighter.draw_sprite(self, data, rect, tint)
		if u["boss"] and not u.has("skin") and u["kind"] != "bone_king" and alive:
			var crown := pos+Vector2(0,-u["height"]-14)
			draw_colored_polygon(PackedVector2Array([crown+Vector2(-17,9),crown+Vector2(-22,-10),crown+Vector2(-7,0),crown+Vector2(0,-18),crown+Vector2(7,0),crown+Vector2(22,-10),crown+Vector2(17,9)]),GOLD)
		if alive and u["shield"] > 0: _draw_shield(pos+Vector2(0,-u["height"]*0.45),58,Color(1,0.85,0.4,0.6))
		if alive and not u["boss"]:
			_bar(Rect2(pos.x-35,pos.y-u["height"]-19,70,11),u["hp"],u["max_hp"],Color("#63e969") if u["hero"] else Color("#ed6170"))
		if alive and u["stun"] > 0:
			_center("STUN",Rect2(pos.x-42,pos.y-u["height"]-51,84,27),17,GOLD)
		if alive and u["root"] > 0:
			_center("ROOT",Rect2(pos.x-42,pos.y-u["height"]-50,84,26),17,Color("#acff76"))
		if alive and u["evade"] > 0:
			draw_arc(pos+Vector2(0,-u["height"]*0.5),u["height"]*0.45,0,TAU,30,Color("#b77dff"),3)
		if alive and u.get("valor_time",0.0) > 0:
			_center("ATK +%d%%" % roundi(u.get("valor_bonus",0.25)*100),Rect2(pos.x-48,pos.y-u["height"]-48,96,24),15,GOLD)
		if alive and u["boss"] and u["state"] == "special" and not u["released"]:
			for h in heroes:
				if h["hp"] > 0:
					var target := _screen(h["pos"])
					draw_set_transform(target,0,Vector2(1,0.28))
					draw_circle(Vector2.ZERO,53,Color(1,0.2,0.2,0.18))
					draw_arc(Vector2.ZERO,53,0,TAU,28,Color("#ff6b64"),3)
					draw_set_transform(Vector2.ZERO)

func _uses_projectile_mesh(_shot: Dictionary) -> bool:
	return false

func _draw_projectiles() -> void:
	for shot in projectiles:
		if _uses_projectile_mesh(shot): continue
		var pos := _screen(shot["pos"])
		var direction: Vector2 = (shot["aim"]-shot["pos"]).normalized()
		var color: Color = shot["color"]
		if shot.kind == "fang":
			_draw_spirit_wolf(pos, color)
		elif shot.kind in ["ice_lance","sky_spear"]:
			draw_line(pos-direction*95,pos,Color(color,0.25),18)
			var spear := PackedVector2Array([pos+direction*25,pos-direction*35+direction.orthogonal()*12,pos-direction*64,pos-direction*35-direction.orthogonal()*12])
			draw_colored_polygon(spear,color)
			draw_line(pos-direction*60,pos+direction*20,PALE,3)
		elif shot.kind == "acid_flask":
			draw_circle(pos,12,Color(color,0.35))
			draw_arc(pos,12,0,TAU,12,color,3)
			draw_rect(Rect2(pos+Vector2(-5,-20),Vector2(10,10)),color)
			draw_rect(Rect2(pos+Vector2(-6,-24),Vector2(12,5)),GOLD)
		elif shot.kind in ["piercing","storm"]:
			draw_line(pos-direction*95,pos,Color(color,0.25),14)
			draw_line(pos-direction*65,pos,color,5)
			draw_line(pos-direction*36,pos+direction*10,PALE,2)
		elif shot["kind"] in ["arrow","pellet"]:
			draw_line(pos-direction*64,pos,Color(color.r,color.g,color.b,0.22),8)
			draw_line(pos-direction*36,pos,Color("#d8b477"),3)
			draw_colored_polygon(PackedVector2Array([pos+direction*8,pos-direction*7+direction.orthogonal()*5,pos-direction*7-direction.orthogonal()*5]),PALE)
		else:
			var radius := 15.0 if shot["kind"] in ["fireball","grenade"] else 10.0
			draw_line(pos-direction*32,pos,Color(color.r,color.g,color.b,0.26),13)
			draw_circle(pos,radius*2,Color(color.r,color.g,color.b,0.18))
			draw_circle(pos,radius,color)
			draw_circle(pos,radius*0.44,PALE)

func _draw_spirit_wolf(pos: Vector2, color: Color) -> void:
	# Visual only: actual counter damage travels through the projectile system.
	var texture: Texture2D = Ui.EFFECTS["spirit_wolf"]
	var size := texture.get_size()
	var scale_factor := 196.0 / size.x
	draw_texture_rect(texture, Rect2(pos-Vector2(98,size.y*scale_factor*0.68),size*scale_factor),false,Color(1,1,1,color.a))

func _route_status() -> String:
	var status := "ON THE ROAD"
	if state == "lost": status = "PARTY DEFEATED"
	elif state == "won": status = "STAGE CLEARED"
	elif road.phase == "encounter": status = "ENCOUNTER %d / %d" % [wave, max_waves]
	elif road.phase == "boss": status = "BOSS BATTLE"
	return "PRACTICE • " + status if practice_run else status

func _draw_top() -> void:
	_frame(Rect2(10,7,477,74),Color("#b8bac0"),Color(0.02,0.045,0.09,0.94))
	_text("Ch. %d" % (stage_id+1),Vector2(28,35),25,GOLD)
	_text(Progress.STAGES[stage_id]["name"],Vector2(120,35),27,PALE)
	if stage_id >= 12:
		draw_line(Vector2(30,51), Vector2(30,65), PALE, 2)
		draw_colored_polygon(PackedVector2Array([Vector2(30,51),Vector2(40,54),Vector2(30,58)]), PALE)
		_text(Progress.STAGES[stage_id].description,Vector2(50,64),17,PALE)
	else:
		_text("⚑  Reach the end. Defeat the boss.",Vector2(28,64),23,PALE)
	_frame(Rect2(518,11,157,54),Color("#5a697d"))
	draw_circle(Vector2(541,38),13,Color("#ffc963"))
	draw_arc(Vector2(541,38),9,0,TAU,16,Color("#fff1a8"),2)
	_text(_number(coins),Vector2(563,48),20 if coins>=10000 else 25,PALE)
	_frame(Rect2(683,11,102,54),Color("#5a697d"))
	draw_colored_polygon(PackedVector2Array([Vector2(704,20),Vector2(715,37),Vector2(704,52),Vector2(694,37)]),Color("#54d4ff"))
	_text(str(gems),Vector2(724,48),18 if gems>=1000 else 25,PALE)
	_frame(Rect2(797,9,55,54),Color("#b8bac0"))
	for x in [814,831]: draw_rect(Rect2(x,23,7,25),PALE)
	_frame(Rect2(15,91,834,88),Color("#a59e8b"),Color(0.02,0.04,0.09,0.94))
	_text(_route_status(),Vector2(36,123),20,GOLD)
	_text("ROUTE  %d%%" % roundi(road.fraction()*100),Vector2(676,123),20,PALE)
	_bar(Rect2(39,139,752,16),road.distance,road.length,Color("#52afc8"))
	for i in range(road.markers.size()):
		var x: float = 39+road.markers[i]/road.length*752
		var color := GOLD if i < road.cleared else Color("#77839b")
		draw_colored_polygon(PackedVector2Array([Vector2(x,135),Vector2(x+6,147),Vector2(x,159),Vector2(x-6,147)]),color)
	var marker_x: float = 39+road.fraction()*752
	draw_circle(Vector2(marker_x,147),5,PALE)
	draw_circle(Vector2(816,145),12,GOLD if road.boss_defeated else Color("#ccbac1"))
	for x in [812,820]: draw_circle(Vector2(x,143),3,NAVY)
	draw_rect(Rect2(810,155,13,5),GOLD if road.boss_defeated else Color("#ccbac1"))
	if not boss.is_empty():
		_frame(Rect2(130,190,604,74),GOLD,Color(0.035,0.02,0.07,0.94))
		_center(RoadStage.BOSSES[stage_id]["name"],Rect2(151,199,562,26),23,GOLD)
		_bar(Rect2(154,236,556,13),boss["hp"],boss["max_hp"],Color("#d94466"))

func _draw_party_bar() -> void:
	_frame(Rect2(7,949,850,106),Color("#bdad8c"))
	_badge(Vector2(54,1000),Color("#1f4b7c"),false)
	_badge(Vector2(811,1000),Color("#8f303f"),true)
	_text("Our Party",Vector2(106,989),24,PALE)
	_text("Boss" if road.phase in ["boss","cleared"] else ("Road clear" if road.phase == "travel" else "Enemies"),Vector2(640,989),24,PALE)
	_bar(Rect2(102,1000,287,35),_party_hp(),_party_max(),Color("#48cb3a"),true)
	_bar(Rect2(477,1000,282,35),_enemy_hp(),wave_max_hp,Color("#d32f3c"),true)
	_center("%s / %s" % [_number(_party_hp()),_number(_party_max())],Rect2(106,1001,280,32),25,PALE)
	_center("ALL CLEAR" if road.phase == "travel" else "%s / %s" % [_number(_enemy_hp()),_number(wave_max_hp)],Rect2(481,1001,274,32),25,PALE)
	draw_line(Vector2(405,976),Vector2(456,1032),Color("#dce7ef"),8)
	draw_line(Vector2(459,976),Vector2(409,1032),Color("#dce7ef"),8)
	_center("VS",Rect2(402,978,60,47),31,GOLD,4)

func _draw_controls() -> void:
	_frame(Rect2(21,1420,164,74),GOLD,Color("#184346") if auto_mode else NAVY)
	_text("»",Vector2(37,1470),41,PALE)
	_text("Auto",Vector2(81,1467),29,PALE)
	draw_circle(Vector2(164,1436),4,Color("#90ff9c") if auto_mode else Color("#6a707a"))
	_frame(Rect2(268,1412,328,99),GOLD)
	_center("Brave Hearts" if stage_id >= Frost.STAGE_OFFSET else "Small Heroes",Rect2(277,1426,310,28),24,GOLD)
	var caption := "BEYOND THE LAST LIGHT" if stage_id >= Sunken.STAGE_OFFSET else ("SHINE BEYOND WINTER" if stage_id >= Frost.STAGE_OFFSET else "ADVANCING  ›")
	if state == "ready": caption = "START JOURNEY"
	elif state in ["won","lost"]: caption = "BACK TO CAMPAIGN" if managed_run else "PLAY AGAIN"
	elif road.phase == "encounter": caption = "FIGHTING THE HORDE"
	elif road.phase == "boss": caption = "DEFEAT THE BOSS"
	_center(caption,Rect2(277,1460,310,29),22,GOLD)
	_frame(Rect2(693,1420,151,74),GOLD,Color("#253d60") if speed==2 else NAVY)
	for x in [717,737]: draw_colored_polygon(PackedVector2Array([Vector2(x,1441),Vector2(x+17,1456),Vector2(x,1471)]),PALE)
	_text("×%d" % speed,Vector2(768,1468),28,PALE)

func _draw_result() -> void:
	var victory := state == "won"
	_frame(Rect2(104,364,656,241 if victory else 193),GOLD,Color(0.02,0.045,0.08,0.96))
	_center("BOSS DEFEATED" if victory else "THE PARTY HAS FALLEN",Rect2(120,386,624,48),36,GOLD)
	_center(result_reward if victory and not result_reward.is_empty() else ("The road is safe. A brighter tomorrow awaits." if victory else "Upgrade your heroes, and time your healing."),Rect2(120,449,624,41),23,PALE)
	if victory:
		_center("★".repeat(run_stars)+"☆".repeat(3-run_stars),Rect2(120,506,624,43),39,GOLD)
		_center("STAGE CLEARED",Rect2(120,560,624,26),20,Color("#a4ebad"))

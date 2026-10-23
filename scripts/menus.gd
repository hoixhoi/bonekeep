extends Node2D
## Portrait camp, campaign, hero training, and preferences.
const ART = preload("res://scripts/battle.gd")
const Fighter = preload("res://scripts/fighter.gd")
const ROAD = preload("res://scripts/road_stage.gd")
const World = preload("res://scripts/parallax_world.gd")
const REACTION_SCENE = preload("res://scenes/reaction_test.tscn")
const BATTLE_SCENE = preload("res://scenes/main.tscn")
const GOLD = Color("#e8c47c")
const PALE = Color("#f3edd6")
const MUTED = Color("#a4b3c6")
const NAVY = Color("#081526")
const GREEN = Color("#a4ebad")
const BLUE = Color("#80dfff")
const ROLES = ["VANGUARD • MELEE", "ARCANIST • MAGIC", "SUPPORT • HEALING", "MARKSMAN • RANGED", "DEFENDER • MELEE", "ASSASSIN • MELEE", "NATURE • SUPPORT", "MARKSMAN • RANGED"] + ART.Frost.ROLES
const HERO_NOTES = ["Break their line. Protect your party.", "Turn the tide with fire and lightning.", "Keep hope alive, one spell at a time.", "Every arrow finds its mark.", "Strike with light. Guard the entire party.", "Dash through the dark and strike twice.", "Bind enemies and renew your allies.", "Three shots or one explosive surprise."] + ART.Frost.HERO_NOTES
const SKILL_NOTES = [["Focused hit + splash", "Stun + personal shield"], ["Explosive area damage", "Horde damage + stun"], ["Party heal + revival", "Shield every living ally"], ["Arrows strike the horde", "Hit up to three enemies"], ["Holy damage + small heal", "Shield every living ally"], ["Two rapid strikes", "Blink strike + evasion"], ["Damage + root enemy", "Revive + healing over time"], ["Three ranged pellets", "Blast damage + splash"]] + ART.Frost.SKILL_NOTES
const SCREENS = ["home", "stages", "heroes", "options"]
const LABELS = ["Camp", "Campaign", "Heroes", "Options"]

var screen := "home"
var selected_hero := 0
var selected_stage := 0
var stage_modal := false
var party_modal := false
var selected_slot := 0
var stage_page := 0
var battle: Node2D
var run_complete_handled := false
var clock := 0.0
var toast := ""
var toast_time := 0.0


func _ready() -> void:
	selected_stage = 0
	stage_page = selected_stage / 6
	Progress.changed.connect(queue_redraw)
	queue_redraw()


func _process(delta: float) -> void:
	clock += delta
	toast_time = maxf(0, toast_time - delta)
	if screen != "battle":
		queue_redraw()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_instance_valid(battle):
			battle._save_progress()
		else:
			Progress.save_progress()


func show_page(page: String) -> void:
	if page not in SCREENS or is_instance_valid(battle):
		return
	screen = page
	stage_modal = false
	party_modal = false
	toast_time = 0
	queue_redraw()


func start_stage(stage: int, practice: bool = false) -> bool:
	if is_instance_valid(battle) or stage < 0 or stage >= Progress.STAGES.size():
		return false
	if practice and stage < 12: return false
	if not practice and not Progress.is_unlocked(stage):
		return false
	selected_stage = stage
	stage_page = stage / 6
	run_complete_handled = false
	stage_modal = false
	party_modal = false
	screen = "battle"
	battle = REACTION_SCENE.instantiate() if stage==0 else BATTLE_SCENE.instantiate()
	battle.stage_id = stage
	battle.managed_run = true
	battle.practice_run = practice
	battle.battle_finished.connect(_on_battle_finished)
	battle.menu_requested.connect(_return_from_battle)
	add_child(battle)
	if stage!=0: battle.start_battle()
	queue_redraw()
	return true


func _on_battle_finished(victory: bool, report: Dictionary) -> void:
	if run_complete_handled or not is_instance_valid(battle):
		return
	run_complete_handled = true
	if battle.practice_run:
		battle.result_reward = "Practice complete • campaign progress unchanged"
		battle.queue_redraw()
		return
	if victory:
		var reward := Progress.complete_stage(report["stage"], report["stars"])
		if not reward.is_empty():
			battle.coins = Progress.coins
			battle.gems = Progress.gems
			battle.result_reward = "%s  •  +%d coins  •  +%d gems" % ["First clear" if reward["first_clear"] else "Clear reward", reward["coins"], reward["gems"]]
			battle.queue_redraw()


func _return_from_battle() -> void:
	if not is_instance_valid(battle):
		return
	var finished: bool = battle.state in ["won", "lost"]
	battle._save_progress()
	battle.set_process(false)
	battle.set_process_input(false)
	battle.hide()
	battle.queue_free()
	battle = null
	screen = "stages" if finished else "home"
	stage_modal = false
	party_modal = false
	get_viewport().set_input_as_handled()
	queue_redraw()


func _input(event: InputEvent) -> void:
	if screen == "battle":
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			if party_modal:
				party_modal = false
			elif stage_modal:
				stage_modal = false
			else:
				show_page("home")
		elif event.keycode == KEY_ENTER and stage_modal:
			start_stage(selected_stage)
		queue_redraw()
		return
	var pos := Vector2(-999, -999)
	if event is InputEventScreenTouch and event.pressed:
		pos = event.position
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		pos = event.position
	else:
		return
	if party_modal:
		if Rect2(720,204,80,70).has_point(pos) or Rect2(125,1209,614,79).has_point(pos) or not Rect2(35,190,794,1144).has_point(pos):
			party_modal = false
		elif Rect2(55,331,754,187).has_point(pos):
			selected_slot = clampi(floori((pos.x-55)/188.5),0,3)
		else:
			for id in range(Progress.HERO_COUNT):
				if _party_hero_rect(id).has_point(pos):
					Progress.choose_hero(selected_slot,id)
					break
		queue_redraw()
		return
	if stage_modal:
		if Rect2(724, 257, 74, 72).has_point(pos) or not Rect2(55, 248, 754, 1040).has_point(pos):
			stage_modal = false
		elif Rect2(104, 1121, 656, 93).has_point(pos):
			if not start_stage(selected_stage):
				_notify("Clear the previous stage to unlock this battle.")
		queue_redraw()
		return
	for i in range(4):
		if _nav_rect(i).has_point(pos):
			show_page(SCREENS[i])
			return
	match screen:
		"home":
			if Rect2(52, 990, 460, 90).has_point(pos):
				start_stage(15,true)
			elif Rect2(530, 990, 278, 90).has_point(pos):
				selected_stage = 0
				stage_modal = true
			elif Rect2(30, 1144, 395, 172).has_point(pos):
				show_page("stages")
			elif Rect2(439, 1144, 395, 172).has_point(pos):
				show_page("heroes")
		"stages":
			for page in range(3):
				if _chapter_rect(page).has_point(pos): stage_page = page
			for i in range(stage_page * 6,mini((stage_page + 1) * 6,Progress.STAGES.size())):
				if _stage_rect(i).has_point(pos):
					selected_stage = i
					stage_modal = true
					break
		"heroes":
			for i in range(Progress.HERO_COUNT):
				if _hero_rect(i).has_point(pos):
					selected_hero = i
					toast_time = 0
			if Rect2(440, 764, 360, 78).has_point(pos):
				if Progress.hero_ranks[selected_hero] >= Progress.MAX_RANK:
					_notify("This hero has reached the maximum level.")
				elif Progress.upgrade_hero(selected_hero):
					_notify("%s reached level %d!" % [ART.HERO_NAMES[selected_hero], Progress.hero_level(selected_hero)])
				else:
					_notify("Need more coins? Replay a cleared stage.")
			for slot in range(2):
				if Rect2(49 + slot * 414, 1225, 352, 70).has_point(pos):
					var id := selected_hero * 2 + slot
					if Progress.skill_ranks[id] >= Progress.MAX_SKILL_RANK:
						_notify("This skill is fully mastered.")
					elif Progress.upgrade_skill(id):
						_notify(ART.SKILL_NAMES[id] + " upgraded!")
					else:
						_notify("Earn gems from first clears and better star scores.")
			if Rect2(28,1319,808,80).has_point(pos):
				party_modal = true
				selected_slot = 0
		"options":
			for i in range(4):
				if Rect2(28, 241 + i * 139, 808, 116).has_point(pos):
					match i:
						0: Progress.auto_enabled = not Progress.auto_enabled
						1: Progress.default_speed = 2 if Progress.default_speed == 1 else 1
						2: Progress.show_damage = not Progress.show_damage
						3: Progress.reduce_motion = not Progress.reduce_motion
					Progress.save_progress()
	queue_redraw()


func _notify(message: String) -> void:
	toast = message if Progress.last_save_error == OK else "Progress could not be saved. Check device storage."
	toast_time = 3.2
	queue_redraw()


func _draw() -> void:
	if screen == "battle":
		return
	draw_rect(Rect2(0, 0, 864, 1536), NAVY)
	var background_stage := stage_page*6 if screen == "stages" else (15 if selected_hero >= 8 and screen == "heroes" else 0)
	World.draw_preview(self,Rect2(0,0,864,1110),Color(0.58,0.68,0.83),360.0,background_stage)
	draw_texture_rect(World.floor_texture(background_stage),Rect2(0,1110,864,426),false,Color(0.45,0.53,0.67))
	draw_rect(Rect2(0, 0, 864, 1536), Color(0.01, 0.035, 0.09, 0.27 if screen == "home" else 0.74))
	match screen:
		"home": _draw_home()
		"stages": _draw_stages()
		"heroes": _draw_heroes()
		"options": _draw_options()
	_draw_header()
	_draw_nav()
	if stage_modal:
		_draw_stage_detail()
	if party_modal:
		_draw_party_picker()
	if toast_time > 0:
		_frame(Rect2(40, 1334, 784, 65), GOLD, Color("#173849"))
		_center(toast, Rect2(57, 1345, 750, 43), 23, PALE)


func _draw_header() -> void:
	_frame(Rect2(15, 14, 834, 91), Color("#a59a83"))
	var title: String = LABELS[SCREENS.find(screen)].to_upper()
	_text(title, Vector2(43, 73), 33, GOLD)
	_frame(Rect2(445, 31, 223, 56), Color("#5b6678"), Color("#101f33"))
	_coin(Vector2(475, 59), 14)
	_text(_number(Progress.coins), Vector2(500, 70), 27, PALE)
	_frame(Rect2(676, 31, 157, 56), Color("#5b6678"), Color("#101f33"))
	_gem(Vector2(702, 59), 15)
	_text(str(Progress.gems), Vector2(728, 70), 27, PALE)


func _draw_home() -> void:
	_center("SMALL HEROES", Rect2(30, 148, 804, 85), 69, GOLD, 4)
	_rule(265, "MAKE A BRIGHTER TOMORROW")
	var bob := sin(clock * 2) * 3 if not Progress.reduce_motion else 0.0
	# A larger party portrait turns the existing combat atlas into the camp cast.
	for slot in range(4):
		var i: int = Progress.party[slot]
		var foot: Vector2 = [Vector2(184, 656), Vector2(359, 621), Vector2(541, 623), Vector2(716, 658)][slot]
		foot.y += bob * (1 if slot % 2 == 0 else -1)
		_shadow(foot, 77)
		_actor(ART.HERO_KINDS[i], foot, 228,175)
	_frame(Rect2(30, 693, 804, 111), GOLD, Color(0.025, 0.07, 0.12, 0.94))
	for i in range(3):
		var x := 50 + i * 264
		var top: String = ["CAMPAIGN", "STARS EARNED", "PARTY LEVEL"][i]
		var value: String = ["%d / %d" % [Progress.cleared_stages(),Progress.STAGES.size()], "%d / %d" % [Progress.total_stars(),Progress.STAGES.size()*3], "%.1f" % Progress.party_level()][i]
		_center(top, Rect2(x, 710, 236, 26), 18, MUTED)
		_center(value, Rect2(x, 745, 236, 40), 31, GOLD)
		if i < 2:
			draw_line(Vector2(x + 250, 717), Vector2(x + 250, 782), Color("#4e4b47"), 1)
	_frame(Rect2(30, 831, 804, 281), GOLD, Color(0.025, 0.06, 0.105, 0.97))
	_center("NEW • CHAPTERS 13–18 • FOUR WINTER HEROES", Rect2(52, 853, 760, 30), 21, BLUE)
	_center("16  Frostfall Keep", Rect2(52, 899, 760, 48), 37, PALE)
	_center("Try the winter party • practice gives no rewards", Rect2(52, 952, 760, 25), 21, MUTED)
	_button(Rect2(52, 990, 460, 90), "TRY FROSTFALL  ›", true, true, 28)
	_button(Rect2(530, 990, 278, 90), "STAGE 1 TRIAL", true, false, 23)
	_frame(Rect2(30, 1144, 395, 172), GOLD)
	_nav_icon(1, Vector2(84, 1197), GOLD)
	_text("Choose a stage", Vector2(127, 1208), 27, PALE)
	_text("Explore eighteen stages", Vector2(61, 1265), 23, MUTED)
	_frame(Rect2(439, 1144, 395, 172), GOLD)
	_nav_icon(2, Vector2(493, 1197), GOLD)
	_text("Train your heroes", Vector2(535, 1208), 25, PALE)
	_text("Level up. Master your skills.", Vector2(469, 1265), 22, MUTED)
	_center("Four brave souls. One brighter tomorrow.  •  v" + Progress.RELEASE_VERSION, Rect2(30, 1341, 804, 31), 21, PALE)


func _stage_rect(id: int) -> Rect2:
	return Rect2(28, 307 + (id % 6) * 164, 808, 146)

func _chapter_rect(id: int) -> Rect2:
	return Rect2(28+id*274,226,260,66)

func _hero_rect(id: int) -> Rect2:
	return Rect2(28+(id%4)*207,129+floori(id/4.0)*63,187,58)

func _party_hero_rect(id: int) -> Rect2:
	return Rect2(43+(id%4)*194.5,591+floori(id/4.0)*171,185,161)


func _draw_stages() -> void:
	_text(["THE ROAD TO WINDRIDGE", "THE CRYSTAL CAVERNS", "FROSTFALL • THE FROZEN NORTH"][stage_page], Vector2(34, 165), 30, GOLD)
	_text("Clear each stage to open the road ahead.", Vector2(35, 211), 24, MUTED)
	for page in range(3):
		_button(_chapter_rect(page),["WINDRIDGE 1–6", "CAVERNS 7–12", "FROSTFALL 13–18"][page],true,stage_page==page,20)
	for i in range(stage_page * 6,mini((stage_page + 1) * 6,Progress.STAGES.size())):
		var rect := _stage_rect(i)
		var stage: Dictionary = Progress.STAGES[i]
		var unlocked := Progress.is_unlocked(i)
		var done := Progress.stars[i] > 0
		var border: Color = GOLD if unlocked else Color("#555d6d")
		_frame(rect, border, Color("#122b3a") if unlocked and not done else NAVY)
		World.draw_preview(self,Rect2(43,rect.position.y+15,163,116),stage["tint"] if unlocked else Color(0.34,0.4,0.5),360+i*140,i)
		draw_rect(Rect2(49, rect.position.y + 22, 58, 40), Color(0.01, 0.025, 0.06, 0.87))
		_center("%02d" % (i + 1), Rect2(49, rect.position.y + 21, 58, 38), 28, GOLD if unlocked else MUTED)
		_text(stage["region"], Vector2(228, rect.position.y + 35), 17, GOLD if unlocked else MUTED)
		_text(stage["name"], Vector2(228, rect.position.y + 74), 29, PALE if unlocked else MUTED)
		_text("%d fights + boss  •  Lv. %d" % [stage["waves"], stage["level"]], Vector2(229, rect.position.y + 114), 21, MUTED)
		if unlocked:
			_center("★".repeat(Progress.stars[i]) + "☆".repeat(3 - Progress.stars[i]), Rect2(654, rect.position.y + 24, 153, 43), 29, GOLD)
			_center("REPLAY  ›" if done else "BATTLE  ›", Rect2(650, rect.position.y + 89, 162, 29), 22, GREEN)
		else:
			_lock(Vector2(732, rect.position.y + 52), MUTED)
			_center("LOCKED", Rect2(655, rect.position.y + 93, 151, 27), 20, MUTED)
	_center("%d / %d stages cleared   •   ★ %d / %d" % [Progress.cleared_stages(),Progress.STAGES.size(),Progress.total_stars(),Progress.STAGES.size()*3], Rect2(28, 1320, 808, 42), 23, MUTED)


func _draw_stage_detail() -> void:
	var stage: Dictionary = Progress.STAGES[selected_stage]
	var unlocked := Progress.is_unlocked(selected_stage)
	var done := Progress.stars[selected_stage] > 0
	draw_rect(Rect2(0, 0, 864, 1536), Color(0, 0.012, 0.034, 0.84))
	_frame(Rect2(55, 248, 754, 1040), GOLD)
	World.draw_preview(self,Rect2(70,263,724,287),stage["tint"],360+selected_stage*140,selected_stage)
	draw_rect(Rect2(70, 435, 724, 115), Color(0.01, 0.025, 0.055, 0.8))
	_text("CHAPTER %02d  /  %s" % [selected_stage + 1, stage["region"]], Vector2(92, 465), 21, GOLD)
	_text(stage["name"], Vector2(92, 521), 41, PALE)
	_button(Rect2(724, 269, 62, 59), "×", true, false, 34)
	_center(stage["description"], Rect2(90, 576, 684, 39), 24, PALE)
	_center("%d ENCOUNTERS    •    RECOMMENDED LEVEL %d" % [stage["waves"], stage["level"]], Rect2(90, 635, 684, 38), 23, GOLD)
	_center("FINAL BOSS: " + ROAD.BOSSES[selected_stage]["name"], Rect2(90, 681, 684, 29), 22, GOLD)
	var kinds: Array[String] = []
	for id in stage["roster"]:
		var kind: String = ART.ENEMY_TYPES[id]
		if kind not in kinds:
			kinds.append(kind)
	var gap := minf(128, 650.0 / kinds.size())
	for i in range(kinds.size()):
		var x := 432 + (i - (kinds.size() - 1) * 0.5) * gap
		_actor(kinds[i], Vector2(x, 843), 95 if kinds[i] == "slime" else 117, 135)
		_center(kinds[i].capitalize(), Rect2(x - 69, 858, 138, 28), 17, MUTED)
	_rule(922, "REPLAY REWARD" if done else "FIRST CLEAR REWARD", 100, 664)
	_coin(Vector2(247, 974), 16)
	_text("+%d coins" % (roundi(stage["coins"] / 3.0) if done else stage["coins"]), Vector2(278, 985), 27, GOLD)
	_gem(Vector2(503, 974), 17)
	_text("Better stars" if done else "+%d gems" % stage["gems"], Vector2(534, 985), 27, BLUE)
	_center("Best:  " + "★".repeat(Progress.stars[selected_stage]) + "☆".repeat(3 - Progress.stars[selected_stage]), Rect2(100, 1021, 664, 40), 29, GOLD)
	_center("Clear • all heroes standing • at least 70% party HP", Rect2(94, 1071, 676, 26), 20, MUTED)
	_button(Rect2(104, 1121, 656, 93), "ENTER BATTLE  ›" if unlocked else "STAGE LOCKED", unlocked, true, 31)
	var hint := "Clear %s first." % Progress.STAGES[maxi(0, selected_stage - 1)]["name"]
	if unlocked:
			var names: PackedStringArray = []
			for id in Progress.party: names.append(ART.HERO_NAMES[id])
			hint = "Party: %s. Heroes enter fully restored." % ", ".join(names)
			if selected_stage==0: hint="Test party: Warrior, Wizard, Cleric, Ranger. Fixed stats."
	_center(hint, Rect2(92, 1231, 680, 27), 17 if selected_stage != 0 else 21, MUTED)


func _draw_heroes() -> void:
	for i in range(Progress.HERO_COUNT):
		var rect := _hero_rect(i)
		var x := rect.position.x
		var y := rect.position.y
		var chosen := i == selected_hero
		_frame(rect, GOLD if chosen else Color("#617188"), Color("#233951") if chosen else NAVY)
		_actor(ART.HERO_KINDS[i],Vector2(x+39,y+49),41,54)
		_center(ART.HERO_NAMES[i], Rect2(x + 65, y + 13, 115, 30), 17 if i == 9 else 20, GOLD if chosen else PALE)
	var hero := selected_hero
	var capped := Progress.hero_ranks[hero] >= Progress.MAX_RANK
	var hero_cost := Progress.hero_cost(hero)
	_frame(Rect2(28, 330, 808, 554), GOLD)
	_text(ART.HERO_NAMES[hero].to_upper(), Vector2(57, 390), 39, PALE)
	_text(ROLES[hero], Vector2(59, 426), 20, GOLD)
	_frame(Rect2(632, 355, 176, 69), Color("#697d91"), Color("#183346"))
	_center("LEVEL %d" % Progress.hero_level(hero), Rect2(639, 370, 162, 36), 27, GOLD)
	var foot := Vector2(230, 793)
	_shadow(foot, 117)
	_actor(ART.HERO_KINDS[hero], foot, 302, 354)
	var labels := ["MAX HP", "MAX MP", "ATTACK"]
	var values := [Progress.hero_hp(hero), int(Progress.hero_mp(hero)), Progress.hero_attack(hero)]
	var next := [Progress.hero_hp(hero, 1), int(Progress.hero_mp(hero, 1)), Progress.hero_attack(hero, 1)]
	_text("CURRENT", Vector2(565, 476), 17, MUTED)
	_text("NEXT", Vector2(727, 476), 17, GREEN)
	for i in range(3):
		var y := 525 + i * 71
		_text(labels[i], Vector2(439, y), 21, MUTED)
		_text(str(values[i]), Vector2(578, y), 28, PALE)
		_text("—" if capped else "›  " + str(next[i]), Vector2(691, y), 26, GREEN)
		if i < 2:
			draw_line(Vector2(439, y + 22), Vector2(793, y + 22), Color("#314052"), 1)
	_text("+5% base skill power per level", Vector2(440, 717), 21, MUTED)
	_text("UPGRADE TO LEVEL %d" % (Progress.hero_level(hero) + 1) if not capped else "MAXIMUM LEVEL REACHED", Vector2(442, 749), 19, GOLD)
	_button(Rect2(440, 764, 360, 78), "LEVEL UP  •  %s" % _number(hero_cost) if not capped else "MAX LEVEL", not capped and Progress.coins >= hero_cost, true, 26)
	if not capped:
		_coin(Vector2(769, 803), 11)
	_center(HERO_NOTES[hero], Rect2(55, 841, 755, 27), 21, MUTED)
	_rule(925, "MASTER YOUR SKILLS")
	for slot in range(2):
		var id := hero * 2 + slot
		var x := 28 + slot * 414
		var skill_capped := Progress.skill_ranks[id] >= Progress.MAX_SKILL_RANK
		var rank := Progress.skill_ranks[id]
		_frame(Rect2(x, 959, 394, 354), GOLD)
		_icon(id, Rect2(x + 22, 983, 105, 106))
		_text(ART.SKILL_NAMES[id], Vector2(x + 145, 1020), 22 if id >= 16 else 26, PALE)
		_text("RANK %d / %d" % [rank, Progress.MAX_SKILL_RANK], Vector2(x + 145, 1059), 20, GOLD)
		for j in range(Progress.MAX_SKILL_RANK):
			draw_rect(Rect2(x + 147 + j * 40, 1076, 29, 7), GOLD if j < rank else Color("#3a4859"))
		_center(SKILL_NOTES[hero][slot], Rect2(x + 20, 1110, 354, 29), 22, MUTED)
		_center("Power  %d%%" % roundi(Progress.skill_power(id) * 100) + ("  ›  %d%%" % roundi((Progress.skill_power(id) + 0.2) * 100) if not skill_capped else "  •  MAX"), Rect2(x + 20, 1156, 354, 35), 25, GREEN)
		_center("%d MP  •  %ds cooldown" % [ART.COST[id], ART.COOLDOWN[id]], Rect2(x + 20, 1192, 354, 26), 18, MUTED)
		_button(Rect2(x + 21, 1225, 352, 70), "UPGRADE  •  %d gems" % Progress.skill_cost(id) if not skill_capped else "MASTERED", not skill_capped and Progress.gems >= Progress.skill_cost(id), false, 24)
	_button(Rect2(28,1319,808,80),"CHOOSE YOUR PARTY  •  4 OF %d HEROES" % Progress.HERO_COUNT,true,true,24)


func _draw_party_picker() -> void:
	draw_rect(Rect2(0,0,864,1536),Color(0,0.01,0.035,0.88))
	_frame(Rect2(35,190,794,1144),GOLD,Color("#091a2f"))
	_center("CHOOSE YOUR PARTY",Rect2(66,210,725,55),37,GOLD)
	_button(Rect2(720,204,80,70),"×",true,false,35)
	_center("Choose a slot, then select a hero. Active heroes can swap.",Rect2(62,276,738,36),21,MUTED)
	for slot in range(4):
		var id: int = Progress.party[slot]
		var x := 55+slot*188
		_frame(Rect2(x,331,180,187),GOLD if selected_slot==slot else Color("#67778b"))
		_actor(ART.HERO_KINDS[id],Vector2(x+88,457),109,139)
		_center("%d • %s" % [slot+1,ART.HERO_NAMES[id]],Rect2(x+6,474,168,32),19,PALE)
	_center("ALL HEROES • TAP TO ASSIGN",Rect2(65,540,734,42),25,GOLD)
	for id in range(Progress.HERO_COUNT):
		var rect := _party_hero_rect(id)
		var x := rect.position.x
		var y := rect.position.y
		var active: bool = id in Progress.party
		_frame(rect,Color("#79e9af") if active else GOLD,Color("#193f46") if active else NAVY)
		_actor(ART.HERO_KINDS[id],Vector2(x+92,y+99),85,145)
		_center(ART.HERO_NAMES[id],Rect2(x+8,y+104,169,28),20,PALE)
		_center("ACTIVE" if active else "SELECT",Rect2(x+8,y+132,169,22),15,GREEN if active else GOLD)
	_center("Stage 1 uses its fixed trial party. Other stages use your four.",Rect2(70,1127,724,36),20,PALE)
	_button(Rect2(125,1209,614,79),"DONE",true,true,27)


func _draw_options() -> void:
	_text("MAKE YOURSELF AT HOME", Vector2(34, 171), 31, GOLD)
	_text("Your preferences are saved automatically.", Vector2(35, 210), 24, MUTED)
	var titles := ["Auto skills", "Battle speed", "Damage numbers", "Reduce idle motion"]
	var hints := ["Let your party choose when to cast.", "Start each battle at your preferred pace.", "Show floating damage and healing values.", "Reduce idle bobbing; keep action animations."]
	var values := ["ON" if Progress.auto_enabled else "OFF", "×%d" % Progress.default_speed, "ON" if Progress.show_damage else "OFF", "ON" if Progress.reduce_motion else "OFF"]
	var active := [Progress.auto_enabled, Progress.default_speed == 2, Progress.show_damage, Progress.reduce_motion]
	for i in range(4):
		var y := 241 + i * 139
		_frame(Rect2(28, y, 808, 116), Color("#768399"))
		_text(titles[i], Vector2(55, y + 44), 29, PALE)
		_text(hints[i], Vector2(55, y + 84), 22, MUTED)
		_button(Rect2(665, y + 22, 143, 72), values[i], true, active[i], 27)
	_frame(Rect2(28, 828, 808, 452), GOLD)
	_text("A FIELD GUIDE FOR SMALL HEROES", Vector2(56, 882), 28, GOLD)
	var guide := [
		["01", "Lead the charge", "Heroes walk and attack automatically. Defeat the boss."],
		["02", "Choose the right moment", "Tap enemies to focus; skills need MP, range and cooldown."],
		["03", "Keep your friends standing", "Heal revives allies. Shields absorb incoming damage."],
		["04", "Earn your stars", "Clear, keep all four alive, and finish with at least 70% HP."]
	]
	for i in range(4):
		var y := 933 + i * 84
		_center(guide[i][0], Rect2(56, y - 13, 47, 45), 26, GOLD)
		_text(guide[i][1], Vector2(124, y + 3), 24, PALE)
		_text(guide[i][2], Vector2(124, y + 33), 20, MUTED)
	_center("Progress saves on this device" if Progress.last_save_error == OK else "Progress could not be saved", Rect2(30, 1308, 804, 34), 23, GREEN if Progress.last_save_error == OK else Color("#ff9c8f"))
	_center("Small Heroes  •  Windridge Pass", Rect2(30, 1347, 804, 28), 20, MUTED)


func _nav_rect(id: int) -> Rect2:
	return Rect2(17 + id * 210, 1416, 199, 102)


func _draw_nav() -> void:
	draw_rect(Rect2(0, 1400, 864, 136), Color(0.015, 0.035, 0.07, 0.9))
	draw_line(Vector2(0, 1401), Vector2(864, 1401), Color("#76654a"), 2)
	for i in range(4):
		var rect := _nav_rect(i)
		var chosen: bool = screen == SCREENS[i]
		_frame(rect, GOLD if chosen else Color("#566278"), Color("#233e50") if chosen else NAVY)
		_nav_icon(i, Vector2(rect.get_center().x, 1448), GOLD if chosen else MUTED)
		_center(LABELS[i], Rect2(rect.position.x + 10, 1480, 179, 27), 23, GOLD if chosen else PALE)


func _nav_icon(id: int, pos: Vector2, color: Color) -> void:
	match id:
		0:
			draw_polyline(PackedVector2Array([pos + Vector2(-24, 17), pos + Vector2(0, -20), pos + Vector2(24, 17), pos + Vector2(-24, 17)]), color, 3)
			draw_polyline(PackedVector2Array([pos + Vector2(-8, 17), pos + Vector2(0, 0), pos + Vector2(8, 17)]), color, 3)
		1:
			draw_line(pos + Vector2(-13, 21), pos + Vector2(-13, -21), color, 3)
			draw_colored_polygon(PackedVector2Array([pos + Vector2(-11, -20), pos + Vector2(24, -20), pos + Vector2(15, -6), pos + Vector2(24, 4), pos + Vector2(-11, 4)]), color)
		2:
			draw_line(pos + Vector2(-17, 18), pos + Vector2(18, -19), color, 5)
			draw_line(pos + Vector2(-21, 2), pos + Vector2(-3, 19), color, 3)
			draw_polyline(PackedVector2Array([pos + Vector2(3, 1), pos + Vector2(23, 3), pos + Vector2(22, 17), pos + Vector2(12, 25), pos + Vector2(4, 17), pos + Vector2(3, 1)]), color, 3)
		3:
			draw_arc(pos, 14, 0, TAU, 24, color, 4)
			draw_circle(pos, 4, color)
			for i in range(8):
				var direction := Vector2.from_angle(i * TAU / 8)
				draw_line(pos + direction * 16, pos + direction * 22, color, 5)


func _actor(kind: String, foot: Vector2, height: float, max_width: float = 500) -> void:
	if kind not in ART.REGIONS:
		var data: Dictionary = Fighter.sprite(kind,0)
		var frame: Rect2 = data["region"]
		var fit_size := frame.size
		# Animation gutters preserve full poses; menu fitting uses the reviewed silhouette.
		if Fighter.atlas[kind].has("preview_bounds"):
			var bounds: Array = Fighter.atlas[kind]["preview_bounds"]
			fit_size = Vector2(bounds[2],bounds[3])
		var unit_scale := minf(height/fit_size.y,max_width/fit_size.x)
		var pivot: Vector2 = data["pivot"]
		draw_texture_rect_region(data["texture"],Rect2(foot-pivot*unit_scale,frame.size*unit_scale),frame)
		return
	var region: Rect2 = ART.REGIONS[kind]
	var scale_factor := minf(height / region.size.y, max_width / region.size.x)
	var size := region.size * scale_factor
	draw_texture_rect_region(ART.CHARACTERS, Rect2(foot - Vector2(size.x * 0.5, size.y), size), region)


func _icon(id: int, rect: Rect2) -> void:
	_frame(rect,GOLD)
	draw_texture_rect(ART.Ui.SKILLS[id],rect.grow(-9),false)


func _shadow(foot: Vector2, radius: float) -> void:
	draw_set_transform(foot, 0, Vector2(1, 0.22))
	draw_circle(Vector2.ZERO, radius, Color(0.005, 0.01, 0.035, 0.65))
	draw_set_transform(Vector2.ZERO)


func _coin(pos: Vector2, radius: float) -> void:
	draw_circle(pos, radius, Color("#a56b27"))
	draw_circle(pos, radius - 3, Color("#ffcd66"))
	draw_arc(pos, radius - 6, 0, TAU, 16, Color("#ffe9a5"), 2)


func _gem(pos: Vector2, radius: float) -> void:
	draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -radius), pos + Vector2(radius * 0.7, -radius * 0.4), pos + Vector2(radius * 0.7, radius * 0.4), pos + Vector2(0, radius), pos + Vector2(-radius * 0.7, radius * 0.4), pos + Vector2(-radius * 0.7, -radius * 0.4)]), Color("#10afff"))
	draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -radius), pos + Vector2(radius * 0.27, 0), pos + Vector2(0, radius * 0.8), pos + Vector2(-radius * 0.4, 0)]), Color("#97f1ff"))


func _lock(pos: Vector2, color: Color) -> void:
	draw_arc(pos + Vector2(0, -7), 10, PI, TAU, 16, color, 4)
	draw_rect(Rect2(pos + Vector2(-16, -7), Vector2(32, 27)), color)
	draw_circle(pos + Vector2(0, 3), 4, NAVY)
	draw_line(pos + Vector2(0, 4), pos + Vector2(0, 12), NAVY, 3)


func _rule(y: float, label: String, x: float = 50, width: float = 764) -> void:
	var text_width := ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var side := maxf(10, (width - text_width) * 0.5 - 24)
	draw_line(Vector2(x, y), Vector2(x + side, y), GOLD, 1)
	draw_line(Vector2(x + width - side, y), Vector2(x + width, y), GOLD, 1)
	_center(label, Rect2(x, y - 17, width, 34), 21, GOLD)


func _button(rect: Rect2, label: String, enabled: bool = true, primary: bool = false, size: int = 26) -> void:
	_frame(rect, GOLD if enabled else Color("#586676"), Color("#28584e") if enabled and primary else Color("#142d41"))
	_center(label, rect.grow(-13), size, PALE if enabled else MUTED)


func _frame(rect: Rect2, border: Color = GOLD, fill: Color = NAVY) -> void:
	draw_rect(rect, Color("#020810"))
	draw_rect(rect.grow(-4), border)
	draw_rect(rect.grow(-7), Color("#4d4137"))
	draw_rect(rect.grow(-10), fill)
	draw_rect(rect.grow(-13), Color(border.r, border.g, border.b, 0.3), false, 1)
	for pos in [rect.position + Vector2(8, 8), Vector2(rect.end.x - 8, rect.position.y + 8), rect.end - Vector2(8, 8), Vector2(rect.position.x + 8, rect.end.y - 8)]:
		draw_colored_polygon(PackedVector2Array([pos + Vector2(0, -6), pos + Vector2(6, 0), pos + Vector2(0, 6), pos + Vector2(-6, 0)]), border)
		draw_rect(Rect2(pos - Vector2(2, 2), Vector2(4, 4)), NAVY)


func _number(value: int) -> String:
	var result := str(value)
	var index := result.length() - 3
	while index > 0:
		result = result.insert(index, ",")
		index -= 3
	return result


func _text(value: String, baseline: Vector2, size: int, color: Color, outline: int = 2) -> void:
	draw_string_outline(ThemeDB.fallback_font, baseline, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, outline, Color(0, 0, 0.03, color.a))
	draw_string(ThemeDB.fallback_font, baseline, value, HORIZONTAL_ALIGNMENT_LEFT, -1, size, color)


func _center(value: String, rect: Rect2, size: int, color: Color, outline: int = 2) -> void:
	var y := rect.position.y + (rect.size.y + size * 0.72) * 0.5
	draw_string_outline(ThemeDB.fallback_font, Vector2(rect.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, outline, Color(0, 0, 0.03, color.a))
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, color)

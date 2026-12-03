extends Node2D
## Portrait camp, campaign, hero training, and preferences.
const ART = preload("res://scripts/battle.gd")
const CampParty = preload("res://scripts/camp_party.gd")
const Fighter = preload("res://scripts/fighter.gd")
const ROAD = preload("res://scripts/road_stage.gd")
const World = preload("res://scripts/parallax_world.gd")
const REACTIONS = preload("res://scripts/reaction_rules.gd")
const Frost = preload("res://scripts/frostfall_data.gd")
const CAMPAIGN_SCENE = preload("res://scenes/campaign_battle.tscn")
const TRIAL_SCENE = preload("res://scenes/reaction_test.tscn")
const GOLD = Color("#e8c47c")
const PALE = Color("#f3edd6")
const MUTED = Color("#a4b3c6")
const NAVY = Color("#081526")
const GREEN = Color("#a4ebad")
const BLUE = Color("#80dfff")
const ROLES = ["VANGUARD • MELEE", "ARCANIST • MAGIC", "SUPPORT • HEALING", "MARKSMAN • RANGED", "DEFENDER • MELEE", "ASSASSIN • MELEE", "NATURE • SUPPORT", "MARKSMAN • RANGED"] + ["VANGUARD • KATANA", "ARCANIST • FROST", "SUPPORT • HOLY LIGHT", "RANGER • SPIRIT BOND"] + ["VANGUARD • SKY SPEAR", "DEFENDER • MARTIAL ARTS", "SUPPORT • ALCHEMY", "MARKSMAN • PRECISION"] + Frost.ROLES
const SKILL_NOTES = [["Focused hit + splash", "Stun + personal shield"], ["Explosive area damage", "Horde damage + stun"], ["Party heal + revival", "Shield every living ally"], ["Arrows strike the horde", "Hit up to three enemies"], ["Holy damage + small heal", "Shield every living ally"], ["Two rapid strikes", "Blink strike + evasion"], ["Damage + root enemy", "Revive + healing over time"], ["Three ranged pellets", "Blast damage + splash"]] + [["Sweep nearby foes with a red arc", "Timed party guard"], ["Ice damage + frost root", "Interrupt + frost root"], ["Heal every living ally", "Heal / revive + protective shield"], ["Whip damage + short root", "Party dodge + spirit wolf counter"]] + [["Luminous spear projectile", "Timed wing-assisted party dodge"], ["Heavy strike + nearby impact", "Timed party guard"], ["Acid impact + corrosive splash", "Heal / revive the weakest ally"], ["Piercing rifle shot", "Interrupt casting + suppressive fire"]] + Frost.SKILL_NOTES
const RESPONSE_NOTES = ["Timed party damage reduction", "Interrupt casting + damage", "Heal / revive the weakest ally", "Timed party dodge"]
const SCREENS = ["home", "stages", "heroes", "options"]
const LABELS = ["Camp", "Campaign", "Heroes", "Options"]
const REGION_NAMES = ["WINDRIDGE", "CAVERNS", "INFERNO", "SKY RUINS", "FROSTFALL"]
const PARTY_PAGES = ["WINDRIDGE + CAVERNS", "INFERNO + SKY RUINS", "FROSTFALL"]
const CAMP_CONTINUE_RECT := Rect2(78, 925, 708, 94)
const CAMP_STAGES_RECT := Rect2(36, 1061, 389, 124)
const CAMP_HEROES_RECT := Rect2(439, 1061, 389, 124)
const HERO_FILTERS := ["All", "Vanguard", "Mage", "Cleric", "Ranger"]
const HERO_GROUPS := [
	[0, 4, 5, 8, 12, 13, 16], [1, 9, 17], [2, 6, 10, 14, 18], [3, 7, 11, 15, 19],
]
const HERO_SORT_OPTIONS := ["Roster", "Level", "Name"]
const HERO_FILTER_RECTS := [
	Rect2(24, 541, 90, 57), Rect2(120, 541, 164, 57), Rect2(290, 541, 123, 57),
	Rect2(419, 541, 127, 57), Rect2(552, 541, 144, 57), Rect2(702, 541, 137, 57),
]
const HERO_LEVEL_RECT := Rect2(44, 433, 265, 72)
const HERO_PARTY_RECT := Rect2(22, 1316, 820, 71)
const HERO_SKILL_PANEL := Rect2(92, 420, 680, 602)
const HERO_SKILL_CLOSE_RECT := Rect2(678, 447, 66, 66)
const HERO_SKILL_UPGRADE_RECT := Rect2(138, 897, 588, 88)
const PARTY_PANEL := Rect2(35, 173, 794, 1144)
const PARTY_CLOSE := Rect2(730, 191, 74, 74)
const PARTY_DONE := Rect2(125, 1200, 614, 94)

var screen := "home"
var selected_hero := 0
var selected_stage := 0
var stage_modal := false
var party_modal := false
var selected_slot := 0
var stage_page := 0
var hero_filter := 0
var hero_sort := 0
var hero_sort_open := false
var hero_skill_detail := -1
var party_page := 0
var battle: Node2D
var run_complete_handled := false
var clock := 0.0
var toast := ""
var toast_time := 0.0


func _ready() -> void:
	selected_stage = _home_stage()
	stage_page = selected_stage / 6
	Progress.changed.connect(queue_redraw)
	queue_redraw()


func _home_stage() -> int:
	return clampi(Progress.next_stage(), 0, Progress.STAGES.size() - 1)


func _background_stage() -> int:
	if screen == "stages": return stage_page * 6
	if screen == "heroes": return (selected_hero / 4) * 6
	return 0


func _region_tab_rect(page: int) -> Rect2:
	return Rect2(28 + page * 164, 263, 152, 73)


func _party_page_rect(page: int) -> Rect2:
	return Rect2(65+page*250,1120,234,60)


func _practice_rect() -> Rect2:
	return Rect2(36, 1262, 389, 88)


func _trial_rect() -> Rect2:
	return Rect2(439, 1262, 389, 88)


func _party_slot_rect(slot: int) -> Rect2:
	return Rect2(55 + slot * 188, 361, 180, 213)


func _roster_rect(hero: int) -> Rect2:
	# A full page has two rows. Give the four heroes on the last page taller cards.
	var single_row := ART.HERO_NAMES.size() - party_page * 8 <= 4
	var x := 49 + (hero % 4) * 193
	if single_row:
		return Rect2(x, 684, 185, 277)
	return Rect2(x, 659 + ((hero % 8) / 4) * 226, 185, 215)


func _hero_skill_slot(hero: int, display_slot: int) -> int:
	if hero >= Frost.HERO_OFFSET: return display_slot
	return REACTIONS.RESPONSE_SLOT[hero] if display_slot == 1 else 1 - REACTIONS.RESPONSE_SLOT[hero]


func _hero_skill_name(hero: int, display_slot: int) -> String:
	if display_slot == 1 and hero < 8:
		return REACTIONS.NAMES[REACTIONS.RESPONSES[hero]]
	return ART.SKILL_NAMES[hero * 2 + _hero_skill_slot(hero, display_slot)]


func _hero_filter_rect(index: int) -> Rect2:
	return HERO_FILTER_RECTS[index]


func _hero_card_rect(index: int) -> Rect2:
	return Rect2(22 + (index % 5) * 165, 611 + (index / 5) * 174, 159, 168)


func _hero_skill_rect(display_slot: int) -> Rect2:
	return Rect2(346 + display_slot * 241, 388, 234, 117)


func _hero_arrow_rect(direction: int) -> Rect2:
	return Rect2(9 if direction < 0 else 282, 263, 68, 88)


func _hero_sort_option_rect(index: int) -> Rect2:
	return Rect2(627, 601 + index * 80, 212, 80)


func _hero_sort_label() -> String:
	return ("Sort" if hero_sort == 0 else HERO_SORT_OPTIONS[hero_sort]) + " ▾"


func _visible_heroes() -> Array[int]:
	var heroes: Array[int] = []
	heroes.assign(range(ART.HERO_NAMES.size()) if hero_filter == 0 else HERO_GROUPS[hero_filter - 1])
	match hero_sort:
		1: heroes.sort_custom(_higher_level_first)
		2: heroes.sort_custom(func(a: int, b: int) -> bool: return ART.HERO_NAMES[a] < ART.HERO_NAMES[b])
	return heroes


func _higher_level_first(a: int, b: int) -> bool:
	var level_a := Progress.hero_level(a)
	var level_b := Progress.hero_level(b)
	return a < b if level_a == level_b else level_a > level_b


func _process(delta: float) -> void:
	clock += delta
	var had_toast := toast_time > 0
	toast_time = maxf(0, toast_time - delta)
	if screen != "battle" and (screen != "heroes" or (had_toast and toast_time == 0)):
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
	hero_sort_open = false
	hero_skill_detail = -1
	toast_time = 0
	queue_redraw()


func start_stage(stage: int, practice: bool = false) -> bool:
	if is_instance_valid(battle) or stage < 0 or stage >= Progress.STAGES.size():
		return false
	if practice and stage < Frost.STAGE_OFFSET: return false
	if not practice and not Progress.is_unlocked(stage):
		return false
	selected_stage = stage
	stage_page = stage / 6
	run_complete_handled = false
	stage_modal = false
	party_modal = false
	screen = "battle"
	battle = CAMPAIGN_SCENE.instantiate()
	battle.stage_id = stage
	battle.managed_run = true
	battle.practice_run = practice
	battle.battle_finished.connect(_on_battle_finished)
	battle.menu_requested.connect(_return_from_battle)
	add_child(battle)
	if practice: battle.start_battle()
	queue_redraw()
	return true


func start_trial() -> bool:
	if is_instance_valid(battle): return false
	selected_stage = 0
	stage_page = 0
	run_complete_handled = false
	stage_modal = false
	party_modal = false
	screen = "battle"
	battle = TRIAL_SCENE.instantiate()
	battle.stage_id = 0
	battle.managed_run = true
	battle.practice_run = true
	battle.battle_finished.connect(_on_battle_finished)
	battle.menu_requested.connect(_return_from_battle)
	add_child(battle)
	battle.start_battle()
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
			if hero_skill_detail >= 0:
				hero_skill_detail = -1
				toast_time = 0
			elif hero_sort_open:
				hero_sort_open = false
			elif party_modal:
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
	if hero_skill_detail >= 0:
		if HERO_SKILL_CLOSE_RECT.has_point(pos) or not HERO_SKILL_PANEL.has_point(pos):
			hero_skill_detail = -1
			toast_time = 0
		elif HERO_SKILL_UPGRADE_RECT.has_point(pos):
			_upgrade_selected_skill()
		queue_redraw()
		return
	if hero_sort_open:
		for i in range(HERO_SORT_OPTIONS.size()):
			if _hero_sort_option_rect(i).has_point(pos):
				hero_sort = i
				break
		hero_sort_open = false
		queue_redraw()
		return
	if party_modal:
		if PARTY_CLOSE.has_point(pos) or PARTY_DONE.has_point(pos) or not PARTY_PANEL.has_point(pos):
			party_modal = false
		else:
			for slot in range(Progress.party.size()):
				if _party_slot_rect(slot).has_point(pos):
					selected_slot = slot
			for page in range(PARTY_PAGES.size()):
				if _party_page_rect(page).has_point(pos):
					party_page = page
			for hero in range(party_page * 8, mini(party_page * 8 + 8, ART.HERO_NAMES.size())):
				if _roster_rect(hero).has_point(pos):
					Progress.choose_hero(selected_slot, hero)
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
			if _practice_rect().has_point(pos):
				start_stage(Frost.PRACTICE_STAGE,true)
			elif _trial_rect().has_point(pos):
				start_trial()
			elif CAMP_CONTINUE_RECT.has_point(pos):
				selected_stage = _home_stage()
				stage_page = selected_stage / 6
				stage_modal = true
			elif CAMP_STAGES_RECT.has_point(pos):
				show_page("stages")
			elif CAMP_HEROES_RECT.has_point(pos):
				show_page("heroes")
		"stages":
			for page in range(REGION_NAMES.size()):
				if _region_tab_rect(page).has_point(pos): stage_page = page
			for i in range(stage_page * 6,mini((stage_page + 1) * 6,Progress.STAGES.size())):
				if _stage_rect(i).has_point(pos):
					selected_stage = i
					stage_modal = true
					break
		"heroes":
			_handle_heroes_tap(pos)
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


func _handle_heroes_tap(pos: Vector2) -> void:
	if _hero_filter_rect(HERO_FILTERS.size()).has_point(pos):
		hero_sort_open = true
		toast_time = 0
		return
	for i in range(HERO_FILTERS.size()):
		if _hero_filter_rect(i).has_point(pos):
			hero_filter = i
			var matches := _visible_heroes()
			if selected_hero not in matches:
				selected_hero = matches[0]
			toast_time = 0
			return

	var heroes := _visible_heroes()
	for direction in [-1, 1]:
		if _hero_arrow_rect(direction).has_point(pos):
			var index := heroes.find(selected_hero)
			selected_hero = heroes[posmod(index + direction, heroes.size())]
			toast_time = 0
			return
	for i in range(heroes.size()):
		if _hero_card_rect(i).has_point(pos):
			selected_hero = heroes[i]
			toast_time = 0
			return

	if HERO_LEVEL_RECT.has_point(pos):
		if Progress.hero_ranks[selected_hero] >= Progress.MAX_RANK:
			_notify("This hero has reached the maximum level.")
		elif Progress.upgrade_hero(selected_hero):
			_notify("%s reached level %d!" % [ART.HERO_NAMES[selected_hero], Progress.hero_level(selected_hero)])
		else:
			_notify("Need more coins? Replay a cleared stage.")
		return
	for display_slot in range(2):
		if _hero_skill_rect(display_slot).has_point(pos):
			hero_skill_detail = display_slot
			toast_time = 0
			return
	if HERO_PARTY_RECT.has_point(pos):
		party_modal = true
		party_page = selected_hero / 8
		selected_slot = 0
		toast_time = 0


func _upgrade_selected_skill() -> void:
	var id := selected_hero * 2 + _hero_skill_slot(selected_hero, hero_skill_detail)
	if Progress.skill_ranks[id] >= Progress.MAX_SKILL_RANK:
		_notify("This skill is fully mastered.")
	elif Progress.upgrade_skill(id):
		_notify(_hero_skill_name(selected_hero, hero_skill_detail) + " upgraded!")
	else:
		_notify("Earn gems from first clears and better star scores.")


func _notify(message: String) -> void:
	toast = message if Progress.last_save_error == OK else "Progress could not be saved. Check device storage."
	toast_time = 3.2
	queue_redraw()


func _draw() -> void:
	if screen == "battle":
		return
	draw_rect(Rect2(0, 0, 864, 1536), NAVY)
	var stage := _background_stage()
	if screen == "home":
		World.draw_preview(self, Rect2(0, 0, 864, 970), Color("#a2b5cd"), 360.0, stage)
		draw_texture_rect(World.floor_texture(stage), Rect2(0, 970, 864, 566), false, Color("#293448"))
	elif screen == "stages":
		World.draw_preview(self, Rect2(0, 87, 864, 251), Color(0.59, 0.69, 0.84), 360.0, stage)
		draw_rect(Rect2(0, 87, 864, 251), Color("#07152899"))
	else:
		World.draw_preview(self, Rect2(0, 0, 864, 1110), Color(0.58, 0.68, 0.83), 360.0, stage)
		draw_texture_rect(World.floor_texture(stage), Rect2(0, 1110, 864, 426), false, Color(0.45, 0.53, 0.67))
		draw_rect(Rect2(0, 0, 864, 1536), Color(0.01, 0.035, 0.09, 0.74))
	match screen:
		"home": _draw_home()
		"stages": _draw_stages()
		"heroes": _draw_heroes()
		"options": _draw_options()
	_draw_header()
	_draw_nav()
	if hero_sort_open:
		for i in range(HERO_SORT_OPTIONS.size()):
			var rect := _hero_sort_option_rect(i)
			_hero_frame(rect, GOLD if i == hero_sort else MUTED, Color("#28584e") if i == hero_sort else NAVY)
			_center(HERO_SORT_OPTIONS[i], rect.grow(-8), 25, PALE)
	if hero_skill_detail >= 0:
		_draw_hero_skill_detail()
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
	if screen == "heroes":
		_text("%d / %d" % [_visible_heroes().size(), ART.HERO_NAMES.size()], Vector2(205, 71), 25, MUTED)
	_frame(Rect2(445, 31, 223, 56), Color("#5b6678"), Color("#101f33"))
	_coin(Vector2(475, 59), 14)
	_text(_number(Progress.coins), Vector2(500, 70), 27, PALE)
	_frame(Rect2(676, 31, 157, 56), Color("#5b6678"), Color("#101f33"))
	_gem(Vector2(702, 59), 15)
	_text(str(Progress.gems), Vector2(728, 70), 27, PALE)


func _draw_home() -> void:
	draw_texture(ART.Ui.CAMP_COURTYARD, Vector2(0, 105))
	_center("SMALL HEROES", Rect2(30, 118, 804, 95), 70, GOLD, 4)
	_rule(237, "MAKE A BRIGHTER TOMORROW", 62, 740)
	CampParty.draw(self, Progress.party, 0.0 if Progress.reduce_motion else sin(clock * 2))
	_frame(Rect2(36, 620, 792, 116), GOLD)
	for i in range(3):
		var x := 50 + i * 264
		var top: String = ["CAMPAIGN", "STARS EARNED", "PARTY LEVEL"][i]
		var value: String = ["%d / %d" % [Progress.cleared_stages(),Progress.STAGES.size()], "%d / %d" % [Progress.total_stars(),Progress.STAGES.size()*3], "%.1f" % Progress.party_level()][i]
		_center(top, Rect2(x, 636, 236, 28), 21, PALE)
		_center(value, Rect2(x, 667, 236, 52), 38, GOLD)
		if i < 2:
			draw_line(Vector2(x + 250, 640), Vector2(x + 250, 715), Color("#786b55"), 2)
	var home_stage := _home_stage()
	var stage: Dictionary = Progress.STAGES[home_stage]
	var campaign_complete := Progress.cleared_stages() == Progress.STAGES.size()
	_frame(Rect2(36, 754, 792, 289), GOLD)
	var preview := Rect2(65, 777, 273, 130)
	World.draw_preview(self, preview, stage["tint"], 360 + home_stage * 140, home_stage)
	draw_rect(preview, Color("#58667b"), false, 2)
	_text("CAMPAIGN COMPLETE" if campaign_complete else "NEXT DESTINATION", Vector2(365, 807), 22, GOLD)
	var title_size := 37
	while title_size > 20 and ThemeDB.fallback_font.get_string_size(stage["name"], HORIZONTAL_ALIGNMENT_LEFT, -1, title_size).x > 430:
		title_size -= 1
	_text(stage["name"], Vector2(365, 855), title_size, PALE)
	_text("Chapter %d  •  Lv. %d" % [home_stage + 1, stage["level"]], Vector2(365, 895), 28, MUTED)
	_button(CAMP_CONTINUE_RECT, "REPLAY FINAL STAGE  ›" if campaign_complete else "CONTINUE CAMPAIGN  ›", true, true, 34)
	_frame(CAMP_STAGES_RECT, GOLD)
	_nav_icon(1, Vector2(82, 1104), GOLD)
	_text("Choose a stage", Vector2(125, 1115), 29, PALE)
	_text("Explore %d stages" % Progress.STAGES.size(), Vector2(125, 1154), 23, MUTED)
	_frame(CAMP_HEROES_RECT, GOLD)
	_nav_icon(2, Vector2(482, 1104), GOLD)
	_text("Train your heroes", Vector2(521, 1115), 28, PALE)
	_text("Level up. Master your skills.", Vector2(470, 1154), 23, MUTED)
	_rule(1225, "PRACTICE • NO REWARDS", 40, 784)
	_button(_practice_rect(), "TRY FROSTFALL", true, true, 29)
	_button(_trial_rect(), "STAGE 1 TRIAL", true, true, 29)


func _stage_rect(id: int) -> Rect2:
	return Rect2(28, 352 + (id % 6) * 159, 808, 144)


func _draw_stages() -> void:
	_center(REGION_NAMES[stage_page].capitalize(), Rect2(32, 110, 800, 83), 68, GOLD, 5)
	_center("Chapters %d–%d" % [stage_page * 6 + 1, mini((stage_page + 1) * 6, Progress.STAGES.size())], Rect2(32, 192, 800, 56), 37, PALE, 4)
	for page in range(REGION_NAMES.size()):
		var tab := _region_tab_rect(page)
		var selected := stage_page == page
		_frame(tab, GOLD if selected else Color("#708297"), Color("#20594d") if selected else NAVY)
		_center(REGION_NAMES[page].capitalize(), tab.grow(-10), 24, PALE)
		if selected:
			draw_rect(Rect2(tab.position.x + 14, tab.end.y - 10, tab.size.x - 28, 6), GOLD)
	for i in range(stage_page * 6,mini((stage_page + 1) * 6,Progress.STAGES.size())):
		var rect := _stage_rect(i)
		var stage: Dictionary = Progress.STAGES[i]
		var unlocked := Progress.is_unlocked(i)
		var done := Progress.stars[i] > 0
		_frame(rect, GOLD if unlocked else Color("#8c897b"), Color("#112a3d") if unlocked and not done else NAVY)
		World.draw_preview(self, Rect2(43, rect.position.y + 12, 194, 120), stage["tint"] if unlocked else Color(0.66, 0.72, 0.81), 360 + i * 140, i)
		draw_rect(Rect2(49, rect.position.y + 22, 58, 40), Color(0.01, 0.025, 0.06, 0.87))
		_center("%02d" % (i + 1), Rect2(49, rect.position.y + 21, 58, 38), 28, GOLD if unlocked else MUTED)
		_text(stage["region"], Vector2(256, rect.position.y + 35), 19, GOLD)
		_text(stage["name"], Vector2(256, rect.position.y + 80), 32, PALE)
		_text("%d fights + boss  •  Lv. %d" % [stage["waves"], stage["level"]], Vector2(256, rect.position.y + 116), 23, MUTED)
		if done:
			_center("★".repeat(Progress.stars[i]) + "☆".repeat(3 - Progress.stars[i]), Rect2(654, rect.position.y + 29, 153, 57), 38, GOLD)
			_center("Replay", Rect2(655, rect.position.y + 87, 151, 31), 22, PALE)
		elif unlocked:
			_button(Rect2(650, rect.position.y + 34, 163, 75), "BATTLE", true, true, 27)
		else:
			_lock(Vector2(731, rect.position.y + 59), GOLD)
			_center("Locked", Rect2(655, rect.position.y + 88, 151, 31), 22, MUTED)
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
		hint = "Party: %s • Full HP / MP" % ", ".join(names)
	_center(hint, Rect2(92, 1231, 680, 27), 21, MUTED)


func _draw_heroes() -> void:
	_draw_hero_summary(selected_hero)
	for i in range(HERO_FILTERS.size() + 1):
		var rect := _hero_filter_rect(i)
		var active := i == hero_filter
		_hero_frame(rect, GOLD if active else Color("#617188"), Color("#28584e") if active else NAVY)
		var label: String = HERO_FILTERS[i] if i < HERO_FILTERS.size() else _hero_sort_label()
		_center(label, rect.grow(-8), 22, PALE)
	var heroes := _visible_heroes()
	for index in range(heroes.size()):
		_draw_hero_card(heroes[index], _hero_card_rect(index))
	_button(HERO_PARTY_RECT, "CHOOSE YOUR PARTY   •   %d OF %d HEROES" % [Progress.party.size(), ART.HERO_NAMES.size()], true, true, 25)


func _draw_hero_summary(hero: int) -> void:
	_frame(Rect2(17, 113, 830, 417), GOLD)
	_shadow(Vector2(179, 387), 99)
	CampParty.draw_hero(self, hero, Rect2(57, 165, 245, 224))
	for direction in [-1, 1]:
		var tip := _hero_arrow_rect(direction).get_center()
		draw_colored_polygon(PackedVector2Array([tip + Vector2(direction * 8, 0),
				tip + Vector2(-direction * 7, -11), tip + Vector2(-direction * 7, 11)]), GOLD)
	var capped := Progress.hero_ranks[hero] >= Progress.MAX_RANK
	var cost := Progress.hero_cost(hero)
	if capped:
		_button(HERO_LEVEL_RECT, "MAX LEVEL", false, false, 25)
	else:
		var affordable := Progress.coins >= cost
		_frame(HERO_LEVEL_RECT, GOLD if affordable else Color("#586676"), Color("#28584e") if affordable else Color("#142d41"))
		_text("Level Up", Vector2(68, 478), 27, PALE if affordable else MUTED)
		_coin(Vector2(211, 469), 11)
		_hero_fitted_text(_number(cost), Vector2(230, 477), 68, 25, PALE if affordable else MUTED)

	draw_line(Vector2(334, 145), Vector2(334, 499), Color("#314052"), 2)
	_hero_fitted_text(ART.HERO_NAMES[hero].to_upper(), Vector2(355, 171), 313, 38, PALE)
	_text(ROLES[hero], Vector2(356, 201), 21, GOLD)
	_hero_frame(Rect2(679, 135, 140, 52), Color("#617188"), Color("#183346"))
	_center("LEVEL %d" % Progress.hero_level(hero), Rect2(686, 141, 126, 39), 22, GOLD)
	var labels := ["Max HP", "Max MP", "Attack"]
	var current := [Progress.hero_hp(hero), int(Progress.hero_mp(hero)), Progress.hero_attack(hero)]
	var next := [Progress.hero_hp(hero, 1), int(Progress.hero_mp(hero, 1)), Progress.hero_attack(hero, 1)]
	for i in range(labels.size()):
		var y := 240 + i * 36
		_text(labels[i], Vector2(357, y), 23, MUTED)
		_center(str(current[i]), Rect2(577, y - 25, 79, 32), 25, PALE)
		if not capped:
			_center("›", Rect2(677, y - 26, 28, 32), 27, GREEN)
		_center("—" if capped else str(next[i]), Rect2(731, y - 25, 76, 32), 25, MUTED if capped else GREEN)
		draw_line(Vector2(356, y + 9), Vector2(810, y + 9), Color("#314052"), 1)
	_center("+5% base skill power per level", Rect2(347, 325, 469, 28), 18, MUTED)
	_rule(371, "MASTER YOUR SKILLS", 352, 462, 19)
	for display_slot in range(2):
		_draw_hero_skill_card(hero, display_slot)


func _draw_hero_skill_card(hero: int, display_slot: int) -> void:
	var id := hero * 2 + _hero_skill_slot(hero, display_slot)
	var rank := Progress.skill_ranks[id]
	var card := _hero_skill_rect(display_slot)
	var x := card.position.x
	_hero_frame(card, Color("#617188"), NAVY)
	var icon := Rect2(card.position + Vector2(14, 17), Vector2(54, 54))
	draw_rect(icon.grow(2), GOLD)
	draw_texture_rect(_hero_skill_texture(hero, display_slot), icon, false)
	_hero_fitted_text(_hero_skill_name(hero, display_slot), Vector2(x + 80, 427), card.size.x - 92, 22, PALE)
	_text("Rank %d / %d" % [rank, Progress.MAX_SKILL_RANK], Vector2(x + 80, 454), 19, GOLD)
	for j in range(Progress.MAX_SKILL_RANK):
		draw_rect(Rect2(x + 80 + j * 23, 461, 18, 4), GOLD if j < rank else Color("#3a4859"))
	if rank >= Progress.MAX_SKILL_RANK:
		_text("Mastered", Vector2(x + 17, 489), 18, GREEN)
	else:
		var cost := Progress.skill_cost(id)
		_gem(Vector2(x + 27, 482), 8)
		_text("%d gems" % cost, Vector2(x + 46, 489), 18, MUTED if Progress.gems >= cost else Color("#ff9c8f"))


func _draw_hero_card(hero: int, rect: Rect2) -> void:
	var chosen := hero == selected_hero
	_hero_frame(rect, GOLD if chosen else Color("#617188"), Color("#233951") if chosen else NAVY)
	CampParty.draw_hero(self, hero, Rect2(rect.position + Vector2(13, 11), Vector2(133, 96)))
	var party_slot := Progress.party.find(hero)
	if party_slot >= 0:
		var badge := Rect2(rect.end.x - 39, rect.position.y + 9, 29, 26)
		draw_rect(badge, Color("#0d1f30"))
		draw_rect(badge, GOLD, false, 2)
		_center(str(party_slot + 1), badge, 18, GOLD)
	_center(ART.HERO_NAMES[hero], Rect2(rect.position + Vector2(8, 108), Vector2(143, 27)), 22, GOLD if chosen else PALE)
	_center("Lv. %d" % Progress.hero_level(hero), Rect2(rect.position + Vector2(9, 136), Vector2(141, 21)), 19, MUTED)


func _hero_frame(rect: Rect2, border: Color, fill: Color) -> void:
	# Scale the same frame used by the other menus to the denser roster cards.
	draw_set_transform(rect.position, 0, Vector2.ONE * 0.62)
	_frame(Rect2(Vector2.ZERO, rect.size / 0.62), border, fill)
	draw_set_transform(Vector2.ZERO)


func _hero_fitted_text(value: String, baseline: Vector2, width: float, size: int, color: Color) -> void:
	var measured := ThemeDB.fallback_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if measured > width:
		size = maxi(12, floori(size * width / measured))
	_text(value, baseline, size, color)


func _hero_skill_texture(hero: int, display_slot: int) -> Texture2D:
	if display_slot == 1 and hero < 8:
		return ART.Ui.RESPONSES[REACTIONS.RESPONSES[hero]]
	return ART.Ui.SKILLS[hero * 2 + _hero_skill_slot(hero, display_slot)]


func _draw_hero_skill_detail() -> void:
	var hero := selected_hero
	var slot := _hero_skill_slot(hero, hero_skill_detail)
	var id := hero * 2 + slot
	var role: int = REACTIONS.RESPONSES[hero] if hero_skill_detail == 1 else -1
	var rank := Progress.skill_ranks[id]
	var mastered := rank >= Progress.MAX_SKILL_RANK
	var cost := Progress.skill_cost(id)

	draw_rect(Rect2(0, 0, 864, 1536), Color("#020914db"))
	_frame(HERO_SKILL_PANEL, GOLD)
	_button(HERO_SKILL_CLOSE_RECT, "×", true, false, 33)
	var icon := Rect2(141, 465, 115, 115)
	_frame(icon, GOLD)
	draw_texture_rect(_hero_skill_texture(hero, hero_skill_detail), icon.grow(-10), false)
	_hero_fitted_text(ART.HERO_NAMES[hero].to_upper(), Vector2(279, 492), 372, 23, GOLD)
	_hero_fitted_text(_hero_skill_name(hero, hero_skill_detail), Vector2(279, 541), 380, 39, PALE)
	var note: String = RESPONSE_NOTES[role] if role >= 0 and hero < 8 else SKILL_NOTES[hero][slot]
	_center(note, Rect2(134, 596, 596, 49), 28, PALE)

	_rule(680, "RANK %d / %d" % [rank, Progress.MAX_SKILL_RANK], 143, 578, 25)
	var step := 52
	var start_x := 432 - Progress.MAX_SKILL_RANK * step * 0.5
	for i in range(Progress.MAX_SKILL_RANK):
		draw_rect(Rect2(start_x + i * step + 4, 712, step - 8, 9), GOLD if i < rank else Color("#3a4859"))

	var power_line := "Fixed timing at every rank"
	if role != 0 and (role != 3 or ART.HERO_KINDS[hero] == "beast_tamer"):
		var power_name := "Power"
		if role in [1, 3]:
			power_name = "Damage"
		elif role == 2:
			power_name = "Healing"
		power_line = "%s   %d%%" % [power_name, roundi(Progress.skill_power(id) * 100)]
		if not mastered:
			power_line += "   ›   %d%%" % roundi(Progress.skill_power(id, 1) * 100)
	_center(power_line, Rect2(138, 751, 588, 49), 30, GREEN)
	var timing := "%d MP  •  %ds cooldown" % [ART.COST[id], ART.COOLDOWN[id]]
	if role >= 0:
		timing = "2 charges  •  %ds per charge" % REACTIONS.CHARGE_TIME[role]
	_center(timing, Rect2(138, 814, 588, 42), 24, MUTED)
	var action := "MASTERED" if mastered else "UPGRADE  •  %d gems" % cost
	_button(HERO_SKILL_UPGRADE_RECT, action, not mastered and Progress.gems >= cost, true, 29)


func _draw_party_picker() -> void:
	draw_rect(Rect2(0, 0, 864, 1400), Color(0, 0.01, 0.035, 0.9))
	draw_rect(Rect2(0, 1400, 864, 136), Color(0, 0.01, 0.035, 0.3))
	_frame(PARTY_PANEL, GOLD, Color("#08192c"))
	_center("Choose your party", Rect2(125, 189, 614, 83), 50, PALE)
	_button(PARTY_CLOSE, "×", true, false, 35)
	_center("Choose a slot, then select a hero. Active heroes can swap.", Rect2(59, 271, 746, 46), 25, PALE)
	for slot in range(Progress.party.size()):
		var id: int = Progress.party[slot]
		var rect := _party_slot_rect(slot)
		var selected := selected_slot == slot
		_frame(rect, GOLD if selected else Color("#67778b"))
		if selected:
			var tip := Vector2(rect.get_center().x, rect.position.y)
			draw_colored_polygon(PackedVector2Array([tip, tip + Vector2(-23, -30), tip + Vector2(23, -30)]), Color("#231b17"))
			draw_colored_polygon(PackedVector2Array([tip + Vector2(0, -3), tip + Vector2(-19, -28), tip + Vector2(19, -28)]), GOLD)
		_actor(ART.Inferno.hero_kind(ART.HERO_NAMES[id]), Vector2(rect.get_center().x, rect.end.y - 52), 151, 159, true)
		_center("%d  %s" % [slot + 1, ART.HERO_NAMES[id]], Rect2(rect.position.x + 9, rect.end.y - 50, rect.size.x - 18, 37), 22, PALE)
	_rule(623, "Editing slot %d" % (selected_slot + 1), 77, 710, 31)
	for id in range(party_page * 8, mini(party_page * 8 + 8, ART.HERO_NAMES.size())):
		var rect := _roster_rect(id)
		var slot := Progress.party.find(id)
		var active := slot >= 0
		_frame(rect, Color("#8ce5aa") if active else Color("#8b92a0"), Color("#153a42") if active else NAVY)
		_actor(ART.Inferno.hero_kind(ART.HERO_NAMES[id]), Vector2(rect.get_center().x, rect.end.y - 86), rect.size.y - 105, 162, true)
		_center(ART.HERO_NAMES[id], Rect2(rect.position.x + 8, rect.end.y - 84, rect.size.x - 16, 37), 24, PALE)
		_center("Slot %d" % (slot + 1) if active else "Select", Rect2(rect.position.x + 8, rect.end.y - 47, rect.size.x - 16, 34), 23, GOLD if active else MUTED)
	for page in range(PARTY_PAGES.size()):
		_button(_party_page_rect(page), PARTY_PAGES[page].capitalize(), true, party_page == page, 21)
	_button(PARTY_DONE, "Done", true, true, 37)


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
		["02", "Choose the right moment", "Targeting is automatic. Watch PREPARE, then respond at NOW."],
		["03", "Keep your friends standing", "Right-side responses use charges. Recover revives allies."],
		["04", "Earn your stars", "Clear, keep all four alive, and finish with at least 70% HP."]
	]
	for i in range(4):
		var y := 933 + i * 84
		_center(guide[i][0], Rect2(56, y - 13, 47, 45), 26, GOLD)
		_text(guide[i][1], Vector2(124, y + 3), 24, PALE)
		_text(guide[i][2], Vector2(124, y + 33), 20, MUTED)
	_center("Progress saves on this device" if Progress.last_save_error == OK else "Progress could not be saved", Rect2(30, 1308, 804, 34), 23, GREEN if Progress.last_save_error == OK else Color("#ff9c8f"))
	_center("Small Heroes  •  Frostfall", Rect2(30, 1347, 804, 28), 20, MUTED)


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


func _actor(kind: String, foot: Vector2, height: float, max_width: float = 500, fit_card: bool = false) -> void:
	if kind not in ART.REGIONS:
		var data: Dictionary = Fighter.sprite(kind,0)
		var frame: Rect2 = data["region"]
		var bounds := frame
		if Fighter.atlas[kind].has("preview_bounds"):
			var box: Array = Fighter.atlas[kind]["preview_bounds"]
			bounds = Rect2(box[0], box[1], box[2], box[3])
		var unit_scale := minf(height / bounds.size.y, max_width / bounds.size.x)
		var pivot: Vector2 = data["pivot"]
		if fit_card:
			# Center the idle silhouette while drawing the full, uncropped sprite.
			pivot = Vector2(bounds.get_center().x, bounds.end.y) - frame.position
		draw_texture_rect_region(data["texture"],Rect2(foot-pivot*unit_scale,frame.size*unit_scale),frame)
		return
	var region: Rect2 = ART.REGIONS[kind]
	var scale_factor := minf(height / region.size.y, max_width / region.size.x)
	var size := region.size * scale_factor
	draw_texture_rect_region(ART.CHARACTERS, Rect2(foot - Vector2(size.x * 0.5, size.y), size), region)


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


func _rule(y: float, label: String, x: float = 50, width: float = 764, size: int = 21) -> void:
	var text_width := ThemeDB.fallback_font.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	var side := maxf(10, (width - text_width) * 0.5 - 24)
	draw_line(Vector2(x, y), Vector2(x + side, y), GOLD, 2)
	draw_line(Vector2(x + width - side, y), Vector2(x + width, y), GOLD, 2)
	_center(label, Rect2(x, y - size, width, size * 2), size, GOLD)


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
	# The expanded roster includes long enemy and skill names in compact cards.
	while size > 12 and ThemeDB.fallback_font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > rect.size.x:
		size -= 1
	var y := rect.position.y + (rect.size.y + size * 0.72) * 0.5
	draw_string_outline(ThemeDB.fallback_font, Vector2(rect.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, outline, Color(0, 0, 0.03, color.a))
	draw_string(ThemeDB.fallback_font, Vector2(rect.position.x, y), value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, color)

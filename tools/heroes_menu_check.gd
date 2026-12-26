extends SceneTree
## Exercise roster selection, role filters, sorting and training through the Heroes screen.
const ROLE_ROSTERS = [
	[0, 4, 5, 8, 12, 13, 16, 20],
	[1, 9, 17, 21],
	[2, 6, 10, 14, 18, 22],
	[3, 7, 11, 15, 19, 23],
]
const PARTY = [2, 15, 1, 19]

var menu: Node
var progress: Node
var assertions := 0
var failed := false

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, message: String) -> void:
	assertions += 1
	if not ok:
		failed = true
		printerr("FAIL: ", message)

func tap(rect: Rect2) -> void:
	var event := InputEventScreenTouch.new()
	event.position = rect.get_center()
	event.pressed = true
	menu._input(event)

func escape() -> void:
	var event := InputEventKey.new()
	event.keycode = KEY_ESCAPE
	event.pressed = true
	menu._input(event)

func choose_sort(option: int) -> void:
	tap(menu._hero_filter_rect(5))
	tap(menu._hero_sort_option_rect(option))

func browse() -> void:
	var saved := FileAccess.get_file_as_bytes(progress.save_path)
	verify(menu._visible_heroes() == range(24), "initial roster contains the 24 heroes in canonical order")
	for index in range(ROLE_ROSTERS.size()):
		var expected: Array = ROLE_ROSTERS[index]
		tap(menu._hero_filter_rect(index + 1))
		verify(menu._visible_heroes() == expected, "role %d shows its complete roster" % (index + 1))
		verify(menu.selected_hero in expected, "detail belongs to the active role")
		tap(menu._hero_card_rect(expected.size() - 1))
		verify(menu.selected_hero == expected.back(), "card opens its hero after filtering")
		tap(menu._hero_arrow_rect(1))
		verify(menu.selected_hero == expected.front(), "next cycles within filtered heroes")
		tap(menu._hero_arrow_rect(-1))
		verify(menu.selected_hero == expected.back(), "previous cycles within filtered heroes")
	tap(menu._hero_filter_rect(2))
	tap(menu._hero_card_rect(1))
	tap(menu._hero_card_rect(8))
	verify(menu.selected_hero == 9, "empty card space leaves the selected hero intact")
	choose_sort(2)
	verify(menu._visible_heroes() == [9, 17, 21, 1], "Mage filter and A-Z sort compose")
	tap(menu._hero_filter_rect(5))
	tap(menu._nav_rect(0))
	verify(menu.screen == "heroes" and not menu.hero_sort_open and menu.hero_sort == 2,
			"tapping outside the sort menu dismisses it without activating the tab underneath")
	tap(menu._hero_filter_rect(0))
	tap(menu._hero_card_rect(4))
	var selected: int = menu.selected_hero
	var by_name: Array = menu._visible_heroes()
	for i in range(1, by_name.size()):
		verify(menu.ART.HERO_NAMES[by_name[i - 1]] < menu.ART.HERO_NAMES[by_name[i]], "names are in alphabetical order")
	choose_sort(1)
	verify(menu.selected_hero == selected, "sorting retains the selected hero by ID")
	var by_level: Array = menu._visible_heroes()
	for i in range(1, by_level.size()):
		var a: int = by_level[i - 1]
		var b: int = by_level[i]
		var a_level: int = progress.hero_level(a)
		var b_level: int = progress.hero_level(b)
		verify(a_level > b_level or (a_level == b_level and a < b), "levels descend with stable hero ID ties")
	tap(menu._hero_card_rect(0))
	verify(menu.selected_hero == by_level.front(), "top ranked card opens the right hero")
	choose_sort(0)
	verify(menu._visible_heroes() == range(24), "roster sort restores canonical order")
	verify(progress.party == PARTY and FileAccess.get_file_as_bytes(progress.save_path) == saved,
			"browsing, filtering and sorting preserve the saved profile and equipped party")

func train() -> void:
	tap(menu._hero_card_rect(2))
	verify(menu.selected_hero == 2, "Cleric selected for training")
	progress.hero_ranks[2] = progress.MAX_RANK - 1
	var level_cost: int = progress.hero_cost(2)
	progress.coins = level_cost - 1
	tap(menu.HERO_LEVEL_RECT)
	verify(progress.coins == level_cost - 1 and progress.hero_ranks[2] == progress.MAX_RANK - 1,
			"insufficient coins block the level-up")
	progress.coins = level_cost * 2
	tap(menu.HERO_LEVEL_RECT)
	tap(menu.HERO_LEVEL_RECT)
	verify(progress.hero_ranks[2] == progress.MAX_RANK and progress.coins == level_cost,
			"last hero rank charges once and the cap blocks another purchase")

	# Cleric displays her first logical skill (Recover) on the right.
	progress.skill_ranks[4] = progress.MAX_SKILL_RANK - 1
	var skill_cost: int = progress.skill_cost(4)
	var next_power: float = progress.skill_power(4, 1)
	progress.gems = skill_cost - 1
	tap(menu._hero_skill_rect(1))
	verify(menu.hero_skill_detail == 1 and progress.gems == skill_cost - 1, "opening a skill is free")
	tap(menu.HERO_SKILL_UPGRADE_RECT)
	verify(progress.skill_ranks[4] == progress.MAX_SKILL_RANK - 1 and progress.gems == skill_cost - 1,
			"insufficient gems block skill training")
	progress.gems = skill_cost * 2
	tap(menu.HERO_SKILL_UPGRADE_RECT)
	tap(menu.HERO_SKILL_UPGRADE_RECT)
	verify(menu.hero_skill_detail == 1 and progress.skill_ranks[4] == progress.MAX_SKILL_RANK
			and progress.skill_ranks[5] == 0 and progress.gems == skill_cost,
			"training the right response spends gems once on the mapped skill")
	verify(is_equal_approx(progress.skill_power(4), next_power), "skill power matches the preview after training")
	escape()
	verify(menu.hero_skill_detail == -1 and menu.screen == "heroes", "Escape closes skill detail")
	tap(menu._hero_skill_rect(0))
	tap(menu._nav_rect(0))
	verify(menu.hero_skill_detail == -1 and menu.screen == "heroes", "skill backdrop intercepts taps")
	tap(menu._hero_card_rect(19))
	tap(menu.HERO_PARTY_RECT)
	verify(menu.party_modal, "party roster opens from the selected winter hero")
	tap(menu.PARTY_DONE)
	verify(not menu.party_modal and progress.party == PARTY, "training and viewing the picker preserve the equipped party")
	progress.load_progress()
	verify(progress.hero_ranks[2] == progress.MAX_RANK and progress.skill_ranks[4] == progress.MAX_SKILL_RANK
			and progress.party == PARTY, "training purchases survive a reload with the same party")

func choose_party() -> void:
	tap(menu._hero_filter_rect(2))
	choose_sort(2)
	tap(menu._hero_card_rect(1))
	var trained_hero: int = menu.selected_hero
	tap(menu.HERO_PARTY_RECT)
	for id in range(24):
		var card: Rect2 = menu._hero_card_rect(id)
		verify(menu.PARTY_PANEL.encloses(card) and card.end.y < menu.PARTY_DONE.position.y, "picker card %d is fully inside the panel" % id)
		if id % 6 != 0:
			var left: Rect2 = menu._hero_card_rect(id - 1)
			verify(card.position.y == left.position.y and card.position.x > left.end.x, "adjacent heroes occupy separate columns")
		if id >= 6:
			var above: Rect2 = menu._hero_card_rect(id - 6)
			verify(card.position.x == above.position.x and card.position.y > above.end.y, "six columns align across all four rows")
		tap(card)
		verify(progress.party[0] == id, "picker equips hero %d directly even with a training filter active" % id)
	var displaced: int = progress.party[1]
	tap(menu._party_slot_rect(1))
	tap(menu._hero_card_rect(23))
	verify(progress.party[1] == 23 and progress.party[0] == displaced,
			"choosing an equipped hero exchanges the two party slots")
	var edited_party: Array = progress.party.duplicate()
	tap(menu.PARTY_DONE)
	verify(not menu.party_modal and menu.screen == "heroes" and menu.selected_hero == trained_hero
			and menu.hero_filter == 2 and menu.hero_sort == 2, "Done returns to the same filtered and sorted training roster")
	progress.party.assign(PARTY)
	progress.load_progress()
	verify(progress.party == edited_party, "party swaps survive a reload")
	tap(menu.HERO_PARTY_RECT)
	escape()
	verify(not menu.party_modal and menu.screen == "heroes" and progress.party == edited_party, "Escape closes only the picker")

func run() -> void:
	progress = root.get_node("Progress")
	progress.save_path = "user://heroes_menu_check.cfg"
	progress.hero_ranks.fill(0)
	progress.skill_ranks.fill(0)
	progress.party.assign(PARTY)
	progress.hero_ranks[6] = 7
	progress.save_progress()
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	tap(menu._nav_rect(2))
	verify(menu.screen == "heroes", "bottom tab opens Heroes")
	browse()
	train()
	choose_party()
	menu.free()
	await preload("res://tools/audio_test.gd").drain(self)
	print("HEROES_MENU_CHECK: ", "FAIL" if failed else "PASS", " (", assertions, " assertions)")
	quit(1 if failed else 0)

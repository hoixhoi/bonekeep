extends SceneTree
## Expansion checks use their own save and simulate real end-of-stage victories.
var checks := 0
var failed := false
const SAVE = "user://small_heroes_crystal_check.cfg"

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func tap(menu: Node, pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = pos
	menu._input(event)

func advance(battle: Node, time: float) -> void:
	var remaining := time
	while remaining > 0.00001:
		var dt := minf(0.05,remaining)
		battle._process(dt)
		remaining -= dt

func run() -> void:
	var p: Node = root.get_node("Progress")
	p.save_path = SAVE
	var old := ConfigFile.new()
	old.set_value("progress","schema",2)
	old.set_value("progress","coins",2460)
	old.set_value("progress","gems",52)
	old.set_value("heroes","ranks",[3,2,1,4])
	old.set_value("heroes","skills",[1,0,0,2,1,0,0,0])
	old.set_value("campaign","stars",[3,2,1,2,1,0])
	old.save(SAVE)
	p.load_progress()
	verify(p.coins==2460 and p.gems==52 and p.hero_ranks.size()==p.BASE_HP.size() and p.hero_ranks[3]==4 and p.hero_ranks[7]==0,"old save keeps wallet and existing hero ranks")
	verify(p.skill_ranks.size()==p.BASE_HP.size()*2 and p.skill_ranks[3]==2 and p.stars.size()==p.STAGES.size() and p.stars[4]==1,"old skill ranks and stage stars expand safely")
	verify(p.party==[0,1,2,3] and not p.is_unlocked(6),"default party and chapter lock survive migration")
	verify(p._validated_party([5,5,p.BASE_HP.size(),-3])==[5,0,1,2],"invalid and duplicate party entries repair safely")
	var menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await process_frame
	menu.show_page("heroes")
	tap(menu, menu._hero_card_rect(4).get_center())
	verify(menu.selected_hero==4,"fifth hero has a selectable upgrade card")
	tap(menu, menu.HERO_PARTY_RECT.get_center())
	verify(menu.party_modal,"party selection opens from Heroes")
	tap(menu,menu._hero_card_rect(7).get_center())
	verify(p.party[0]==7 and p.party.size()==4,"picker adds Gunner to the active four")
	tap(menu,menu._party_slot_rect(1).get_center())
	verify(menu.selected_slot==1,"tapping the second party slot selects it for editing")
	var card: Rect2 = menu._hero_card_rect(0)
	var neighbor: Rect2 = menu._hero_card_rect(1)
	tap(menu,Vector2((card.end.x+neighbor.position.x)*0.5,card.get_center().y))
	verify(p.party==[7,1,2,3],"touching the gap between cards leaves the party intact")
	tap(menu,menu._hero_card_rect(7).get_center())
	verify(p.party[0]==1 and p.party[1]==7,"choosing an active hero swaps slots without duplicates")
	tap(menu,menu.PARTY_DONE.get_center())
	verify(not menu.party_modal,"party picker closes through Done")
	p.save_progress()
	p.party.assign([0,1,2,3])
	p.load_progress()
	verify(p.party[1]==7,"chosen party persists across reload")
	# A completed v5 save keeps all nine results and opens only stage ten.
	old.set_value("progress","schema",3)
	old.set_value("heroes","ranks",[3,2,1,4,6,5,7,8])
	old.set_value("heroes","party",[4,5,6,7])
	old.set_value("campaign","stars",[3,2,1,2,1,3,2,1,3])
	old.save(SAVE)
	p.load_progress()
	verify(p.hero_ranks[7]==8 and p.party==[4,5,6,7],"v5 keeps eight hero upgrades and the active party")
	verify(p.stars==p._validated_list([3,2,1,2,1,3,2,1,3],p.STAGES.size(),3) and p.is_unlocked(9) and not p.is_unlocked(10),"v5 migration preserves nine results and unlocks only the next stage")
	p.save_progress()
	p.load_progress()
	verify(p.stars[8]==3 and p.stars[11]==0,"v6 save round trip preserves old and new stage slots")
	# Make all older chapters available and train the four new heroes for the caves.
	p.stars.assign(p._validated_list([1,1,1,1,1,1,0,0,0,0,0,0], p.STAGES.size(), 3))
	p.party.assign([4,5,6,7])
	p.hero_ranks.assign(p._validated_list([8,8,8,8,12,12,12,12], p.BASE_HP.size(), p.MAX_RANK))
	p.skill_ranks.assign(p._validated_list([2,2,2,2,2,2,2,2,3,3,3,3,3,3,3,3], p.BASE_HP.size()*2, p.MAX_SKILL_RANK))
	p.coins = 50000
	p.gems = 5000
	p.save_progress()
	verify(p.is_unlocked(6) and not p.is_unlocked(7),"Crystal Caverns unlocks after the original sixth stage")
	menu.show_page("stages")
	tap(menu,menu._region_tab_rect(1).get_center())
	verify(menu.stage_page==1,"cave chapter has its own campaign page")
	for stage in range(6,12):
		tap(menu,menu._stage_rect(stage).get_center())
		verify(menu.stage_modal and menu.selected_stage==stage,"cavern card %d opens by touch" % (stage+1))
		verify(menu.start_stage(stage),"stage %d launches in sequence" % (stage+1))
		var battle: Node = menu.battle
		battle.set_process(false)
		battle.auto_mode = true
		battle.start_battle()
		verify(battle.heroes[0]["kind"]=="paladin" and battle.heroes[3]["kind"]=="gunner","new party enters stage %d" % (stage+1))
		verify(battle.road.markers.size()==p.STAGES[stage]["waves"],"stage has its own encounter count")
		var elapsed := 0.0
		while battle.state not in ["won","lost"] and elapsed<420:
			advance(battle,0.1)
			elapsed += 0.1
		verify(battle.state=="won" and battle.boss["hp"]==0 and battle.road.boss_defeated,"new hero party defeats stage %d boss" % (stage+1))
		verify(battle.stats["boss_specials"]>0,"stage %d boss uses a special attack" % (stage+1))
		verify(p.stars[stage]>0,"stage %d records its reward and stars" % (stage+1))
		print("CAVERN STAGE ",stage+1,": ",battle.state," in ",snapped(elapsed,0.1),"s; party HP ",battle._party_hp())
		menu._return_from_battle()
		await process_frame
	verify(p.cleared_stages()==12,"all twelve stages can be cleared")
	var mixed = load("res://scenes/main.tscn").instantiate()
	p.party.assign([7,5,2,4])
	root.add_child(mixed)
	mixed.set_process(false)
	await process_frame
	verify(mixed.heroes[0]["hero_index"]==7 and mixed.heroes[2]["hero_index"]==2,"battle maps each slot to its selected roster hero")
	verify(mixed.hero_max_hp[0]==p.hero_hp(7),"party slot receives its selected hero's upgraded stats")
	mixed.start_battle()
	mixed.road.phase="encounter"
	mixed.road.next_encounter=1
	mixed._spawn_encounter()
	for h in mixed.heroes:
		h["pos"]=Vector2(505,700)
		h["timer"]=999.0
		h["move_speed"]=0.0
	for e in mixed.enemies:
		e["pos"]=Vector2(615,700)
		e["hp"]=2000
		e["max_hp"]=2000
		e["timer"]=999.0
		e["move_speed"]=0.0
	var target: Dictionary = mixed.enemies[0]
	var hp_before: int = target["hp"]
	var mp_before: float = mixed.heroes[0]["mp"]
	verify(mixed.use_skill(0,0),"Gunner casts Buckshot from a mixed party")
	verify(mixed.heroes[0]["mp"]==mp_before-24 and not mixed.use_skill(0,0,false),"new skill consumes MP and starts its cooldown")
	advance(mixed,1.0)
	verify(target["hp"]<hp_before and mixed.stats["projectile_hits"]>=3,"Buckshot launches and lands three projectiles")
	mixed.heroes[1]["evade"]=1.0
	hp_before=mixed.heroes[1]["hp"]
	mixed._hurt(mixed.heroes[1],100,Color.WHITE)
	verify(mixed.heroes[1]["hp"]==hp_before,"Shadow Step evasion blocks incoming hits")
	mixed.heroes[1]["root"]=1.0
	var before: Vector2=mixed.heroes[1]["pos"]
	mixed._move(mixed.heroes[1],before+Vector2(50,0),0.1)
	verify(mixed.heroes[1]["pos"]==before,"root effect prevents movement")
	p.party.assign([4,5,6,7])
	mixed.reset_game()
	mixed.start_battle()
	mixed.heroes[0]["hp"] = 0
	mixed._auto_cast()
	verify(mixed.heroes[2]["skill"]==13,"Auto chooses Druid's second skill to heal a fallen ally")
	advance(mixed,0.8)
	verify(mixed.heroes[0]["hp"]>0 and mixed.heroes[0]["regen_time"]>0,"Auto Rejuvenate revives and applies regeneration")
	mixed.queue_free()
	menu.queue_free()
	for suffix in ["",".tmp"]:
		var path := ProjectSettings.globalize_path(SAVE+suffix)
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	await preload("res://tools/audio_test.gd").drain(self)
	print("CRYSTAL_EXPANSION_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)

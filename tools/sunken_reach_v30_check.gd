extends SceneTree
## Live casts, append-only saves, touch navigation and complete seafaring routes.
const Sea = preload("res://scripts/sunken_reach_data.gd")
const Fighter = preload("res://scripts/fighter.gd")
const World = preload("res://scripts/parallax_world.gd")
const SAVE = "user://sunken_reach_v30_check.cfg"
const PARTY = [20,21,22,23]
var p: Node
var menu: Node
var b: Node
var checks := 0
var failed := false
var cues: Array[String] = []

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func tap(node: Node, pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = pos
	node._input(event)

func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)): b._process(1.0/60.0)

func arena(stage: int = 30) -> Dictionary:
	cues.clear()
	b.stage_id = stage
	b.reset_game()
	b.presentation.enabled = false
	b.start_battle()
	b.auto_mode = false
	b.speed = 1
	b.threat_gap = 999
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b._spawn_encounter()
	for h in b.heroes:
		h.pos = Vector2(350,720)
		h.timer = 999
		h.move_speed = 0
		h.damage = 0
	for i in range(b.enemies.size()):
		var e: Dictionary = b.enemies[i]
		e.pos = Vector2(470+i*25,720)
		e.hp = 5000
		e.max_hp = 5000
		e.timer = 999
		e.move_speed = 0
		e.special_cd = 999
	return b.enemies[0]

func migration() -> void:
	var ranks: Array = []
	var skills: Array = []
	var stars: Array = []
	for i in range(20): ranks.append(i%13)
	for i in range(40): skills.append(i%6)
	for i in range(30): stars.append(1+i%3)
	var save := ConfigFile.new()
	save.set_value("progress","schema",4)
	save.set_value("progress","release","27.2.0")
	save.set_value("progress","coins",17342)
	save.set_value("progress","gems",612)
	save.set_value("heroes","ranks",ranks)
	save.set_value("heroes","skills",skills)
	save.set_value("heroes","party",[19,12,17,8])
	save.set_value("campaign","stars",stars)
	for option in ["auto","reduce_motion"]: save.set_value("options",option,true)
	save.set_value("options","speed",2)
	save.set_value("options","damage_numbers",false)
	save.set_value("options","skill_sound",false)
	verify(save.save(SAVE)==OK,"v27.2 save fixture writes")
	p.load_progress()
	verify(p.hero_ranks==ranks+[0,0,0,0],"all 20 previous ranks retain their IDs; four zero slots append")
	verify(p.skill_ranks==skills+[0,0,0,0,0,0,0,0],"all 40 previous skill ranks survive")
	verify(p.stars==stars+[0,0,0,0,0,0],"all 30 previous stage results survive")
	verify(p.party==[19,12,17,8] and p.coins==17342 and p.gems==612,"mixed legacy party and wallet survive exactly")
	verify(p.auto_enabled and p.default_speed==2 and p.reduce_motion and not p.show_damage and not p.skill_sound,"all saved options survive")
	verify(not p.music_enabled and not p.effects_enabled,"legacy muted saves stay quiet")
	verify(p.next_stage()==30 and p.is_unlocked(30) and not p.is_unlocked(31),"Frostfall completion opens only Wrecklight Shore")
	p.save_progress()
	p.load_progress()
	verify(not p.skill_sound and p.hero_ranks==ranks+[0,0,0,0] and p.stars==stars+[0,0,0,0,0,0],"v30 reload does not relocate old IDs")
	verify(not p.choose_hero(0,24) and not p.upgrade_hero(24) and not p.upgrade_skill(48),"new upper bounds reject invalid IDs")
	for i in range(4): verify(p.choose_hero(i,20+i),"new hero joins selected party %d" % i)
	verify(p.upgrade_hero(23) and p.upgrade_skill(47),"last hero and response skill can be trained")
	p.save_progress()
	p.load_progress()
	verify(p.party==PARTY and p.hero_ranks[23]==1 and p.skill_ranks[47]==1,"new party and upgrades round-trip")
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.auto_enabled=false
	p.default_speed=1
	p.reduce_motion=false
	p.show_damage=true
	p.skill_sound=true
	p.effects_enabled=true
	p.music_enabled=true

func menus() -> void:
	menu.show_page("heroes")
	verify(menu._visible_heroes()==range(24),"all seafarers appear in the unfiltered roster")
	for i in range(4):
		tap(menu,menu._hero_card_rect(20+i).get_center())
		verify(menu.selected_hero==20+i,"seafarer training card responds %d" % i)
		for side in range(2):
			tap(menu,menu._hero_skill_rect(side).get_center())
			verify(menu.hero_skill_detail==side and menu._hero_skill_name(20+i,side)==Sea.SKILL_NAMES[i*2+side],"skill detail shows the correct seafaring skill")
			tap(menu,menu.HERO_SKILL_CLOSE_RECT.get_center())
	for page in range(6):
		verify(Rect2(0,0,864,1536).encloses(menu._region_tab_rect(page)),"campaign region tab fits viewport %d" % page)
	tap(menu,menu.HERO_PARTY_RECT.get_center())
	verify(menu.party_modal,"full party roster opens")
	tap(menu,menu._hero_card_rect(23).get_center())
	verify(p.party==[23,21,22,20],"last roster card swaps Harpooner into slot one")
	tap(menu,menu._hero_card_rect(20).get_center())
	verify(p.party==PARTY,"Corsair is reachable in lower picker row")
	tap(menu,menu.PARTY_DONE.get_center())
	menu.show_page("stages")
	tap(menu,menu._region_tab_rect(5).get_center())
	verify(menu.stage_page==5,"sixth campaign tab opens by touch")
	tap(menu,menu._stage_rect(30).get_center())
	verify(menu.stage_modal and menu.selected_stage==30 and not menu.start_stage(31),"stage detail keeps sequential locks")
	verify(menu.start_stage(30),"chapter 31 starts through the normal menu")
	b=menu.battle
	b.set_process(false)
	verify(b.heroes.map(func(h): return h.kind)==Sea.HERO_KINDS,"all four new actor identities load")
	for slot in range(4):
		verify(b._response_role(slot)==[3,1,2,0][slot] and b._logical_slot(slot,1)==1,"new hero has correct right response %d" % slot)
		verify(b._response_name(slot)==Sea.SKILL_NAMES[slot*2+1],"new response name matches hero %d" % slot)
	for stage in range(30,36):
		verify(World.floor_texture(stage).resource_path.ends_with(Sea.SCENES[stage-30]+"_floor.png"),"stage routes to its own sea floor %d" % stage)
		verify(ThemeDB.fallback_font.get_string_size(p.STAGES[stage].description,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x <= 418,"objective fits the combat header %d" % stage)
		verify(Sea.ENCOUNTERS[stage-30].size()==p.STAGES[stage].waves,"stage has exact authored encounter count %d" % stage)

func skills() -> void:
	b.played.connect(func(kind: String, _at: Vector2): cues.append(kind))
	for slot in range(4):
		arena()
		if slot==2:
			for h in b.heroes: h.hp-=300
		var hp: int=b._enemy_hp()
		var party_hp: int=b._party_hp()
		var mp: float=b.heroes[slot].mp
		verify(b.use_skill(slot,0) and not b.use_skill(slot,0,false),"ordinary skill casts once %d" % slot)
		verify(b.heroes[slot].mp==mp-Sea.COST[slot*2] and b._enemy_hp()==hp and b._party_hp()==party_hp,"MP is paid once and effects wait for release %d" % slot)
		b.paused=true
		var cd: float=b.heroes[slot].cd[0]
		advance(0.25)
		verify(b.heroes[slot].cd[0]==cd and b._enemy_hp()==hp,"pause freezes cast and cooldown %d" % slot)
		verify(cues.is_empty(),"no sound during windup, rejected repeat or pause %d" % slot)
		b.paused=false
		advance(0.85)
		verify(cues == ["skill_%d" % (40+2*slot)],"one cue per attack or party heal %d" % slot)
		match slot:
			0: verify(b.enemies[0].hp==4760 and b.enemies[1].hp==4905,"Broadside primary and splash damage release once")
			1: verify(b.enemies[0].hp==4795 and b.enemies[1].hp==4920 and b.enemies[1].root>0,"Riptide splashes and roots on projectile impact")
			2: verify(b._party_hp()==party_hp+740,"Pearl Mend heals each living hero for 185")
			3: verify(b.enemies[0].hp==4715 and b.enemies[0].root>0 and b.stats.projectile_hits==1,"Anchor Shot lands once and roots")
	for entry in [[0,"pounce"],[1,"howl"],[3,"slam"]]:
		var e:=arena()
		b._begin_threat(e,entry[1])
		e.anim=e.windup-(0.45 if entry[0]==1 else 0.12)
		var hp: int=b._party_hp()
		var mp: float=b.heroes[entry[0]].mp
		verify(b.use_skill(entry[0],1),"right response accepts visible threat: "+entry[1])
		verify(b.heroes[entry[0]].charges==1 and b.heroes[entry[0]].mp==mp,"right response spends one charge, no MP")
		advance(0.5)
		verify(cues == ["skill_%d" % (41+2*entry[0])],"response cue once for "+entry[1])
		verify(b._party_hp()==hp and b.response_stats[{"pounce":"evade","howl":"disrupt","slam":"guard"}[entry[1]]]==1,"response counters real release: "+entry[1])
		if entry[0]==1: verify(e.root>0,"Undertow adds a bounded root after interruption")
	arena()
	b.heroes[0].hp=0
	b.heroes[0].pos=Vector2(180,720)
	Fighter.state(b.heroes[0],"down")
	verify(b.use_skill(2,1),"Lifeline accepts fallen ally")
	advance(0.25)
	verify(cues == ["skill_45"],"Lifeline cue plays once on revival")
	verify(b.heroes[0].hp==220 and b.heroes[0].shield==55 and b.heroes[0].state=="revive" and b.heroes[0].pos.x<300,"Lifeline revives with shield at actual landing position")
	arena()
	p.skill_ranks[46]=2
	verify(b.use_skill(3,0),"upgraded Anchor Shot casts")
	advance(0.85)
	verify(b.enemies[0].hp==4601,"Anchor Shot respects saved skill upgrades")
	p.skill_ranks[46]=0
	# A mixed party must keep the winter MP exception and the two response roles.
	p.party.assign([16,20,22,1])
	arena()
	verify(b._response_role(0)==-1 and b._response_role(1)==3 and b._response_role(2)==2 and b._response_role(3)==1,"mixed winter, sea and original party keeps all roles")
	p.party.assign(PARTY)

func journeys() -> void:
	menu._return_from_battle()
	await process_frame
	menu.show_page("home")
	p.stars.fill(0)
	p.party.assign([19,12,17,8])
	p.save_progress()
	var saved:=FileAccess.get_file_as_bytes(SAVE)
	var wallet: Array=[p.coins,p.gems]
	tap(menu,menu._practice_rect().get_center())
	b=menu.battle
	b.set_process(false)
	verify(b.practice_run and b.stage_id==30 and b.heroes[0].hero_index==20 and b.heroes[3].hero_index==23,"camp practice selects base seafarers before unlock")
	b.auto_mode=true
	var seconds:=0.0
	while b.state not in ["won","lost"] and seconds<600:
		b._process(0.1)
		seconds+=0.1
	print("SUNKEN PRACTICE: ",b.state," in ",snapped(seconds,0.1),"s; HP ",b._party_hp())
	verify(b.state=="won" and b.road.cleared==3 and b.road.boss_defeated,"base seafarers finish full chapter 31 practice")
	verify(p.party==[19,12,17,8] and p.stars[30]==0 and [p.coins,p.gems]==wallet and FileAccess.get_file_as_bytes(SAVE)==saved,"practice preserves save bytes, wallet, party and progress")
	menu._return_from_battle()
	await process_frame
	verify(FileAccess.get_file_as_bytes(SAVE)==saved,"leaving practice does not save temporary options")
	p.party.assign(PARTY)
	for i in PARTY: p.hero_ranks[i]=12
	for i in range(40,48): p.skill_ranks[i]=2
	for i in range(30): p.stars[i]=3
	for stage in range(30,36):
		verify(menu.start_stage(stage),"new chapter unlocks sequentially %d" % (stage+1))
		b=menu.battle
		b.set_process(false)
		b.start_battle()
		b.auto_mode=true
		b.speed=2
		seconds=0
		while b.state not in ["won","lost"] and seconds<600:
			b._process(0.1)
			seconds+=0.2
		print("SUNKEN STAGE ",stage+1,": ",b.state," in ",snapped(seconds,0.1),"s; HP ",b._party_hp()," specials ",b.stats.boss_specials)
		verify(b.state=="won" and b.road.cleared==p.STAGES[stage].waves and b.road.boss_defeated,"complete route and boss %d" % (stage+1))
		verify(b.stats.boss_specials>0 and p.stars[stage]>0,"boss acts and campaign awards stars %d" % (stage+1))
		var coins: int=p.coins
		menu._on_battle_finished(true,{"stage":stage,"stars":3})
		verify(p.coins==coins,"completion cannot award twice %d" % (stage+1))
		menu._return_from_battle()
		await process_frame
	verify(p.cleared_stages()==36 and p.next_stage()==35,"full campaign ends at chapter 36")
	p.save_progress()
	p.load_progress()
	verify(p.party==PARTY and p.stars[35]>0,"final stage and seafarers persist after reload")

func run() -> void:
	p=root.get_node("Progress")
	p.save_path=SAVE
	migration()
	menu=load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await process_frame
	menus()
	skills()
	await journeys()
	menu.queue_free()
	await process_frame
	await preload("res://tools/audio_test.gd").drain(self)
	print("SUNKEN_REACH_V30_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)

extends SceneTree
## Real restored-campaign casts, append-only migration and reward-free practice.
var checks := 0
var failed := false
var p: Node
var menu: Node
var Battle: GDScript
const Fighter = preload("res://scripts/fighter.gd")
const SAVE = "user://frostfall_check.cfg"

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

func advance(b: Node, time: float) -> void:
	for i in range(ceili(time*60)): b._process(1.0/60.0)

func fixture(b: Node) -> void:
	b.reset_game()
	b.start_battle()
	b.auto_mode = false
	b.presentation.enabled = false
	b.threat_gap = 999.0
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b._spawn_encounter()
	for h in b.heroes:
		h.pos = Vector2(400,720)
		h.timer = 999.0
		h.move_speed = 0.0
	for i in range(b.enemies.size()):
		var e: Dictionary = b.enemies[i]
		e.pos = Vector2(520+i*32,720)
		e.hp = 20000
		e.max_hp = 20000
		e.timer = 999.0
		e.move_speed = 0.0
		e.special_cd = 999.0

func run() -> void:
	p = root.get_node("Progress")
	Battle = load("res://scripts/battle.gd")
	p.save_path = SAVE
	var old := ConfigFile.new()
	old.set_value("progress","schema",4)
	old.set_value("progress","release","20.0.0-test1")
	old.set_value("progress","coins",12640)
	old.set_value("progress","gems",512)
	old.set_value("heroes","ranks",[1,2,3,4,5,6,7,8])
	old.set_value("heroes","skills",[1,0,2,0,3,0,4,0,5,0,4,0,3,0,2,0])
	old.set_value("heroes","party",[7,4,6,2])
	old.set_value("campaign","stars",[3,2,1,3,2,1,3,2,1,3,2,1])
	old.set_value("options","reduce_motion",true)
	old.save(SAVE)
	p.load_progress()
	verify(p.hero_ranks.size()==24 and p.hero_ranks.slice(0,8)==[1,2,3,4,5,6,7,8] and p.hero_ranks.slice(8)==p._validated_list([],16,p.MAX_RANK),"v20 hero upgrades migrate without loss")
	verify(p.skill_ranks.size()==48 and p.skill_ranks[14]==2 and p.skill_ranks[39]==0,"v20 skills extend with untrained winter skills")
	verify(p.stars.size()==36 and p.stars[11]==1 and p.stars[12]==0 and p.is_unlocked(12) and not p.is_unlocked(13),"v20 stars open the retained Inferno chapter thirteen only")
	verify(p.coins==12640 and p.gems==512 and p.party==[7,4,6,2] and p.reduce_motion,"wallet, party and preferences survive migration")
	verify(p._validated_party([19,19,99,-1,17])==[19,17,0,1],"winter IDs validate and duplicate/invalid IDs repair")
	verify(not p.choose_hero(0,p.BASE_HP.size()) and not p.upgrade_hero(p.BASE_HP.size()) and not p.upgrade_skill(p.BASE_HP.size()*2),"expanded bounds reject invalid IDs")
	verify(Battle.HERO_NAMES.size()==24 and Battle.SKILL_NAMES.size()==48 and Battle.RoadStage.BOSSES.size()==36,"complete campaign and skill tables")
	for hero in range(16,20):
		verify(p.upgrade_hero(hero) and p.upgrade_skill(hero*2+1),"winter hero and second skill upgrade %d" % hero)
	p.party.assign([16,17,18,19])
	p.save_progress()
	p.party.assign([0,1,2,3])
	p.load_progress()
	verify(p.party==[16,17,18,19] and p.hero_ranks[19]==1 and p.skill_ranks[39]==1,"winter party and upgrades persist")
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await process_frame
	menu.show_page("heroes")
	for hero in range(20):
		tap(menu, menu._hero_card_rect(hero).get_center())
		verify(menu.selected_hero==hero,"hero training card is reachable %d" % hero)
	tap(menu, menu.HERO_PARTY_RECT.get_center())
	verify(menu.party_modal, "party roster opens for winter heroes")
	for hero in range(16,20):
		tap(menu,menu._party_slot_rect(hero-16).get_center())
		tap(menu,menu._hero_card_rect(hero).get_center())
		verify(p.party[hero-16]==hero,"winter party assignment by touch %d" % hero)
	tap(menu,menu.PARTY_DONE.get_center())
	menu.show_page("stages")
	tap(menu,menu._region_tab_rect(4).get_center())
	verify(menu.stage_page==4,"fifth Frostfall chapter tab is reachable")
	tap(menu,menu._stage_rect(27).get_center())
	verify(menu.selected_stage==27 and menu.stage_modal and not menu.start_stage(27),"chapter 28 detail opens but campaign lock holds")
	var b: Node = load("res://scenes/campaign_battle.tscn").instantiate()
	b.stage_id = 27
	root.add_child(b)
	b.set_process(false)
	for id in range(32,40):
		fixture(b)
		var slot := (id-32)/2
		var h: Dictionary = b.heroes[slot]
		if id == 36:
			b.heroes[0].hp = 0
			b.heroes[0].pos.x = b.camera_x+12
			Fighter.state(b.heroes[0],"down")
			b.heroes[3].hp -= 400
		var before_hp: int = b._enemy_hp()
		var mp: float = h.mp
		verify(b.use_skill(slot,id%2),"winter skill can cast %d" % id)
		verify(is_equal_approx(h.mp,mp-Battle.COST[id]) and not b.use_skill(slot,id%2,false),"MP and cooldown paid once %d" % id)
		verify(b._response_role(slot)==-1 and h.charges==2,"winter skill uses MP and leaves response charges untouched %d" % id)
		verify(b._enemy_hp()==before_hp,"skill waits for its release event %d" % id)
		if id == 36:
			verify(not b.effects.any(func(fx): return fx.kind=="healing_hymn"),"Hymn has no healing cues before release")
		b.paused = true
		var cd: float = h.cd[id%2]
		advance(b,0.2)
		verify(h.cd[id%2]==cd,"pause freezes cooldown %d" % id)
		b.paused = false
		advance(b,0.85)
		match id:
			32,33,34,35,38,39: verify(b._enemy_hp()<before_hp,"skill causes real damage %d" % id)
			36:
				verify(b.heroes[0].hp>0 and b.heroes[0].regen_time>0 and b.heroes[3].hp>b.heroes[3].max_hp-400,"Hymn revives and heals with regeneration")
				verify(b.effects.filter(func(fx): return fx.kind=="healing_hymn" and fx.caster==h.id).size()==1,"one Hymn connects the casting Bard to the party")
				verify(b.heroes[0].pos.x>b.camera_x+12 and b._hymn_foot(b.heroes[0])==b._reaction_foot(b.heroes[0]),"Hymn marks the revived ally at their visible landing")
			37:
				verify(b.heroes[0].get("valor_time",0.0)>5.0,"Anthem buffs the living party")
				verify(not b.effects.any(func(fx): return fx.kind=="healing_hymn"),"Valor Anthem uses its own attack buff cue")
		if id in [34,39]: verify(b.enemies[0].root>0,"frost control roots the target %d" % id)
		if id == 35: verify(b.enemies[0].stun>0,"Hex Burst briefly stuns")
		if id == 33:
			var hp: int = h.hp
			b._hurt(h,100,Color.WHITE)
			verify(h.hp==hp and h.evade>0,"Sky Vault evades incoming damage")
		if id == 38: verify(b.stats.projectiles_fired==3 and b.stats.projectile_hits==3,"Piercing Bolt hits three enemies")
	fixture(b)
	var previous_reduced: bool = p.reduce_motion
	p.reduce_motion = false
	b.heroes[0].pos.x -= 90
	b.use_skill(2,0)
	advance(b,0.22)
	b.use_skill(0,1)
	advance(b,0.18)
	var dragoon: Dictionary = b.heroes[0]
	var ground_offset: Vector2 = b._frost_motion(dragoon).ground_offset
	verify(b.effects.any(func(fx): return fx.kind=="healing_hymn") and ground_offset.length()>10 and b._hymn_foot(dragoon).is_equal_approx(b._reaction_foot(dragoon)+ground_offset),"campaign Hymn follows the Dragoon's shadow during a simultaneous Sky Vault")
	p.reduce_motion = true
	verify(b._hymn_foot(dragoon)==b._reaction_foot(dragoon),"campaign reduced motion anchors Hymn to the grounded Dragoon")
	p.reduce_motion = previous_reduced
	fixture(b)
	var old_power: int = p.skill_ranks[37]
	p.skill_ranks[37]=3
	b.use_skill(2,1,false)
	advance(b,0.45)
	verify(b.heroes[0].get("valor_bonus",0.0)>0.25,"upgrading Valor Anthem increases its attack bonus")
	p.skill_ranks[37]=old_power
	fixture(b)
	b.heroes[0].valor_time = 6.0
	var hp: int = b.enemies[0].hp
	Fighter.attack(b.heroes[0],b.enemies[0].id)
	b._release_action(b.heroes[0])
	verify(hp-b.enemies[0].hp==roundi(b.heroes[0].damage*1.25),"Anthem actually increases basic attack damage")
	b.enemies[0].hp=20000
	b.heroes[0].valor_time=0.01
	advance(b,0.1)
	verify(b.heroes[0].valor_time==0,"Anthem expires without changing base stats")
	fixture(b)
	b.enemies.clear()
	b.road.phase="travel"
	b.heroes[0].hp=0
	b._auto_cast()
	verify(b.heroes[2].skill==36,"Auto prioritizes Hymn revival while traveling")
	advance(b,0.8)
	verify(b.heroes[0].hp>0,"Auto Hymn releases and revives")
	p.party.assign([19,0,18,1])
	b.reset_game()
	verify(b.heroes[0].kind=="trapper" and b.heroes[1].kind=="warrior" and b.heroes[2].kind=="bard" and b.heroes[3].kind=="wizard","mixed winter and original party maps IDs to correct actors")
	fixture(b)
	var winter_mp: float = b.heroes[0].mp
	verify(b.use_skill(0,1) and b.heroes[0].mp==winter_mp-Battle.COST[39] and b.heroes[0].charges==2,"mixed party keeps Trapper right skill on MP")
	var threat: Dictionary = b.enemies[0]
	b._begin_threat(threat,"slam")
	threat.anim=threat.windup-0.12
	var warrior_mp: float = b.heroes[1].mp
	verify(b.use_skill(1,b._logical_slot(1,1)) and b.heroes[1].charges==1 and b.heroes[1].mp==warrior_mp,"mixed party keeps Warrior right response on charges")
	p.party.assign([16,17,18,19])
	b.queue_free()
	await process_frame
	menu.stage_modal=false
	verify(menu.start_stage(0),"winter party can join the retained stage-one campaign")
	verify(menu.battle.campaign_mode and menu.battle.heroes[0].kind=="dragoon" and menu.battle.heroes[3].kind=="trapper" and menu.battle.heroes[0].hero_index==16,"stage-one campaign keeps the selected appended party")
	menu.battle.set_process(false)
	menu._return_from_battle()
	await process_frame
	tap(menu,menu._trial_rect().get_center())
	verify(is_instance_valid(menu.battle) and menu.battle.practice_run,"Camp trial button starts reward-free practice")
	verify(not menu.battle.campaign_mode and menu.battle.heroes[0].kind=="warrior" and menu.battle.heroes[3].kind=="ranger" and menu.battle.hero_max_hp[0]==452,"standalone trial retains its fixed original party and stats")
	menu.battle.set_process(false)
	menu._return_from_battle()
	await process_frame
	# Practice is reachable before unlock and never changes the player's save.
	menu.stage_modal=false
	menu.show_page("home")
	p.party.assign([7,4,6,2])
	p.save_progress()
	var saved := FileAccess.get_file_as_bytes(SAVE)
	var wallet := [p.coins,p.gems]
	var party: Array = p.party.duplicate()
	tap(menu,menu._frost_practice_rect().get_center())
	verify(menu.battle!=null and menu.battle.practice_run and menu.battle.stage_id==27 and menu.battle.heroes[0].hero_index==16 and menu.battle.heroes[3].hero_index==19,"camp launches the winter practice party independently of the saved party")
	b=menu.battle
	b.set_process(false)
	var ally: Dictionary = b.heroes[0]
	ally.hp -= 50
	ally.recent_time = 2.0
	ally.recent_loss = 50
	var injury: Dictionary = b._combat_hint()
	verify(injury.phase=="INJURED" and injury.actor_action.contains("Healing Hymn") and not injury.highlight,"winter injury names the Bard's actual healing skill")
	ally.hp = 0
	injury = b._combat_hint()
	verify(injury.phase=="ALLY DOWN" and not injury.timed and not injury.highlight,"a fallen winter ally has an untimed revival cue")
	ally.hp = ally.max_hp
	ally.recent_time = 0.0
	ally.recent_loss = 0
	b.auto_mode=true
	var seconds := 0.0
	var saw_practice_warning := false
	while b.state not in ["won","lost"] and seconds<600:
		b._process(0.1)
		seconds+=0.1
		if not saw_practice_warning:
			var hint: Dictionary = b._combat_hint()
			if not hint.is_empty() and not hint.recovery:
				saw_practice_warning = true
				verify(hint.phase=="INCOMING" and hint.hero==-1 and not hint.highlight and hint.detail.contains("MP") and hint.detail.to_lower().contains("cooldown"),"winter warning describes the incoming attack and the party's MP/cooldown skills")
	verify(saw_practice_warning,"practice showed a real warning during the run")
	verify(b.state=="won" and b.road.cleared==4 and b.boss.hp==0,"baseline winter party can finish chapter 28 practice")
	verify(p.party==party and [p.coins,p.gems]==wallet and p.stars[27]==0 and FileAccess.get_file_as_bytes(SAVE)==saved,"practice victory leaves wallet, stars, party and saved bytes unchanged")
	verify(b.result_reward.to_lower().contains("practice") and not b.result_reward.contains("+"),"practice result reports completion without claiming a reward")
	print("FROSTFALL PRACTICE: ",b.state," in ",snapped(seconds,0.1),"s; HP ",b._party_hp())
	menu._return_from_battle()
	await process_frame
	verify(FileAccess.get_file_as_bytes(SAVE)==saved,"leaving practice does not save temporary options")
	# Play the entire new chapter sequentially at its recommended training level.
	p.party.assign([16,17,18,19])
	for hero in range(16,20): p.hero_ranks[hero]=12
	for skill in range(32,40): p.skill_ranks[skill]=2
	p.stars.fill(0)
	for stage in range(24): p.stars[stage]=3
	for stage in range(24,30):
		verify(menu.start_stage(stage),"winter stage unlocks in sequence %d" % (stage+1))
		b=menu.battle
		b.set_process(false)
		b.start_battle()
		b.auto_mode=true
		b.speed=2
		seconds=0
		while b.state not in ["won","lost"] and seconds<600:
			b._process(0.1)
			seconds+=0.2
		verify(b.state=="won" and b.road.cleared==p.STAGES[stage].waves and b.road.boss_defeated,"complete winter encounters and boss %d" % (stage+1))
		verify(b.stats.boss_specials>0 and p.stars[stage]>0,"boss uses its special and awards stars %d" % (stage+1))
		var coins: int=p.coins
		menu._on_battle_finished(true,{"stage":stage,"stars":3})
		verify(p.coins==coins,"result cannot award twice %d" % (stage+1))
		print("FROSTFALL STAGE ",stage+1,": ",b.state," in ",snapped(seconds,0.1),"s; HP ",b._party_hp())
		menu._return_from_battle()
		await process_frame
	verify(p.cleared_stages()==30 and p.next_stage()==30 and p.is_unlocked(30),"Frostfall completion opens Sunken Reach")
	p.save_progress()
	p.load_progress()
	verify(p.stars[29]>0 and p.party==[16,17,18,19],"final chapter and winter party survive reload")
	menu.queue_free()
	await process_frame
	await preload("res://tools/audio_test.gd").drain(self)
	print("FROSTFALL_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)

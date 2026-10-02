extends SceneTree
## Response input/lifecycle checks, updated for v15 real landing positions and v18 poses.
const Rules = preload("res://scripts/reaction_rules.gd")
const Fighter = preload("res://scripts/fighter.gd")
var b: Node
var count := 0
var failed := false

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))

func setup() -> Dictionary:
	b.reset_game(); b.start_battle()
	b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(500,700); e.timer=999; e.move_speed=0; e.special_cd=999
	return e

func threat(key: String, left: float) -> Dictionary:
	var e: Dictionary=b.enemies[0]
	b._begin_threat(e,key); e.anim=e.windup-left; e.target=0
	return e

func prepare_input(hero: int) -> void:
	setup()
	# Power Slash is melee; the input fixture must provide a valid nearby enemy.
	if hero==0: b.heroes[0].pos=Vector2(390,718)
	if hero==1: threat("howl",0.6)
	if hero==2: b.heroes[0].hp=100

func key_input(key: int, echo: bool=false) -> void:
	var event=InputEventKey.new()
	event.keycode=key; event.pressed=true; event.echo=echo
	b._input(event)

func pointer_input(hero: int, slot: int, touch: bool) -> void:
	if touch:
		var event=InputEventScreenTouch.new()
		event.pressed=true; event.position=b._skill_rect(hero,slot).get_center()
		b._input(event)
	else:
		var event=InputEventMouseButton.new()
		event.button_index=MOUSE_BUTTON_LEFT; event.pressed=true
		event.position=b._skill_rect(hero,slot).get_center(); b._input(event)

func run() -> void:
	var p=root.get_node("Progress"); p.save_path="user://reaction_animation_check.cfg"
	b=load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(b); b.set_process(false)
	# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
	if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
	for hero in range(4):
		prepare_input(hero)
		var response: int=Rules.RESPONSE_SLOT[hero]
		var ordinary: int=1-response
		verify(b._skill_rect(hero,response).position.x>b._skill_rect(hero,ordinary).end.x,"response stays right for hero %d"%hero)
		key_input(KEY_1+hero*2+1)
		verify(b.heroes[hero].charges==1,"even key consumes response charge for hero %d"%hero)
		key_input(KEY_1+hero*2+1,true)
		verify(b.heroes[hero].charges==1,"held-key echo cannot spend another charge for hero %d"%hero)
		for touch in [false,true]:
			prepare_input(hero); pointer_input(hero,response,touch)
			verify(b.heroes[hero].charges==1,"right mouse/touch resolves response %d/%s"%[hero,touch])
			prepare_input(hero); pointer_input(hero,ordinary,touch)
			verify(b.heroes[hero].charges==2 and b.heroes[hero].skill==hero*2+ordinary,"left mouse/touch resolves ordinary %d/%s"%[hero,touch])
		prepare_input(hero); key_input(KEY_1+hero*2)
		verify(b.heroes[hero].charges==2 and b.heroes[hero].skill==hero*2+ordinary,"odd key resolves ordinary skill for hero %d"%hero)
		prepare_input(hero); b.paused=true
		pointer_input(hero,response,true); key_input(KEY_1+hero*2+1)
		verify(b.heroes[hero].charges==2,"pause prevents response input for hero %d"%hero)

	setup(); var e: Dictionary=threat("howl",0.5)
	var anchor: Vector2=e.pos; var hp: int=b._party_hp()
	b.use_skill(1,1); advance(0.18)
	verify(b.response_stats.disrupt==1 and b._party_hp()==hp,"interrupt resolves before impact without damage")
	verify(b._reaction_animation(e).get("kind","")=="disrupt","successful interrupt begins recoil")
	advance(0.20)
	verify(b._reaction_offset(e)==Vector2.ZERO and e.pos.x>=anchor.x+68,"interrupt steps right by changing combat position")
	var landed: Vector2=e.pos
	verify(b._reaction_frame(e)==Fighter.atlas.skeleton.poses.down and e.hp>0,"interrupted living monster is temporarily down")
	var elapsed: float=b._reaction_animation(e).elapsed
	b.paused=true; advance(0.8)
	verify(b._reaction_animation(e).elapsed==elapsed,"pause freezes the actual animation")
	b.paused=false; b.speed=2; advance(0.1)
	verify(absf(b._reaction_animation(e).elapsed-elapsed-0.2)<0.02,"x2 advances actual animation twice as fast")
	b.speed=1; advance(1.2)
	verify(b._reaction_animation(e).is_empty() and e.stun==0 and e.hp>0 and e.pos.is_equal_approx(landed),"living interrupted monster fully recovers at its landing")

	setup(); e=threat("slam",0.2); hp=b._party_hp()
	b.use_skill(0,1); advance(0.25)
	verify(b._party_hp()==hp and e.stun>1.2,"perfect guard negates damage and stuns monster")
	verify(b._reaction_animation(e).get("kind","")=="guard" and b._reaction_frame(e)==Fighter.atlas.skeleton.poses.hurt,"guard holds monster recoil pose")
	advance(1.4)
	verify(b._reaction_animation(e).is_empty() and e.stun==0,"guard stun ends and animation releases")
	setup(); e=threat("slam",0.6); hp=b._party_hp()
	b.use_skill(0,1); advance(0.65)
	verify(b._party_hp()==hp-21 and b.heroes[0].hp>0,"normal guard keeps existing 75-percent mitigation")
	verify(b._reaction_animation(e).get("kind","")=="guard","normal guard also stuns monster")

	setup(); e=threat("pounce",0.1); hp=b._party_hp()
	var anchors: Array[Vector2]=[]
	for h in b.heroes: anchors.append(h.pos)
	b.use_skill(3,0); advance(0.26)
	verify(b._party_hp()==hp and e.stun>0,"successful evade prevents damage and stuns enemy")
	for i in range(4):
		verify(b._reaction_offset(b.heroes[i]).x<=-34 and b.heroes[i].pos==anchors[i],"living ally %d steps left without position drift"%i)
	advance(0.6)
	for i in range(4):
		verify(b._reaction_animation(b.heroes[i]).is_empty() and b.heroes[i].hp>0 and b.heroes[i].pos==anchors[i],"ally %d returns after evade"%i)

	# A successful dodge is movement, not a hit: an already-paid ally heal must finish.
	setup(); e=threat("pounce",0.05); b.heroes[0].hp=100
	b.use_skill(2,0); b.use_skill(3,0); advance(0.3)
	verify(b.heroes[0].hp==235 and b.response_stats.evade==1,"successful party evade preserves an ally's in-flight Recover")
	verify(b.heroes[2].charges==1,"preserved heal consumes exactly its original charge")

	setup(); e=threat("slam",0.05); hp=b.heroes[0].hp; anchor=b.heroes[0].pos
	advance(0.27)
	verify(b.heroes[0].hp==hp-82 and b.response_stats.missed==1,"failed response applies one hit")
	verify(b.heroes[0].pos.x<=anchor.x-68 and b._reaction_frame(b.heroes[0])==Fighter.atlas.warrior.poses.down,"failed living hero steps left and lies down")
	landed=b.heroes[0].pos
	verify(b.heroes[0].hp>0 and b.heroes[0].state!="down","temporary knockdown does not mark a living hero dead")
	advance(0.8)
	verify(b._reaction_animation(b.heroes[0]).is_empty() and b.heroes[0].stun==0 and b.heroes[0].pos.is_equal_approx(landed),"failed living hero stands at its landing and can act")

	setup(); e=threat("howl",0.05); b.use_skill(3,0); hp=b._party_hp(); advance(0.28)
	verify(b._party_hp()==hp-276 and b.response_stats.evade==0,"wrong response takes the usual AoE damage")
	for h in b.heroes:
		verify(b._reaction_animation(h).get("kind","")=="failed" and b._reaction_animation(h).get("retreat_applied",0)<0,"wrong response knocks down each hit ally")
		var rect: Rect2=b._sprite_rect(h)
		verify(rect.position.x>=7.99 and rect.end.x<=856.01,"fallen ally %s stays completely inside the viewport"%h.kind)

	setup(); e=threat("howl",0.5); e.pos=Vector2(770,700)
	# Put Wizard within Disrupt range while the enemy is beside the right boundary.
	b.heroes[1].pos=Vector2(210,637); b.use_skill(1,1); advance(0.4)
	var enemy_rect: Rect2=b._sprite_rect(e)
	verify(b.response_stats.disrupt==1 and enemy_rect.end.x<=856.01,"interrupted enemy beside the right edge stays visible")

	# Death must supersede a temporary stun/walk pose, including after its timer ends.
	setup(); e=threat("slam",0.05); b.use_skill(0,1); advance(0.08)
	b._hurt(e,9999,Color.WHITE); advance(0.3)
	verify(e.hp==0 and b._reaction_frame(e)==Fighter.atlas.skeleton.poses.down,"enemy killed during guard stun displays death pose")
	advance(1.1)
	verify(b._reaction_frame(e)==Fighter.atlas.skeleton.poses.down,"dead stunned enemy never returns to hurt pose")
	setup(); e=threat("pounce",0.05); b.use_skill(3,0); advance(0.08)
	b._hurt(b.heroes[0],9999,Color.WHITE); advance(0.3)
	verify(b._reaction_frame(b.heroes[0])==Fighter.atlas.warrior.poses.down,"hero killed during evade displays death pose")
	advance(0.6)
	verify(b._reaction_frame(b.heroes[0])==Fighter.atlas.warrior.poses.down,"dead evading hero does not keep walking")
	b.use_skill(2,0); advance(0.25)
	verify(b.heroes[0].hp>0 and b.heroes[0].state=="revive","Recover revives a hero killed during evade")
	advance(0.8)
	verify(b._reaction_animation(b.heroes[0]).is_empty() and b.heroes[0].state!="revive","revived hero finishes recovery and clears old animation")

	setup(); e=threat("slam",0.05); b.heroes[0].hp=1; anchor=b.heroes[0].pos; advance(0.3)
	verify(b.heroes[0].hp==0 and b.heroes[0].pos.x<=anchor.x-68,"fatal failed hit retains the body's actual recoil position")
	var before: Vector2=b._reaction_foot(b.heroes[0])
	b.use_skill(2,0); advance(0.18)
	verify(b.heroes[0].hp>0 and b._reaction_foot(b.heroes[0]).distance_to(before)<2,"revival starts where the fallen body lies without teleporting")
	advance(0.8)
	verify(b._reaction_offset(b.heroes[0]).is_zero_approx() and b.heroes[0].hp>0 and b._reaction_foot(b.heroes[0]).distance_to(before)<2,"revival completes at the body's landing")

	b.reset_game()
	verify(b.reaction_animations.is_empty() and b.response_feedback_left==0,"reset clears all reaction state")
	b.queue_free()
	print("REACTION ANIMATION TEST: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

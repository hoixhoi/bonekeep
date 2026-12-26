extends SceneTree
## Tests user-visible cues against actual combat events, not button presses.
var b: Node
var count := 0
var failed := false

func verify(ok: bool, label: String) -> void:
	count+=1
	if not ok: failed=true; printerr("FAIL: ",label)

func _initialize() -> void: call_deferred("run")

func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))

func setup() -> void:
	b.reset_game(); b.start_battle()
	b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos=Vector2(300+h.id*30,700); h.timer=999; h.move_speed=0
	b.enemies[0].pos=Vector2(500,700)
	b.enemies[0].timer=999; b.enemies[0].special_cd=999; b.enemies[0].move_speed=0

func threat(key: String, left: float) -> Dictionary:
	var e: Dictionary=b.enemies[0]
	b._begin_threat(e,key); e.anim=e.windup-left
	return e

func run() -> void:
	root.get_node("Progress").save_path="user://reaction_ui_check.cfg"
	b=load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(b); b.set_process(false)
	# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
	if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
	verify(b._combat_hint().is_empty(),"briefing has no combat warning")
	setup()
	verify(b._combat_hint().is_empty(),"no warning during ordinary attacks")
	var e=threat("slam",1.6)
	var hint: Dictionary=b._combat_hint()
	verify(hint.hero==0 and not hint.now and hint.highlight,"slam prepares the Guard button")
	verify(hint.phase=="PREPARE" and hint.role==0,"the initial cue identifies the Guard response and its timing")
	verify(hint.title.contains("SLAM") and hint.instruction.contains("PREPARE"),"warning identifies attack and preparation")
	e.anim=e.windup-0.5; hint=b._combat_hint()
	verify(hint.now and hint.instruction.contains("NOW"),"effective Guard window asks for action")
	verify(hint.phase=="NOW","the cue changes phase as the response window opens")
	var touch := InputEventScreenTouch.new()
	touch.pressed = true
	touch.position = b._skill_rect(hint.hero,b._response_slot(hint.hero)).get_center()
	b._input(touch)
	verify(b.response_feedback_serial==0 and b._combat_hint().instruction.contains("ACTIVE"),"Guard press is active without premature success")
	verify(b.heroes[0].charges==1 and b._combat_hint().phase=="ACTIVE" and not b._combat_hint().highlight,"the right button spends one charge and stops demanding input")
	advance(0.6)
	verify(b.response_feedback=="GUARD SUCCESS" and b.response_detail.contains("75%"),"partial block feedback reports actual mitigation")
	verify(b.response_feedback_serial==1,"one success per resolved block")
	verify(b._active_threat().is_empty(),"impact removes the attack warning")
	setup(); e=threat("slam",0.2); b.use_skill(0,1); advance(0.3)
	verify(b.response_feedback=="PERFECT GUARD SUCCESS" and b.response_detail.contains("enemy exposed"),"perfect block reports vulnerability immediately")
	setup(); e=threat("howl",0.45)
	verify(b._combat_hint().hero==1,"cast recommends Wizard")
	b.use_skill(1,1)
	verify(b.response_feedback_serial==0,"Disrupt cast has no success before hitting")
	advance(0.2)
	verify(b.response_feedback.contains("DISRUPT SUCCESS") and b._combat_hint().is_empty(),"interrupt success cancels warning at hit time")
	setup(); e=threat("howl",0.04)
	verify(b._combat_hint().phase=="TOO LATE" and not b._combat_hint().highlight and not b._combat_hint().instruction.contains("NOW"),"late Disrupt is not highlighted as a viable response")
	b.use_skill(1,1); advance(0.3)
	verify(b.response_feedback_serial==0,"failed late interrupt never displays success")
	setup(); e=threat("pounce",0.2)
	verify(b._combat_hint().hero==3 and b._combat_hint().now,"pounce highlights Ranger at the right time")
	b.use_skill(3,0); advance(0.3)
	verify(b.response_feedback=="PERFECT SIDESTEP SUCCESS","successful evasion displays immediate feedback")
	setup(); e=threat("howl",0.2); b.use_skill(3,0); advance(0.3)
	verify(b.response_feedback_serial==0,"wrong response never claims success")
	setup(); e=threat("rend",0.1); e.target=0; advance(0.2)
	hint=b._combat_hint()
	verify(hint.hero==2 and hint.recovery and hint.highlight,"injury offers the actual automatic healing target")
	b.use_skill(2,0)
	verify(b.response_feedback_serial==0,"Recover press waits for healing to resolve")
	advance(0.25)
	verify(b.response_feedback=="RECOVER SUCCESS" and b.response_detail.contains("wound cleared"),"actual recovery and wound removal are reported")
	verify(b._combat_hint().is_empty(),"recovery cue disappears after healing")
	setup(); b.heroes[0].hp=0
	verify(b._combat_hint().hero==2 and b._combat_hint().title.contains("REVIVE"),"downed ally offers revival")
	b.use_skill(2,0); advance(0.25)
	verify(b.response_feedback=="REVIVE SUCCESS","actual revival gets success feedback")
	setup(); e=threat("slam",0.5); b.heroes[0].charges=0; b.heroes[0].recharge=8
	hint=b._combat_hint()
	verify(hint.phase=="RECHARGING" and not hint.highlight and hint.instruction.contains("RECHARGING"),"empty charges keep warning but do not mark an unusable button")
	b.heroes[0].charges=1
	b.heroes[0].stun=1.0
	hint=b._combat_hint()
	verify(hint.phase=="NOT READY" and not hint.highlight,"a stunned responder retains the warning without a call to tap")
	b.heroes[0].hp=0
	hint=b._combat_hint()
	verify(hint.phase=="DOWN" and not hint.highlight,"a down trial responder is identified even during the NOW window")
	setup(); e=threat("pounce",0.2); b.enemies[0].hp=0
	verify(b._combat_hint().is_empty(),"enemy death removes stale warning")
	setup(); e=threat("slam",0.2); b.use_skill(0,1); advance(0.3)
	b.paused=true
	var life: float=b.response_feedback_left
	advance(0.5)
	verify(is_equal_approx(b.response_feedback_left,life),"pause freezes success display time")
	b.paused=false; b.speed=2; advance(0.4)
	verify(absf(b.response_feedback_left-(life-0.4))<0.01,"x2 keeps success feedback readable for the same real time")
	advance(1.0)
	verify(b.response_feedback_left==0,"success feedback expires")
	setup(); e=threat("slam",1.5); b.paused=true
	var left: float=b._combat_hint().remaining
	advance(0.3)
	verify(is_equal_approx(b._combat_hint().remaining,left),"pause freezes warning countdown")
	b.paused=false; b.speed=2; advance(0.2)
	verify(absf(b._combat_hint().remaining-(left-0.4))<0.01,"warning countdown follows x2 combat")
	setup(); e=threat("rend",1.5)
	verify(b._combat_hint().hero==0 and not b._combat_hint().recovery,"rend warns before impact instead of asking to heal too early")
	setup(); b.heroes[0].hp=250; b.heroes[0].recent_time=3; b.heroes[0].recent_loss=90
	b.enemies[0].kind="necromancer"
	e=threat("howl",1.3); b.use_skill(2,0); advance(0.3)
	verify(b.response_feedback=="RECOVER SUCCESS","healing success also appears during another enemy windup")
	verify(b._combat_hint().hero==1 and b._combat_hint().title.contains("CAST"),"success never suppresses the current attack warning")
	b.reset_game()
	verify(b.response_feedback_serial==0 and b.response_feedback_left==0 and b._combat_hint().is_empty(),"new run clears feedback and warning")
	b.queue_free()
	print("REACTION UI TEST: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

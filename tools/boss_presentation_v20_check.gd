extends SceneTree
## Presentation clock + normal full-stage comparison, using isolated save data.
const Fighter=preload("res://scripts/fighter.gd")
const BossPresentation=preload("res://scripts/boss_presentation.gd")
var b: Node
var count := 0
var failed := false

func _initialize() -> void: call_deferred("run")
func verify(ok: bool, label: String) -> void:
	count+=1
	if not ok: failed=true; printerr("FAIL: ",label)
func frames(n: int) -> void:
	for i in range(n): b._process(1.0/60.0)
func boss_setup() -> Dictionary:
	b.reset_game(); b.start_battle()
	b.road.phase="boss"; b._spawn_boss()
	for h in b.heroes: h.timer=999; h.move_speed=0
	b.boss.pos=Vector2(520,718); b.boss.timer=999; b.boss.move_speed=0
	return b.boss
func threat_setup(key: String, remaining: float) -> Dictionary:
	b.reset_game(); b.start_battle()
	b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes: h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(500,718); e.timer=999; e.move_speed=0; e.special_cd=999
	b._begin_threat(e,key); e.anim=e.windup-remaining; e.target=0
	return e
func full_run(enabled: bool, manual: bool=false) -> Dictionary:
	b.reset_game(); b.presentation.enabled=enabled; b.start_battle(); b.auto_mode=not manual
	var wall_frames := 0
	var held_frames := 0
	var travelled := {}
	while b.state in ["battle","finishing"] and wall_frames<21600:
		if manual and not b.presentation.blocks_simulation():
			var threat: Dictionary=b._active_threat()
			if not threat.is_empty():
				var left: float=threat.windup-threat.anim
				if threat.move_key=="howl" and left<0.4 and left>0.18: b.use_skill(1,1,false)
				elif threat.move_key=="slam" and left<0.2: b.use_skill(0,1,false)
				elif threat.move_key=="pounce" and left<0.2: b.use_skill(3,0,false)
			var weak: Dictionary=b._healing_target()
			if not weak.is_empty() and (weak.hp==0 or float(weak.hp)/weak.max_hp<0.75): b.use_skill(2,0,false)
		if b.presentation.blocks_simulation(): held_frames+=1
		if b.road.phase=="travel": travelled[b.road.cleared]=true
		b._process(1.0/60.0); wall_frames+=1
	return {"state":b.state,"hp":b._party_hp(),"battle_seconds":b.battle_time,"responses":b.response_stats.duplicate(),
		"threats":b.threat_history.duplicate(),"boss_defeated":b.road.boss_defeated,"wall_frames":wall_frames,
		"held_frames":held_frames,"travelled":travelled,"stars":b.run_stars,"seen":b.presentation.seen.duplicate()}

func run() -> void:
	var p: Node=root.get_node("Progress"); p.save_path="user://boss_presentation_v20.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	var e:=boss_setup()
	verify(b.presentation.shot.kind=="intro" and b.presentation.blocks_simulation(),"Boss spawn begins one safe introduction")
	verify(e.hp==4200 and e.damage==18 and e.rate==2.8 and e.cycle==0,"Boss baseline combat numbers stay unchanged")
	var pos: Vector2=e.pos
	var timer: float=e.special_cd
	var recharge: float=b.heroes[0].recharge
	var clock: float=b.clock
	verify(not b.use_skill(0,1) and not b.use_skill(1,0),"intro prevents both response and ordinary skill spending")
	frames(18)
	verify(b.clock==clock and e.pos==pos and e.special_cd==timer and b.heroes[0].recharge==recharge,"intro freezes positions, threats and recharge")
	verify(absf(b.presentation.shot.age-0.3)<0.001,"intro has its own bounded presentation clock")
	b.paused=true; var age: float=b.presentation.shot.age; frames(30)
	verify(b.presentation.shot.age==age and b.clock==clock,"pause freezes the cinematic too")
	b.paused=false; b.speed=2; frames(12)
	verify(absf(b.presentation.shot.age-age-0.2)<0.001,"x2 keeps the short Boss title readable for the same real duration")
	frames(48)
	verify(not b.presentation.cutscene_locked() and b.clock>clock,"combat resumes automatically after introduction")
	b.presentation.begin("intro",e.id)
	verify(b.presentation.shot.is_empty(),"same Boss cannot repeat its introduction")
	verify(b._combat_hint().is_empty(),"no warning is invented by cinematic playback")

	e=threat_setup("slam",0.2); var hp: int=b._party_hp()
	b.use_skill(0,1)
	verify(not b.presentation.stopped(),"button press alone cannot trigger Perfect hitstop")
	frames(13)
	verify(b.response_stats.perfect==1 and b.presentation.stopped() and b._party_hp()==hp,"actual Perfect outcome starts 70 ms hold after damage is negated")
	clock=b.clock; var stun: float=e.stun; pos=e.pos
	var fx_age: float=b.response_fx.events[0].age
	frames(2)
	verify(b.clock==clock and e.stun==stun and e.pos==pos and b.response_fx.events[0].age==fx_age,"hitstop freezes combat, recoil and existing 3D FX together")
	var cleric_mp: float=b.heroes[2].mp
	verify(b.use_skill(2,1) and b.use_skill(2,1) and b.buffered_skills.size()==1,"repeated taps buffer at most one skill per hero")
	verify(b.heroes[2].mp==cleric_mp,"buffered input consumes no MP during freeze")
	verify(not b.use_skill(-1,0) and not b.use_skill(4,1),"invalid inputs cannot enter the buffer")
	b.paused=true
	verify(not b.use_skill(3,0) and b.buffered_skills.size()==1,"pause does not buffer new skill input")
	var stop: float=b.presentation.hitstop_left; frames(12)
	verify(b.presentation.hitstop_left==stop,"pause freezes remaining Perfect hold time")
	b.paused=false; frames(8)
	verify(b.buffered_skills.is_empty() and b.heroes[2].mp<cleric_mp-34,"resume revalidates and spends the buffered ordinary skill exactly once")
	verify(b.clock>clock and e.stun<stun,"all simulation clocks resume together without catch-up")
	b.presentation.impulse(999,99)
	verify(absf(b.presentation.camera_offset())<=BossPresentation.MAX_SHAKE and b.presentation.shake_duration<=0.35,"shake amplitude and lifetime are capped")
	for i in range(30):
		b.presentation.tick(1.0/60.0,false)
	verify(is_zero_approx(b.presentation.camera_offset()),"shake always returns exactly to the logical camera")

	e=threat_setup("slam",0.2); b.use_skill(0,1); frames(13)
	b.use_skill(3,0); b.heroes[3].hp=0; var charges: int=b.heroes[3].charges; frames(8)
	verify(b.heroes[3].charges==charges and b.buffered_skills.is_empty(),"queued input for a now-dead hero is discarded without cost")
	e=threat_setup("slam",0.6); b.use_skill(0,1); frames(38)
	verify(b.response_stats.guard==1 and b.response_stats.perfect==0 and not b.presentation.stopped(),"ordinary Guard does not trigger a Perfect freeze")
	e=threat_setup("howl",0.04); b.use_skill(1,1); frames(20)
	verify(b.response_stats.disrupt==0 and not b.presentation.stopped(),"failed Disrupt has no success freeze")
	p.reduce_motion=true
	e=threat_setup("slam",0.2); b.use_skill(0,1); frames(16)
	verify(b.response_stats.perfect==1 and not b.presentation.stopped(),"Reduce Motion retains Perfect gameplay but removes hitstop")
	b.presentation.impulse(6,0.3)
	verify(is_zero_approx(b.presentation.camera_offset()),"Reduce Motion removes camera shake")
	p.reduce_motion=false
	e=threat_setup("slam",0.2); b.speed=2; b.use_skill(0,1); frames(7)
	clock=b.clock; fx_age=b.response_fx.events[0].age; frames(3)
	verify(b.clock==clock and b.response_fx.events[0].age==fx_age,"x2 cannot advance FX or combat during Perfect hold")
	frames(3); clock=b.clock; b._process(1.0/60.0)
	verify(absf(b.clock-clock-1.0/30.0)<0.001,"x2 resumes at double simulation speed after hold")

	e=boss_setup(); b.presentation.tick(2.0,false); e.hp=1600; e.special_cd=0; b.threat_gap=0
	b._process(1.0/60.0)
	verify(e.enraged and b.presentation.shot.kind=="enrage","existing 40 percent enrage starts one phase-change cue")
	verify(absf(e.rate-2.38)<0.001 and e.move_key=="slam" and e.cycle==1,"enrage keeps the original rate and fixed move cycle")
	verify(absf(e.windup-1.8*0.87)<0.001,"enrage preserves the original 87 percent windup")
	var windup_age: float=e.anim; clock=b.clock; hp=b._party_hp(); frames(20)
	verify(e.anim==windup_age and b.clock==clock and b._party_hp()==hp,"phase-change cue never consumes the player's response window")
	verify(b._combat_hint().is_empty(),"phase-change and action prompts never overlap")
	frames(34)
	verify(not b.presentation.cutscene_locked() and not b._combat_hint().is_empty(),"original live warning returns after phase-change cue")
	b.presentation.begin("enrage",e.id)
	verify(b.presentation.shot.is_empty(),"enrage cannot replay for the same Boss")
	for key in ["slam","howl","pounce","rend"]:
		b._begin_threat(e,key); e.anim=e.windup-e.hold; e.released=false
		var motion: Dictionary=b._actor_motion(e)
		verify(absf(motion.angle)<=0.08 and motion.scale.y>=0.89 and motion.scale.y<=1.04,"Boss %s pose adds bounded weight without replacing art"%key)
		var calm: Dictionary=BossPresentation.sample_motion(e,{},true)
		verify(calm.angle==0 and calm.scale==Vector2.ONE,"Reduce Motion neutralizes Boss %s body motion"%key)

	b.presentation.begin("intro",999)
	b.buffered_skills[2]=0
	b._hurt(e,99999,Color.WHITE)
	verify(e.hp==0 and b.presentation.shot.kind=="defeat" and not b.presentation.blocks_simulation(),"real death supersedes prior cutscene and allows the fall to run")
	verify(b.buffered_skills.is_empty(),"Boss death discards pending input")
	var coins: int=b.coins; age=b.presentation.shot.age
	b._hurt(e,99999,Color.WHITE)
	verify(b.coins==coins and b.presentation.shot.age==age,"repeated damage cannot repeat death rewards or presentation")
	frames(16)
	verify(b._reaction_frame(e)==Fighter.atlas[e.get("skin",e.kind)].poses.down and e.death_landing_fx,"Boss death retains actual down pose and one landing effect")
	frames(65)
	verify(b.state=="won" and b.road.boss_defeated and b.presentation.shot.is_empty(),"defeat cue yields to the normal one-time result screen")
	b.reset_game()
	verify(b.presentation.seen.is_empty() and b.presentation.shot.is_empty() and b.buffered_skills.is_empty() and b.presentation.camera_offset()==0,"restart removes all presentation and queued-input state")

	for manual in [false,true]:
		var baseline:=full_run(false,manual)
		var cinematic:=full_run(true,manual)
		print("FULL RUN ","manual" if manual else "auto",": ",JSON.stringify(cinematic))
		verify(cinematic.state=="won" and cinematic.boss_defeated,"live v20 %s run clears the complete stage"%str(manual))
		verify(cinematic.responses==baseline.responses and cinematic.hp==baseline.hp and cinematic.threats==baseline.threats and cinematic.stars==baseline.stars,"presentation preserves full-run responses, HP, cycle and rewards %s"%str(manual))
		verify(absf(cinematic.battle_seconds-baseline.battle_seconds)<0.001,"presentation holds do not change simulated combat duration %s"%str(manual))
		verify(cinematic.wall_frames-baseline.wall_frames==cinematic.held_frames and cinematic.held_frames>120,"only deliberate presentation frames extend playback %s"%str(manual))
		verify(cinematic.travelled.size()==4 and cinematic.seen.size()==3,"all wave transitions and exactly intro/enrage/death execute %s"%str(manual))
	b.queue_free(); await process_frame
	print("BOSS PRESENTATION V20 CHECK: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

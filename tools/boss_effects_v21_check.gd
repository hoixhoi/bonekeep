extends SceneTree
## Live V21 events, bounded resources, and natural runs with V20 enabled.
const Fighter=preload("res://scripts/fighter.gd")
var b: Node
var count := 0
var failed := false
func _initialize() -> void: call_deferred("run")
func verify(ok: bool, label: String) -> void:
	count+=1
	if not ok: failed=true; printerr("FAIL: ",label)
func frames(n: int) -> void:
	for i in range(n): b._process(1.0/60.0)
func setup(key: String="slam", left: float=0.5) -> Dictionary:
	# Isolate the V21 warning budget; the wolf suite covers shared rendering.
	b.reset_game(); b.boss_effects.enabled=true; b.wolf_fx.enabled=false; b.start_battle()
	b.road.phase="boss"; b._spawn_boss(); b.presentation.tick(2,false)
	for h in b.heroes: h.timer=999; h.move_speed=0
	var e: Dictionary=b.boss
	e.pos=Vector2(520,718); e.timer=999; e.move_speed=0; e.special_cd=999
	b._begin_threat(e,key); e.anim=e.windup-left; e.target=0
	b._sync_boss_effects()
	return e
func event_of(kind: String) -> Dictionary:
	for event in b.response_particles.events:
		if event.kind==kind: return event
	return {}
func full_run(enabled: bool, manual: bool) -> Dictionary:
	b.reset_game(); b.boss_effects.enabled=enabled; b.presentation.enabled=true; b.wolf_fx.enabled=true
	b.start_battle(); b.auto_mode=not manual
	var coins: int=b.coins
	var wall_frames := 0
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
		b._process(1.0/60.0); wall_frames+=1
	return {"state":b.state,"hp":b._party_hp(),"responses":b.response_stats.duplicate(),"threats":b.threat_history.duplicate(),
		"battle_seconds":b.battle_time,"stars":b.run_stars,"earned_coins":b.coins-coins,"wall_frames":wall_frames}
func run() -> void:
	var p: Node=root.get_node("Progress"); p.save_path="user://boss_effects_v21.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	var e := setup("slam",1.0)
	verify(not b.boss_vfx_warning.is_empty() and not b.boss_vfx_warning.now,"slam has a PREPARE ground warning")
	verify(b.boss_vfx_warning.remaining==b.boss_vfx_hint.remaining and b.boss_vfx_warning.highlight==b.boss_vfx_hint.highlight,"geometry and Guard use the same hint snapshot")
	verify(b.response_fx.warning.back.get_child_count()==2 and b.response_fx.warning.front.get_child_count()==2,"raised warning has bounded front/rear meshes")
	verify(b.response_fx.events.is_empty(),"persistent warning does not consume response event slots")
	verify(b.response_fx.front_view.size==Vector2i(432,480) and b.response_fx.front_view.msaa_3d==Viewport.MSAA_DISABLED,"warning uses the half-resolution pixel-art render budget")
	var warning_node: Node=b.response_fx.warning.front
	e.anim=e.windup-0.3; b._sync_boss_effects()
	verify(b.boss_vfx_warning.now and b.response_fx.warning.front==warning_node,"NOW updates the same warning slot without rebuilding")
	var origin: Vector2=b.boss_vfx_warning.anchor
	e.pos.x+=30; b._sync_boss_effects()
	verify(absf(b.boss_vfx_warning.anchor.x-origin.x-30)<0.001,"ground warning follows the actual Boss foot")
	for i in range(5): b.response_fx.spawn("recover",Vector2(300,700))
	verify(b.response_fx.events.size()==4 and b.response_fx.warning.front==warning_node,"four response effects coexist with persistent warning")
	verify(b.response_fx.front_view.size==Vector2i(864,960) and b.response_fx.front_view.msaa_3d==Viewport.MSAA_2X,"response events restore the original 3D quality")
	b.heroes[0].charges=0; b._sync_boss_effects()
	verify(not b.boss_vfx_warning.highlight and not b.boss_vfx_warning.available,"empty Guard charges never produce a ready highlight")
	b.heroes[0].charges=2; b.heroes[0].hp=0; b._sync_boss_effects()
	verify(not b.boss_vfx_warning.highlight,"downed Warrior never produces a ready highlight")
	for key in ["howl","pounce"]:
		e=setup(key)
		verify(b.boss_vfx_warning.is_empty() and b.response_fx.warning.is_empty(),"%s does not falsely recommend Guard"%key)
	e=setup("rend")
	verify(b.boss_vfx_warning.move=="rend" and b.boss_vfx_hint.hero==0,"rend retains the existing Guard hint")
	b._break_threat(e,false); b._sync_boss_effects()
	verify(b.response_fx.warning.is_empty() and b.boss_vfx_warning.is_empty(),"cancelled windup immediately clears the telegraph")
	verify(b.response_fx.front_view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"empty persistent slot stops viewport rendering")
	e=setup(); var age: float=b.boss_effects.age; var anim: float=e.anim
	var energy: float=b.boss_vfx_warning.energy
	b.paused=true; frames(20)
	verify(b.boss_effects.age==age and e.anim==anim and b.boss_vfx_warning.energy==energy,"pause freezes warning progress and all V21 simulation")
	b.paused=false; b.speed=2; frames(3)
	verify(absf(e.anim-anim-0.1)<0.001 and absf(b.boss_effects.age-age-0.1)<0.001,"x2 advances V21 with exactly the battle timestep")
	e=setup("slam",0.2); var hp: int=b._party_hp()
	b.use_skill(0,1); b._sync_boss_effects()
	verify(b.response_fx.events.is_empty() and event_of("perfect_guard").is_empty(),"Guard press alone creates no successful impact")
	verify(not b.boss_vfx_warning.highlight,"active Guard does not ask for another cast")
	frames(13)
	verify(b._party_hp()==hp and b.response_stats.perfect==1,"Perfect retains zero damage and the original timing window")
	verify(b.response_fx.events.size()==1 and b.response_fx.events[0].has("hex"),"actual Boss Perfect creates a hexagonal curved shield")
	var impact := event_of("perfect_guard")
	verify(not impact.is_empty() and b.response_particles.last_guard_key=="%d:%d"%[e.id,e.threat_id],"actual outcome creates one keyed contact explosion")
	var contact: Vector2=impact.anchor; var ground: Vector2=impact.foot
	b.response_particles.perfect_guard(e.id,e.threat_id,contact,ground)
	verify(b.response_particles.events.size()==1,"repeated same-threat presentation cannot duplicate the impact")
	verify(b.response_fx.warning.is_empty(),"resolved attack clears the warning before impact rendering")
	age=impact.age; frames(2)
	verify(impact.age==age and b.presentation.stopped(),"Perfect hold freezes contact sparks and shockwave")
	b.presentation.hitstop_left=0; b.heroes[0].pos.x-=10; frames(1)
	verify(impact.anchor==contact and impact.foot==ground,"shockwave and sparks remain at the real contact world position")
	b.paused=true; age=impact.age; frames(10)
	verify(impact.age==age,"pause freezes an active impact")
	b.paused=false; frames(45)
	verify(event_of("perfect_guard").is_empty() and b.response_fx.events.is_empty(),"all impact geometry expires within its bounded lifetime")
	e=setup("slam",0.6); b.use_skill(0,1); frames(38)
	verify(b.response_stats.perfect==0 and b.response_stats.guard==1 and event_of("perfect_guard").is_empty(),"ordinary Guard has no Perfect shockwave")
	verify(not b.response_fx.events[0].has("hex"),"ordinary Guard keeps the original shield")
	e=setup("slam",0.02); frames(3)
	verify(b.response_stats.missed==1 and event_of("perfect_guard").is_empty(),"failed response does not show a Perfect contact")
	e=setup("pounce",0.2); b.use_skill(3,0); frames(13)
	verify(b.response_stats.perfect==1 and event_of("perfect_guard").is_empty(),"Perfect Sidestep does not produce Guard-only effects")
	e=setup("howl",0.5); b.use_skill(1,1); frames(12)
	verify(b.response_stats.disrupt==1 and event_of("perfect_guard").is_empty(),"Disrupt keeps its own existing effects")
	e=setup(); e.hp=1600; e.enraged=false; e.state="idle"; b.reaction_animations.clear()
	b._try_enemy_special(e,200,0); b._sync_boss_effects()
	verify(e.enraged and b.boss_effects.enraged and b.boss_effects.burst==0,"actual 40 percent transition starts the one enrage burst")
	verify(b.boss_vfx_warning.is_empty(),"enrage presentation hides live action warnings safely")
	anim=e.anim; age=b.boss_effects.age; frames(12)
	verify(e.anim==anim and b.boss_effects.age==age and b.boss_effects.burst>0,"burst uses presentation time while simulation aura stays frozen")
	var burst: float=b.boss_effects.burst
	b.paused=true; frames(10)
	verify(b.boss_effects.burst==burst,"pause freezes the cinematic burst as well")
	b.paused=false; b.speed=2; frames(6)
	verify(absf(b.boss_effects.burst-burst-0.1/0.85)<0.001,"enrage burst retains real-time duration at x2")
	frames(45)
	verify(b.boss_effects.burst<0 and b.boss_effects.enraged,"burst ends while low-density enrage aura persists")
	b.presentation.begin("enrage",e.id); b._sync_boss_effects()
	verify(b.boss_effects.burst<0,"the same Boss cannot replay the awakening burst")
	p.reduce_motion=true; b._sync_boss_effects()
	verify(b.boss_effects.reduced_motion,"Reduce Motion switches active aura immediately")
	e=setup(); b._sync_boss_effects()
	verify(is_equal_approx(b.boss_vfx_warning.energy,clampf(0.46+0.38*b.boss_vfx_warning.progress+0.12,0.32,1.0)),"Reduce Motion warning brightness has no pulse")
	e=setup("slam",0.2); b.use_skill(0,1); frames(15)
	verify(b.response_stats.perfect==1 and not b.presentation.stopped() and not event_of("perfect_guard").is_empty(),"Reduce Motion keeps safe Perfect feedback and zero gameplay changes")
	verify(b.response_fx.events[0].pulse.scale==Vector3.ONE and not b.response_fx.events[0].pieces[0].node.visible,"reduced Perfect shield is static and disables flying sparks")
	p.reduce_motion=false
	e=setup(); e.enraged=true; b._sync_boss_effects()
	var data: Dictionary=Fighter.sprite("wolf",5)
	var texture: Texture2D=b.boss_effects._crack_texture(data)
	var image: Image=texture.get_image()
	var source: Image=b.boss_effects.source_images[data.texture.resource_path]
	var clipped := true; var lit := 0
	for y in range(image.get_height()):
		for x in range(image.get_width()):
			if image.get_pixel(x,y).a>0:
				lit+=1
				clipped=clipped and source.get_pixelv(Vector2i(data.region.position)+Vector2i(x,y)).a>=0.1
	verify(lit>0 and clipped,"body cracks are clipped to the original pose alpha")
	verify(b.boss_effects._crack_texture(data)==texture and b.boss_effects.crack_textures.size()==1,"pose overlay is cached rather than regenerated per draw")
	b._hurt(e,99999,Color.WHITE)
	verify(b.boss_effects.boss_id==-1 and b.response_fx.warning.is_empty() and event_of("perfect_guard").is_empty(),"Boss death immediately clears persistent and contact VFX")
	verify(b.presentation.shot.kind=="defeat","V21 death clearing preserves V20 defeat presentation")
	for i in range(12): setup(); b.reset_game()
	verify(b.response_fx.front_world.get_child_count()==5 and b.response_fx.back_world.get_child_count()==5 and not b.wolf_fx.front.visible and not b.wolf_fx.back.visible and not b.wolf_fx.active and not b.wolf_fx.awakening.front.visible and not b.wolf_fx.awakening.back.visible and not b.wolf_fx.awakening.active,"repeated resets release warning and event nodes while retaining only the hidden bounded wolf and awakening caches")
	verify(b.boss_effects.boss_id==-1 and b.response_particles.last_guard_key=="","reset clears all active V21 state and deduplication")
	verify(b.response_fx.warning_meshes.size()==4 and b.boss_effects.crack_textures.size()==1,"resource caches remain bounded across resets")
	e=setup(); b.state="lost"; b._sync_boss_effects()
	verify(b.boss_effects.boss_id==-1 and b.response_fx.warning.is_empty(),"loss/results clear persistent VFX")
	for manual in [false,true]:
		var baseline := full_run(false,manual)
		var enhanced := full_run(true,manual)
		print("V21 FULL RUN ","manual" if manual else "auto",": ",JSON.stringify(enhanced))
		verify(enhanced.state=="won","V21 natural %s run completes the stage"%str(manual))
		verify(enhanced==baseline,"V21 preserves HP, response counts, cycle, timing, stars and earned coins %s"%str(manual))
		verify(b.boss_effects.boss_id==-1 and b.response_fx.warning.is_empty(),"complete run leaves no persistent VFX %s"%str(manual))
	b.queue_free(); await process_frame
	print("BOSS EFFECTS V21 CHECK: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

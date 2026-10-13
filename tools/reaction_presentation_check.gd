extends SceneTree
## v17+v18: real response integration, unchanged mechanics, v15 landing continuity.
const Motion=preload("res://scripts/reaction_motion.gd")
const Fighter=preload("res://scripts/fighter.gd")
var b: Node
var count := 0
var failed := false

func _initialize() -> void: call_deferred("run")
func verify(ok: bool, label: String) -> void:
	count+=1
	if not ok: failed=true; printerr("FAIL: ",label)
func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))
func setup(key: String="slam", left: float=0.2) -> Dictionary:
	b.reset_game(); b.start_battle()
	b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes: h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(500,718); e.timer=999; e.move_speed=0; e.special_cd=999
	b._begin_threat(e,key); e.anim=e.windup-left; e.target=0
	return e
func run() -> void:
	var p=root.get_node("Progress")
	p.save_path="user://reaction_presentation_check.cfg"
	b=load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(b); b.set_process(false)
	# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
	if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
	var e:=setup()
	var hp: int=b._party_hp()
	b.use_skill(0,1)
	verify(b.response_fx.events.is_empty(),"pressing Guard is not a success effect")
	advance(0.25)
	verify(b.response_stats.guard==1 and b._party_hp()==hp,"perfect Guard still prevents all damage")
	verify(b.response_fx.events.size()==1 and b.response_fx.events[0].kind=="guard","one real impact creates one shield")
	var event: Dictionary=b.response_fx.events[0]
	verify(event.front.get_child(0) is MeshInstance3D and event.front.get_child(0).mesh is ArrayMesh,"shield has actual curved geometry")
	verify(b.response_fx.front_view.own_world_3d and b.response_fx.back_view.own_world_3d,"3D layers are isolated worlds")
	verify(event.follow_id==0 and event.anchor.is_equal_approx(b._guard_anchor(b.heroes[0])),"shield anchors to the protected actor")
	verify(b.heroes[0].guard_impact>0 and b._reaction_animation(e).kind=="guard","hero braces while enemy stiffens")
	var age: float=event.age
	b.paused=true; advance(0.5)
	verify(event.age==age,"pause freezes meshes and effect age")
	b.paused=false; b.speed=2; advance(0.1)
	verify(absf(event.age-age-0.2)<0.001,"x2 shares combat clock")
	b.speed=1; advance(0.8)
	verify(b.response_fx.events.is_empty(),"expired shield releases nodes")
	verify(b.response_fx.front_view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"idle 3D rendering is disabled")
	e=setup("slam",0.6); hp=b._party_hp(); b.use_skill(0,1); advance(0.65)
	verify(b._party_hp()==hp-21 and b.response_fx.events.size()==1,"ordinary Guard keeps 75 percent mitigation")
	e=setup("slam",1.1); b.use_skill(0,1); advance(1.2)
	verify(b.response_stats.guard==0 and b.response_fx.events.is_empty(),"expired Guard cannot show success geometry")
	e=setup("howl",0.5)
	var origin: Vector2=e.pos
	hp=b._party_hp(); b.use_skill(1,1); advance(0.18)
	verify(b.response_stats.disrupt==1 and b._party_hp()==hp,"Disrupt preserves original success and damage behavior")
	verify(b.response_fx.events.size()==1 and b.response_fx.events[0].kind=="disrupt","cancelled cast creates Disrupt meshes")
	event=b.response_fx.events[0]
	verify(event.pieces.size()==12 and event.back.get_child_count()>0 and event.front.get_child_count()>0,"shattered ring has both rear and front geometry")
	var cast_point: Vector2=event.anchor
	advance(0.20)
	verify(e.pos.x>origin.x+65 and b._reaction_offset(e)==Vector2.ZERO,"enemy 2x retreat changes actual world position once")
	verify(event.anchor==cast_point,"shattered cast remains at the impact point while enemy falls")
	var landed: Vector2=e.pos
	advance(1.4)
	verify(e.pos.is_equal_approx(landed) and b._reaction_animation(e).is_empty(),"enemy stands at its landing, never snaps to old anchor")
	verify(b.response_fx.events.is_empty(),"Disrupt geometry has bounded lifetime")
	e=setup("howl",0.04); b.use_skill(1,1); advance(0.3)
	verify(b.response_stats.disrupt==0 and b.response_fx.events.is_empty(),"late cast has no success shards")
	e=setup("slam",0.05); origin=b.heroes[0].pos; advance(0.28)
	landed=b.heroes[0].pos
	verify(landed.x<origin.x-65 and b._reaction_offset(b.heroes[0])==Vector2.ZERO,"failed hero uses doubled actual retreat")
	advance(0.6)
	verify(b.heroes[0].pos.is_equal_approx(landed),"hero rises at actual landing position")
	b.heroes[0].move_speed=125; e.hp=0; advance(0.1)
	advance(1.4) # Includes the existing 1.1-second wave recovery pause.
	verify(b.heroes[0].pos.x>landed.x and b.heroes[0].state=="walk","next-wave walking resumes from the landing")
	setup("pounce",0.05); b.heroes[0].hp=100
	b.use_skill(2,0); b.use_skill(3,0); advance(0.3)
	verify(b.heroes[0].hp==235 and b.response_stats.evade==1,"polished evade preserves paid ally healing")
	for h in b.heroes:
		verify(b._reaction_animation(h).kind=="evade","all four heroes perform the successful retreat")
		var reduced: Dictionary=Motion.sample(h,b._reaction_animation(h),true)
		verify(reduced.angle==0 and reduced.scale==Vector2.ONE,"Reduce Motion disables decorative body movement")
	setup()
	var unit: Dictionary=b.heroes[0]
	Fighter.attack(unit,e.id); unit.anim=0.25
	var anticipation: Dictionary=Motion.sample(unit,{},false)
	unit.released=true; unit.anim=unit.windup+0.01
	var impact: Dictionary=Motion.sample(unit,{},false)
	unit.anim=unit.duration
	var recovery: Dictionary=Motion.sample(unit,{},false)
	verify(anticipation.angle<0 and impact.angle>0 and is_zero_approx(recovery.angle),"attack has anticipation, contact and neutral recovery")
	for i in range(7): b.response_fx.spawn("disrupt",Vector2(500,650))
	verify(b.response_fx.events.size()==4,"effect count is capped even under repeated events")
	b.reset_game()
	verify(b.response_fx.events.is_empty() and b.response_fx.front_world.get_child_count()==5 and not b.wolf_fx.front.visible and not b.wolf_fx.active and not b.wolf_fx.awakening.front.visible and not b.wolf_fx.awakening.active,"restart releases every event and hides the bounded wolf/awakening mesh caches beside camera/environment/light")
	b.queue_free()
	print("REACTION PRESENTATION CHECK: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

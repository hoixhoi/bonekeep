extends SceneTree
## Event-level regression for remaining responses. No player save is touched.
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
func setup(key: String="", left: float=0.1) -> Dictionary:
	b.reset_game(); b.start_battle()
	b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos+=Vector2(140,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(640,718); e.timer=999; e.move_speed=0; e.special_cd=999
	if not key.is_empty():
		b._begin_threat(e,key); e.anim=e.windup-left; e.target=0
	return e
func effects(kind: String, three_d: bool=false) -> Array:
	var result: Array=[]
	for event in b.response_fx.events if three_d else b.response_particles.events:
		if event.kind==kind: result.append(event)
	return result
func foot(u: Dictionary) -> Vector2:
	return b._reaction_foot(u)+Vector2(b.camera_x,0)
func run() -> void:
	var p=root.get_node("Progress")
	p.save_path="user://response_effects_v19_check.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
	if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
	setup("pounce",0.12)
	var hp: int=b._party_hp()
	var missed_point: Vector2=foot(b.heroes[0])+Vector2(0,-b.heroes[0].height*0.46)
	b.use_skill(3,0)
	verify(b.response_particles.events.is_empty(),"Sidestep button press does not imply success")
	advance(0.25)
	verify(b._party_hp()==hp and b.response_stats.evade==1,"successful dodge still prevents all damage")
	verify(effects("sidestep").size()==4 and effects("miss").size()==1,"one whiff plus four living-hero trails")
	verify(effects("landing").is_empty(),"successful sidestep does not look like a damaging fall")
	verify(effects("miss")[0].anchor.is_equal_approx(missed_point),"whiff stays at vacated target position")
	var old_hits:=0
	for event in b.effects:
		if event.kind in ["impact","cleave"]: old_hits+=1
	verify(old_hits==0,"dodge no longer produces the old hit rings on unharmed heroes")
	for event in effects("sidestep"):
		verify(event.ghosts.size()>=2 and event.ghosts.size()<=3,"hero %d records a bounded real movement trail"%event.id)
		verify(event.ghosts[0].foot.x>event.ghosts.back().foot.x,"hero %d snapshots follow the actual backward travel"%event.id)
	var trail: Dictionary=effects("sidestep")[0]
	var age: float=trail.age
	var ghost_age: float=trail.ghosts[0].age
	b.paused=true; advance(0.3)
	verify(trail.age==age and trail.ghosts[0].age==ghost_age,"pause freezes wind and cached sprite snapshots")
	b.paused=false; b.speed=2; advance(0.025)
	verify(absf(trail.age-age-0.05)<0.001,"particle/snapshot age uses the x2 simulation clock")
	b.speed=1; advance(0.7)
	verify(b.response_particles.events.is_empty(),"trail, whiff and snapshots expire completely")
	setup("howl",0.05); b.use_skill(3,0); advance(0.32)
	verify(effects("sidestep").is_empty() and effects("miss").is_empty(),"wrong response never gets success trails/whiff")
	verify(effects("landing").size()==4,"real party knockdown emits four bounded landings")
	setup("slam",0.05); advance(0.12)
	verify(effects("landing").is_empty(),"dust waits until retreat has actually landed")
	advance(0.14)
	verify(effects("landing").size()==1,"one failed hit creates one landing")
	var impact: Dictionary=effects("landing")[0]
	var landed: Vector2=b.heroes[0].pos
	verify(impact.anchor.is_equal_approx(foot(b.heroes[0])),"dust is anchored at the final retreat position")
	advance(0.2)
	verify(effects("landing").size()==1 and impact.anchor==landed,"landing cannot replay every animation tick")
	advance(0.8)
	verify(b.heroes[0].pos.is_equal_approx(landed) and effects("landing").is_empty(),"dust cleanup cannot move the recovering hero")
	setup("slam",0.05); b.heroes[0].hp=1; advance(0.36)
	verify(b.heroes[0].hp==0 and effects("landing").size()==1,"fatal response fall is not counted twice as an ordinary death")
	setup(); b.heroes[0].hp=1; b._hurt(b.heroes[0],10,Color.WHITE); advance(0.12)
	verify(effects("landing").is_empty(),"ordinary death dust waits for the falling pose")
	advance(0.14)
	verify(effects("landing").size()==1,"ordinary HP-zero death also lands once")
	var corpse: Vector2=foot(b.heroes[0])
	b.use_skill(2,0); advance(0.20)
	verify(b.heroes[0].hp==135 and effects("revive",true).size()==1,"Revive starts only when HP actually returns")
	var revive: Dictionary=effects("revive",true)[0]
	verify(revive.anchor.distance_to(corpse)<2,"Revive seal starts at the fallen body's location")
	verify(revive.has("crest") and revive.orbs.size()==6,"Revive has a distinct crest and bounded orbiting lights")
	advance(0.7)
	verify(foot(b.heroes[0]).distance_to(corpse)<2,"Revive light does not drag the actor back to its old origin")
	setup(); b.heroes[0].hp=100; b.use_skill(2,0); advance(0.10)
	verify(effects("recover",true).is_empty(),"healing preparation is not a completed heal")
	advance(0.12)
	verify(b.heroes[0].hp==235 and b.heroes[2].charges==1,"normal Recover amount and one-charge cost remain unchanged")
	verify(effects("recover",true).size()==1 and effects("revive",true).is_empty(),"living heal gets the mint seal, not a revival")
	var heal: Dictionary=effects("recover",true)[0]
	verify(heal.anchor.is_equal_approx(foot(b.heroes[0])) and heal.follow_id==0,"heal follows the actual recipient's feet")
	verify(heal.back.get_child_count()>0 and heal.front.get_child_count()>0,"healing meshes occupy both sides of the 2D actor")
	var old_heals:=0
	for event in b.effects:
		if event.kind=="heal": old_heals+=1
	verify(old_heals==0,"new recovery effect replaces the old floating-cross burst")
	age=heal.age; b.paused=true; advance(0.2)
	verify(heal.age==age,"pause freezes healing geometry")
	b.paused=false; b.speed=2; advance(0.1)
	verify(absf(heal.age-age-0.2)<0.001,"x2 advances healing geometry with combat")
	b.speed=1; advance(1.0)
	verify(b.response_fx.events.is_empty() and b.response_fx.front_view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"expired recovery suspends idle 3D rendering")
	setup(); b.heroes[0].hp=100; b.use_skill(2,0); b.heroes[0].hp=b.heroes[0].max_hp; advance(0.25)
	verify(b.response_fx.events.is_empty(),"a zero-HP-change cast cannot show a heal success seal")
	setup(); b.heroes[0].hp=100; b.use_skill(2,0); advance(0.22)
	b._hurt(b.heroes[0],9999,Color.WHITE); advance(0.02)
	verify(effects("recover",true).is_empty(),"recipient death removes lingering healing geometry")
	setup("howl",0.5); b.use_skill(1,1); advance(0.38)
	verify(effects("disrupt",true).size()==1 and effects("landing").size()==1,"v18 Disrupt and its new physical landing coexist")
	verify(effects("landing")[0].anchor.is_equal_approx(foot(b.enemies[0])),"monster dust uses the real landing, not the shattered cast origin")
	setup("pounce",0.05); p.reduce_motion=true; b.use_skill(3,0); advance(0.25)
	for event in effects("sidestep"):
		verify(event.ghosts.is_empty(),"Reduce Motion removes decorative sprite ghosts")
	verify(b.response_stats.evade==1,"Reduce Motion retains normal response behavior")
	setup(); b.heroes[0].hp=100; b.use_skill(2,0); advance(0.25)
	heal=effects("recover",true)[0]
	var mote_position: Vector3=heal.orbs[0].node.position
	var rise_position: Vector3=heal.rise.position
	advance(0.2)
	verify(heal.orbs[0].node.position==mote_position and heal.rise.position==rise_position,"Reduce Motion keeps recovery motes and lift ring stationary")
	p.reduce_motion=false
	for i in range(40): b.response_particles.landing(Vector2(400,700),145)
	verify(b.response_particles.events.size()==12,"particle event count remains capped under repeated hits")
	b.reset_game()
	verify(b.response_particles.events.is_empty() and b.response_fx.events.is_empty(),"restart clears every new and old response effect")
	setup(); b.enemies.clear(); b.road.phase="boss"; b._spawn_boss()
	b.boss.pos=Vector2(650,718); b.boss.move_speed=0
	b._begin_threat(b.boss,"pounce"); b.boss.anim=b.boss.windup-0.05; b.boss.target=0
	hp=b._party_hp(); b.use_skill(3,0); advance(0.25)
	verify(b._party_hp()==hp and effects("sidestep").size()==4 and effects("miss").size()==1,"Stage 1 boss response uses the same whiff/trail system")
	b.queue_free()
	print("RESPONSE EFFECTS V19: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

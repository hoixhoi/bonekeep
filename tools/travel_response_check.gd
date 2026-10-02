extends SceneTree
## Reproduces the v13 travel freeze and checks the requested doubled recoil.
const Fighter = preload("res://scripts/fighter.gd")
var count := 0
var failed := false
var b: Node

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, label: String) -> void:
	count+=1
	if not ok:
		failed=true
		printerr("FAIL: ",label)

func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))

func travel_fixture(ahead: float=210.0) -> void:
	b.reset_game(); b.start_battle(); b.auto_mode=false
	b.road.distance=300; b.road.phase="travel"; b.road.next_encounter=1; b.road.recovery=0
	b.camera_x=300
	for h in b.heroes:
		h.pos=b.FORMATION[h.id]+Vector2(300+ahead,0)
		h.timer=999; h.hurt=0
		Fighter.state(h,"idle")

func check_march(label: String) -> void:
	travel_fixture()
	var starts: Array[Vector2]=[]
	for h in b.heroes: starts.append(h.pos)
	advance(0.4)
	for i in range(4):
		var h: Dictionary=b.heroes[i]
		verify(absf(h.pos.x-starts[i].x-38.4)<0.02,label+" ahead hero %d advances with the route"%i)
		verify(h.state=="walk",label+" ahead hero %d uses walking state"%i)
	var frames: Array[int]=[]
	for h in b.heroes: frames.append(Fighter.frame(h))
	advance(0.18)
	for i in range(4):
		verify(Fighter.frame(b.heroes[i])!=frames[i],label+" hero %d advances leg poses"%i)
	var distance: float=b.road.distance
	var pos: Vector2=b.heroes[0].pos
	var anim: float=b.heroes[0].anim
	b.paused=true; advance(0.3)
	verify(b.road.distance==distance and b.heroes[0].pos==pos and b.heroes[0].anim==anim,label+" pause freezes travel and walking")
	b.paused=false; b.speed=2; advance(0.2)
	verify(absf(b.heroes[0].pos.x-pos.x-38.4)<0.02,label+" x2 doubles travel movement")
	travel_fixture(); b.heroes[0].hp=0; var corpse: Vector2=b.heroes[0].pos
	advance(0.2)
	verify(b.heroes[0].pos==corpse and b.heroes[0].state=="down",label+" dead hero never marches")
	travel_fixture(); b.heroes[0].root=0.4; pos=b.heroes[0].pos
	advance(0.2)
	verify(b.heroes[0].pos==pos,label+" a rooted hero cannot move")
	advance(0.5)
	verify(b.heroes[0].pos.x>pos.x and b.heroes[0].state=="walk",label+" walking resumes after root expires")
	travel_fixture(); b.heroes[0].move_speed=0; pos=b.heroes[0].pos
	advance(0.2)
	verify(b.heroes[0].pos==pos,label+" zero movement speed stays zero")
	travel_fixture(); b.road.recovery=0.8; pos=b.heroes[0].pos; distance=b.road.distance
	advance(0.3)
	verify(b.road.distance==distance and b.heroes[0].pos==pos,label+" existing rest does not slide heroes forward")
	advance(0.8)
	verify(b.heroes[0].pos.x>pos.x and b.heroes[0].state=="walk",label+" all heroes march once the rest ends")
	travel_fixture(); b.road.distance=649; b.road.markers.assign([280.0,650.0,1020.0])
	advance(0.05)
	verify(b.road.phase=="encounter" and b.road.next_encounter==2 and not b.enemies.is_empty(),label+" the next wave still starts at its marker")

func response_fixture(key: String) -> Dictionary:
	b.reset_game(); b.start_battle(); b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos=b.FORMATION[h.id]+Vector2(250,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(640,718); e.timer=999; e.move_speed=0; e.special_cd=999
	b._begin_threat(e,key); e.anim=e.windup-0.1; e.target=0
	return e

func run() -> void:
	var p=root.get_node("Progress"); p.save_path="user://travel_response_check.cfg"
	p.party.assign([0,1,2,3]); p.hero_ranks.fill(0); p.auto_enabled=false; p.default_speed=1
	for scene_path in ["res://scenes/reaction_test.tscn","res://scenes/main.tscn"]:
		b=load(scene_path).instantiate(); root.add_child(b); b.set_process(false)
		# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
		if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
		check_march(scene_path)
		b.queue_free(); await process_frame
	# The same shared travel path must work for all four v7 restored heroes.
	p.party.assign([4,5,6,7])
	b=load("res://scenes/main.tscn").instantiate(); root.add_child(b); b.set_process(false)
	# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
	if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
	verify(b.heroes[0].kind=="paladin" and b.heroes[1].kind=="rogue" and b.heroes[2].kind=="druid" and b.heroes[3].kind=="gunner","restored-four fixture uses all four v7 heroes")
	check_march("restored four")
	b.queue_free(); await process_frame
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	# Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
	if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
	var e: Dictionary=response_fixture("pounce")
	b.use_skill(3,0); advance(0.29)
	for h in b.heroes:
		var old_distance: float=clampf(h.height*0.29,34,48)
		verify(absf(b._reaction_offset(h).x+old_distance*2)<0.02,"%s successful evade distance is exactly doubled"%h.kind)
		var rect: Rect2=b._sprite_rect(h)
		verify(rect.position.x>=7.99 and rect.end.x<=856.01,"%s doubled evade stays visible"%h.kind)
	response_fixture("slam"); var start_x: float=b.heroes[0].pos.x; advance(0.3)
	verify(absf(b.heroes[0].pos.x-start_x+clampf(b.heroes[0].height*0.29,34,48)*2)<0.02,"failed hero actual recoil distance is exactly doubled")
	e=response_fixture("howl"); e.anim=e.windup-0.5
	# Special anticipation is committed before retreat, so measure from the visible foot.
	start_x=b._reaction_foot(e).x+b.camera_x
	b.use_skill(1,1); advance(0.4)
	verify(absf(e.pos.x-start_x-clampf(e.height*0.29,34,48)*2)<0.02,"interrupted monster actual recoil distance is exactly doubled")
	# Real route transitions: every free, living ally moves when the route advances.
	b.reset_game(); b.start_battle(); b.auto_mode=true
	var elapsed:=0.0
	var samples:=0
	var frozen_samples:=0
	var walked_waves: Array[int]=[]
	while b.state in ["battle","finishing"] and elapsed<240:
		var phase: String=b.road.phase
		var before_distance: float=b.road.distance
		var starts: Array[Vector2]=[]
		var free: Array[bool]=[]
		for h in b.heroes:
			starts.append(h.pos)
			free.append(h.hp>0 and not Fighter.busy(h) and h.pose_time<=0 and b._reaction_animation(h).is_empty() and h.root<=0)
		b._process(1.0/60.0); elapsed+=1.0/60.0
		if phase=="travel" and b.road.phase=="travel" and b.road.cleared>0 and b.road.distance>before_distance:
			for i in range(4):
				if free[i]:
					samples+=1
					if b.heroes[i].pos.x<=starts[i].x: frozen_samples+=1
			if not b.road.cleared in walked_waves: walked_waves.append(b.road.cleared)
	verify(b.state=="won","natural Auto still completes the full reaction stage")
	verify(walked_waves==[1,2,3] and samples>100,"real movement checked after every ordinary wave, including the boss approach")
	verify(frozen_samples==0,"no unblocked living ally freezes while the route advances")
	print("NATURAL TRAVEL: samples=",samples," frozen=",frozen_samples," walked_waves=",walked_waves," state=",b.state)
	b.queue_free()
	print("TRAVEL RESPONSE TEST: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)

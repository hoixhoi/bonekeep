extends SceneTree
## Staged reaction and real wave-transition stills. No video is recorded.
var b: Node
var output_dir := "res://previews/v14"
var prefix := "v14"
var records: Array[Dictionary]=[]
var failed := false

func _initialize() -> void: call_deferred("run")

func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))

func capture(name: String, full: bool=false) -> void:
	b.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var picture=root.get_texture().get_image()
	if not full: picture=picture.get_region(Rect2i(0,490,864,440))
	var error=picture.save_png(output_dir.path_join(prefix+"_"+name+".png"))
	failed=failed or error!=OK
	var actors: Array[Dictionary]=[]
	for h in b.heroes:
		actors.append({"kind":h.kind,"world_x":h.pos.x,"state":h.state,"frame":b._reaction_frame(h),"retreat_x":b._reaction_offset(h).x})
	records.append({"name":prefix+"_"+name,"clock":b.clock,"phase":b.road.phase,"cleared":b.road.cleared,"route_distance":b.road.distance,"camera_x":b.camera_x,"heroes":actors})
	print("CAPTURE ",prefix,"_",name," result=",error)

func setup(key: String, party_shift: float=0) -> void:
	b.reset_game(); b.start_battle()
	b.camera_x=280; b.road.distance=280; b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos+=Vector2(280+party_shift,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(855,718); e.timer=999; e.move_speed=0; e.special_cd=999
	if key=="howl": e.kind="necromancer"; e.height=178
	if key=="pounce": e.kind="wolf"; e.height=143
	b._begin_threat(e,key); e.anim=e.windup-(0.5 if key=="howl" else 0.05); e.target=0

func run() -> void:
	var args=OS.get_cmdline_user_args()
	if not args.is_empty(): output_dir=args[0]
	if args.size()>1: prefix=args[1]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	var p=root.get_node("Progress"); p.save_path="user://capture_travel_and_retreat.cfg"
	p.party.assign([0,1,2,3]); p.hero_ranks.fill(0); p.auto_enabled=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	setup("howl"); await capture("enemy_before")
	b.use_skill(1,1); advance(0.4); await capture("enemy_retreat")
	setup("slam"); await capture("hero_before")
	advance(0.3); await capture("hero_failed_retreat")
	setup("pounce",140); await capture("party_before")
	b.use_skill(3,0); advance(0.28); await capture("party_evade_retreat")
	# The next two scenes use a real Auto battle, not manually assigned travel poses.
	b.reset_game(); b.start_battle(); b.auto_mode=true
	for wave in [1,2]:
		var elapsed:=0.0
		while b.state=="battle" and b.road.cleared<wave and elapsed<120:
			advance(1.0/60.0); elapsed+=1.0/60.0
		if b.road.cleared<wave:
			failed=true; printerr("FAIL: wave ",wave," did not finish"); break
		b.auto_mode=false
		while b.road.phase=="travel" and b.road.recovery>0:
			advance(1.0/60.0)
		await capture("wave%d_march_start"%wave)
		if wave==1: await capture("wave1_march_full",true)
		advance(0.18); await capture("wave%d_march_a"%wave)
		advance(0.18); await capture("wave%d_march_b"%wave)
		b.auto_mode=true
	var file=FileAccess.open(output_dir.path_join(prefix+"_capture_states.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify(records,"\t")+"\n"); file.close()
	b.queue_free()
	quit(1 if failed else 0)

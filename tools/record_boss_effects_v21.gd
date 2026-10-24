extends SceneTree
## Deterministic showcase setup, recorded by Godot Movie Maker at 30 fps.
## All displayed responses, enrage and defeat use the real battle controller.
var b: Node
var frame := 0
var marks: Array[Dictionary]=[]
var started_slam := false
var guarded := false
var damaged := false
var enraged_slam := false
var guarded_enraged := false
var defeated := false
var seen_warning := false
var seen_contact := false
var seen_shockwave := false
var seen_enrage := false
var seen_aura := false
var initial_hp := 0
var setup_ready := false
const FPS := 30
const TOTAL_FRAMES := 420

func _initialize() -> void: call_deferred("setup")

func setup() -> void:
	var p: Node=root.get_node("Progress")
	p.save_path="user://v21_video_demo.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate()
	if not b.has_method("reset_game"):
		printerr("VIDEO: import the project in the editor before recording")
		quit(1)
		return
	root.add_child(b); b.set_process(false)
	b.reset_game(); b.start_battle()
	b.camera_x=1400; b.road.distance=1400; b.road.phase="boss"
	b.road.next_encounter=3; b.road.cleared=3; b.wave=3
	b._spawn_boss()
	for h in b.heroes:
		h.pos+=Vector2(1570,0); h.timer=999; h.move_speed=0
	b.boss.pos=Vector2(2070,718); b.boss.timer=999
	b.boss.move_speed=0; b.boss.special_cd=999
	initial_hp=b._party_hp()
	setup_ready=true
	mark("intro")

func mark(label: String) -> void:
	marks.append({"event":label,"time_seconds":float(frame)/FPS,"frame":frame})
	print("VIDEO ",label," frame=",frame)

func _process(_delta: float) -> bool:
	if not setup_ready: return false
	var t := float(frame)/FPS
	if t>=1.55 and not started_slam:
		started_slam=true; b._begin_threat(b.boss,"slam"); b.boss.target=0
		mark("attack_warning")
	if started_slam and not guarded and b.boss.state=="special" and b.boss.windup-b.boss.anim<=0.22:
		guarded=b.use_skill(0,1); mark("guard_input")
	if t>=5.1 and not damaged:
		damaged=true
		var multiplier := 1.3 if b.boss.get("vulnerable",0)>0 else 1.0
		b._hurt(b.boss,ceili((b.boss.hp-1600)/multiplier),Color("#f9c086"))
		mark("enrage_threshold_damage")
	if t>=6.4 and not enraged_slam and not b.presentation.blocks_simulation():
		enraged_slam=true; b._begin_threat(b.boss,"slam"); b.boss.target=0
		mark("enraged_attack_warning")
	if enraged_slam and not guarded_enraged and b.boss.state=="special" and b.boss.windup-b.boss.anim<=0.22:
		guarded_enraged=b.use_skill(0,1); mark("enraged_guard_input")
	if t>=10.0 and not defeated:
		defeated=true; b._hurt(b.boss,99999,Color.WHITE); mark("boss_defeat")
	b._process(1.0/FPS)
	if not b.boss_vfx_warning.is_empty(): seen_warning=true
	for event in b.response_particles.events:
		if event.kind=="perfect_guard":
			if not seen_contact: mark("perfect_contact")
			seen_contact=true
			if event.age>0.09: seen_shockwave=true
	if not b.presentation.shot.is_empty() and b.presentation.shot.kind=="enrage":
		if not seen_enrage: mark("enrage_awakening")
		seen_enrage=true
	if b.boss_effects.enraged and b.boss_effects.burst<0: seen_aura=true
	frame+=1
	if frame%60==0: print("VIDEO FRAME ",frame," / ",TOTAL_FRAMES)
	if frame>=TOTAL_FRAMES:
		var ok: bool=seen_warning and seen_contact and seen_shockwave and seen_enrage and seen_aura and b.response_stats.perfect==2 and b._party_hp()==initial_hp and b.state=="won"
		var file:=FileAccess.open("res://docs/qa/v21/video_capture.json",FileAccess.WRITE)
		file.store_string(JSON.stringify({"passed":ok,"engine":Engine.get_version_info(),"fps":FPS,"simulation_frames":frame,
			"showcase_setup":true,"events":marks,"saw_warning":seen_warning,"saw_contact":seen_contact,"saw_shockwave":seen_shockwave,
			"saw_enrage":seen_enrage,"saw_persistent_aura":seen_aura,"perfect_count":b.response_stats.perfect,"party_hp_unchanged":b._party_hp()==initial_hp,"final_state":b.state},"\t")+"\n")
		file.close()
		print("VIDEO DEMO: ","PASS" if ok else "FAIL")
		quit(0 if ok else 1)
	return false

extends SceneTree
var Scene: PackedScene
const Rules = preload("res://scripts/reaction_rules.gd")
var count := 0
var failed := false
var b: Node
func verify(ok: bool, label: String) -> void:
 count+=1
 if not ok: failed=true; printerr("FAIL: ",label)
func _initialize() -> void: call_deferred("run")
func advance(seconds: float) -> void:
 for i in range(ceili(seconds*60)):
  b._process(minf(1.0/60.0,seconds-i/60.0))
func setup() -> void:
 b.reset_game(); b.start_battle(); b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
 for h in b.heroes:
  h.pos=Vector2(300+h.id*30,700); h.timer=999; h.move_speed=0
 b.enemies[0].pos=Vector2(500,700); b.enemies[0].timer=999; b.enemies[0].move_speed=0; b.enemies[0].special_cd=999
func near_impact(key: String, left: float) -> Dictionary:
 var e: Dictionary=b.enemies[0]
 b._begin_threat(e,key); e.anim=e.windup-left
 return e
func run() -> void:
 Scene=load("res://scenes/reaction_test.tscn")
 var p: Node=root.get_node("Progress")
 p.save_path="user://reaction_check.cfg"
 p.party.assign([4,5,6,7]); p.hero_ranks.fill(20)
 b=Scene.instantiate(); root.add_child(b); b.set_process(false)
 # Legacy fixture durations are simulation seconds; v20 clock holds have a separate live suite.
 if b.get_script().resource_path.ends_with("reaction_battle.gd"): b.presentation.enabled=false
 verify(b.heroes[0].kind=="warrior" and b.heroes[3].kind=="ranger","original four forced only for trial")
 verify(p.party==[4,5,6,7],"saved party preserved")
 verify(b.heroes[0].max_hp==452,"baseline stats independent of upgrades")
 setup()
 verify(not b.use_skill(1,1) and b.heroes[1].charges==2,"no interrupt target no charge consumed")
 b.heroes[0].mp=0
 var e=near_impact("slam",0.20)
 var hp: int=b._party_hp()
 verify(b.use_skill(0,1),"guard works without MP")
 advance(0.3)
 verify(b._party_hp()==hp and b.response_stats.guard==1 and e.stun>0 and e.vulnerable>0,"perfect block negates hit and opens enemy")
 verify(b.heroes[0].charges==1 and b.heroes[0].mp<2,"charge consumed once, no MP cost")
 setup(); e=near_impact("slam",0.6);hp=b._party_hp(); b.use_skill(0,1);advance(0.7)
 verify(b._party_hp()<hp and hp-b._party_hp()<40 and b.response_stats.perfect==0,"early but active guard mitigates without perfect reward")
 setup();e=near_impact("slam",1.2);hp=b._party_hp();b.use_skill(0,1);advance(1.3)
 verify(b._party_hp()==hp-82,"expired guard takes normal damage")
 setup();e=near_impact("howl",0.45);hp=b._party_hp();b.use_skill(1,1);advance(0.55)
 verify(b._party_hp()==hp and b.response_stats.disrupt==1 and e.stun>0,"disrupt cancels visible cast")
 setup();e=near_impact("howl",0.04);hp=b._party_hp();b.use_skill(1,1);advance(0.3)
 verify(b._party_hp()<hp and b.response_stats.disrupt==0,"late interrupt fails, costs charge")
 setup();e=near_impact("pounce",0.2);hp=b._party_hp();b.use_skill(3,0);advance(0.3)
 verify(b._party_hp()==hp and b.response_stats.evade==1,"party evasion avoids pounce")
 setup();e=near_impact("howl",0.2);hp=b._party_hp();b.use_skill(3,0);advance(0.3)
 verify(b._party_hp()==hp-276,"wrong dodge does not evade howl")
 setup();b.heroes[0].hp=220;b.heroes[2].hp=250;e=near_impact("rend",0.1);e.target=0;advance(0.2)
 var after: int=b.heroes[0].hp
 b.use_skill(2,0);advance(0.3)
 verify(b.heroes[0].hp>after+135 and b.heroes[0].wound==0 and b.response_stats.heal==1,"timed heal recovers recent loss and removes wound")
 setup();b.heroes[0].hp=0;b.heroes[3].hp=1;b.use_skill(2,0);advance(0.3)
 verify(b.heroes[0].hp>0 and b.heroes[3].hp==1,"revive prioritized over low living ally")
 setup();b.heroes[0].charges=0;b.heroes[0].recharge=0.1
 advance(0.2);verify(b.heroes[0].charges==1 and b.heroes[0].recharge>10,"one charge regenerates at a time")
 b.paused=true;var recharge: float=b.heroes[0].recharge;var timer: float=b.clock;advance(1)
 verify(b.clock==timer and b.heroes[0].recharge==recharge,"pause freezes recharge and simulation")
 b.paused=false;b.speed=2;timer=b.clock;advance(0.5)
 verify(absf(b.clock-timer-1.0)<0.02,"x2 doubles simulation time")
 setup();e=near_impact("howl",1.5)
 var event=InputEventScreenTouch.new();event.pressed=true;event.position=b._sprite_rect(e).get_center();b._input(event)
 verify(b.selected_id==-1,"arena taps never select targets")
 b._notice("WATCH OUT",10,true);verify(b.notice_time==0,"unrelated announcements do not replace reaction prompts")
 setup();b.enemies[0].hp=1;b._hurt(b.enemies[0],10,Color.WHITE);advance(0.1)
 verify(b.state=="battle" and b.road.phase=="travel","ordinary enemy defeat does not win stage")
 b.reset_game();b.start_battle();b.road.phase="boss";b._spawn_boss();var boss=b.boss
 for h in b.heroes:h.timer=999;h.damage=0
 boss.pos=b.heroes[0].pos+Vector2(100,0);boss.hp=900;boss.special_cd=0;b.threat_gap=0
 b._step(0.05);verify(boss.enraged and boss.move_key=="slam","boss enrages and begins fixed cycle")
 verify(boss.windup<Rules.MOVES.slam.windup,"enrage shortens telegraph consistently")
 b.reset_game();b.start_battle();b.auto_mode=true
 var elapsed:=0.0
 while b.state in ["battle","finishing"] and elapsed<360:
  b._process(0.1);elapsed+=0.1
 print("NATURAL AUTO: ",b.state," seconds=",elapsed," responses=",b.response_stats," cycle=",b.threat_history)
 verify(b.state=="won" and b.road.boss_defeated,"natural full stage clear")
 verify(b.response_stats.guard>0 and b.response_stats.disrupt>0 and b.response_stats.evade>0,"auto uses visible threats and all defense classes")
 verify(b.notice_time==0 and b.selected_id==-1,"no unrelated banners or target selection throughout run")
 # Compare real full-stage runs with and without player responses.
 for mode in ["manual","idle"]:
  b.reset_game();b.start_battle();elapsed=0
  while b.state in ["battle","finishing"] and elapsed<360:
   if mode=="manual":
    var t: Dictionary=b._active_threat()
    if not t.is_empty():
     var remain: float=t.windup-t.anim
     if t.move_key=="howl" and remain<0.4 and remain>0.18:b.use_skill(1,1,false)
     elif t.move_key=="slam" and remain<0.2:b.use_skill(0,1,false)
     elif t.move_key=="pounce" and remain<0.2:b.use_skill(3,0,false)
    var weak: Dictionary=b._healing_target()
    if not weak.is_empty() and (weak.hp==0 or float(weak.hp)/weak.max_hp<0.75):b.use_skill(2,0,false)
   b._process(0.05);elapsed+=0.05
  print("RUN ",mode,": ",b.state," HP=",b._party_hp()," seconds=",elapsed," response=",b.response_stats)
  if mode=="manual":
   verify(b.state=="won","timed player responses can win without Auto or offensive skills")
   verify(b.response_stats.heal>0,"full manual run exercises the healing recovery window")
  else:verify(b.state=="lost","unanswered threats create real pressure")
 var original_party: Array=p.party.duplicate()
 var menu=load("res://scenes/game.tscn").instantiate();root.add_child(menu);menu.set_process(false)
 menu.start_stage(0)
 verify(menu.battle.get_script().resource_path.ends_with("reaction_battle.gd") and menu.battle.state=="ready","menu routes trial to pre-battle briefing")
 menu._return_from_battle();await process_frame
 p.stars.fill(3);menu.start_stage(6)
 verify(menu.battle.get_script().resource_path.ends_with("battle.gd") and menu.battle.heroes[0].kind=="paladin","cave stages and new heroes stay on existing battle")
 verify(p.party==original_party,"trial never changes roster preference")
 menu.queue_free();b.queue_free()
 print("REACTION TEST: ","FAIL" if failed else "PASS"," (",count," assertions)")
 quit(1 if failed else 0)

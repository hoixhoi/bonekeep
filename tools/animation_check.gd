extends SceneTree
## Checks isolated authored poses, display cadence and unchanged release timing.
const Fighter = preload("res://scripts/fighter.gd")
const Road = preload("res://scripts/road_stage.gd")
var failed := false
var checks := 0
func check(ok: bool, message: String) -> void:
 checks += 1
 if not ok:
  failed = true
  printerr("FAIL: ",message)
func _initialize() -> void:
 check(Fighter.atlas.size()==64,"all 64 visual actors available")
 var total := 0
 for kind in Fighter.atlas:
  var actor: Dictionary = Fighter.atlas[kind]
  var poses: Dictionary = Fighter.atlas[kind].poses
  var count: int = actor.frames.size()
  var compact: bool = actor.layout=="actions5"
  check((compact and count==5) or (actor.layout=="actions18" and count==18),kind+" has its declared authored frame count")
  check(poses.idle.size()==(1 if compact else 2) and poses.walk.size()==(2 if compact else 4),kind+" declared idle and walking counts")
  var required := ["attack_windup","attack_impact","recovery","cast_windup","cast_impact","hurt","falling","down","victory","special_windup","special_impact","guard"]
  var mapped := {}
  for pose in poses.idle+poses.walk:
   check(pose>=0 and pose<count,kind+" loop pose in bounds")
   mapped[pose]=true
  for name in required:
   check(poses.has(name),kind+" has "+name)
   if poses.has(name):
    check(poses[name]>=0 and poses[name]<count,kind+" "+name+" pose in bounds")
    mapped[poses[name]]=true
  check(mapped.size()==count,kind+" all authored poses are reachable")
  var unit = Fighter.make(0,kind,true,Vector2.ZERO,100,10,100,50,1,140)
  var seen := {}
  for i in range(count):
   var sprite = Fighter.sprite(kind,i)
   check(sprite.region.has_area() and sprite.region.position.x>=0 and sprite.region.position.y>=0 and sprite.region.end.x<=sprite.texture.get_width() and sprite.region.end.y<=sprite.texture.get_height(),kind+" source frame in bounds")
   seen[str(sprite.region)] = true
   total+=1
  check(seen.size()==count,kind+" all distinct authored frames")
  check(Fighter.sprite(kind,count-1).region!=Fighter.sprite(kind,0).region,kind+" final frame reachable")
  Fighter.state(unit,"idle")
  unit.anim=0.0
  check(Fighter.frame(unit)==poses.idle[0],kind+" initial idle pose")
  unit.anim=0.5
  check(Fighter.frame(unit)==poses.idle[1%poses.idle.size()],kind+" idle cadence follows declared loop")
  unit.anim=1.0
  check(Fighter.frame(unit)==poses.idle[0],kind+" idle loops after two poses")
  Fighter.state(unit,"walk")
  var walk := {}
  for t in [0.01,0.13,0.25,0.37]:
   unit.anim=t
   walk[Fighter.frame(unit)] = true
  check(walk.size()==poses.walk.size(),kind+" all authored walk frames")
  for cycle in [0,1,17,10000]:
   for index in range(poses.walk.size()):
    unit.anim=(cycle*poses.walk.size()+index+0.1)/8.5
    check(Fighter.frame(unit)==poses.walk[index],kind+" long walking loop stays in its action")
  Fighter.attack(unit,1)
  check(Fighter.frame(unit)==poses.attack_windup,kind+" attack windup")
  check(Fighter.tick(unit,0.4) and Fighter.frame(unit)==poses.attack_impact,kind+" impact synchronized with combat")
  check(not Fighter.tick(unit,0.05),kind+" releases damage once")
  Fighter.tick(unit,0.15)
  check(Fighter.frame(unit)==poses.recovery,kind+" recovery pose")
  Fighter.attack(unit,1,9)
  check(Fighter.frame(unit)==poses.cast_windup,kind+" casting windup")
  Fighter.tick(unit,0.4)
  check(Fighter.frame(unit)==poses.cast_impact,kind+" casting impact")
  Fighter.attack(unit,1,-1,true)
  check(Fighter.frame(unit)==poses.special_windup,kind+" special windup")
  Fighter.tick(unit,1.15)
  check(Fighter.frame(unit)==poses.special_impact,kind+" special impact")
  Fighter.state(unit,"victory")
  check(Fighter.frame(unit)==poses.victory,kind+" victory pose")
  unit.hp=0
  Fighter.tick(unit,0.01)
  check(Fighter.frame(unit)==poses.falling,kind+" falling pose")
  Fighter.tick(unit,0.25)
  check(Fighter.frame(unit)==poses.down,kind+" down pose")
  unit.hp=100
  Fighter.state(unit,"idle");unit.anim=0.65
  check(Fighter.frame(unit,true)==0,kind+" reduced motion holds idle")
  check_boundaries(kind,poses)
  check(compact or actor.has("visibility_reference"),kind+" preserves legacy visibility data where applicable")
  if actor.has("visibility_reference"):
   var reference: Dictionary = actor.visibility_reference
   check(reference.base_height==actor.base_height,kind+" preserves original body scale")
   check_boundaries(kind,reference.poses)
   for sample in [0.0,0.17,0.53,1.25,17.0]:
    unit.state="walk";unit.anim=sample
    var before: Dictionary=unit.duplicate(true)
    var original: int=Fighter.frame(unit,false,reference.poses)
    check(original==reference.poses.walk[int(sample*8.5)%reference.poses.walk.size()],kind+" visibility retains original walk cadence")
    check(original>=0 and original<reference.extents.size(),kind+" original visibility extent exists")
    check(unit==before,kind+" pose selection does not mutate combat state")
 check(total==1022,"1022 distinct source poses")
 for kind in ["druid","gunner"]:
  var unit = Fighter.make(0,kind,true,Vector2.ZERO,100,10,390,50,1,140)
  Fighter.attack(unit,1)
  check(Fighter.frame(unit)==6,kind+" ranged basic attack weapon windup")
  Fighter.tick(unit,0.4)
  check(Fighter.frame(unit)==7,kind+" ranged basic attack weapon impact")
 var skins := {}
 for i in range(6,12):
  var spec: Dictionary = Road.BOSSES[i]
  skins[spec.skin]=true
  var unit = Fighter.make(0,spec.kind,false,Vector2.ZERO,100,10,100,50,1,190)
  unit.skin=spec.skin
  Fighter.state(unit,"victory")
  check(Fighter.frame(unit)==14,spec.skin+" visual skin selects layout independently of AI kind")
 check(skins.size()==6,"six distinct cave boss skins")
 for kind in Fighter.Ui.PORTRAITS:
  var size: Vector2 = Fighter.portrait(kind).region.size
  check(size.x * 8 == size.y * 5, kind+" portrait fits the 85 × 136 battle card without stretching")
  if kind in ["paladin","rogue","druid","gunner"]:
   check(size.y > size.x and size.y < 150, kind+" dedicated v7 portrait")
 print("ANIMATION_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
 quit(1 if failed else 0)

func check_boundaries(kind: String, poses: Dictionary) -> void:
 var unit := Fighter.make(0,kind,true,Vector2.ZERO,100,10,100,50,1,140)
 for state_name in ["attack","cast","special"]:
  Fighter.attack(unit,1,9 if state_name=="cast" else -1,state_name=="special")
  var windup: float=unit.windup
  var duration: float=unit.duration
  var prefix: String=state_name
  unit.anim=windup-0.0001
  check(Fighter.frame(unit,false,poses)==poses[prefix+"_windup"],kind+" "+state_name+" holds before release")
  check(not Fighter.tick(unit,0.00005),kind+" "+state_name+" cannot release early")
  check(Fighter.tick(unit,0.0001),kind+" "+state_name+" releases across original windup")
  check(Fighter.frame(unit,false,poses)==poses[prefix+"_impact"],kind+" "+state_name+" selects impact after release")
  check(not Fighter.tick(unit,0.0),kind+" "+state_name+" releases only once")
  unit.anim=windup+0.1999
  check(Fighter.frame(unit,false,poses)==poses[prefix+"_impact"],kind+" "+state_name+" retains impact duration")
  unit.anim=windup+0.20
  check(Fighter.frame(unit,false,poses)==poses.recovery,kind+" "+state_name+" recovers at original boundary")
  unit.anim=duration
  Fighter.tick(unit,0.0)
  check(unit.state=="idle",kind+" "+state_name+" ends at original duration")
 unit.state="down"
 unit.anim=0.1999
 check(Fighter.frame(unit,false,poses)==poses.falling,kind+" fall lasts to original boundary")
 unit.anim=0.20
 check(Fighter.frame(unit,false,poses)==poses.down,kind+" down starts at original boundary")
 unit.state="revive"
 for sample in [[0.1799,"down"],[0.18,"falling"],[0.3999,"falling"]]:
  unit.anim=sample[0]
  check(Fighter.frame(unit,false,poses)==poses[sample[1]],kind+" revive retains phase boundary")
 unit.anim=0.4
 check(Fighter.frame(unit,false,poses)==poses.idle[0],kind+" revive returns to upright pose at original boundary")

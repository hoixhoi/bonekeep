extends SceneTree
## Checks authored poses and release timing for both animation layouts.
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
 check(Fighter.atlas.size()==35,"all 35 visual actors available")
 var total := 0
 for kind in Fighter.atlas:
  var authored16: bool = Fighter.atlas[kind].layout=="actions16"
  var compact: bool = Fighter.atlas[kind].layout=="actions5"
  var count := 5 if compact else (16 if authored16 else 10)
  var unit = Fighter.make(0,kind,true,Vector2.ZERO,100,10,100,50,1,140)
  var seen := {}
  for i in range(count):
   var sprite = Fighter.sprite(kind,i)
   check(sprite.region.has_area() and sprite.region.position.x>=0 and sprite.region.position.y>=0 and sprite.region.end.x<=sprite.texture.get_width() and sprite.region.end.y<=sprite.texture.get_height(),kind+" source frame in bounds")
   seen[str(sprite.region)] = true
   total+=1
  check(seen.size()==count,kind+" all distinct authored frames")
  check(Fighter.sprite(kind,count-1).region!=Fighter.sprite(kind,0).region,kind+" final frame reachable")
  Fighter.state(unit,"walk")
  var walk := {}
  for t in [0.01,0.13,0.25,0.37]:
   unit.anim=t
   walk[Fighter.frame(unit)] = true
  check(walk.size()==(2 if compact else 4),kind+" authored walk frames")
  Fighter.attack(unit,1)
  check(Fighter.frame(unit)==(0 if compact else (6 if authored16 else 5)),kind+" attack windup")
  check(Fighter.tick(unit,0.4) and Fighter.frame(unit)==(2 if compact else (7 if authored16 else 6)),kind+" impact synchronized with combat")
  check(not Fighter.tick(unit,0.05),kind+" releases damage once")
  Fighter.tick(unit,0.15)
  check(Fighter.frame(unit)==(1 if compact else (8 if authored16 else 6)),kind+" recovery pose")
  Fighter.attack(unit,1,9)
  check(Fighter.frame(unit)==(0 if compact else (9 if authored16 else 5)),kind+" casting windup")
  Fighter.tick(unit,0.4)
  check(Fighter.frame(unit)==(3 if compact else (10 if authored16 else 6)),kind+" casting impact")
  Fighter.attack(unit,1,-1,true)
  check(Fighter.frame(unit)==(2 if compact else (15 if authored16 else 9)),kind+" special windup")
  Fighter.tick(unit,1.15)
  check(Fighter.frame(unit)==(3 if compact else (10 if authored16 else 6)),kind+" special impact")
  Fighter.state(unit,"victory")
  check(Fighter.frame(unit)==(3 if compact else (14 if authored16 else 9)),kind+" victory pose")
  unit.hp=0
  Fighter.tick(unit,0.01)
  check(Fighter.frame(unit)==(1 if compact else (12 if authored16 else 8)),kind+" falling pose")
  Fighter.tick(unit,0.25)
  check(Fighter.frame(unit)==(4 if compact else (13 if authored16 else 8)),kind+" down pose")
  unit.hp=100
  Fighter.state(unit,"idle");unit.anim=0.65
  check(Fighter.frame(unit,true)==0,kind+" reduced motion holds idle")
 check(total==384,"384 distinct source poses")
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
 for kind in ["paladin","rogue","druid","gunner"]:
  var portrait=Fighter.portrait(kind)
  check(portrait.region.size.y>portrait.region.size.x and portrait.region.size.y<150,kind+" dedicated v7 portrait")
 print("ANIMATION_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
 quit(1 if failed else 0)

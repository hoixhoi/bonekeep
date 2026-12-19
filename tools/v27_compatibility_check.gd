extends SceneTree
## Preserve v26 identities and both published Frostfall save formats while appending.
const SAVE = "user://v27_compatibility_check.cfg"
const Inferno = preload("res://scripts/inferno_content.gd")
const SkyContent = preload("res://scripts/sky_ruins_content.gd")
const Rules = preload("res://scripts/reaction_rules.gd")
const HERO_NAMES = ["Warrior","Wizard","Cleric","Ranger","Paladin","Rogue","Druid","Gunner","Samurai","Frost Mage","Priest","Beast Tamer","Valkyrie","Monk","Alchemist","Sniper"]
const KINDS = ["warrior","wizard","cleric","ranger","paladin","rogue","druid","gunner","samurai","frost_mage","priest","beast_tamer","valkyrie","monk","alchemist","sniper"]
const ROLES = [0,1,2,3,0,3,2,1,0,1,2,3,3,0,2,1]
var p: Node
var checks := 0
var failed := false

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func zeros(count: int) -> Array:
	var result: Array = []
	result.resize(count)
	result.fill(0)
	return result

func write_save(release: String, ranks: Array, skills: Array, stars: Array, party: Array) -> void:
	var save := ConfigFile.new()
	save.set_value("progress","schema",4)
	save.set_value("progress","release",release)
	save.set_value("progress","coins",19342)
	save.set_value("progress","gems",731)
	save.set_value("heroes","ranks",ranks)
	save.set_value("heroes","skills",skills)
	save.set_value("heroes","party",party)
	save.set_value("campaign","stars",stars)
	save.set_value("options","auto",true)
	save.set_value("options","speed",2)
	save.set_value("options","damage_numbers",false)
	save.set_value("options","reduce_motion",true)
	verify(save.save(SAVE)==OK,"%s save fixture writes" % release)

func wallet_options(release: String) -> void:
	verify(p.coins==19342 and p.gems==731,"%s wallet survives exactly" % release)
	verify(p.auto_enabled and p.default_speed==2 and not p.show_damage and p.reduce_motion,"%s preserves every player option" % release)

func v26_migration() -> void:
	var ranks: Array = []
	var skills: Array = []
	var stars: Array = []
	for i in range(16): ranks.append(i%13)
	for i in range(32): skills.append(i%6)
	for i in range(24): stars.append(1+i%3)
	write_save("26.0.0",ranks,skills,stars,[15,8,14,11])
	p.load_progress()
	verify(p.hero_ranks==ranks+zeros(p.BASE_HP.size()-16),"all sixteen v26 hero ranks retain their original IDs")
	verify(p.skill_ranks==skills+zeros(p.BASE_HP.size()*2-32),"all thirty-two v26 skill ranks retain their original IDs")
	verify(p.stars==stars+zeros(p.STAGES.size()-24),"all twenty-four v26 stage results retain their original IDs")
	verify(p.party==[15,8,14,11],"reordered Sky and Inferno party IDs retain their identities")
	verify(p.next_stage()==24 and p.is_unlocked(24) and not p.is_unlocked(25),"v26 completion opens only Snowbound Approach")
	wallet_options("v26")
	p.save_progress()
	p.load_progress()
	verify(p.hero_ranks==ranks+zeros(p.BASE_HP.size()-16) and p.skill_ranks==skills+zeros(p.BASE_HP.size()*2-32) and p.stars==stars+zeros(p.STAGES.size()-24) and p.party==[15,8,14,11],"v26 migration round-trips without a second relocation")
	var saved := ConfigFile.new()
	verify(saved.load(SAVE)==OK and saved.get_value("progress","schema")==4,"corrected saves retain schema four")

func published_winter_migration(release: String) -> void:
	var ranks := [1,2,3,4,5,6,7,8,9,10,11,12]
	var skills := [1,0,2,0,3,0,4,0,5,0,4,0,3,0,2,0,1,2,3,4,5,4,3,2]
	var stars := [3,2,1,3,2,1,3,2,1,3,2,1,1,2,3,1,2,3]
	write_save(release,ranks,skills,stars,[11,0,9,10])
	p.load_progress()
	var expected_ranks: Array = ranks.slice(0,8)+zeros(8)+ranks.slice(8)+zeros(4)
	var expected_skills: Array = skills.slice(0,16)+zeros(16)+skills.slice(16)+zeros(8)
	var expected_stars: Array = stars.slice(0,12)+zeros(12)+stars.slice(12)+zeros(6)
	verify(p.hero_ranks==expected_ranks,"%s winter ranks relocate to sixteen through nineteen" % release)
	verify(p.skill_ranks==expected_skills,"%s winter skill ranks relocate to thirty-two through thirty-nine" % release)
	verify(p.stars==expected_stars,"%s winter stars relocate to chapters twenty-five through thirty" % release)
	verify(p.party==[19,0,17,18],"%s mixed party remaps winter IDs and preserves original hero IDs" % release)
	verify(p.hero_ranks.slice(8,16)==zeros(8) and p.stars.slice(12,24)==zeros(12),"%s cannot reinterpret winter progress as Inferno or Sky progress" % release)
	wallet_options(release)
	p.save_progress()
	p.load_progress()
	verify(p.hero_ranks==expected_ranks and p.skill_ranks==expected_skills and p.stars==expected_stars and p.party==[19,0,17,18],"%s corrected save reload is idempotent" % release)

func run() -> void:
	p=root.get_node("Progress")
	p.save_path=SAVE
	var Battle: GDScript=load("res://scripts/battle.gd")
	verify(p.BASE_HP.size()==24 and p.BASE_HP.size()*2==48 and p.STAGES.size()==36,"combined release contains 24 heroes, 48 skills and 36 stages")
	verify(Battle.HERO_NAMES.slice(0,16)==HERO_NAMES and Battle.HERO_KINDS.slice(0,16)==KINDS,"all v26 hero names and actor identities are unchanged")
	verify(p.BASE_HP.slice(0,16)==[452,320,310,336,562,428,466,396]+Inferno.HERO_HP+SkyContent.HERO_HP,"all v26 base hero health values are unchanged")
	verify(Battle.HERO_NAMES.slice(16,20)==["Dragoon","Rune Witch","Bard","Trapper"],"winter heroes append after Sniper")
	verify(Battle.SKILL_NAMES.slice(32,40)==["Glacier Thrust","Sky Vault","Frost Sigil","Hex Burst","Healing Hymn","Valor Anthem","Piercing Bolt","Frost Snare"],"winter skill names append without replacing Inferno or Sky abilities")
	verify(p.STAGES[12].name==Inferno.STAGES[0].name and p.STAGES[18].name==SkyContent.STAGES[0].name and p.STAGES[24].name=="Snowbound Approach" and p.STAGES[27].name=="Frostfall Keep","all regions retain their chapter IDs before Frostfall appends")
	for i in range(16): verify(Rules.RESPONSES[i]==ROLES[i],"old right-response role is unchanged for hero %d" % i)
	for i in range(16,20): verify(Rules.RESPONSES[i]==-1,"winter hero %d retains both original MP skills" % i)
	for file in ["boss_effects.gd","wolf_motion.gd","wolf_fire_layers_3d.gd","wolf_awakening_3d.gd","inferno_content.gd","sky_ruins_content.gd"]:
		verify(ResourceLoader.exists("res://scripts/"+file),"restored runtime resource remains present: "+file)
	v26_migration()
	published_winter_migration("27.0.0")
	published_winter_migration("27.1.0")
	print("V27_COMPATIBILITY_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)

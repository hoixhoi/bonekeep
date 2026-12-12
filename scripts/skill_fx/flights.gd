extends RefCounted
## Skill projectiles follow the battle simulation. All rotations, splinters and
## afterimages are functions of age, so pausing needs no separate particle clock.
const Batch = preload("res://scripts/skill_fx/batch.gd")
const UP := Vector3(0,-1,0)
const DOWN := Vector3(0,1,0)
const WHITE := Color("#fffeee")
const GOLD := Color("#ffcc4c")
const SKY := Color("#45ecff")
const ICE := Color("#56bcff")
const BLUE := Color("#2548d9")
const FIRE := Color("#ff5213")
const RED := Color("#f11536")
const LEAF := Color("#94ff40")
const GREEN := Color("#06a845")
const LIME := Color("#cbff27")
const TINT := {7:LEAF,12:GREEN,14:FIRE,18:ICE,24:SKY,28:LIME,30:RED,38:ICE}

static func _v(p: Vector2) -> Vector3:
	return Vector3(p.x,p.y,0)

static func _direction(delta: Vector2) -> Vector3:
	return Vector3.RIGHT if delta.is_zero_approx() else _v(delta).normalized()

static func _ray(angle: float) -> Vector3:
	return Vector3(cos(angle),sin(angle),0)

# The edge of a pressure wave travels around the shot's axis. The nearer
# segment cuts across the body and the far segment recedes into the trail.
static func _wave(back: Batch, front: Batch, center: Vector3, axis: Vector3, size: float, color: Color) -> void:
	var normal := Vector3(-axis.y,axis.x,0)
	var depth := axis*0.38+Vector3.BACK*0.925
	var prev := center+normal*size
	for i in range(1,33):
		var a := TAU*i/32.0
		var p := center+(normal*cos(a)+depth*sin(a))*size
		var layer := front if i<=16 else back
		var tint := Color(color,color.a*0.28)
		layer.line(prev,p,9,9,tint,tint)
		layer.line(prev,p,2.5,2.5,color,color)
		prev = p

static func _leaf(layer: Batch, p: Vector3, tip: Vector3, width: float, alpha: float) -> void:
	var d := p.direction_to(tip)
	var n := Vector3(-d.y,d.x,0.32)*width
	var mid := p.lerp(tip,0.43)
	var ridge := mid+Vector3.BACK*width
	var light := Color(LEAF,alpha)
	var dark := Color(GREEN,alpha)
	var vein := Color(WHITE,alpha)
	layer.quad(p,mid-n,tip,ridge,dark,light,vein,light)
	layer.quad(p,ridge,tip,mid+n,dark,dark,light,dark)
	layer.line(p,tip,2,0,vein,light)

static func _wings(layer: Batch, origin: Vector3, axis: Vector3, span: float, alpha: float) -> void:
	var n := Vector3(-axis.y,axis.x,0)
	for sign_y in [-1.0,1.0]:
		for i in 6:
			var u := i/5.0
			var root: Vector3 = origin+n*span*sign_y*(0.09+0.14*u)-axis*span*u*0.31
			var tip: Vector3 = origin+n*span*sign_y*(1.0-0.62*u)-axis*span*(0.32+0.59*u)
			tip.z += sin(u*PI)*span*0.35
			layer.shard(root,tip,span*0.115,Color(ICE.lerp(WHITE,1-u),alpha),u*1.4)
			layer.line(root,tip,span*0.06,0,Color(SKY,alpha),Color(WHITE,alpha))

# A faceted glass bulb with a specular rim. Keep the liquid level horizontal
# as the neck tumbles. Smaller spheres double as bubbles in the splash.
static func _bubble(layer: Batch, p: Vector3, r: float, alpha: float) -> void:
	var light := Color(LIME,alpha)
	var dark := Color("#158726",alpha)
	var facets := 14 if r>12 else 8
	var prev := p+Vector3.RIGHT*r
	for i in range(1,facets+1):
		var d := _ray(i*TAU/facets)
		var pt := p+d*r
		var edge := light.lerp(dark,0.5+0.5*d.y)
		layer.tri(p+Vector3.BACK*r,prev,pt,light,edge,edge)
		if r>12: layer.line(prev,pt,1.4,1.4,light,light)
		prev = pt
	var shine := p+Vector3(-0.35,-0.4,0)*r
	if r>12:
		layer.glow(shine,0.38*r,Color(WHITE,alpha))
	else:
		layer.tri(shine-Vector3.RIGHT*r*0.3,shine+UP*r*0.33,shine+Vector3.RIGHT*r*0.37,light,Color(WHITE,alpha),light)

static func _flask(front: Batch, p: Vector3, age: float) -> void:
	var neck := _ray(age*6.5-1.7)
	front.line(p+neck*18,p+neck*39,17,13,Color("#66febb"),GREEN)
	front.line(p+neck*33,p+neck*43,13,16,Color("#ba641d"),GOLD)
	front.line(p+neck*30,p+neck*34,21,21,GOLD,WHITE)
	_bubble(front,p,23,0.94)
	front.line(p+Vector3(-20,4,0),p+Vector3(20,4,0),3,2,WHITE,LIME)
	front.star(p+Vector3(-10,-10,0),9,WHITE,-age)

static func _vines(back: Batch, front: Batch, p: Vector3, axis: Vector3, length: float,
		radius: float, phase: float, alpha: float) -> void:
	var n := Vector3(-axis.y,axis.x,0)
	for strand in 2:
		var prev := p
		for i in range(1,27):
			var u := i/26.0
			var a := phase+strand*PI+u*TAU*1.32
			var offset := n*cos(a)+Vector3.BACK*sin(a)
			var pt := p+axis*length*u+offset*(radius*sin(PI*u))
			var layer := front if offset.z>0 else back
			var tint := Color(GREEN.lerp(LEAF,0.44*u),alpha)
			layer.line(prev,pt,9-6*u,9-6*u,tint,tint)
			layer.line(prev,pt,2,2,Color(LEAF,alpha),Color(WHITE,alpha))
			if i%4 == 2:
				var tip := pt+offset*32+axis*23
				_leaf(layer,pt,tip,10,alpha)
				layer.star(tip,6,Color(LIME,alpha),a)
			prev = pt

static func flight(back: Batch, front: Batch, id: int, source: Vector2, at: Vector2,
		aim: Vector2, age: float, index: int) -> void:
	var traveled := source.distance_to(at)
	var length := minf(210,traveled)
	var d := _direction(aim-at)
	var n := Vector3(-d.y,d.x,0)
	var p := _v(at)
	var color: Color = TINT[id]
	# Buckshot can roll all three shots onto a single foe. Separate the
	# streaks in flight, returning to the actual hit point at both ends.
	if id == 14:
		var fraction := traveled/maxf(1,traveled+at.distance_to(aim))
		p += n*((index-1)*36*sin(PI*fraction))
	var tail := p-d*length
	back.glow(p,100,Color(color,0.65))
	front.glow(p,54,Color(color,0.86))
	back.glow(p+DOWN*72,69,Color(color,0.46),0.19)
	front.line(tail,p,0,32,Color(color,0),Color(color,0.6))
	front.line(tail,p,0,9,Color(color,0),WHITE)
	for i in 9:
		var u := fposmod(i*0.618+age*1.8,1.0)
		var a := i*2.4+age*4.0
		var offset := (n*cos(a)+Vector3.BACK*sin(a))*(15+24*u)
		var pt := p-d*length*u+offset
		var layer := front if offset.z>0 else back
		var tint := Color(color.lerp(WHITE,0.62),1-u*u)
		match id:
			18,38:
				layer.shard(pt-d*14,pt+d*6,4,tint,a)
			28:
				_bubble(layer,pt,7-5*u,1-u)
			12,24:
				layer.star(pt,8*(1-u),tint,a)
			_:
				layer.line(pt-d*(48*u),pt,0,3,Color(color,0),tint)
	match id:
		7,38:
			var shaft := GOLD if id==7 else SKY
			front.line(p-d*86,p,6,4,shaft,WHITE)
			for side in [-1.0,1.0]:
				front.shard(p-d*90+n*side*16,p-d*53,6,shaft,age)
				front.shard(p-d*24+n*side*15,p+d*17,6,WHITE if id==7 else ICE,age*5)
			front.shard(p-d*20,p+d*21,9,WHITE if id==7 else BLUE,age*6)
		12:
			_vines(back,front,p,-d,length,34,age*6,1.0)
			for i in 5:
				var a := age*7+i*TAU/5
				_leaf(front,p-d*19,p+d*34+(n*cos(a)+Vector3.BACK*sin(a))*23,11,1)
			front.star(p,20,LIME,age*3)
		14:
			front.shard(p-d*24,p+d*13,12,GOLD,age*8)
			front.star(p,14,WHITE,age*3)
		18:
			for i in 3:
				var base := p-d*(110-i*32)
				front.shard(base,base+d*80,13+i*4,ICE,age*4+i)
				front.line(base,base+d*80,3,1,Color(SKY,0.55),WHITE)
			front.star(p-d*42,26,WHITE,age)
			front.line(p-d*126,p+d*19,5,1,Color(WHITE,0),WHITE)
		24:
			_wings(front,p-d*47,d,65+10*sin(age*14),1)
			front.line(tail,p,0,14,Color(SKY,0),SKY)
			front.line(p-d*120,p,8,6,GOLD,WHITE)
			front.shard(p-d*59,p+d*33,18,SKY,age*4)
			front.shard(p-d*66,p+d*23,9,GOLD,age*4)
			front.star(p-d*46,20,WHITE,age)
		28:
			_flask(front,p,age)
		30:
			for i in 3:
				var u := fposmod(age*4+i/3.0,1.0)
				_wave(back,front,p-d*u*length,d,10+40*u,Color(GOLD,1-u))
			front.line(tail,p,0,9,FIRE,GOLD)
			front.shard(p-d*38,p+d*26,12,GOLD,age*6)
			front.line(p-d*42,p+d*22,5,1,WHITE,GOLD)

# Flight ends on the simulation tick. Splinters experience drag while falling
# toward the road. Liquid globules and crystal shards have different silhouettes.
static func _fragments(back: Batch, front: Batch, id: int, p: Vector3, d: Vector3, age: float) -> void:
	var color: Color = TINT[id]
	var multi := id in [7,14,38]
	var count := 18 if multi else 38
	for i in count:
		var a := i*2.39996
		var speed := 0.5+0.5*fposmod(i*0.3279,1)
		var life := 0.61+0.95*fposmod(i*0.7043,1)
		var t := (age-0.075*fposmod(i*0.587,1))/life
		if t<0 or t>=1: continue
		var fade := 1.0-smoothstep(0.25,1,t)
		var v := Vector3(cos(a),sin(a)*0.84-0.46,sin(a*4.3))
		if id in [14,30]: v += d*0.5
		v *= speed*(125 if multi else 188)
		var drag := exp(-4*t)
		var point := p+v*(1-drag)+DOWN*205*t*t
		var axis := (v*4*drag+DOWN*410*t).normalized()
		var layer := front if point.z>0 else back
		var tint := Color(WHITE.lerp(color,0.34+t*0.64),fade)
		if point.y>p.y+78: continue
		var size := 4+5*speed
		if id==28 and i%3!=0:
			_bubble(layer,point,size*fade,fade)
		elif id==12:
			_leaf(layer,point,point+_ray(a+age*8)*size*3,size,fade)
		elif id in [18,24,28,38]:
			layer.shard(point-axis*size*3,point,size*0.7,tint,a+age*7)
		else:
			layer.line(point-axis*(8+58*drag),point,0,size*0.66,Color(color,0),tint)
		if i%3==1:
			layer.glow(point,size*3,Color(color,0.47*fade))
			layer.star(point,size*1.32,tint,a+age*3)

static func _freeze(back: Batch, front: Batch, p: Vector3, id: int, age: float) -> void:
	var fade := 1-smoothstep(0.44,1.3,age)
	if fade<=0: return
	var size := (1-exp(-10*age))*(147 if id==18 else 88)
	var orientation := Basis(Vector3.UP,0.5*sin(age*4))
	for i in 6:
		var d := orientation*_ray(i*PI/3-PI/2+age*0.55)
		var layer := front if d.z>0 else back
		var tip := p+d*size
		var tint := Color(ICE,fade)
		if id==18:
			# Six branched ice lances unfold into a suspended snow crystal.
			layer.shard(p+d*size*0.27,tip,13,tint,age*3)
			for side in [-1.0,1.0]:
				var fork := p+d*size*0.62
				layer.shard(fork,fork+d.rotated(Vector3.BACK,side*0.89)*size*0.33,7,tint,age*3)
			layer.star(tip,12,Color(WHITE,fade),age*2)
		else:
			# The Trapper's bolt punches a hole through a glassy hexagon.
			var next := p+orientation*_ray((i+1)*PI/3-PI/2+age*0.55)*size
			layer.tri(tip,next,p.lerp(next,0.36),Color(ICE,0.46*fade),Color(SKY,0.35*fade),Color(BLUE,0))
			layer.line(tip,next,3,3,Color(WHITE,fade),tint)
		layer.line(p,tip,4,1,tint,Color(WHITE,fade))

static func _splash(back: Batch, front: Batch, p: Vector3, age: float, scale: float) -> void:
	var fade := 1-smoothstep(0.52,1.61,age)
	if fade<=0: return
	var radius := (30+108*(1-exp(-8*age)))*scale
	var ground := p+DOWN*56
	back.glow(ground,radius*1.2,Color(GREEN,fade),0.28)
	front.glow(ground,radius*0.85,Color(LIME,0.55*fade),0.16)
	var count := 11 if scale>=1.0 else 5
	for i in count:
		var a := TAU*i/count
		var offset := Vector3(cos(a),sin(a)*0.2,sin(a))*radius
		var base := ground+offset*0.64
		var layer := front if offset.z>0 else back
		var t := fposmod(age*1.37+i*0.612,1.0)
		_bubble(layer,base+UP*74*t,scale*(1-t)*11,fade*(1-t))
		var rise := sin(PI*minf(1,age*1.75))
		if rise>0.01:
			var tint := Color(GREEN,0.76)
			var apex := UP*rise*scale*(61+42*cos(i*2.4))
			var mid := base+offset*0.14+apex*0.67
			var tip := base+offset*0.43+apex
			layer.line(base,mid,27*scale,10*scale,tint,LEAF)
			layer.line(mid,tip,10*scale,2,LEAF,LIME)
			_bubble(layer,tip,7*scale,1.0)

static func impact(back: Batch, front: Batch, id: int, source: Vector2,
		targets: Array[Vector2], age: float) -> void:
	if targets.is_empty(): return
	var p := _v(targets[0])
	var d := _direction(targets[0]-source)
	var color: Color = TINT[id]
	var size := 0.64 if id in [7,14,38] else 1.0
	var flash := 1.0-smoothstep(0.04,0.45,age)
	var pulse := 1.0-smoothstep(0.15,0.74,age)
	var rise := 1.0-exp(-7*age)
	back.glow(p+DOWN*58,167*size,Color(color,0.6*pulse),0.24)
	back.glow(p,204*size,Color(color,pulse))
	match id:
		7:
			if pulse>0:
				_wave(back,front,p+d*rise*25,d,36+rise*65,Color(LEAF,pulse))
				for i in 8:
					var axis := _ray(i*PI/4+age*1.2)
					front.shard(p+axis*24,p+axis*rise*115,7,Color(LEAF,pulse),age*4)
		12:
			var fade := 1.0-smoothstep(0.86,1.65,age)
			_vines(back,front,p+DOWN*71,UP,206*rise,85,age*3,fade)
			back.glow(p+DOWN*60,108,Color(LEAF,fade),0.22)
		14:
			if pulse>0:
				# Hot, chunky sparks expand against an amber smoke bloom.
				for i in 7:
					var c := p+_ray(i*TAU/7+age)*rise*43+UP*age*57
					back.glow(c,42+rise*38,Color(FIRE.lerp(GOLD,flash),0.66*pulse))
				front.star(p,86*flash,Color(GOLD,flash),0.1-age*2)
		18,38:
			_freeze(back,front,p,id,age)
		24:
			var fade := 1.0-smoothstep(0.36,1.18,age)
			if fade>0:
				_wings(back,p+UP*26,DOWN,169*rise,fade)
				_wave(back,front,p+UP*130*rise,DOWN,59*rise,Color(GOLD,fade))
				back.line(p,p+UP*242,26,1,Color(GOLD,fade),Color(WHITE,0))
				back.line(p,p+DOWN*76,26,1,Color(GOLD,fade),Color(WHITE,0))
				front.star(p,103*fade,Color(GOLD,fade),0.0)
		28,30:
			for i in targets.size():
				var point := _v(targets[i])
				if id==28:
					_splash(back,front,point,age,1.0 if i==0 else 0.52)
				elif pulse>0:
					_wave(back,front,point,d,32+rise*88,Color(GOLD,pulse))
					var end := point+d*rise*116
					front.line(_v(source),point,4,22,Color(RED,0),Color(FIRE,flash))
					front.line(point,end,22,0,Color(FIRE,flash),Color(RED,0))
					front.line(_v(source),point,3,5,Color(RED,0),Color(WHITE,pulse))
					front.line(point,end,5,0,Color(WHITE,pulse),Color(GOLD,pulse))
				if i>0: front.star(point,39*flash,Color(WHITE,flash),age)
	_fragments(back,front,id,p,d,age)
	if flash>0:
		front.glow(p,126*size,Color(color,0.82*flash))
		front.glow(p,58*size,Color(WHITE,flash))
		front.star(p,89*size*flash,Color(WHITE,flash),0.29+age)

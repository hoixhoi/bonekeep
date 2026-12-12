extends RefCounted
## Effects use the combat clock. Draw order is explicit on both sides of a sprite.
const Batch = preload("res://scripts/skill_fx/batch.gd")
const Flame = preload("res://scripts/skill_fx/flame.gdshader")
const Envelope = preload("res://scripts/skill_fx/combustion.gdshader")
# The effect batches use screen coordinates until submission to Godot.
const DOWN := Vector3(0,1,0)
const UP := Vector3(0,-1,0)
const WHITE := Color("#fffee4")
const GOLD := Color("#ffcb44")
const FIRE := Color("#ff5611")
const SKY := Color("#41eaff")
const BLUE := Color("#266eff")
const LILAC := Color("#eebaff")
const PURPLE := Color("#921afa")
var back: Batch
var front: Batch
var core := MeshInstance3D.new()
var fire := MeshInstance3D.new()
var plasma := ShaderMaterial.new()
var material := ShaderMaterial.new()

func _init(layers: Node) -> void:
	back = Batch.new(layers.back_world)
	front = Batch.new(layers.front_world)
	var sphere := SphereMesh.new()
	sphere.radius = 1
	sphere.height = 2
	sphere.radial_segments = 32
	sphere.rings = 16
	core.mesh = sphere
	material.shader = Flame
	core.material_override = material
	core.visible = false
	material.render_priority = 2
	layers.front_world.add_child(core)
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE
	fire.mesh = plane
	plasma.shader = Envelope
	plasma.render_priority = -1
	fire.material_override = plasma
	fire.visible = false
	layers.front_world.add_child(fire)

# One batch per side, plus the two meshes used by the Fireball shader.
# They remain pooled between casts and leave the shared worlds on restart.
func dispose() -> void:
	for node in [back.surface,front.surface,core,fire]:
		node.free()

func clear_flames() -> void:
	core.visible = false
	fire.visible = false

func submit() -> void:
	back.submit()
	front.submit()

func _v(p: Vector2) -> Vector3:
	return Vector3(p.x, p.y, 0)

func _dir(a: float) -> Vector3:
	return Vector3(cos(a), sin(a), 0)

# A tilted hoop with a bright filament. Half of a ground ring passes behind
# the fighter. Freestanding shockwaves can use the entire front layer.
func _hoop(p: Vector3, radius: float, tilt: float, width: float, color: Color, angle: float = 0.0, ground: bool = false) -> void:
	var basis := Basis(Vector3.BACK,angle) * Basis(Vector3.RIGHT,tilt)
	var last := p + basis.x*radius
	for i in range(1,49):
		var pt := p + basis*_dir(TAU*i/48.0)*radius
		var layer := back if ground and pt.z < 0 else front
		var glow := Color(color, color.a*0.26)
		layer.line(last,pt,width*3,width*3,glow,glow)
		layer.line(last,pt,width,width,color,color)
		last = pt

# Sparks follow ballistic paths with independently staggered lifetimes.
func _sparks(p: Vector3, t: float, hot: Color, cold: Color, speed: float, count: int, frost: bool = false) -> void:
	for i in count:
		var seed := float(i)*2.399963
		var life := 0.54 + 1.16*fposmod(seed*1.81,1.0)
		var q := (t - 0.10*fposmod(seed,1.0))/life
		if q < 0 or q >= 1: continue
		var v := Vector3(cos(seed), sin(seed)*0.83 - 0.31, sin(seed*3.7)*0.68).normalized()
		var velocity := v*speed*(0.43+0.65*fposmod(i*0.3347,1.0))
		var point := p + velocity*(1.0-exp(-3.4*q)) + DOWN*(speed*0.78*q*q)
		var length := (1.0-q)*(14+float(i%9)*3.2)
		var axis := (velocity*exp(-3.4*q)*3.4+DOWN*speed*1.56*q).normalized()
		var layer := front if v.z >= 0 else back
		var color := Color(hot.lerp(cold,q),1.0-q*q)
		if frost and i%3 == 0:
			layer.shard(point-axis*length,point,4.0*(1-q),color,seed+q*6.0)
		else:
			layer.line(point-axis*length,point,0.7,5.5*(1-q),Color(cold,0.0),color)
		if i%4 == 0:
			layer.star(point, 12.0*(1-q), color, seed+q*2)
			layer.glow(point,15*(1-q),Color(cold,0.38*(1-q)))

func orb(at: Vector2, source: Vector2, age: float, charge: bool) -> void:
	var p := _v(at)
	var radius := 39.0 if not charge else 8.0+25.0*smoothstep(0.0,0.34,age)
	var direction := _v(at-source).normalized()
	if direction == Vector3.ZERO: direction = Vector3.RIGHT
	var n := Vector3(-direction.y, direction.x, 0)
	core.visible = true
	core.position = Vector3(p.x,-p.y,0)
	core.scale = Vector3.ONE*radius
	core.rotation = Vector3(age*2.1,age*4.2,age*2.7)
	material.set_shader_parameter("age",age)
	material.set_shader_parameter("heat",1.0)
	back.glow(p,radius*4.4,Color(FIRE,0.6))
	front.glow(p,radius*1.9,Color(GOLD,0.8))
	back.glow(p+DOWN*77,118,Color(FIRE,0.55),0.19)
	var length := minf(222.0,at.distance_to(source))
	if not charge:
		fire.visible = true
		fire.scale = Vector3(222,170,1)
		fire.rotation.z = -(at-source).angle()
		fire.position = core.position-Vector3(direction.x,-direction.y,0)*111
		plasma.set_shader_parameter("elapsed",age)
		plasma.set_shader_parameter("travel",length/222.0)
		plasma.set_shader_parameter("impact",false)
	# Braided, tapering flame tails rotating around the projectile's path.
	for i in 9:
		var phase := i*2.39996 + age*6.0
		var reach := length*(0.56+0.38*sin(i*32.0+age*12)+0.1)
		var last := p
		var width := 0.0
		for j in 15:
			var t := j/14.0
			var a := phase - t*5.4
			var edge := radius*(1.18-0.7*t+0.18*sin(t*6+i+age*16))
			var pt := p-direction*reach*t + (n*cos(a)+Vector3.BACK*sin(a))*edge
			var size := (radius*0.20+3)*(1.0-t)
			var color := Color(GOLD.lerp(FIRE,t),0.88*(1-t))
			if j > 0 and not charge:
				var layer := front if pt.z>0 else back
				layer.line(last,pt,width*1.8,size*1.8,Color(FIRE,color.a*0.55),Color(FIRE,color.a*0.5))
				layer.line(last,pt,width,size,color,color)
				layer.line(last,pt,width*0.3,size*0.3,Color(WHITE,color.a),Color(WHITE,color.a))
			last = pt
			width = size
		if charge:
			var point := p + _dir(phase)*(22+78*(1.0-age/0.38))
			front.line(point,point.lerp(p,0.45),0,3,FIRE,GOLD)
		else:
			front.star(last,3+float(i%4),GOLD,phase)
	if charge:
		_hoop(p,radius*1.27,1.15,2.8,Color(WHITE,0.96),age*6.1)

func explosion(at: Vector2, t: float) -> void:
	var p := _v(at)
	var q := 1.0-exp(-6.0*t)
	var pulse := 1.0-smoothstep(0.1,0.85,t)
	var floor_at := p+DOWN*70
	back.glow(floor_at,215,Color(FIRE,0.72*(1.0-smoothstep(0.5,1.9,t))),0.27)
	if pulse > 0:
		_hoop(p,32+q*151,0.66,8*pulse,Color(GOLD,pulse*0.78),-0.38)
		_hoop(floor_at,42+q*169,1.27,6*pulse,Color(WHITE,pulse),0,true)
	if t < 1.30:
		fire.visible = true
		fire.position = Vector3(p.x,-p.y,0)
		fire.scale = Vector3(468,466,1)
		fire.rotation.z = 0
		plasma.set_shader_parameter("impact",true)
		plasma.set_shader_parameter("elapsed",t)
	front.glow(p,175,Color(FIRE,pulse*0.32))
	var flare := 1.0-smoothstep(0.05,0.30,t)
	front.star(p,103*flare,Color(WHITE,flare),0.6+t)
	_sparks(p,t,WHITE,FIRE,213,82)
	# Slow airborne cinders survive the shockwave.
	for i in 30:
		var q2 := (t+i*0.011)/2.38
		if q2 >= 1: continue
		var point := p+Vector3(sin(i*11.3+q2*1.4)*164,46-268*q2*(0.5+0.5*absf(cos(i))),0)
		front.star(point,5*(1-q2),Color(GOLD,1-q2*q2),q2*5)

func vault(start: Vector2, offset: Vector2, progress: float) -> void:
	# Follow the game's airborne path, with three ribbons weaving around it.
	var from := _v(start)
	for strand in 3:
		var last := from
		var tint := SKY if strand != 1 else GOLD
		var width := 0.0
		for i in 33:
			var u := i/32.0
			var a := TAU*(progress*u*1.5 + strand/3.0)
			var center := from+_v(offset)*u+UP*(31.0+42.0*sin(PI*progress*u))
			var point := center + Vector3(0,cos(a),sin(a))*32.0
			var layer := back if point.z < 0 else front
			var size := 10*sin(PI*u)*progress
			if i>0:
				layer.line(last,point,width*2.4,size*2.4,Color(BLUE,0.38),Color(BLUE,0.38))
				layer.line(last,point,width,size,tint,tint)
				layer.line(last,point,width*0.31,size*0.31,WHITE,WHITE)
			if i%5==0:
				layer.star(point,7,tint,a)
			width = size
			last = point
	_hoop(from,58.0,1.28,3.0,Color(SKY,1.0-progress),0,true)
	back.glow(from+_v(offset)+UP*78,134,Color(SKY,0.75))

func ice(at: Vector2, foot: Vector2, t: float) -> void:
	var p := _v(at)
	var ground := _v(foot)
	var q := 1.0-exp(-5*t)
	var flash := 1.0-smoothstep(0.05,0.65,t)
	var ice_alpha := 1.0-smoothstep(0.62,1.46,t)
	back.glow(ground,245,Color(BLUE,ice_alpha*0.85),0.37)
	back.glow(p,222,Color(SKY,flash))
	if ice_alpha > 0:
		for i in 2:
			var a := ice_alpha*(1.0 if i==0 else 0.62)
			_hoop(ground,28+(200-42*i)*q,1.29,3.6,Color(SKY if i else WHITE,a),0,true)
		# Staggered crystalline crown. Tall facets sit behind the characters.
		for i in 13:
			var angle := i*TAU/13.0
			var near := sin(angle)>0
			var layer := front if near else back
			var base := ground+Vector3(cos(angle)*91,sin(angle)*19,sin(angle)*83)
			var delay := 0.15*absf(cos(angle))
			var rise := smoothstep(delay,delay+0.23,t)*ice_alpha
			var height := (38+18*sin(i*7.7)) if near else (213+65*sin(i*7.7))
			var tip := base + Vector3(cos(angle)*68,-height,sin(angle)*64)*rise
			var tint := Color(SKY.lerp(BLUE,0.17+0.16*sin(i)),0.94*ice_alpha)
			layer.shard(base,tip,rise*(13 if near else 31),tint,angle+t*0.24)
			layer.line(base,tip,3,1,Color(WHITE,0.3*ice_alpha),Color(WHITE,ice_alpha))
			layer.star(tip,14*rise,Color(WHITE,ice_alpha),-0.13)
	front.glow(p,125,Color(WHITE,flash))
	front.star(p,145*flash,Color(WHITE,flash),0.08+t*0.17)
	_sparks(p,t,WHITE,SKY,205,69,true)
	for i in 19:
		var u := (t+0.013*i)/2.15
		if u >= 1: continue
		var chip := p+Vector3(sin(i*2.4+u*0.9)*191, 90-270*u, 0)
		front.star(chip,12*(1-u),Color(WHITE,1-u),i*0.2+u)

func volley(start: Vector2, end: Vector2, t: float) -> void:
	var origin := _v(start)
	var target := _v(end)
	var axis := origin.direction_to(target)
	var n := Vector3(-axis.y,axis.x,0)
	for i in 3:
		var u := (t-i*0.057)/0.31
		if u < 0 or u >= 1 or t > 0.2: continue
		var tint := Color("#ff3853") if i != 1 else FIRE
		var dest := target+n*(i-1)*14
		var a := (1.0-u)*(1.0-smoothstep(0.12,0.20,t))
		front.glow(origin,80*a,Color(FIRE,a*(1.0-smoothstep(0.11,0.16,t))))
		front.star(origin,50*a,Color(WHITE,a*(1.0-smoothstep(0.11,0.16,t))),0.3+i)
		front.line(origin,dest,16*a,16*a,Color(tint,0.28*a),Color(tint,0.32*a))
		front.line(origin,dest,5*a,4*a,Color(GOLD,a),Color(WHITE,a))
		var point := origin.lerp(dest,minf(1.0,u*3.1))
		front.line(point.lerp(origin,0.34),point,0,9*a,Color(FIRE,0),Color(WHITE,a))
		front.star(point,21*a,Color(GOLD,a),i*0.3)
		# Three expanding compression rings perpendicular to the flash.
		var plane := Basis(axis,0.5)*n
		var last := origin
		for j in 23:
			var phase := TAU*j/22.0
			var pt := origin+axis*(23+u*64)+(plane*cos(phase)+axis.cross(plane)*sin(phase))*(13+22*u)
			if j: front.line(last,pt,2.2,2.2,Color(GOLD,a),Color(WHITE,a))
			last = pt
	_sparks(origin,t*2.8,WHITE,FIRE,73,15)

func shatter(at: Vector2, t: float) -> void:
	# This violet spell seal only appears for an actual interrupt.
	var p := _v(at)
	var flash := 1.0-smoothstep(0.05,0.85,t)
	var q := 1.0-exp(-5.4*t)
	back.glow(p,205,Color(PURPLE,0.93*(1-smoothstep(0.65,1.5,t))))
	front.glow(p,132,Color(LILAC,flash))
	for i in 2:
		_hoop(p,22+134*q,0.95,4*flash,Color(LILAC,flash),0.8+i*1.57+t*1.7)
	# Cracked sigil tiles spin out of plane and peel away in both depth layers.
	for i in 22:
		var a := i*TAU/22
		var life := 1.1 + 0.83*absf(sin(i*42.8))
		var u := minf(t/life,1.0)
		var fade := 1-smoothstep(0.32,1.0,u)
		var spin := Basis(_dir(a),4.1*u+cos(i))
		var d := _dir(a)
		var center := p+d*(40+q*(66+36*cos(i*6.97))) + DOWN*u*u*115
		var color := Color(PURPLE.lerp(LILAC,sin(i*4.1)*0.24+0.46),fade)
		var layer := front if i%2 == 0 else back
		var tangent := spin*_dir(a+PI/2.0)*15*fade
		var top := center+d*20*fade
		var bottom := center-d*(27+12*sin(i))*fade
		layer.tri(top+tangent,top-tangent,bottom,color,Color(LILAC,fade),Color(PURPLE,fade))
		layer.line(top+tangent,bottom,2,1,Color(WHITE,fade),color)
		layer.line(top+tangent,top-tangent,3,2,Color(WHITE,fade),color)
	front.star(p,139*flash,Color(WHITE,flash),0.71+t)
	front.star(p,86*flash,Color(WHITE,flash),0.04-t)
	_sparks(p,t,WHITE,LILAC,205,64,true)

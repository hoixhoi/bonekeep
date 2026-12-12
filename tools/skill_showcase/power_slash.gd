extends RefCounted
## Power Slash. The blade cuts a tilted disc with a hot edge in front of
## the enemy and sparks that travel around both sides of the fighters.
const Batch = preload("res://tools/skill_showcase/batch.gd")
const WHITE := Color("#fffdec")
const GOLD := Color("#ffda52")
const AMBER := Color("#ff8314")
const RED := Color("#ed1736")
const WINE := Color("#ae0730")

static func charge(back: Batch, front: Batch, blade: PackedVector2Array, t: float) -> void:
	var grip := Vector3(blade[0].x,blade[0].y,0)
	var tip := Vector3(blade[1].x,blade[1].y,0)
	var power := smoothstep(0,1,t)
	back.glow(tip,145*power,Color(RED,0.65*power))
	for i in 16:
		var a := i*2.4+t*1.3
		var dir := Vector3(cos(a),sin(a),cos(a*2))
		var u := clampf(t*1.5-fmod(i*0.317,0.6),0,1)
		var pt := tip+dir*(122*(1-u)+5)
		var batch := back if dir.z < 0 else front
		batch.line(pt+dir*24,pt,0,3,Color(RED,0),Color(GOLD,sin(u*PI)))
	front.glow(tip,78*power,Color(AMBER,0.67*power))
	front.line(grip,tip,17*power,4,Color(AMBER,0.35),Color(GOLD,power))
	front.line(grip,tip,6*power,1,Color(GOLD,power),Color(WHITE,power))
	front.star(tip,35*power,Color(WHITE,power),1.9*t)

# Basis of the inclined cutting plane. Moving through the arc raises the
# blade over the caster before it swings down and out towards the viewer.
static func _radial(angle: float) -> Vector3:
	var across := Vector3(0.96,0.0,-0.28)
	var down := Vector3(0.168,0.8,0.576)
	return across*cos(angle)+down*sin(angle)

static func _sweep(back: Batch, front: Batch, grip: Vector3, hit: Vector3, age: float) -> void:
	var t := clampf(age/0.6,0,1)
	if t >= 1: return
	var fade := 1.0-smoothstep(0.29,1.0,t)
	var step := 1.0-pow(1-t,4)
	var radius := 164.0+137*step
	var pivot := Vector3(hit.x-142,grip.y,0)
	var start := -2.32+3.8*t
	var end := 0.26+1.31*step
	# Thin leading edge, incandescent core, red trailing skirt and two
	# detached ribbons. Taper both ends and flicker only the inner contour.
	var colors := [Color(WINE,0),Color(RED,0.62),Color(AMBER,0.99),WHITE,WHITE,
		GOLD,Color(AMBER,0.0)]
	var prev := PackedVector3Array()
	var previous := 0.0
	var strands := [Vector3.ZERO,Vector3.ZERO]
	for i in 81:
		var u := i/80.0
		var dir := _radial(lerpf(start,end,u))
		var taper := pow(maxf(sin(u*PI),0),0.83)
		var width := taper*(41+37*u)*fade
		var rough := 0.17*sin(30*u+age*11)+0.10*sin(75*u+age*22)
		var opacity := fade*smoothstep(0.0,0.055,minf(u,1-u))
		var rim := pivot+dir*radius
		var points := PackedVector3Array()
		for distance in [-1.16+rough,-0.58+rough*0.4,-0.30,-0.16,0.0,0.05,0.30]:
			points.append(rim+dir*width*distance)
		if i > 0:
			for j in colors.size()-1:
				var a: Color = colors[j]
				var b: Color = colors[j+1]
				front.quad(prev[j],prev[j+1],points[j+1],points[j],
					Color(a,a.a*previous),Color(b,b.a*previous),Color(b,b.a*opacity),Color(a,a.a*opacity))
		# Filaments and flying sparks separate from the outer edge.
		for strand in 2:
			var shift := (14+11*strand+9*sin(u*5+age*9))*taper
			var radial := radius+(shift if strand==1 else -width-shift)
			var color := GOLD if strand==1 else AMBER
			var pt := pivot+dir*radial
			if i>0:
				var layer := front if dir.z>0 else back
				layer.line(strands[strand],pt,3*taper,3*taper,Color(color,previous),Color(color,opacity))
			strands[strand] = pt
		if i%5==3:
			var point := rim+dir*(27+36*sin(i*4.36)+age*142)
			var tangent := _radial(lerpf(start,end,u)+PI*0.5)
			back.line(point-tangent*36,point,0,3,Color(RED,0),Color(GOLD,opacity))
			back.star(point,4*taper,Color(WHITE,opacity),age*12+i)
		prev = points
		previous = opacity

static func _shock(back: Batch, front: Batch, center: Vector3, age: float) -> void:
	if age >= 0.84: return
	var t := age/0.84
	var radius := 36+254*(1-pow(1-t,3))
	var fade := (1-t)*(1-t)
	back.glow(center,radius,Color(RED,fade*0.72),0.24)
	for i in 80:
		var a := TAU*i/80.0
		var b := TAU*(i+1)/80.0
		var p := Vector3(cos(a),sin(a)*0.24,sin(a)*0.97)
		var q := Vector3(cos(b),sin(b)*0.24,sin(b)*0.97)
		var batch := front if p.z>0 else back
		var edge := Color(GOLD,fade)
		batch.quad(center+p*radius,center+q*radius,center+q*radius*0.80,center+p*radius*0.80,
			Color(AMBER,fade*0.75),Color(AMBER,fade*0.75),Color(RED,0),Color(RED,0))
		batch.line(center+p*radius,center+q*radius,3*fade,3*fade,edge,edge)

static func _contact(back: Batch, front: Batch, hit: Vector3, age: float, scale: float) -> void:
	var hot := 1.0-smoothstep(0.04,0.49,age)
	back.glow(hit,232*scale,Color(RED,hot*0.88))
	front.glow(hit,117*scale,Color(AMBER,hot*0.82))
	front.glow(hit,66*scale,Color(WHITE,hot))
	if hot>0:
		var cut := Vector3(0.8,-0.6,0)
		for side in [-1,1]:
			var end: Vector3 = hit+cut*side*scale*(113+age*340)
			front.line(hit,end,26*hot,0,Color(RED,hot),Color(AMBER,0))
			front.line(hit,end,9*hot,0,Color(WHITE,hot),Color(GOLD,hot*0.25))
		front.star(hit,75*scale*hot,Color(GOLD,hot),-0.18+age)
		front.star(hit,47*scale*hot,Color(WHITE,hot),-0.18+age)
	# A fan of tumbling hot chips. Deceleration from drag, then a downward
	# fall and a final fade into rising cinders, all on the combat clock.
	for i in int(56*scale):
		var a := i*2.39996
		var seed := fmod(i*0.61803,1.0)
		var t := age-0.11*seed
		if t<0: continue
		var cinder := i%3==0
		var lifetime := 0.48+0.56*seed+(0.96 if cinder else 0.0)
		if t>=lifetime: continue
		var fade := 1.0-smoothstep(0.25,1.0,t/lifetime)
		var speed := scale*(390+740*fmod(i*0.3137,1.0))
		var v := Vector3(cos(a)+0.26,sin(a)-0.29,sin(i*0.67))*speed
		var gravity := Vector3(0,-58 if cinder else 430,0)
		var drag := exp(-4*t)
		var pt := hit+v*(1-drag)*0.25+gravity*t*t
		var axis := (v*drag+gravity*2*t).normalized()
		var batch := front if pt.z>0 else back
		var size := scale*(1.8+3*seed)
		var tint := Color(GOLD.lerp(RED,t/lifetime),fade)
		if pt.y>hit.y+75: continue
		batch.glow(pt,5*size,Color(AMBER,0.42*fade))
		if cinder:
			batch.star(pt,size*(1.45+0.7*sin(13*t+i)),tint,a+t*3)
		else:
			batch.line(pt-axis*drag*68,pt,0,size,Color(RED,0),tint)
			batch.shard(pt-axis*size,pt+axis*size*(1+5*drag),size*0.7,tint,a+t*15)

static func impact(back: Batch, front: Batch, source: Vector2, target: Vector2, age: float) -> void:
	var hit := Vector3(target.x,target.y,0)
	_shock(back,front,hit+Vector3(0,60,0),age)
	_sweep(back,front,Vector3(source.x,source.y,0),hit,age)
	_contact(back,front,hit,age,1.0)

static func splash(back: Batch, front: Batch, point: Vector2, age: float) -> void:
	_contact(back,front,Vector3(point.x,point.y,0),age,0.58)

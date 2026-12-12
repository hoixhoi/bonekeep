extends RefCounted
## Charge responses use their logical skill IDs even when displayed on the right.
## The cast and the battle controller's existing success feedback are separate.
const Batch = preload("res://scripts/skill_fx/batch.gd")
const LIGHT := Color("#fffceb")
const GOLD := Color("#ffce46")
const AMBER := Color("#ff850f")
const FIRE := Color("#fb3915")
const ICE := Color("#86f5ff")
const BLUE := Color("#2285ff")
const GREEN := Color("#aaff63")
const VIOLET := Color("#cf75ff")
const SHADOW := Color("#4b16b3")
const RISE := Vector3(0,-1,0)

static func render(back: Batch, front: Batch, id: int, source: Vector2, targets: Array[Vector2], age: float) -> void:
	var p := Vector3(source.x,source.y,0)
	if id in [3,15,19]:
		if targets.is_empty(): return
		var hit := Vector3(targets[0].x,targets[0].y,0)
		match id:
			3: _lightning(back,front,p,hit,age)
			15: _detonate(back,front,p,hit,age)
			19: _blizzard(back,front,targets,hit,age)
		return

	var guard := id in [1,9,17,27]
	var duration := 0.85 if guard else 0.65
	var color := GOLD
	match id:
		6: color = GREEN
		11: color = VIOLET
		23,25: color = ICE
		17: color = Color("#ff6651")
	# The silhouette vanishes with the active window. Only loose particles linger.
	_sparks(back,front,p,age,color,120.0,1.23)
	if age >= duration: return
	var alpha := 1.0-smoothstep(duration-0.12,duration,age)
	var spread := 0.36+0.64*(1.0-exp(-age*23))
	back.glow(p,172*spread,Color(color,alpha*0.63))
	for i in range(1,targets.size()):
		var foot := Vector3(targets[i].x,targets[i].y+57,0)
		back.glow(foot,68*spread,Color(color,alpha*0.54),0.34)
		var point := foot+Vector3(46,-21,0)
		front.star(point,10*spread,Color(color,alpha),age*4)
	match id:
		1: _shield(front,p,age,spread,alpha)
		9: _dome(back,front,p,age,spread,alpha)
		17: _stance(back,front,p,age,spread,alpha)
		27: _chi(back,front,p,age,spread,alpha)
		6,11: _slipstream(back,front,p,age,spread,alpha,id==11)
		23: _fang(back,front,p,age,spread,alpha)
		25: _wings(back,p,age,spread,alpha)

static func _sparks(back: Batch, front: Batch, p: Vector3, age: float, color: Color, size: float, life: float) -> void:
	for i in 24:
		var t := age/(life*(0.55+0.45*fmod(i*0.381,1.0)))
		if t>=1: continue
		var a := i*2.4
		var dir := Vector3(cos(a),sin(a)*0.54,sin(i*4.3))
		var pos := p+dir*size*(0.18+0.94*(1.0-exp(-5*t)))+RISE*size*t*t
		var batch := front if dir.z>0 and absf(pos.x-p.x)>40 else back
		var alpha := 1.0-smoothstep(0.26,1.0,t)
		var tint := Color(color,alpha)
		batch.line(pos-dir*(33*alpha),pos,0,3,Color(color,0),tint)
		batch.star(pos,alpha*(6+3*sin(i+age*12)),tint,a+age*3)

# A raised center and a gold bevel catch light as the shield swings into place.
static func _shield(front: Batch, p: Vector3, age: float, scale: float, alpha: float) -> void:
	var center := p+Vector3(67,-7,18)*scale
	var yaw := 0.62+0.64*exp(-age*10)-0.22*sin(age*5)
	var right := Vector3(cos(yaw),0,-sin(yaw))*scale
	var peak := center+Vector3(sin(yaw),0,cos(yaw))*22*scale
	var outline := [Vector2(0,-89),Vector2(32,-73),Vector2(64,-67),Vector2(57,9),
		Vector2(41,42),Vector2(0,78),Vector2(-41,42),Vector2(-57,9),Vector2(-64,-67),Vector2(-32,-73)]
	front.glow(center,115*scale,Color(AMBER,0.65*alpha))
	var last := Vector3.ZERO
	for i in outline.size()+1:
		var v: Vector2 = outline[i%outline.size()]
		var edge := center+right*v.x-RISE*v.y*scale
		if i>0:
			var tint := Color(Color("#91e8ff") if i<=5 else Color("#3274ba"),alpha*0.78)
			front.tri(peak,last,edge,Color(LIGHT,alpha*0.86),tint,tint.darkened(0.4))
			front.line(last,edge,11*scale,11*scale,Color(AMBER,alpha),Color(GOLD,alpha))
			front.line(last,edge,4*scale,4*scale,Color(LIGHT,alpha),Color(GOLD,alpha))
			front.line(peak.lerp(last,0.8),peak.lerp(edge,0.8),2,2,Color(GOLD,alpha),Color(GOLD,alpha))
		last = edge
	front.star(peak,52*scale,Color(GOLD,alpha))
	front.star(peak,38*scale,Color(LIGHT,alpha))
	front.glow(peak,42*scale,Color(LIGHT,0.75*alpha))

# A rotating cage of light arches over the Paladin. The near half stays clear.
static func _dome(back: Batch, front: Batch, p: Vector3, age: float, scale: float, alpha: float) -> void:
	var floor_pos := p+RISE*(-52)
	var apex := floor_pos+RISE*(201*scale)
	for i in 12:
		var angle := TAU*i/12+age*1.22
		var side := Vector3(cos(angle),sin(angle)*0.22,sin(angle))*122*scale
		var batch := front if side.z>0 else back
		var last := apex
		for j in range(1,13):
			var phi := PI*0.5*j/12
			var pt := floor_pos+side*sin(phi)+RISE*(201*scale*cos(phi))
			var a := alpha*(1.0-0.9*maxf(0,sin(angle))) if j>3 else alpha
			batch.line(last,pt,9,9,Color(AMBER,a*0.24),Color(GOLD,a*0.24))
			batch.line(last,pt,2,2,Color(GOLD,a),Color(LIGHT,a))
			last = pt
		batch.shard(last-RISE*6,last+RISE*25,6,Color(GOLD,alpha),angle)
		batch.glow(last,24,Color(AMBER,alpha*0.65))
	# Two luminous bands sweep around the rising dome.
	for i in 2:
		var phi := 1.52-0.70*i
		var center := floor_pos+RISE*201*scale*cos(phi)
		var radius := 122*scale*sin(phi)
		var x := Vector3.RIGHT*radius
		var y := Vector3(0,0.22,1)*radius
		_arc(back,front,center,x,y,age*4.1+PI*i,TAU,12,Color(GOLD,alpha*0.83))
	front.glow(apex,70,Color(GOLD,0.76*alpha))
	front.star(apex,38*scale,Color(LIGHT,alpha))

# A broad translucent trail and a white edge share a three-dimensional arc.
static func _arc(back: Batch, front: Batch, center: Vector3, x: Vector3, y: Vector3,
		start: float, sweep: float, width: float, tint: Color) -> void:
	var prev := center+x*cos(start)+y*sin(start)
	var inside := prev
	for i in range(1,29):
		var t := i/28.0
		var a := start+t*sweep
		var radius := x*cos(a)+y*sin(a)
		var edge := center+radius
		var inner := edge-radius.normalized()*width*sin(PI*t)
		var batch := front if edge.z>=0 else back
		var clear := Color(tint,0)
		batch.quad(prev,edge,inner,inside,tint,tint,clear,clear)
		batch.line(prev,edge,2.8,2.8,Color(LIGHT,tint.a*sin(PI*t)),Color(LIGHT,tint.a*sin(PI*t)))
		prev = edge
		inside = inner

static func _stance(back: Batch, front: Batch, p: Vector3, age: float, scale: float, alpha: float) -> void:
	# A red sun behind the Samurai, crossed by two guarding steel crescents.
	var sun := p+Vector3(0,-29,-70)
	back.glow(sun,148*scale,Color(FIRE,alpha))
	var last := sun+Vector3.RIGHT*91*scale
	for i in range(1,41):
		var a := TAU*i/40.0
		var rim := sun+Vector3(cos(a),sin(a),0)*91*scale
		back.tri(sun,last,rim,Color(FIRE,0.32*alpha),Color(FIRE,0.68*alpha),Color(FIRE,0.68*alpha))
		back.line(last,rim,3,3,Color(GOLD,alpha),Color(AMBER,alpha))
		last = rim
	for sign_x in [-1.0,1.0]:
		var x := Vector3(118,sign_x*63,0)*scale
		var y := Vector3(-sign_x*23,42,103)*scale
		_arc(back,front,p+Vector3(0,-15,-28),x,y,-2.48+scale*1.9+age*0.3,3.8,32,Color(FIRE,alpha))
		back.shard(sun+Vector3(sign_x*54,51,-2),sun+Vector3(sign_x*97,-119,-2),14,Color(GOLD,alpha),age*4.5)

static func _chi(back: Batch, front: Batch, p: Vector3, age: float, scale: float, alpha: float) -> void:
	for i in 3:
		var incline := i*PI/3+age*0.75
		var x := Vector3(cos(incline),sin(incline),0)*126*scale
		var y := Vector3(-sin(incline)*53,cos(incline)*53,108)*scale
		var a := age*5.7+i*2.1
		_arc(back,front,p,x,y,a-4.8,4.8,19,Color(GOLD,alpha))
		var bead := p+x*cos(a)+y*sin(a)
		var batch := front if bead.z>=0 else back
		batch.glow(bead,40,Color(AMBER,alpha))
		batch.glow(bead,18,Color(GOLD,alpha))
		batch.star(bead,13,Color(LIGHT,alpha),a)

static func _slipstream(back: Batch, front: Batch, p: Vector3, age: float, scale: float, alpha: float, shadow: bool) -> void:
	var color := VIOLET if shadow else GREEN
	for i in 3:
		var phase := i*2.094-age*8
		var center := p+RISE*(i*29.0-25.0)
		var x := Vector3(147,-34 if shadow else 29,0)*scale
		var y := Vector3(0,43,115)*scale
		_arc(back,front,center,x,y,phase,3.7,48 if shadow else 24,Color(SHADOW if shadow else GREEN,alpha))
	# A rake of purple afterimages or a wake of tumbling green leaves.
	for i in 11:
		var u := fposmod(age*1.8+i*0.41,1)
		var z := sin(i*3.5+age*5)
		var batch := front if z>0 and u>0.42 else back
		var pos := p+Vector3(74-u*263,(i-5)*14+z*24,96*z)
		var axis := Vector3(1,-0.21 if shadow else 0.26,0)
		var tint := Color(color,alpha*sin(PI*u))
		if shadow:
			batch.line(pos-axis*107,pos,0,18,Color(SHADOW,0),Color(SHADOW,tint.a))
			batch.line(pos,pos+axis*39,12,0,tint,Color(LIGHT,tint.a))
		else:
			var normal := Vector3(-axis.y,axis.x,0)*(7*cos(12*age+i))
			batch.quad(pos-axis*20,pos+normal,pos+axis*13,pos-normal,tint,Color("#249747",tint.a),tint,tint)
			batch.line(pos-axis*13,pos+axis*6,1.7,0,Color(LIGHT,tint.a),tint)

# A pair of spectral jaws opens above the Beast Tamer, then snaps shut.
static func _fang(back: Batch, front: Batch, p: Vector3, age: float, scale: float, alpha: float) -> void:
	var opening := 0.22+0.90*sin(PI*smoothstep(0.0,0.60,age))
	var hinge := p+Vector3(10,-36,-36)
	for side in [-1.0,1.0]:
		var prev := hinge
		for i in range(1,10):
			var u := i/9.0
			var point := hinge+Vector3(154*u,-34*u+side*opening*72*sin(1.8*u),sin(u*PI)*66)*scale
			var batch := front if point.z>0 and u>0.46 else back
			batch.line(prev,point,28,16,Color(BLUE,alpha*0.55),Color(BLUE,alpha*0.65))
			batch.line(prev,point,6,4,Color(ICE,alpha),Color(LIGHT,alpha))
			if i>4:
				var length := 48 if i==8 else 23
				var tip := point+Vector3(-8,-side*length*opening,24)*scale
				batch.shard(point,tip,8.5*scale,Color(ICE,alpha),age*5+i)
			prev = point
		var trail := hinge+Vector3(-68,side*54,0)
		_arc(back,front,trail,Vector3(107,0,0)*scale,Vector3(0,side*59,74)*scale,-2.6-age,3.4,26,Color(BLUE,alpha))

static func _wings(back: Batch, p: Vector3, age: float, scale: float, alpha: float) -> void:
	var lift := sin(age*PI*1.75)
	for side in [-1.0,1.0]:
		var root := p+Vector3(side*26,0,-60)
		for i in 9:
			var t := i/8.0
			var reach := 178-81*t+28*sin(PI*t)
			var joint := root+Vector3(side*55,-38+33*t,-8)*scale
			var tip := root+Vector3(side*reach*(1.0-0.28*t*t),-73-92*lift+t*(122+75*lift),-55*t)*scale
			var elbow := joint.lerp(tip,0.56)+Vector3(-side*13,19,32)*scale
			var shaft := tip-joint
			var w := Vector3(-shaft.y*side,absf(shaft.x),0).normalized()*(14.5-2*t)*scale
			var base := Color(BLUE,alpha*0.73)
			var rim := Color(ICE,alpha)
			var peak := Color(LIGHT,alpha)
			back.quad(joint,elbow-w,tip,elbow,base,rim,peak,peak)
			back.quad(joint,elbow,tip,elbow+w,base,peak,peak,base)
			back.line(joint,elbow,4,2,peak,peak)
			back.line(elbow,tip,2,0,peak,peak)
			back.line(elbow+w,tip,4,0,Color(GOLD,alpha),peak)
			back.line(root,joint,7,6,Color(GOLD,alpha),peak)
			if i%2==0: back.star(tip,9,peak,t+age*3)

static func _lightning(back: Batch, front: Batch, staff: Vector3, hit: Vector3, age: float) -> void:
	_sparks(back,front,hit,age,ICE,164,1.32)
	var power := 1.0-smoothstep(0.18,0.68,age)
	if power<=0: return
	back.glow(hit,198,Color(BLUE,power))
	front.glow(staff,67,Color(ICE,0.8*power))
	# The staff arc forks into a vertical strike. Every branch reaches the
	# same world impact as its parent as the current subsides.
	var tick := floorf(age*15)
	for i in 3:
		var from := staff if i==0 else hit+Vector3(-102 if i==1 else 72,-265,-80)
		var dir := from.direction_to(hit)
		var normal := Vector3(-dir.y,dir.x,0)
		var prev := from
		for j in range(1,16):
			var t := j/15.0
			var offset := sin(i*2.17+j*23.7+tick)*sin(t*PI)
			var point := from.lerp(hit,t)+(normal*37+Vector3.BACK*55)*offset
			var batch := front if i==0 or point.z>0 else back
			var tint := Color(BLUE,power)
			batch.line(prev,point,29,29,Color(BLUE,power*0.29),Color(BLUE,power*0.29))
			batch.line(prev,point,11,11,tint,Color(ICE,power))
			batch.line(prev,point,5,4,Color(LIGHT,power),Color(LIGHT,power))
			if j%4==0:
				var tip := point+normal*offset*68+dir*33
				batch.line(point,tip,4,0,Color(ICE,power),tint)
			prev = point
	front.star(hit,91*power,Color(ICE,power),age*3)
	front.star(hit,56*power,Color(LIGHT,power),age*3)

static func _detonate(back: Batch, front: Batch, muzzle: Vector3, hit: Vector3, age: float) -> void:
	_sparks(back,front,hit,age,GOLD,174,1.36)
	var flash := 1.0-smoothstep(0.07,0.37,age)
	if flash>0:
		var shot := Color(GOLD,flash)
		front.line(muzzle,hit,15*flash,3,shot,Color(LIGHT,flash))
		front.star(muzzle,54*flash,shot,0.36)
		front.star(muzzle,32*flash,Color(LIGHT,flash),0.36)
	var rise := 1.0-exp(-7*age)
	var fade := 1.0-smoothstep(0.09,1.05,age)
	if fade<=0: return
	back.glow(hit,192,Color(FIRE,fade))
	for i in 18:
		var a := i*2.4
		var dir := Vector3(cos(a),sin(a)-0.26,sin(i*5.6))
		var radius := 66+94*fmod(i*0.37,1)
		var end := hit+dir*radius*rise
		var batch := front if dir.z>0 else back
		var heat := Color(GOLD.lerp(FIRE,rise),fade)
		batch.line(hit,end,32*fade,2,Color(AMBER,fade),heat)
		batch.shard(end-dir*19,end+dir*13,7,heat,a+age*8)
		var smoke := end+RISE*age*86
		back.glow(smoke,48+age*37,Color(Color("#452841"),fade*rise*0.84))
		back.glow(end,50,Color(AMBER,fade))
	front.glow(hit,102,Color(AMBER,fade))
	front.star(hit,103*flash,Color(LIGHT,flash),age)

static func _blizzard(back: Batch, front: Batch, targets: Array[Vector2], hit: Vector3, age: float) -> void:
	var fade := 1.0-smoothstep(0.58,1.5,age)
	if fade<=0: return
	var scale := 1.0-0.58*exp(-9*age)
	back.glow(hit,230*scale,Color(BLUE,fade))
	for i in 3:
		var a := i*2.1-age*6
		var center := hit+RISE*(i*72-39)
		var x := Vector3(142+26*i,-28,0)*scale
		var y := Vector3(0,44,136)*scale
		_arc(back,front,center,x,y,a,4.92,29,Color(ICE,fade))
	for i in 32:
		var t := fposmod(i*0.53+age,1.0)
		var a := i*2.4-age*6
		var radius := (80+114*t)*scale
		var point := hit+Vector3(cos(a)*radius,48-t*211+32*sin(a),sin(a)*radius)
		var batch := front if point.z>0 else back
		var tint := Color(ICE,fade*sin(PI*t))
		batch.shard(point,point+Vector3(15*sin(a),-22,-13*cos(a)),5,tint,a)
	for target in targets:
		var center := Vector3(target.x,target.y+16,24)
		var radius := (47 if target==targets[0] else 25)*scale
		front.glow(center,1.64*radius,Color(BLUE,0.59*fade))
		for i in 6:
			var a := TAU*i/6+age
			var ray := Vector3(cos(a),sin(a),0)*radius
			var perp := Vector3(-ray.y,ray.x,0)
			var end := center+ray
			front.line(center,end,5,3,Color(LIGHT,fade),Color(ICE,fade))
			for sign_x in [-1.0,1.0]:
				var branch: Vector3 = center+ray*0.78+perp*sign_x*0.22
				front.line(center+ray*0.52,branch,3.5,2,Color(ICE,fade),Color(LIGHT,fade))

# The spirit wolf only runs after a successful Sidestep. Its existing sprite
# stays in the foreground, with two spectral ribbons twisting behind it.
static func counter(back: Batch, anchor: Vector2, age: float) -> void:
	var point := Vector3(anchor.x,anchor.y-16,0)
	for side in [-1.0,1.0]:
		var previous := point
		for i in range(1,18):
			var t := i/17.0
			var phase := t*6.2-age*14
			var offset := Vector3(-185*t,side*28*sin(phase),side*53*cos(phase))
			var next := point+offset
			var alpha := 0.84*(1-t)
			back.line(previous,next,18*alpha,14*alpha,Color(BLUE,alpha),Color(ICE,alpha))
			back.line(previous,next,5*alpha,4*alpha,Color(ICE,alpha),Color(LIGHT,alpha))
			previous = next
	back.glow(point,107,Color(ICE,0.56),0.65)

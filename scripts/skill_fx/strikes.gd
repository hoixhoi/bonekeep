extends RefCounted
## Close combat and ground spells. All positions are projected into the two
## orthographic battle layers. Local positive Z passes in front of the sprites.
const Batch = preload("res://scripts/skill_fx/batch.gd")
const DOWN := Vector3(0,1,0)
const WHITE := Color("#fffef2")
const GOLD := Color("#ffcc36")
const AMBER := Color("#ff7216")
const RED := Color("#fa2133")
const PURPLE := Color("#9c22ff")
const LILAC := Color("#efa2ff")
const LEAF := Color("#a2ff25")
const AZURE := Color("#2066ed")
const ICE := Color("#51e7ff")
const PALE := Color("#e7ffff")

static func _point(p: Vector2) -> Vector3:
	return Vector3(p.x,p.y,0)

# Circle in the plane of the road, with the normal tilted towards the camera.
static func _floor(a: float) -> Vector3:
	return Vector3(cos(a),0.28*sin(a),0.96*sin(a))

static func _stroke(layer: Batch, p: Vector3, q: Vector3, width: float, color: Color) -> void:
	var soft := Color(color,color.a*0.24)
	layer.line(p,q,width*3,width*3,soft,soft)
	layer.line(p,q,width,width,color,color)

static func _ring(back: Batch, front: Batch, center: Vector3, radius: float, color: Color) -> void:
	if color.a<=0: return
	var last := center+Vector3.RIGHT*radius
	for i in range(1,41):
		var pt := center+_floor(TAU*i/40.0)*radius
		_stroke(front if i<=20 else back,last,pt,3.0*color.a,color)
		last = pt

# Small aftershocks use the actual splash positions. The primary gets a larger
# burst with ballistic chips spinning about the tangent to their flight.
static func _sparks(back: Batch, front: Batch, p: Vector3, age: float, tint: Color, primary: bool) -> void:
	var scale := 1.0 if primary else 0.52
	var heat := 1.0-smoothstep(0.04,0.46,age)
	var floor_point := p+DOWN*60
	back.glow(floor_point,165*scale,Color(tint,0.55*(1-smoothstep(0,1.1,age))),0.24)
	if heat>0:
		back.glow(p,168*scale,Color(tint,0.8*heat))
		front.glow(p,79*scale,Color(tint,0.63*heat))
		front.star(p,46*scale*heat,Color(WHITE,heat),0.32+age)
	for i in (28 if primary else 9):
		var a := i*2.39996
		var seed := fmod(i*0.372,1.0)
		var t := (age-seed*0.12)/(0.76+seed*0.74)
		if t<0 or t>=1: continue
		var v := Vector3(cos(a),0.82*sin(a)-0.38,sin(a*3.63))*scale*(76+126*fmod(i*0.783,1.0))
		var drag := exp(-4.7*t)
		var pt := p+v*(1-drag)+DOWN*(130*scale*t*t)
		var fade := (1-smoothstep(0.28,1,t))*(1-smoothstep(50,90,pt.y-p.y))
		if fade<=0: continue
		var layer := front if pt.z>=0 else back
		var color := Color(tint.lerp(WHITE,0.58*(1-t)),fade)
		var axis := (4.7*v*drag+DOWN*260*scale*t).normalized()
		if i%3==0:
			layer.shard(pt-axis*12*scale,pt+axis*6*scale,4*scale*fade,color,a+t*8)
		else:
			layer.line(pt-axis*(3+57*drag)*scale,pt,0,4*scale,Color(tint,0),color)
			layer.star(pt,scale*fade*(5+3*sin(a+t*12)),color,a+t*2)

# Holy Smite. A sun cross over the target casts several shafts through
# a descending halo. The lower halo settles at the point of impact.
static func _smite(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.34,1.18,age)
	if fade<=0: return
	var halo := hit-DOWN*minf(160+age*47,hit.y-301)
	var rise := smoothstep(0,0.23,age)
	var gold := Color(GOLD,fade)
	var sun := Color(WHITE,fade)
	var foot := hit+DOWN*60
	back.glow(halo,133,Color(AMBER,fade*0.8))
	back.glow(halo,77,gold)
	_ring(back,front,foot,54+100*rise,gold)
	_ring(back,front,halo-DOWN*25,58+23*rise,gold)
	for i in 9:
		var arm := _floor(TAU*i/9.0+age*1.7)
		var layer := back if arm.z<0 else front
		layer.line(halo+arm*49,foot+arm*86,2+3*(i%2),14,
			Color(WHITE,0.61*fade),Color(GOLD,0.03*fade))
		var pt := foot+arm*88-DOWN*fmod(i*57+age*223,185)
		layer.star(pt,fade*(6+4*sin(age*9+i)),sun,age*2)
	front.line(halo,hit,13,64,Color(GOLD,fade*0.75),Color(AMBER,0))
	front.line(halo,hit,6,3,sun,Color(GOLD,0))
	for d in [Vector3.RIGHT,-Vector3.RIGHT,DOWN,-DOWN]:
		var length := 99.0 if d==DOWN else 46.0
		var tip: Vector3 = halo+d*length*(0.71+0.29*rise)
		front.line(halo,tip,23,17,Color(AMBER,fade),gold)
		front.line(halo,tip,13,9,sun,sun)
		front.star(tip,11*fade,sun,PI*0.25)

# Tapered, incandescent edge shared by the twin dagger cuts and the
# samurai's spinning ribbons. Keep the outside line razor thin.
static func _edge(layer: Batch, p: Vector3, q: Vector3, normal: Vector3,
		w: float, next_w: float, color: Color) -> void:
	var tail := Color(color,0)
	var core := Color(WHITE,color.a)
	layer.quad(p,q,q+normal*next_w,p+normal*w,color,color,tail,tail)
	layer.line(p,q,w*0.43,next_w*0.43,color,color)
	layer.line(p,q,w*0.13,next_w*0.13,core,core)

static func _swift(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	for i in 2:
		var t := (age-0.045*i)/0.64
		if t<0 or t>=1: continue
		var sign_x := 1-2*i
		var axis := Vector3(0.77*sign_x,-0.6,0.22).normalized()
		var normal := Vector3(-axis.y,axis.x,0)
		var fade := 1-smoothstep(0.32,1,t)
		var step := 1.0-pow(1-t,4)
		var prev := Vector3.ZERO
		var width := 0.0
		for j in 33:
			var f := j/32.0
			var u := lerpf(-143.0+219*t*t,38+153*step,f)
			var pt := hit+axis*u+normal*(sign_x*u*u*0.0013)
			var w := 49*sin(PI*f)*fade
			if j>0:
				_edge(front,prev,pt,normal*sign_x,width,w,Color(PURPLE,fade))
				var offset := normal*sign_x*(18+step*7)
				back.line(prev-offset,pt-offset,width*0.073,w*0.073,Color(LILAC,fade),Color(LILAC,fade))
			prev = pt
			width = w
		front.shard(prev-axis*54,prev+axis*8,11*fade,Color(LILAC,fade),age*8)
		front.star(prev,15*fade,Color(WHITE,fade),0.55*sign_x)

static func _storm(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.39,1.08,age)
	if fade<=0: return
	var grow := smoothstep(0,0.31,age)
	for i in 3:
		var radius := 78+36*i+49*grow
		var center := hit+DOWN*(32-i*62-age*32)
		var roll := 0.22*sin(age*8+i*0.7)
		var prev := Vector3.ZERO
		var width := 0.0
		for j in 49:
			var f := j/48.0
			var a := 4.76*f+i*2.08+age*11
			var dir := _floor(a).rotated(Vector3.BACK,roll)
			var pt := center+dir*radius-DOWN*(f*39)
			var w := 34*sqrt(maxf(0,sin(PI*f)))*fade
			var layer := back if dir.z<0 else front
			if j>0:
				_edge(layer,prev,pt,DOWN,width,w,Color(RED,fade))
				var hot := Color(AMBER,fade)
				layer.line(prev-DOWN*7,pt-DOWN*7,width*0.05,w*0.05,hot,hot)
			if j%9==0:
				var tangent := _floor(a+PI*0.5).rotated(Vector3.BACK,roll)
				layer.shard(pt-tangent*24,pt+tangent*29,8*fade,Color(RED,fade),age*9+j)
			prev = pt
			width = w

static func _lash(back: Batch, front: Batch, source: Vector3, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.58,1.28,age)
	if fade<=0: return
	var last := source
	var green := Color(LEAF,fade)
	# An elastic bend from the hand tightens into a spiral around the captive.
	for i in range(1,65):
		var t := i/64.0
		var pt: Vector3
		var coil := (t-0.46)/0.54
		if coil<0:
			var u := t/0.46
			var bend := sin(PI*u)*sin(13*age-u*3)*exp(-age*3)
			pt = source.lerp(hit+DOWN*50,u)+Vector3(0,94,49)*bend
		else:
			var angle := TAU*2.25*coil+PI*0.5
			var radius := 1.0+sin(PI*coil)*(69+33*exp(-age*6))
			pt = hit+DOWN*(50-161*coil)+_floor(angle)*radius
		var layer := front if pt.z>=0 or coil<0 else back
		layer.line(last,pt,12*fade,12*fade,Color("#19452a",fade),Color("#266313",fade))
		_stroke(layer,last,pt,4*fade,green)
		if i%4==0:
			var tangent := last.direction_to(pt)
			var normal := Vector3(-tangent.y,tangent.x,0)*(1.0 if i%8==0 else -1.0)
			var tip := pt+(normal*23+tangent*9)*fade
			layer.shard(pt,tip,7*fade,green,t*9+age*4)
			layer.line(pt,tip,2,0,Color(WHITE,fade),green)
		last = pt

# Meteor Fist. Four hot knuckles leave separate trails in the descending
# fire, pushing a corona of incandescent basalt up from the road.
static func _meteor(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	var heat := 1-smoothstep(0.14,0.56,age)
	var foot := hit+DOWN*52
	var progress := 1-exp(-7*age)
	_ring(back,front,foot,32+177*progress,Color(GOLD,1-smoothstep(0.19,0.75,age)))
	if heat>0:
		var slope := Vector3(-0.59,-0.79,0.17)
		var tangent := Vector3(0.8,-0.6,0)
		for i in 8:
			var spread := 1.0-i/8.0
			var pt := hit+slope*spread*223*heat+tangent*sin(i*3+age*12)*14
			back.glow(pt,130-63*spread,Color(RED,0.48*heat*(1-spread)))
			var tail := pt+slope*(48+34*sin(i))
			back.line(tail,pt,0,9,Color(RED,0),Color(GOLD,heat*(1-spread)))
		for i in 4:
			var p := hit+tangent*(i-1.5)*19
			var tail := p+slope*(201+54*sin(7*i))*heat
			front.line(tail,p,0,23,Color(RED,0),Color(AMBER,heat))
			front.line(tail,p,0,8,Color(AMBER,0),Color(WHITE,heat))
			front.glow(p,41,Color(GOLD,0.74*heat))
	for i in 17:
		var dir := _floor(i*2.39996)
		var t := age/(0.6+0.55*fmod(i*0.71,1.0))
		if t>=1: continue
		var fade := 1-smoothstep(0.55,1,t)
		var offset := dir*(110+75*cos(i*27))
		var spot := foot+offset*progress
		var rock := spot-DOWN*(4*t*(1-t)*(111+74*sin(i*9)))
		var layer := front if dir.z>=0 else back
		var fire := Color(AMBER,fade)
		back.line(foot,spot,7,0,Color(GOLD,fade),fire)
		layer.glow(rock,32,fire)
		var axis := Vector3(cos(i+age*9),sin(i+age*9),dir.z)
		layer.shard(rock-axis*12,rock+axis*17,12*fade,Color("#9e3310",fade),i+t*7)
		layer.line(rock+axis*14,rock+axis*8,0,5,fire,Color(GOLD,fade))

static func _glacier(back: Batch, front: Batch, source: Vector3, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.25,0.96,age)
	if fade<=0: return
	var dir := source.direction_to(hit)
	if dir.is_zero_approx(): dir = Vector3.RIGHT
	var travel := 1-exp(-age*10)
	var tip := hit+dir*(35+154*travel)
	var hilt := hit.lerp(source,fade)
	var ice := Color(ICE,fade)
	var white := Color(PALE,fade)
	for i in 7:
		var t := i/7.0
		back.glow(hilt.lerp(tip,t),57+29*t,Color(AZURE,fade*(0.08+0.28*t)))
	front.line(hilt,tip,11*fade,32*fade,Color(AZURE,fade*0.38),ice)
	front.line(hilt,tip,1,8,white,white)
	# Crystal flutes turn around the thrust axis, with one bright ridge on
	# the spearhead. A twin golden barb picks up the detail of the skill icon.
	var normal := dir.cross(Vector3.BACK)
	for i in 11:
		var spoke := normal.rotated(dir,i*2.39996+3*age)
		var pt := hit+spoke*(28+73*travel)
		var layer := front if spoke.z>0 else back
		var offset := dir*(travel*149-96+23*(i%4))
		layer.line(pt+offset-dir*87,pt+offset,0,5,Color(AZURE,0),ice)
		layer.shard(pt+offset-dir*20,pt+offset+dir*22,6*fade,ice,age*8+i)
	front.shard(tip-dir*126,tip,24*fade,ice,age*4)
	for side in [-1,1]:
		var barb: Vector3 = tip-dir*116+normal*side*33
		front.shard(barb,tip-dir*55,8*fade,Color(GOLD,fade),age*4)
	front.line(tip-dir*102,tip,6*fade,0,white,white)
	front.star(tip,23*fade,white,age*3)

# Six ice branches and orbiting diamonds form the Rune Witch's frost seal.
static func _sigil(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.66,1.49,age)
	if fade<=0: return
	var scale := 0.38+0.62*(1-exp(-age*14))
	var center := hit-DOWN*minf(112+42*age,hit.y-336)
	var foot := hit+DOWN*59
	var blue := Color(ICE,fade)
	var white := Color(PALE,fade)
	back.glow(center,143*scale,Color(AZURE,0.92*fade))
	_ring(back,front,foot,141*scale,blue)
	_ring(back,front,foot,103*scale,white)
	var plane := Basis(DOWN,0.41*sin(age*4))*Basis(Vector3.FORWARD,age*1.2)
	var radius := 86*scale
	var last := center+plane.x*radius
	for i in range(1,49):
		var a := TAU*i/48.0
		var direction := plane*Vector3(cos(a),sin(a),0)
		var pt := center+direction*radius
		_stroke(back,last,pt,3.5,blue)
		last = pt
		if i%8==0:
			var arm := direction*radius
			var normal := direction.cross(plane.z)*radius
			_stroke(front,center,center+arm*0.89,5*scale,white)
			for side in [-1,1]:
				var fork: Vector3 = center+arm*0.68+normal*(side*0.23)
				_stroke(front,center+arm*0.46,fork,4*scale,blue)
			front.shard(pt-arm*0.14,pt+arm*0.29,9*scale*fade,blue,a+age*5)
		if i%4==0:
			var dir := _floor(a+age*1.8)
			var base := foot+dir*127*scale
			var layer := back if dir.z<0 else front
			layer.shard(base,base-DOWN*(34+22*cos(7*a))*scale,9*fade,blue,a)
	front.star(center,21*fade,white,age*3)

# A dark central aperture held open by a beveled, four-pointed purple star.
static func _hex(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.34,1.07,age)
	if fade<=0: return
	var center := hit-DOWN*(25+45*age)
	var scale := fade*(0.29+0.71*(1-exp(-age*18)))
	var plane := Basis(DOWN,sin(age*7)*0.48)*Basis(Vector3.BACK,age*1.35)
	back.glow(center,225*scale,Color(PURPLE,fade))
	for i in 8:
		var a := TAU*i/8
		var axis := plane*Vector3(cos(a),sin(a),0)
		var next := plane*Vector3(cos(a+PI/4),sin(a+PI/4),0)
		var p := axis*(114 if i%2==0 else 47)*scale
		var q := next*(114 if i%2==1 else 47)*scale
		var inner := Color("#21073c",fade)
		var outer := Color(PURPLE if i%2==0 else LILAC,fade)
		front.tri(center,center+p,center+q,inner,inner,inner)
		front.quad(center+p,center+q,center+q*0.63,center+p*0.63,outer,outer,inner,inner)
		_stroke(front,center+p,center+q,3*fade,Color(LILAC,fade))
		_stroke(front,center+p*0.63,center+q*0.63,3*fade,Color(WHITE,fade))
		var pt := center+axis*(115+91*age)
		var layer := front if axis.z>0 else back
		layer.shard(pt,pt+axis*54,16*scale,outer,a+age*6)
		layer.glow(pt,40*scale,Color(PURPLE,0.62*fade))

static func _snare(back: Batch, front: Batch, hit: Vector3, age: float) -> void:
	var fade := 1-smoothstep(0.69,1.43,age)
	if fade<=0: return
	var close := 1.0-exp(-age*14)
	var radius := 154-65*close
	var foot := hit+DOWN*53
	var steel := Color("#4e6180",fade)
	var bright := Color(PALE,fade)
	var frost := Color(ICE,fade)
	# Opposed chains tighten as the raised jaws snap inward.
	for side in [-1,1]:
		for i in 7:
			var link: Vector3 = foot+Vector3(side*(radius+17*i),sin(i*0.8-age*11)*5*close,0)
			var axis := DOWN.rotated(Vector3.RIGHT,PI*0.4*(i%2)+age*2)
			var last := link+Vector3.RIGHT*14
			for j in range(1,9):
				var a := TAU*j/8.0
				var pt := link+Vector3.RIGHT*14*cos(a)+axis*8*sin(a)
				back.line(last,pt,6,6,steel,steel)
				back.line(last,pt,2,2,bright,bright)
				last = pt
	back.glow(foot,179,Color(AZURE,0.91*fade),0.48)
	for i in 18:
		var a := TAU*i/18.0
		var b := TAU*(i+1)/18.0
		var p := foot+_floor(a)*radius
		var q := foot+_floor(b)*radius
		var mid := _floor((a+b)*0.5)
		var layer := front if mid.z>0 else back
		var top := DOWN*(13+13*close)
		var tip := foot+mid*(radius+28-55*close)-DOWN*close*(67-17*mid.z)
		layer.quad(p,q,q-top,p-top,steel,steel,bright,Color("#859abd",fade))
		layer.line(p,q,4,4,steel,steel)
		layer.line(p-top,q-top,4,4,bright,bright)
		layer.shard(p-top,tip,13*fade,frost,a)
		layer.line(p-top,tip,3*fade,0,bright,bright)
		layer.star(p-top*0.55,5*fade,bright)
		layer.glow(tip,22,Color(ICE,0.56*fade))

static func render(back: Batch, front: Batch, id: int, source: Vector2, targets: Array[Vector2], age: float) -> void:
	if targets.is_empty() or age<0 or age>=1.65: return
	var origin := _point(source)
	var hit := _point(targets[0])
	var color: Color
	match id:
		8:
			_smite(back,front,hit,age)
			color = GOLD
		10:
			_swift(back,front,hit,age)
			color = LILAC
		16:
			_storm(back,front,hit,age)
			color = RED
		22:
			_lash(back,front,origin,hit,age)
			color = LEAF
		26:
			_meteor(back,front,hit,age)
			color = AMBER
		32:
			_glacier(back,front,origin,hit,age)
			color = ICE
		34:
			_sigil(back,front,hit,age)
			color = ICE
		35:
			_hex(back,front,hit,age)
			color = LILAC
		39:
			_snare(back,front,hit,age)
			color = ICE
		_:
			return
	for i in targets.size():
		_sparks(back,front,_point(targets[i]),age,color,i==0)

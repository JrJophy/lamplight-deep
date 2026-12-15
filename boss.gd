extends RefCounted
# Arena boss fight: run around an open field, your gun fires itself. A wave of goons comes first,
# then the boss. Goons drop gems; every few gems you pick a reward card.
# Every job has its own boss: the fisher's shark, and on land the dove king, the eagle and the wolf.

const NEED := 140     # boss health
const LEVEL := 6      # gems per reward
const CAP := 24       # most goons at once: phones run this too
const WAVE := 20.0    # seconds of goons before the boss drops in
const AREA := Rect2(0, 0, 480, 270)
const VIEW := Vector2(320, 180)
const INK := Color("1a1422")
const KINDS := {
	"shark": {"name": "A HUGE SHARK", "bar": "ROPE", "health": "AIR", "slow": "LAMP", "fast": "HAUL", "rest": "BREATHE", "quit": "FLEE -5", "goons": ["puffer", "jelly"]},
	"dove": {"name": "THE DOVE KING", "bar": "NET", "health": "GRIT", "slow": "SCARECROW", "fast": "CAST", "rest": "REST", "quit": "GIVE UP", "goons": ["seedling", "chick"]},
	"eagle": {"name": "A GIANT EAGLE", "bar": "LASSO", "health": "GRIT", "slow": "WHISTLE", "fast": "LASSO", "rest": "REST", "quit": "GIVE UP", "goons": ["haypuff", "chick"]},
	"wolf": {"name": "THE GREAT WOLF", "bar": "TRAP", "health": "GRIT", "slow": "TORCH", "fast": "SNARE", "rest": "REST", "quit": "GIVE UP", "goons": ["shroom", "seedling"]}}
const GRIT := 60.0
# ground, patch, path, edge
const FIELDS := {"shark": ["1d5a6e", "237084", "3a7a7c", "c86a78"], "dove": ["8cc860", "a0d870", "e8d8a0", "4a8c44"], "eagle": ["c8b058", "d8c468", "ecdcae", "8a7030"], "wolf": ["3c6a50", "478060", "7a7c68", "1e3c34"]}

var host
var kind := "shark"
var words: Dictionary
var grit := GRIT
var phase := "fight"   # fight, you (picking a reward), won
var p := Vector2(240, 180)
var cam := Vector2(80, 80)
var goons: Array = []     # {p, hp, k, wait, flash}; wait > 0 is the "!" warning before it appears
var bullets: Array = []
var orbs: Array = []      # the boss's red shots
var gems: Array = []
var parts: Array = []
var nums: Array = []      # damage numbers
var boss := Vector2(240, 60)
var dash := Vector2.ZERO
var rope := 0             # damage done to the boss
var xp := 0
var t := 0.0
var elapsed := 0.0
var turn := 0.0
var spawn := 0.5
var fire := 0.0
var extra := 0
var power := 0
var drag := 1.0
var safe := 0.0
var shake := 0.0
var hurt := 0.0
var flash := 0.0
var face := 1.0
var paused := false

func _init(h, k := "shark") -> void:
	host = h
	kind = k
	words = KINDS[k]

func health() -> float: return host.air if kind == "shark" else grit
func max_health() -> float: return host.max_air() if kind == "shark" else GRIT
func arrived() -> bool: return elapsed >= WAVE

func heal(n: float) -> void:
	if kind == "shark": host.air = minf(host.max_air(), host.air + n)
	else: grit = minf(GRIT, grit + n)

func choose(action: String) -> void:
	if phase != "you": return
	match action:
		"lamp": drag *= 0.8
		"haul": extra += 1
		"power": power += 1
		"breathe": heal(15)
	safe = 1.0
	phase = "fight"

func damage(n: int) -> void:
	if safe > 0: return
	safe = 0.8
	if kind == "shark": host.air -= n
	else: grit -= n
	hurt = 0.4
	shake = 4.0
	host.play("hurt")
	host.rumble(0.6, 1.0, 0.3)
	burst(p, 14, Color("ff8080"))

func burst(at: Vector2, n: int, col := Color("fff2c0")) -> void:
	for i in n: parts.append({"p": at, "v": Vector2(randf_range(-50, 50), randf_range(-60, 30)), "life": randf_range(0.3, 0.8), "c": col})

func hit(dmg: int) -> void:
	rope = mini(NEED, rope + dmg)
	if flash < -0.25: flash = 0.06

# 0 roaming, 1 warning, 2 charging
func lunge_stage() -> int:
	if phase != "fight" or not arrived() or turn < 3.0: return 0
	return 1 if turn < 3.9 else (2 if turn < 4.5 else 0)

func drop(at: Vector2) -> void:
	gems.append({"p": at.clamp(AREA.position, AREA.end), "life": 10.0})

# mostly off to the sides, sometimes close, always warned first
func add_goon() -> void:
	var at := p
	for i in 10:
		at = Vector2(randf_range(16, AREA.end.x - 16), randf_range(24, AREA.end.y - 12))
		if at.distance_to(p) > 90: break
	goons.append({"p": at, "hp": 1 + int(elapsed / 30), "k": words.goons[randi() % 2], "wait": 0.8, "flash": 0.0})

func step(dt: float) -> void:
	if paused: return
	t += dt
	shake = maxf(0.0, shake - dt * 14)
	hurt -= dt
	flash -= dt
	for b in parts + nums:
		b.life -= dt
		b.p += b.v * dt
	parts = parts.filter(func(b): return b.life > 0)
	nums = nums.filter(func(b): return b.life > 0)
	if phase == "won":
		turn += dt
		if turn > 1.8: host.boss_won()
		return
	if phase != "fight": return
	safe -= dt
	var dir: Vector2 = host.input_dir()
	if host.last_input == "mouse" and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		var to: Vector2 = host.get_local_mouse_position() + cam - p
		if to.length() > 3: dir = to.normalized()
	p = (p + dir * 85 * dt).clamp(Vector2(10, 24), AREA.end - Vector2(10, 8))
	if absf(dir.x) > 0.2: face = signf(dir.x)
	cam = (p - VIEW / 2).clamp(Vector2.ZERO, AREA.end - VIEW)
	var was := arrived()
	elapsed += dt
	if arrived():
		if not was:
			boss = Vector2(p.x, p.y - 110 if p.y > 130 else p.y + 110)
			shake = 6.0
			host.play("bad")
		boss_step(dt)
	spawn -= dt
	if spawn <= 0:
		spawn = 2.8 if arrived() else maxf(1.1, 1.8 - elapsed * 0.035)
		for i in 2:
			if goons.size() < CAP: add_goon()
	var pace: float = (28.0 + 2.0 * mini(host.save.level, 8)) * drag
	for g in goons:
		g.wait -= dt
		g.flash -= dt
		if g.wait > 0: continue
		g.p += (p - g.p).normalized() * pace * dt
		if g.p.distance_to(p) < 11: damage(5)
	for o in orbs:
		o.p += o.v * drag * dt
		if o.p.distance_to(p) < 7:
			o.p = Vector2(-99, -99)
			damage(5)
	orbs = orbs.filter(func(o): return AREA.grow(10).has_point(o.p))
	shoot(dt)
	goons = goons.filter(func(g): return g.hp > 0)
	collect(dt)
	if rope >= NEED:
		phase = "won"
		turn = 0.0
		goons.clear()
		orbs.clear()
		bullets.clear()
		gems.clear()
		shake = 6.0
		burst(boss, 40)
		host.play("win")
	elif health() <= 0:
		host.boss_lost()

# chases you, then every few seconds: warning, charge, ring of shots
func boss_step(dt: float) -> void:
	turn += dt
	var stage := lunge_stage()
	if stage == 0: boss = boss.move_toward(p, 22 * drag * dt)
	elif stage == 1: dash = (p - boss).normalized()
	else: boss = (boss + dash * 190 * drag * dt).clamp(Vector2(30, 40), AREA.end - Vector2(30, 20))
	if boss.distance_to(p) < 24: damage(8)
	if turn >= 5.4:
		turn = 0.0
		for i in 10: orbs.append({"p": boss, "v": Vector2.from_angle(i * TAU / 10 + t) * 55})
		host.play("bad")

# your own gun from the shops, firing by itself at whatever is closest
func shoot(dt: float) -> void:
	var g: Array = host.GUNS[host.save.gun]
	fire -= dt
	if fire <= 0:
		var best := Vector2.INF
		for e in goons:
			if e.wait <= 0 and e.p.distance_to(p) < minf(best.distance_to(p), 130): best = e.p
		if arrived() and boss.distance_to(p) - 24 < minf(best.distance_to(p), 150): best = boss
		if best != Vector2.INF:
			fire = 0.5 / (g[2] * (1.0 + host.save.rate * 0.12))
			var a: float = (best - p).angle()
			var n: int = g[5] + extra
			for i in n: bullets.append({"p": p, "v": Vector2.from_angle(a + (i - (n - 1) / 2.0) * 0.18) * 210, "life": 0.8, "dmg": g[3] + power + host.save.dmg * (1 if host.save.gun < 3 else 2)})
			host.play("shoot")
	for b in bullets:
		b.p += b.v * dt
		b.life -= dt
		for e in goons:
			if b.life > 0 and e.wait <= 0 and e.hp > 0 and e.p.distance_to(b.p) < 10:
				e.hp -= b.dmg
				e.flash = 0.1
				b.life = 0
				nums.append({"p": e.p + Vector2(0, -10), "v": Vector2(0, -20), "life": 0.6, "n": b.dmg})
				if e.hp <= 0:
					drop(e.p)
					burst(e.p, 8)
					host.play("hit")
		if b.life > 0 and arrived() and b.p.distance_to(boss) < 24:
			b.life = 0
			hit(b.dmg)
			nums.append({"p": b.p + Vector2(0, -8), "v": Vector2(0, -20), "life": 0.6, "n": b.dmg})
	bullets = bullets.filter(func(b): return b.life > 0)

func collect(dt: float) -> void:
	for gem in gems:
		gem.life -= dt
		if gem.p.distance_to(p) < 45: gem.p = gem.p.move_toward(p, 140 * dt)
		if gem.p.distance_to(p) < 8:
			gem.life = 0.0
			xp += 1
			host.play("coin")
			if xp % LEVEL == 0: phase = "you"
	gems = gems.filter(func(gem): return gem.life > 0)

# ---------- art: draw_world is the field and everyone on it, draw_top the effects ----------
func quake() -> Vector2:
	return Vector2(sin(t * 80), cos(t * 67) * 0.6).round() * shake

static func oval(c: CanvasItem, at: Vector2, rx: float, ry: float, col: Color, line := true) -> void:
	var v := PackedVector2Array()
	for i in 16: v.append(at + Vector2(cos(i * TAU / 16) * rx, sin(i * TAU / 16) * ry))
	c.draw_colored_polygon(v, col)
	if line:
		v.append(v[0])
		c.draw_polyline(v, INK, 1.0)

static func poly(c: CanvasItem, pts: Array, col: Color, line := true) -> void:
	var v := PackedVector2Array(pts)
	c.draw_colored_polygon(v, col)
	if line:
		v.append(v[0])
		c.draw_polyline(v, INK, 1.0)

# big glossy eyes; an angry one gets a slanted brow
static func eyes(c: CanvasItem, at: Vector2, gap: float, r: float, angry := false) -> void:
	for side in [-1.0, 1.0]:
		var e := at + Vector2(side * gap, 0)
		oval(c, e, r, r * 1.25, INK, false)
		c.draw_rect(Rect2(e + Vector2(-r * 0.6, -r * 0.8), Vector2(maxf(1, r * 0.6), maxf(1, r * 0.6))), Color.WHITE)
		if angry: c.draw_line(e + Vector2(side * r * 1.6, -r * 2.2), e + Vector2(-side * r, -r * 1.2), INK, 1.5)

# a little round monster, feet at about at.y + r. Also used for the sea creatures on a dive.
static func critter(c: CanvasItem, k: String, at: Vector2, r: float, t: float, hit_flash := false) -> void:
	var bob := sin(t * 7 + at.x * 0.1)
	var rx := r * (1.0 + bob * 0.07)
	var ry := r * (0.9 - bob * 0.07)
	var col := Color({"puffer": "f0b848", "jelly": "d888e0", "seedling": "f4a880", "chick": "68c8b0", "haypuff": "e8c850", "shroom": "e86868", "finling": "f07070", "eelet": "90c850", "lantern": "7878c8", "sharkling": "6a90b8"}[k])
	if hit_flash: col = Color.WHITE
	var dark := col.darkened(0.3)
	oval(c, at + Vector2(0, r), r * 0.9, r * 0.28, Color(0, 0, 0, 0.25), false)
	match k:
		"puffer", "finling":
			for i in 8:
				var d := Vector2.from_angle(i * TAU / 8 + 0.2)
				poly(c, [at + d.rotated(-0.3) * r * 0.9, at + d * r * 1.45, at + d.rotated(0.3) * r * 0.9], dark)
		"jelly":
			for i in 4: c.draw_line(at + Vector2(-r * 0.7 + i * r * 0.47, 0), at + Vector2(-r * 0.7 + i * r * 0.47 + sin(t * 6 + i) * 2, r * 1.3), dark, 2.0)
		"seedling", "shroom":
			if k == "seedling":
				for side in [-1.0, 1.0]: poly(c, [at + Vector2(0, -ry), at + Vector2(side * r * 0.9, -ry - r * 0.8 + bob), at + Vector2(side * r * 0.35, -ry - r * 0.1)], Color("68a848"))
		"chick":
			for side in [-1.0, 1.0]: poly(c, [at + Vector2(side * rx * 0.8, -1), at + Vector2(side * r * 1.5, -r * 0.5 - bob * r * 0.5), at + Vector2(side * rx * 0.8, r * 0.4)], dark)
		"haypuff":
			for i in 9: c.draw_line(at, at + Vector2.from_angle(i * TAU / 9 + 0.1) * r * 1.4, Color("a8842c"), 1.0)
		"eelet":
			for i in 3: oval(c, at + Vector2(rx * 0.7 + i * r * 0.55, sin(t * 8 + i) * 2), r * (0.6 - i * 0.12), r * (0.55 - i * 0.12), col)
		"sharkling":
			poly(c, [at + Vector2(-r * 0.3, -ry), at + Vector2(r * 0.4, -ry - r * 0.8), at + Vector2(r * 0.55, -ry * 0.7)], dark)
			poly(c, [at + Vector2(rx * 0.8, 0), at + Vector2(r * 1.7, -r * 0.7), at + Vector2(r * 1.4, 0), at + Vector2(r * 1.7, r * 0.6)], dark)
	oval(c, at, rx, ry, col)
	oval(c, at + Vector2(0, ry * 0.4), rx * 0.65, ry * 0.45, col.lightened(0.45), false)
	oval(c, at + Vector2(-rx * 0.45, -ry * 0.5), rx * 0.2, ry * 0.15, Color(1, 1, 1, 0.6), false)
	if k == "shroom":
		poly(c, [at + Vector2(-r * 1.35, -ry * 0.35), at + Vector2(-r * 0.7, -ry * 1.3), at + Vector2(0, -ry * 1.6), at + Vector2(r * 0.7, -ry * 1.3), at + Vector2(r * 1.35, -ry * 0.35)], Color("fff0e0") if hit_flash else Color("c03c48"))
		for dot in [Vector2(-0.5, -0.8), Vector2(0.35, -1.15), Vector2(0.75, -0.65)]: oval(c, at + dot * r, r * 0.16, r * 0.14, Color("fff0e0"), false)
	if k == "lantern":
		c.draw_line(at + Vector2(0, -ry), at + Vector2(-r, -ry - r * 0.8), INK, 1.0)
		oval(c, at + Vector2(-r, -ry - r * 0.8), r * 0.3, r * 0.3, Color("fff6a8"))
	eyes(c, at + Vector2(0, -ry * 0.1), rx * 0.38, maxf(1.2, r * 0.17), k in ["sharkling", "lantern"])
	if k in ["chick", "haypuff"]: poly(c, [at + Vector2(-2, ry * 0.15), at + Vector2(2, ry * 0.15), at + Vector2(0, ry * 0.55)], Color("f09030"))
	elif k in ["sharkling", "lantern", "finling"]:
		for i in 3: poly(c, [at + Vector2(-r * 0.4 + i * r * 0.3, ry * 0.3), at + Vector2(-r * 0.2 + i * r * 0.3, ry * 0.3), at + Vector2(-r * 0.3 + i * r * 0.3, ry * 0.6)], Color.WHITE, false)

# the boss, centred on at and facing the hero
func monster(c: CanvasItem, at: Vector2) -> void:
	var angry := lunge_stage() > 0
	var bob := sin(t * 4) * 1.5
	var at2 := at + Vector2(0, bob)
	var col := Color({"shark": "5a88b8", "dove": "eef0fa", "eagle": "8a5830", "wolf": "6a7496"}[kind])
	if flash > 0: col = col.lightened(0.45)
	var dark := col.darkened(0.3)
	var belly := col.lightened(0.5) if kind != "eagle" else Color("f4ead8")
	oval(c, at + Vector2(0, 26), 28, 7, Color(0, 0, 0, 0.3), false)
	var flap := sin(t * 7) * 9
	for side in [-1.0, 1.0]:
		var m := func(x: float, y: float) -> Vector2: return at2 + Vector2(x * side, y)
		match kind:
			"shark":
				poly(c, [m.call(18, -2), m.call(40, 14 + flap * 0.4), m.call(20, 16)], dark)
			"dove", "eagle":
				poly(c, [m.call(16, -8), m.call(34, -24 - flap), m.call(50, -18 - flap), m.call(44, -8 - flap * 0.5), m.call(48, 0 - flap * 0.3), m.call(36, 2), m.call(38, 10), m.call(18, 12)], dark)
				poly(c, [m.call(6, 20), m.call(6, 27), m.call(1, 29), m.call(15, 29), m.call(10, 26), m.call(11, 20)], Color("f0a830"))
			"wolf":
				poly(c, [m.call(8, -18), m.call(21, -38), m.call(25, -12)], dark)
				poly(c, [m.call(12, -20), m.call(20, -32), m.call(21, -17)], Color("e898a0"), false)
				oval(c, m.call(15, 22), 8, 7, dark)
				for i in 3: c.draw_line(m.call(11 + i * 4, 26), m.call(11 + i * 4, 29), INK, 1.0)
	if kind == "shark":
		poly(c, [at2 + Vector2(-8, -20), at2 + Vector2(2, -40), at2 + Vector2(14, -18)], dark)
		poly(c, [at2 + Vector2(-face * 20, 8), at2 + Vector2(-face * 42, -8 + flap * 0.5), at2 + Vector2(-face * 36, 10), at2 + Vector2(-face * 42, 24 + flap * 0.5)], dark)
	oval(c, at2, 26, 24, col)
	oval(c, at2 + Vector2(0, 9), 19, 14, belly, false)
	oval(c, at2 + Vector2(-13, -13), 6, 4, Color(1, 1, 1, 0.5), false)
	eyes(c, at2 + Vector2(0, -6), 10, 4, true)
	if angry:
		for side in [-1.0, 1.0]: c.draw_rect(Rect2(at2 + Vector2(side * 10 - 1, -7), Vector2(3, 3)), Color("ff4030"))
	var gape := 9.0 if angry else 4.0
	match kind:
		"shark":
			poly(c, [at2 + Vector2(-15, 5), at2 + Vector2(15, 5), at2 + Vector2(9, 7 + gape), at2 + Vector2(-9, 7 + gape)], Color("7a1c30"))
			for i in 6: poly(c, [at2 + Vector2(-13 + i * 4.5, 5), at2 + Vector2(-9 + i * 4.5, 5), at2 + Vector2(-11 + i * 4.5, 10)], Color.WHITE, false)
		"wolf":
			oval(c, at2 + Vector2(0, 7), 11, 8, belly)
			oval(c, at2 + Vector2(0, 3), 4, 3, INK, false)
			poly(c, [at2 + Vector2(-7, 10), at2 + Vector2(7, 10), at2 + Vector2(0, 10 + gape)], Color("7a1c30"))
			for side in [-1.0, 1.0]: poly(c, [at2 + Vector2(side * 6, 10), at2 + Vector2(side * 3, 10), at2 + Vector2(side * 4.5, 15)], Color.WHITE, false)
		_:
			var beak := Color("f0b830")
			poly(c, [at2 + Vector2(-7, 2), at2 + Vector2(7, 2), at2 + Vector2(2, 9), at2 + Vector2(0, 12), at2 + Vector2(-2, 9)], beak)
			poly(c, [at2 + Vector2(-4, 10 + gape * 0.3), at2 + Vector2(4, 10 + gape * 0.3), at2 + Vector2(0, 12 + gape)], beak.darkened(0.25))
			if kind == "dove":   # the crown
				poly(c, [at2 + Vector2(-12, -21), at2 + Vector2(-14, -35), at2 + Vector2(-6, -28), at2 + Vector2(0, -38), at2 + Vector2(6, -28), at2 + Vector2(14, -35), at2 + Vector2(12, -21)], Color("ffd45e"))
				oval(c, at2 + Vector2(0, -25), 2.5, 2.5, Color("e04860"))
			else:
				for i in 3: poly(c, [at2 + Vector2(-8 + i * 6, -22), at2 + Vector2(-3 + i * 7, -36 + i * 2), at2 + Vector2(-1 + i * 6, -23)], Color("f4ead8"))
	for k in rope * 4 / NEED:   # ties that show how close you are
		for x in range(-22, 23, 3): c.draw_rect(Rect2(at2 + Vector2(x, 13 + k * 3 - x * x / 80.0), Vector2(2, 2)), Color("e8c275"))

func scenery(c: CanvasItem) -> void:
	var f: Array = FIELDS[kind]
	c.draw_rect(AREA.grow(10), Color(f[0]))
	for i in 26: oval(c, Vector2(i * 97 % 470, i * 61 % 260), 14 + i % 4 * 7, 8 + i % 3 * 4, Color(f[1]), false)
	var road := PackedVector2Array()
	for i in 13: road.append(Vector2(i * 40, 135 + sin(i * 0.8) * 60))
	c.draw_polyline(road, Color(f[2]), 26.0)
	for i in 40:
		var at := Vector2(i * 131 % 470 + 5, i * 89 % 255 + 8)
		if kind == "shark": c.draw_arc(at + Vector2(0, -fmod(t * 8 + i * 9, 20)), 1.5, 0, TAU, 8, Color(1, 1, 1, 0.35), 1.0)
		else:
			for d in [-2.0, 0.0, 2.0]: c.draw_line(at, at + Vector2(d, -4), Color(f[3]), 1.0)
	for i in 17:   # the border: coral under water, posts and bushes on land
		for at in [Vector2(i * 30, 6), Vector2(i * 30, 268), Vector2(3, i * 17), Vector2(477, i * 17)]:
			oval(c, at, 9, 7, Color(f[3]))
			oval(c, at + Vector2(-2, -3), 4, 3, Color(f[3]).lightened(0.25), false)

func draw_world(c: CanvasItem) -> void:
	c.draw_set_transform(quake() - cam)
	scenery(c)
	for g in goons:
		if g.wait > 0:   # warning mark
			if int(t * 10) % 2 == 0:
				oval(c, g.p + Vector2(0, 6), 9, 4, Color(1, 0.3, 0.3, 0.45), false)
				c.draw_rect(Rect2(g.p + Vector2(-1.5, -11), Vector2(3, 9)), Color("ff4038"))
				c.draw_rect(Rect2(g.p + Vector2(-1.5, 0), Vector2(3, 3)), Color("ff4038"))
		else: critter(c, g.k, g.p, 8.0, t, g.flash > 0)
	if lunge_stage() == 1 and int(t * 10) % 2 == 0: c.draw_line(boss, boss + (p - boss).normalized() * 130, Color(1, 0.25, 0.2, 0.4), 30.0)
	if arrived(): monster(c, boss)
	var moving: bool = host.input_dir().length() > 0.2
	var tx: Texture2D = host.tex["diver%d" % (int(t * 5) % 2)] if kind == "shark" else host.mc.get("walkside%d" % (int(t * 10) % 6) if moving else "idleside0", host.tex.diver0)
	oval(c, p + Vector2(0, tx.get_height() / 2.0), 8, 3, Color(0, 0, 0, 0.3), false)
	if not (safe > 0 and int(t * 14) % 2 == 0):
		c.draw_set_transform(quake() - cam + p, 0, Vector2(face, 1))
		c.draw_texture(tx, -tx.get_size() / 2, Color(1, 0.45, 0.45) if hurt > 0 else Color.WHITE)
	c.draw_set_transform(Vector2.ZERO)

func draw_top(c: CanvasItem) -> void:
	var off := quake() - cam
	for gem in gems:
		var at: Vector2 = gem.p + off
		oval(c, at, 5, 5, Color(0.8, 0.5, 1.0, 0.3), false)
		poly(c, [at + Vector2(0, -4), at + Vector2(3, 0), at + Vector2(0, 4), at + Vector2(-3, 0)], Color("c070f0"))
	for o in orbs:
		oval(c, o.p + off, 3.5, 3.5, Color("ff3848"))
		oval(c, o.p + off, 1.5, 1.5, Color.WHITE, false)
	for b in bullets:
		c.draw_line(b.p + off, b.p + off - b.v.normalized() * 7, Color("ff9830"), 3.0)
		oval(c, b.p + off, 2.5, 2.5, Color("fff0a0"), false)
	for b in parts: c.draw_rect(Rect2((b.p + off).round(), Vector2(2, 2)), b.c)
	for n in nums: host.text(str(n.n), n.p.x + off.x, n.p.y + off.y, Color.WHITE, 1, true)
	c.draw_rect(Rect2(10, 152, 300, 3), Color(0, 0, 0, 0.4))
	c.draw_rect(Rect2(10, 152, 300.0 * (xp % LEVEL) / LEVEL, 3), Color("c070f0"))   # to the next reward
	oval(c, Vector2(160, 10), 11, 9, Color("6a4428"))
	if arrived(): host.text("!", 160, 8, Color("ff6050"), 1, true)
	else: host.text(str(ceili(WAVE - elapsed)), 160, 8, Color.WHITE, 1, true)
	if phase == "won":
		c.draw_rect(Rect2(90, 62, 140, 30), Color("a03038"))
		host.text("CLEAR!", 160, 70, Color("ffe060"), 3, true)

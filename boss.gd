extends RefCounted
# Arena boss fight: run around an open field, your weapon attacks by itself (gun against the flyers,
# sword against the wolf, spear against the shark). A wave of goons comes first,
# then the boss. Goons drop gems; every few gems you pick a reward card.
# Every job has its own boss: the fisher's shark, and on land the mole, the eagle and the wolf.

const NEED := 140     # boss health, the base
const NEEDS := {"shark": 380, "mole": 350, "eagle": 220, "wolf": 350}   # tuned so a still, passive hero needs ~30-40 s
const LEVEL := 6      # gems per reward
const CAP := 24       # most goons at once: phones run this too
const WAVE := 20.0    # seconds of goons before the boss drops in
const AREA := Rect2(0, 0, 480, 270)
const VIEW := Vector2(320, 180)
const INK := Color("1a1422")
const KINDS := {
	"shark": {"name": "A HUGE SHARK", "bar": "ROPE", "health": "AIR", "slow": "LAMP", "fast": "HAUL", "rest": "BREATHE", "quit": "FLEE -5", "goons": ["puffer", "jelly"]},
	"mole": {"name": "A GIANT MOLE", "bar": "NET", "health": "GRIT", "slow": "SCARECROW", "fast": "CAST", "rest": "REST", "quit": "GIVE UP", "goons": ["seedling", "chick"]},
	"eagle": {"name": "A GIANT EAGLE", "bar": "LASSO", "health": "GRIT", "slow": "WHISTLE", "fast": "LASSO", "rest": "REST", "quit": "GIVE UP", "goons": ["haypuff", "chick"]},
	"wolf": {"name": "THE GREAT WOLF", "bar": "TRAP", "health": "GRIT", "slow": "TORCH", "fast": "SNARE", "rest": "REST", "quit": "GIVE UP", "goons": ["shroom", "seedling"]}}
const GRIT := 60.0
# ground, patch, path, edge
const FIELDS := {"shark": ["1d5a6e", "237084", "3a7a7c", "c86a78"], "mole": ["8cc860", "a0d870", "e8d8a0", "4a8c44"], "eagle": ["c8b058", "d8c468", "ecdcae", "8a7030"], "wolf": ["3c6a50", "478060", "7a7c68", "1e3c34"]}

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
var need := NEED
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
var swing := 0.0          # sword or spear stroke still showing
var aim := Vector2.RIGHT
var art: Texture2D = load("res://assets/bosses.png")   # held here: freed after drawing it shows white

# eagle: a side view where height is free, from the ground to the high sky. One attack at a time,
# never the same twice in a row: a gust that pushes you, a swooping dive, a wave of birds with a moving gap.
var atk := ""
var atk_t := 0.0
var last_atk := ""
var band := 0.0      # height of the gust's middle
var from_ := Vector2.ZERO
var aimp := Vector2.ZERO
var spent := false   # the dive has already hit or missed
var colt := 0.0
# mole: a side-scrolling run. You stay put, jump with up and duck with down; rocks and birds come to you.
const GP := 203.0      # the hero's height on the ground
var vy := 0.0
var ducking := false
# shark: swim anywhere and dash (accept key; you cannot be hurt while dashing)
var rings: Array = []    # the roar's expanding rings, each with a gap
var stun := 0.0          # after a tail whip the shark is dazed and your hits count double
var swim_t := 0.0
var swim_cd := 0.0
var swim_dir := Vector2.RIGHT
# wolf: press accept just before a lunge lands to parry it (the wolf is stunned); a dark forest, a campfire
const FIRE := Vector2(240, 135)
var parry_t := 0.0
var parry_cd := 0.0

func _init(h, k := "shark") -> void:
	host = h
	kind = k
	words = KINDS[k]
	need = NEEDS.get(k, NEED)

func health() -> float: return host.air if kind == "shark" else grit
func max_health() -> float: return host.max_air() if kind == "shark" else GRIT
func arrived() -> bool: return elapsed >= WAVE
func flies() -> bool: return kind == "eagle"
func runner() -> bool: return kind == "mole"
func weapon() -> String: return "gun" if flies() or runner() else ("spear" if kind == "shark" else "sword")
# melee: how far past the hero it reaches, and half the angle it covers. Each "+reach" card adds 6.
func reach() -> float: return (55.0 if weapon() == "spear" else 32.0) + extra * 6
func arc() -> float: return 0.4 if weapon() == "spear" else 1.3

func heal(n: float) -> void:
	if kind == "shark": host.air = maxf(host.air, minf(host.max_air(), host.air + n))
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
	rope = mini(need, rope + dmg * (2 if stun > 0 else 1))
	if flash < -0.25: flash = 0.06

# 0 roaming, 1 warning, 2 charging
func lunge_stage() -> int:
	if phase != "fight" or not arrived() or turn < 3.0: return 0
	return 1 if turn < 3.9 else (2 if turn < 4.5 else 0)

func drop(at: Vector2) -> void:
	gems.append({"p": at.clamp(AREA.position, AREA.end), "life": 10.0})

# mostly off to the sides, sometimes close, always warned first
func add_goon() -> void:
	if runner():   # they crawl in along the ground from the right
		goons.append({"p": Vector2(335, GP + 4), "hp": 1 + int(elapsed / 30), "k": words.goons[randi() % 2], "wait": 0.0, "flash": 0.0})
		return
	var at := p
	for i in 10:
		at = Vector2(randf_range(16, AREA.end.x - 16), randf_range(24, AREA.end.y - 12))
		if at.distance_to(p) > 90: break
	goons.append({"p": at, "hp": 1 + int(elapsed / 30), "k": words.goons[randi() % 2], "wait": 0.8, "flash": 0.0})

func run_move(dir: Vector2, dt: float) -> void:
	var grounded := p.y >= GP
	if grounded and (dir.y < -0.4 or Input.is_action_pressed("ui_accept")):
		vy = -335.0
		host.play("shoot")
	ducking = grounded and dir.y > 0.4
	vy += 900.0 * dt
	p = Vector2(60, minf(GP, p.y + vy * dt))
	if p.y >= GP: vy = 0.0
	face = 1.0
	cam = Vector2(0, 90)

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
	if runner():
		run_move(dir, dt)
	else:
		var go := dir * 85
		if kind == "shark":
			swim_cd -= dt
			if swim_t <= 0 and swim_cd <= 0 and Input.is_action_just_pressed("ui_accept"):
				swim_t = 0.25
				swim_cd = 1.0
				swim_dir = dir.normalized() if dir.length() > 0.2 else Vector2(face, 0)
			if swim_t > 0:
				swim_t -= dt
				safe = maxf(safe, 0.05)
				go = swim_dir * 260
		if kind == "wolf":
			parry_cd -= dt
			parry_t -= dt
			if parry_cd <= 0 and Input.is_action_just_pressed("ui_accept"):
				parry_t = 0.3
				parry_cd = 0.7
		p = (p + go * dt).clamp(Vector2(10, 24), AREA.end - Vector2(10, 8))
		if absf(dir.x) > 0.2: face = signf(dir.x)
		cam = (p - VIEW / 2).clamp(Vector2.ZERO, AREA.end - VIEW)
	var was := arrived()
	elapsed += dt
	if arrived():
		if not was:
			boss = Vector2(270, 190) if runner() else Vector2(p.x, p.y - 110 if p.y > 130 else p.y + 110)
			shake = 6.0
			host.play("bad")
		boss_step(dt)
	spawn -= dt
	if spawn <= 0:
		spawn = 2.8 if arrived() else maxf(1.1, 1.8 - elapsed * 0.035)
		for i in (1 if runner() else 2):
			if goons.size() < CAP: add_goon()
	var pace: float = (28.0 + 2.0 * mini(host.save.level, 8)) * drag
	for g in goons:
		g.wait -= dt
		g.flash -= dt
		if g.wait > 0: continue
		if runner(): g.p.x -= (pace + 25) * dt
		else: g.p += (p - g.p).normalized() * pace * dt
		if g.p.distance_to(p) < 11: damage(5)
	for o in orbs:
		o.p += o.v * drag * dt
		if runner():
			var top := p.y - (2.0 if ducking else 16.0)
			if absf(o.p.x - p.x) < 9 and o.p.y > top - 5 and o.p.y < p.y + 19:
				o.p = Vector2(-99, -99)
				damage(5)
		elif o.p.distance_to(p) < 7:
			o.p = Vector2(-99, -99)
			damage(5)
	orbs = orbs.filter(func(o): return AREA.grow(10).has_point(o.p))
	if weapon() == "gun": shoot(dt)
	else: strike(dt)
	goons = goons.filter(func(g): return g.hp > 0)
	collect(dt)
	if rope >= need:
		phase = "won"
		turn = 0.0
		goons.clear()
		orbs.clear()
		rings.clear()
		bullets.clear()
		gems.clear()
		shake = 6.0
		burst(boss, 40)
		host.play("win")
	elif health() <= 0:
		host.boss_lost()

# chases you, then every few seconds: warning, charge, ring of shots
func boss_step(dt: float) -> void:
	if kind == "eagle": return eagle_step(dt)
	if runner(): return mole_step(dt)
	if kind == "shark": return shark_step(dt)
	if kind == "wolf": return wolf_step(dt)
	turn += dt
	var stage := lunge_stage()
	if stage != 2: boss = boss.move_toward(p, 22 * drag * dt)
	if stage == 1: dash = (p - boss).normalized()
	elif stage == 2: boss = (boss + dash * 190 * drag * dt).clamp(Vector2(30, 40), AREA.end - Vector2(30, 20))
	if boss.distance_to(p) < 24: damage(8)
	if turn >= 5.4:
		turn = 0.0
		if flies():   # from the air: a fan of shots dropped straight at you
			var from := boss + Vector2(0, -10)
			for i in 5: orbs.append({"p": from, "v": Vector2.from_angle((p - from).angle() + (i - 2) * 0.3) * 75})
		else:
			for i in 10: orbs.append({"p": boss, "v": Vector2.from_angle(i * TAU / 10 + t) * 55})
		host.play("bad")

func atk_end() -> void:
	atk = ""
	atk_t = 0.0

func pick_atk(pool: Array) -> void:
	pool.erase(last_atk)
	atk = pool[randi() % pool.size()]
	last_atk = atk
	atk_t = 0.0
	spent = false
	aimp = p
	from_ = boss
	host.play("bad")

func under() -> bool: return atk == "burrow" and atk_t > 0.4 and atk_t < 2.3

func rock() -> void: orbs.append({"p": Vector2(boss.x - 24, GP + 4), "v": Vector2(-170, 0), "rock": true})
func low_bird() -> void: orbs.append({"p": Vector2(335, GP - 14), "v": Vector2(-160, 0), "bird": true})
func dive_bird() -> void: orbs.append({"p": Vector2(335, GP - 100), "v": Vector2(-150, 47), "bird": true})

# three attacks that each ask for something different: rocks (jump), a burrow ambush (jump on cue),
# a flock (jump the rocks, duck or jump the birds)
func mole_step(dt: float) -> void:
	atk_t += dt
	colt -= dt
	if atk == "":
		boss = Vector2(270, 190)
		if atk_t > 1.6: pick_atk(["rocks", "burrow", "flock"])
		return
	match atk:
		"rocks":
			if atk_t > 0.8 and atk_t < 6.0 and colt <= 0:
				if randf() < 0.25: low_bird()
				else: rock()
				colt = 0.4 if randf() < 0.25 else randf_range(0.9, 1.4)
			if atk_t > 7.0: atk_end()
		"burrow":   # sinks, a mark shows where it will surface (under you), then it springs up: be in the air
			if atk_t > 1.6 and atk_t < 1.6 + dt: boss.x = p.x
			if atk_t > 1.6 and atk_t < 2.0 and not spent and absf(boss.x - p.x) < 24 and p.y > GP - 12:
				spent = true
				damage(8)
			if atk_t > 2.3: boss.x = 270
			if atk_t > 2.8: atk_end()
		"flock":
			if atk_t > 1.0 and atk_t < 7.0 and colt <= 0:
				colt = 1.0
				if randi() % 2 == 0: dive_bird()
				else: rock()
			if atk_t > 8.0: atk_end()

# roar rings (swim through the gap or dash through), a tail whip (get out of the marked arc, then hit the
# dazed shark), a school charge down a marked lane (dash out of it: it takes half your air)
func shark_step(dt: float) -> void:
	atk_t += dt
	stun -= dt
	for r in rings:
		r.r += 70 * dt
		var d: Vector2 = p - r.c
		if not r.hit and absf(d.length() - r.r) < 5 and absf(angle_difference(d.angle(), r.gap)) > 0.45:
			r.hit = true
			damage(6)
	rings = rings.filter(func(r): return r.r < 300)
	if atk == "":
		boss = boss.move_toward(p, 22 * drag * dt)
		if boss.distance_to(p) < 24: damage(8)
		if atk_t > 2.2:
			pick_atk(["roar", "whip", "school"])
			if atk == "school": from_ = Vector2(-40 if randf() < 0.5 else 520, p.y)
		return
	match atk:
		"roar":
			boss = boss.move_toward(Vector2(240, 120), 40 * dt)
			if atk_t > 0.8 and atk_t < 4.6 and colt <= 0:
				colt = 1.3
				rings.append({"c": boss, "r": 8.0, "gap": randf() * TAU, "hit": false})
				host.play("bad")
			if atk_t > 5.6: atk_end()
		"whip":
			if atk_t < 0.6: dash = (p - boss).normalized()
			if atk_t > 1.2 and atk_t < 1.4 and not spent:
				spent = true
				var to := p - boss
				if to.length() < 90 and absf(dash.angle_to(to)) < 1.0:
					damage(8)
					p = (p + dash * 40).clamp(Vector2(10, 24), AREA.end - Vector2(10, 8))
			if atk_t > 1.6:
				stun = 1.8
				atk_end()
		"school":
			dash = Vector2(1 if from_.x < 0 else -1, 0)
			if atk_t < 1.2: boss = from_
			elif atk_t < 3.4:
				boss.x += dash.x * 300 * dt
				if absf(boss.x - p.x) < 34 and absf(boss.y - p.y) < 24: damage(int(max_health() * 0.5))
			else:
				boss = Vector2(240, 60)
				atk_end()

# a lunge lands: a parry turns it into a stun, otherwise it bites
func wolf_hit(dmg: int) -> void:
	if parry_t > 0:
		stun = 2.0
		parry_t = 0.0
		boss += (boss - p).normalized() * 30
		burst(p, 14, Color("80f0ff"))
		nums.append({"p": p + Vector2(0, -20), "v": Vector2(0, -20), "life": 0.8, "n": "PARRY!"})
		host.play("coin")
		shake = 3.0
	else: damage(dmg)

# prowls around you, then: a pounce (parry it or sidestep), a howl that calls pups (cut them or lure them into
# the fire), or a stalk in the dark with three lunges from different sides, each shown by its glowing eyes
func wolf_step(dt: float) -> void:
	atk_t += dt
	stun -= dt
	for g in goons:   # the campfire burns pups
		if g.p.distance_to(FIRE) < 16 and g.hp > 0:
			g.hp = 0
			drop(g.p)
			burst(g.p, 8, Color("ffa040"))
	if stun > 0: return
	if atk == "":
		boss = boss.move_toward(p + Vector2.from_angle(atk_t * 0.8) * 110, 60 * drag * dt)
		if boss.distance_to(p) < 20: damage(6)
		if atk_t > 1.8:
			pick_atk(["pounce", "howl", "stalk"])
			aimp = Vector2(randf() * TAU, 0)
			colt = -1.0
		return
	match atk:
		"pounce":
			if atk_t < 0.7: dash = (p - boss).normalized()
			elif atk_t > 0.9 and atk_t < 1.4:
				boss += dash * 320 * drag * dt
				if not spent and boss.distance_to(p) < 20:
					spent = true
					wolf_hit(8)
			if atk_t > 1.6:
				if not spent: stun = 1.2   # it missed: a free hit while it recovers
				atk_end()
		"howl":
			if atk_t > 0.8 and not spent:
				spent = true
				for i in 4:
					if goons.size() < CAP: add_goon()
				host.play("bad")
			if atk_t > 6.0: atk_end()
		"stalk":
			var k := int(atk_t / 1.8)
			if k > 2:
				atk_end()
				return
			var ph := fposmod(atk_t, 1.8)
			if k != int(colt):
				colt = k
				spent = false
				boss = (p + Vector2.from_angle(aimp.x + k * 2.2) * 150).clamp(Vector2(30, 40), AREA.end - Vector2(30, 20))
			if ph < 1.0: dash = (p - boss).normalized()
			elif ph < 1.4:
				boss += dash * 380 * drag * dt
				if not spent and boss.distance_to(p) < 20:
					spent = true
					wolf_hit(8)

func eagle_step(dt: float) -> void:
	atk_t += dt
	if atk == "":
		boss = boss.move_toward(Vector2(410, p.y), 45 * drag * dt)
		if atk_t > 1.8: pick_atk(["lash", "dive", "flock"])
		return
	match atk:
		"lash":   # warning band, then a gust that drifts up and down: ride its edge, don't sit in it
			band = clampf(aimp.y + sin(maxf(0.0, atk_t - 1.0) * 1.6) * 45, 40, 230)
			boss = boss.move_toward(Vector2(410, band), 60 * dt)
			if atk_t > 1.0:
				var k := 1.0 - absf(p.y - band) / 36.0
				if k > 0:
					p.x = maxf(10.0, p.x - 110 * k * dt)
					if p.x <= 10.5: damage(6)
			if atk_t > 3.4: atk_end()
		"dive":   # climbs while it picks you, then swoops through where you were and away
			if atk_t < 1.0:
				aimp = p
				boss = from_.lerp(Vector2(from_.x, 25), atk_t)
			elif atk_t < 1.9:
				var u := (atk_t - 1.0) / 0.9
				var top := Vector2(from_.x, 25)
				var out := Vector2(aimp.x - 200, 40)
				boss = top.lerp(aimp, u * 2) if u < 0.5 else aimp.lerp(out, u * 2 - 1)
				if not spent and boss.distance_to(p) < 22:
					spent = true
					if p.y > 235: hit(6)   # skimming the ground: it crashes into the dirt instead
					else: damage(8)
			else:
				boss = Vector2(480, 40)
				atk_end()
		"flock":   # columns of birds with one gap that wanders up and down: follow the gap
			boss = boss.move_toward(Vector2(430, 40), 60 * dt)
			if atk_t > 1.0 and atk_t < 5.5:
				colt -= dt
				if colt <= 0:
					colt = 0.3
					var gap := 135.0 + 80.0 * sin(atk_t * 0.6)
					for y in range(30, 256, 24):
						if absf(y - gap) > 28: orbs.append({"p": Vector2(490, y), "v": Vector2(-110, 0), "bird": true})
			if atk_t > 6.5: atk_end()

# your own gun from the shops, firing by itself at whatever is closest
func shoot(dt: float) -> void:
	var g: Array = host.GUNS[host.save.gun]
	fire -= dt
	if fire <= 0:
		var best := Vector2.INF
		for e in goons:
			if e.wait <= 0 and e.p.distance_to(p) < minf(best.distance_to(p), 130): best = e.p
		if arrived() and not under() and boss.distance_to(p) - 24 < minf(best.distance_to(p), 260.0 if runner() or kind == "eagle" else 150.0): best = boss
		if kind == "eagle" and arrived() and boss.distance_to(p) < 260 and (best == Vector2.INF or best.distance_to(p) > 50): best = boss   # it hovers out of reach: shoot it unless a goon is on you
		if best != Vector2.INF:
			fire = 0.5 / (g[2] * (1.0 + host.save.rate * 0.12))
			var a: float = (best - p).angle()
			var n: int = g[5] + extra
			for i in n: bullets.append({"p": p, "v": Vector2.from_angle(a + (i - (n - 1) / 2.0) * 0.18) * 210, "pierce": kind == "eagle" and best == boss, "life": 1.3 if runner() or kind == "eagle" else 0.8, "dmg": g[3] + power + host.save.dmg * (1 if host.save.gun < 3 else 2)})
			host.play("shoot")
	for b in bullets:
		b.p += b.v * dt
		b.life -= dt
		for e in goons:
			if b.life > 0 and not b.pierce and e.wait <= 0 and e.hp > 0 and e.p.distance_to(b.p) < 10:
				e.hp -= b.dmg
				e.flash = 0.1
				b.life = 0
				nums.append({"p": e.p + Vector2(0, -10), "v": Vector2(0, -20), "life": 0.6, "n": b.dmg})
				if e.hp <= 0:
					drop(e.p)
					burst(e.p, 8)
					host.play("hit")
		if b.life > 0 and arrived() and not under() and b.p.distance_to(boss) < 24:
			b.life = 0
			hit(b.dmg)
			nums.append({"p": b.p + Vector2(0, -8), "v": Vector2(0, -20), "life": 0.6, "n": b.dmg})
	bullets = bullets.filter(func(b): return b.life > 0)

# sword sweeps a wide arc, spear thrusts far and narrow; both hit everything inside and hit twice
# as hard as a bullet, so getting close pays. Gun upgrades still set the speed and damage.
func strike(dt: float) -> void:
	var g: Array = host.GUNS[host.save.gun]
	fire -= dt
	swing -= dt
	var targets: Array = goons.filter(func(e): return e.wait <= 0).map(func(e): return [e.p, 8.0, e])
	if arrived(): targets.append([boss, 24.0, null])
	var best := INF
	for q in targets:
		var gap: float = q[0].distance_to(p) - q[1]
		if gap < minf(best, reach()):
			best = gap
			if swing <= 0: aim = (q[0] - p).normalized()
	if fire > 0 or best == INF: return
	fire = 0.5 / (g[2] * (1.0 + host.save.rate * 0.12))
	swing = 0.15
	aim = aim if aim != Vector2.ZERO else Vector2(face, 0)
	host.play("shoot")
	var dmg: int = (g[3] + power + host.save.dmg * (1 if host.save.gun < 3 else 2)) * 2
	for q in targets:
		var to: Vector2 = q[0] - p
		if to.length() - q[1] > reach() or (to.length() > q[1] and absf(aim.angle_to(to)) > arc()): continue
		if q[2] == null: hit(dmg)
		else:
			q[2].hp -= dmg
			q[2].flash = 0.1
			if q[2].hp <= 0:
				drop(q[2].p)
				burst(q[2].p, 8)
				host.play("hit")
		nums.append({"p": q[0] + Vector2(0, -10), "v": Vector2(0, -20), "life": 0.6, "n": dmg})

# the sword or spear in the hero's hand
func blade(c: CanvasItem) -> void:
	var out := swing > 0
	var a := aim.angle() if out else (0.0 if face > 0 else PI) - 0.7 * face
	if weapon() == "sword" and out: a += (swing / 0.15 - 0.5) * 2.0 * arc() * face
	var d := Vector2.from_angle(a)
	var hand := p + Vector2(face * 4, 3)
	if weapon() == "spear":
		var push := 24.0 * sin(PI * clampf(swing / 0.15, 0, 1)) if out else 0.0
		var tip := hand + d * (22 + push)
		c.draw_line(tip - d * 30, tip, INK, 3.0)
		c.draw_line(tip - d * 29, tip, Color("a8743c"), 1.0)
		poly(c, [tip + d.orthogonal() * 3, tip + d * 9, tip - d.orthogonal() * 3], Color("d4e0e8"))
	else:
		if out: c.draw_arc(p, reach() - 4, aim.angle() - arc(), aim.angle() + arc(), 12, Color(1, 1, 1, 0.5), 3.0)
		c.draw_line(hand, hand + d * 18, INK, 4.0)
		c.draw_line(hand + d * 4, hand + d * 17, Color("d4e0e8"), 2.0)
		c.draw_line(hand + d * 4 - d.orthogonal() * 4, hand + d * 4 + d.orthogonal() * 4, Color("ffd45e"), 2.0)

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

# the boss, centred on at and facing the hero. Art: tools/draw_bosses.py, facing left,
# 88x80 cells with `at` at (44, 44): 4 frames across, calm and charging rows per creature.
func mole_art(c: CanvasItem) -> void:
	c.draw_set_transform(quake() - cam)
	if atk == "burrow" and atk_t > 0.4 and atk_t < 2.3:
		oval(c, Vector2(270, GP + 12), 22, 8, Color("6a4a30"))   # a mound where it left
		if atk_t > 0.5 and atk_t < 1.6 and int(t * 10) % 2 == 0:   # a flashing mark where it will come up
			oval(c, Vector2(p.x, GP + 13), 22, 6, Color(1, 0.3, 0.25, 0.5), false)
			c.draw_rect(Rect2(p.x - 1.5, GP - 40, 3, 9), Color("ff4038"))
			c.draw_rect(Rect2(p.x - 1.5, GP - 29, 3, 3), Color("ff4038"))
		if atk_t >= 1.6 and atk_t < 2.1:
			var rise := minf(1.0, (atk_t - 1.6) / 0.15) * (1.0 - maxf(0.0, (atk_t - 1.9) / 0.2))
			mole_body(c, Vector2(boss.x, GP + 12 - 24 * rise), flash > 0)
		return
	var at := boss + Vector2(0, sin(t * 4) * 1.5)
	oval(c, Vector2(at.x, GP + 12), 30, 6, Color(0, 0, 0, 0.3), false)
	mole_body(c, at, flash > 0)
	if atk == "rocks" and fposmod(atk_t, 1.0) < 0.3:   # winding up a throw
		oval(c, at + Vector2(-26, -14), 9, 9, Color("70503a"))

func mole_body(c: CanvasItem, at: Vector2, white: bool) -> void:
	var fur := Color.WHITE if white else Color("6e4e3c")
	oval(c, at, 30, 24, fur)
	oval(c, at + Vector2(0, 8), 19, 13, fur.lightened(0.25), false)
	oval(c, at + Vector2(-20, 1), 13, 11, fur)   # head, snout toward the hero
	oval(c, at + Vector2(-30, 3), 5, 4, Color("f09090"))
	eyes(c, at + Vector2(-20, -5), 4, 1.6, true)
	for k in [0.0, 5.0, 10.0]: poly(c, [at + Vector2(-26 + k, 22), at + Vector2(-22 + k, 22), at + Vector2(-24 + k, 29)], Color("f0e8d0"))   # digging claws
	poly(c, [at + Vector2(24, -6), at + Vector2(38, 0), at + Vector2(24, 6)], fur.darkened(0.2))
	for k in rope * 4 / need:   # ties that show how close you are
		for x in range(-18, 19, 3): c.draw_rect(Rect2(at + Vector2(x, 8 + k * 3 - x * x / 70.0), Vector2(2, 2)), Color("e8c275"))

func monster(c: CanvasItem, at: Vector2) -> void:
	# the birds fly: held above a smaller shadow. Hits still land around `at`.
	if runner(): return mole_art(c)
	var up := flies()
	var at2 := (at + Vector2(0, sin(t * 4) * (3.0 if up else 1.5) - (10 if up else 0))).round()
	oval(c, at + Vector2(0, 30 if up else 28), 20 if up else 28, 5 if up else 7, Color(0, 0, 0, 0.3), false)
	var size := Vector2(88, 80)
	var cell := Vector2(int(t * 8) % 4, KINDS.keys().find(kind) * 2 + (1 if lunge_stage() > 0 or atk == "dive" or (kind == "shark" and atk in ["whip", "school"]) or (kind == "wolf" and atk in ["pounce", "stalk"]) else 0))
	# mirrored to face the player (or the charge). The shark swims so it turns all the way, the birds
	# bank a little, and the wolf stays on its feet.
	var dir := dash if lunge_stage() == 2 or atk == "school" or (atk == "whip" and kind == "shark") or (kind == "wolf" and atk in ["pounce", "stalk"]) else p - at
	var right := dir.x > 0
	var tilt := 0.0
	if kind == "shark": tilt = dir.angle() if right else dir.angle() - PI
	elif up: tilt = clampf(atan2(dir.y, absf(dir.x)), -0.6, 0.6) * (1 if right else -1)
	c.draw_set_transform(quake() - cam + at2, tilt, Vector2(-1 if right else 1, 1))
	c.draw_texture_rect_region(art, Rect2(Vector2(-44, -44), size), Rect2(cell * size, size), Color(1.7, 1.7, 1.7) if flash > 0 else Color.WHITE)
	for k in rope * 4 / need:   # ties that show how close you are
		for x in range(-22, 23, 3): c.draw_rect(Rect2(Vector2(x, 13 + k * 3 - x * x / 80.0), Vector2(2, 2)), Color("e8c275"))
	c.draw_set_transform(quake() - cam)

func sky(c: CanvasItem, gy := 244.0, col := "5c9c48") -> void:
	for i in 9: c.draw_rect(Rect2(-10, i * 30 - 10, 500, 32), Color("5aa8e0").lerp(Color("c8ecf8"), i / 8.0))
	for i in 9:   # clouds drift past: you are flying forward
		var at := Vector2(fposmod(i * 131 - t * (14 + i % 3 * 9), 560) - 40, 30 + i * 53 % 190)
		for d in [Vector2(-14, 2), Vector2(0, -4), Vector2(14, 2), Vector2(0, 4)]: oval(c, at + d, 16, 8, Color(1, 1, 1, 0.8), false)
	c.draw_rect(Rect2(-10, gy, 500, 60), Color(col))
	for i in 30:
		var x := fposmod(i * 37 - t * 60, 500)
		c.draw_line(Vector2(x, gy + 8 + i % 3 * 6), Vector2(x + 3, gy + 4 + i % 3 * 6), Color("3c7c34"), 1.0)

func scenery(c: CanvasItem) -> void:
	if kind == "eagle": return sky(c)
	if runner():
		sky(c, GP + 12, "8a6040")
		c.draw_rect(Rect2(-10, GP + 12, 500, 5), Color("5c9c48"))
		return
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
	if kind == "wolf": campfire(c)

# the campfire: pups that run into it burn
func campfire(c: CanvasItem) -> void:
	oval(c, FIRE + Vector2(0, 4), 22 + sin(t * 9) * 1.5, 9, Color(1, 0.6, 0.2, 0.25), false)
	c.draw_line(FIRE + Vector2(-9, 5), FIRE + Vector2(9, 1), Color("6a4428"), 3.0)
	c.draw_line(FIRE + Vector2(-9, 1), FIRE + Vector2(9, 5), Color("7a5030"), 3.0)
	var h := 12.0 + sin(t * 11) * 2.5
	poly(c, [FIRE + Vector2(-7, 2), FIRE + Vector2(0, -h), FIRE + Vector2(7, 2)], Color("ff9a30"))
	poly(c, [FIRE + Vector2(-4, 2), FIRE + Vector2(0, -h * 0.55), FIRE + Vector2(4, 2)], Color("ffe070"), false)

# the stalk: everything is dark but a pool of light around you and the fire; only the wolf's eyes show
func night(c: CanvasItem, off: Vector2) -> void:
	var a := clampf(minf(atk_t / 0.8, (5.4 - atk_t) / 0.8), 0.0, 1.0) * 0.82
	var lights := [[p + off, 62.0], [FIRE + off, 55.0]]
	var col := Color(0, 0, 0.05, a)
	for y in range(0, 180, 2):
		var cuts: Array = []
		for L in lights:
			var dy: float = y + 1 - L[0].y
			if absf(dy) < L[1]:
				var hw := sqrt(L[1] * L[1] - dy * dy)
				cuts.append([L[0].x - hw, L[0].x + hw])
		cuts.sort_custom(func(u, v): return u[0] < v[0])
		var x := 0.0
		for cut in cuts:
			if cut[0] > x: c.draw_rect(Rect2(x, y, cut[0] - x, 2), col)
			x = maxf(x, cut[1])
		if x < 320: c.draw_rect(Rect2(x, y, 320 - x, 2), col)
	if int(t * 8) % 3 != 0:   # eyes
		for e in [-4.0, 4.0]: c.draw_rect(Rect2(boss + off + Vector2(e - 1, -14), Vector2(2, 2)), Color("ffe040"))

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
	if kind == "shark":
		for r in rings: c.draw_arc(r.c, r.r, r.gap + 0.45, r.gap + TAU - 0.45, 48, Color(0.85, 0.96, 1, 0.85), 3.0)
		if atk == "whip" and atk_t < 1.4:
			var pie := PackedVector2Array([boss])
			for i in 13: pie.append(boss + Vector2.from_angle(dash.angle() - 1.0 + i * 2.0 / 12) * 90)
			if atk_t >= 1.2: c.draw_colored_polygon(pie, Color(1, 0.3, 0.25, 0.5))
			elif int(t * 10) % 2 == 0: c.draw_colored_polygon(pie, Color(1, 0.3, 0.25, 0.25))
		if atk == "school":
			if atk_t < 1.2 and int(t * 10) % 2 == 0: c.draw_rect(Rect2(-10, boss.y - 24, 500, 48), Color(1, 0.3, 0.25, 0.25))
			elif atk_t >= 1.2:
				for i in 6: critter(c, "finling", boss - dash * (30 + i * 12) + Vector2(0, (i % 3 - 1) * 12), 7.0, t)
	if kind == "eagle" and atk == "lash":
		var warn := atk_t < 1.0
		if not warn or int(t * 10) % 2 == 0: c.draw_rect(Rect2(-10, band - 36, 500, 72), Color(1, 0.3, 0.25, 0.22) if warn else Color(1, 1, 1, 0.22))
		if not warn:
			for i in 10: c.draw_line(Vector2(fposmod(i * 61 - t * 400, 500), band + (i * 29 % 60) - 30), Vector2(fposmod(i * 61 - t * 400, 500) + 28, band + (i * 29 % 60) - 30), Color(1, 1, 1, 0.8), 2.0)
	if kind == "eagle" and atk == "dive" and atk_t < 1.0 and int(t * 10) % 2 == 0:
		c.draw_line(boss, aimp, Color(1, 0.25, 0.2, 0.4), 6.0)
		oval(c, aimp, 10, 10, Color(1, 0.25, 0.2, 0.35), false)
	if lunge_stage() == 1 and int(t * 10) % 2 == 0: c.draw_line(boss, boss + (p - boss).normalized() * 130, Color(1, 0.25, 0.2, 0.4), 30.0)
	if arrived(): monster(c, boss)
	var moving: bool = host.input_dir().length() > 0.2
	var tx: Texture2D = host.tex["diver%d" % (int(t * 5) % 2)] if kind == "shark" else host.mc.get("walkside%d" % (int(t * 10) % 6) if moving else "idleside0", host.tex.diver0)
	oval(c, Vector2(p.x, GP if runner() else p.y) + Vector2(0, tx.get_height() / 2.0), 8, 3, Color(0, 0, 0, 0.3), false)
	if kind == "eagle":   # the little plane under the hero
		poly(c, [p + Vector2(-16, 10), p + Vector2(16, 10), p + Vector2(20, 14), p + Vector2(-12, 14)], Color("d84a40"))
		poly(c, [p + Vector2(-6, 8), p + Vector2(6, 8), p + Vector2(10, 3), p + Vector2(-2, 3)], Color("f0e0b0"))
	if not (safe > 0 and int(t * 14) % 2 == 0):
		var squat := ducking and runner()
		c.draw_set_transform(quake() - cam + p + (Vector2(0, tx.get_height() * 0.2) if squat else Vector2.ZERO), 0, Vector2(face, 0.6 if squat else 1.0))
		c.draw_texture(tx, -tx.get_size() / 2, Color(1, 0.45, 0.45) if hurt > 0 else Color.WHITE)
	c.draw_set_transform(quake() - cam)
	if kind == "wolf" and parry_t > 0: c.draw_arc(p, 17, 0, TAU, 20, Color("80f0ff"), 2.0)
	if weapon() != "gun": blade(c)
	c.draw_set_transform(Vector2.ZERO)

func draw_top(c: CanvasItem) -> void:
	var off := quake() - cam
	for gem in gems:
		var at: Vector2 = gem.p + off
		oval(c, at, 5, 5, Color(0.8, 0.5, 1.0, 0.3), false)
		poly(c, [at + Vector2(0, -4), at + Vector2(3, 0), at + Vector2(0, 4), at + Vector2(-3, 0)], Color("c070f0"))
	for o in orbs:
		if o.get("rock", false):
			oval(c, o.p + off, 8, 8, Color("70503a"))
			oval(c, o.p + off + Vector2(-2, -2), 3, 2, Color("a07858"), false)
			continue
		if o.get("bird", false):
			var w := sin(t * 14 + o.p.y) * 3
			c.draw_polyline(PackedVector2Array([o.p + off + Vector2(-7, w), o.p + off, o.p + off + Vector2(7, w)]), INK, 3.0)
			continue
		oval(c, o.p + off, 3.5, 3.5, Color("ff3848"))
		oval(c, o.p + off, 1.5, 1.5, Color.WHITE, false)
	for b in bullets:
		c.draw_line(b.p + off, b.p + off - b.v.normalized() * 7, Color("ff9830"), 3.0)
		oval(c, b.p + off, 2.5, 2.5, Color("fff0a0"), false)
	for b in parts: c.draw_rect(Rect2((b.p + off).round(), Vector2(2, 2)), b.c)
	if stun > 0 and kind == "shark": host.text("DAZED: HIT IT", boss.x + off.x, boss.y - 36 + off.y, Color("ffe060"), 1, true)
	for n in nums: host.text(str(n.n), n.p.x + off.x, n.p.y + off.y, Color.WHITE, 1, true)
	if kind == "wolf":
		if atk == "stalk": night(c, off)
		var ph := fposmod(atk_t, 1.8) if atk == "stalk" else atk_t
		if (atk == "pounce" and atk_t > 0.4 and atk_t < 1.0) or (atk == "stalk" and ph > 0.6 and ph < 1.0):
			host.text("PARRY!", p.x + off.x, p.y + off.y - 30, Color("80f0ff"), 1, true)
	c.draw_rect(Rect2(10, 152, 300, 3), Color(0, 0, 0, 0.4))
	c.draw_rect(Rect2(10, 152, 300.0 * (xp % LEVEL) / LEVEL, 3), Color("c070f0"))   # to the next reward
	oval(c, Vector2(160, 10), 11, 9, Color("6a4428"))
	if arrived(): host.text("!", 160, 8, Color("ff6050"), 1, true)
	else: host.text(str(ceili(WAVE - elapsed)), 160, 8, Color.WHITE, 1, true)
	if phase == "won":
		c.draw_rect(Rect2(90, 62, 140, 30), Color("a03038"))
		host.text("CLEAR!", 160, 70, Color("ffe060"), 3, true)

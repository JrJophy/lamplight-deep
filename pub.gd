extends RefCounted
# The pub shift: customers walk up to the counter, you pour, cook, shake and wash up,
# and hired staff take over the jobs you pay them for. `g` is the game (farm.gd).

const SECS := 90.0
const SEATS := [46.0, 118.0, 190.0, 262.0]
const CATS := ["DRINK", "DISH", "SPECIAL"]
# name, goods used, dishes served before it unlocks, colour
const MENU := [
	[["ALE", {}, 0, "e8a830"], ["HONEY MEAD", {"honey": 1}, 30, "f8d060"]],
	[["VEG SOUP", {"carrot": 2}, 0, "f08830"], ["OMELETTE", {"egg": 2}, 10, "f8e060"], ["BAKED POTATO", {"potato": 1, "milk": 1}, 25, "c89860"], ["CHEESE PLATE", {"cheese": 1, "tomato": 1}, 40, "f8c848"]],
	[["CARROT FIZZ", {"carrot": 1}, 0, "f0a060"], ["MILK SHAKE", {"milk": 1}, 15, "f0e8f0"], ["TOMATO TONIC", {"tomato": 1}, 45, "e04848"]]]
# role: title, job it does (a CATS index, 3 washes up), hire price, npc look
const STAFF := {"barmaid": ["BARMAID", 0, 200, 2], "cook": ["COOK", 1, 300, 105], "mixer": ["MIXER", 2, 350, 109], "potboy": ["POT BOY", 3, 150, 1]}
const WORK_SECS := [6.0, 4.0, 2.5]   # by staff level
const WAGE := 15                     # per staff level, per night
const GUESTS := [3, 4, 5, 101, 102, 103, 104, 106, 108, 110, 112, 113, 117, 202, 203, 300, 400]
const SHAKES := 8
const FEVER_SECS := 10.0

var g
var left := 0.0
var next_in := 0.0
var seats: Array = [null, null, null, null]
var hands: Array = []      # hired staff at work: {role, seat, done, x}
var mini: Dictionary = {}  # the job in your own hands: {seat, kind, fill, shakes}
var fever := 0.0
var fever_left := 0.0
var takings := 0
var served := 0
var lost := 0
var wages := 0
var over := false
var leavers: Array = []   # fed guests walking out
var me_x := 150.0         # you, behind the counter
var me_cheer := 0.0
var fx: Array = []        # one-shot animations: {kind, at, dur, p, to, col, cat}
var opened_at := -10.0
var closed_at := -10.0
var hired_at := {}        # role: when, for the little cheer
var picked_at := [-10.0, -10.0, -10.0]
var sure := false      # CLOSE UP wants a second press: it ends the night

func _init(game) -> void: g = game

# ---------- menu and prices ----------
func unlocked(cat: int) -> Array: return MENU[cat].filter(func(d): return int(g.f.served) >= d[2])

func dish(cat: int) -> Array:
	var open_now := unlocked(cat)
	return open_now[int(g.f.menu[cat]) % open_now.size()]

func next_dish(cat: int) -> void:
	g.f.menu[cat] = (int(g.f.menu[cat]) + 1) % unlocked(cat).size()
	picked_at[cat] = g.t
	g.write_save()

func level(d: Array) -> int: return mini_(5, 1 + int(g.f.lv.get(d[0], 0)) / 8)
func mini_(a: int, b: int) -> int: return a if a < b else b

func price(d: Array) -> int:
	var worth := 0
	for item in d[1]: worth += d[1][item] * g.VALUE[item]
	return int((12 + worth * 2) * (1.0 + 0.1 * (level(d) - 1)))

# goods come out of your barn; anything missing (and a log for the stove) is bought in
func use_goods(cat: int, d: Array) -> int:
	var cost := 0
	for item in d[1]:
		var short: int = maxi(0, d[1][item] - g.have(item))
		cost += short * int(g.VALUE[item] * 1.25)
		g.f.barn[item] = maxi(0, g.have(item) - d[1][item])
	if cat == 1:
		if int(g.f.logs) > 0: g.f.logs = int(g.f.logs) - 1
		else: cost += int(g.LOG_PRICE * 1.25)
	return cost

# ---------- staff ----------
func rank(role: String) -> int: return int(g.f.staff.get(role, 0))
func hire_price(role: String) -> int: return STAFF[role][2] * (rank(role) + 1)

func hire(role: String) -> void:
	if rank(role) >= 3: return g.say("THEY COULD NOT BE ANY QUICKER.")
	var cost := hire_price(role)
	if g.save.coins < cost:
		g.play("bad")
		return g.say("IT COSTS %d COINS." % cost)
	g.save.coins -= cost
	g.f.staff[role] = rank(role) + 1
	hired_at[role] = g.t
	burst("coins", Vector2(280, 14), Vector2(30, 49 + STAFF.keys().find(role) * 26))
	g.play("coin")
	g.write_save()

# ---------- the night ----------
func open() -> void:
	if g.f.today.has("shift"): return g.say("THE REGULARS HAVE GONE HOME. OPEN AGAIN TOMORROW.")
	g.f.today["shift"] = true
	left = SECS
	next_in = 1.0
	seats = [null, null, null, null]
	hands = []
	for role in STAFF:
		if rank(role) > 0: hands.append({"role": role, "seat": -1, "done": 0.0, "x": 20.0 + hands.size() * 70.0})
	mini = {}
	fever = 0.0
	fever_left = 0.0
	takings = 0
	served = 0
	lost = 0
	over = false
	sure = false
	fx = []
	leavers = []
	me_x = 150.0
	me_cheer = 0.0
	opened_at = g.t
	g.set_state("service")
	g.write_save()

func ask_close() -> void:
	if sure: close()
	sure = true

func close() -> void:
	if over: return g.set_state("shore")
	over = true
	g.focus = 0   # DONE is the only button now
	closed_at = g.t
	mini = {}
	wages = 0
	for role in STAFF: wages += rank(role) * WAGE
	wages = mini_(wages, g.save.coins)
	g.save.coins -= wages
	g.play("win")
	g.write_save()

func arrive() -> void:
	var free := range(4).filter(func(i): return seats[i] == null)
	if free.is_empty(): return
	var cat := randi() % 3
	seats[free.pick_random()] = {"id": GUESTS.pick_random(), "x": -30.0, "state": "in", "cat": cat, "dish": dish(cat), "time": 0.0, "mood": 1.0}

func step(dt: float) -> void:
	if over: return
	left -= dt
	next_in -= dt
	me_cheer = maxf(0.0, me_cheer - dt)
	if not mini.is_empty(): me_x = move_toward(me_x, SEATS[mini.seat], 260 * dt)
	for l in leavers: l.x -= 90 * dt
	leavers = leavers.filter(func(l): return l.x > -30)
	fever_left = maxf(0.0, fever_left - dt)
	if next_in <= 0 and left > 8:
		arrive()
		next_in = randf_range(2.5, 4.5)
	for i in 4:
		var c = seats[i]
		if c == null: continue
		match c.state:
			"in":
				c.x = move_toward(c.x, SEATS[i], 110 * dt)
				if c.x == SEATS[i]: c.state = "wait"
			"wait":
				c.mood -= dt / 22.0
				if c.mood <= 0:
					c.state = "out"
					lost += 1
					burst("angry", Vector2(c.x, 112))
					fever = 0.0
					if mini.get("seat", -1) == i: mini = {}
					g.play("bad")
			"eat":
				c.time -= dt
				if c.time <= 0:
					c.state = "dirty"
					leavers.append({"id": c.id, "x": c.x})
			"out":
				c.x = move_toward(c.x, -30.0, 130 * dt)
				if c.x <= -30: seats[i] = null
	for h in hands: work(h, dt)
	if not mini.is_empty() and mini.kind != 2 and mini.kind != 3:
		mini.fill += dt * 0.55
		if mini.fill >= 1.0: spoil("SPILT!" if mini.kind == 0 else "BURNT!")
	if left <= 0 and seats.all(func(c): return c == null or c.state == "dirty"): close()

func job_at(i: int) -> int:   # what a seat needs: a CATS index, 3 for washing, -1 nothing
	var c = seats[i]
	if c == null: return -1
	if c.state == "wait": return c.cat
	return 3 if c.state == "dirty" else -1

func taken(i: int) -> bool: return mini.get("seat", -1) == i or hands.any(func(h): return h.seat == i)

func work(h: Dictionary, dt: float) -> void:
	var job: int = STAFF[h.role][1]
	if h.seat >= 0 and job_at(h.seat) != job: h.seat = -1
	if h.seat < 0:
		for i in 4:
			if job_at(i) == job and not taken(i):
				h.seat = i
				h.done = WORK_SECS[rank(h.role) - 1]
				break
	if h.seat < 0: return
	h.x = move_toward(h.x, SEATS[h.seat], 140 * dt)
	if h.x != SEATS[h.seat]: return
	h.done -= dt
	if h.done > 0: return
	var i: int = h.seat
	h.seat = -1
	if job == 3:
		burst("sparkle", Vector2(SEATS[i], 101))
		seats[i] = null
	else: hand_over(i, false)

func tap(i: int) -> void:
	var job := job_at(i)
	if over or not mini.is_empty() or job < 0 or taken(i): return
	mini = {"seat": i, "kind": job, "fill": 0.0, "shakes": 0, "at": g.t, "jolt": -10.0}
	g.focus = 0   # keys and pad land on the job's button
	sure = false

# the one button of whatever you are doing
func act() -> void:
	if mini.is_empty(): return
	var kind: int = mini.kind
	if kind >= 2:
		mini.shakes += 1
		mini.jolt = g.t
		g.play("click")
		if mini.shakes < (SHAKES if kind == 2 else 3): return
		var i: int = mini.seat
		mini = {}
		if kind == 3:
			burst("sparkle", Vector2(SEATS[i], 101))
			seats[i] = null
		else: hand_over(i, true)
	elif mini.fill >= 0.6 and mini.fill <= 0.85:
		var i: int = mini.seat
		mini = {}
		hand_over(i, true)
	else: spoil("TOO LITTLE!" if mini.fill < 0.6 else ("SPILT!" if kind == 0 else "BURNT!"))

func spoil(why: String) -> void:
	g.pop(Vector2(SEATS[mini.seat], 80), why, Color("ff6050"))
	burst("smoke" if mini.kind == 1 else "splash", Vector2(SEATS[mini.seat], 98), Vector2.ZERO, seats[mini.seat].dish[3])
	mini = {}
	fever = 0.0
	g.play("bad")

func hand_over(i: int, by_you: bool) -> void:
	var c: Dictionary = seats[i]
	var d: Array = c.dish
	var pay := price(d)
	if by_you: pay += int(pay * 0.25 * c.mood)   # a tip for doing it yourself, bigger when quick
	if fever_left > 0: pay *= 2
	var cost := use_goods(c.cat, d)
	var gain := pay - cost
	g.save.coins += gain
	takings += gain
	served += 1
	g.f.served = int(g.f.served) + 1
	g.f.lv[d[0]] = int(g.f.lv.get(d[0], 0)) + 1
	g.f.sold.pub = int(g.f.sold.get("pub", 0)) + gain
	g.f.earned.woodcutter = int(g.f.earned.woodcutter) + gain
	burst("serve", Vector2(SEATS[i], 84), Vector2(SEATS[i] + 12, 118), d[3], c.cat)
	burst("coins", Vector2(SEATS[i], 118), Vector2(296, 8))
	if by_you: me_cheer = 0.8
	if by_you: burst("sparkle", Vector2(SEATS[i], 112))
	c.state = "eat"
	c.time = 2.5
	if fever_left <= 0:
		fever += 0.2 if by_you else 0.08
		if fever >= 1.0:
			fever = 0.0
			fever_left = FEVER_SECS
			g.say("FEVER! EVERYTHING PAYS DOUBLE.")
	g.pop(Vector2(SEATS[i], 84), "+%d" % gain)
	g.bump("serve", 1)
	g.play("coin")

# ---------- drawing ----------
func box(r: Rect2, c: String) -> void: g.draw_rect(r, Color(c))

func body(id: int, x: float, y: float, dir: String, anim: String, speed := 8.0) -> void:
	var tex: Texture2D = g.npc_frame(id, anim, "side" if dir in ["left", "right"] else dir, int(g.t * speed + id) % int(g.MC.ANIMS[anim]))
	g.draw_set_transform(Vector2(x, y).round(), 0, Vector2(-2 if dir == "left" else 2, 2))
	g.draw_texture(tex, Vector2(-16, -30))
	g.draw_set_transform(Vector2.ZERO)

# the room, the staff, the counter, the guests (world canvas)
func draw() -> void:
	g.draw_set_transform(Vector2.ZERO)
	box(Rect2(0, 0, 320, 180), "2a2434")
	for y in range(0, 92, 9):
		for x in range(-(y % 18), 320, 24): box(Rect2(x + 1, y + 1, 22, 7), "383044")
	for x in [70, 210]:   # night windows
		box(Rect2(x, 18, 36, 40), "181420")
		box(Rect2(x + 3, 21, 30, 34), "3858a0")
		box(Rect2(x + 17, 21, 2, 34), "181420")
		for side in [x - 7, x + 36]: box(Rect2(side, 16, 7, 46), "802838")
	for x in [22, 154, 296]:   # candles
		box(Rect2(x, 42, 3, 8), "e8dcc0")
		g.draw_circle(Vector2(x + 1.5, 39), 2.5 + sin(g.t * 9 + x) * 0.5, Color("ffc040"))
		g.draw_circle(Vector2(x + 1.5, 39), 11 + sin(g.t * 7 + x), Color(1.0, 0.7, 0.2, 0.12))
	for x in range(116, 196, 9): box(Rect2(x, 46 - (x % 3) * 3, 6, 12 + (x % 3) * 3), ["58a070", "b86838", "7868b0"][x % 3])
	box(Rect2(112, 58, 88, 3), "6b3f22")
	box(Rect2(0, 92, 320, 88), "4a3428")
	for x in range(0, 320, 20): box(Rect2(x, 92, 1, 88), "3a281e")
	for h in hands:
		var job: int = STAFF[h.role][1]
		var id: int = STAFF[h.role][3]
		if h.seat < 0: body(id, h.x, 108, "down", "idle", 4.0)
		elif h.x != SEATS[h.seat]: body(id, h.x, 108, "right" if SEATS[h.seat] > h.x else "left", "carry", 12.0)
		else:   # pouring, chopping, shaking, wiping
			body(id, h.x, 108, "down", ["water", "chop", "cheer", "harvest"][job], 14.0 if job == 2 else 8.0)
	me()
	box(Rect2(0, 102, 320, 5), "c08850")   # counter
	box(Rect2(0, 107, 320, 19), "8a5a30")
	for x in range(4, 320, 32): box(Rect2(x, 110, 24, 13), "6b3f22")
	for h in hands:   # their tools, on the counter in front of them
		if h.seat >= 0 and h.x == SEATS[h.seat]: tool_at(Vector2(h.x + 16, 99), STAFF[h.role][1])
	for i in 4:
		var c = seats[i]
		if c != null and c.state in ["eat", "dirty"]:
			box(Rect2(SEATS[i] - 8, 100, 16, 3), "f0f0e8")
			if c.state == "dirty":
				for k in 3: box(Rect2(SEATS[i] - 6 + k * 5, 99, 2, 2), "8a6a40")
	for l in leavers: body(l.id, l.x, 170, "left", "walk")
	for c in seats:
		if c == null or c.state == "dirty": continue
		var walking: bool = c.state in ["in", "out"]
		var dir := "right" if c.state == "in" else ("left" if c.state == "out" else "up")
		var bob := absf(sin(g.t * 9)) * 3 if c.state == "eat" else 0.0
		body(c.id, c.x, 170 - bob, dir, "walk" if walking else ("cheer" if c.state == "eat" else ("angry" if c.mood < 0.35 else "idle")), 8.0 if walking else 5.0)
		if c.state == "eat":   # the glass or bowl goes up to their mouth and back
			var lift := maxf(0.0, sin(g.t * 6))
			var at := Vector2(c.x + 17 - lift * 6, 140 - lift * 16)
			box(Rect2(at.x - 3, at.y - 4, 7, 8), c.dish[3])
			box(Rect2(at.x - 3, at.y - 6, 7, 2), "ffffff")

func me() -> void:
	if g.mc.is_empty(): return
	var anim := "idle"
	var dir := "down"
	var flip := 1
	if not mini.is_empty():
		if me_x != SEATS[mini.seat]:
			anim = "carry"
			dir = "side"
			flip = 1 if SEATS[mini.seat] > me_x else -1
		else: anim = ["water", "chop", "cheer", "harvest"][mini.kind]
	elif me_cheer > 0: anim = "cheer"
	g.draw_set_transform(Vector2(me_x, 108).round(), 0, Vector2(2 * flip, 2))
	g.draw_texture(g.mc["%s%s%d" % [anim, dir, int(g.t * 9) % int(g.MC.ANIMS[anim])]], Vector2(-16, -30))
	g.draw_set_transform(Vector2.ZERO)

func tool_at(at: Vector2, job: int) -> void:
	var beat := int(g.t * 8) % 2
	match job:
		0:   # a tap filling a mug
			box(Rect2(at.x - 3, at.y - 14, 3, 6), "c8c8d0")
			box(Rect2(at.x - 2, at.y - 8, 1, 6 + beat), "e8a830")
			box(Rect2(at.x - 5, at.y - 3, 7, 6), "f0e0b0")
		1:   # a pan over flames
			for k in 3: box(Rect2(at.x - 6 + k * 4, at.y - (k + beat) % 2 * 2, 2, 4), "ff8030")
			box(Rect2(at.x - 7, at.y - 4, 13, 3), "404048")
			box(Rect2(at.x - 4, at.y - 8 - beat * 3, 6, 3), "f0c060")
		2:   # a shaker
			box(Rect2(at.x - 3, at.y - 8 - beat * 6, 6, 10), "c0c8d8")
			box(Rect2(at.x - 2, at.y - 11 - beat * 6, 4, 3), "e8ecf4")
		3:   # a sponge and suds
			box(Rect2(at.x - 6 + beat * 6, at.y - 1, 6, 4), "e8c040")
			for k in 3: g.draw_circle(at + Vector2(-5 + k * 5, -2 - fmod(g.t * 12 + k * 4, 8.0)), 1.5, Color("e8f4ff"))

# ---------- one-shot animations (hud canvas) ----------
func burst(kind: String, p: Vector2, to := Vector2.ZERO, col := "ffe060", cat := 0) -> void:
	var dur: float = {"serve": 0.45, "coins": 0.7, "sparkle": 0.6, "splash": 0.6, "smoke": 1.0, "angry": 1.2, "bought": 0.8}[kind]
	fx.append({"kind": kind, "at": g.t, "dur": dur, "p": p, "to": to, "col": col, "cat": cat})

# buttons that spend money: coins fly off and the goods hop into your bag
func bought(action: Callable) -> void:
	var from: Vector2 = g.buttons[g.focus].r.get_center() if g.focus < g.buttons.size() else Vector2(160, 90)
	var coins: int = g.save.coins
	action.call()
	if g.save.coins >= coins: return
	burst("coins", Vector2(206, 16), from)
	burst("bought", from, Vector2(292, 160))

func draw_fx() -> void:
	var hud: Node2D = g.hud
	fx = fx.filter(func(e): return g.t - e.at < e.dur)
	for e in fx:
		var k: float = clampf((g.t - e.at) / e.dur, 0.0, 1.0)
		var p: Vector2 = e.p
		match e.kind:
			"serve": icon(p.lerp(e.to, k) + Vector2(0, -sin(k * PI) * 14), e.cat, Color(e.col))
			"bought":
				var at: Vector2 = p.lerp(e.to, k) + Vector2(0, -sin(k * PI) * 40)
				hud.draw_rect(Rect2(at - Vector2(4, 4), Vector2(8, 8)), Color("c89860"))
				hud.draw_rect(Rect2(at - Vector2(4, 1), Vector2(8, 2)), Color("803838"))
			"coins":
				for n in 6:
					var q := clampf(k * 1.5 - n * 0.09, 0.0, 1.0)
					if q <= 0 or q >= 1: continue
					var at: Vector2 = p.lerp(e.to, q) + Vector2((n - 3) * 5, -18) * sin(q * PI)
					hud.draw_circle(at, 3, Color("a87818"))
					hud.draw_circle(at, 2, Color("ffd850"))
			"sparkle":
				for n in 6:
					var at: Vector2 = p + Vector2.from_angle(n * TAU / 6 + k) * (4 + k * 14)
					var s: float = 3.0 * (1.0 - k) + 1
					hud.draw_rect(Rect2(at - Vector2(s, 0.5), Vector2(s * 2, 1)), Color.WHITE)
					hud.draw_rect(Rect2(at - Vector2(0.5, s), Vector2(1, s * 2)), Color.WHITE)
			"splash":
				for n in 9:
					var v := Vector2((n - 4) * 14, -30 - (n % 3) * 14)
					hud.draw_circle(p + v * k + Vector2(0, 70 * k * k), 2, Color(e.col))
			"smoke":
				for n in 6: hud.draw_circle(p + Vector2((n - 3) * 5 + sin(k * 6 + n) * 3, -k * 34 - n * 2), 3 + k * 4, Color(0.3, 0.3, 0.32, 0.8 * (1.0 - k)))
			"angry":
				var at: Vector2 = p + Vector2(sin(k * 40) * 2, -k * 10)
				for d in [Vector2(-1, -1), Vector2(1, -1), Vector2(-1, 1), Vector2(1, 1)]:
					hud.draw_line(at + d * 2, at + d * 6, Color("ff4040"), 2)

func icon(at: Vector2, cat: int, col: Color) -> void:
	var hud: Node2D = g.hud
	match cat:
		0:
			hud.draw_rect(Rect2(at + Vector2(-4, -4), Vector2(7, 9)), col)
			hud.draw_rect(Rect2(at + Vector2(-4, -6), Vector2(7, 3)), Color.WHITE)
			hud.draw_rect(Rect2(at + Vector2(3, -2), Vector2(2, 5)), col)
		1:
			hud.draw_circle(at + Vector2(0, -1), 4, col)
			hud.draw_rect(Rect2(at + Vector2(-6, 2), Vector2(12, 3)), Color("a86838"))
		2:
			hud.draw_colored_polygon(PackedVector2Array([at + Vector2(-6, -5), at + Vector2(6, -5), at + Vector2(0, 2)]), col)
			hud.draw_rect(Rect2(at + Vector2(-1, 1), Vector2(2, 4)), Color("202030"))
			hud.draw_rect(Rect2(at + Vector2(-4, 5), Vector2(8, 1)), Color("202030"))

# ---------- the screens (hud canvas) ----------
func screen() -> void:
	if over: return report()
	draw_fx()
	var wipe: float = 1.0 - (g.t - opened_at) / 0.6
	if wipe > 0:   # curtains part for the night
		for x in [0.0, 320.0 - 160 * wipe]: g.hud.draw_rect(Rect2(x, 0, 160 * wipe, 180), Color("802838"))
	if fever_left > 0:
		for n in 24: g.hud.draw_rect(Rect2(fmod(n * 53.0, 320.0), fmod(n * 31.0 + g.t * 60, 180.0), 2, 3), Color.from_hsv(fmod(n * 0.13 + g.t, 1.0), 0.7, 1.0))
	g.text("TIME %d" % maxi(0, ceili(left)), 6, 5)
	g.text("TONIGHT %d" % takings, 314 - ("TONIGHT %d" % takings).length() * 4, 5, Color("ffd850"))
	g.text("FEVER", 110, 5, Color("ff7040"))
	g.bar(134, 5, fever_left / FEVER_SECS if fever_left > 0 else fever, Color("ff5030") if fever_left > 0 else Color("ffc040"))
	for i in 4:
		var c = seats[i]
		var job := job_at(i)
		if job < 0: continue
		var x: float = SEATS[i]
		var y := 106.0
		g.hud.draw_circle(Vector2(x, y), 11, Color("101014"))
		g.hud.draw_circle(Vector2(x, y), 10, Color("f4f0e8") if not taken(i) else Color("a8e0a0"))
		if job == 3:
			g.hud.draw_rect(Rect2(x - 6, y - 4, 12, 8), Color("e8c040"))
			g.text("WASH", x, y + 13, Color.WHITE, 1, true)
		else:
			icon(Vector2(x, y), job, Color(c.dish[3]))
			g.hud.draw_rect(Rect2(x - 10, y + 13, 20 * c.mood, 2), Color("e04040").lerp(Color("50e060"), c.mood))
		if mini.is_empty():
			var hit := Rect2(x - 24, 70, 48, 102)
			if g.buttons.size() == g.focus and g.last_input != "touch": g.hud.draw_rect(hit, Color("ffe060"), false, 1)
			g.buttons.append({"r": hit, "a": tap.bind(i)})
	if not mini.is_empty(): job_panel()
	g.btn(Rect2(208, 3, 52, 11), "SURE?" if sure else "CLOSE UP", ask_close)   # last, so it never takes first focus
	if g.msg_t > 0: g.text(g.msg, 160, 18, Color("ffe060"), 1, true)

func job_panel() -> void:
	var kind: int = mini.kind
	var hud: Node2D = g.hud
	var dx := 76.0 if mini.seat < 2 else -76.0
	hud.draw_set_transform(Vector2(dx, 0))
	var grow := clampf((g.t - mini.at) / 0.15, 0.3, 1.0)   # the close-up swings open
	g.panel(Rect2(160 - 76 * grow, 18, 152 * grow, 86))
	var labels := ["STOP", "TAKE OUT", "SHAKE", "SCRUB"]
	g.btn(Rect2(125, 92, 70, 11), labels[kind], act)   # there from the first frame, so a quick press cannot miss it
	g.buttons[-1].r.position.x += dx   # the hit box moves with the drawing
	if grow < 1.0: return hud.draw_set_transform(Vector2.ZERO)
	var col := Color(seats[mini.seat].dish[3]) if kind < 3 else Color.WHITE
	var jolt := clampf(1.0 - (g.t - mini.jolt) / 0.18, 0.0, 1.0)
	g.text(["POUR: STOP IN THE GREEN", "COOK: TAKE IT OUT IN THE GREEN", "SHAKE IT!", "SCRUB THE PLATE!"][kind], 160, 23, Color.WHITE, 1, true)
	match kind:
		0:
			var fill: float = mini.fill
			hud.draw_rect(Rect2(138, 34, 34, 5), Color("c8c8d0"))   # tap and lever
			hud.draw_rect(Rect2(146, 36, 6, 9), Color("a0a0b0"))
			hud.draw_line(Vector2(166, 36), Vector2(174, 33), Color("803838"), 3)
			var top := 84.0 - 36.0 * fill
			hud.draw_rect(Rect2(148 + sin(g.t * 30), 45, 3, top - 45), col)   # the stream
			hud.draw_rect(Rect2(137, 47, 28, 39), Color(1, 1, 1, 0.15))
			hud.draw_rect(Rect2(139, top, 24, 36 * fill), col)
			hud.draw_rect(Rect2(139, top - 3 + sin(g.t * 14), 24, 3), Color.WHITE)   # foam
			for n in 4: hud.draw_circle(Vector2(143 + n * 5, 84 - fmod(g.t * 20 + n * 9, maxf(1.0, 36 * fill))), 1, Color(1, 1, 1, 0.7))
			hud.draw_rect(Rect2(165, 52, 5, 24), Color(1, 1, 1, 0.25))   # handle
			for y in [84.0 - 36 * 0.6, 84.0 - 36 * 0.85]: hud.draw_line(Vector2(130, y), Vector2(174, y), Color("50e060"), 1)
		1:
			var fill: float = mini.fill
			var food := Color("f0c8b0").lerp(col, clampf(fill / 0.6, 0.0, 1.0)).lerp(Color("201810"), clampf((fill - 0.85) / 0.15, 0.0, 1.0))
			hud.draw_rect(Rect2(128, 76, 56, 10), Color("585058"))   # stove
			for n in 7: hud.draw_rect(Rect2(134 + n * 6, 76 - 4 - absf(sin(g.t * 11 + n)) * 5, 3, 7), Color("ff7020") if n % 2 else Color("ffc040"))
			var toss := absf(sin(g.t * 7)) * 5
			hud.draw_rect(Rect2(132, 63, 46, 8), Color("303038"))
			hud.draw_line(Vector2(178, 66), Vector2(200, 60), Color("303038"), 4)
			for n in 3: hud.draw_circle(Vector2(143 + n * 12, 61 - toss * (1 + n % 2) * 0.6), 5, food)
			for n in 4:
				var rise := fmod(g.t * 14 + n * 7, 24.0)
				hud.draw_circle(Vector2(140 + n * 10 + sin(g.t * 3 + n) * 2, 55 - rise), 2 + rise / 10, Color(0.2, 0.2, 0.2, 0.7) if fill > 0.85 else Color(1, 1, 1, 0.45 * (1.0 - rise / 24.0)))
			hud.draw_rect(Rect2(100, 38, 6, 46), Color("101014"))   # done-ness gauge
			hud.draw_rect(Rect2(100, 84 - 46 * 0.85, 6, 46 * 0.25), Color("388848"))
			hud.draw_rect(Rect2(98, 84 - 46 * fill, 10, 2), Color.WHITE)
		2:
			var side := 1.0 if int(mini.shakes) % 2 else -1.0
			var at := Vector2(160 + side * 16 * jolt, 62 - 8 * jolt)
			hud.draw_set_transform(at + Vector2(dx, 0), side * (0.25 + 0.5 * jolt))
			hud.draw_rect(Rect2(-9, -8, 18, 24), Color("c0c8d8"))
			hud.draw_rect(Rect2(-7, -15, 14, 7), Color("e8ecf4"))
			hud.draw_rect(Rect2(-3, -20, 6, 5), Color("c0c8d8"))
			hud.draw_rect(Rect2(-9, 0, 18, 5), col)
			hud.draw_set_transform(Vector2(dx, 0))
			for n in int(5 * jolt): hud.draw_circle(at + Vector2.from_angle(n * 1.3 + mini.shakes) * (22 + n * 3), 2, col)
			for n in SHAKES: hud.draw_rect(Rect2(128 + n * 8, 87, 6, 3), col if n < mini.shakes else Color("101014"))
		3:
			hud.draw_circle(Vector2(160, 60), 25, Color("c8c8c0"))
			hud.draw_circle(Vector2(160, 60), 22, Color("f8f8f0"))
			var dirt: float = 1.0 - mini.shakes / 3.0
			for n in 6: hud.draw_circle(Vector2(160, 60) + Vector2.from_angle(n * 1.1) * (6 + n % 3 * 5), 4 * dirt, Color("8a6a40"))
			var swipe: float = sin((1.0 - jolt) * TAU * 1.5) * 16 if jolt > 0 else (mini.shakes % 2) * 20.0 - 10
			hud.draw_rect(Rect2(150 + swipe, 54, 20, 12), Color("e8c040"))
			hud.draw_rect(Rect2(150 + swipe, 66, 20, 3), Color("58a070"))
			for n in int(mini.shakes) * 3: hud.draw_circle(Vector2(140 + (n * 17) % 42, 72 - fmod(g.t * 10 + n * 6, 30.0)), 2.5, Color(0.9, 0.96, 1.0, 0.85))

	hud.draw_set_transform(Vector2.ZERO)

func report() -> void:
	var age: float = g.t - closed_at
	g.panel(Rect2(60, 30 - maxf(0.0, 0.35 - age) * 400, 200, 120))
	if age < 0.35: return
	g.text("CLOSED", 160, 40, Color("ffd850"), 2, true)
	var rows := [["GUESTS SERVED  %d", served, "ffffff"], ["WALKED OUT  %d", lost, "ffffff"], ["TAKINGS  %d", takings, "80e8a0"], ["STAFF WAGES  -%d", wages, "ff9080"], ["YOU MADE  %d", takings - wages, "ffe060"]]
	for n in rows.size():   # one line after another, numbers counting up
		var k := clampf((age - 0.35 - n * 0.35) / 0.35, 0.0, 1.0)
		if k > 0: g.text(rows[n][0] % int(rows[n][1] * k), 160, 62 + n * 12 + (4 if n == 4 else 0), Color(rows[n][2]), 1, true)
	for n in mini_(12, served):
		g.hud.draw_circle(Vector2(70 + n % 2 * 8, 144 - (n / 2) * 5 - maxf(0.0, 0.8 + n * 0.1 - age) * 120), 3, Color("ffd850"))
	g.btn(Rect2(120, 128, 80, 14), "DONE", close)

# a person drawn on the hud, for the menu and the staff shop
func portrait(id: int, at: Vector2, anim: String) -> void:
	var tex: Texture2D = g.npc_frame(id, anim, "down", int(g.t * 7 + id) % int(g.MC.ANIMS[anim]))
	g.hud.draw_texture(tex, (at - Vector2(16, 30)).round())

func menu_screen() -> void:
	g.text("SERVED %d   LOGS %d" % [g.f.served, g.f.logs], 160, 26, Color("80e8a0"), 1, true)
	for cat in 3:
		var d := dish(cat)
		var needs: Array = d[1].keys().map(func(item): return "%d %s" % [d[1][item], item.to_upper()])
		g.btn(Rect2(14, 36 + cat * 16, 292, 13), "%s: %s LV%d  +%d  %s" % [CATS[cat], d[0], level(d), price(d), " ".join(needs)], next_dish.bind(cat))
		var hop := maxf(0.0, 1.0 - (g.t - picked_at[cat]) / 0.5)
		icon(Vector2(26, 43 + cat * 16 - absf(sin(hop * PI * 2)) * 8), cat, Color(d[3]))
		if hop > 0:
			for n in 5: g.hud.draw_circle(Vector2(26, 43 + cat * 16) + Vector2.from_angle(n * TAU / 5) * (1.0 - hop) * 14, 1.5, Color("ffe060"))
	var soon: Array = []
	for cat in 3:
		for d in MENU[cat]:
			if d[2] > int(g.f.served): soon.append([d[2], d[0]])
	soon.sort()
	g.text("NEW AT %d SERVED: %s" % soon[0] if soon else "EVERY RECIPE LEARNED", 160, 87, Color("a0a8c8"), 1, true)
	g.btn(Rect2(14, 97, 144, 16), "OPEN FOR THE NIGHT", open, not g.f.today.has("shift"))
	g.btn(Rect2(162, 97, 144, 16), "HIRE STAFF", g.set_state.bind("staff"))
	var x := 36.0   # your crew waiting for opening time
	for role in STAFF:
		if rank(role) == 0: continue
		portrait(STAFF[role][3], Vector2(x, 164), "idle")
		x += 20

func staff_screen() -> void:
	g.panel(Rect2(8, 8, 304, 164))
	g.text("STAFF SHOP   COINS %d" % g.save.coins, 160, 14, Color("ffd850"), 1, true)
	g.text("THEY WORK EVERY NIGHT. WAGE %d PER LEVEL." % WAGE, 160, 26, Color("80e8a0"), 1, true)
	var does := ["POURS DRINKS", "COOKS DISHES", "SHAKES SPECIALS", "WASHES PLATES"]
	var y := 36
	for role in STAFF:
		var s: Array = STAFF[role]
		var tag := "MAX" if rank(role) >= 3 else "%s %d" % ["TRAIN" if rank(role) else "HIRE", hire_price(role)]
		g.btn(Rect2(52, y, 254, 22), "%s LV%d - %s - %s" % [s[0], rank(role), does[s[1]], tag], hire.bind(role))
		var cheering: bool = g.t - hired_at.get(role, -10.0) < 1.2
		# hired hands practise their job; the rest stand and wait
		var anim: String = "cheer" if cheering else (["water", "chop", "cheer", "harvest"][s[1]] if rank(role) else "idle")
		portrait(s[3], Vector2(30, y + 24), anim)
		if rank(role) and not cheering: tool_hud(Vector2(44, y + 14), s[1])
		y += 26
	if g.msg_t > 0: g.text(g.msg, 160, 143, Color("ffe060"), 1, true)
	g.btn(Rect2(110, 153, 100, 14), "BACK", g.set_state.bind("pub"))
	draw_fx()

func tool_hud(at: Vector2, job: int) -> void:
	var beat := int(g.t * 8) % 2
	var cols := ["e8a830", "404048", "c0c8d8", "e8c040"]
	g.hud.draw_rect(Rect2(at + [Vector2(-3, 0), Vector2(-5, 2), Vector2(-3, -beat * 4), Vector2(-5 + beat * 4, 2)][job], [Vector2(6, 7), Vector2(11, 3), Vector2(6, 9), Vector2(6, 4)][job]), Color(cols[job]))

extends "res://main.gd"
# V2: careers, seasons, farming, animals, bees, market and daily quests on top of the V1 game.

const SEASONS := ["SUMMER", "RAINY", "WINTER"]
# season multipliers for [fishing, crops, animals, honey]
const YIELD := [[1.3, 1.0, 1.0, 1.4], [0.6, 1.5, 1.0, 0.5], [1.0, 0.4, 1.4, 0.2]]
const CROPS := {"carrot": [4, 16, 2, "f08830"], "potato": [6, 24, 3, "c8a060"], "tomato": [8, 32, 3, "e84840"], "cabbage": [12, 48, 4, "80c860"]}
# price, product, days per product, amount
const ANIMALS := {"cow": [150, "milk", 1], "goat": [120, "goat milk", 1], "pig": [100, "pig", 5], "hen": [30, "egg", 1], "hive": [140, "honey", 2]}
const VALUE := {"carrot": 16, "potato": 24, "tomato": 32, "cabbage": 48, "milk": 25, "goat milk": 18, "egg": 8, "honey": 60, "wax": 15, "cheese": 55, "meat": 300, "pig": 220}
const PATHS := ["fisher", "farmer", "rancher"]
const PLOTS := 18
const CAP := 300
const FARM_STATES := ["paths", "farm", "ranch", "barn", "store"]

var f: Dictionary = {}
var fpos := Vector2(40, 120)
var seed_sel := 0
var last_clock := 0.0
var store_tab := 0

func _ready() -> void:
	if not FileAccess.file_exists(SAVE_PATH) and FileAccess.file_exists("user://save.json"):
		DirAccess.copy_absolute("user://save.json", SAVE_PATH)   # carry V1 coins and gear over
	new_farm()
	load_farm()
	super._ready()
	last_clock = save.clock
	farm_art()
	if "--test2" in OS.get_cmdline_user_args(): farm_test()
	elif "--shots2" in OS.get_cmdline_user_args(): farm_shots()

func testing() -> bool:
	return "--test2" in OS.get_cmdline_user_args() or "--shots2" in OS.get_cmdline_user_args()

func new_farm() -> void:
	var plots: Array = []
	for i in PLOTS: plots.append({"owned": false, "soil": 0, "crop": "", "age": 0.0, "wet": false, "fert": false})
	f = {"paths": [], "day": 1, "barn": {}, "plots": plots, "seeds": {}, "fert": 0, "tools": {"hoe": 30, "can": 40, "sickle": 30, "hammer": 10},
		"animals": [], "pen": 0, "flowers": 0, "guard": 0, "cheesemaker": 0, "butchery": 0, "sold": {"fisher": 0, "farmer": 0, "rancher": 0},
		"owed": 0, "earned": {"farmer": 0, "rancher": 0}, "grown": [], "kept": [], "quest": {}, "told": []}

func load_farm() -> void:
	if testing() or not FileAccess.file_exists("user://farm.json"): return
	var d = JSON.parse_string(FileAccess.get_file_as_string("user://farm.json"))
	if d is Dictionary:
		for k in d:
			if f.has(k): f[k] = d[k]
	f.day = int(f.day)

func write_save() -> void:
	if testing(): return
	super.write_save()
	var file := FileAccess.open("user://farm.json", FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(f))

# ---------- calendar ----------
func season() -> int: return ((int(f.day) - 1) / 7) % 3

func mult(kind: int) -> float: return YIELD[season()][kind]

func clock_text() -> String:
	var mins := int(save.clock * 24 * 60)
	return "%02d:%02d" % [mins / 60, mins % 60]

func new_day() -> void:
	f.day = int(f.day) + 1
	f.sold = {"fisher": 0, "farmer": 0, "rancher": 0}
	var rain := season() == 1
	for p in f.plots:
		if p.crop != "":
			if p.wet or rain: p.age = float(p.age) + (0.5 if season() == 2 else 1.0)
			p.wet = rain
	for a in f.animals:
		if a.fed:
			a.days = int(a.days) + 1
		a.fed = a.kind == "hive" and int(f.flowers) > 0
	if int(f.owed) > 0:
		var pay_now := mini(CAP, int(f.owed))
		f.owed = int(f.owed) - pay_now
		save.coins += pay_now
		f.sold.fisher = pay_now
	new_quest()
	say("DAY %d. %s." % [f.day, SEASONS[season()]])
	write_save()

func sleep() -> void:
	var was_night := night() > 0.4
	super.sleep()
	if was_night and save.clock < 0.5:
		new_day()
		last_clock = save.clock

# ---------- careers, hidden progress ----------
func has_path(p: String) -> bool: return p in f.paths

func progress(p: String) -> float:
	var parts: Array
	if p == "fisher":
		var ups := 0
		for u in UPS: ups += save[u[0]]
		parts = [save.level / 5.0, save.aqua.size() / 8.0, ups / 37.0]
	elif p == "farmer":
		var worn := 0
		for k in f.tools: worn += 1 if f.tools[k] > 0 else 0
		parts = [f.grown.size() / 4.0, f.earned.farmer / 3000.0, worn / 4.0 * minf(1.0, f.grown.size() / 2.0)]
	else:
		parts = [f.kept.size() / 5.0, f.earned.rancher / 3000.0, float(f.cheesemaker)]
	return (minf(1, parts[0]) + minf(1, parts[1]) + minf(1, parts[2])) / 3.0

# a new way of life is offered once any career you have is half way
func offer() -> String:
	if f.paths.is_empty() or not f.paths.any(func(p): return progress(p) >= 0.5 or (f.paths.size() == 2 and progress(f.paths[-1]) >= 0.5)): return ""
	if f.paths.size() == 2 and progress(f.paths[-1]) < 0.5: return ""
	for p in PATHS:
		if not has_path(p): return p
	return ""

func add_path(p: String, bees := false) -> void:
	if not has_path(p): f.paths.append(p)
	if p == "farmer":
		for i in 8: f.plots[i].owned = true
		f.seeds["carrot"] = int(f.seeds.get("carrot", 0)) + 6
		f.seeds["tomato"] = int(f.seeds.get("tomato", 0)) + 3
	elif p == "rancher":
		f.pen = maxi(1, int(f.pen))
		if bees:
			f.flowers = maxi(3, int(f.flowers))
			for i in 2: add_animal("hive")
		else:
			for i in 2: add_animal("cow")
			for i in 3: add_animal("hen")
	if p != "fisher": save.tut = -1
	new_quest()
	write_save()

func add_animal(kind: String) -> void:
	f.animals.append({"kind": kind, "fed": true, "days": 0})
	if not kind in f.kept: f.kept.append(kind)

func go_dive() -> void:
	if not has_path("fisher"): return say("YOU OWN NO NET OR BOAT YET.")
	super.go_dive()

func max_air() -> float: return super.max_air() * (0.75 if season() == 2 else 1.0)

func dive_step(dt: float) -> void:
	if season() == 1: pos.x = clampf(pos.x + sin(t * 0.7) * 22 * dt, 8, WW - 8)   # storm current
	super.dive_step(dt)

# fishing money follows the season and the daily market limit
func market(path: String, coins: int) -> int:
	var room_left := maxi(0, CAP - int(f.sold[path]))
	var paid := mini(coins, room_left)
	f.sold[path] = int(f.sold[path]) + paid
	if coins > paid:
		f.owed = int(f.owed) + coins - paid
		say("MARKET FULL. THE REST IS PAID TOMORROW.")
	return paid

func adjust_catch(before: int) -> void:
	var gain: int = save.coins - before
	if gain <= 0: return
	save.coins = before + market("fisher", int(round(gain * mult(0))))

func surface() -> void:
	var before: int = save.coins
	super.surface()
	adjust_catch(before)

func drop_in(c: int) -> void:
	var before: int = save.coins
	super.drop_in(c)
	adjust_catch(before)

# ---------- farming ----------
func plot_rect(i: int) -> Rect2: return Rect2(52 + (i % 6) * 36, 52 + (i / 6) * 34, 30, 28)

func plot_here() -> int:
	for i in PLOTS:
		if plot_rect(i).grow(3).has_point(fpos): return i
	return -1

func seed_name() -> String: return CROPS.keys()[seed_sel]

func ripe(p: Dictionary) -> bool: return p.crop != "" and float(p.age) >= CROPS[p.crop][2]

func wear(tool: String) -> bool:
	if int(f.tools[tool]) <= 0:
		say("YOUR %s IS BROKEN. REPAIR IT IN THE STORE." % tool.to_upper())
		play("bad")
		return false
	f.tools[tool] = int(f.tools[tool]) - 1
	return true

func field_action() -> String:
	var i := plot_here()
	if i < 0: return ""
	var p: Dictionary = f.plots[i]
	if not p.owned: return "BUY LAND $60"
	if int(p.soil) == 0: return "DIG (HOE)"
	if p.crop == "": return "PLANT %s (%d)" % [seed_name().to_upper(), f.seeds.get(seed_name(), 0)]
	if ripe(p): return "HARVEST"
	if not p.wet: return "WATER"
	if not p.fert and int(f.fert) > 0: return "FERTILISE (%d)" % f.fert
	return ""

func tend() -> void:
	var what := field_action()
	if what == "": return
	var p: Dictionary = f.plots[plot_here()]
	if what.begins_with("BUY"):
		if save.coins < 60: return say("LAND COSTS 60.")
		save.coins -= 60
		p.owned = true
		play("coin")
	elif what.begins_with("DIG"):
		if wear("hoe"): p.soil = 1
	elif what.begins_with("PLANT"):
		if int(f.seeds.get(seed_name(), 0)) <= 0: return say("NO SEEDS. BUY THEM IN THE STORE.")
		f.seeds[seed_name()] = int(f.seeds[seed_name()]) - 1
		p.crop = seed_name()
		p.age = 0.0
		p.wet = season() == 1
		p.fert = false
	elif what == "WATER":
		if wear("can"): p.wet = true
	elif what == "HARVEST":
		if not wear("sickle"): return
		var n := stock(p.crop, maxi(1, int(round((1.5 if p.fert else 1.0) * mult(1)))))
		if not p.crop in f.grown: f.grown.append(p.crop)
		say("+%d %s" % [n, p.crop.to_upper()])
		p.crop = ""
		p.soil = 0
		play("win")
	else:
		f.fert = int(f.fert) - 1
		p.fert = true
	play("click")
	write_save()

func stock(item: String, n: int) -> int:
	f.barn[item] = int(f.barn.get(item, 0)) + n
	return n

func have(item: String) -> int: return int(f.barn.get(item, 0))

func sell(item: String) -> void:
	if have(item) <= 0: return
	var path := "farmer" if CROPS.has(item) else "rancher"
	if int(f.sold[path]) + VALUE[item] > CAP and int(f.sold[path]) > 0: return say("THE MARKET HAS ENOUGH FOR TODAY. KEEP IT.")
	f.barn[item] = have(item) - 1
	f.sold[path] = int(f.sold[path]) + VALUE[item]
	f.earned[path] = int(f.earned[path]) + VALUE[item]
	save.coins += VALUE[item]
	play("coin")
	write_save()

# ---------- animals ----------
func feed_all() -> void:
	var fed := 0
	var short := 0
	for a in f.animals:
		if a.fed or a.kind == "hive": continue
		var food := ""
		for c in CROPS:
			if have(c) > 0:
				food = c
				break
		if food != "": f.barn[food] = have(food) - 1
		elif save.coins >= 4: save.coins -= 4
		else:
			short += 1
			continue
		a.fed = true
		fed += 1
	say("FED %d ANIMALS." % fed if short == 0 else "NOT ENOUGH FOOD FOR %d." % short)
	play("click")
	write_save()

func ready_count() -> int:
	return f.animals.filter(func(a): return a.kind != "pig" and int(a.days) >= ANIMALS[a.kind][2]).size()

func collect() -> void:
	var n := 0
	for a in f.animals:
		if a.kind == "pig" or int(a.days) < ANIMALS[a.kind][2]: continue
		a.days = 0
		var amount := 1
		var bonus_amount := mult(3 if a.kind == "hive" else 2) - 1.0
		if a.kind == "hive":
			if season() == 1 and int(f.guard) == 0: bonus_amount -= 0.3
			bonus_amount += minf(0.5, int(f.flowers) * 0.08) - 0.25
			if randf() < 0.6: stock("wax", 1)
		if bonus_amount > 0 and randf() < bonus_amount: amount = 2
		elif bonus_amount < 0 and randf() < -bonus_amount: amount = 0
		n += stock(ANIMALS[a.kind][1], amount)
	say("COLLECTED %d." % n)
	play("win")
	write_save()

func grown_pig() -> int:
	for i in f.animals.size():
		if f.animals[i].kind == "pig" and int(f.animals[i].days) >= 5: return i
	return -1

# sold live to the barn, or processed if you own the butchery
func part_pig(process: bool) -> void:
	var i := grown_pig()
	if i < 0: return
	f.animals.remove_at(i)
	stock("meat" if process else "pig", 1)
	play("coin")
	write_save()

func make_cheese() -> void:
	if have("milk") <= 0: return
	f.barn["milk"] = have("milk") - 1
	stock("cheese", 1)
	play("net")
	write_save()

# ---------- quests ----------
func new_quest() -> void:
	var pool: Array = []
	if has_path("farmer"): pool += ["carrot", "potato", "tomato"]
	if has_path("rancher"):
		if "hive" in f.kept: pool.append("honey")
		if "cow" in f.kept: pool += ["milk", "egg"]
	if pool.is_empty():
		f.quest = {}
		return
	var item: String = pool.pick_random()
	var n := randi_range(2, 4)
	f.quest = {"item": item, "n": n, "pay": int(VALUE[item] * n * 1.5), "who": randi() % BUYERS.size()}

func deliver() -> void:
	var q: Dictionary = f.quest
	if q.is_empty(): return
	if have(q.item) < int(q.n): return say("YOU NEED %d %s." % [q.n, q.item.to_upper()])
	f.barn[q.item] = have(q.item) - int(q.n)
	save.coins += int(q.pay)
	f.earned["farmer" if CROPS.has(q.item) else "rancher"] += int(q.pay)
	say("%s: WONDERFUL! +%d" % [BUYERS[int(q.who)], q.pay])
	f.quest = {}
	play("win")
	write_save()

# ---------- store ----------
func store_items() -> Array:
	var list: Array = []
	if store_tab == 0 and has_path("farmer"):
		for c in CROPS: list.append(["%s SEEDS X3 (%d)" % [c.to_upper(), f.seeds.get(c, 0)], CROPS[c][0] * 3, func(): f.seeds[c] = int(f.seeds.get(c, 0)) + 3])
		list.append(["FERTILISER X5 (%d)" % f.fert, 30, func(): f.fert = int(f.fert) + 5])
	elif store_tab == 1 and has_path("rancher"):
		for a in ANIMALS:
			list.append(["%s (%d)" % [a.to_upper() if a != "hive" else "BEE COLONY + QUEEN", f.animals.filter(func(x): return x.kind == a).size()], ANIMALS[a][0],
				func():
					if f.animals.size() >= int(f.pen) * 8: return false
					add_animal(a)])
		list.append(["FLOWER SEEDS (%d)" % f.flowers, 20, func(): f.flowers = int(f.flowers) + 1])
		list.append(["HIVE GUARD" + (" - OWNED" if f.guard else ""), 90, func():
			if f.guard: return false
			f.guard = 1])
		list.append(["BIGGER PEN (%d)" % f.pen, 120, func(): f.pen = int(f.pen) + 1])
		list.append(["CHEESE MAKER" + (" - OWNED" if f.cheesemaker else ""), 500, func():
			if f.cheesemaker: return false
			f.cheesemaker = 1])
		list.append(["MEAT ROOM" + (" - OWNED" if f.butchery else ""), 200, func():
			if f.butchery: return false
			f.butchery = 1])
	elif store_tab == 2:
		for k in f.tools: list.append(["REPAIR %s (%d LEFT)" % [k.to_upper(), f.tools[k]], 20, func(): f.tools[k] = 40 if k == "can" else 30])
	return list

func buy_item(entry: Array) -> void:
	if save.coins < entry[1]:
		play("bad")
		return say("IT COSTS %d COINS." % entry[1])
	if entry[2].call() is bool: return say("YOU CANNOT TAKE ANY MORE OF THAT.")
	save.coins -= entry[1]
	play("coin")
	write_save()

# ---------- loop and drawing ----------
func set_state(s: String) -> void:
	if s == "shore" and f.paths.is_empty(): s = "paths"
	super.set_state(s)

func _process(delta: float) -> void:
	super._process(delta)
	if state == "farm":
		save.clock = fposmod(save.clock + delta / DAY_SECONDS, 1.0)
		var d := input_dir()
		if d.length() > 0.2:
			hdir = facing(d)
			hstep += delta
			fpos = (fpos + d * 70 * delta).clamp(Vector2(14, 48), Vector2(306, 150))
		else: hstep = 0.0
	if save.clock < last_clock - 0.5: new_day()
	last_clock = save.clock
	var o := offer()
	if o != "" and not o in f.told and state == "shore":
		f.told.append(o)
		say({"fisher": "A NEIGHBOUR: MY OLD BOAT IS JUST SITTING THERE...", "farmer": "A NEIGHBOUR: MY FIELD IS GOING TO WEEDS, IF YOU EVER WANT IT.", "rancher": "A NEIGHBOUR: MY BARN STANDS EMPTY THESE DAYS..."}[o])

func farm_art() -> void:
	tex.cow = sprite([".......ww.....", "..wwwwwwkww...", ".wkkwwwwwwpp..", "wwkkwwkkwwwk..", "wwwwwwkkwww...", ".wwwwwwwww....", ".k.k....k.k..."], {"w": "f0ece0", "k": "282430", "p": "f0a0a0"})
	tex.goat = sprite(["........h.h..", ".......ggg...", "..gggggggkg..", ".gggggggggg..", ".gggggggg....", "..k.k..k.k..."], {"g": "c8c0b0", "k": "383038", "h": "807060"})
	tex.pig = sprite([".........pp..", "..ppppppppkp.", ".ppppppppppqq", ".pppppppppp..", "..q.q...q.q.."], {"p": "f0a0a8", "q": "c87880", "k": "301820"})
	tex.hen = sprite(["....r....", "...wwk...", "w..wwwy..", "wwwwww...", ".wwww....", "..y.y...."], {"w": "f8f4e8", "r": "e04040", "y": "f0b030", "k": "201018"})
	tex.hive = sprite(["...yyyy...", "..yYYYYy..", ".yyyyyyyy.", ".yYYYYYYy.", "yyyyyyyyyy", "yYYYkkYYYy", "yyyykkyyyy"], {"y": "e8b040", "Y": "b87820", "k": "302010"})

func _draw() -> void:
	if not state in FARM_STATES:
		super._draw()
		return
	draw_set_transform(Vector2.ZERO)
	draw_cam = Vector2.ZERO
	var grass := Color(["5a9c48", "3c8454", "c8d4dc"][season()])
	draw_rect(Rect2(0, 0, W, H), grass)
	for i in 220:
		var at := Vector2((i * 73) % W, (i * 131) % H)
		draw_rect(Rect2(at, Vector2(1, 3)), grass.darkened(0.2))
	for x in range(8, W, 24):
		draw_rect(Rect2(x, 34, 4, 14), Color("6b3f22"))
		draw_rect(Rect2(x, 38, 24, 3), Color("8a5a30"))
	if state == "farm":
		for i in PLOTS:
			var p: Dictionary = f.plots[i]
			var r := plot_rect(i)
			if not p.owned:
				draw_rect(r, Color(1, 1, 1, 0.25), false, 1)
				continue
			draw_rect(r.grow(1), Color("4a2c18"))
			draw_rect(r, Color("8a5c34") if int(p.soil) == 0 else (Color("4c3020") if p.wet else Color("6e4828")))
			if int(p.soil) == 1:
				for row in range(4, 28, 7): draw_rect(Rect2(r.position + Vector2(1, row), Vector2(28, 1)), Color(0, 0, 0, 0.3))
			if p.crop != "":
				var grow := clampf(float(p.age) / CROPS[p.crop][2], 0.15, 1.0)
				for k in 4:
					var at := r.position + Vector2(8 + (k % 2) * 14, 10 + (k / 2) * 12)
					draw_rect(Rect2(at - Vector2(1, 6 * grow), Vector2(2, 6 * grow)), Color("2c6c30"))
					draw_circle(at - Vector2(0, 6 * grow), 1.5 + 2.5 * grow, Color(CROPS[p.crop][3]) if ripe(p) else Color("58a848"))
				if p.fert: draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(3, 3)), Color("f8e858"))
		walker(6, fpos, hdir, hstep > 0)
	elif state == "ranch":
		for i in mini(f.animals.size(), 40):
			var a: Dictionary = f.animals[i]
			var tx: Texture2D = tex[a.kind]
			var at := Vector2(24 + (i % 10) * 29, 62 + (i / 10) * 20 + sin(t * 2 + i) * 1.5)
			draw_texture(tx, (at - tx.get_size() / 2).round())
			if a.kind == "hive":
				draw_rect(Rect2(at + Vector2(-8, 8), Vector2(16, 2)), INK)
				draw_rect(Rect2(at + Vector2(-8, 8), Vector2(16 * minf(1.0, int(a.days) / 2.0), 2)), Color("ffc820"))
			elif not a.fed: draw_rect(Rect2(at + Vector2(7, -9), Vector2(2, 5)), Color("ff5050"))
		for i in mini(int(f.flowers), 20):
			draw_circle(Vector2(20 + i * 15, 140), 3, Color("f86890") if i % 2 else Color("f8e858"))

func top_bar() -> void:
	panel(Rect2(3, 3, 104, 20), Color("1a2038"))
	text("%s DAY %d" % [SEASONS[season()], ((int(f.day) - 1) % 7) + 1], 7, 6, Color("ffe060"))
	text("%s   $%d" % [clock_text(), save.coins], 7, 15)

func draw_screen() -> void:
	match state:
		"paths":
			panel(Rect2(20, 10, 280, 160))
			var adding: bool = not f.paths.is_empty()
			var o := offer()
			text("A NEW WAY OF LIFE" if adding else "HOW WILL YOU LIVE?", 160, 17, Color("ffd850"), 2, true)
			var choices := [["fisher", "FISHER - BOAT, NET, SPEARGUN", false], ["farmer", "FARMER - A FIELD AND SEEDS", false], ["rancher", "RANCHER - COWS AND HENS", false], ["rancher", "RANCHER - BEES AND FLOWERS", true]]
			var y := 40
			for c in choices:
				if adding and c[0] != o: continue
				btn(Rect2(50, y, 220, 20), c[1], func():
					add_path(c[0], c[2])
					set_state("shore"))
				y += 26
			if adding: btn(Rect2(130, 148, 60, 14), "NOT NOW", func(): set_state("shore"))
		"farm", "ranch", "barn", "store":
			top_bar()
			var tabs := [["FIELD", "farm"], ["ANIMALS", "ranch"], ["BARN", "barn"], ["STORE", "store"], ["TOWN", "shore"]]
			for i in tabs.size():
				btn(Rect2(112 + i * 41, 5, 38, 14), tabs[i][0], set_state.bind(tabs[i][1]), state == tabs[i][1])
			if state == "farm":
				if not has_path("farmer"): text("NO FIELD YET.", 160, 90, Color.WHITE, 1, true)
				else:
					btn(Rect2(6, 160, 96, 14), "SEED: " + seed_name().to_upper(), func(): seed_sel = (seed_sel + 1) % CROPS.size())
					if field_action() != "": btn(Rect2(108, 160, 130, 14), field_action(), tend)
					text("HOE %d CAN %d" % [f.tools.hoe, f.tools.can], 280, 162, Color.WHITE, 1, true)
					text("SICKLE %d" % f.tools.sickle, 280, 171, Color.WHITE, 1, true)
			elif state == "ranch":
				if not has_path("rancher"): text("NO ANIMALS YET.", 160, 90, Color.WHITE, 1, true)
				else:
					btn(Rect2(8, 148, 72, 14), "FEED ALL", feed_all)
					btn(Rect2(84, 148, 88, 14), "COLLECT (%d)" % ready_count(), collect)
					if grown_pig() >= 0:
						btn(Rect2(176, 148, 66, 14), "SELL PIG", part_pig.bind(false))
						if f.butchery: btn(Rect2(246, 148, 68, 14), "PROCESS PIG", part_pig.bind(true))
					if f.cheesemaker: btn(Rect2(8, 164, 100, 13), "MAKE CHEESE", make_cheese)
			elif state == "barn":
				panel(Rect2(8, 28, 304, 148))
				var row := 0
				for item in VALUE:
					if have(item) <= 0: continue
					btn(Rect2(14 + (row % 2) * 148, 34 + (row / 2) * 17, 144, 14), "SELL %s X%d $%d" % [item.to_upper(), have(item), VALUE[item]], sell.bind(item))
					row += 1
				if row == 0: text("THE BARN IS EMPTY.", 160, 60, Color.WHITE, 1, true)
				var q: Dictionary = f.quest
				if not q.is_empty():
					text("%s WANTS %d %s. PAYS %d." % [BUYERS[int(q.who)], q.n, q.item.to_upper(), q.pay], 160, 142, Color("ffe060"), 1, true)
					btn(Rect2(115, 153, 90, 14), "DELIVER", deliver)
				else: text("NO REQUESTS LEFT TODAY.", 160, 148, Color("a8c0e0"), 1, true)
			else:
				panel(Rect2(8, 28, 304, 148))
				for i in 3: btn(Rect2(14 + i * 100, 32, 92, 13), ["SEEDS", "ANIMALS", "REPAIRS"][i], func(): store_tab = i, store_tab == i)
				var items := store_items()
				for i in items.size():
					btn(Rect2(14 + (i % 2) * 148, 50 + (i / 2) * 20, 144, 16), "%s $%d" % [items[i][0], items[i][1]], buy_item.bind(items[i]))
			if msg_t > 0:
				panel(Rect2(20, 27, 280, 13), Color("1a2038"))
				text(msg, 160, 31, Color("ffe060"), 1, true)
		_:
			super.draw_screen()
			if state == "shore":
				panel(Rect2(3, 3, 110, 30), Color("1a2038"))
				text("%s DAY %d" % [SEASONS[season()], ((int(f.day) - 1) % 7) + 1], 7, 6, Color("ffe060"))
				text("%s   $%d" % [clock_text(), save.coins], 7, 15)
				text("F / Y: MY LAND", 7, 24, Color("a8c0e0"))
				btn(Rect2(228, 4, 44, 13), "MY LAND", func(): set_state("farm"))
				if offer() != "": btn(Rect2(228, 20, 88, 13), "AN OFFER...", func(): set_state("paths"))
	if state in ["shore", "farm", "dive"]: weather()

func weather() -> void:
	if season() == 1:
		for i in 60:
			var at := Vector2(fmod(i * 53.0 - t * 40, W), fmod(i * 97.0 + t * 190, H))
			if state != "dive" or pos.y < 60: hud.draw_line(at, at + Vector2(-1, 5), Color(0.7, 0.85, 1.0, 0.5), 1)
	elif season() == 2:
		for i in 45:
			var at := Vector2(fmod(i * 71.0 + sin(t + i) * 9, W), fmod(i * 89.0 + t * 24, H))
			hud.draw_rect(Rect2(at, Vector2(2, 2)), Color(1, 1, 1, 0.7))

func _input(ev: InputEvent) -> void:
	if state == "shore":
		if (ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_F) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_Y):
			return set_state("farm")
	if state == "farm":
		if ev is InputEventScreenTouch:
			last_input = "touch"
			if ev.pressed:
				touch_move = ev.index
				touch_from = ev.position
				touch_vec = Vector2.ZERO
			elif ev.index == touch_move: touch_move = -1
			return
		if ev is InputEventScreenDrag:
			if ev.index == touch_move: touch_vec = ev.position - touch_from
			return
		if ev is InputEventKey and ev.pressed and not ev.echo:
			last_input = "key"
			if ev.physical_keycode in [KEY_E, KEY_SPACE, KEY_ENTER]: tend()
			elif ev.physical_keycode == KEY_Q: seed_sel = (seed_sel + 1) % CROPS.size()
			elif ev.physical_keycode == KEY_ESCAPE: set_state("shore")
			return
		if ev is InputEventJoypadButton and ev.pressed:
			last_input = "pad"
			if ev.button_index == JOY_BUTTON_A: tend()
			elif ev.button_index == JOY_BUTTON_X: seed_sel = (seed_sel + 1) % CROPS.size()
			elif ev.button_index == JOY_BUTTON_B: set_state("shore")
			elif ev.button_index == JOY_BUTTON_RIGHT_SHOULDER: set_state("ranch")
			elif ev.button_index == JOY_BUTTON_Y: set_state("barn")
			return
		if ev is InputEventJoypadMotion: return
	elif state in FARM_STATES and ((ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_B)):
		return set_state("shore" if state == "paths" else "farm")
	super._input(ev)

# ---------- checks ----------
func farm_test() -> void:
	new_farm()
	save.tut = -1
	var ok := true
	add_path("farmer")
	ok = ok and f.plots[0].owned and not f.plots[9].owned and offer() == ""
	fpos = plot_rect(0).get_center()
	f.day = 1
	for i in 3: tend()
	ok = ok and f.plots[0].crop == "carrot" and f.plots[0].wet
	new_day(); f.plots[0].wet = true; new_day()
	ok = ok and ripe(f.plots[0])
	tend(); ok = ok and have("carrot") == 1
	f.barn["carrot"] = 40
	save.coins = 0; f.sold.farmer = 0
	for i in 30: sell("carrot")
	ok = ok and save.coins == 288 and have("carrot") == 22
	f.quest = {"item": "carrot", "n": 2, "pay": 48, "who": 0}; deliver()
	ok = ok and save.coins == 336 and have("carrot") == 20
	add_path("rancher")
	ok = ok and f.animals.size() == 5
	for a in f.animals: a.fed = false
	feed_all(); new_day(); ok = ok and ready_count() == 5
	f.day = 1; collect(); ok = ok and have("milk") >= 2 and have("egg") >= 3
	f.barn["milk"] = 1; make_cheese(); ok = ok and have("cheese") == 1
	add_animal("pig"); f.animals[-1].days = 5; part_pig(false); ok = ok and have("pig") == 1
	f.sold.fisher = 290; f.owed = 0
	ok = ok and market("fisher", 50) == 10 and f.owed == 40
	new_farm(); add_path("farmer"); f.grown = CROPS.keys(); f.earned.farmer = 3000
	ok = ok and progress("farmer") >= 0.5 and offer() == "fisher"
	f.tools.hoe = 0; ok = ok and not wear("hoe")
	ok = ok and field_action() != null
	for s in FARM_STATES:
		set_state(s)
		await get_tree().process_frame
	print("SELFTEST2 ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)

func farm_shots() -> void:
	new_farm()
	save.tut = -1
	save.seen = true
	add_path("farmer")
	add_path("rancher")
	for i in 8:
		f.plots[i].soil = 1
		f.plots[i].crop = CROPS.keys()[i % 4]
		f.plots[i].age = float(i % 5)
	for k in ["pig", "goat", "hive", "hive"]: add_animal(k)
	f.flowers = 8
	f.barn = {"carrot": 5, "milk": 3, "egg": 6, "honey": 2}
	save.clock = 0.45
	save.coins = 420
	for s in ["paths", "farm", "ranch", "barn", "store", "shore"]:
		if s == "paths": f.paths = []
		else: f.paths = ["farmer", "rancher"]
		set_state(s)
		store_tab = 1
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shot_%s.png" % s)
	get_tree().quit()

extends "res://main.gd"
# Careers, seasons, farming, animals, bees, market, quests, tutorials and save files on top of main.gd.

const SEASONS := ["SUMMER", "RAINY", "WINTER"]
# season multipliers for [fishing, crops, animals, honey]
const YIELD := [[1.3, 1.0, 1.0, 1.4], [0.6, 1.5, 1.0, 0.5], [1.0, 0.4, 1.4, 0.2]]
const CROPS := {"carrot": [4, 16, 2, "f08830"], "potato": [6, 24, 3, "c8a060"], "tomato": [8, 32, 3, "e84840"], "cabbage": [12, 48, 4, "80c860"]}
# price, product, days per product
const ANIMALS := {"cow": [150, "milk", 1], "goat": [120, "goat milk", 1], "pig": [100, "pig", 5], "hen": [30, "egg", 1], "hive": [140, "honey", 2]}
const VALUE := {"carrot": 16, "potato": 24, "tomato": 32, "cabbage": 48, "milk": 25, "goat milk": 18, "egg": 8, "honey": 60, "wax": 15, "cheese": 55, "meat": 300, "pig": 220}
const PATHS := ["fisher", "farmer", "rancher"]
const PLOTS := 18
const CAP := 300
const PEN := Rect2(850, -160, 140, 90)
const BARN_DOOR := Vector2(890, -10)
const FARM_GATE := Vector2(788, -12)

var f: Dictionary = {}
var seed_sel := 0
var last_clock := 0.0
var store_tab := 0
var slot := 1
var doomed := 0
var help_tab := 0
var help_from := "menu"
const GUIDES := ["TRAIL", "ARROW", "BEACON"]
const HELP := [
	["CIRCLE FISH AND FINDS WITH YOUR NET.","FISH AND TREASURE HAVE SEPARATE NETS.","NET GETTING FULL? CALL HELP FOR 10 (H / Y).","TOO HEAVY AND NO HELP? CUT, OR YOU SINK.","SWIM TO THE TOP TO KEEP YOUR HAUL.","SELL, THEN BUY NETS, GEAR AND GUNS."],
	["THE FIELD IS UP THE LANE BY YOUR HOUSE.","DIG, PLANT, WATER, THEN HARVEST (E / A).","Q / X CHANGES THE SEED IN YOUR HAND.","WATER DAILY. RAIN DOES IT FOR YOU.","SEEDS: SEED SHOP. REPAIRS: BLACKSMITH.","SELL OR KEEP YOUR CROPS IN THE BARN."],
	["YOUR PEN IS UP THE LANE BY YOUR HOUSE.","FEED DAILY, THEN COLLECT MILK AND EGGS.","BEES NEED FLOWERS. HONEY TAKES 2 DAYS.","ANIMALS AND FEED: THE ANIMAL DEALER.","GROWN PIGS GO TO THE BUTCHER.","SELL OR KEEP PRODUCE IN THE BARN."]]

func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	if FileAccess.file_exists("user://slot.txt"): slot = clampi(int(FileAccess.get_file_as_string("user://slot.txt")), 1, 3)
	SAVE_PATH = save_file(slot)
	# the short-lived separate V2 kept its coins in save2.json
	if FileAccess.file_exists("user://save2.json") and not testing():
		DirAccess.copy_absolute("user://save2.json", "user://save.json")
		DirAccess.remove_absolute("user://save2.json")
	new_farm()
	load_farm()
	if testing():
		f.paths = ["fisher"]
		f.guide = -1
	if "--test" in args: f.day = 15   # winter pays fish at the base rate the old checks expect
	farm_art()
	super._ready()
	if f.paths.is_empty() and save.dives > 0:   # players from before careers were fishers
		f.paths = ["fisher"]
		f.career = "fisher"
	show_goal = has_path("fisher")
	last_clock = save.clock
	if "--test2" in args: farm_test()
	elif "--shots2" in args: farm_shots()

func testing() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--test") or a.begins_with("--shots") or a == "--sheet": return true
	return false

# ---------- save files ----------
func save_file(n: int) -> String: return "user://save.json" if n == 1 else "user://save_%d.json" % n
func farm_file(n: int) -> String: return "user://farm.json" if n == 1 else "user://farm_%d.json" % n

func new_farm() -> void:
	var plots: Array = []
	for i in PLOTS: plots.append({"owned": false, "soil": 0, "crop": "", "age": 0.0, "wet": false, "fert": false})
	f = {"paths": [], "day": 1, "barn": {}, "plots": plots, "seeds": {}, "fert": 0, "tools": {"hoe": 30, "can": 40, "sickle": 30, "hammer": 10},
		"animals": [], "pen": 0, "flowers": 0, "guard": 0, "cheesemaker": 0, "butchery": 0, "sold": {"fisher": 0, "farmer": 0, "rancher": 0},
		"owed": 0, "arrow": 0, "feed": 0, "earned": {"farmer": 0, "rancher": 0}, "grown": [], "kept": [], "quest": {}, "told": [], "guide": -1, "career": ""}

func load_farm() -> void:
	if testing() or not FileAccess.file_exists(farm_file(slot)): return
	var d = JSON.parse_string(FileAccess.get_file_as_string(farm_file(slot)))
	if d is Dictionary:
		for k in d:
			if f.has(k): f[k] = d[k]
	f.day = int(f.day)
	f.guide = int(f.guide)
	f.arrow = int(f.arrow)
	f.feed = int(f.feed)

func write_save() -> void:
	if testing(): return
	super.write_save()
	var file := FileAccess.open(farm_file(slot), FileAccess.WRITE)
	if file: file.store_string(JSON.stringify(f))

func use_slot(n: int) -> void:
	write_save()
	FileAccess.open("user://slot.txt", FileAccess.WRITE).store_string(str(n))
	get_tree().reload_current_scene()

func delete_slot(n: int) -> void:
	if doomed != n:
		doomed = n
		return
	for path in [save_file(n), farm_file(n)]:
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	doomed = 0
	if n == slot: get_tree().reload_current_scene()   # the old data is still in memory

func slot_text(n: int) -> String:
	if not FileAccess.file_exists(save_file(n)): return "SLOT %d - EMPTY" % n
	var a = JSON.parse_string(FileAccess.get_file_as_string(save_file(n)))
	var b = JSON.parse_string(FileAccess.get_file_as_string(farm_file(n))) if FileAccess.file_exists(farm_file(n)) else null
	var day := int(b.get("day", 1)) if b is Dictionary else 1
	var job: String = str(b.get("career", "")).to_upper() if b is Dictionary else ""
	return "SLOT %d - DAY %d  $%d  %s" % [n, day, int(a.get("coins", 0)) if a is Dictionary else 0, job]

# ---------- calendar ----------
func season() -> int: return ((int(f.day) - 1) / 7) % 3
func mult(kind: int) -> float: return YIELD[season()][kind]

func clock_text() -> String:
	var mins := int(save.clock * 24 * 60)
	return "%02d:%02d" % [mins / 60, mins % 60]

# a day runs from 06:00 to 06:00
func new_day() -> void:
	f.day = int(f.day) + 1
	f.sold = {"fisher": 0, "farmer": 0, "rancher": 0}
	var rain := season() == 1
	for p in f.plots:
		if p.crop != "":
			if p.wet or rain: p.age = float(p.age) + (0.5 if season() == 2 else 1.0)
			p.wet = rain
	for a in f.animals:
		if a.fed: a.days = int(a.days) + 1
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
	var before: float = save.clock
	super.sleep()
	if was_night and (before < 0.25 or before > 0.5): new_day()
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

# a new way of life is offered once the latest career is half way
func offer() -> String:
	if f.paths.is_empty() or progress(f.paths[-1]) < 0.5: return ""
	for p in PATHS:
		if not has_path(p): return p
	return ""

func add_path(p: String, bees := false) -> void:
	if f.paths.is_empty():
		f.career = p
		f.guide = 0
	if not has_path(p): f.paths.append(p)
	show_goal = has_path("fisher")
	if p == "farmer":
		for i in 8: f.plots[i].owned = true
		f.seeds["carrot"] = int(f.seeds.get("carrot", 0)) + 6
		f.seeds["tomato"] = int(f.seeds.get("tomato", 0)) + 3
	elif p == "rancher":
		f.pen = maxi(1, int(f.pen))
		f.feed = int(f.feed) + 10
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

func market(path: String, coins: int) -> int:
	var paid := mini(coins, maxi(0, CAP - int(f.sold[path])))
	f.sold[path] = int(f.sold[path]) + paid
	if coins > paid:
		f.owed = int(f.owed) + coins - paid
		say("MARKET FULL. THE REST IS PAID TOMORROW.")
	return paid

func adjust_catch(before: int) -> void:
	var gain: int = save.coins - before
	if gain > 0: save.coins = before + market("fisher", int(round(gain * mult(0))))

func surface() -> void:
	var before: int = save.coins
	super.surface()
	adjust_catch(before)

func drop_in(c: int) -> void:
	var before: int = save.coins
	super.drop_in(c)
	adjust_catch(before)

# ---------- the farm, up the path behind your house ----------
func plot_rect(i: int) -> Rect2: return Rect2(610 + (i % 6) * 36, -150 + (i / 6) * 34, 30, 28)

func plot_here() -> int:
	for i in PLOTS:
		if plot_rect(i).grow(3).has_point(hpos): return i
	return -1

func walkable(p: Vector2) -> bool:
	if p.y < 40:
		if Rect2(776, -12, 24, 60).has_point(p): return true          # the lane
		if Rect2(BARN_DOOR.x - 40, BARN_DOOR.y - 50, 108, 46).has_point(p): return false
		if Rect2(596, -184, 410, 180).has_point(p): return true
		if p.y < 0: return false
	return super.walkable(p)

func seed_name() -> String: return CROPS.keys()[seed_sel]
func ripe(p: Dictionary) -> bool: return p.crop != "" and float(p.age) >= CROPS[p.crop][2]

func wear(tool: String) -> bool:
	if int(f.tools[tool]) <= 0:
		say("YOUR %s IS BROKEN. SEE THE BLACKSMITH." % tool.to_upper())
		play("bad")
		return false
	f.tools[tool] = int(f.tools[tool]) - 1
	return true

func field_action() -> String:
	var i := plot_here()
	if i < 0 or not has_path("farmer"): return ""
	var p: Dictionary = f.plots[i]
	if not p.owned: return "BUY LAND $60"
	if int(p.soil) == 0: return "DIG (HOE %d)" % f.tools.hoe
	if p.crop == "": return "PLANT %s (%d)" % [seed_name().to_upper(), f.seeds.get(seed_name(), 0)]
	if ripe(p): return "HARVEST"
	if not p.wet: return "WATER (CAN %d)" % f.tools.can
	if not p.fert and int(f.fert) > 0: return "FERTILISE (%d)" % f.fert
	return ""

func farm_action() -> String:
	if hpos.y >= 0: return ""
	if field_action() != "": return field_action()
	if PEN.grow(14).has_point(hpos): return "LOOK AFTER ANIMALS"
	if hpos.distance_to(BARN_DOOR) < 30: return "OPEN THE BARN"
	return ""

func interact() -> void:
	if hpos.y >= 0: return super.interact()
	var what := farm_action()
	if what == "": return
	if what.begins_with("LOOK"): return set_state("ranch")
	if what.begins_with("OPEN"): return set_state("barn")
	var p: Dictionary = f.plots[plot_here()]
	if what.begins_with("BUY"):
		if save.coins < 60: return say("LAND COSTS 60.")
		save.coins -= 60
		p.owned = true
	elif what.begins_with("DIG"):
		if wear("hoe"): p.soil = 1
	elif what.begins_with("PLANT"):
		if int(f.seeds.get(seed_name(), 0)) <= 0: return say("NO SEEDS. TRY THE SEED SHOP.")
		f.seeds[seed_name()] = int(f.seeds[seed_name()]) - 1
		p.crop = seed_name()
		p.age = 0.0
		p.wet = season() == 1
		p.fert = false
	elif what.begins_with("WATER"):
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
		if int(f.feed) > 0: f.feed = int(f.feed) - 1
		elif food != "": f.barn[food] = have(food) - 1
		else:
			short += 1
			continue
		a.fed = true
		fed += 1
	say("FED %d ANIMALS." % fed if short == 0 else "%d STILL HUNGRY. BUY FEED AT THE DEALER." % short)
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
		var extra := mult(3 if a.kind == "hive" else 2) - 1.0
		if a.kind == "hive":
			if season() == 1 and int(f.guard) == 0: extra -= 0.3
			extra += minf(0.5, int(f.flowers) * 0.08) - 0.25
			if randf() < 0.6: stock("wax", 1)
		if extra > 0 and randf() < extra: amount = 2
		elif extra < 0 and randf() < -extra: amount = 0
		n += stock(ANIMALS[a.kind][1], amount)
	say("COLLECTED %d." % n)
	play("win")
	write_save()

func grown_pig() -> int:
	for i in f.animals.size():
		if f.animals[i].kind == "pig" and int(f.animals[i].days) >= 5: return i
	return -1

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

# ---------- the four farm shops ----------
func use_room() -> void:
	var id: int = SPOTS[room][2]
	if id < 12: return super.use_room()
	if room_action() == "": return
	play("click")
	store_tab = id - 12
	set_state("store")

func store_items() -> Array:
	var list: Array = []
	if store_tab == 0 and has_path("farmer"):
		for c in CROPS: list.append(["%s SEEDS X3 (%d)" % [c.to_upper(), f.seeds.get(c, 0)], CROPS[c][0] * 3, func(): f.seeds[c] = int(f.seeds.get(c, 0)) + 3])
		list.append(["FERTILISER X5 (%d)" % f.fert, 30, func(): f.fert = int(f.fert) + 5])
	elif store_tab == 1 and has_path("rancher"):
		list.append(["ANIMAL FEED X10 (%d)" % f.feed, 25, func(): f.feed = int(f.feed) + 10])
		for a in ANIMALS:
			list.append(["%s (%d)" % [a.to_upper() if a != "hive" else "BEES + QUEEN", f.animals.filter(func(x): return x.kind == a).size()], ANIMALS[a][0],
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
	elif store_tab == 2 and has_path("farmer"):
		for k in f.tools: list.append(["REPAIR %s (%d LEFT)" % [k.to_upper(), f.tools[k]], 20, func(): f.tools[k] = 40 if k == "can" else 30])
	elif store_tab == 3 and has_path("rancher"):
		list.append(["MEAT ROOM" + (" - OWNED" if f.butchery else ""), 200, func():
			if f.butchery: return false
			f.butchery = 1])
		if grown_pig() >= 0:
			list.append(["SELL A PIG (+220)", 0, func(): part_pig(false)])
			if f.butchery: list.append(["CUT A PIG (MEAT)", 0, func(): part_pig(true)])
	return list

func buy_item(entry: Array) -> void:
	if save.coins < entry[1]:
		play("bad")
		return say("IT COSTS %d COINS." % entry[1])
	if entry[2].call() is bool: return say("YOU CANNOT TAKE ANY MORE OF THAT.")
	save.coins -= entry[1]
	play("coin")
	write_save()

# ---------- guided tour ----------
func door(id: int) -> Vector2:
	for s in SPOTS:
		if s[2] == id: return s[0] + Vector2(0, 10)
	return hpos

# [words, where to go, done?]
func steps() -> Array:
	var sleep_step := ["AT NIGHT, SLEEP IN YOUR BED. TAKE A LOOK INSIDE.", door(7), func(): return state == "inside" and SPOTS[room][2] == 7]
	if f.career == "farmer":
		return [["YOUR FIELD IS UP THE LANE BESIDE YOUR HOUSE.", FARM_GATE, func(): return hpos.y < 0],
			["STAND ON A BROWN PLOT AND DIG. (E / A)", plot_rect(0).get_center(), func(): return f.plots.any(func(p): return int(p.soil) == 1)],
			["PRESS AGAIN TO PLANT. Q / X CHANGES THE SEED.", plot_rect(0).get_center(), func(): return f.plots.any(func(p): return p.crop != "")],
			["NOW WATER IT. WATER EVERY DAY.", plot_rect(0).get_center(), func(): return f.plots.any(func(p): return p.wet)],
			["THE BARN KEEPS YOUR HARVEST. OPEN IT.", BARN_DOOR, func(): return state == "barn"],
			["BUY SEEDS AT THE SEED SHOP.", door(12), func(): return state == "store" and store_tab == 0],
			["WORN TOOLS ARE FIXED BY THE BLACKSMITH.", door(14), func(): return state == "store" and store_tab == 2],
			sleep_step]
	if f.career == "rancher":
		return [["YOUR PEN IS UP THE LANE BESIDE YOUR HOUSE.", FARM_GATE, func(): return hpos.y < 0],
			["WALK TO THE PEN. FEED AND COLLECT THERE.", PEN.get_center(), func(): return state == "ranch"],
			["THE BARN KEEPS YOUR PRODUCE. SELL OR KEEP.", BARN_DOOR, func(): return state == "barn"],
			["THE ANIMAL DEALER SELLS COWS, BEES AND MORE.", door(13), func(): return state == "store" and store_tab == 1],
			["THE BUTCHER HANDLES GROWN PIGS.", door(15), func(): return state == "store" and store_tab == 3],
			sleep_step]
	return [["THE GEAR SHOP SELLS AIR, FINS AND LAMPS.", door(2), func(): return state == "shop" and shop_id == 2],
		["THE NET SHOP MAKES YOUR NET BIGGER.", door(1), func(): return state == "shop" and shop_id == 1],
		["THE GUN SHOP ARMS YOU AGAINST SHARKS.", door(0), func(): return state == "shop" and shop_id == 0],
		["THE BAKERY SELLS FOOD FOR YOUR NEXT DIVE.", door(5), func(): return state == "treats" and SPOTS[room][2] == 5],
		sleep_step,
		["DIVE FROM THE END OF THE PIER.", door(-1), func(): return state in ["intro", "dive"]]]

func guide_on() -> bool: return f.guide >= 0 and save.tut < 0 and f.career != ""

func guide_step() -> void:
	if not guide_on(): return
	var list := steps()
	if f.guide >= list.size() or list[f.guide][2].call():
		f.guide = int(f.guide) + 1
		play("coin")
		if f.guide >= list.size():
			f.guide = -1
			say("TOUR COMPLETE. THE TOWN IS YOURS.")
		write_save()

# ---------- loop, menu and drawing ----------
func set_state(s: String) -> void:
	if s == "shore" and f.paths.is_empty(): s = "paths"
	doomed = 0
	super.set_state(s)

func _process(delta: float) -> void:
	super._process(delta)
	if last_clock < 0.25 and save.clock >= 0.25 and save.clock - last_clock < 0.2: new_day()
	last_clock = save.clock
	if not state in ["menu", "saves"]: guide_step()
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

# the field, pen and barn, drawn as part of the town
func draw_ground(cam_at: Vector2) -> void:
	super.draw_ground(cam_at)
	var grass := Color(["4c8c48", "3c7450", "b8c8d0"][season()])
	draw_rect(Rect2(cam_at.x, -200, W, 200), grass.darkened(0.45))
	for road in [Rect2(0, 8, 576, 20), Rect2(1028, 8, TOWN_W - 1028, 20)]:
		if not view_rect(cam_at).intersects(road): continue
		draw_rect(road, Color("9c8468"))
		for x in range(int(road.position.x), int(road.end.x), 9):
			draw_rect(Rect2(x, 11 + (x % 3) * 4, 5, 3), Color("c0a884"))
	draw_rect(Rect2(590, -190, 424, 190), grass)
	for i in 260:
		draw_rect(Rect2(594 + (i * 73) % 414, -186 + (i * 41) % 182, 1, 3), grass.darkened(0.25))
	draw_rect(Rect2(776, -12, 24, 140), Color("8a7460"))
	for y in range(-12, 126, 8): draw_rect(Rect2(778 + (y / 8 % 2) * 4, y, 16, 6), Color("c0a078"))
	for x in range(592, 1012, 22):
		for y in [-190, -4]:
			if y == -4 and x > 752 and x < 806: continue
			draw_rect(Rect2(x, y - 8, 4, 12), Color("6b3f22"))
			draw_rect(Rect2(x, y - 5, 22, 2), Color("8a5a30"))
	draw_hill(grass)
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
	draw_rect(PEN.grow(2), Color("8a5a30"), false, 2)
	for i in mini(f.animals.size(), 28):
		var a: Dictionary = f.animals[i]
		var tx: Texture2D = tex[a.kind]
		var wander := Vector2(sin(t * 0.5 + i * 2.1) * 6, cos(t * 0.4 + i) * 3) if a.kind != "hive" else Vector2.ZERO
		var at := PEN.position + Vector2(14 + (i % 7) * 19, 16 + (i / 7) * 20) + wander
		draw_texture(tx, (at - tx.get_size() / 2).round())
		if a.kind == "hive":
			draw_rect(Rect2(at + Vector2(-7, 7), Vector2(14, 2)), INK)
			draw_rect(Rect2(at + Vector2(-7, 7), Vector2(14 * minf(1.0, int(a.days) / 2.0), 2)), Color("ffc820"))
		elif not a.fed: draw_rect(Rect2(at + Vector2(7, -9), Vector2(2, 5)), Color("ff5050"))
	for i in mini(int(f.flowers), 14):
		draw_circle(Vector2(PEN.position.x + 6 + i * 10, PEN.end.y + 8), 2.5, Color("f86890") if i % 2 else Color("f8e858"))
	draw_barn(BARN_DOOR)

func draw_barn(b: Vector2) -> void:
	# silo
	draw_rect(Rect2(b + Vector2(43, -56), Vector2(24, 56)), INK)
	draw_rect(Rect2(b + Vector2(44, -55), Vector2(22, 54)), Color("b8b0b8"))
	draw_rect(Rect2(b + Vector2(47, -55), Vector2(4, 54)), Color("dcd4dc"))
	for y in [-44, -30, -16]: draw_rect(Rect2(b + Vector2(44, y), Vector2(22, 2)), Color("787080"))
	draw_circle(b + Vector2(55, -55), 12, INK)
	draw_circle(b + Vector2(55, -55), 11, Color("8c3830"))
	# stone footing and plank walls
	draw_rect(Rect2(b + Vector2(-41, -39), Vector2(82, 40)), INK)
	draw_rect(Rect2(b + Vector2(-40, -38), Vector2(80, 32)), Color("b0403a"))
	for x in range(-36, 40, 6): draw_rect(Rect2(b + Vector2(x, -38), Vector2(1, 32)), Color("8c2c2c"))
	draw_rect(Rect2(b + Vector2(-40, -7), Vector2(80, 7)), Color("908890"))
	for x in range(-40, 40, 10): draw_rect(Rect2(b + Vector2(x, -7), Vector2(1, 7)), Color("605860"))
	for x in [-40, 37]: draw_rect(Rect2(b + Vector2(x, -38), Vector2(3, 32)), Color("f0e8d8"))
	# two-slope roof with shingles
	var roof := PackedVector2Array([b + Vector2(-46, -36), b + Vector2(-32, -55), b + Vector2(0, -66), b + Vector2(32, -55), b + Vector2(46, -36)])
	draw_colored_polygon(roof, Color("5c3830"))
	for y in range(-58, -37, 5): draw_line(b + Vector2(-30 - (y + 58) * 0.7, y), b + Vector2(30 + (y + 58) * 0.7, y), Color("7c4c3c"), 1)
	roof.append(roof[0])
	draw_polyline(roof, Color("f0e8d8"), 2)
	# weather vane
	draw_rect(Rect2(b + Vector2(0, -74), Vector2(1, 8)), INK)
	draw_rect(Rect2(b + Vector2(-4, -74), Vector2(9, 2)), Color("ffd850"))
	# hay loft
	draw_rect(Rect2(b + Vector2(-9, -51), Vector2(18, 13)), Color("f0e8d8"))
	draw_rect(Rect2(b + Vector2(-7, -49), Vector2(14, 10)), Color("382018"))
	draw_rect(Rect2(b + Vector2(-7, -44), Vector2(14, 5)), Color("e8c050"))
	# big double doors with white braces
	draw_rect(Rect2(b + Vector2(-17, -28), Vector2(34, 28)), Color("f0e8d8"))
	for side in [-15, 1]:
		var at := b + Vector2(side, -26)
		draw_rect(Rect2(at, Vector2(14, 26)), Color("7c3428"))
		draw_line(at, at + Vector2(14, 26), Color("f0e8d8"), 1)
		draw_line(at + Vector2(14, 0), at + Vector2(0, 26), Color("f0e8d8"), 1)
	# windows and hay bales
	for x in [-33, 23]:
		draw_rect(Rect2(b + Vector2(x, -28), Vector2(11, 11)), Color("f0e8d8"))
		draw_rect(Rect2(b + Vector2(x + 2, -26), Vector2(7, 7)), Color("ffd870") if night() > 0.4 else Color("5878a0"))
	for at in [Vector2(-38, -9), Vector2(-28, -9), Vector2(-33, -17)]:
		draw_rect(Rect2(b + at, Vector2(10, 9)), INK)
		draw_rect(Rect2(b + at + Vector2(1, 1), Vector2(8, 7)), Color("e8c050"))
		draw_rect(Rect2(b + at + Vector2(4, 1), Vector2(1, 7)), Color("a87830"))

# the farm sits on a terrace: stone face, stairs up the lane, rocks and lamps beside it
func draw_hill(grass: Color) -> void:
	for side in [Rect2(576, -2, 200, 20), Rect2(800, -2, 228, 20)]:
		draw_rect(side, Color("6c6470"))
		for row in 3:
			for x in range(int(side.position.x) + (row % 2) * 6, int(side.end.x) - 8, 13):
				draw_rect(Rect2(x, side.position.y + 1 + row * 6, 11, 5), Color("948c98") if (x + row) % 4 else Color("a8a0a8"))
		draw_rect(Rect2(side.position, Vector2(side.size.x, 3)), grass.lightened(0.15))
		draw_rect(Rect2(side.position.x, side.end.y, side.size.x, 5), Color(0, 0, 0, 0.3))
		for x in range(int(side.position.x) + 10, int(side.end.x) - 8, 46):
			draw_circle(Vector2(x, side.end.y + 6), 6, grass.darkened(0.3))
			draw_circle(Vector2(x + 7, side.end.y + 8), 4, Color("807884"))
	for i in 7:                                                    # stairs
		var y := -10 + i * 6
		draw_rect(Rect2(772 - i, y, 32 + i * 2, 6), Color("b8aca0"))
		draw_rect(Rect2(772 - i, y, 32 + i * 2, 2), Color("dcd0c0"))
		draw_rect(Rect2(772 - i, y + 5, 32 + i * 2, 1), Color("6c6470"))
	for x in [762, 808]:
		for y in [-6, 30]:
			draw_rect(Rect2(x, y - 4, 6, 14), Color("807884"))
			draw_rect(Rect2(x - 1, y - 7, 8, 4), Color("ffd870") if night() > 0.4 else Color("c8c0c8"))
	for y in [46, 72, 104]:
		for x in [768, 804]:
			draw_circle(Vector2(x, y), 5, grass.darkened(0.2))
			draw_rect(Rect2(x - 1, y - 2, 2, 2), Color("f86890"))

var posed_frame := -1

# rainy-day habit: someone standing still tips their head back to catch drops
func walker(c: int, p: Vector2, d: String, moving: bool) -> void:
	# Easter egg: one person, for a few seconds, every half minute or so of rain
	var frame := Engine.get_process_frames()
	if season() != 1 or state != "shore" or moving or fmod(t, 30.0) > 4.0 or posed_frame == frame or not Rect2(hub_cam() + Vector2(14, 56), Vector2(292, 110)).has_point(p):
		return super.walker(c, p, d, moving)
	posed_frame = frame
	super.walker(c, p, "right", false)
	var at := p.round()
	draw_rect(Rect2(at + Vector2(1, -16), Vector2(3, 3)), Color("f4bc94"))
	draw_rect(Rect2(at + Vector2(1, -15), Vector2(3, 1)), INK)
	draw_rect(Rect2(at + Vector2(5, -15), Vector2(4, 3)), INK)
	draw_rect(Rect2(at + Vector2(5, -14), Vector2(3, 2)), Color("f06880"))
	draw_rect(Rect2(at + Vector2(8, -22 + fmod(t * 14, 8)), Vector2(1, 3)), Color("a8d8ff"))
	for o in [Vector2(10, -28), Vector2(12, -28), Vector2(9, -27), Vector2(10, -27), Vector2(11, -27), Vector2(12, -27), Vector2(13, -27), Vector2(10, -26), Vector2(11, -26), Vector2(12, -26), Vector2(11, -25)]:
		draw_rect(Rect2(at + o, Vector2.ONE), Color("f85878"))

func _draw() -> void:
	if state in ["ranch", "barn", "store"]:
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 0, W, H), Color("6c2c28") if state == "barn" else Color("3c6848"))
		if state == "barn":
			for x in range(0, W, 12): draw_rect(Rect2(x, 0, 1, H), Color("4c1c1c"))
			for x in [-2, 306]:
				for y in [120, 146]: draw_rect(Rect2(x, y, 16, 24), Color("e8c050"))
		return
	if state in ["menu", "saves"] and f.career in ["farmer", "rancher"]:
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 0, W, 90), Color("7ec8e8"))
		draw_circle(Vector2(270, 30), 13, Color("fff2a0"))
		draw_rect(Rect2(0, 80, W, 100), Color("5a9c48"))
		if f.career == "farmer":
			for row in 4:
				draw_rect(Rect2(0, 100 + row * 22, W, 14), Color("6e4828"))
				for x in range(6, W, 18):
					draw_circle(Vector2(x + sin(t * 2 + x + row) * 1.5, 100 + row * 22), 4, Color(["f08830", "e84840", "80c860", "c8a060"][row]))
		else:
			for x in range(0, W, 24):
				draw_rect(Rect2(x, 84, 4, 16), Color("6b3f22"))
				draw_rect(Rect2(x, 89, 24, 3), Color("8a5a30"))
			for i in 7:
				var kind: String = ["cow", "hen", "cow", "pig", "goat", "hen", "hive"][i]
				var tx: Texture2D = tex[kind]
				var at := Vector2(30 + i * 44 + (sin(t + i) * 7 if kind != "hive" else 0.0), 112 + (i % 3) * 22)
				draw_texture_rect(tx, Rect2((at - tx.get_size()).round(), tx.get_size() * 2), false)
		return
	super._draw()
	if state == "dive" or state == "pause":
		var view := cam()
		draw_set_transform(-view)
		for n in 2:
			var load_part := clampf(float(net_weight(n == 0)) / capacity(), 0.0, 1.0)
			if load_part <= 0: continue
			var at := pos + Vector2(-9 if n == 0 else 9, 12 + sin(t*3 + n) * 1.5)
			var size := 3.0 + load_part * 6
			draw_line(pos, at, Color("e8d8a8"), 1)
			draw_circle(at, size, Color(0.25, 0.6, 0.9, 0.55) if n == 0 else Color(0.95, 0.75, 0.2, 0.55))
			draw_arc(at, size, 0, TAU, 12, Color("e8d8a8"), 1)
		draw_set_transform(Vector2.ZERO)

func clock_face() -> void:
	panel(Rect2(3, 3, 74, 45), Color("1a2038"))
	var c := Vector2(23, 22)
	hud.draw_circle(c, 18, Color("8a7048"))
	hud.draw_circle(c, 16, Color("101830").lerp(Color("58a8e0"), 1.0 - night()))
	var sun := c + Vector2(-9, 0)
	hud.draw_circle(sun, 4, Color("ffd840"))
	for i in 8: hud.draw_line(sun + Vector2.from_angle(i * TAU / 8) * 5, sun + Vector2.from_angle(i * TAU / 8) * 6.5, Color("ffd840"), 1)
	var moon := c + Vector2(9, 0)
	hud.draw_circle(moon, 4.5, Color("e8ecff"))
	hud.draw_circle(moon + Vector2(2, -1.5), 3.5, Color("101830").lerp(Color("58a8e0"), 1.0 - night()))
	var tip: Vector2 = c + Vector2.from_angle(save.clock * TAU) * 15   # midnight points at the moon, noon at the sun
	hud.draw_line(c, tip, INK, 3)
	hud.draw_line(c, tip, Color("ffe8b0"), 1)
	hud.draw_circle(c, 2, Color("ffe8b0"))
	text(SEASONS[season()], 45, 8, Color("ffe060"))
	text("DAY %d" % (((int(f.day) - 1) % 7) + 1), 45, 16)
	text(clock_text(), 45, 24)
	text("$%d" % save.coins, 8, 41, Color("ffe060"))

func draw_screen() -> void:
	match state:
		"menu":
			logo(9)
			var y := 80
			var items := [["PLAY" if f.paths.is_empty() else "CONTINUE", func():
				if save.seen: set_state("shore")
				else:
					story = "THE SEA TOOK YOUR TOWN IN ONE NIGHT. YOU CAME BACK WITH A LAMP AND TWO BARE HANDS. BUILD A LIFE HERE."
					story_next = "shore"
					save.seen = true
					set_state("story")], ["SAVE FILES", func(): set_state("saves")], ["HOW TO PLAY", func():
				help_from = "menu"
				set_state("help")], ["OPTIONS", func(): set_state("options")], ["CREDITS", func(): set_state("credits")]]
			if not OS.has_feature("web"): items.append(["QUIT", func(): get_tree().quit()])
			for it in items:
				btn(Rect2(110, y, 100, 13), it[0], it[1])
				y += 15
		"saves":
			panel(Rect2(10, 14, 300, 152))
			text("SAVE FILES", 160, 20, Color("ffd850"), 2, true)
			for n in [1, 2, 3]:
				var y: int = 6 + n * 36
				text(slot_text(n) + ("  (IN USE)" if n == slot else ""), 160, y, Color("ffe060") if n == slot else Color.WHITE, 1, true)
				btn(Rect2(46, y + 8, 110, 14), "PLAY / NEW GAME", use_slot.bind(n))
				btn(Rect2(164, y + 8, 110, 14), "SURE? DELETE" if doomed == n else "DELETE", delete_slot.bind(n))
			btn(Rect2(130, 150, 60, 13), "BACK", func(): set_state("menu"))
		"paths":
			panel(Rect2(20, 10, 280, 160))
			var adding: bool = not f.paths.is_empty()
			var o := offer()
			text("A NEW WAY OF LIFE" if adding else "HOW WILL YOU LIVE?", 160, 17, Color("ffd850"), 2, true)
			var y := 40
			for c in [["fisher", "FISHER - BOAT, NET, SPEARGUN", false], ["farmer", "FARMER - A FIELD AND SEEDS", false], ["rancher", "RANCHER - COWS AND HENS", false], ["rancher", "RANCHER - BEES AND FLOWERS", true]]:
				if adding and c[0] != o: continue
				btn(Rect2(50, y, 220, 20), c[1], func():
					add_path(c[0], c[2])
					set_state("shore"))
				y += 26
			if adding: btn(Rect2(130, 148, 60, 14), "NOT NOW", func(): set_state("shore"))
		"help":
			panel(Rect2(10,6,300,168))
			for i in 3: btn(Rect2(18 + i*96, 11, 92, 14), PATHS[i].to_upper(), func(): help_tab = i, help_tab == i)
			for i in HELP[help_tab].size(): text(HELP[help_tab][i], 160, 36 + i*13, Color.WHITE, 1, true)
			text("A: CHOOSE    X / B: BACK    Y: THIS HELP", 160, 120, Color("a8c0e0"), 1, true)
			btn(Rect2(92, 132, 136, 14), "GUIDE STYLE: " + GUIDES[f.arrow], next_guide)
			btn(Rect2(70, 152, 70, 14), "BACK", back)
			if has_path(PATHS[help_tab]): btn(Rect2(150, 152, 100, 14), "START TOUR", start_tour.bind(PATHS[help_tab]))
		"ranch", "barn", "store":
			var head: String = {"ranch": "THE PEN", "barn": "THE BARN", "store": SPOTS[room][1]}[state]
			panel(Rect2(8, 8, 304, 164))
			text("%s   COINS %d%s" % [head, save.coins, "   FEED %d" % f.feed if state == "ranch" else ""], 160, 14, Color("ffd850"), 1, true)
			if state == "ranch":
				if not has_path("rancher"): text("NO ANIMALS YET.", 160, 80, Color.WHITE, 1, true)
				else:
					var line := 0
					for a in ANIMALS:
						var mine: Array = f.animals.filter(func(x): return x.kind == a)
						if mine.is_empty(): continue
						var hungry: int = mine.filter(func(x): return not x.fed).size()
						text("%s X%d   %d HUNGRY" % [a.to_upper(), mine.size(), hungry], 160, 30 + line * 11, Color.WHITE, 1, true)
						line += 1
					btn(Rect2(40, 96, 112, 15), "FEED ALL", feed_all)
					btn(Rect2(168, 96, 112, 15), "COLLECT (%d)" % ready_count(), collect)
					if f.cheesemaker: btn(Rect2(104, 116, 112, 15), "MAKE CHEESE", make_cheese)
			elif state == "barn":
				var row := 0
				for item in VALUE:
					if have(item) <= 0: continue
					btn(Rect2(14 + (row % 2) * 148, 26 + (row / 2) * 15, 144, 13), "SELL %s X%d $%d" % [item.to_upper(), have(item), VALUE[item]], sell.bind(item))
					row += 1
				if row == 0: text("THE BARN IS EMPTY.", 160, 60, Color.WHITE, 1, true)
				var q: Dictionary = f.quest
				if not q.is_empty():
					text("%s WANTS %d %s. PAYS %d." % [BUYERS[int(q.who)], q.n, q.item.to_upper(), q.pay], 160, 122, Color("ffe060"), 1, true)
					btn(Rect2(115, 131, 90, 14), "DELIVER", deliver)
			else:
				var items := store_items()
				if items.is_empty(): text("NOTHING FOR YOU HERE YET.", 160, 80, Color.WHITE, 1, true)
				for i in items.size():
					btn(Rect2(14 + (i % 2) * 148, 28 + (i / 2) * 18, 144, 15), "%s $%d" % [items[i][0], items[i][1]] if items[i][1] > 0 else items[i][0], buy_item.bind(items[i]))
			btn(Rect2(130, 154, 60, 13), "BACK", func(): set_state("inside" if state == "store" else "shore"))
			if msg_t > 0:
				panel(Rect2(20, 139, 280, 12), Color("1a2038"))
				text(msg, 160, 142, Color("ffe060"), 1, true)
		_:
			super.draw_screen()
			if state == "dive":
				text("FISH NET %d/%d" % [net_weight(true), capacity()], 4, 158, Color("80c8ff"))
				text("TREASURE NET %d/%d" % [net_weight(false), capacity()], 4, 168, Color("ffd850"))
				if load_weight() * 10 >= capacity() * 6: btn(Rect2(116, 160, 88, 14), "CALL HELP $10", call_help)
			if state == "shore":
				clock_face()
				minimap()
				var what := farm_action()
				if what != "": btn(Rect2(90, 142, 140, 16), what, interact)
				if hpos.y < 0 and has_path("farmer"): btn(Rect2(4, 52, 74, 13), "SEED: " + seed_name().to_upper(), func(): seed_sel = (seed_sel + 1) % CROPS.size())
				if offer() != "": btn(Rect2(4, 68, 74, 13), "AN OFFER...", func(): set_state("paths"))
				if guide_on() and f.guide < steps().size(): draw_guide()
	if state in ["shore", "dive"]: weather()

func next_guide() -> void:
	f.arrow = (int(f.arrow) + 1) % GUIDES.size()
	write_save()

func start_tour(p: String) -> void:
	f.career = p
	f.guide = 0
	if p == "fisher": save.tut = -1
	write_save()
	set_state("shore")

# walk along the streets (and the farm lane), not through houses
func route(to: Vector2) -> PackedVector2Array:
	var road := 139.0 if to.y < 200 else 295.0
	var list := PackedVector2Array([hpos])
	if hpos.y < 0 and to.y < 0: list.append(to)
	elif hpos.y < 0: list.append_array([Vector2(788, hpos.y), Vector2(788, road), Vector2(to.x, road), to])
	elif to.y < 0: list.append_array([Vector2(hpos.x, 139), Vector2(788, 139), Vector2(788, to.y), to])
	else: list.append_array([Vector2(hpos.x, road), Vector2(to.x, road), to])
	return list

func arrow_head(tip: Vector2, a: float, size: float) -> void:
	var shape := PackedVector2Array([tip + Vector2.from_angle(a) * size, tip + Vector2.from_angle(a + 2.3) * size, tip + Vector2.from_angle(a - 2.3) * size])
	hud.draw_colored_polygon(shape, Color("ffe060"))
	shape.append(shape[0])
	hud.draw_polyline(shape, INK, 1)

func draw_guide() -> void:
	var step: Array = steps()[f.guide]
	panel(Rect2(30, 120, 260, 18), Color("1a2038"))
	para(step[0], 160, 123 if step[0].length() > 58 else 127, 60, Color("ffe060"))
	btn(Rect2(266, 104, 24, 12), "SKIP", func(): f.guide = -1)
	btn(Rect2(30, 104, 56, 12), GUIDES[f.arrow], next_guide)
	var at := hub_cam()
	var goal: Vector2 = step[1]
	var to := goal - at
	var bounce := sin(t * 6) * 3
	var seen := Rect2(10, 40, 300, 80).has_point(to)
	if f.arrow == 0:   # moving chevrons on the ground
		var path := route(goal)
		var walked := fmod(t * 30, 14.0)
		for i in path.size() - 1:
			var length := path[i].distance_to(path[i + 1])
			while walked < length:
				var p := path[i].lerp(path[i + 1], walked / length) - at
				if walked > 6 or i > 0:
					if Rect2(0, 30, W, 88).has_point(p): arrow_head(p, (path[i + 1] - path[i]).angle(), 3.5)
				walked += 14
			walked -= length
	elif f.arrow == 2 and seen:
		for k in 2: hud.draw_arc(to, 6 + fmod(t * 12 + k * 7, 14), 0, TAU, 24, Color("ffe060"), 2)
	if seen:
		arrow_head(to + Vector2(0, -22 + bounce), PI / 2, 8)
		text("HERE", to.x, to.y - 38 + bounce, Color.WHITE, 1, true)
	elif f.arrow == 1:
		var a: float = (goal - hpos).angle()
		var tip := Vector2(160, 84) + Vector2.from_angle(a) * (44 + bounce)
		arrow_head(tip, a, 10)
		text("%d M" % int(hpos.distance_to(goal) / 8), tip.x, tip.y + 10, Color.WHITE, 1, true)

const RADAR := Vector2(286, 51)
const RADAR_R := 29.0
const RADAR_ZOOM := 7.0

func map_point(p: Vector2) -> Vector2: return RADAR + (p - hpos) / RADAR_ZOOM

func ring(at: Vector2, radius: float, points: int) -> PackedVector2Array:
	var list := PackedVector2Array()
	for i in points: list.append(at + Vector2.from_angle(i * TAU / points) * radius)
	return list

# a piece of the world, cut to the circle
func radar_area(r: Rect2, c: Color) -> void:
	var a := map_point(r.position)
	var b := map_point(r.end)
	var box_shape := PackedVector2Array([a, Vector2(b.x, a.y), b, Vector2(a.x, b.y)])
	for part in Geometry2D.intersect_polygons(box_shape, ring(RADAR, RADAR_R, 32)):
		if part.size() > 2 and not Geometry2D.triangulate_polygon(part).is_empty(): hud.draw_colored_polygon(part, c)

func minimap() -> void:
	hud.draw_circle(RADAR, RADAR_R + 3, INK)
	hud.draw_circle(RADAR, RADAR_R + 2, Color("8a7048"))
	hud.draw_circle(RADAR, RADAR_R, Color("2c4830"))
	radar_area(Rect2(590, -190, 424, 190), Color("4c8c48"))
	for road in [Rect2(12, 10, 564, 16), Rect2(1028, 10, 240, 16), Rect2(64, 128, 1160, 22), Rect2(80, 284, 1144, 22), Rect2(228, 128, 24, 202), Rect2(776, -12, 24, 140)]:
		radar_area(road, Color("b8a488"))
	radar_area(Rect2(-200, 340, 1700, 90), Color("3870b0"))
	radar_area(Rect2(216, 322, 48, 68), Color("9a6a40"))
	for s in SPOTS:
		var m := map_point(s[0] + Vector2(0, -20))
		if m.distance_to(RADAR) > RADAR_R - 4: continue
		var colour := Color("58d0ff") if s[2] == -1 else (Color("80ff80") if s[2] == 7 else (Color("888888") if s[2] in [9, 10, 11] else Color("ffa850")))
		hud.draw_rect(Rect2(m - Vector2(3, 2), Vector2(6, 5)), INK)
		hud.draw_rect(Rect2(m - Vector2(2, 1), Vector2(4, 3)), colour)
	if guide_on() and f.guide < steps().size():
		var goal := map_point(steps()[f.guide][1])   # far targets stick to the rim
		goal = RADAR + (goal - RADAR).limit_length(RADAR_R - 2)
		if fmod(t, 0.6) < 0.4: hud.draw_circle(goal, 2.5, Color("ffe060"))
	arrow_head(RADAR, Vector2(Vector2.RIGHT if hdir == "right" else (Vector2.LEFT if hdir == "left" else (Vector2.UP if hdir == "up" else Vector2.DOWN))).angle(), 4)
	text("N", RADAR.x, RADAR.y - RADAR_R - 1, Color.WHITE, 1, true)

# leaving a conversation or a screen
func close_screen() -> void:
	match state:
		"intro":
			wanted = {}
			set_state("shore")
		"story":
			if story_next == "outro": outro(after_memory)
			else: set_state(story_next)
		"outro": if not buttons.is_empty(): buttons[0].a.call()
		"summary": set_state("shore")
		_: back()

func back() -> void:
	match state:
		"help": set_state(help_from)
		"saves": set_state("menu")
		"ranch", "barn", "paths": set_state("shore")
		"store": set_state("inside")
		_: super.back()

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
	if state == "shore" and hpos.y < 0:
		if (ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_Q) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_X):
			seed_sel = (seed_sel + 1) % CROPS.size()
			return
	var key: bool = ev is InputEventKey and ev.pressed and not ev.echo
	var pad: bool = ev is InputEventJoypadButton and ev.pressed
	if rebinding < 0:
		if state in ["menu", "shore"] and ((key and ev.physical_keycode == KEY_Y) or (pad and ev.button_index == JOY_BUTTON_Y)):
			help_from = state
			return set_state("help")
		if state == "dive" and ((key and ev.physical_keycode == KEY_H) or (pad and ev.button_index == JOY_BUTTON_Y)):
			return call_help()
		if state == "dive" and ev is InputEventScreenTouch and ev.pressed and Rect2(116, 156, 88, 22).has_point(ev.position):
			return call_help()
		if not state in ["menu", "shore", "inside", "dive", "pause", "sort"] and ((key and ev.physical_keycode == KEY_X) or (pad and ev.button_index == JOY_BUTTON_X)):
			return close_screen()
	if state in ["ranch", "barn", "store", "saves", "paths"] and ((ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_B)):
		return set_state("inside" if state == "store" else ("menu" if state == "saves" else "shore"))
	super._input(ev)

# ---------- checks ----------
func farm_test() -> void:
	new_farm()
	save.tut = -1
	var ok := true
	add_path("farmer")
	ok = ok and f.plots[0].owned and not f.plots[9].owned and offer() == "" and f.career == "farmer"
	# walk from the town path, up the lane, into the field
	var route := true
	for y in range(130, -30, -2): route = route and walkable(Vector2(788, y))
	ok = ok and route and walkable(plot_rect(0).get_center())
	set_state("shore"); hpos = FARM_GATE; guide_step()
	ok = ok and f.guide == 1
	hpos = plot_rect(0).get_center(); f.day = 1
	for i in 3: interact()
	ok = ok and f.plots[0].crop == "carrot" and f.plots[0].wet
	new_day(); f.plots[0].wet = true; new_day()
	ok = ok and ripe(f.plots[0])
	interact(); ok = ok and have("carrot") == 1
	f.barn["carrot"] = 40; save.coins = 0; f.sold.farmer = 0
	for i in 30: sell("carrot")
	ok = ok and save.coins == 288 and have("carrot") == 22
	add_path("rancher")
	for a in f.animals: a.fed = false
	feed_all(); new_day(); ok = ok and ready_count() == 5
	f.day = 1; collect(); ok = ok and have("milk") >= 2
	# every farm shop opens its own counter
	for i in SPOTS.size():
		if SPOTS[i][2] < 12: continue
		enter(i); ipos = Vector2(160, 92); use_room()
		ok = ok and state == "store" and store_tab == SPOTS[i][2] - 12 and not store_items().is_empty() == (store_tab != 3 or grown_pig() >= 0 or has_path("rancher"))
		await get_tree().process_frame
	# day turns at 06:00, and sleeping through the night counts once
	var d0: int = f.day; last_clock = 0.249; save.clock = 0.251; _process(0.0); ok = ok and f.day == d0 + 1
	save.clock = 0.9; sleep(); ok = ok and f.day == d0 + 2 and save.clock == 0.3
	# save slots
	ok = ok and slot_text(3) != "" and save_file(2) != save_file(1)
	for career in ["fisher", "farmer", "rancher"]:
		f.career = career; f.guide = 0; ok = ok and steps().size() >= 6
		for s in ["menu", "saves", "shore", "ranch", "barn"]:
			set_state(s)
			await get_tree().process_frame
	# two nets and paid help
	start_dive()
	for i in 6: haul.append({"fish":6, "k":-1, "memory":false})
	haul.append({"k":0,"s":0,"memory":false})
	var fw := net_weight(true); save.coins = 25
	ok = ok and load_weight() == maxi(fw, net_weight(false))
	if fw * 10 >= capacity() * 6:
		call_help(); ok = ok and save.coins == 15 and net_weight(true) == 0 and stowed.size() == 6 and haul.size() == 1
	fail("OUT OF AIR. HAUL LOST."); ok = ok and stowed.is_empty() and haul.is_empty()
	# furniture is solid, doors open by walking up, every room draws
	for i in SPOTS.size():
		if SPOTS[i][2] in [-1, 11]: continue
		enter(i)
		for o in FURN.get(SPOTS[i][2], []): ok = ok and solid_in_room(Vector2(o[1] + o[3]/2, o[2] + o[4]/2))
		ok = ok and not solid_in_room(Vector2(160, 92)) and not solid_in_room(Vector2(160, 150))
		await get_tree().process_frame
	set_state("shore"); hpos = SPOTS[1][0] + Vector2(0, 3); Input.action_press("ui_up"); hub_step(0.016); Input.action_release("ui_up")
	help_from = "shore"; set_state("help"); await get_tree().process_frame; back(); ok = ok and state == "shore"
	f.paths = PATHS.duplicate(); f.career = "farmer"; f.guide = 0
	for i in 3:
		f.arrow = i; hpos = Vector2(100, 139)
		set_state("shore"); await get_tree().process_frame
	# feed from the dealer, back road, frozen off-screen villagers
	f.feed = 0; f.barn = {}; store_tab = 1; save.coins = 100
	buy_item(store_items()[0]); ok = ok and f.feed == 10 and save.coins == 75
	for a in f.animals: a.fed = a.kind == "hive"
	var mouths: int = f.animals.filter(func(a): return not a.fed).size()
	feed_all(); ok = ok and f.feed == maxi(0, 10 - mouths)
	ok = ok and walkable(Vector2(300, 18)) and walkable(Vector2(788, 0))
	set_state("shore"); hpos = Vector2(100, 139)
	walkers[0].p = Vector2(1100, 139); walkers[0].wait = 0.0
	hub_step(0.5); ok = ok and walkers[0].p == Vector2(1100, 139) and walkers[0].wait == 0.0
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
	save.coins = 420
	f.career = "farmer"
	f.guide = 1
	for s in ["shore", "farm", "back", "lane", "dealer", "farshore"]:
		set_state("shore")
		save.clock = 0.45
		hpos = {"shore": Vector2(300, 139), "farm": Vector2(850, -80), "back": Vector2(540, 20), "lane": Vector2(788, 40), "dealer": Vector2(300, 139), "farshore": Vector2(1100, 139)}[s]
		if s == "dealer":
			store_tab = 1
			room = 2
			set_state("store")
		if s in ["gun", "library"]: enter(2 if s == "gun" else 4)
		if s == "home":
			enter(8)
			save.decor = [1, 4]
		if s == "help": set_state("help")
		t = 1.0
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shot_%s.png" % s)
	get_tree().quit()

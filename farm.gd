extends "res://main.gd"
# Careers, seasons, farming, animals, bees, market, quests, tutorials and save files on top of main.gd.

const SEASONS := ["SUMMER", "RAINY", "WINTER"]
# season multipliers for [fishing, crops, animals, honey]
const YIELD := [[1.3, 1.0, 1.0, 1.4], [0.6, 1.5, 1.0, 0.5], [1.0, 0.4, 1.4, 0.2]]
const CROPS := {"carrot": [4, 16, 2, "f08830"], "potato": [6, 24, 3, "c8a060"], "tomato": [8, 32, 3, "e84840"], "cabbage": [12, 48, 4, "80c860"]}
# price, product, days per product
const ANIMALS := {"cow": [150, "milk", 1], "goat": [120, "goat milk", 1], "pig": [100, "pig", 5], "hen": [30, "egg", 1], "hive": [140, "honey", 2]}
const VALUE := {"carrot": 16, "potato": 24, "tomato": 32, "cabbage": 48, "milk": 25, "goat milk": 18, "egg": 8, "honey": 60, "wax": 15, "cheese": 55, "meat": 300, "pig": 220}
const LOG_PRICE := 8
const BANK := 18
const DEPOT := 19
const PUB := 20
# the pub job keeps its old save key, "woodcutter": the publican cuts their own firewood
const TITLES := {"woodcutter": "PUB"}
# who runs each business until you buy it: seller, price
const SELLERS := {"fisher": ["OLD TOMAS", 600], "farmer": ["CHEF MOSS", 800], "rancher": ["MARA", 1200], "woodcutter": ["BARNABY", 1500]}
const HEAD_START := 0.1   # how far the seller had got before you bought in
const SAPLING_CHANCE := 0.6
const REGROW_DAYS := 4   # a planted sapling needs one
# per profession, one a day in turn: what is counted, target, reward, words
const MISSIONS := {
	"fisher": [["fish", 3, 40, "CATCH 3 FISH"], ["fish", 6, 90, "CATCH 6 FISH"], ["dive", 2, 50, "MAKE 2 DIVES"]],
	"farmer": [["harvest", 3, 50, "HARVEST 3 CROPS"], ["plant", 4, 40, "PLANT 4 SEEDS"], ["water", 6, 40, "WATER 6 PLOTS"]],
	"rancher": [["collect", 4, 60, "COLLECT 4 GOODS"], ["collect", 8, 110, "COLLECT 8 GOODS"], ["feed", 4, 40, "FEED 4 ANIMALS"]],
	"woodcutter": [["logs", 6, 40, "SELL 6 LOGS"], ["chop", 3, 50, "CHOP 3 TREES"], ["serve", 3, 90, "SERVE 3 DISHES"]]}
# borrow, pay back
const LOANS := [[200, 240], [500, 600], [1000, 1200]]
const LOAN_DAYS := 7
const MC := preload("res://mc.gd")
const ICONS := preload("res://icons.gd")
const DECK := preload("res://deck.gd")
const SKY_WAIT := 0.8   # lie down first
const SKY_SECS := 3.5
# kind, name, coat, stripe, belly, home
const PETS := [
	["cat", "GINGER", "f09830", "c87018", "fff0d8", Vector2(130, 322)],
	["cat", "SOOT", "383848", "282834", "585868", Vector2(215, 300)],
	["cat", "TABBY", "a08868", "6c5440", "e8dcc8", Vector2(440, 160)],
	["cat", "PATCH", "f4f0e8", "e08830", "484048", Vector2(660, 300)],
	["dog", "BISCUIT", "d8a058", "b88040", "f8e8c8", Vector2(1180, 295)],
	["dog", "BRUNO", "7a4a28", "5c3418", "c89868", Vector2(1150, 160)],
	["dog", "SKY", "9098a8", "606878", "f4f4f8", Vector2(520, 295)]]
const PET_ART := {
	"cat": [".........k.k", "c........ccc", ".c.......cEc", "..c.....cccw", "..cccccccww.", "..ccsccscc..", "..cccccccc..", "..c.c..c.c.."],
	"dog": ["........dd..", ".......cccd.", "c......cEccw", ".c.....cccww", "..ccccccccw.", "..ccsssccc..", "..cwwwwccc..", "..c.c...c.c."]}
const CAT_FISH := 10
const START_MONEY := 300
# seconds of work: animation, time
const WORK := {"DIG": ["dig", 2.0], "PLANT": ["harvest", 1.5], "WATER": ["water", 1.5], "HARVEST": ["harvest", 2.0], "FERTILISE": ["harvest", 1.0]}
const DOG_BONE := 12
const STALL_FRONT := Vector2(170, 326)
const NPCS := preload("res://npcs.gd")
const PATHS := ["fisher", "farmer", "rancher", "woodcutter"]
const PLOTS := 18
const CAP := 300
const PENS := {"cow": Rect2(836,-236,80,34), "goat": Rect2(924,-236,80,34), "pig": Rect2(836,-194,80,34), "hen": Rect2(924,-194,80,34), "hive": Rect2(836,-152,80,34)}
const BRIDGE := Rect2(770, 6, 36, 24)
const FORESTS := [Rect2(12,-244,560,254), Rect2(1032,-244,476,254)]
const BARN_DOOR := Vector2(890, -10)
const FARM_GATE := Vector2(788, -12)

var f: Dictionary = {}
const PUB_SHIFT := preload("res://pub.gd")
var pub = PUB_SHIFT.new(self)
var seed_sel := 0
var deck: Node2D             # thumb controls on portrait phones
var job: Dictionary = {}     # field work in progress
var last_clock := 0.0
var store_tab := 0
var slot := 1
var doomed := 0
var full_note := false
var help_tab := 0
var help_from := "menu"
var mc: Dictionary = {}      # animation frames of the chosen character
var friend := 1            # villager being talked to
var friend_says := ""
var friend_glad := 0.0
var sky_at := -10.0
var pet_at: Array = []       # where each animal is now
var sky_from := 0.0
var sky_to := 0.0
var npc_art: Dictionary = {}  # NPC frames, drawn the first time they are needed
var makers: Dictionary = {}
var act := ""                # one-off animation now playing
var act_end := 0.0
var under := false       # walking beneath the bridge
var died := false
var chop := -1.0         # seconds left on the tree being cut
var chop_tree := -1
var wolf := Vector2.INF
var trees: PackedVector2Array = []
const GUIDES := ["TRAIL", "ARROW", "BEACON"]
const HELP := [
	["CIRCLE FISH AND FINDS WITH YOUR NET.","FISH AND TREASURE HAVE SEPARATE NETS.","NET GETTING FULL? CALL HELP FOR 10 (H / Y).","TOO HEAVY AND NO HELP? CUT, OR YOU SINK.","SWIM TO THE TOP TO KEEP YOUR HAUL.","SELL, THEN BUY NETS, GEAR AND GUNS."],
	["THE FIELD IS UP THE LANE BY YOUR HOUSE.","DIG, PLANT, WATER, THEN HARVEST (E / A).","Q / X CHANGES THE SEED IN YOUR HAND.","WATER DAILY. RAIN DOES IT FOR YOU.","SEEDS: SEED SHOP. REPAIRS: BLACKSMITH.","SELL OR KEEP YOUR CROPS IN THE BARN."],
	["YOUR PENS ARE UP THE LANE BY YOUR HOUSE.","FEED DAILY, THEN COLLECT MILK AND EGGS.","BEES NEED FLOWERS. HONEY TAKES 2 DAYS.","ANIMALS AND FEED: THE ANIMAL DEALER.","GROWN PIGS GO TO THE BUTCHER.","SELL OR KEEP PRODUCE IN THE BARN."],
	["THE FORESTS LIE BEHIND THE BACK ROAD.","STAND BY A TREE AND PRESS X TO CUT IT.","CARRY 2 LOGS. A WAGON CARRIES 10.","A HORSE PULLS 15, 25 OR 40.","SELL LOGS AT THE WOOD MILL.","WOLVES! RUN TO THE ROAD OR SWING AT THEM."]]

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
	for p in f.paths: f.raid.get_or_add(p, int(f.day) + RAID_DAYS)
	if testing(): f.gender = "male"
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
	tex.tree = big_tree()
	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	deck = DECK.new()
	deck.host = self
	layer.add_child(deck)
	for i in PETS.size():
		var pet: Array = PETS[i]
		for n in 2:
			var rows: Array = PET_ART[pet[0]].duplicate()
			if n == 1: rows[7] = rows[7].replace("c.c", ".cc")   # the step
			tex["pet%d_%d" % [i, n]] = sprite(rows, {"c": pet[2], "s": pet[3], "w": pet[4], "d": pet[3], "E": "20242c", "k": pet[3]})
		pet_at.append(pet[5])
	for k in ICONS.ART:
		tex["i_" + k] = sprite(ICONS.ART[k].map(func(row): return row.left(16).rpad(16, ".")), ICONS.PAL)
	if f.gender != "": wear_look(f.gender)
	if "--mcsheet" in args: export_character()
	last_clock = save.clock
	for a in args:
		if a.begins_with("--boss="): raid_demo.call_deferred(a.get_slice("=", 1))
	if "--test2" in args: farm_test()
	elif "--shots2" in args: farm_shots()
	elif "--shots3" in args: raid_shots()
	if Engine.has_meta("start"):
		Engine.remove_meta("start")
		play_start()

func testing() -> bool:
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--test") or a.begins_with("--shots") or a.begins_with("--boss") or a in ["--sheet", "--mcsheet"]: return true
	return false

# ---------- the main character ----------
func wear_look(who: String) -> void:
	f.gender = who
	mc.clear()
	var frames: Dictionary = MC.new(who).all()
	for k in frames: mc[k] = ImageTexture.create_from_image(frames[k])
	tex.diver0 = mc.swimside0
	tex.diver1 = mc.swimside2

func play_act(anim: String, secs: float) -> void:
	act = anim
	act_end = t + secs

# which animation the player is in right now
func pose(d: String, moving: bool) -> Array:
	var fps := 17.0 if running() else 10.0
	var anim := "idle"
	var f_i := 0
	if chop > 0: return ["chop", int((chop_secs() - chop) / 0.15) % 4]
	if act != "" and t < act_end and not moving: return [act, int(t * 7) % MC.ANIMS[act]]
	if state in ["intro", "outro"] and d == "right": return ["sit", int(t * 1.5) % 2]
	var loaded := int(f.logs) > 0 and int(f.wagon) == 0 and state == "shore"
	if moving:
		anim = "carry" if loaded else ("push" if int(f.wagon) > 0 and int(f.horse) == 0 and state == "shore" else "walk")
		f_i = int(t * fps) % 6
	elif loaded: anim = "carry"
	else:
		var beat_at := fmod(t, 3.2)
		f_i = 3 if beat_at > 3.05 else (2 if fmod(beat_at, 1.1) > 0.6 else 0)
	return [anim, f_i]

func npc_frame(id: int, anim: String, dir: String, i: int) -> Texture2D:
	var key := "%d%s%s%d" % [id, anim, dir, i]
	if not npc_art.has(key):
		if not makers.has(id): makers[id] = MC.new(NPCS.look(id))
		npc_art[key] = ImageTexture.create_from_image(makers[id].frame(anim, dir, i))
	return npc_art[key]

func npc_pose(id: int, moving: bool) -> Array:
	if moving: return ["walk", int(t * 8 + id) % 6]
	if state == "intro" and id >= 200: return ["talk", int(t * 6) % 4]
	if state == "outro" and id >= 200: return [["angry", "talk", "cheer"][mood], int(t * 7) % 4]
	if state in ["inside", "shop"] and fmod(t + id, 5.0) < 1.6: return ["talk", int(t * 6) % 4]
	var beat_at := fmod(t + id * 0.73, 3.2)
	return ["idle", 3 if beat_at > 3.05 else (2 if fmod(beat_at, 1.1) > 0.6 else 0)]

func draw_mc(p: Vector2, d: String, anim: String, f_i: int, id := -1) -> void:
	var facing_to: String = "side" if anim in MC.SIDE_ONLY or d in ["left", "right"] else d
	draw_rect(Rect2(p.x - 6, p.y - 2, 12, 3), Color(0, 0, 0, 0.25))
	draw_set_transform(p.round() - draw_cam, 0, Vector2(-1 if d == "left" else 1, 1))
	var npc := id >= 0 and id != CLOTHES.size()
	draw_texture(npc_frame(id, anim, facing_to, f_i) if npc else mc["%s%s%d" % [anim, facing_to, f_i]], Vector2(-16, -30))
	draw_set_transform(-draw_cam)

# the player uses the new sprites, villagers keep theirs
func person(c: int, p: Vector2, d: String, moving: bool) -> void:
	var mine := c == CLOTHES.size()
	if mine and mc.is_empty(): return super.walker(c, p, d, moving)
	var now := pose(d, moving) if mine else npc_pose(c, moving)
	if mine and now[0] == "sleep" and state == "inside" and SPOTS[room][2] == 7: p = Vector2(80, 100)
	draw_mc(p, d, now[0], now[1], c)

func export_character() -> void:
	for who in ["male", "female"]:
		var maker = MC.new(who)
		var rows: Array = []
		for anim in MC.ANIMS:
			if anim in MC.PLAYER_SKIP: continue
			for dir in (["side"] if anim in MC.SIDE_ONLY else ["down", "up", "side"]): rows.append([anim, dir])
		var sheet := Image.create(6 * MC.SIZE, rows.size() * MC.SIZE, false, Image.FORMAT_RGBA8)
		for y in rows.size():
			for x in MC.ANIMS[rows[y][0]]:
				sheet.blit_rect(maker.frame(rows[y][0], rows[y][1], x), Rect2i(0, 0, MC.SIZE, MC.SIZE), Vector2i(x, y) * MC.SIZE)
		sheet.save_png("res://assets/character_%s.png" % who)
	var cast := Image.create(9 * MC.SIZE, ceili(NPCS.CAST.size() / 3.0) * MC.SIZE, false, Image.FORMAT_RGBA8)
	var n := 0
	for id in NPCS.CAST:
		var maker = MC.new(NPCS.look(id))
		var at := Vector2i((n % 3) * 3, n / 3) * MC.SIZE
		var poses := [["idle", "down", 0], ["walk", "side", 3], ["talk", "down", 1]]
		for k in 3: cast.blit_rect(maker.frame(poses[k][0], poses[k][1], poses[k][2]), Rect2i(0, 0, MC.SIZE, MC.SIZE), at + Vector2i(k * MC.SIZE, 0))
		n += 1
	cast.save_png("res://assets/cast.png")
	get_tree().quit()

# ---------- main menu ----------
func play_start() -> void:
	if save.seen: return set_state("shore")
	story = "THE SEA TOOK YOUR TOWN IN ONE NIGHT. YOU CAME BACK WITH A LAMP AND TWO BARE HANDS. BUILD A LIFE HERE."
	story_next = "shore"
	save.seen = true
	set_state("story")

# the current slot if it is untouched, else the first empty one
func new_game() -> void:
	if f.paths.is_empty(): return play_start()
	for n in [1, 2, 3]:
		if n != slot and not has_save(save_file(n)): return use_slot(n)
	full_note = true
	set_state("saves")

func stone(r: Rect2, label: String, action: Callable) -> void:
	var on := buttons.size() == focus and last_input != "touch"
	hud.draw_rect(r.grow(1), Color("ffffff") if on else Color("101014"))
	hud.draw_rect(r, Color("7880a0") if on else Color("707074"))
	hud.draw_rect(Rect2(r.position, Vector2(r.size.x, 2)), Color("b0b0b8"))
	hud.draw_rect(Rect2(r.position.x, r.end.y - 3, r.size.x, 3), Color("48484c"))
	for i in int(r.size.x / 7):   # speckled rock
		hud.draw_rect(Rect2(r.position + Vector2(3 + i * 7, 4 + (i * 5) % int(r.size.y - 8)), Vector2(2, 1)), Color(0, 0, 0, 0.18))
	if label != "": text(label, r.get_center().x, r.get_center().y - 2, Color("ffff80") if on else Color.WHITE, 1, true)
	buttons.append({"r": r, "a": action})

func icon_button(at: Vector2, icon: String, label: String, action: Callable) -> void:
	var on := buttons.size() == focus and last_input != "touch"
	stone(Rect2(at, Vector2(20, 20)), "", action)
	hud.draw_texture(tex["i_" + icon], at + Vector2(1, 2))
	if on: text(label, clampf(at.x + 10, 24, W - 24), at.y - 9, Color("ffff80"), 1, true)

# ---------- save files ----------
func save_file(n: int) -> String: return "user://save.json" if n == 1 else "user://save_%d.json" % n
func farm_file(n: int) -> String: return "user://farm.json" if n == 1 else "user://farm_%d.json" % n

func new_farm() -> void:
	var plots: Array = []
	for i in PLOTS: plots.append({"owned": false, "soil": 0, "crop": "", "age": 0.0, "wet": false, "fert": false})
	f = {"paths": [], "day": 1, "barn": {}, "plots": plots, "seeds": {}, "fert": 0, "tools": {"hoe": 30, "can": 40, "sickle": 30, "hammer": 10, "axe": 40},
		"animals": [], "pen": 0, "flowers": 0, "guard": 0, "cheesemaker": 0, "butchery": 0, "sold": {"fisher": 0, "farmer": 0, "rancher": 0, "woodcutter": 0, "pub": 0},
		"bought": [], "served": 0, "saplings": 0, "owed": 0, "arrow": 0, "feed": 0, "horse_feed": 0, "logs": 0, "wagon": 0, "horse": 0, "horse_fed": 0, "chopped": {}, "earned": {"farmer": 0, "rancher": 0, "woodcutter": 0}, "grown": [], "kept": [], "quest": {}, "told": [], "guide": -1, "career": "", "gender": "", "hearts": {}, "story": {}, "today": {}, "loan": {}, "notice": "", "ban": 0, "tally": {}, "pets": {}, "cat_food": 0, "dog_food": 0, "scarecrow": 0, "sprinkler": 0, "compost": 0, "raid": {}, "menu": [0, 0, 0], "lv": {}, "staff": {}}

func load_farm() -> void:
	if testing(): return
	var d = read_save(farm_file(slot))
	if d is Dictionary:
		for k in d:
			if not f.has(k): continue
			if f[k] is Dictionary: f[k].merge(d[k], true)
			else: f[k] = d[k]
	f.day = int(f.day)
	f.guide = int(f.guide)
	f.arrow = int(f.arrow)
	for k in ["served", "saplings", "feed", "horse_feed", "logs", "wagon", "horse", "horse_fed"]: f[k] = int(f[k])

func write_save() -> void:
	if testing(): return
	super.write_save()
	store_save(farm_file(slot), f)

func use_slot(n: int) -> void:
	write_save()
	Engine.set_meta("start", true)   # go straight into the game after the reload
	FileAccess.open("user://slot.txt", FileAccess.WRITE).store_string(str(n))
	get_tree().reload_current_scene()

func delete_slot(n: int) -> void:
	if doomed != n:
		doomed = n
		return
	for path in [save_file(n), farm_file(n)]:
		for file in [path, path + ".bak", path + ".tmp"]:
			if FileAccess.file_exists(file): DirAccess.remove_absolute(file)
	doomed = 0
	if n == slot: get_tree().reload_current_scene()   # the old data is still in memory

func slot_text(n: int) -> String:
	if not has_save(save_file(n)): return "SLOT %d - EMPTY" % n
	var a = read_save(save_file(n))
	var b = read_save(farm_file(n))
	var day := int(b.get("day", 1)) if b is Dictionary else 1
	var job: String = str(b.get("career", "")).to_upper() if b is Dictionary else ""
	return "SLOT %d - DAY %d  $%d  %s" % [n, day, int(a.get("coins", 0)) if a is Dictionary else 0, job]

# ---------- calendar ----------
func season() -> int: return called if called >= 0 else ((int(f.day) - 1) / 7) % 3
var called := -1   # weather typed by name (cheat, not saved); -1 follows the calendar
var typed := ""
func raining() -> bool: return season() == 1
# type "summer", "rain" or "winter"; the same name again goes back to the calendar
func type_letter(c: String) -> void:
	typed = (typed + c).right(6)
	for pair in [["summer", 0], ["rain", 1], ["winter", 2]]:
		if not typed.ends_with(pair[0]): continue
		typed = ""
		called = -1 if called == pair[1] else pair[1]
		if raining() and not f.is_empty():
			for p in f.plots:
				if p.crop != "": p.wet = true
		say("THE WEATHER TURNS: %s." % SEASONS[season()])
		return

func mult(kind: int) -> float: return YIELD[season()][kind]

func clock_text() -> String:
	var mins := int(save.clock * 24 * 60)
	return "%02d:%02d" % [mins / 60, mins % 60]

# a day runs from 06:00 to 06:00
func new_day() -> void:
	f.day = int(f.day) + 1
	f.today = {}
	f.tally = {}
	loan_day()
	f.sold = {"fisher": 0, "farmer": 0, "rancher": 0, "woodcutter": 0, "pub": 0}
	var rain := raining()
	for p in f.plots:
		if p.crop != "":
			if p.wet or rain: p.age = float(p.age) + grow_rate()
			p.wet = rain or f.sprinkler > 0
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
	var was_night := night_sleep()
	if not was_night:   # one nap a day, or sleeping twice skips whole days
		if f.today.has("nap"): return say("YOU ARE NOT TIRED. TRY AGAIN TONIGHT.")
		f.today["nap"] = true
	ipos = Vector2(124, 108)
	var before: float = save.clock
	super.sleep()
	if was_night:
		for p in f.plots:   # a full night's sleep gives watered crops one extra day
			if p.crop != "" and (p.wet or raining()): p.age = float(p.age) + grow_rate()
		if before < 0.25 or before > 0.5: new_day()
	last_clock = save.clock
	sky_from = before
	sky_to = save.clock
	sky_at = t
	play_act("sleep", SKY_WAIT + SKY_SECS + 0.8)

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
		for k in ["hoe", "can", "sickle", "hammer"]: worn += 1 if f.tools[k] > 0 else 0
		parts = [f.grown.size() / 4.0, f.earned.farmer / 3000.0, worn / 4.0 * minf(1.0, f.grown.size() / 2.0)]
	elif p == "woodcutter":
		parts = [f.served / 40.0, f.earned.woodcutter / 3000.0, f.wagon / 3.0]
	else:
		parts = [f.kept.size() / 5.0, f.earned.rancher / 3000.0, float(f.cheesemaker)]
	var done: float = (minf(1, parts[0]) + minf(1, parts[1]) + minf(1, parts[2])) / 3.0
	return HEAD_START + (1.0 - HEAD_START) * done if p in f.bought else done

func job_title(p: String) -> String: return TITLES.get(p, p.to_upper())

# the first business still in somebody else's hands
func offer() -> String:
	if f.paths.is_empty(): return ""
	for p in PATHS:
		if not has_path(p): return p
	return ""

func buy_path(p: String) -> void:
	var price: int = SELLERS[p][1]
	if has_path(p): return
	if save.coins < price: return say("%s: COME BACK WITH %d COINS." % [SELLERS[p][0], price])
	save.coins -= price
	f.bought.append(p)
	add_path(p)
	say("%s: IT IS YOURS. LOOK AFTER IT." % SELLERS[p][0])
	play("win")
	set_state("shore")

func add_path(p: String) -> void:
	if f.paths.is_empty():
		f.career = p
		f.guide = 0
		save.coins += START_MONEY
	if not has_path(p): f.paths.append(p)
	f.raid.get_or_add(p, int(f.day) + RAID_DAYS)
	show_goal = has_path("fisher")
	if p == "farmer":
		for i in 8: f.plots[i].owned = true
		f.seeds["carrot"] = int(f.seeds.get("carrot", 0)) + 6
		f.seeds["tomato"] = int(f.seeds.get("tomato", 0)) + 3
	elif p == "rancher":
		f.pen = maxi(2, int(f.pen))   # room to grow past the starting seven
		f.feed = int(f.feed) + 10
		f.flowers = maxi(3, int(f.flowers))
		for i in 2: add_animal("cow")
		for i in 3: add_animal("hen")
		for i in 2: add_animal("hive")
	if p != "fisher": save.tut = -1
	new_quest()
	write_save()

func add_animal(kind: String) -> void:
	f.animals.append({"kind": kind, "fed": true, "days": 0})
	if not kind in f.kept: f.kept.append(kind)

func start_work_dive() -> void:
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

func did(k: String) -> bool: return f.today.has(k)
func mark(k: String) -> void: f.today[k] = true

# the customer's pay was announced, so only fish and finds go through the season and the market
func adjust_catch(before: int, exclude := 0) -> void:
	var gain: int = save.coins - before - exclude
	if gain > 0: save.coins = before + exclude + market("fisher", int(round(gain * mult(0))))
	write_save()

func surface() -> void:
	bump("dive", 1)
	var landed := (haul + stowed).filter(func(i): return i.has("fish")).size()
	bump("fish", landed)
	var helped := landed * perk("cat") * 3   # your cat herds them into the net
	if helped > 0:
		save.coins += helped
		say("YOUR CAT HELPED: +%d" % helped)
	var before: int = save.coins
	pay = 0
	super.surface()
	adjust_catch(before, pay)

func crack() -> void:
	var before: int = save.coins
	super.crack()
	adjust_catch(before)

func drop_in(c: int) -> void:
	if not haul.is_empty() and haul[clampi(sel, 0, haul.size() - 1)].has("chest"): return super.drop_in(c)   # crack() adjusts itself
	var before: int = save.coins
	super.drop_in(c)
	adjust_catch(before)

# ---------- the farm, up the path behind your house ----------
func plot_rect(i: int) -> Rect2: return Rect2(610 + (i % 6) * 36, -150 + (i / 6) * 34, 30, 28)

func plot_here() -> int:
	for i in PLOTS:
		if plot_rect(i).grow(3).has_point(hpos): return i
	return -1

func in_forest(p: Vector2) -> bool: return FORESTS.any(func(r_): return r_.has_point(p))

func alive(i: int) -> bool: return f.day - int(f.chopped.get(str(i), -99)) >= REGROW_DAYS   # trees grow back
func planted(i: int) -> bool: return not alive(i) and f.day - int(f.chopped.get(str(i), -99)) == REGROW_DAYS - 1

func walkable(p: Vector2) -> bool:
	var on_bridge := BRIDGE.has_point(hpos)
	if BRIDGE.has_point(p):
		if not on_bridge: under = hpos.x < BRIDGE.position.x or hpos.x >= BRIDGE.end.x
		return true
	if on_bridge:   # under it you stay on the road, on it you stay on the lane
		if under and (p.y < BRIDGE.position.y or p.y >= BRIDGE.end.y): return false
		if not under and (p.x < BRIDGE.position.x or p.x >= BRIDGE.end.x): return false
	if p.y < 40:
		if Rect2(776, -12, 24, 60).has_point(p): return true          # the lane
		if in_forest(p):
			for i in trees.size():
				if Rect2(trees[i] - Vector2(5, 6), Vector2(10, 8)).has_point(p) and alive(i): return false
			return true
		if Rect2(BARN_DOOR.x - 42, BARN_DOOR.y - 44, 110, 46).has_point(p): return false
		for pen in PENS.values():
			if pen.has_point(p): return false
		if Rect2(596, -244, 410, 240).has_point(p): return true
		if p.y < 8: return false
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

func tree_near() -> int:
	if not has_path("woodcutter") or not in_forest(hpos): return -1
	for i in trees.size():
		if trees[i].distance_to(hpos) < 20 and alive(i): return i
	return -1

# a bare stump close by that could take a sapling
func stump_near() -> int:
	if not has_path("woodcutter") or not in_forest(hpos) or int(f.saplings) <= 0: return -1
	for i in trees.size():
		if trees[i].distance_to(hpos) < 20 and not alive(i) and not planted(i): return i
	return -1

func plant_sapling() -> void:
	var i := stump_near()
	if i < 0: return
	f.chopped[str(i)] = int(f.day) - (REGROW_DAYS - 1)
	f.saplings = int(f.saplings) - 1
	say("PLANTED. IT WILL STAND AGAIN TOMORROW.")
	play("net")
	write_save()

func farm_action() -> String:
	if wolf != Vector2.INF and wolf.distance_to(hpos) < 34 and has_path("woodcutter"): return "SWING AXE (X)"
	if hpos.y >= 8: return ""
	if tree_near() >= 0: return "CUTTING..." if chop > 0 else "CUT TREE (X)"
	if stump_near() >= 0: return "PLANT SAPLING (X)"
	if field_action() != "": return field_action()
	if PENS.values().any(func(pen): return pen.grow(12).has_point(hpos)): return "LOOK AFTER ANIMALS"
	if hpos.distance_to(BARN_DOOR) < 30: return "OPEN THE BARN"
	return ""

func interact() -> void:
	if f.notice != "":
		f.notice = ""
		return write_save()
	var what := farm_action()
	if what == "":
		if hpos.y < 8: return
		var w = near_friend()
		if near_secret() == null and near_spot() == null:
			if near_pet() >= 0: return feed_pet(near_pet())
			if hpos.distance_to(STALL_FRONT) < 24: return buy_cat_fish()
			if w != null: return talk_to(w.c)
		super.interact()
		return
	if what.begins_with("SWING"):
		wolf = Vector2.INF
		play("snap")
		return say("THE WOLF RUNS OFF.")
	if what.begins_with("CUT"): return start_chop()
	if what == "PLANT SAPLING (X)": return plant_sapling()
	if what.begins_with("LOOK"): return set_state("ranch")
	if what.begins_with("OPEN"): return set_state("barn")
	if not job.is_empty(): return
	var word: String = what.get_slice(" ", 0)
	if WORK.has(word):
		job = {"what": what, "plot": plot_here(), "at": 0.0, "dur": float(WORK[word][1])}
		if word == "PLANT" and int(f.seeds.get(seed_name(), 0)) <= 0: job.dur = 0.0   # say so at once
		if job.dur <= 0.0 or (testing() and not has_meta("slow")): return finish_job()
		play_act(WORK[word][0], job.dur)
		play("click")
		return
	do_field(what, plot_here())

func finish_job() -> void:
	var done := job
	job = {}
	act = ""
	do_field(done.what, done.plot)

func job_step(dt: float) -> void:
	if job.is_empty(): return
	if input_dir().length() > 0.2 or plot_here() != job.plot:
		job = {}   # walking off leaves the work undone
		act = ""
		return
	job.at += dt
	if job.at >= job.dur: finish_job()

func do_field(what: String, at_plot: int) -> void:
	var p: Dictionary = f.plots[at_plot]
	if what.begins_with("BUY"):
		if save.coins < 60: return say("LAND COSTS 60.")
		save.coins -= 60
		p.owned = true
	elif what.begins_with("DIG"):
		if wear("hoe"):
			p.soil = 1
	elif what.begins_with("PLANT"):
		if int(f.seeds.get(seed_name(), 0)) <= 0: return say("NO SEEDS. TRY THE SEED SHOP.")
		f.seeds[seed_name()] = int(f.seeds[seed_name()]) - 1
		p.crop = seed_name()
		bump("plant", 1)
		p.age = 0.0
		p.wet = season() == 1
		p.fert = false
	elif what.begins_with("WATER"):
		if wear("can"):
			p.wet = true
			bump("water", 1)
	elif what == "HARVEST":
		if not wear("sickle"): return
		var n := stock(p.crop, maxi(1, int(round((1.5 if p.fert else 1.0) * mult(1)))))
		if not p.crop in f.grown: f.grown.append(p.crop)
		if randf() < 0.2 * perk("cat"): n += stock(p.crop, 1)   # no mice in your field
		if f.scarecrow and randf() < 0.25: n += stock(p.crop, 1)   # no crows either
		say("+%d %s" % [n, p.crop.to_upper()])
		bump("harvest", 1)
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
	bump("feed", fed)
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
		if randf() < 0.15 * perk("dog"): amount += 1   # calm, guarded animals give more
		n += stock(ANIMALS[a.kind][1], amount)
	say("COLLECTED %d." % n)
	bump("collect", n)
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

# ---------- wood ----------
func horse_level() -> int: return 0 if int(f.horse) == 0 else mini(3, 1 + int(f.horse_fed) / 10)

func log_room() -> int:
	if int(f.wagon) == 0: return 2
	if int(f.horse) == 0: return 10
	return [15, 25, 40][mini(int(f.wagon), horse_level()) - 1]

func chop_secs() -> float: return 1.2 if testing() else 2.4

func start_chop() -> void:
	if chop > 0 or tree_near() < 0: return
	if int(f.logs) >= log_room(): return say("YOU CANNOT CARRY MORE. SELL AT THE MILL.")
	if not wear("axe"): return
	chop = chop_secs()
	chop_tree = tree_near()
	play("click")

func fell() -> void:
	f.chopped[str(chop_tree)] = int(f.day)
	f.logs = mini(log_room(), int(f.logs) + 2)
	var drop := randf() < SAPLING_CHANCE
	if drop: f.saplings = int(f.saplings) + 1
	say("TIMBER! LOGS %d/%d%s" % [f.logs, log_room(), "  +1 SAPLING" if drop else ""])
	play_act("cheer", 0.8)
	play("win")
	bump("chop", 1)
	write_save()

func sell_logs() -> void:
	if int(f.logs) == 0: return say("YOU HAVE NO LOGS.")
	var n := mini(int(f.logs), maxi(0, CAP - int(f.sold.woodcutter)) / LOG_PRICE)
	if n == 0: return say("THE MILL HAS ENOUGH FOR TODAY.")
	f.logs = int(f.logs) - n
	f.sold.woodcutter = int(f.sold.woodcutter) + n * LOG_PRICE
	f.earned.woodcutter = int(f.earned.woodcutter) + n * LOG_PRICE
	save.coins += n * LOG_PRICE
	say("SOLD %d LOGS FOR %d." % [n, n * LOG_PRICE])
	bump("logs", n)
	play("coin")
	write_save()

# ---------- the pub ----------
# what Barnaby sells over the counter while the pub is still his, dearer than the daily order pays
func pub_goods() -> Array:
	return ["bread", "egg", "milk", "goat milk", "carrot", "potato", "tomato", "cabbage", "cheese", "honey"].map(func(item):
		var price: int = 20 if item == "bread" else int(VALUE[item] * 1.6)
		return ["%s %d (%d)" % [item.to_upper(), price, have(item)], price, stock.bind(item, 1)])

func pub_screen() -> void:
	panel(Rect2(8, 8, 304, 164))
	text("THE PUB   COINS %d" % save.coins, 160, 14, Color("ffd850"), 1, true)
	if not has_path("woodcutter"):
		text("BARNABY RUNS THIS PUB. WHAT WILL IT BE?", 160, 26, Color("80e8a0"), 1, true)
		var goods := pub_goods()
		for i in goods.size():
			btn(Rect2(14 + (i % 2) * 148, 36 + (i / 2) * 17, 144, 13), goods[i][0], pub.bought.bind(buy_item.bind(goods[i])))
		btn(Rect2(60, 135, 200, 15), "BUY THE PUB - %d" % SELLERS.woodcutter[1], pub.bought.bind(buy_path.bind("woodcutter")))
	else:
		pub.menu_screen()
	for i in TREATS[5].size():   # dive food, moved here from the old bakery
		var treat: Array = TREATS[5][i]
		btn(Rect2(14 + i * 99, 119, 94, 13), "%s %d" % [treat[1], treat[2]], pub.bought.bind(buy_treat.bind(treat)))
	btn(Rect2(110, 153, 100, 14), "LEAVE", back)
	pub.draw_fx()

func feed_horse() -> void:
	if int(f.horse) == 0 or int(f.horse_feed) <= 0: return
	f.horse_feed = int(f.horse_feed) - 1
	f.horse_fed = int(f.horse_fed) + 1
	say("YOUR HORSE IS LEVEL %d." % horse_level())
	play("click")
	write_save()

# ---------- night, wolves and waking up ----------
func asleep() -> bool: return save.clock >= 23.0 / 24 or save.clock < 0.25

func enter(i: int) -> void:
	if asleep() and SPOTS[i][2] != 7: return say("THEY ARE ASLEEP. COME BACK AFTER 06:00.")
	if SPOTS[i][2] in [BANK, DEPOT, PUB]:
		play("click")
		return set_state({BANK: "bank", DEPOT: "depot", PUB: "pub"}[SPOTS[i][2]])
	super.enter(i)

func home_of(p: Vector2) -> Vector2:
	var best := Vector2.ZERO
	var far := 1e9
	for s in SPOTS:
		if s[2] != -1 and p.distance_to(s[0]) < far:
			far = p.distance_to(s[0])
			best = s[0] + Vector2(0, 4)
	return best

# ---------- the sky while you sleep ----------
func sky_playing() -> bool: return state == "inside" and t < sky_at + SKY_WAIT + SKY_SECS

# the time shown part way through; time only ever runs forward
func sky_clock(k: float) -> float: return fposmod(sky_from + fposmod(sky_to - sky_from, 1.0) * k, 1.0)

func room_step(dt: float) -> void:
	if sky_playing():
		hstep = 0.0
		return
	super.room_step(dt)

func draw_sky() -> void:
	var k := smoothstep(0.0, 1.0, clampf((t - sky_at - SKY_WAIT) / SKY_SECS, 0.0, 1.0))
	var c := sky_clock(k)
	var dark := clampf(cos(c * TAU) * 1.6 + 0.2, 0.0, 1.0)
	var dusk := 1.0 - absf(dark * 2.0 - 1.0)
	var top := Color("68b8f8").lerp(Color("0c1030"), dark)
	var low := Color("d0ecff").lerp(Color("283468"), dark).lerp(Color("f89858"), dusk * 0.85)
	for i in 18: hud.draw_rect(Rect2(0, i * 10, W, 10), top.lerp(low, i / 17.0))
	for i in 50: hud.draw_rect(Rect2((i * 67) % W, (i * 37) % 100, 1, 1), Color(1, 1, 1, dark * (0.6 + 0.4 * sin(t * 4 + i))))
	var sun := (c - 0.25) / 0.5
	if sun >= 0.0 and sun <= 1.0:
		var at := Vector2(20 + 280 * sun, 140 - 110 * sin(PI * sun))
		hud.draw_circle(at, 16, Color(1.0, 0.85, 0.4, 0.3))
		hud.draw_circle(at, 10, Color("ffe060"))
	var moon := fposmod(c - 0.75, 1.0) / 0.5
	if moon <= 1.0:
		var at := Vector2(20 + 280 * moon, 140 - 110 * sin(PI * moon))
		hud.draw_circle(at, 9, Color("e8ecf8"))
		hud.draw_circle(at + Vector2(4, -3), 8, top)
	for i in 4:
		var x := fposmod(i * 97.0 + t * 9, W + 60.0) - 30
		var puff := Color(1, 1, 1, 0.75 * (1.0 - dark))
		for part in [Rect2(x, 40 + i * 14, 28, 6), Rect2(x + 6, 36 + i * 14, 14, 4)]: hud.draw_rect(part, puff)
	var town := Color("2c4860").lerp(Color("080a18"), dark)
	for i in 9:   # roofs against the sky, lamps lit at night
		var x := i * 38 - 8
		var y := 130 + (i * 13) % 17
		hud.draw_rect(Rect2(x, y, 34, 180 - y), town)
		hud.draw_colored_polygon(PackedVector2Array([Vector2(x - 3, y), Vector2(x + 17, y - 12), Vector2(x + 37, y)]), town)
		if dark > 0.4: hud.draw_rect(Rect2(x + 8 + i % 3 * 6, y + 8, 4, 5), Color("ffd870"))
	hud.draw_rect(Rect2(0, 164, W, 16), low.darkened(0.45))
	var mins := int(c * 1440.0)
	text("%02d:%02d" % [mins / 60, mins % 60], 160, 8, Color.WHITE, 2, true)
	text("SLEEPING..." if k < 0.95 else ("GOOD MORNING!" if sky_to > 0.25 and sky_to < 0.5 else "GOOD EVENING!"), 160, 170, Color("ffd850"), 1, true)
	buttons.clear()
	buttons.append({"r": Rect2(0, 0, W, H), "a": func(): sky_at = -10.0})

# ---------- pets: feed a stray for three days and it is yours ----------
func love(i: int) -> int: return int(f.pets.get(str(i), 0))

# how strongly the best cat or dog helps: 0 none, 1 to 3
func perk(kind: String) -> int:
	var best := 0
	for i in PETS.size():
		if PETS[i][0] == kind: best = maxi(best, love(i) - 2)
	return best

func near_pet() -> int:
	for i in pet_at.size():
		if not f.today.has("pet%d" % i) and pet_at[i].distance_to(hpos) < 22: return i
	return -1

func feed_pet(i: int) -> void:
	if f.today.has("pet%d" % i): return   # one meal a day
	var kind: String = PETS[i][0]
	var food := kind + "_food"
	if int(f[food]) <= 0:
		play("bad")
		return say("%s LOOKS HUNGRY. BUY %s." % [PETS[i][1], "CAT FISH AT THE FISH STALL" if kind == "cat" else "A DOG BONE AT THE BUTCHER"])
	f[food] = int(f[food]) - 1
	f.today["pet%d" % i] = true
	f.pets[str(i)] = mini(5, love(i) + 1)
	play("win")
	if love(i) == 3: say("%s IS YOURS NOW! %s" % [PETS[i][1], "CATS HELP FISHING AND FARMING." if kind == "cat" else "DOGS GUARD TREES AND ANIMALS."])
	else: say("%s LOVES IT. HEARTS %d/5" % [PETS[i][1], love(i)])
	write_save()

func buy_cat_fish() -> void:
	if save.coins < CAT_FISH: return say("CAT FISH COSTS %d." % CAT_FISH)
	save.coins -= CAT_FISH
	f.cat_food = int(f.cat_food) + 1
	play("coin")
	say("CAT FISH: %d IN YOUR BAG." % f.cat_food)
	write_save()

# yours follow you about; strays potter near home
func pet_step(dt: float) -> void:
	var behind := -Vector2.RIGHT if hdir == "right" else (Vector2.RIGHT if hdir == "left" else (Vector2.DOWN if hdir == "up" else Vector2.UP))
	var n := 0
	for i in pet_at.size():
		if love(i) < 3:
			pet_at[i] = PETS[i][5] + Vector2(sin(t * 0.4 + i * 2.0) * 9.0, 0)
			continue
		var to := hpos + behind * (15.0 + n * 9.0)
		n += 1
		if pet_at[i].distance_to(to) > 220: pet_at[i] = to
		elif pet_at[i].distance_to(to) > 3: pet_at[i] = pet_at[i].move_toward(to, 70 * dt)

func draw_pet(i: int) -> void:
	var at: Vector2 = pet_at[i]
	var moving: bool = love(i) >= 3 and at.distance_to(hpos) > 30
	var left := hpos.x < at.x if love(i) >= 3 else cos(t * 0.4 + i * 2.0) < 0
	var tx: Texture2D = tex["pet%d_%d" % [i, int(t * 8) % 2 if moving or love(i) < 3 else 0]]
	draw_rect(Rect2(at.x - 6, at.y - 2, 12, 3), Color(0, 0, 0, 0.25))
	draw_set_transform(at.round() - draw_cam, 0, Vector2(-1 if left else 1, 1))
	draw_texture(tx, Vector2(-tx.get_width() / 2.0, -tx.get_height() + 1))
	draw_set_transform(-draw_cam)
	for h in love(i):   # a row of little hearts
		draw_rect(Rect2(at.x - 10 + h * 4, at.y - 15, 3, 2), Color("e85068"))

# ---------- growing, shown as it happens ----------
func grow_rate() -> float: return (0.5 if season() == 2 else 1.0) * (1.25 if f.compost else 1.0)

# crops and animals count whole days; a day turns over at 06:00
func day_done() -> float: return fposmod(save.clock - 0.25, 1.0)

func growth(p: Dictionary) -> float:
	var need: float = CROPS[p.crop][2]
	var today := day_done() * grow_rate() if p.wet else 0.0
	return clampf((float(p.age) + today) / need, 0.0, 1.0 if ripe(p) else 0.99)

# "about N minutes" of real play until it can be picked
func grow_words(p: Dictionary) -> String:
	var crop: String = p.crop.to_upper()
	if ripe(p): return crop + ": READY TO PICK"
	if not p.wet: return "%s: NEEDS WATER (%d%%)" % [crop, int(growth(p) * 100)]
	var mornings := ceili((CROPS[p.crop][2] - float(p.age)) / grow_rate())
	var mins := ceili((mornings - day_done()) * DAY_SECONDS / 60.0)
	return "%s: %d%%, ABOUT %d MIN" % [crop, int(growth(p) * 100), maxi(1, mins)]

func mini_bar(at: Vector2, w: float, k: float, colour: Color) -> void:
	draw_rect(Rect2(at.x - 1, at.y - 1, w + 2, 5), Color("181020"))
	draw_rect(Rect2(at, Vector2(w, 3)), Color("404858"))
	draw_rect(Rect2(at, Vector2(w * clampf(k, 0, 1), 3)), colour)

# seed choice with pictures, how long the crop underfoot needs, and work in progress
func field_hud() -> void:
	var at := hub_cam()
	if job.size() > 0 or chop > 0:
		var k: float = job.at / job.dur if job.size() > 0 else 1.0 - chop / chop_secs()
		var head := hpos - at + Vector2(-20, -42)
		hud.draw_rect(Rect2(head - Vector2(1, 1), Vector2(42, 7)), Color("181020"))
		hud.draw_rect(Rect2(head, Vector2(40.0 * clampf(k, 0, 1), 5)), Color("f8d048"))
		var word: String = job.what.get_slice(" ", 0) if job.size() > 0 else "CHOP"
		text("%s %d%%" % [word, int(k * 100)], head.x + 20, head.y - 9, Color.WHITE, 1, true)
	if not (hpos.y < 0 and hpos.x > 576 and hpos.x < 1032 and has_path("farmer")): return
	var here := plot_here()
	if here >= 0 and f.plots[here].crop != "":
		hud.draw_rect(Rect2(82, 24, 164, 11), Color("181020"))
		text(grow_words(f.plots[here]), 164, 27, Color("ffe060"), 1, true)
	var names := CROPS.keys()
	for n in names.size():
		var r := Rect2(84 + n * 42, 40, 40, 16) if thumbs else Rect2(4, 96 + n * 17, 40, 16)   # thumbs own the lower left
		btn(r, "", func(): seed_sel = n, seed_sel == n)
		hud.draw_texture(tex["i_" + names[n]], r.position + Vector2(2, 0))
		text(str(int(f.seeds.get(names[n], 0))), r.position.x + 29, r.position.y + 6, Color.WHITE, 1, true)

# ---------- the bank ----------
func borrow(i: int) -> void:
	if not f.loan.is_empty() or int(f.day) < int(f.ban): return
	save.coins += LOANS[i][0]
	f.loan = {"owed": LOANS[i][1], "due": int(f.day) + LOAN_DAYS}
	play("coin")
	write_save()

func repay(n: int) -> void:
	if f.loan.is_empty(): return
	n = mini(n, mini(save.coins, int(f.loan.owed)))
	if n <= 0: return say("YOU HAVE NO COINS TO PAY WITH.")
	save.coins -= n
	f.loan.owed = int(f.loan.owed) - n
	if f.loan.owed <= 0:
		f.loan = {}
		say("LOAN PAID OFF. WELL DONE.")
		play("win")
	else: play("coin")
	write_save()

func loan_day() -> void:
	if f.loan.is_empty(): return
	if int(f.day) == int(f.loan.due):
		f.notice = "THE BANK: PAY %d COINS TODAY, OR WE TAKE YOUR THINGS." % int(f.loan.owed)
	elif int(f.day) > int(f.loan.due): seize()

# coins, then goods, animals, horse, wagon and land. never tools, boat, net or home.
func seize() -> void:
	var debt := int(f.loan.owed)
	var taken: Array = []
	var cash := mini(save.coins, debt)
	save.coins -= cash
	debt -= cash
	if cash > 0: taken.append("%d COINS" % cash)
	var goods := 0
	for item in VALUE:
		while debt > 0 and have(item) > 0:
			f.barn[item] = have(item) - 1
			debt -= VALUE[item]
			goods += 1
	if goods > 0: taken.append("BARN GOODS: %d" % goods)
	var beasts := 0
	while debt > 0 and not f.animals.is_empty():
		debt -= ANIMALS[f.animals.pop_back().kind][0] / 2
		beasts += 1
	if beasts > 0: taken.append("ANIMALS: %d" % beasts)
	if debt > 0 and int(f.horse) > 0:
		f.horse = 0
		debt -= 125
		taken.append("YOUR HORSE")
	while debt > 0 and int(f.wagon) > 0:
		f.wagon = int(f.wagon) - 1
		debt -= [75, 150, 250][int(f.wagon)]
		if not "YOUR WAGON" in taken: taken.append("YOUR WAGON")
	var land := 0
	for i in range(f.plots.size() - 1, -1, -1):
		var p: Dictionary = f.plots[i]
		if debt <= 0 or not p.owned: continue
		p.owned = false
		p.crop = ""
		p.soil = 0
		debt -= 30
		land += 1
	if land > 0: taken.append("FIELD PLOTS: %d" % land)
	# selling above the debt is paid back to you
	save.coins += maxi(0, -debt)
	f.loan = {}
	f.ban = int(f.day) + LOAN_DAYS
	f.notice = "THE BANK SEIZED " + (", ".join(taken) if taken else "NOTHING, YOU HAD NOTHING") + "."
	play("bad")

func bank_screen() -> void:
	panel(Rect2(8, 8, 304, 164))
	hud.draw_texture_rect(npc_frame(400, "talk", "down", int(t * 4) % 4), Rect2(14, 12, 48, 48), false)
	text("THE BANK   COINS %d" % save.coins, 170, 16, Color("ffd850"), 1, true)
	if not f.loan.is_empty():
		para("YOU OWE %d. PAY BY THE END OF DAY %d (TODAY IS DAY %d)." % [int(f.loan.owed), int(f.loan.due), int(f.day)], 180, 32, 36)
		para("IF YOU DO NOT, WE SEIZE COINS, GOODS, ANIMALS, HORSE, WAGON AND LAND.", 160, 66, 44)
		btn(Rect2(70, 100, 80, 16), "PAY 100", repay.bind(100))
		btn(Rect2(170, 100, 80, 16), "PAY ALL", repay.bind(int(f.loan.owed)))
	elif int(f.day) < int(f.ban):
		para("NO NEW LOANS FOR YOU UNTIL DAY %d." % int(f.ban), 160, 70, 40)
	else:
		para("BORROW NOW, PAY BACK IN %d DAYS. MISS IT AND WE SEIZE YOUR THINGS." % LOAN_DAYS, 180, 32, 36)
		for i in LOANS.size():
			btn(Rect2(70, 70 + i * 22, 180, 16), "BORROW %d - PAY BACK %d" % LOANS[i], borrow.bind(i))
	btn(Rect2(130, 148, 60, 14), "LEAVE", back)

# ---------- the sell depot: everything you have, in one place ----------
func sell_all() -> void:
	var before: int = save.coins
	for item in VALUE:
		var had := have(item) + 1
		while have(item) > 0 and have(item) < had:
			had = have(item)
			sell(item)
	if int(f.logs) > 0: sell_logs()
	say("SOLD FOR %d COINS." % (save.coins - before) if save.coins > before else "NOTHING TO SELL RIGHT NOW.")
	write_save()

func sell_one(item: String) -> void:
	sell(item)
	play("coin")
	write_save()

func depot_screen() -> void:
	panel(Rect2(8, 8, 304, 164))
	text("SELL DEPOT   COINS %d" % save.coins, 160, 14, Color("ffd850"), 1, true)
	var items: Array = VALUE.keys().filter(func(i): return have(i) > 0)
	for i in items.size():
		btn(Rect2(14 + (i % 2) * 148, 26 + (i / 2) * 15, 144, 13), "%s X%d  +%d" % [items[i].to_upper(), have(items[i]), VALUE[items[i]]], sell_one.bind(items[i]))
	var y := 26 + ((items.size() + 1) / 2) * 15
	if int(f.logs) > 0: btn(Rect2(14, y, 144, 13), "LOGS X%d  +%d EACH" % [f.logs, LOG_PRICE], sell_logs)
	if grown_pig() >= 0: btn(Rect2(162, y, 144, 13), "SELL A GROWN PIG", func():
		part_pig(false)
		sell_one("pig"))
	if items.is_empty() and int(f.logs) == 0 and grown_pig() < 0: text("YOU HAVE NOTHING TO SELL YET.", 160, 80, Color.WHITE, 1, true)
	btn(Rect2(60, 153, 100, 14), "SELL ALL", sell_all)
	btn(Rect2(170, 153, 90, 14), "LEAVE", back)

# ---------- daily missions ----------
func mission(path: String) -> Array: return MISSIONS[path][int(f.day) % 3]

func bump(kind: String, n: int) -> void:
	for path in f.paths:
		var m := mission(path)
		if m[0] != kind or n <= 0: continue
		var was := int(f.tally.get(path, 0))
		f.tally[path] = was + n
		if was < m[1] and was + n >= m[1]:
			save.coins += m[2]
			say("MISSION DONE: %s. +%d" % [m[3], m[2]])
			play("win")
			write_save()

func missions_done() -> int:
	return f.paths.filter(func(p): return int(f.tally.get(p, 0)) >= mission(p)[1]).size()

func missions_screen() -> void:
	panel(Rect2(8, 8, 304, 164))
	text("TODAY'S MISSIONS - DAY %d" % f.day, 160, 16, Color("ffd850"), 1, true)
	var y := 34
	for path in f.paths:
		var m := mission(path)
		var got := mini(int(f.tally.get(path, 0)), m[1])
		text(job_title(path), 20, y, Color("80e8a0"))
		text(m[3], 20, y + 10, Color.WHITE)
		text("DONE" if got >= m[1] else "%d/%d  +%d" % [got, m[1], m[2]], 240, y + 10, Color("ffd850"))
		y += 26
	btn(Rect2(130, 150, 60, 14), "BACK", back)

# ---------- friends ----------
func hearts(id: int) -> int: return mini(5, int(f.hearts.get(str(id), 0)) / 10)
func befriend(id: int, pts: int) -> void: f.hearts[str(id)] = mini(50, int(f.hearts.get(str(id), 0)) + pts)

func near_friend():
	for w in walkers:
		if NPCS.FRIENDS.has(w.c) and not w.get("gone", false) and w.p.distance_to(hpos) < 26: return w
	return null

func talk_to(id: int) -> void:
	friend = id
	friend_says = NPCS.FRIENDS[id].hello[int(f.day) % 2]
	play("click")
	if not f.today.has("talk%d" % id):
		f.today["talk%d" % id] = true
		befriend(id, 2)
		write_save()
	set_state("friend")

func stock_of(item: String) -> int: return int(f.logs) if item == "logs" else have(item)

func take(item: String, n: int) -> void:
	if item == "logs": f.logs = int(f.logs) - n
	else: f.barn[item] = have(item) - n

func buy_bread() -> void:
	if save.coins < 20:
		friend_says = "BREAD COSTS 20 COINS."
		return
	save.coins -= 20
	stock("bread", 1)
	play("click")
	write_save()

func gift(item: String) -> void:
	if f.today.has("gift%d" % friend):
		friend_says = "YOU SPOIL ME. MAYBE TOMORROW."
		return
	if stock_of(item) <= 0: return
	take(item, 1)
	f.today["gift%d" % friend] = true
	var rank: int = NPCS.FRIENDS[friend].likes.find(item)
	befriend(friend, 8 if rank == 0 else (5 if rank == 1 else 3))
	friend_says = ["I LOVE IT! HOW DID YOU KNOW?", "OH, I LIKE THIS. THANK YOU.", "THAT'S KIND OF YOU."][rank if rank >= 0 else 2]
	friend_glad = t + 1.5
	play("win")
	write_save()

# the next part of their story, or nothing when it is finished
func chapter(id: int) -> Array:
	var at := int(f.story.get(str(id), 0))
	var all: Array = NPCS.FRIENDS[id].story
	return all[at] if at < all.size() else []

func help_friend() -> void:
	var c := chapter(friend)
	if c.is_empty() or hearts(friend) < c[0] or stock_of(c[2]) < c[3]: return
	take(c[2], c[3])
	f.story[str(friend)] = int(f.story.get(str(friend), 0)) + 1
	befriend(friend, 10)
	save.coins += c[5]
	friend_says = c[4]
	friend_glad = t + 2.5
	play("win")
	write_save()

func friend_screen() -> void:
	var id := friend
	panel(Rect2(8, 8, 304, 164))
	var anim := "cheer" if t < friend_glad else "talk"
	hud.draw_texture_rect(npc_frame(id, anim, "down", int(t * 5) % 4), Rect2(14, 12, 64, 64), false)
	text(NPCS.CAST[id][0], 84, 16, Color("80e8a0"))
	for i in 5:
		var at := Vector2(84 + i * 11, 27)
		for r in [[1,0,2,1],[5,0,2,1],[0,1,8,2],[1,3,6,1],[2,4,4,1],[3,5,2,1]]:
			hud.draw_rect(Rect2(at + Vector2(r[0], r[1]), Vector2(r[2], r[3])), Color("e85068") if i < hearts(id) else Color("505878"))
	para(friend_says, 192, 40, 34)
	voice(friend_says, 280.0 + friend * 70.0)
	var c := chapter(id)
	if c.is_empty():
		text("THEIR STORY IS COMPLETE.", 160, 86, Color("ffd850"), 1, true)
	elif hearts(id) < c[0]:
		text("GET %d HEARTS TO HEAR MORE." % c[0], 160, 86, Color("a8c0e0"), 1, true)
	else:
		para(c[1], 160, 76, 44)
		btn(Rect2(80, 96, 160, 14), "GIVE %d %s (HAVE %d)" % [c[3], c[2].to_upper(), stock_of(c[2])], help_friend, stock_of(c[2]) >= c[3])
	text("GIFT", 16, 112, Color("a8c0e0"))
	var items: Array = (["bread"] + VALUE.keys()).filter(func(i): return have(i) > 0)
	for i in items.size():   # five across, so all thirteen fit
		btn(Rect2(13 + (i % 5) * 59, 119 + (i / 5) * 12, 57, 11), "%s %d" % [items[i].to_upper(), have(items[i])], gift.bind(items[i]))
	btn(Rect2(16, 156, 100, 13), "BUY BREAD 20", buy_bread)
	text("COINS %d" % save.coins, 160, 160, Color("ffd850"), 1, true)
	btn(Rect2(240, 156, 64, 13), "BYE", back)

# off-screen villagers never move by themselves, so the routine walks them
func routine(dt: float) -> void:
	var view := Rect2(hub_cam(), Vector2(W, H)).grow(24)
	for w in walkers:
		if not NPCS.FRIENDS.has(w.c) or w.p.distance_to(hpos) < 26: continue
		var to := NPCS.spot(w.c, save.clock * 24.0)
		if w.p.distance_to(to) <= 30: continue
		if not view.has_point(w.p) and not view.has_point(to):
			w.p = to
			continue
		var step := Vector2(signf(to.x - w.p.x), 0) if absf(to.x - w.p.x) > 4 else Vector2(0, signf(to.y - w.p.y))
		w.v = step * 24
		w.d = facing(step)
		w.wait = 0.5
		if not view.has_point(w.p): w.p += w.v * dt

func hub_step(dt: float) -> void:
	if asleep():   # everyone heads for the nearest door
		var awake := Rect2(hub_cam(), Vector2(W, H)).grow(24)
		for w in walkers:
			w.wait = 9.0
			w.v = Vector2.ZERO
			if w.get("gone", false): continue
			var door_at := home_of(w.p)
			if not awake.has_point(w.p) or w.p.distance_to(door_at) < 3:
				w.p = door_at
				w.gone = true
			else: w.p = w.p.move_toward(door_at, 30 * dt)
	else:
		for w in walkers:
			if w.get("gone", false):
				w.gone = false
				w.p.y += 40
				w.wait = 0.5
		routine(dt)
	super.hub_step(dt)
	pet_step(dt)
	job_step(dt)

func forest_step(dt: float) -> void:
	if chop > 0:
		chop -= dt
		if input_dir().length() > 0.2: chop = -1.0
		elif chop <= 0: fell()
	if not in_forest(hpos):
		wolf = Vector2.INF
		return
	if wolf == Vector2.INF:
		if randf() < dt * (0.09 if night() > 0.5 else 0.008):
			wolf = hpos + Vector2.from_angle(randf() * TAU) * 130
			say("A WOLF! GET TO THE ROAD OR SWING YOUR AXE.")
			play("bad")
		return
	wolf = wolf.move_toward(hpos, 44 * dt)
	if perk("dog") > 0 and wolf.distance_to(hpos) < 34:
		wolf = Vector2.INF
		play("snap")
		return say("YOUR DOG CHASES THE WOLF AWAY!")
	if wolf.distance_to(hpos) < 8: mauled()

func mauled() -> void:
	wolf = Vector2.INF
	chop = -1.0
	f.logs = 0
	died = true
	rumble(1.0, 1.0, 0.6)
	play("bad")
	write_save()
	set_state("shore")

func start_dive() -> void:
	died = false
	super.start_dive()
	# the shark comes back every few days, under the pier, until you beat it
	if not testing() and save.tut < 0 and event != 4 and raid_due("fisher") and randf() < RARE_DIVE:
		enemies.append({"p":Vector2(pos.x, 420), "k":3, "hp":30, "cool":0.0, "flash":0.0, "back":Vector2.ZERO, "guard":true})
		say("SOMETHING HUGE CIRCLES BELOW THE PIER...")

# ---------- recurring boss fights, one per job ----------
const RAID_DAYS := 4   # quiet days after a fight, plus up to 6 random ones
const RARE_DIVE := 0.12   # chance per dive once the shark is due
const RARE_LAND := 1.0 / 240   # chance per second spent where a land boss strikes
const RAIDS := {"fisher": "shark", "farmer": "mole", "rancher": "eagle", "woodcutter": "wolf"}

func raid_due(path: String) -> bool: return has_path(path) and int(f.day) >= int(f.raid.get(path, 1))

# a land boss strikes where the thing it wants is
func raid_target() -> String:
	if raid_due("farmer") and plot_here() >= 0 and f.plots[plot_here()].crop != "": return "farmer"
	if raid_due("rancher") and PENS.values().any(func(pen): return pen.has_point(hpos)) and not f.animals.is_empty(): return "rancher"
	if raid_due("woodcutter") and in_forest(hpos): return "woodcutter"
	return ""

func raid_step() -> void:
	if save.tut >= 0 or guide_on() or not job.is_empty(): return
	if randf() > RARE_LAND / 60.0: return   # called every frame
	var path := raid_target()
	if path != "": raid_start(path)

func raid_start(path: String) -> void:
	chop = -1.0
	wolf = Vector2.INF
	fight = BOSS.new(self, RAIDS[path])
	set_state("boss")
	say("%s! TIE IT UP BEFORE YOUR GRIT RUNS OUT." % fight.words.name)

func raid_over(path: String) -> void:
	f.raid[path] = int(f.day) + RAID_DAYS + randi() % 7

func land_path() -> String: return RAIDS.find_key(fight.kind)

func boss_won() -> void:
	if fight.kind == "shark":
		raid_over("fisher")
		return super.boss_won()
	raid_over(land_path())
	var prize: int = 150 + 50 * f.paths.size()
	save.coins += prize
	set_state("shore")
	say("%s RETREATS! +%d COINS" % [fight.words.name, prize])
	write_save()

func boss_lost() -> void:
	if fight.kind == "shark":
		raid_over("fisher")
		return super.boss_lost()
	var path := land_path()
	raid_over(path)
	var lost := ""
	if path == "farmer":
		var n := 0
		for q in f.plots:
			if q.crop != "" and n < 4:
				q.crop = ""
				q.soil = 0
				n += 1
		lost = "THE MOLE DUG UP %d PLOTS." % n
	elif path == "rancher":
		lost = "THE EAGLE FOUND NOTHING IT COULD CARRY."
		for prey in ["hen", "goat", "pig", "cow"]:
			var found: Array = f.animals.filter(func(a): return a.kind == prey)
			if found.is_empty(): continue
			f.animals.erase(found[-1])
			lost = "THE EAGLE TOOK A %s." % prey.to_upper()
			break
	else:
		f.logs = 0
		hpos = Vector2(300, 20)   # chased back to the road
		lost = "THE WOLF SCATTERED YOUR LOGS."
	play("bad")
	set_state("shore")
	say(lost)
	write_save()

func boss_flee() -> void:
	if fight.kind == "shark": return super.boss_flee()
	boss_lost()   # walking away from a land boss gives it what it came for

func fail(why: String) -> void:
	if save.tut < 0: died = true
	super.fail(why)

# ---------- the four farm shops ----------
# ---------- shop displays: walk up to a thing and buy it ----------
# [label, price (-1: nothing to pay), what buying does, sprite or ""]
func displays() -> Array:
	var id: int = SPOTS[room][2]
	var list: Array = []
	if id <= 2:
		shop_id = id
		for i in UPS.size():
			if not UPS[i][0] in [["dmg","rate","range"],["net","bag"],["tank","fins","lamp"]][id]: continue
			var full: bool = save[UPS[i][0]] >= UPS[i][3]
			list.append(["%s %d%s" % [UPS[i][1], save[UPS[i][0]], " MAX" if full else ""], -1 if full else up_price(i), buy.bind(i), ""])
		if id == 0:
			for i in GUNS.size():
				list.append([GUNS[i][0], -1 if i in save.guns else GUNS[i][1], gun_button.bind(i), ""])
	elif id in [5, 6]:
		for item in TREATS[id]: list.append([item[1], item[2], buy_treat.bind(item), ""])
	elif id == 8:
		for i in DECOR.size(): list.append([DECOR[i][0], -1 if i in save.decor else DECOR[i][1], buy_decor.bind(i), ""])
	elif id >= 12 and id <= 17:
		store_tab = id - 12
		for e in store_items():
			var kind: String = e[0].get_slice(" (", 0).to_lower().replace("bees + queen", "hive")
			list.append([e[0], e[1] if e[1] > 0 else -1, buy_item.bind(e), kind if tex.has(kind) else ("pig" if "PIG" in e[0] else "")])
	for item in list:   # animals are shown as themselves, everything else as its picture
		var key: String = ICONS.key_for(item[0])
		if item[3] == "" and key != "": item[3] = "i_" + key
	return list

func display_at(i: int) -> Vector2: return Vector2(66 + (i % 6) * 37.5, 122 + (i / 6) * 30)

func near_display() -> int:
	for i in displays().size():
		if ipos.distance_to(display_at(i)) < 17: return i
	return -1

func room_action() -> String:
	return "BUY" if near_display() >= 0 else super.room_action()

# a short, unmistakable name: the thing itself, not the verb or the first word
func stand_name(label: String) -> String:
	for pair in [["REPAIR ", ""], ["GUN ", ""], ["NET ", ""], ["FISH BREAD", "BREAD"], ["FISH TANK", "TANK"], ["SEAWEED ", ""], ["HONEY CAKE", "CAKE"], ["POT ", ""], ["FLOOR ", ""], ["BIG ", ""], ["GOLD ", ""], ["HORSE FEED", "H-FEED"], ["ANIMAL FEED", "FEED"], ["HIVE GUARD", "GUARD"]]:
		label = label.replace(pair[0], pair[1])
	return label.get_slice(" ", 0).left(8)

func draw_room() -> void:
	super.draw_room()
	var list := displays()
	if list.is_empty(): return
	var near := near_display()
	for i in list.size():
		var at := display_at(i)
		box(Rect2(at.x - 13, at.y - 2, 26, 9), Color("c8a048") if i == near else Color("6b3f22"))
		if list[i][3] != "":
			var tx: Texture2D = tex[list[i][3]]
			var size := Vector2(tx.get_size()) * (2 if tx.get_height() < 10 else 1)
			draw_texture_rect(tx, Rect2((at - Vector2(size.x / 2, size.y - 2)).round(), size), false)
		else:
			box(Rect2(at.x - 7, at.y - 13, 14, 11), Color.from_hsv(fmod(i * 0.17, 1.0), 0.5, 0.8))
			draw_rect(Rect2(at.x - 7, at.y - 10, 14, 2), Color(1, 1, 1, 0.5))
	walker(6, ipos, hdir, hstep > 0)

func use_room() -> void:
	if sky_playing():
		sky_at = -10.0
		act = ""
		return
	var near := near_display()
	if near >= 0:
		displays()[near][2].call()
		return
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
		for buff in [["scarecrow", 80], ["sprinkler", 200], ["compost", 150]]:
			list.append([buff[0].to_upper() + (" - OWNED" if f[buff[0]] else ""), buff[1], func():
				if f[buff[0]]: return false
				f[buff[0]] = 1
				say({"scarecrow": "SCARECROW: CROWS STAY AWAY, BIGGER HARVESTS.", "sprinkler": "SPRINKLER: WATERS YOUR CROPS EVERY MORNING.", "compost": "COMPOST: CROPS GROW FASTER."}[buff[0]])])
	if store_tab == 1 and has_path("woodcutter"):
		list.append(["HORSE" + (" - OWNED" if f.horse else ""), 250, func():
			if f.horse: return false
			f.horse = 1])
		list.append(["HORSE FEED X10 (%d)" % f.horse_feed, 30, func(): f.horse_feed = int(f.horse_feed) + 10])
	if store_tab == 4 and has_path("woodcutter") and int(f.wagon) < 3:
		list.append(["WAGON LEVEL %d" % (int(f.wagon) + 1), [150, 300, 500][int(f.wagon)], func(): f.wagon = int(f.wagon) + 1])
	if store_tab == 5 and has_path("woodcutter"): list.append(["SELL %d LOGS" % f.logs, 0, sell_logs])
	if store_tab == 1 and has_path("rancher"):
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
	elif store_tab == 2:
		for k in f.tools:
			if not has_path("woodcutter" if k == "axe" else "farmer"): continue
			var top: int = 40 if k in ["can", "axe"] else 30
			list.append(["REPAIR %s (%d LEFT)" % [k.to_upper(), f.tools[k]], 20, func():
				if int(f.tools[k]) >= top: return false
				f.tools[k] = top])
	elif store_tab == 3 and has_path("rancher"):
		list.append(["MEAT ROOM" + (" - OWNED" if f.butchery else ""), 200, func():
			if f.butchery: return false
			f.butchery = 1])
		if grown_pig() >= 0:
			list.append(["SELL A PIG (+220)", 0, func():
				part_pig(false)
				sell("pig")])
			if f.butchery: list.append(["CUT A PIG (MEAT)", 0, func(): part_pig(true)])
	if store_tab == 3: list.append(["DOG BONE (%d)" % f.dog_food, DOG_BONE, func(): f.dog_food = int(f.dog_food) + 1])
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
	return intro_steps() + career_steps() + [["YOU ARE READY! PRESS Y ANY TIME AND I WILL REMIND YOU.", null, null]]

# [words, where to go, done?, screen area to light up]; no "done" means press NEXT
func intro_steps() -> Array:
	return [["HELLO, NEWCOMER! I AM NIA. I WILL SHOW YOU EVERYTHING, ONE SMALL STEP AT A TIME.", null, null],
		["FIRST, TRY WALKING. USE W A S D, THE STICK, OR DRAG YOUR FINGER.", null, func(): return hstep > 0.8],
		["THIS IS YOUR CLOCK: SEASON, DAY AND TIME. SHOPS CLOSE AT 23:00.", null, null, Rect2(3, 3, 74, 45)],
		["UNDER IT IS YOUR PROFESSION. COINS SIT IN THE CLOCK BOX.", null, null, Rect2(3, 49, 74, 4 + 8 * f.paths.size())],
		["THE ROUND MAP MOVES WITH YOU. A YELLOW DOT SHOWS WHERE TO GO.", null, null, Rect2(253, 18, 66, 66)],
		["MENU HOLDS SAVES AND OPTIONS.", null, null, Rect2(276, 4, 40, 13)],
		["WHEN YOU CAN DO SOMETHING, A BUTTON APPEARS. PRESS E, A, OR TAP IT.", null, null],
		["NOW LET US LEARN YOUR WORK. FOLLOW THE YELLOW ARROWS.", null, null]]

func at_shop(id: int) -> bool: return state in ["inside", "shop", "store", "treats"] and SPOTS[room][2] == id

func career_steps() -> Array:
	var sleep_step := ["AT NIGHT, SLEEP IN YOUR BED. TAKE A LOOK INSIDE.", door(7), func(): return state == "inside" and SPOTS[room][2] == 7]
	if f.career == "farmer":
		return [["YOUR FIELD IS UP THE LANE BESIDE YOUR HOUSE.", FARM_GATE, func(): return hpos.y < 0],
			["STAND ON A BROWN PLOT AND DIG. (E / A)", plot_rect(0).get_center(), func(): return f.plots.any(func(p): return int(p.soil) == 1)],
			["PRESS AGAIN TO PLANT. Q / X CHANGES THE SEED.", plot_rect(0).get_center(), func(): return f.plots.any(func(p): return p.crop != "")],
			["NOW WATER IT. WATER EVERY DAY.", plot_rect(0).get_center(), func(): return f.plots.any(func(p): return p.wet)],
			["THE BARN KEEPS YOUR HARVEST. OPEN IT.", BARN_DOOR, func(): return state == "barn"],
			["SEED SHOP: WALK ONTO A STAND AND PRESS A TO BUY.", door(12), func(): return at_shop(12)],
			["WORN TOOLS ARE FIXED BY THE BLACKSMITH.", door(14), func(): return at_shop(14)],
			sleep_step]
	if f.career == "woodcutter":
		return [["THE FOREST IS BEHIND THE BACK ROAD. GO IN.", Vector2(300, -40), func(): return in_forest(hpos)],
			["STAND BY A TREE AND PRESS X TO CUT IT.", Vector2(300, -40), func(): return int(f.logs) > 0],
			["TAKE YOUR LOGS TO THE WOOD MILL.", door(17), func(): return at_shop(17)],
			["THE CARPENTER BUILDS WAGONS.", door(16), func(): return at_shop(16)],
			sleep_step]
	if f.career == "rancher":
		return [["YOUR PEN IS UP THE LANE BESIDE YOUR HOUSE.", FARM_GATE, func(): return hpos.y < 0],
			["WALK TO A PEN. FEED AND COLLECT THERE.", Vector2(876, -110), func(): return state == "ranch"],
			["THE BARN KEEPS YOUR PRODUCE. SELL OR KEEP.", BARN_DOOR, func(): return state == "barn"],
			["THE ANIMAL DEALER SELLS COWS, BEES AND MORE.", door(13), func(): return at_shop(13)],
			["THE BUTCHER HANDLES GROWN PIGS.", door(15), func(): return at_shop(15)],
			sleep_step]
	return [["THE GEAR SHOP SELLS AIR, FINS AND LAMPS.", door(2), func(): return at_shop(2)],
		["THE NET SHOP MAKES YOUR NET BIGGER.", door(1), func(): return at_shop(1)],
		["THE GUN SHOP ARMS YOU AGAINST SHARKS.", door(0), func(): return at_shop(0)],
		["THE PUB SELLS FOOD FOR YOUR NEXT DIVE.", door(PUB), func(): return state == "pub"],
		sleep_step,
		["DIVE FROM THE END OF THE PIER.", door(-1), func(): return state in ["intro", "dive"]]]

func guide_on() -> bool: return f.guide >= 0 and save.tut < 0 and f.career != ""

func guide_step() -> void:
	if not guide_on(): return
	var list := steps()
	if f.guide >= list.size(): return guide_next()
	if list[f.guide][2] != null and list[f.guide][2].call(): guide_next()

func guide_next() -> void:
	f.guide = int(f.guide) + 1
	hstep = 0.0
	play("coin")
	if f.guide >= steps().size():
		f.guide = -1
		say("TOUR COMPLETE. THE TOWN IS YOURS.")
	write_save()

func talking() -> bool: return state == "shore" and guide_on() and f.guide < steps().size() and steps()[f.guide][2] == null

# the first dive of a new fisher is the diving lesson
func go_dive() -> void:
	if guide_on() and f.career == "fisher" and save.dives == 0: save.tut = 0
	start_work_dive()

# ---------- loop, menu and drawing ----------
func set_state(s: String) -> void:
	sky_at = -10.0
	if s != "saves": full_note = false
	if s == "shore" and died:
		died = false
		chop = -1.0
		super.set_state("shore")
		super.enter(8)
		ipos = Vector2(110, 110)
		return say("YOU WAKE UP IN YOUR OWN BED.")
	if s in ["shore", "paths"] and f.gender == "": s = "who"
	elif s == "shore" and f.paths.is_empty(): s = "paths"
	doomed = 0
	super.set_state(s)

func _process(delta: float) -> void:
	super._process(delta)
	if state == "service": pub.step(minf(delta, 0.05))
	if last_clock < 0.25 and save.clock >= 0.25 and save.clock - last_clock < 0.2: new_day()
	last_clock = save.clock
	if not state in ["menu", "saves"]: guide_step()
	if state == "shore": forest_step(delta)
	if state == "shore" and not testing(): raid_step()
	var o := offer()
	if o != "" and not o in f.told and state == "shore":
		f.told.append(o)
		say({"fisher": "A NEIGHBOUR: MY OLD BOAT IS JUST SITTING THERE...", "farmer": "A NEIGHBOUR: MY FIELD IS GOING TO WEEDS, IF YOU EVER WANT IT.", "rancher": "A NEIGHBOUR: MY BARN STANDS EMPTY THESE DAYS...", "woodcutter": "A NEIGHBOUR: THE MILL IS CRYING OUT FOR LOGS..."}[o])

func farm_art() -> void:
	for row in 8:
		for col in 44:
			var at := Vector2(28 + col * 34 + (row % 2) * 16 + (col * 7) % 9, -222 + row * 30 + (col * 13) % 9)
			if FORESTS.any(func(r_): return r_.grow(-10).has_point(at)): trees.append(at)
	tex.cow = sprite([".......ww.....", "..wwwwwwkww...", ".wkkwwwwwwpp..", "wwkkwwkkwwwk..", "wwwwwwkkwww...", ".wwwwwwwww....", ".k.k....k.k..."], {"w": "f0ece0", "k": "282430", "p": "f0a0a0"})
	tex.goat = sprite(["........h.h..", ".......ggg...", "..gggggggkg..", ".gggggggggg..", ".gggggggg....", "..k.k..k.k..."], {"g": "c8c0b0", "k": "383038", "h": "807060"})
	tex.pig = sprite([".........pp..", "..ppppppppkp.", ".ppppppppppqq", ".pppppppppp..", "..q.q...q.q.."], {"p": "f0a0a8", "q": "c87880", "k": "301820"})
	tex.hen = sprite(["....r....", "...wwk...", "w..wwwy..", "wwwwww...", ".wwww....", "..y.y...."], {"w": "f8f4e8", "r": "e04040", "y": "f0b030", "k": "201018"})
	tex.hive = sprite(["...yyyy...", "..yYYYYy..", ".yyyyyyyy.", ".yYYYYYYy.", "yyyyyyyyyy", "yYYYkkYYYy", "yyyykkyyyy"], {"y": "e8b040", "Y": "b87820", "k": "302010"})

func big_tree() -> ImageTexture:
	var img := Image.create(34, 50, false, Image.FORMAT_RGBA8)
	var clumps := [[Vector2(17, 13), 12.0], [Vector2(9, 22), 9.0], [Vector2(25, 22), 9.0], [Vector2(17, 27), 11.0]]
	for y in range(1, 49):
		for x in range(1, 33):
			var p := Vector2(x, y)
			var leaf: bool = clumps.any(func(c): return p.distance_to(c[0]) <= c[1])
			if leaf:
				var lit: bool = clumps.any(func(c): return p.distance_to(c[0] + Vector2(-3, -4)) <= c[1] * 0.5)
				img.set_pixel(x, y, Color("5cb05c") if lit and (x + y) % 3 else (Color("2c6c48") if (x * 7 + y * 5) % 11 < 4 else Color("3c8c50")))
			elif x >= 14 and x <= 20 and y >= 30 or y >= 46 and x >= 11 and x <= 23:
				img.set_pixel(x, y, Color("5a3420") if x >= 18 else Color("8a5a30"))
	var edge := img.duplicate()
	for y in 50:
		for x in 34:
			if img.get_pixel(x, y).a > 0: continue
			for o in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q: Vector2i = Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < 34 and q.y < 50 and img.get_pixelv(q).a > 0:
					edge.set_pixel(x, y, Color("181020"))
					break
	return ImageTexture.create_from_image(edge)

# the field, pen and barn, drawn as part of the town
func draw_ground(cam_at: Vector2) -> void:
	super.draw_ground(cam_at)
	var grass := Color(["4c8c48", "3c7450", "b8c8d0"][season()])
	draw_rect(Rect2(cam_at.x, -270, W, 270), grass.darkened(0.45))
	for wood in FORESTS:
		var part: Rect2 = wood.intersection(view_rect(cam_at))
		if part.has_area(): draw_rect(part, grass.darkened(0.25))
	draw_rect(Rect2(590, -246, 424, 246), grass)
	for i in 320:
		draw_rect(Rect2(594 + (i * 73) % 414, -242 + (i * 41) % 236, 1, 3), grass.darkened(0.25))
	draw_rect(Rect2(0, 8, TOWN_W, 20), Color("9c8468"))
	for x in range(int(cam_at.x / 9) * 9, int(cam_at.x) + W + 9, 9):
		draw_rect(Rect2(x, 11 + (x % 3) * 4, 5, 3), Color("c0a884"))
	draw_rect(Rect2(776, -12, 24, 140), Color("8a7460"))
	for y in range(-12, 126, 8): draw_rect(Rect2(778 + (y / 8 % 2) * 4, y, 16, 6), Color("c0a078"))
	for x in range(592, 1012, 22):
		for y in [-246, -4]:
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
			var grow := maxf(0.15, growth(p))
			for k in 4:
				var at := r.position + Vector2(8 + (k % 2) * 14, 10 + (k / 2) * 12)
				draw_rect(Rect2(at - Vector2(1, 6 * grow), Vector2(2, 6 * grow)), Color("2c6c30"))
				draw_circle(at - Vector2(0, 6 * grow), 1.5 + 2.5 * grow, Color(CROPS[p.crop][3]) if ripe(p) else Color("58a848"))
			if p.fert: draw_rect(Rect2(r.position + Vector2(2, 2), Vector2(3, 3)), Color("f8e858"))
			mini_bar(r.position + Vector2(3, 25), 24, growth(p), Color("f8d048") if ripe(p) else (Color("60d060") if p.wet else Color("8890a4")))
	if has_path("farmer"):
		var at := Vector2(598, -100)
		for item in ["scarecrow", "sprinkler", "compost"]:
			if f[item]:
				var tx: Texture2D = tex["i_" + item]
				draw_texture_rect(tx, Rect2(at - Vector2(tx.get_width(), tx.get_height() * 2), Vector2(tx.get_size()) * 2), false)
				at.y += 34
	for pen in PENS.values():
		draw_rect(pen, Color("8c7048"))
		draw_rect(pen, Color("6b3f22"), false, 2)
		for y in [pen.position.y - 4, pen.end.y - 4]: draw_rect(Rect2(pen.position.x, y, pen.size.x, 2), Color("a87038"))
		for x in range(int(pen.position.x), int(pen.end.x) + 1, 16):
			for y in [pen.position.y, pen.end.y]: draw_rect(Rect2(x - 1, y - 7, 3, 9), Color("5a3420"))
	var seen := {}
	for i in f.animals.size():
		var a: Dictionary = f.animals[i]
		var n: int = seen.get(a.kind, 0)
		seen[a.kind] = n + 1
		if n >= 8: continue
		var tx: Texture2D = tex[a.kind]
		var wander := Vector2(sin(t * 0.5 + i * 2.1) * 4, cos(t * 0.4 + i) * 2) if a.kind != "hive" else Vector2.ZERO
		var at: Vector2 = PENS[a.kind].position + Vector2(12 + (n % 4) * 19, 10 + (n / 4) * 15) + wander
		draw_texture(tx, (at - tx.get_size() / 2).round())
		if a.kind == "hive":
			draw_rect(Rect2(at + Vector2(-7, 7), Vector2(14, 2)), INK)
			draw_rect(Rect2(at + Vector2(-7, 7), Vector2(14 * minf(1.0, int(a.days) / 2.0), 2)), Color("ffc820"))
		elif not a.fed: draw_rect(Rect2(at + Vector2(7, -9), Vector2(2, 5)), Color("ff5050"))
	for i in mini(int(f.flowers), 8):
		draw_circle(Vector2(922 + i * 10, -124), 2.5, Color("f86890") if i % 2 else Color("f8e858"))

var fade := 1.0

func tint(code: String) -> Color: return Color(Color(code), fade)

func town_extras(list: Array) -> void:
	for i in pet_at.size(): list.append([pet_at[i].y, "call", pet_at[i], draw_pet.bind(i)])
	var behind := state == "shore" and Rect2(BARN_DOOR.x - 46, BARN_DOOR.y - 84, 116, 40).has_point(hpos)
	list.append([BARN_DOOR.y, "call", BARN_DOOR, func():
		fade = 0.45 if behind else 1.0
		draw_barn(BARN_DOOR)])
	var over := not (under and BRIDGE.has_point(hpos)) and Rect2(774, -18, 28, 68).has_point(hpos)
	list.append([-999.0 if over else 31.0, "call", BRIDGE.get_center(), draw_bridge])
	for i in trees.size():
		var p: Vector2 = trees[i]
		var up := alive(i)
		list.append([p.y, "call", p, func():
			var covers := hpos.y < p.y and Rect2(p.x - 17, p.y - 46, 34, 46).has_point(hpos + Vector2(0, -8))
			if up: image_at("tree", p + Vector2(sin(t * 40) * 1.5 if chop > 0 and chop_tree == i else 0.0, 4), 0.45 if covers else 1.0)
			else:
				draw_rect(Rect2(p + Vector2(-5, -4), Vector2(10, 7)), INK)
				draw_rect(Rect2(p + Vector2(-4, -3), Vector2(8, 5)), Color("8a5a30"))
				draw_rect(Rect2(p + Vector2(-2, -3), Vector2(4, 2)), Color("d8a868"))
				if planted(i):
					draw_rect(Rect2(p + Vector2(-1, -10), Vector2(2, 8)), Color("6b3f22"))
					for leaf in [Vector2(-5, -12), Vector2(1, -12), Vector2(-2, -16)]: draw_rect(Rect2(p + leaf, Vector2(4, 4)), Color("68c850"))])
	if state == "shore" and has_path("woodcutter"):
		var back_of: Vector2 = -{"left": Vector2.LEFT, "right": Vector2.RIGHT, "up": Vector2.UP, "down": Vector2.DOWN}[hdir]
		var cart := hpos + back_of * 18
		var steed := hpos - back_of * 16
		if int(f.wagon) > 0:
			list.append([cart.y, "call", cart, draw_wagon.bind(cart)])
			if int(f.horse) > 0: list.append([steed.y, "call", steed, draw_horse.bind(steed)])
		elif int(f.logs) > 0: list.append([hpos.y + 1, "call", hpos, draw_logs.bind(hpos + Vector2(0, -29), int(f.logs))])
	if wolf != Vector2.INF: list.append([wolf.y, "call", wolf, draw_wolf])

func draw_logs(at: Vector2, n: int) -> void:
	for i in mini(n, 9):
		var p := at + Vector2(-8 + (i % 3) * 6, -(i / 3) * 4)
		draw_rect(Rect2(p, Vector2(9, 4)), INK)
		draw_rect(Rect2(p + Vector2(1, 1), Vector2(7, 2)), Color("a87038"))
		draw_rect(Rect2(p + Vector2(7, 1), Vector2(2, 2)), Color("e8c080"))

func draw_wagon(at: Vector2) -> void:
	draw_rect(Rect2(at + Vector2(-12, -10), Vector2(24, 9)), INK)
	draw_rect(Rect2(at + Vector2(-11, -9), Vector2(22, 7)), Color(["9a5c34", "b07838", "8890a4"][int(f.wagon) - 1]))
	draw_logs(at + Vector2(0, -12), ceili(f.logs * 9.0 / log_room()))
	for x in [-8, 8]:
		draw_circle(at + Vector2(x, 0), 4, INK)
		draw_circle(at + Vector2(x, 0), 1.5, Color("c89060"))

func draw_horse(at: Vector2) -> void:
	var left := hdir == "left"
	var hop := absf(sin(hstep * 9)) * 2
	var body := Color("8c5430")
	for x in [-7, -3, 3, 7]: draw_rect(Rect2(at + Vector2(x, -5), Vector2(2, 6)), INK)
	draw_rect(Rect2(at + Vector2(-10, -13 - hop), Vector2(20, 9)), INK)
	draw_rect(Rect2(at + Vector2(-9, -12 - hop), Vector2(18, 7)), body)
	var head := -13.0 if left else 7.0
	draw_rect(Rect2(at + Vector2(head, -21 - hop), Vector2(7, 11)), INK)
	draw_rect(Rect2(at + Vector2(head + 1, -20 - hop), Vector2(5, 9)), body)
	draw_rect(Rect2(at + Vector2(head + (1 if left else 4), -18 - hop), Vector2(1, 1)), INK)
	draw_rect(Rect2(at + Vector2(-2 if left else -3, -16 - hop), Vector2(5, 4)), Color("3c2010"))

func draw_wolf() -> void:
	var at := wolf.round()
	var side := 1.0 if hpos.x > at.x else -1.0
	for x in [-6, -2, 2, 6]: draw_rect(Rect2(at + Vector2(x, -4 + absf(sin(t * 12 + x)) * 1.5), Vector2(2, 5)), INK)
	draw_rect(Rect2(at + Vector2(-9, -11), Vector2(18, 8)), INK)
	draw_rect(Rect2(at + Vector2(-8, -10), Vector2(16, 6)), Color("70707c"))
	draw_rect(Rect2(at + Vector2(side * 10 - 4, -15), Vector2(8, 8)), INK)
	draw_rect(Rect2(at + Vector2(side * 10 - 3, -14), Vector2(6, 6)), Color("70707c"))
	draw_rect(Rect2(at + Vector2(side * 11, -12), Vector2(2, 2)), Color("ffd030"))

# a stone bridge: walk over it along the lane, or under it along the back road
func draw_bridge() -> void:
	var see := 0.5 if under and BRIDGE.has_point(hpos) else 1.0
	for side in [-1, 1]:   # shadow of the arch on the road at both mouths
		for k in 3: draw_rect(Rect2((770 - (k + 1) * 3) if side < 0 else (806 + k * 3), 8, 3, 20), Color(0, 0, 0, 0.45 - k * 0.13))
	draw_rect(Rect2(772, -6, 32, 44), Color(Color("a89880"), see))
	for y in range(-4, 36, 7):
		for x in range(774 + absi(y / 7) % 2 * 4, 798, 9): draw_rect(Rect2(x, y, 7, 5), Color(Color("c4b49c"), see))
	for x in [768, 802]:   # thick parapets with posts
		draw_rect(Rect2(x, -8, 6, 46), Color(Color("181020"), see))
		draw_rect(Rect2(x + 1, -7, 4, 44), Color(Color("948c98"), see))
		draw_rect(Rect2(x + 1, -7, 2, 44), Color(Color("d0c8d4"), see))
		for y in [-12, 12, 34]:
			draw_rect(Rect2(x - 1, y, 8, 7), Color(Color("181020"), see))
			draw_rect(Rect2(x, y + 1, 6, 5), Color(Color("b0a8b4"), see))

# windows left open at night, and fireflies
func night_life() -> void:
	var dark := night()
	if dark < 0.55: return
	var at := hub_cam()
	for i in SPOTS.size():
		var door_at: Vector2 = SPOTS[i][0]
		if SPOTS[i][2] == -1 or not view_rect(at).has_point(door_at): continue
		var home: bool = SPOTS[i][2] == 7
		var tx: Texture2D = tex["cabin" if home else "house%d" % i]
		var corner: Vector2 = door_at + Vector2(0 if home else 6, 0) - Vector2(tx.get_width() / 2.0, tx.get_height()) - at
		var win := Rect2(corner + Vector2([18, 58][i % 2] if home else [12, 53][i % 2], 54), Vector2(11, 11))
		hud.draw_rect(win, Color("ffd870"))
		hud.draw_rect(Rect2(win.position + Vector2(5, 0), Vector2(1, 11)), Color("5a3420"))
		var from := win.position + Vector2(5, 11)
		var floor_y := door_at.y - at.y + 44
		hud.draw_colored_polygon(PackedVector2Array([from + Vector2(-5, 0), from + Vector2(5, 0), Vector2(from.x + 24, floor_y), Vector2(from.x - 24, floor_y)]), Color(1.0, 0.82, 0.4, 0.2 * dark))
		hud.draw_circle(win.get_center(), 11, Color(1.0, 0.85, 0.45, 0.18 * dark))
	for i in 130:
		var base := Vector2((i * 137) % TOWN_W, -230 + (i * 89) % 520)
		var p := base + Vector2(sin(t * 0.7 + i) * 14, cos(t * 0.9 + i * 2) * 9) - at
		if not Rect2(0, 0, W, H).has_point(p): continue
		var glow := 0.5 + 0.5 * sin(t * 3 + i * 1.7)
		hud.draw_circle(p, 3, Color(0.8, 1.0, 0.4, 0.22 * glow))
		hud.draw_rect(Rect2(p, Vector2.ONE), Color(0.9, 1.0, 0.5, glow))

func draw_barn(b: Vector2) -> void:
	# silo
	draw_rect(Rect2(b + Vector2(43, -56), Vector2(24, 56)), tint("181020"))
	draw_rect(Rect2(b + Vector2(44, -55), Vector2(22, 54)), tint("b8b0b8"))
	draw_rect(Rect2(b + Vector2(47, -55), Vector2(4, 54)), tint("dcd4dc"))
	for y in [-44, -30, -16]: draw_rect(Rect2(b + Vector2(44, y), Vector2(22, 2)), tint("787080"))
	draw_circle(b + Vector2(55, -55), 12, tint("181020"))
	draw_circle(b + Vector2(55, -55), 11, tint("8c3830"))
	# stone footing and plank walls
	draw_rect(Rect2(b + Vector2(-41, -39), Vector2(82, 40)), tint("181020"))
	draw_rect(Rect2(b + Vector2(-40, -38), Vector2(80, 32)), tint("b0403a"))
	for x in range(-36, 40, 6): draw_rect(Rect2(b + Vector2(x, -38), Vector2(1, 32)), tint("8c2c2c"))
	draw_rect(Rect2(b + Vector2(-40, -7), Vector2(80, 7)), tint("908890"))
	for x in range(-40, 40, 10): draw_rect(Rect2(b + Vector2(x, -7), Vector2(1, 7)), tint("605860"))
	for x in [-40, 37]: draw_rect(Rect2(b + Vector2(x, -38), Vector2(3, 32)), tint("f0e8d8"))
	# two-slope roof with shingles
	var roof := PackedVector2Array([b + Vector2(-46, -36), b + Vector2(-32, -55), b + Vector2(0, -66), b + Vector2(32, -55), b + Vector2(46, -36)])
	draw_colored_polygon(roof, tint("5c3830"))
	for y in range(-58, -37, 5): draw_line(b + Vector2(-30 - (y + 58) * 0.7, y), b + Vector2(30 + (y + 58) * 0.7, y), tint("7c4c3c"), 1)
	roof.append(roof[0])
	draw_polyline(roof, tint("f0e8d8"), 2)
	# weather vane
	draw_rect(Rect2(b + Vector2(0, -74), Vector2(1, 8)), tint("181020"))
	draw_rect(Rect2(b + Vector2(-4, -74), Vector2(9, 2)), tint("ffd850"))
	# hay loft
	draw_rect(Rect2(b + Vector2(-9, -51), Vector2(18, 13)), tint("f0e8d8"))
	draw_rect(Rect2(b + Vector2(-7, -49), Vector2(14, 10)), tint("382018"))
	draw_rect(Rect2(b + Vector2(-7, -44), Vector2(14, 5)), tint("e8c050"))
	# big double doors with white braces
	draw_rect(Rect2(b + Vector2(-17, -28), Vector2(34, 28)), tint("f0e8d8"))
	for side in [-15, 1]:
		var at := b + Vector2(side, -26)
		draw_rect(Rect2(at, Vector2(14, 26)), tint("7c3428"))
		draw_line(at, at + Vector2(14, 26), tint("f0e8d8"), 1)
		draw_line(at + Vector2(14, 0), at + Vector2(0, 26), tint("f0e8d8"), 1)
	# windows and hay bales
	for x in [-33, 23]:
		draw_rect(Rect2(b + Vector2(x, -28), Vector2(11, 11)), tint("f0e8d8"))
		draw_rect(Rect2(b + Vector2(x + 2, -26), Vector2(7, 7)), tint("ffd870") if night() > 0.4 else tint("5878a0"))
	for at in [Vector2(-38, -9), Vector2(-28, -9), Vector2(-33, -17)]:
		draw_rect(Rect2(b + at, Vector2(10, 9)), tint("181020"))
		draw_rect(Rect2(b + at + Vector2(1, 1), Vector2(8, 7)), tint("e8c050"))
		draw_rect(Rect2(b + at + Vector2(4, 1), Vector2(1, 7)), tint("a87830"))

# the farm sits on a terrace: stone face, stairs up the lane, rocks and lamps beside it
func draw_hill(grass: Color) -> void:
	for side in [Rect2(576, -5, 196, 11), Rect2(804, -5, 224, 11)]:
		draw_rect(side, Color("6c6470"))
		for row in 2:
			for x in range(int(side.position.x) + (row % 2) * 6, int(side.end.x) - 8, 13):
				draw_rect(Rect2(x, side.position.y + 1 + row * 6, 11, 5), Color("948c98") if (x + row) % 4 else Color("a8a0a8"))
		draw_rect(Rect2(side.position, Vector2(side.size.x, 3)), grass.lightened(0.15))
		draw_rect(Rect2(side.position.x, side.end.y, side.size.x, 5), Color(0, 0, 0, 0.3))
		for x in range(int(side.position.x) + 10, int(side.end.x) - 8, 46):
			draw_circle(Vector2(x, side.end.y + 6), 6, grass.darkened(0.3))
			draw_circle(Vector2(x + 7, side.end.y + 8), 4, Color("807884"))
	for y in [46, 72, 104]:
		for x in [768, 804]:
			draw_circle(Vector2(x, y), 5, grass.darkened(0.2))
			draw_rect(Rect2(x - 1, y - 2, 2, 2), Color("f86890"))

var posed_frame := -1

# rainy-day habit: someone standing still tips their head back to catch drops
func walker(c: int, p: Vector2, d: String, moving: bool) -> void:
	# Easter egg: one person, for a few seconds, every half minute or so of rain
	var frame := Engine.get_process_frames()
	if not raining() or state != "shore" or moving or fmod(t, 30.0) > 4.0 or posed_frame == frame or not Rect2(hub_cam() + Vector2(14, 56), Vector2(292, 110)).has_point(p):
		return person(c, p, d, moving)
	posed_frame = frame
	draw_mc(p, "right", "rain", int(t * 3) % 2, c)

func _draw() -> void:
	if state == "who":
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 0, W, H), Color("182048"))
		return
	if state in ["friend", "bank", "depot", "missions", "pub", "staff"]:
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 0, W, H), Color("2c5848"))
		return
	if state == "service": return pub.draw()
	if state in ["ranch", "barn", "store"]:
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 0, W, H), Color("6c2c28") if state == "barn" else Color("3c6848"))
		if state == "barn":
			for x in range(0, W, 12): draw_rect(Rect2(x, 0, 1, H), Color("4c1c1c"))
			for x in [-2, 306]:
				for y in [120, 146]: draw_rect(Rect2(x, y, 16, 24), Color("e8c050"))
		return
	if state in ["menu", "saves"] and f.career == "woodcutter":
		draw_set_transform(Vector2.ZERO)
		draw_rect(Rect2(0, 0, W, H), Color("7ec8e8"))
		draw_rect(Rect2(0, 120, W, 60), Color("3c7444"))
		for row in 3:
			for i in 12: image_at("tree", Vector2(i * 30 + row * 13, 112 + row * 30))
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
	panel(Rect2(3, 49, 74, 4 + 8 * f.paths.size()), Color("1a2038"))
	for i in f.paths.size(): text(job_title(f.paths[i]), 40, 52 + i * 8, Color("80e8a0"), 1, true)

func draw_screen() -> void:
	match state:
		"friend": friend_screen()
		"bank": bank_screen()
		"depot": depot_screen()
		"pub": pub_screen()
		"staff": pub.staff_screen()
		"service": pub.screen()
		"missions": missions_screen()
		"inside":
			var near := near_display()
			var shown := displays()
			for i in shown.size():   # a short name under each stand
				var at := display_at(i)
				text(stand_name(shown[i][0]), at.x, at.y + 9, Color("ffe060") if i == near else Color.WHITE, 1, true)
			if near >= 0:
				var d: Array = displays()[near]
				if d[3] != "":   # a close look at what you are standing in front of
					panel(Rect2(8, 18, 40, 36))
					var tx: Texture2D = tex[d[3]]
					var size := Vector2(tx.get_size()) * 2
					hud.draw_texture_rect(tx, Rect2(Vector2(28, 36) - size / 2, size), false)
				btn(Rect2(50, 22, 220, 14), d[0] if "OWNED" in d[0] or " MAX" in d[0] else "%s%s - BUY" % [d[0], "" if d[1] < 0 else "  $%d" % d[1]] if d[1] >= 0 else "%s - TAKE" % d[0], use_room)
		"who":
			panel(Rect2(20, 10, 280, 160))
			text("WHO ARE YOU?", 160, 18, Color("ffd850"), 2, true)
			var choices := ["male", "female"]
			for i in 2:
				var frames: Dictionary = MC.new(choices[i]).all() if not has_meta(choices[i]) else {}
				if not frames.is_empty(): set_meta(choices[i], ImageTexture.create_from_image(frames.idledown0))
				hud.draw_texture_rect(get_meta(choices[i]), Rect2(56 + i * 130, 42, 80, 80), false)
				btn(Rect2(56 + i * 130, 132, 80, 18), choices[i].to_upper(), func():
					wear_look(choices[i])
					write_save()
					set_state("shore"))
		"menu":
			logo(9)
			text("NOW WITH CATS AND DOGS!", 248, 66 + sin(t * 3) * 1.5, Color("ffff40"), 1, true)
			stone(Rect2(80, 84, 160, 16), "NEW GAME", new_game)
			stone(Rect2(80, 104, 160, 16), "SAVE FILES", func(): set_state("saves"))
			stone(Rect2(80, 124, 160, 16), "HOW TO PLAY", func():
				help_from = "menu"
				set_state("help"))
			if not f.paths.is_empty(): icon_button(Vector2(8, 154), "play", "CONTINUE", play_start)
			icon_button(Vector2(32, 154), "gear", "OPTIONS", func(): set_state("options"))
			icon_button(Vector2(268, 154), "info", "CREDITS", func(): set_state("credits"))
			if not OS.has_feature("web"): icon_button(Vector2(292, 154), "quit", "QUIT", func(): get_tree().quit())
		"saves":
			panel(Rect2(10, 14, 300, 152))
			text("SAVE FILES", 160, 20, Color("ffd850"), 2, true)
			if full_note: text("ALL SLOTS ARE FULL. DELETE ONE FOR A NEW GAME.", 160, 34, Color("ff8080"), 1, true)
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
			var y := 32
			for c in [["fisher", "FISHER - BOAT, NET, SPEARGUN"], ["farmer", "FARMER - A FIELD AND SEEDS"], ["rancher", "RANCHER - COWS, HENS AND BEES"], ["woodcutter", "PUB - A STOVE, AN AXE AND THE FOREST"]]:
				if adding and has_path(c[0]): continue
				btn(Rect2(30, y, 260, 17), "BUY %s FROM %s - %d" % [job_title(c[0]), SELLERS[c[0]][0], SELLERS[c[0]][1]] if adding else c[1], func():
					if adding:
						buy_path(c[0])
						return
					add_path(c[0])
					set_state("shore"))
				y += 20
			if adding: btn(Rect2(130, 148, 60, 14), "NOT NOW", func(): set_state("shore"))
		"help":
			panel(Rect2(10,6,300,168))
			for i in 4: btn(Rect2(16 + i*73, 11, 70, 14), job_title(PATHS[i]), func(): help_tab = i, help_tab == i)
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
				if row == 0: text("NO PRODUCE YET.", 160, 60, Color.WHITE, 1, true)
				text("ANIMAL FEED %d    HORSE FEED %d" % [f.feed, f.horse_feed], 160, 108, Color("e8c050"), 1, true)
				if f.horse and f.horse_feed > 0: btn(Rect2(212, 131, 92, 14), "FEED HORSE", feed_horse)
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
				for w in walkers:
					if not w.get("gone", false) and w.p.distance_to(hpos) < 26:
						var tag: Vector2 = w.p - hub_cam()
						text(NPCS.CAST[w.c][0], tag.x, tag.y + 3, Color("80e8a0"), 1, true)
				var pal = near_friend()
				if near_secret() == null and near_spot() == null and farm_action() == "":
					var pet := near_pet()
					var words := ""
					if pet >= 0: words = "FEED %s (%d)" % [PETS[pet][1], f[PETS[pet][0] + "_food"]]
					elif hpos.distance_to(STALL_FRONT) < 24: words = "BUY CAT FISH %d (%d)" % [CAT_FISH, f.cat_food]
					elif pal != null: words = "TALK TO " + NPCS.CAST[pal.c][0]
					if words != "": btn(Rect2(90, 142, 140, 16), words, interact)
				night_life()
				if f.notice != "":
					panel(Rect2(40, 52, 240, 64), Color("4a2030"))
					para(f.notice, 160, 60, 36)
					btn(Rect2(130, 98, 60, 13), "OK", func():
						f.notice = ""
						write_save())
				clock_face()
				minimap()
				if has_path("woodcutter"): text("LOGS %d/%d  S%d" % [f.logs, log_room(), f.saplings], 40, 57 + 8 * f.paths.size(), Color("e8c080"), 1, true)
				btn(Rect2(3, 66 + 8 * f.paths.size(), 74, 12), "MISSIONS %d/%d" % [missions_done(), f.paths.size()], func(): set_state("missions"))
				var what := farm_action()
				if what != "": btn(Rect2(90, 142, 140, 16), what, interact)
				field_hud()
				if offer() != "": btn(Rect2(4, 114, 74, 13), "FOR SALE...", func(): set_state("paths"))
				if guide_on() and f.guide < steps().size(): draw_guide()
	if guide_on():
		var hint: String = {"inside": "STEP ON A STAND AND PRESS A TO BUY. WALK OUT THE DOOR.", "store": "PICK SOMETHING TO BUY IT. PRESS X TO GO BACK.", "ranch": "FEED ALL FIRST, THEN COLLECT WHAT IS READY. X GOES BACK.", "barn": "PICK PRODUCE TO SELL IT, OR KEEP IT. X GOES BACK.", "shop": "BETTER GEAR COSTS COINS. PRESS X TO GO BACK."}.get(state, "")
		if hint != "":   # a thin strip, so it never hides a button
			hud.draw_rect(Rect2(0, 169, W, 11), Color("1a2038"))
			text("NIA: " + hint, 160, 172, Color("80e8a0"), 1, true)
	if state == "paths":
		var about := ["DIVE FOR FISH AND TREASURE WITH A NET.", "GROW CROPS IN YOUR OWN FIELD.", "KEEP COWS, HENS AND BEES. SELL MILK, EGGS AND HONEY.", "COOK AND SERVE AT THE PUB. CUT FIREWOOD. MIND THE WOLVES."]
		if f.paths.is_empty() and focus < about.size(): nia_box("CHOOSE YOUR LIFE. " + about[focus], 133)
	if sky_playing() and t >= sky_at + SKY_WAIT: draw_sky()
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
	elif to.y < 0 and (to.x < 576 or to.x > 1032): list.append_array([Vector2(hpos.x, 139), Vector2(335, 139), Vector2(335, 18), Vector2(to.x, 18), to])
	elif to.y < 0: list.append_array([Vector2(hpos.x, 139), Vector2(788, 139), Vector2(788, to.y), to])
	else: list.append_array([Vector2(hpos.x, road), Vector2(to.x, road), to])
	return list

func arrow_head(tip: Vector2, a: float, size: float) -> void:
	var shape := PackedVector2Array([tip + Vector2.from_angle(a) * size, tip + Vector2.from_angle(a + 2.3) * size, tip + Vector2.from_angle(a - 2.3) * size])
	hud.draw_colored_polygon(shape, Color("ffe060"))
	shape.append(shape[0])
	hud.draw_polyline(shape, INK, 1)

func nia_box(words: String, y := 124) -> void:
	voice(words, 620.0)   # Nia has a bright voice
	panel(Rect2(8, y, 304, 46), Color("1a2038"))
	hud.draw_texture_rect_region(npc_frame(300, "talk", "down", int(t * 5) % 4), Rect2(8, y + 2, 48, 44), Rect2(4, 2, 24, 22))
	text("NIA", 52, y + 5, Color("80e8a0"))
	var line := ""
	var row := 0
	for word in words.split(" "):
		if line.length() + word.length() > 60:
			text(line, 52, y + 15 + row * 9)
			row += 1
			line = ""
		line += word + " "
	text(line, 52, y + 15 + row * 9)

func spotlight(r_: Rect2) -> void:
	var dim := Color(0, 0, 0, 0.55)
	hud.draw_rect(Rect2(0, 0, W, r_.position.y), dim)
	hud.draw_rect(Rect2(0, r_.end.y, W, H - r_.end.y), dim)
	hud.draw_rect(Rect2(0, r_.position.y, r_.position.x, r_.size.y), dim)
	hud.draw_rect(Rect2(r_.end.x, r_.position.y, W - r_.end.x, r_.size.y), dim)
	hud.draw_rect(r_.grow(1 + absf(sin(t * 5)) * 2), Color("ffe060"), false, 2)

func draw_guide() -> void:
	var step: Array = steps()[f.guide]
	if step.size() > 3: spotlight(step[3])
	var by := 54 if thumbs else 124   # on phones the thumb controls own the bottom
	nia_box(step[0], by)
	btn(Rect2(284, by - 14, 28, 12), "SKIP", func(): f.guide = -1)
	if step[2] == null: btn(Rect2(230, by + 32, 76, 12), "NEXT (E / A)", guide_next)
	if step[1] == null: return
	btn(Rect2(80 if thumbs else 8, by - 14, 56, 12), GUIDES[f.arrow], next_guide)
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
	radar_area(Rect2(590, -246, 424, 246), Color("4c8c48"))
	for wood in FORESTS: radar_area(wood, Color("1c3c24"))
	for road in [Rect2(0, 10, TOWN_W, 16), Rect2(64, 128, 1160, 22), Rect2(80, 284, 1144, 22), Rect2(228, 128, 24, 202), Rect2(776, -12, 24, 140)]:
		radar_area(road, Color("b8a488"))
	radar_area(Rect2(-200, 340, 1700, 90), Color("3870b0"))
	radar_area(Rect2(216, 322, 48, 68), Color("9a6a40"))
	for s in SPOTS:
		var m := map_point(s[0] + Vector2(0, -20))
		if m.distance_to(RADAR) > RADAR_R - 4: continue
		var colour := Color("58d0ff") if s[2] == -1 else (Color("80ff80") if s[2] == 7 else (Color("888888") if s[2] in [9, 10, 11] else Color("ffa850")))
		hud.draw_rect(Rect2(m - Vector2(3, 2), Vector2(6, 5)), INK)
		hud.draw_rect(Rect2(m - Vector2(2, 1), Vector2(4, 3)), colour)
	if guide_on() and f.guide < steps().size() and steps()[f.guide][1] != null:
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
		"service":   # Esc only drops the job in hand; after closing time it leaves
			if pub.over: pub.close()
			else: pub.mini = {}
		"staff": set_state("pub")
		"ranch", "barn", "paths", "friend", "bank", "depot", "missions", "pub": set_state("shore")
		"store": set_state("inside")
		_: super.back()

func weather() -> void:
	if raining():
		for i in 60:
			var at := Vector2(fmod(i * 53.0 - t * 40, W), fmod(i * 97.0 + t * 190, H))
			if state != "dive" or pos.y < 60: hud.draw_line(at, at + Vector2(-1, 5), Color(0.7, 0.85, 1.0, 0.5), 1)
	elif season() == 2:
		for i in 45:
			var at := Vector2(fmod(i * 71.0 + sin(t + i) * 9, W), fmod(i * 89.0 + t * 24, H))
			hud.draw_rect(Rect2(at, Vector2(2, 2)), Color(1, 1, 1, 0.7))

func _input(ev: InputEvent) -> void:
	if ev is InputEventKey and ev.pressed and not ev.echo and rebinding < 0 and ev.keycode >= KEY_A and ev.keycode <= KEY_Z:
		type_letter(char(ev.keycode).to_lower())
	if state == "shore" and ((ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_X) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_X)):
		var what := farm_action()
		if what.begins_with("CUT") or what.begins_with("SWING") or what == "PLANT SAPLING (X)": return interact()
	if state == "shore" and hpos.y < 0 and hpos.x > 576 and hpos.x < 1032:
		if (ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_Q) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_X):
			seed_sel = (seed_sel + 1) % CROPS.size()
			return
	var key: bool = ev is InputEventKey and ev.pressed and not ev.echo
	var pad: bool = ev is InputEventJoypadButton and ev.pressed
	if rebinding < 0 and talking() and ((key and ev.physical_keycode in [KEY_SPACE, KEY_ENTER, KEY_E]) or (pad and ev.button_index == JOY_BUTTON_A)):
		return guide_next()
	if rebinding < 0:
		if state == "shore" and not talking() and ((key and ev.physical_keycode == KEY_J) or (pad and ev.button_index == JOY_BUTTON_BACK)):
			return set_state("missions")
		if state in ["menu", "shore"] and ((key and ev.physical_keycode == KEY_Y) or (pad and ev.button_index == JOY_BUTTON_Y)):
			help_from = state
			return set_state("help")
		if state == "dive" and ((key and ev.physical_keycode == KEY_H) or (pad and ev.button_index == JOY_BUTTON_Y)):
			return call_help()
		if state == "dive" and ev is InputEventScreenTouch and ev.pressed and Rect2(116, 156, 88, 22).has_point(ev.position):
			return call_help()
		if not state in ["menu", "shore", "inside", "dive", "pause", "sort", "boss"] and ((key and ev.physical_keycode == KEY_X) or (pad and ev.button_index == JOY_BUTTON_X)):
			return close_screen()
	if state in ["service", "staff"] and ((ev is InputEventKey and ev.pressed and not ev.echo and ev.physical_keycode == KEY_ESCAPE) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_B)):
		return back()
	if state in ["ranch", "barn", "store", "saves", "paths", "friend", "bank", "depot", "missions", "pub"] and ((ev is InputEventKey and ev.pressed and ev.physical_keycode == KEY_ESCAPE) or (ev is InputEventJoypadButton and ev.pressed and ev.button_index == JOY_BUTTON_B)):
		return set_state("inside" if state == "store" else ("menu" if state == "saves" else "shore"))
	super._input(ev)

# ---------- checks ----------
func raid_demo(kind: String) -> void:
	var path = RAIDS.find_key(kind)
	if path == null: return
	save.tut = -1
	f.guide = -1
	if f.gender == "": wear_look("male")
	add_path(path)
	f.guide = -1
	for i in 6: f.plots[i].merge({"owned": true, "soil": 1, "crop": "carrot"}, true)
	if path == "fisher": boss_demo()
	else: raid_start(path)

# the base checks count coins exactly, so today's missions start already paid
func raid_test() -> void:
	var keep := f.duplicate(true)
	var coins: int = save.coins
	var ok := true
	new_farm()
	add_path("farmer")
	ok = ok and not raid_due("farmer") and walkable(Vector2(300, 20))
	f.day = int(f.day) + RAID_DAYS
	f.plots[0].crop = "carrot"
	hpos = FARM_GATE
	ok = ok and raid_target() == ""
	hpos = plot_rect(0).get_center()
	ok = ok and raid_target() == "farmer"
	for kind in ["mole", "eagle", "wolf"]:
		new_farm()
		f.gender = "male"
		raid_demo(kind)
		var path := land_path()
		ok = ok and state == "boss" and fight.kind == kind
		var rich: int = save.coins
		fight.hit(fight.need)
		fight.step(0.01)
		for i in 40:
			if state == "boss": fight.step(0.05)
		ok = ok and state != "boss" and save.coins > rich and not raid_due(path)
		f.day = int(f.day) + RAID_DAYS + 6   # the longest random gap
		ok = ok and raid_due(path)   # it comes back
		var beasts: int = f.animals.size()
		f.logs = 2
		raid_start(path)
		fight.grit = 0.0
		fight.step(0.01)
		ok = ok and state != "boss" and not raid_due(path)
		if kind == "mole": ok = ok and f.plots.filter(func(q): return q.crop != "").size() == 2
		if kind == "eagle": ok = ok and f.animals.size() == beasts - 1
		if kind == "wolf": ok = ok and f.logs == 0
	new_farm()
	f.gender = "male"
	raid_demo("eagle")
	var seen := {}
	fight.elapsed = fight.WAVE
	for i in 4000:   # until every eagle attack has run (it never repeats one twice in a row)
		fight.safe = 1.0
		fight.rope = 0   # your gun would win the fight before every attack has shown
		fight.phase = "fight"   # and a reward card would freeze it
		fight.step(0.05)
		seen[fight.atk] = true
		if state != "boss" or (seen.has("lash") and seen.has("dive") and seen.has("flock")): break
	ok = ok and seen.has("lash") and seen.has("dive") and seen.has("flock")
	new_farm()
	f.gender = "male"
	raid_demo("mole")
	seen = {}
	fight.elapsed = fight.WAVE
	for i in 4000:   # the mole's three attacks, standing still: the run keeps you on the ground at x 60
		fight.safe = 1.0
		fight.rope = 0   # your gun would win the fight before every attack has shown
		fight.phase = "fight"   # and a reward card would freeze it
		fight.step(0.05)
		seen[fight.atk] = true
		if state != "boss" or (seen.has("rocks") and seen.has("burrow") and seen.has("flock")): break
	ok = ok and seen.has("rocks") and seen.has("burrow") and seen.has("flock") and fight.p.x == 60.0
	new_farm()
	f.gender = "male"
	raid_demo("eagle")
	raid_start("fisher")
	seen = {}
	fight.elapsed = fight.WAVE
	for i in 4000:   # the shark's three attacks; the rings must have been made
		fight.safe = 1.0
		fight.rope = 0
		fight.phase = "fight"
		fight.step(0.05)
		seen[fight.atk] = true
		if state != "boss" or (seen.has("roar") and seen.has("whip") and seen.has("school")): break
	ok = ok and seen.has("roar") and seen.has("whip") and seen.has("school")
	new_farm()
	f.gender = "male"
	raid_demo("wolf")
	seen = {}
	fight.elapsed = fight.WAVE
	var parried := false
	for i in 4000:   # the wolf's three attacks; a held parry must turn a lunge into a stun
		fight.safe = 0.0
		fight.parry_t = 1.0
		fight.grit = 60.0
		fight.rope = 0
		fight.phase = "fight"
		fight.step(0.05)
		seen[fight.atk] = true
		parried = parried or fight.stun > 0
		if state != "boss" or (seen.has("pounce") and seen.has("howl") and seen.has("stalk") and parried): break
	ok = ok and seen.has("pounce") and seen.has("howl") and seen.has("stalk") and parried
	f = keep
	save.coins = coins
	ok = ok and rain_test() and sleep_test()
	print("RAIDTEST ", "PASS" if ok else "FAIL")

func self_test() -> void:
	f.tally = {"fisher": 999}
	raid_test()
	super.self_test()

func farm_test() -> void:
	new_farm()
	f.gender = "male"
	save.tut = -1
	var ok := true
	add_path("farmer")
	ok = ok and f.plots[0].owned and not f.plots[9].owned and offer() == "fisher" and f.career == "farmer"
	# walk from the town path, up the lane, into the field
	var route := true
	for y in range(130, -30, -2): route = route and walkable(Vector2(788, y))
	ok = ok and route and walkable(plot_rect(0).get_center())
	var first := intro_steps().size()
	set_state("shore"); ok = ok and talking()
	guide_next(); hstep = 1.0; guide_step(); ok = ok and f.guide == 2
	f.guide = first; hpos = FARM_GATE; guide_step()
	ok = ok and f.guide == first + 1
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
		if SPOTS[i][2] > 15: continue
		save.clock = 0.5; enter(i); ipos = Vector2(160, 92); use_room()
		ok = ok and state == "store" and store_tab == SPOTS[i][2] - 12 and not store_items().is_empty() == true
		await get_tree().process_frame
	# day turns at 06:00, and sleeping through the night counts once
	var d0: int = f.day; last_clock = 0.249; save.clock = 0.251; _process(0.0); ok = ok and f.day == d0 + 1
	save.clock = 0.9; sleep(); ok = ok and f.day == d0 + 2 and save.clock == 0.3
	save.clock = 0.24; sleep(); ok = ok and f.day == d0 + 3 and save.clock == 0.3
	# save slots
	ok = ok and slot_text(3) != "" and save_file(2) != save_file(1)
	for career in ["fisher", "farmer", "rancher"]:
		f.career = career; f.guide = 0; ok = ok and steps().size() >= 12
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
		if SPOTS[i][2] in [-1, 11, BANK, DEPOT, PUB]: continue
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
	f.paths = ["farmer", "rancher"]; f.feed = 0; f.barn = {}; store_tab = 1; save.coins = 100
	buy_item(store_items()[0]); ok = ok and f.feed == 10 and save.coins == 75
	for a in f.animals: a.fed = a.kind == "hive"
	var mouths: int = f.animals.filter(func(a): return not a.fed).size()
	feed_all(); ok = ok and f.feed == maxi(0, 10 - mouths)
	ok = ok and walkable(Vector2(300, 18)) and walkable(Vector2(788, 0))
	set_state("shore"); hpos = Vector2(100, 139)
	# off screen, a villager is simply where their day says
	save.clock = 0.5; walkers[0].p = Vector2(1100, 160); walkers[0].gone = false; hub_step(0.5); ok = ok and walkers[0].p == NPCS.spot(walkers[0].c, save.clock * 24.0)
	# woodcutter: cut, carry, wagon, horse, mill, regrowth
	f.paths = PATHS.duplicate(); f.tools.axe = 40; f.logs = 0; f.wagon = 0; f.horse = 0; f.horse_fed = 0; f.chopped = {}; died = false
	save.clock = 0.5; set_state("shore"); hpos = trees[0] + Vector2(12, 0)
	ok = ok and tree_near() == 0 and farm_action() == "CUT TREE (X)" and not walkable(trees[0])
	interact(); forest_step(2.0); ok = ok and f.logs == 2 and not alive(0) and log_room() == 2
	f.saplings = 1; ok = ok and farm_action() == "PLANT SAPLING (X)"
	interact(); ok = ok and f.saplings == 0 and planted(0)
	f.day += 1; ok = ok and alive(0)
	ok = ok and pub_test()
	# keys only: Esc keeps the night open, accept picks the guest then stops the pour
	f.today = {}; f.staff = {}
	pub.open(); pub.next_in = 999.0
	await get_tree().process_frame
	accept(); back(); ok = ok and state == "service" and not pub.over
	pub.seats[2] = {"id": 3, "x": pub.SEATS[2], "state": "wait", "cat": 0, "dish": pub.dish(0), "time": 0.0, "mood": 1.0}
	pub.sure = false; focus = 0
	await get_tree().process_frame
	var before := int(f.served)
	accept(); ok = ok and not pub.mini.is_empty()
	await get_tree().process_frame
	pub.mini.fill = 0.7; accept(); ok = ok and int(f.served) == before + 1
	await get_tree().process_frame
	focus = buttons.size() - 1; accept(); accept()   # CLOSE UP, then SURE
	ok = ok and pub.over
	pub.closed_at = t - 1.0
	await get_tree().process_frame
	accept(); ok = ok and state == "shore"
	save.coins = 500; f.barn = {}; pub.bought(buy_item.bind(pub_goods()[1])); ok = ok and have("egg") == 1 and pub.fx.size() > 0
	f.wagon = 1; ok = ok and log_room() == 10
	f.horse = 1; ok = ok and log_room() == 15
	f.wagon = 3; f.horse_fed = 10; ok = ok and log_room() == 25
	f.horse_fed = 20; ok = ok and log_room() == 40
	f.logs = 10; f.sold.woodcutter = 0; save.coins = 0; sell_logs(); ok = ok and save.coins == 80 and f.logs == 0
	# the bridge: under from the side, over from the lane
	hpos = Vector2(760, 18); ok = ok and walkable(Vector2(772, 18)) and under
	hpos = Vector2(788, 18); ok = ok and not walkable(Vector2(788, 0))
	hpos = Vector2(788, 34); ok = ok and walkable(Vector2(788, 28)) and not under
	hpos = Vector2(788, 18); ok = ok and not walkable(Vector2(760, 18))
	# night: doors stay shut, wolves send you to bed
	save.clock = 0.0; set_state("shore"); enter(0); ok = ok and state == "shore" and asleep()
	hub_step(0.1)
	hpos = trees[0] + Vector2(12, 0); wolf = hpos; f.logs = 4; forest_step(0.1)
	ok = ok and state == "inside" and SPOTS[room][2] == 7 and f.logs == 0
	save.clock = 0.0; set_state("shore"); await get_tree().process_frame
	save.clock = 0.5; hub_step(0.1); ok = ok and not walkers.any(func(w): return w.get("gone", false))
	for p in [Vector2(175, 80), Vector2(335, 80), Vector2(655, 200), Vector2(1450, 200)]: ok = ok and walkable(p)
	# both characters have every frame, and the choice comes first
	for who in ["female", "male"]:
		wear_look(who)
		for anim in MC.ANIMS:
			if anim in MC.PLAYER_SKIP: continue
			for dir in (["side"] if anim in MC.SIDE_ONLY else ["down", "up", "side"]):
				for i in MC.ANIMS[anim]:
					var key := "%s%s%d" % [anim, dir, i]
					ok = ok and mc.has(key) and mc[key].get_image().get_used_rect().has_area()
		for anim in MC.ANIMS:
			if anim in MC.PLAYER_SKIP: continue
			play_act(anim, 1.0); set_state("shore"); await get_tree().process_frame
	f.gender = ""; set_state("shore"); ok = ok and state == "who"
	await get_tree().process_frame
	wear_look("female"); set_state("shore"); ok = ok and state != "who"
	# every NPC in town has a look and all their animations draw
	for i in SPOTS.size():
		if not SPOTS[i][2] in [-1, 7, 11, BANK, DEPOT, PUB]: ok = ok and NPCS.CAST.has(100 + SPOTS[i][2])
	for i in BUYERS.size(): ok = ok and NPCS.CAST.has(200 + i)
	for id in NPCS.CAST:
		for anim in MC.NPC_ANIMS:
			for dir in (["side"] if anim in MC.SIDE_ONLY else ["down", "up", "side"]):
				for i in MC.ANIMS[anim]: ok = ok and npc_frame(id, anim, dir, i).get_image().get_used_rect().has_area()
	for i in SPOTS.size():
		if SPOTS[i][2] in [-1, 11, BANK, DEPOT, PUB]: continue
		save.clock = 0.5; enter(i); await get_tree().process_frame
	# routines: every spot can be stood on, and an on-screen villager gets there
	set_state("shore")
	for id in NPCS.FRIENDS:
		for hour in [7, 12, 18]: ok = ok and walkable(NPCS.spot(id, hour))
		var w: Dictionary = walkers.filter(func(v): return v.c == id)[0]
		for hour in [7, 12, 18, 7]:
			var goal := NPCS.spot(id, hour)
			save.clock = hour / 24.0
			hpos = goal + Vector2(0, 60)
			for i in 900: routine(1.0 / 30); if_step(w)
			if w.p.distance_to(goal) > 31: print("STUCK ", id, " at ", w.p, " going to ", goal); ok = false
	# hearts: once a day, loved beats liked, stories need both hearts and goods
	f.hearts = {}; f.story = {}; f.today = {}; f.barn = {"egg": 3}; save.coins = 100; f.owed = 0
	talk_to(1); ok = ok and state == "friend" and f.hearts["1"] == 2
	talk_to(1); ok = ok and f.hearts["1"] == 2
	gift("egg"); ok = ok and f.hearts["1"] == 10 and have("egg") == 2
	gift("egg"); ok = ok and f.hearts["1"] == 10 and have("egg") == 2
	new_day(); gift("egg"); ok = ok and f.hearts["1"] == 18
	help_friend(); ok = ok and chapter(1)[0] == 1
	buy_bread(); help_friend(); ok = ok and int(f.story["1"]) == 1 and have("bread") == 0 and save.coins == 100
	await get_tree().process_frame
	f.hearts = {}; buy_bread(); help_friend(); ok = ok and int(f.story["1"]) == 1
	back(); ok = ok and state == "shore"
	# the bank: borrow, repay, and seizure when the day passes
	f.loan = {}; f.ban = 0; f.owed = 0; f.day = 1; save.coins = 0
	borrow(0); ok = ok and save.coins == 200 and int(f.loan.owed) == 240 and int(f.loan.due) == 8
	borrow(1); ok = ok and save.coins == 200
	repay(100); ok = ok and save.coins == 100 and int(f.loan.owed) == 140
	save.coins = 500; repay(999); ok = ok and f.loan.is_empty() and save.coins == 360
	borrow(0); save.coins = 0; f.barn = {"egg": 2}; f.animals = []; add_animal("cow"); add_animal("cow"); f.horse = 1
	f.day = int(f.loan.due); loan_day(); ok = ok and f.notice != "" and not f.loan.is_empty()
	f.day += 1; loan_day()
	ok = ok and f.loan.is_empty() and have("egg") == 0 and f.animals.is_empty() and f.horse == 0 and int(f.ban) > int(f.day)
	borrow(0); ok = ok and f.loan.is_empty()
	for i in SPOTS.size():
		if SPOTS[i][2] != BANK: continue
		save.clock = 0.5; set_state("shore"); interact(); ok = ok and f.notice == ""; enter(i); ok = ok and state == "bank"
		await get_tree().process_frame
		f.ban = 0; borrow(2); await get_tree().process_frame
		back(); ok = ok and state == "shore"
	# sleeping never leaves you stuck
	for i in SPOTS.size():
		if SPOTS[i][2] != 7: continue
		save.clock = 0.9; enter(i); ipos = Vector2(78, 100); sleep(); ok = ok and not solid_in_room(ipos)
	# depot sells goods and logs
	f.sold = {"fisher": 0, "farmer": 0, "rancher": 0, "woodcutter": 0}; f.paths = ["farmer", "rancher", "woodcutter", "fisher"]
	f.barn = {"egg": 3, "carrot": 2}; f.logs = 4; f.animals = []; f.tally = {}; save.coins = 0
	set_state("depot"); await get_tree().process_frame; sell_all()
	ok = ok and have("egg") == 0 and have("carrot") == 0 and f.logs == 0 and save.coins >= 88
	# missions pay once
	f.day = 1; f.tally = {}; save.coins = 0
	bump("plant", 4); ok = ok and save.coins == 40 and missions_done() == 1
	bump("plant", 4); ok = ok and save.coins == 40
	set_state("missions"); await get_tree().process_frame; back(); ok = ok and state == "shore"
	# every shop thing can be walked to and bought
	for i in SPOTS.size():
		var id: int = SPOTS[i][2]
		if not id in [0, 1, 2, 5, 6, 8, 12, 13, 14, 16]: continue
		save.clock = 0.5; set_state("shore"); enter(i); save.coins = 9999
		for k in displays().size():
			ipos = display_at(k); ok = ok and near_display() == k and not solid_in_room(ipos) and room_action() == "BUY"
		await get_tree().process_frame
	for i in SPOTS.size():
		if SPOTS[i][2] != 12: continue
		set_state("shore"); enter(i); save.coins = 100; var had := int(f.seeds.get("carrot", 0)); ipos = display_at(0); use_room()
		ok = ok and int(f.seeds.carrot) == had + 3 and save.coins == 88
	# the sleep sky runs forward from bed time to waking, and every item has a picture
	for i in SPOTS.size():
		if SPOTS[i][2] != 7: continue
		for bed_time in [0.9, 0.5]:
			save.clock = bed_time; set_state("shore"); enter(i); ipos = Vector2(78, 100); sleep()
			ok = ok and sky_playing() and is_equal_approx(sky_clock(0.0), bed_time) and is_equal_approx(sky_clock(1.0), save.clock)
			ok = ok and fposmod(sky_clock(0.5) - bed_time, 1.0) < fposmod(save.clock - bed_time, 1.0)
			sky_at = t - SKY_WAIT - 1.0; await get_tree().process_frame
			use_room(); ok = ok and not sky_playing()
	f.paths = ["farmer", "rancher", "woodcutter", "fisher"]; add_animal("pig"); f.animals[-1].days = 9; f.logs = 2
	for i in SPOTS.size():
		var id: int = SPOTS[i][2]
		if not id in [0, 1, 2, 5, 6, 8, 12, 13, 14, 15, 16, 17]: continue
		save.clock = 0.5; set_state("shore"); enter(i)
		for item in displays():
			if item[3] == "" or not tex.has(item[3]): print("NO PICTURE: ", item[0]); ok = false
		ipos = display_at(0); await get_tree().process_frame
	# pets: strays can be reached, three meals make one yours, and it helps
	f.pets = {}; f.today = {}; f.cat_food = 0; f.dog_food = 0; save.coins = 100
	for i in PETS.size(): ok = ok and walkable(PETS[i][5] + Vector2(0, 4))
	ok = ok and walkable(STALL_FRONT) and perk("cat") == 0
	feed_pet(0); ok = ok and love(0) == 0
	for day in 3: buy_cat_fish(); feed_pet(0); buy_cat_fish(); feed_pet(0); f.today = {}; f.cat_food = 0
	ok = ok and love(0) == 3 and perk("cat") == 1 and perk("dog") == 0
	set_state("shore"); hpos = Vector2(400, 139); pet_at[0] = hpos + Vector2(100, 0)
	for k in 200: pet_step(0.05)
	ok = ok and pet_at[0].distance_to(hpos) < 30
	f.pets["4"] = 5; hpos = Vector2(300, -100); wolf = hpos + Vector2(20, 0); forest_step(0.05); ok = ok and wolf == Vector2.INF
	await get_tree().process_frame
	set_state("menu"); await get_tree().process_frame; ok = ok and buttons.size() >= 6
	f.pets = {}
	# starting money, timed work with a cancel, buffs, and time left
	new_farm(); f.gender = "male"; save.coins = 0; add_path("farmer"); ok = ok and save.coins == START_MONEY
	set_state("shore"); f.guide = -1; save.clock = 0.5; hpos = plot_rect(0).get_center(); set_meta("slow", true)
	interact(); ok = ok and job.size() > 0 and int(f.plots[0].soil) == 0
	job_step(1.0); ok = ok and int(f.plots[0].soil) == 0
	job_step(1.5); ok = ok and job.is_empty() and int(f.plots[0].soil) == 1
	interact(); hpos += Vector2(80, 0); job_step(0.1); ok = ok and job.is_empty() and f.plots[0].crop == ""
	remove_meta("slow")
	f.plots[0].crop = "tomato"; f.plots[0].wet = true; f.plots[0].age = 0.0
	var early := growth(f.plots[0]); save.clock = 0.7; ok = ok and growth(f.plots[0]) > early and "MIN" in grow_words(f.plots[0])
	var plain := grow_rate(); f.compost = 1; f.sprinkler = 1; ok = ok and grow_rate() > plain
	new_day(); ok = ok and f.plots[0].wet
	for i in SPOTS.size():
		if SPOTS[i][2] != 12: continue
		set_state("shore"); enter(i); ok = ok and at_shop(12) and displays().any(func(d): return d[0].begins_with("SPRINKLER"))
	hpos = plot_rect(0).get_center(); set_state("shore"); await get_tree().process_frame
	# a line speaks once when it appears, and again when it changes
	said = ""; var heard := lines_spoken
	voice("HELLO THERE", 400.0); voice("HELLO THERE", 400.0); ok = ok and lines_spoken == heard + 1
	voice("GOODBYE", 400.0); ok = ok and lines_spoken == heard + 2 and babble("HELLO THERE", 400.0).data.size() > 1000
	# portrait controls press real keys and let them go
	set_state("shore"); deck.set_process(false); deck.turn(true)
	deck.down(0, Vector2(298, 132)); ok = ok and deck.held.has(KEY_SPACE); deck.up(0); ok = ok and deck.held.is_empty()
	deck.down(1, Vector2(66, 134)); await get_tree().process_frame; ok = ok and Input.is_physical_key_pressed(save.keys[3]) and deck.held.size() == 1
	deck.steer(Vector2(18, 112)); ok = ok and deck.held.size() == 2; deck.up(1); ok = ok and deck.held.is_empty()
	deck.turn(false); ok = ok and get_viewport().global_canvas_transform == Transform2D.IDENTITY; deck.set_process(true); await get_tree().process_frame; set_state("shore")
	print("SELFTEST2 ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)

# what the hub does to one on-screen walker, for the routine check
func if_step(w: Dictionary) -> void:
	var to: Vector2 = w.p + w.v / 30.0
	if Rect2(hub_cam(), Vector2(W, H)).grow(24).has_point(w.p) and walkable(to): w.p = to

func pub_test() -> bool:
	var keep := f.duplicate(true)
	var coins: int = save.coins
	f.paths = ["farmer"]; f.bought = []; f.barn = {}; f.logs = 0; f.served = 0; f.sold.pub = 0
	save.coins = 100; buy_path("woodcutter")
	var ok: bool = not has_path("woodcutter") and save.coins == 100   # too poor
	buy_item(pub_goods()[1]); ok = ok and have("egg") == 1 and save.coins == 88
	save.coins = 5; buy_item(pub_goods()[1]); ok = ok and have("egg") == 1 and save.coins == 5
	f.barn = {}
	save.coins = 1600; buy_path("woodcutter")
	ok = ok and has_path("woodcutter") and save.coins == 100 and progress("woodcutter") >= HEAD_START
	ok = ok and shift_test()
	ok = ok and SPOTS.filter(func(s): return s[2] == PUB).size() == 1 and not SPOTS.any(func(s): return s[2] == 5)
	f = keep
	save.coins = coins
	return ok

# one night: a guest orders, you serve them, a hired cook works alone, wages come out
func shift_test() -> bool:
	f.today = {}; f.staff = {}; f.lv = {}; f.menu = [0, 0, 0]
	save.coins = 1000
	pub.hire("cook")
	var ok: bool = save.coins == 700 and pub.rank("cook") == 1
	pub.open(); ok = ok and state == "service"
	pub.next_in = 999.0
	pub.seats[0] = {"id": 3, "x": pub.SEATS[0], "state": "wait", "cat": 0, "dish": pub.dish(0), "time": 0.0, "mood": 1.0}
	pub.tap(0); pub.mini.fill = 0.7; pub.act()
	ok = ok and f.served == 1 and save.coins == 715
	pub.seats[1] = {"id": 4, "x": pub.SEATS[1], "state": "wait", "cat": 1, "dish": pub.dish(1), "time": 0.0, "mood": 1.0}
	for i in 200: pub.step(0.05)
	ok = ok and f.served == 2
	var before: int = save.coins
	pub.close(); ok = ok and save.coins == before - pub.WAGE
	pub.close(); ok = ok and state == "shore"
	pub.open(); ok = ok and state == "shore"   # once a day
	return ok

func sleep_test() -> bool:
	f.plots[0].crop = "tomato"
	f.plots[0].wet = true
	f.plots[0].age = 0.0
	save.clock = 0.82
	sleep()
	return is_equal_approx(float(f.plots[0].age), 2 * grow_rate())

func rain_test() -> bool:
	var real := season()
	var ok := true
	for pair in [["summer", 0], ["rains", 1], ["winter", 2]]:
		for c in pair[0]: type_letter(c)
		ok = ok and season() == pair[1]
	for c in "winter": type_letter(c)
	return ok and season() == real

func raid_shots() -> void:
	for kind in ["mole", "eagle", "wolf"]:
		new_farm()
		f.gender = ""
		raid_demo(kind)
		fight.elapsed = fight.WAVE
		fight.boss = fight.p + Vector2(75, -20)
		fight.rope = 20
		for i in 6: fight.add_goon()
		await get_tree().create_timer(1.2).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shot_%s.png" % kind)
	get_tree().quit()

func farm_shots() -> void:
	new_farm()
	f.gender = "male"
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
	for s in ["forest", "nia", "clock", "choose", "store", "behind"]:
		set_state("shore")
		save.clock = 0.45
		f.paths = ["farmer", "rancher", "woodcutter"]
		f.wagon = 2; f.horse = 1; f.logs = 8; f.guide = -1
		hpos = {"nia": Vector2(300, 139), "clock": Vector2(300, 139), "choose": Vector2(300, 139), "store": Vector2(300, 139), "forest": Vector2(300, -100), "farm": Vector2(850, -90), "bridge": Vector2(765, 18), "night": Vector2(330, 139), "mill": Vector2(1330, 139), "behind": Vector2(890, -70)}[s]
		hdir = "right"
		f.career = "woodcutter"
		f.guide = {"nia": 0, "clock": 2, "store": 1}.get(s, -1)
		if s == "choose":
			f.paths = []
			set_state("paths")
		if s == "store":
			store_tab = 4
			room = 2
			set_state("store")
		under = true
		t = 1.0
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shot_%s.png" % s)
	get_tree().quit()

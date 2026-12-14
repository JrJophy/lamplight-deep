extends RefCounted
# The main character, built from poses so every animation stays on-model.
# Canvas is 32x32, feet on row 30, centred on x = 16. "side" faces right.

const SIZE := 32
const INK := Color("181020")
# frames per animation; SIDE_ONLY ones have a single facing
const ANIMS := {"idle": 4, "walk": 6, "carry": 6, "push": 6, "chop": 4, "dig": 4, "water": 4, "harvest": 4, "cheer": 4, "rain": 2, "sit": 2, "swim": 4, "sleep": 2, "talk": 4, "angry": 4}
const NPC_ANIMS := ["idle", "walk", "talk", "cheer", "angry", "rain", "sit"]
const PLAYER_SKIP := ["talk", "angry"]
const SIDE_ONLY := ["rain", "sit", "swim", "sleep"]
const LOOKS := {
	"male": {"hair": "8a4a24", "coat": "c4582c", "trim": "f0d8a8", "legs": "34406a", "boot": "4a2a1c"},
	"female": {"hair": "3a2440", "coat": "2c8c88", "trim": "f4e8d0", "legs": "7a3858", "boot": "5a3420"}}

var img: Image
var c: Dictionary

func _init(who) -> void:   # "male", "female" or an NPC look
	var look: Dictionary = LOOKS[who] if who is String else who
	c = {"skin": Color("f6c29a"), "skin2": Color("d89a78"), "eye": Color("2a3868"), "white": Color.WHITE, "blush": Color("f09080"), "mouth": Color("a84848"), "wood": Color("a8703c"), "steel": Color("c8d0e0"), "water": Color("78c8f8"), "leaf": Color("58b048"), "gold": Color("f8d048")}
	c.style = look.get("style", "long" if (who is String and who == "female") else "short")
	c.hat = look.get("hat", "")
	c.beard = look.get("beard", false)
	c.glasses = look.get("glasses", false)
	for k in ["hair", "coat", "trim", "legs", "boot", "apron", "hat_col"]:
		if not look.has(k): continue
		c[k] = Color(look[k])
		c[k + "2"] = Color(look[k]).darkened(0.3)
		c[k + "3"] = Color(look[k]).lightened(0.22)
	c.female = look.get("female", who is String and who == "female")

func box(x: int, y: int, w: int, h: int, col: String) -> void:
	var r := Rect2i(x, y, w, h).intersection(Rect2i(0, 0, SIZE, SIZE))
	if r.has_area(): img.fill_rect(r, c[col])

func dot(x: int, y: int, col: String) -> void: box(x, y, 1, 1, col)

# thick line, used for arms and tool handles
func limb(a: Vector2i, b: Vector2i, col: String, thick := 2) -> void:
	var steps := maxi(1, maxi(absi(b.x - a.x), absi(b.y - a.y)))
	for i in steps + 1:
		var p := Vector2(a).lerp(Vector2(b), float(i) / steps).round()
		box(int(p.x), int(p.y), thick, thick, col)

func arm(from: Vector2i, hand: Vector2i, far := false) -> void:
	limb(from, hand, "coat2" if far else "coat")
	box(hand.x, hand.y, 2, 2, "skin2" if far else "skin")

func leg(x: int, lift: int, top: int) -> void:
	box(x, top, 3, maxi(1, 28 - lift - top), "legs")
	box(x, top, 1, maxi(1, 28 - lift - top), "legs2")
	box(x, 28 - lift, 3, 3, "boot")
	box(x, 28 - lift, 3, 1, "boot3")

func tool(kind: String, hand: Vector2i, tip: Vector2i) -> void:
	if kind == "can":
		box(hand.x - 1, hand.y + 1, 6, 5, "steel")
		box(hand.x - 1, hand.y + 4, 6, 2, "eye")
		limb(Vector2i(hand.x + 4, hand.y + 3), tip, "steel", 1)
		return
	limb(hand, tip, "wood", 1)
	if kind == "axe":
		box(tip.x - 2, tip.y - 1, 4, 4, "steel")
		box(tip.x - 2, tip.y - 1, 1, 4, "white")
	elif kind == "hoe":
		box(tip.x - 3, tip.y, 6, 2, "steel")

func head(dir: String, y: int, blink: bool, open_mouth: bool, tip_back: bool) -> void:
	var female: bool = c.female
	var long: bool = c.style == "long"
	if long and dir != "up":   # long hair behind the face
		if dir == "side":
			box(7, y + 3, 5, 12, "hair2")
			box(6, y + 8, 3, 6, "hair")
		else:
			box(8, y + 4, 16, 11, "hair2")
			box(9, y + 13, 3, 3, "hair")
			box(20, y + 13, 3, 3, "hair")
	if dir == "up":
		box(9, y + 2, 14, 11, "hair")
		box(10, y, 12, 3, "hair")
		box(11, y + 1, 7, 2, "hair3")
		box(9, y + 10, 14, 3, "hair2")
		if long:
			box(10, y + 12, 12, 6, "hair")
			box(12, y + 17, 8, 2, "hair2")
			box(13, y + 9, 6, 2, "trim")   # hair ribbon
		dress_head(dir, y)
		return
	var x := 10
	box(x, y + 2, 12, 11, "skin")
	box(x + 1, y + 13, 10, 1, "skin")
	box(x, y + 11, 1, 2, "skin2")
	box(x + 11, y + 11, 1, 2, "skin2")
	box(10, y, 12, 4, "hair")
	box(9, y + 1, 14, 3, "hair")
	box(12, y + 1, 6, 1, "hair3")
	var ey := y + 7 - (2 if tip_back else 0)
	if dir == "down":
		box(9, y + 3, 2, 7 if long else 5, "hair")
		box(21, y + 3, 2, 7 if long else 5, "hair")
		box(10, y + 4, 4, 2, "hair")      # fringe
		box(18, y + 4, 4, 1, "hair")
		box(14, y + 4, 2, 1, "hair2")
		if c.style == "short": box(15, y - 1, 2, 2, "hair")   # tuft
		for ex in [12, 18]:
			if blink: box(ex, ey + 1, 2, 1, "eye")
			else:
				box(ex, ey, 2, 3, "eye")
				dot(ex, ey, "white")
			if female: dot(ex - 1 if ex < 16 else ex + 2, ey, "eye")   # lashes
		dot(11, y + 10, "blush")
		dot(20, y + 10, "blush")
		box(15, y + 10, 2, 2 if open_mouth else 1, "mouth")
	else:   # profile, facing right
		box(9, y + 3, 6, 8, "hair")
		box(9, y + 10, 4, 2, "hair2")
		box(14, y + 3, 7, 2, "hair")
		box(13, y + 8, 2, 3, "skin2")          # ear
		if not female: box(21, y + 2, 2, 2, "hair")
		if blink or tip_back: box(18, ey + 1, 3, 1, "eye")
		else:
			box(19, ey, 2, 3, "eye")
			dot(19, ey, "white")
		dot(22, ey + 3, "skin2")               # nose
		dot(18, ey + 3, "blush")
		if open_mouth: box(20, ey + 4, 3, 2, "mouth")
		else: dot(20, ey + 4, "mouth")
	dress_head(dir, y)

func dress_head(dir: String, y: int) -> void:
	var front := dir == "down"
	var side := dir == "side"
	match c.style:
		"bun":
			if side: box(7, y + 2, 4, 5, "hair")
			else: box(13, y - 2, 6, 4, "hair")
		"spiky":
			for x in [10, 14, 18]: box(x, y - 2, 3, 3, "hair")
		"bald":
			box(11, y, 10, 3, "skin")
			box(13, y + 1, 4, 1, "white")
	if c.beard and dir != "up":
		if front:
			box(11, y + 10, 10, 4, "hair")
			box(13, y + 14, 6, 2, "hair2")
			box(14, y + 10, 4, 1, "mouth")
		else:
			box(16, y + 10, 7, 4, "hair")
			box(17, y + 14, 4, 2, "hair2")
	if c.glasses and dir != "up":
		var ey := y + 6
		for x in ([11, 17] if front else [18]):
			box(x, ey + 4, 4, 1, "steel")
			dot(x, ey + 2, "steel")
			dot(x + 3, ey + 2, "steel")
		if front: box(15, ey + 2, 2, 1, "steel")
	match c.hat:
		"cap":
			box(10, y - 2, 12, 5, "hat_col")
			box(12, y - 1, 6, 1, "white")
			if front: box(9, y + 3, 14, 1, "eye")
			elif side: box(20, y + 2, 5, 2, "hat_col")
		"straw":
			box(11, y - 3, 10, 5, "gold")
			box(6, y + 2, 20, 2, "gold")
			box(11, y + 1, 10, 1, "mouth")
		"chef":
			box(11, y - 3, 10, 6, "white")
			box(9, y - 3, 14, 3, "white")
			box(11, y + 2, 10, 1, "steel")
		"hood":
			box(9, y - 1, 14, 4, "hat_col")
			if dir == "up": box(9, y + 2, 14, 11, "hat_col")
			else:
				box(8, y + 2, 3, 11, "hat_col")
				if front: box(21, y + 2, 3, 11, "hat_col")
		"bandana":
			box(9, y + 1, 14, 3, "hat_col")
			box(7 if side else 21, y + 3, 3, 3, "hat_col")
		"veil":
			box(10, y - 1, 12, 3, "white")
			if dir == "up": box(9, y + 2, 14, 14, "white")
			else:
				box(7, y + 2, 3, 14, "white")
				if front: box(22, y + 2, 3, 14, "white")

func torso(dir: String, y: int) -> void:
	var x := 12 if dir == "side" else 11
	var w := 8 if dir == "side" else 10
	box(x, y, w, 8, "coat")
	box(x, y, 2, 8, "coat2")
	box(x + w - 2, y + 1, 1, 6, "coat3")
	box(x, y + 6, w, 1, "boot")               # belt
	if c.female:
		box(x - 1, y + 7, w + 2, 3, "coat")   # flared tunic
		box(x - 1, y + 9, w + 2, 1, "trim")
	if c.has("apron") and dir != "up":
		box(17 if dir == "side" else 13, y + 3, 3 if dir == "side" else 6, 7, "apron")
	if dir == "down":
		box(14, y, 4, 2, "trim")
		box(15, y + 2, 2, 4, "trim")
		dot(16, y + 6, "gold")
	elif dir == "side":
		box(17, y, 3, 2, "trim")
		dot(19, y + 6, "gold")
	else:
		box(14, y, 4, 1, "trim")

func outline() -> Image:
	var out: Image = img.duplicate()
	for y in SIZE:
		for x in SIZE:
			if img.get_pixel(x, y).a > 0: continue
			for o in [Vector2i.LEFT, Vector2i.RIGHT, Vector2i.UP, Vector2i.DOWN]:
				var q: Vector2i = Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < SIZE and q.y < SIZE and img.get_pixelv(q).a > 0:
					out.set_pixel(x, y, INK)
					break
	return out

func frame(anim: String, dir: String, f: int) -> Image:
	img = Image.create(SIZE, SIZE, false, Image.FORMAT_RGBA8)
	if anim == "swim": return swim(f)
	if anim == "sleep": return sleep(f)
	if anim == "rain" or anim == "sit": dir = "side"
	var side := dir == "side"
	var bob := 0
	var blink := false
	var mouth := false
	var lift := [0, 0]
	var stride := [0, 0]
	var walking := anim in ["walk", "carry", "push"]
	if walking:
		var cycle := [[0, 2, -2], [0, 1, -1], [1, 0, 0], [0, -2, 2], [0, -1, 1], [1, 0, 0]]
		bob = -cycle[f][0]
		if side: stride = [cycle[f][1] * 2, cycle[f][2] * 2]
		lift = [2 if f == 1 or f == 2 else 0, 2 if f >= 4 else 0]
	elif anim == "idle":
		bob = 1 if f == 2 else 0
		blink = f == 3
	elif anim == "harvest":
		bob = [2, 5, 5, 1][f]
	elif anim in ["chop", "dig"]:
		bob = [0, -1, 3, 2][f]
		mouth = f == 2
	elif anim == "water":
		bob = [0, 1, 2, 1][f]
	elif anim == "cheer":
		bob = [0, -3, -4, -3][f]
		mouth = true
		if f > 0: lift = [f - (1 if f == 3 else 0), f - (1 if f == 3 else 0)]
	elif anim == "talk":
		mouth = f % 2 == 1
		bob = 1 if f == 2 else 0
	elif anim == "angry":
		mouth = true
		bob = f % 2
	elif anim == "rain":
		mouth = true
		bob = f % 2
	var hy := 4 + bob
	var by := hy + 14
	var lean := 2 if anim == "push" else 0
	var top := by + 8
	# legs
	if anim == "sit":
		box(14, 24, 10, 3, "legs")
		box(22, 24, 3, 6, "legs2")
		box(22, 28, 5, 3, "boot")
		by = 17
		hy = 3 + f
	elif side:
		leg(13 + stride[0] - lean, lift[0], mini(top, 27))
		leg(16 + stride[1] - lean, lift[1], mini(top, 27))
	else:
		leg(12, lift[0], mini(top, 27))
		leg(17, lift[1], mini(top, 27))
	# hands: default hang at the sides, swinging with the step
	var swing: int = [0, 1, 0, 0, -1, 0][f] if walking else 0
	var lh := Vector2i(9, by + 6 - swing)
	var rh := Vector2i(21, by + 6 + swing)
	var ls := Vector2i(10, by + 1)
	var rs := Vector2i(20, by + 1)
	if side:
		ls = Vector2i(14, by + 1)
		rs = ls
		rh = Vector2i(15 + swing * 4, by + 6)
		lh = Vector2i(15 - swing * 4, by + 6)
	var kind := ""
	var tip := Vector2i.ZERO
	var down := dir == "down"
	match anim:
		"carry":
			lh = Vector2i(9, hy - 1) if not side else Vector2i(12, hy - 2)
			rh = Vector2i(21, hy - 1) if not side else Vector2i(20, hy - 2)
		"push":
			rh = Vector2i(24, by + 3) if side else Vector2i(19, by + 4)
			lh = Vector2i(23, by + 4) if side else Vector2i(11, by + 4)
		"chop", "dig":
			kind = "axe" if anim == "chop" else "hoe"
			if side:
				rh = [Vector2i(13, by - 2), Vector2i(10, by - 4), Vector2i(21, by + 3), Vector2i(20, by + 3)][f]
				tip = rh + [Vector2i(-6, -7), Vector2i(-7, -3), Vector2i(7, 4), Vector2i(6, 5)][f]
				if anim == "chop" and f == 2: tip = rh + Vector2i(8, -1)
			else:
				rh = [Vector2i(21, by - 2), Vector2i(20, by - 5), Vector2i(17, by + 4), Vector2i(17, by + 4)][f]
				tip = rh + [Vector2i(4, -8), Vector2i(2, -9), Vector2i(1, 3 if down else -9), Vector2i(1, 3 if down else -9)][f]
			lh = rh + Vector2i(-2, 1)
		"water":
			kind = "can"
			rh = Vector2i(21, by + 2) if side else Vector2i(17, by + 3)
			tip = rh + Vector2i(8, [2, 4, 6, 4][f])
		"harvest":
			var reach: int = [4, 9, 9, 3][f]
			rh = Vector2i(21, by + reach - 2) if side else Vector2i(18, by + reach - 2)
			lh = Vector2i(19, by + reach - 2) if side else Vector2i(12, by + reach - 2)
		"cheer":
			lh = Vector2i(5, by - 5) if f > 0 else lh
			rh = Vector2i(25, by - 5) if f > 0 else rh
		"talk":
			rh = Vector2i(23, by + 2 - (f % 2) * 2)
		"angry":
			lh = Vector2i(6, by - 3 + (f % 2) * 3)
			rh = Vector2i(24, by - 3 + (1 - f % 2) * 3)
		"sit":
			rh = Vector2i(23, by + 5)
			lh = Vector2i(21, by + 6)
			ls = Vector2i(15, by + 1)
			rs = ls
		"rain":
			rh = Vector2i(21, by + 2)
			lh = Vector2i(10, by + 7)
			ls = Vector2i(14, by + 1)
			rs = ls
	if side: arm(ls, lh, true)
	if dir == "up" and kind != "": tool(kind, rh, tip)
	torso(dir, by)
	# raised arms go behind the head so they never cross the face
	var raised := rh.y < by
	if raised:
		if not side: arm(ls, Vector2i(lh.x if anim == "carry" else 8, lh.y))
		arm(rs, rh)
	head(dir, hy, blink, mouth, anim == "rain")
	if not raised:
		if not side: arm(ls, lh)
		arm(rs, rh)
	if kind != "" and dir != "up": tool(kind, rh, tip)
	if anim == "water" and f > 0:
		for k in 5: dot(tip.x + (k % 3), tip.y + 2 + (k * 2 + f) % 6, "water")
	if anim == "harvest" and f == 3:
		box(rh.x - 1, rh.y - 3, 3, 3, "leaf")
		box(rh.x, rh.y - 1, 2, 2, "coat3")
	if anim == "rain":
		box(23, hy + 7, 3, 2, "blush")        # tongue out
		dot(26, (hy + f * 3) % SIZE, "water")
		for p in [Vector2i(26, 1), Vector2i(28, 1), Vector2i(25, 2), Vector2i(26, 2), Vector2i(27, 2), Vector2i(28, 2), Vector2i(29, 2), Vector2i(26, 3), Vector2i(27, 3), Vector2i(28, 3), Vector2i(27, 4)]: dot(p.x, p.y, "blush")
	if anim == "angry":   # steam mark
		for p in [Vector2i(25, 3 + f % 2), Vector2i(28, 5 - f % 2)]:
			box(p.x, p.y, 3, 1, "mouth")
			box(p.x + 1, p.y - 1, 1, 3, "mouth")
	if anim == "cheer" and f == 2:
		for p in [Vector2i(4, 4), Vector2i(27, 6), Vector2i(6, 14)]:
			box(p.x, p.y - 1, 1, 3, "gold")
			box(p.x - 1, p.y, 3, 1, "gold")
	return outline()

# flat in the water, head to the right, legs kicking
func swim(f: int) -> Image:
	var kick: int = [-2, 0, 2, 0][f]
	limb(Vector2i(10, 17), Vector2i(3, 16 + kick), "legs")
	limb(Vector2i(10, 19), Vector2i(3, 20 - kick), "legs2")
	box(1, 15 + kick, 3, 4, "boot")
	box(1, 19 - kick, 3, 4, "boot")
	box(10, 15, 10, 7, "coat")
	box(10, 20, 10, 2, "coat2")
	box(11, 12, 7, 4, "steel")                # air tank
	box(11, 12, 7, 1, "white")
	box(18, 9, 9, 10, "skin")
	box(17, 8, 9, 4, "hair")
	box(17, 9, 4, 8, "hair")
	if c.female:
		limb(Vector2i(17, 10), Vector2i(10, 9 + kick), "hair", 3)
	box(23, 11, 5, 4, "gold")                 # mask and lamp
	box(24, 12, 3, 2, "water")
	dot(25, 17, "mouth")
	arm(Vector2i(17, 19), Vector2i(23 + (f % 2) * 2, 22 - f % 2))
	return outline()

# only the head shows above the quilt
func sleep(f: int) -> Image:
	head("down", 6, true, false, false)
	box(8, 19, 16, 11, "coat")
	box(8, 19, 16, 3, "trim")
	for k in 3: box(10 + k * 5, 24 + f, 2, 2, "coat3")
	var z := Vector2i(25, 9 - f * 3)
	box(z.x, z.y, 4, 1, "white")
	dot(z.x + 2, z.y + 1, "white")
	dot(z.x + 1, z.y + 2, "white")
	box(z.x, z.y + 3, 4, 1, "white")
	return outline()

# every frame of one character: {"walkdown0": Image, ...}
func all() -> Dictionary:
	var out := {}
	for anim in ANIMS:
		if anim in PLAYER_SKIP: continue
		for dir in (["side"] if anim in SIDE_ONLY else ["down", "up", "side"]):
			for f in ANIMS[anim]: out["%s%s%d" % [anim, dir, f]] = frame(anim, dir, f)
	return out

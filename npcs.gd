extends RefCounted
# Everyone in town. Keys: 1-5 villagers, 100+room id keepers, 130 stall, 200+buyer, 300 Nia.
# [name, female, hair, style, coat, legs, extras]

const CAST := {
	1: ["PIP", false, "d89030", "spiky", "3f8c50", "4a3a58", {}],
	2: ["ROSA", true, "a03828", "bun", "7a50a8", "58405a", {}],
	3: ["HAL", false, "303040", "short", "c89030", "34384e", {"hat": "cap", "hat_col": "3a6090"}],
	4: ["WINNIE", true, "d8b060", "long", "3878a8", "504058", {"hat": "straw"}],
	5: ["BARNABY", false, "c8c8d0", "bald", "8a5030", "3a3448", {"beard": true, "glasses": true}],
	100: ["SMITH BRAN", false, "3a2418", "short", "7a3830", "302830", {"beard": true, "apron": "6a5040"}],
	101: ["NET-MAKER OLA", true, "e8a040", "bun", "2a7a70", "404060", {"apron": "c8b890"}],
	102: ["OLD DIVER FINN", false, "d8d8e0", "short", "305880", "283850", {"beard": true, "hat": "cap", "hat_col": "a83838"}],
	103: ["KEEPER NEMI", true, "282038", "long", "4868a8", "2c2c48", {"glasses": true}],
	104: ["LIBRARIAN ORLA", true, "8890a0", "bun", "684878", "3a2c48", {"glasses": true}],
	105: ["BAKER ANA", true, "b86828", "bun", "e89868", "805040", {"apron": "f8f4ec"}],
	106: ["MADAME VELL", true, "502858", "long", "a83870", "382048", {"hat": "hood", "hat_col": "6a2858"}],
	108: ["CARPENTER JOSS", false, "b06028", "spiky", "4a8048", "584030", {"apron": "a87840"}],
	109: ["MARA", true, "6a3a20", "long", "c85868", "704058", {}],
	110: ["TOM", false, "684020", "short", "68883c", "404040", {"glasses": true}],
	112: ["SOWER WREN", true, "c87838", "short", "789838", "6a5030", {"hat": "straw"}],
	113: ["DEALER HOB", false, "281c18", "short", "986838", "384028", {"hat": "straw", "beard": true}],
	114: ["SMITH AGNA", true, "c83828", "bun", "585868", "2c2c34", {"apron": "483830", "hat": "bandana", "hat_col": "e0a030"}],
	115: ["BUTCHER ROLF", false, "503020", "bald", "d8d8d0", "603838", {"beard": true, "apron": "b84848"}],
	116: ["CARPENTER ODA", true, "e0c070", "short", "a85830", "405068", {"hat": "bandana", "hat_col": "38708c", "apron": "8a6a48"}],
	117: ["MILLER BRAM", false, "d0a050", "spiky", "b09870", "584838", {"hat": "cap", "hat_col": "785838", "apron": "e8e0c8"}],
	130: ["FISHMONGER", false, "202830", "short", "d8d040", "384058", {"hat": "hood", "hat_col": "c8a828"}],
	200: ["BAKER ANA", true, "b86828", "bun", "e89868", "805040", {"apron": "f8f4ec"}],
	201: ["OLD TOMAS", false, "e0e0e8", "bald", "607088", "403c48", {"beard": true}],
	202: ["MIRA THE BRIDE", true, "784020", "long", "f4f0f8", "d8d0e0", {"hat": "veil"}],
	203: ["DOCTOR VELL", false, "282830", "short", "e8ecf4", "303858", {"glasses": true}],
	204: ["CHEF MOSS", false, "386838", "spiky", "f0e8e0", "303030", {"hat": "chef"}],
	400: ["BANKER ODO", false, "505868", "bald", "283850", "202830", {"glasses": true}],
	300: ["NIA", true, "1c2038", "long", "8a58c8", "3a2860", {"hat": "bandana", "hat_col": "58c890"}]}

static func look(id: int) -> Dictionary:
	var c: Array = CAST[id]
	var out := {"female": c[1], "hair": c[2], "style": c[3], "coat": c[4], "trim": "f0e0c0", "legs": c[5], "boot": "4a2e1c"}
	out.merge(c[6])
	return out

# ---------- the five street villagers ----------
# likes: [loved, liked], day: [from hour, x] along their own street (y), story: [hearts, ask, item, n, thanks, coins]
# "bread" is bought on the spot, so every profession can start every story.
const FRIENDS := {
	1: {"y": 160, "likes": ["egg", "honey"], "day": [[6, 120], [11, 640], [17, 340]],
		"hello": ["I'M GOING TO BE A DIVER TOO!", "I FOUND A CRAB. HE IS CALLED SIR."],
		"story": [[1, "MUM FORGOT MY BREAKFAST. BREAD?", "bread", 1, "THANKS! DAD WAS A DIVER, YOU KNOW.", 20],
			[2, "SIR THE CRAB IS HUNGRY TOO.", "bread", 3, "SIR SAYS DAD'S LAMP IS UNDER CHAPEL STEPS.", 40],
			[3, "HELP ME BAKE DAD'S HONEY CAKE.", "honey", 1, "IT SMELLS LIKE HIM. I'M NOT SCARED NOW.", 200]]},
	2: {"y": 160, "likes": ["tomato", "cheese"], "day": [[6, 340], [11, 140], [17, 620]],
		"hello": ["MY GRAN'S HOUSE IS DOWN THERE.", "I PAINT THE TOWN AS IT WAS."],
		"story": [[1, "I PAINT BEST AFTER A BITE.", "bread", 2, "GRAN HAD A BLUE DOOR. I REMEMBER.", 40],
			[2, "RED PAINT IS JUST TOMATOES AND PATIENCE.", "tomato", 3, "THERE. GRAN'S WINDOW BOXES.", 150],
			[3, "ONE LAST PICNIC, LIKE GRAN MADE.", "cheese", 1, "I HUNG THE PAINTING AT HOME. THANK YOU.", 250]]},
	3: {"y": 295, "likes": ["potato", "meat"], "day": [[6, 420], [11, 220], [17, 120]],
		"hello": ["THE TIDE TELLS ME THINGS.", "MY BOAT LEAKS. ONLY A LOT."],
		"story": [[1, "CAN'T BAIL ON AN EMPTY STOMACH.", "bread", 2, "THIS BOAT TOOK ME OUT THE NIGHT IT SANK.", 40],
			[2, "STEW WOULD WARM THESE OLD HANDS.", "potato", 4, "I HEARD THE BELL RING AS THE WATER ROSE.", 120],
			[3, "THE HULL NEEDS NEW TIMBER.", "logs", 6, "SHE FLOATS! I'LL ROW PAST THE BELL AT DAWN.", 250]]},
	4: {"y": 160, "likes": ["milk", "carrot"], "day": [[6, 660], [11, 320], [17, 160]],
		"hello": ["LOVELY DAY FOR MUD.", "MY GOAT ATE MY HAT. THIS IS MY OTHER ONE."],
		"story": [[1, "SKIPPED LUNCH AGAIN. SPARE A LOAF?", "bread", 1, "I HAD A FARM. THE WATER HAS IT NOW.", 20],
			[2, "A STRAY CALF NEEDS MILK.", "milk", 2, "SHE DRANK IT ALL. I CALL HER PUDDLE.", 100],
			[3, "PUDDLE'S READY FOR CARROTS.", "carrot", 5, "SHE FOLLOWS ME EVERYWHERE. I'M HOME AGAIN.", 220]]},
	5: {"y": 160, "likes": ["cabbage", "goat milk"], "day": [[6, 180], [11, 400], [17, 680]],
		"hello": ["I TAUGHT AT THE OLD SCHOOL.", "THE GOLD IDOL? JUST A STORY... PROBABLY."],
		"story": [[1, "MARKING MEMORIES IS HUNGRY WORK.", "bread", 2, "I WRITE DOWN EVERY STREET WE LOST.", 40],
			[2, "MY KNEES WANT CABBAGE SOUP.", "cabbage", 2, "THE IDOL WAS REAL. THE MAYOR HID IT.", 160],
			[3, "A FIRE TO DRY THE OLD PAGES.", "logs", 4, "THE BOOK IS DONE. YOU ARE IN THE LAST CHAPTER.", 220]]}}

static func spot(id: int, hour: float) -> Vector2:
	var day: Array = FRIENDS[id].day
	var x: int = day[day.size() - 1][1]
	for step in day:
		if hour >= step[0]: x = step[1]
	return Vector2(x, FRIENDS[id].y)

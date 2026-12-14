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
	103: ["CURATOR", true, "282038", "long", "4868a8", "2c2c48", {"glasses": true}],
	104: ["LIBRARIAN ORLA", true, "8890a0", "bun", "684878", "3a2c48", {"glasses": true}],
	105: ["BAKER", false, "a86830", "short", "e8e0d0", "6a4a3a", {"hat": "chef", "apron": "f8f4ec"}],
	106: ["CURIO KEEPER", true, "502858", "long", "a83870", "382048", {"hat": "hood", "hat_col": "6a2858"}],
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
	300: ["NIA", true, "1c2038", "long", "8a58c8", "3a2860", {"hat": "bandana", "hat_col": "58c890"}]}

static func look(id: int) -> Dictionary:
	var c: Array = CAST[id]
	var out := {"female": c[1], "hair": c[2], "style": c[3], "coat": c[4], "trim": "f0e0c0", "legs": c[5], "boot": "4a2e1c"}
	out.merge(c[6])
	return out

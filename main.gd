extends Node2D
# Lamplight Deep. World is drawn here, darkness is a shader, HUD/menus are drawn by `hud`.

const W := 320
const H := 180
const WW := 800
const CHUNK := 400
const INK := Color("16101f")
const FONT := {"A":"25755","B":"65656","C":"34443","D":"65556","E":"74647","F":"74644","G":"34553","H":"55755","I":"72227","J":"11152","K":"55655","L":"44447","M":"57755","N":"65555","O":"25552","P":"65644","Q":"25563","R":"65655","S":"34216","T":"72222","U":"55557","V":"55552","W":"55775","X":"55255","Y":"55222","Z":"71247","0":"75557","1":"26227","2":"61247","3":"71316","4":"55711","5":"74716","6":"34757","7":"71222","8":"75757","9":"75716",".":"00002",",":"00024","!":"22202","?":"61202",":":"02020","-":"00700","+":"02720","/":"11244","'":"22000","(":"12221",")":"42224","%":"51245","$":"36736","#":"57575","*":"52500","@":"75743","&":"25256",">":"42124","<":"12421","=":"07070"}

# name, crate(0 treasure,1 scrap,2 junk), value, weight, min district depth 0..1, clue, shape, colour
const KINDS := [
	["TIN CUP",1,8,2,0.0,"THIN, DENTED, RINGS WHEN TAPPED",0,"9aa3ad"],
	["OLD BOOT",2,0,3,0.0,"SOFT, SOGGY, SMELLS AWFUL",1,"6b4a33"],
	["BRICK CHUNK",2,0,5,0.0,"ROUGH RED CLAY ALL THE WAY IN",2,"a4523f"],
	["COPPER PIPE",1,14,4,0.0,"GREEN CRUST, ORANGE UNDERNEATH",3,"c4763a"],
	["SILVER SPOON",0,30,1,0.0,"BRIGHT, WITH A STAMPED LION MARK",3,"e4ecf4"],
	["TIN SPOON",1,4,1,0.0,"DULL, NO MARK, BENDS EASILY",3,"a8b0b8"],
	["BRASS BELL",1,24,6,0.15,"YELLOW METAL, CRACKED DOWN ONE SIDE",4,"b8962f"],
	["GLASS BEAD",2,0,1,0.15,"SHINY BUT LIGHT, TINY BUBBLES INSIDE",5,"58d0b0"],
	["PEARL BROOCH",0,70,1,0.2,"COOL, HEAVY SHINE, FINE HAND WORK",5,"f4e8f0"],
	["IRON ANCHOR",1,45,14,0.25,"BLACK IRON, VERY HEAVY",6,"4a5260"],
	["CLAY POT",2,0,6,0.2,"PLAIN, CHIPPED, FACTORY SEAM",0,"b0764e"],
	["PAINTED VASE",0,90,6,0.3,"HAND BRUSHED BLUE, A SIGNATURE BELOW",0,"5a86d0"],
	["GOLD RING",0,120,1,0.35,"WARM YELLOW EVERYWHERE, STAMPED 22",7,"ffd03a"],
	["GILT RING",2,0,1,0.35,"YELLOW FLAKES OFF, GREY UNDERNEATH",7,"d8b850"],
	["STONE HEAD",1,20,12,0.4,"SMOOTH GREY STONE, NOSE MISSING",2,"8a92a0"],
	["MUSIC BOX",0,160,4,0.5,"TINY GEARS STILL CLICK INSIDE",8,"a86040"],
	["JADE FIGURE",0,220,3,0.6,"DEEP GREEN, COLD, NO BUBBLES",9,"3cae6c"],
	["GOLD IDOL",0,380,8,0.75,"SOLID, VERY WARM YELLOW, NO FLAKES",9,"ffc821"],
	["PAINTED IDOL",2,0,3,0.6,"WEIGHS TOO LITTLE, WOOD SHOWS",9,"e0b040"],
	["CROWN JEWEL",0,600,2,0.85,"RED FIRE DEEP INSIDE, ROYAL CUT",5,"ff3a5a"],
]
# name, price, weight, min depth 0..1, colour
const FISH := [["SPRAT",6,1,0.0,"a8c8e0"],["RED SNAPPER",14,2,0.0,"e0604a"],["BLUE TANG",18,2,0.15,"3a80e0"],["PUFFER",28,4,0.3,"d8c060"],["MOONFISH",40,3,0.45,"d8d8f8"],["VIOLET RAY",60,6,0.6,"9a60c8"],["GHOST FISH",90,2,0.75,"a0f8e0"],["LANTERN KOI",200,3,0.2,"ffb820"]]
const EVENTS := ["","GOLDEN TIDE! RICHER FINDS TODAY.","BLACK WATER. WEAK LAMP, TRIPLE COMBOS.","SHOAL RUSH! FISH EVERYWHERE.","A HUGE SHARK GUARDS A HOARD BELOW."]
const PEOPLE := ["BAKER ANA","OLD TOMAS","MIRA THE BRIDE","DOCTOR VELL","LITTLE PIP"]
# door position, label, id (-1 dive, 0-2 gear, 3 aquarium, 4 library, 6 curios, 7 home, 8 home store, 9/10 neighbours, 11 locked, 20 pub)
const SPOTS := [[Vector2(80,100),"GEAR SHOP",2],[Vector2(240,100),"NET SHOP",1],[Vector2(400,100),"GUN SHOP",0],[Vector2(96,256),"AQUARIUM",3],[Vector2(384,256),"LIBRARY",4],[Vector2(240,380),"DIVE",-1],[Vector2(560,100),"THE PUB",20],[Vector2(544,256),"CURIOS",6],[Vector2(720,100),"MY HOUSE",7],[Vector2(720,256),"HOME STORE",8],[Vector2(880,100),"MARA'S HOUSE",9],[Vector2(840,256),"TOM'S HOUSE",10],[Vector2(980,100),"BANK",18],[Vector2(960,256),"SELL DEPOT",19],[Vector2(1080,100),"SEED SHOP",12],[Vector2(1080,256),"ANIMAL DEALER",13],[Vector2(1200,100),"BLACKSMITH",14],[Vector2(1200,256),"BUTCHER",15],[Vector2(1340,100),"CARPENTER",16],[Vector2(1340,256),"WOOD MILL",17]]
const TOWN_W := 1600
const FOUNTAIN := Vector2(240,139)
const DAY_SECONDS := 720.0
# key, label, price, what it does
const TREATS := {5:[["bread","FISH BREAD",40,"+20S AIR"],["soup","SEAWEED SOUP",50,"SWIM FASTER"],["cake","HONEY CAKE",50,"NET HOLDS +6"]],
	6:[["charm","LUCKY CHARM",60,"MORE HOARDS"],["oil","LAMP OIL",45,"LONGER LAMP"]]}
const DECOR := [["RUG",80],["POT PLANT",60],["PAINTING",150],["FLOOR LAMP",120],["BIG BED",250],["FISH TANK",300],["GOLD TROPHY",500]]
const ROOFS := ["c05830","3c6894","a83c34","2f8088","74508c","","d07830","8c4470","a84030","c89030","b85870","4c7090","6c7080","8c6040","4c8048","b07838","585868","a84850","806040","508070"]
const LAMPS := [Vector2(160,126), Vector2(320,126), Vector2(480,126), Vector2(640,126), Vector2(830,126), Vector2(930,126), Vector2(1030,126), Vector2(1140,126), Vector2(160,282), Vector2(315,282), Vector2(465,282), Vector2(625,282), Vector2(780,282), Vector2(900,282), Vector2(1020,282), Vector2(1140,282), Vector2(205,326), Vector2(276,326), Vector2(1260,126), Vector2(1420,126), Vector2(1260,282), Vector2(1420,282)]
const BUSHES := [Vector2(34,184),Vector2(150,62),Vector2(175,196),Vector2(320,70),Vector2(316,224),Vector2(470,196),Vector2(490,66),Vector2(612,186),Vector2(605,310),Vector2(40,318),Vector2(160,318),Vector2(322,320),Vector2(462,316),Vector2(180,70)]
# one-time secrets: position, coins, words
const EGGS := [[Vector2(400,52),150,"BEHIND THE GUN SHOP: A GOLDEN DUCK!"],[Vector2(24,328),100,"A MESSAGE IN A BOTTLE, WITH COINS!"],[Vector2(620,52),200,"THE MAYOR'S HIDDEN PURSE!"],[Vector2(96,208),80,"A LOOSE STONE... SOMEBODY'S SAVINGS."]]
const KEEPERS := ["SMITH BRAN","NET-MAKER OLA","OLD DIVER FINN"]
const GREET := [["POINTY END GOES AT THE FISH, FRIEND.","BACK AGAIN? THE EELS MUST LOVE YOU."],["EVERY KNOT HERE I TIED MYSELF.","A GOOD NET FORGIVES A BAD SWIMMER."],["BREATHE EASY. WELL, UP HERE YOU CAN.","I DOVE FOR FORTY YEARS. KEPT MOST OF MY TOES."]]
const BROKE := ["COINS FIRST, HERO.","NOT WITH THOSE POCKETS.","COME BACK RICHER."]
const BOUGHT := {
	"dmg":["SHARPENED IT MYSELF. MIND YOUR FINGERS.","THAT ONE WILL STING A SHARK."],"rate":["OILED AND QUICK.","NOW IT CHATTERS LIKE MY AUNT."],"range":["LONGER SPRING, LONGER REACH.","HIT THEM BEFORE THEY SMELL YOU."],
	"net":["MORE ROPE! DO NOT TRIP ON IT.","BIG LOOPS FOR BIG DREAMS."],"bag":["DOUBLE KNOTS. VERY STRONG.","THAT COULD HOLD MY COUSIN."],
	"tank":["FRESH AIR, BOTTLED THIS MORNING.","A FEW MORE BREATHS. USE THEM WELL."],"fins":["NOW YOU KICK LIKE A SEAL.","FAST FEET. SLOW WALLET."],"lamp":["BRIGHT AS MY OLD LIGHTHOUSE.","SEE MORE, SCREAM LESS."],
	"gun0":["THE RUSTY CLASSIC. SENTIMENTAL, ARE WE?"],"gun1":["TWO BARBS, TWICE THE FUN."],"gun2":["POINT IT AT A CROWD."],"gun3":["DO NOT LICK IT. IT HUMS."]}
const VILLAGERS := ["THE TIDE IS LOW. MY HOPES ARE LOWER.","I HEARD A BELL UNDER THE PIER LAST NIGHT.","MY GRAN'S HOUSE IS DOWN THERE. BLUE DOOR.","DON'T TRUST A SHINY SPOON.","THE PUB SELLS FISH BREAD. DON'T ASK.","YOU SMELL LIKE SEAWEED. NO OFFENCE.","THE GOLD IDOL? JUST A STORY... PROBABLY.","SHARKS CAN'T CLIMB PIERS. CAN THEY?"]
const BUYERS := ["BAKER ANA","OLD TOMAS","MIRA THE BRIDE","DOCTOR VELL","CHEF MOSS"]
const CLOTHES := ["c84a5a","4a9a5a","8a5ac0","d8a030","3a7ab0","b0603a"]
const SIGHTS := [["THE SUNKEN TEMPLE","d8c890"],["THE BONE FIELD","e8e4d0"],["THE CRYSTAL CAVE","70f0e0"],["THE FALLEN KING","b0a8c8"]]
const DISTRICTS := ["MARKET ROW","CHAPEL STEPS","SCHOOL LANE","CLOCK SQUARE","MAYOR'S HILL"]
const MEMORIES := [
	"THE MARKET WAS LOUD THAT MORNING. NOBODY NOTICED THE WELLS WERE SALTY.",
	"THE CHAPEL BELL RANG BY ITSELF. THE GROUND WAS ALREADY MOVING.",
	"A CHILD DREW THE SEA STANDING TALLER THAN THE CLOCK TOWER.",
	"THE CLOCK STOPPED AT NINE. THE LAMP KEEPER STAYED AT HER POST.",
	"THE MAYOR SOLD THE SEA WALL STONES FOR GOLD. THEN THE TIDE CAME.",
]
# name, price, shots per second, damage, range, pellets
const GUNS := [["SPEARGUN",0,1.0,1,62,1],["TWIN HARPOON",250,2.2,1,70,1],["SCATTER GUN",700,1.3,1,52,5],["SHOCK LANCE",1800,1.6,5,86,1]]
# key, label, base price, max
const UPS := [["tank","AIR TANK",60,12],["fins","FINS",70,8],["net","NET SIZE",80,10],["bag","NET STRENGTH",90,12],["lamp","LAMP",60,8],["dmg","GUN DAMAGE",110,10],["rate","FIRE RATE",110,8],["range","GUN RANGE",90,8]]
const ACTIONS := ["up","down","left","right","net","cut","pause"]
const DEF_KEYS := [KEY_W,KEY_S,KEY_A,KEY_D,KEY_SPACE,KEY_C,KEY_ESCAPE]
const DEF_PAD := [JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_A,JOY_BUTTON_B,JOY_BUTTON_START]

var save := {}
var state := "menu"
var t := 0.0
var hud: Node2D
var thumbs := false   # on-screen controls are showing
var SAVE_PATH := "user://save.json"
var show_goal := true
var dark: ColorRect
var music: AudioStreamPlayer
var sfx: Array = []
var snd := {}
var songs := {}
var tex := {}
var chunks: Array = []
var pockets: Array = []
var sights: Array = []
var sparks: Array = []
var pops: Array = []
var shake := 0.0
var old_best := 0
var beat_best := false
var seen_sights: Array = []
var beat := 0.0
var searched: Array = []
var quest_done := false
var boost: Dictionary = {}
var room := 0
var ipos := Vector2(160, 140)
var gift_day := {}
# once-a-day things; farm.gd keeps them in the save, per game day
func did(k: String) -> bool: return gift_day.has(k)
func mark(k: String) -> void: gift_day[k] = true
var page_line := 0
var buttons: Array = []
var focus := 0
var rebinding := -1
var rebind_pad := false
var last_input := "mouse"

# dive
var pos := Vector2.ZERO
var vel := Vector2.ZERO
var face := Vector2.RIGHT
var air := 60.0
var depth := 1200.0
var items: Array = []
var fish: Array = []
var event := 0
var bonus := 0
var hpos := Vector2(240, 368)
var hdir := "down"
var hstep := 0.0
var walkers: Array = []
var shop_id := 0
var shop_line := ""
var wanted: Dictionary = {}
var got_list: Dictionary = {}
var buyer := 0
var page := 0
var scene_t := 0.0
var mood := 2
var pay := 0
var after_outro := "summary"
var after_memory := "shore"
var touch_long := -1
var haul: Array = []
var enemies: Array = []
const BOSS := preload("res://boss.gd")
var fight
var shots: Array = []
var bubbles: Array = []
var rope: Array = []
var netting := false
var overload := 0.0
var fire_cd := 0.0
var spawn_cd := 3.0
var hurt := 0.0
var msg := ""
var msg_t := 0.0
var touch_move := -1
var touch_from := Vector2.ZERO
var touch_vec := Vector2.ZERO
var mouse_aim := false
var mouse_net := false
# sorting
var sel := 0
var crate := 0
var earned := 0
var result := ""
var story := ""
var story_next := "shore"

func _ready() -> void:
	randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	load_game()
	make_art()
	make_fish_art()
	make_people()
	make_walkers()
	town_art()
	if "--sheet" in OS.get_cmdline_user_args():
		export_sheet()
		return
	load_sheet()
	make_ground()
	make_audio()
	var cl := CanvasLayer.new()
	add_child(cl)
	dark = ColorRect.new()
	dark.size = Vector2(W, H)
	dark.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = """shader_type canvas_item;
uniform vec2 p; uniform vec2 dir; uniform float reach; uniform float depth_dark;
void fragment(){
	vec2 px = floor(UV*vec2(320.0,180.0)/2.0)*2.0+1.0; vec2 d = px-p; float l = length(d);
	float cone = smoothstep(0.78,0.9,dot(d/max(l,0.001),dir))*(1.0-smoothstep(reach*0.7,reach,l));
	float near = 1.0-smoothstep(10.0,26.0,l);
	float lit = max(cone,near);
	lit = floor(lit*4.0+mod(floor(px.x/2.0)+floor(px.y/2.0),2.0)*0.5)/4.0;
	COLOR = vec4(mix(vec3(0.008,0.015,0.04),vec3(1.0,0.82,0.4),lit*0.9), mix(depth_dark,0.1,clamp(lit,0.0,1.0)));
}"""
	var m := ShaderMaterial.new()
	m.shader = sh
	dark.material = m
	cl.add_child(dark)
	var cl2 := CanvasLayer.new()
	cl2.layer = 2
	add_child(cl2)
	hud = Node2D.new()
	hud.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	hud.draw.connect(draw_hud)
	cl2.add_child(hud)
	make_world()
	set_state("menu")
	var args := OS.get_cmdline_user_args()
	if "--test" in args: self_test()
	elif "--shots" in args: screenshots()
	elif "--boss" in args: boss_demo.call_deferred()

# ---------- save ----------
func load_game() -> void:
	save = {"coins":0,"level":0,"progress":0,"tank":0,"fins":0,"net":0,"bag":0,"lamp":0,"dmg":0,"rate":0,"range":0,"gun":0,"guns":[0],"log":[],"music":0.7,"sfx":0.8,"keys":DEF_KEYS.duplicate(),"pad":DEF_PAD.duplicate(),"seen":false,"dives":0,"tut":0,"aqua":[],"sens":1.0,"best":0,"vib":1,"eggs":[],"bread":0,"charm":0,"soup":0,"cake":0,"oil":0,"rested":0,"decor":[],"clock":0.72}
	var d = read_save(SAVE_PATH)
	if d is Dictionary:
		for k in d:
			if save.has(k) and (typeof(d[k]) == typeof(save[k]) or (d[k] is float and save[k] is int)):
				save[k] = d[k]
	for k in ["coins","level","progress","tank","fins","net","bag","lamp","dmg","rate","range","gun","dives","tut","best","vib","bread","charm","soup","cake","oil","rested"]:
		save[k] = int(save[k])
	for k in ["guns","log","keys","pad","aqua","eggs","decor"]:
		save[k] = save[k].map(func(v): return int(v))

func write_save() -> void:
	var a := OS.get_cmdline_user_args()
	if "--test" in a or "--shots" in a or Array(a).any(func(x): return x.begins_with("--boss")): return
	store_save(SAVE_PATH, save)

# the old file is kept as .bak, and the new one only replaces it once fully written
func store_save(path: String, data: Dictionary) -> void:
	var file := FileAccess.open(path + ".tmp", FileAccess.WRITE)
	if not file: return
	file.store_string(JSON.stringify(data))
	var bad := file.get_error() != OK
	file.close()
	if bad: return
	if parsed(path) is Dictionary: DirAccess.copy_absolute(path, path + ".bak")   # never back up a damaged file
	DirAccess.rename_absolute(path + ".tmp", path)

func parsed(path: String) -> Variant:
	if not FileAccess.file_exists(path): return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))

# null when there is no readable save
func read_save(path: String) -> Variant:
	var d = parsed(path)
	return d if d is Dictionary else parsed(path + ".bak")

func has_save(path: String) -> bool: return FileAccess.file_exists(path) or FileAccess.file_exists(path + ".bak")

# ---------- art ----------
func sprite(rows: Array, pal: Dictionary) -> ImageTexture:
	var w: int = rows[0].length() + 2
	var img := Image.create(w, rows.size() + 2, false, Image.FORMAT_RGBA8)
	for y in rows.size():
		for x in rows[y].length():
			if pal.has(rows[y][x]):
				for o in [Vector2i(0,1),Vector2i(2,1),Vector2i(1,0),Vector2i(1,2)]:
					if img.get_pixel(x+o.x, y+o.y).a == 0: img.set_pixel(x+o.x, y+o.y, INK)
	for y in rows.size():
		for x in rows[y].length():
			if pal.has(rows[y][x]): img.set_pixel(x+1, y+1, Color(pal[rows[y][x]]))
	return ImageTexture.create_from_image(img)

func make_art() -> void:
	var p := {"h":"c8862c","H":"f0bc50","L":"8890a4","y":"fff6a8","s":"f0b48a","w":"ffffff","E":"2a6ac8","t":"8c96a8","T":"d4dcea","O":"d8702c","o":"9a4420","b":"2c5a86","f":"30c0b0"}
	var top := [".......hhhhh......","......hHHhhhh.....",".....hhhhhhhLy....",".....hhsssssLY....",".tt..hssswEs......","tTt..hssssss......","tTtt..oooss.......","tTtOOOOOOOss......","tttOoOOOoossss....",".bbOOOOOOo........"]
	tex.diver0 = sprite(top + ["..bbbbbboo........",".fbb...bbb........","ff......bbb.......","f.........ff......"], p)
	tex.diver1 = sprite(top + ["..bbbbbboo........","..bbb.bbb.........",".fbb...bb.........","fff....fff........"], p)
	tex.piranha = sprite(["...rrr....","..rrrrr..r","rrwrrrrrrr","rrrrrrrrr.","wrwrrrr.rr","..yyyy...."], {"r":"c8484c","w":"ffffff","y":"e8a050"})
	tex.eel = sprite(["..gg..............","ggygggg.......ggg.","gwwggggggg..ggggg.",".....ggggggggg....","........ggggg....."], {"g":"6a9a3a","y":"ffe040","w":"ffffff"})
	tex.angler = sprite(["..yy..........","..y...........","...b..bbbbb...","....bbbbbbbb.b","..bbybbbbbbbbb","..bbbbbbbbbbbb","..wwwbbbbbbb..","..bbbbbbbbb.bb","...wwwbbbb....","....bbbbb....."], {"b":"5a3a70","y":"c8ffb0","w":"eee8d8"})
	tex.shark = sprite(["..............gg..........",".............ggg..........","......gggggggggggg......gg","...gggggggggggggggggg..gg.",".gggKgggggggggggggggggggg.","gggggggg.g.gggggggggggg...",".wwwwwwwwwwwwwwwwwwgg.ggg.","..wwwwwwwwwwwwwwww.....gg.","........gggg.............."], {"g":"647a94","w":"d8e0ec","K":"101018"})
	# crusted lumps: what is inside stays hidden
	var lumps := [["..11111...",".1222231..","122233311.","1222313111","1111111111",".11133111."],["....111...","..1122311.",".12223331.","1221111111","111111111.",".11..111.."],[".111..11..","1223111231","1223111111","1111133111",".11111111.","...1111..."]]
	for i in 3:
		tex["lump%d" % i] = sprite(lumps[i], {"1":["565048","44524e","5e463a"][i],"2":["736a5c","5c6e66","7c5e4a"][i],"3":"4f8c46"})
	var shapes := [["..1111..",".122221.","..1111..",".111111.",".121111.",".111111.","..1111.."],["..111...","..121...","..111...","..111...","..11111.",".1111111",".1111111"],[".11111..","12211111","12111111","11111111","11111111",".111111."],["1.......","111.....",".121....","..111...","...111..","....1111",".....111"],["...11...","..1221..","..1211..",".111111.",".111111.","11111111","...11..."],["........","..1111..",".122111.",".121111.",".111111.","..1111..","........"],["...11...","..1111..","...11...","...11...","1..11..1","11.11.11",".111111."],["..1221..",".1....1.","1......1","1......1","1......1",".1....1.","..1111.."],["11111111","12222221","11111111","1111111.","111..111","11111111",".1....1."],["..111...","..121...","...1....",".11111..","1.111.1.","..111...",".11111.."]]
	for i in KINDS.size():
		var c := Color(KINDS[i][7])
		tex["k%d" % i] = sprite(shapes[KINDS[i][6]], {"1":c.to_html(false),"2":c.lightened(0.5).to_html(false)})

func make_fish_art() -> void:
	for i in FISH.size():
		var c := Color(FISH[i][4])
		tex["f%d" % i] = sprite(["....11....","1..1111...","11122221..","111222w2k.","11122221..","1..1111..."], {"1":c.to_html(false),"2":c.lightened(0.45).to_html(false),"w":"ffffff","k":"101018"})

func make_people() -> void:
	var rows := ["....hhhh....","...hhhhhh...","...hssssh...","...ssEsEs...","...ssssss...","....smms....","..cccccccc..",".cccccccccc.",".s.cccccc.s.",".s.cccccc.s.","...cccccc...","...pp..pp...","...pp..pp...","..bbb..bbb.."]
	for i in CLOTHES.size():
		tex["man%d" % i] = sprite(rows, {"h":["5a3a22","c8c0b0","2a2030","b8702a"][i%4],"s":"f0b48a","E":"20202a","m":"a85050","c":CLOTHES[i],"p":"3a4460","b":"4a2a1a"})
	for i in 5:
		walkers.append({"p":Vector2(140 + i*55, [139,139,295][i%3]), "v":Vector2.ZERO, "c":(i+1)%6, "line":i, "d":"down", "wait":randf()*2})

# chibi townsfolk, 16x22: outlined, two-tone shading, messy hair, coats
func make_walkers() -> void:
	var down := ["......h.h.......","....hhHHhhh.....","...hHHHHHHhh....","..hhHHhhhhhhh...","..hhhhhhhhhhh...","..hhshsshshhh...","..hsssssssssh...","..hsEwsssEwsh...","...sEEsssEEs....","...ssssmmsss....",".....aCCCa......","...cCaCCCaCc....","..cCCcaCacCCc...","..cCccCyCccCc...","..sCccCCCccCs...","..ssccCyCccss...","....cccccccc....","....pPP..PPp...."]
	var up := ["......h.h.......","....hhHHhhh.....","...hHHHHHHhh....","..hhHHHHhhhhh...","..hhHHhhhhhhh...","..hhhhhhhhhhh...","..hhhhhhhhhhh...","..hhhhhhhhhhh...","...hhhhhhhhh....","....hhhhhhh.....",".....aaaaa......","...cCCCCCCCc....","..cCCCCcCCCCc...","..cCcCCcCCcCc...","..sCcCCcCCcCs...","..sscCCcCCcss...","....cccccccc....","....pPP..PPp...."]
	var side := [".......h.h......",".....hhHHhh.....","....hHHHHHHh....","...hhHHhhhhhh...","...hhhhhhhhhh...","...hhhhhhshsh...","...hhhhssssss...","...hhhsssEws....","....hhsssEEs....","......ssssm.....","......aCCa......",".....cCCCCc.....",".....cCccCCc....",".....cCscCCc....",".....cCscCCc....",".....ccsccc.....",".....cccccc.....","......pPPp......"]
	var feet := [["....pp....pp....","....bb....bb....","...bbb....bbb..."],["....pp....pp....","....bb....bbb...","...bbb.........."]]
	var sidefeet := [["......pppp......","......bbbb......","......bbbbb....."],[".....pp..pp.....",".....bb..bb.....","....bbb..bbb...."]]
	var hair := ["6a3a20","c8c8d8","2a2438","d8a038","a83828","584078"]
	var coat := ["a83848","3a7a50","6a4a9a","c89030","35689a","8a5030"]
	for i in CLOTHES.size() + 1:
		var diver := i == CLOTHES.size()
		var h := Color("d8882a" if diver else hair[i % 6])
		var c := Color("d86828" if diver else coat[i % 6])
		var p := Color("2c5a86" if diver else "34384e")
		var pal := {"h":h.darkened(0.3).to_html(false),"H":h.to_html(false),"s":"f4bc94","m":"b86058","E":"223a6a","w":"ffffff","C":c.to_html(false),"c":c.darkened(0.3).to_html(false),"a":"e8e0d0" if not diver else "c8d0e0","y":"f0c848","P":p.to_html(false),"p":p.darkened(0.3).to_html(false),"b":"30c0b0" if diver else "4a2a1c","t":"c8d0e0"}
		for d in ["down","up","side"]:
			for f in 4:
				var rows: Array = {"down":down,"up":up,"side":side}[d].duplicate()
				rows.append_array((sidefeet if d == "side" else feet)[f if f < 2 else 0])
				if diver and d == "up":
					for y in range(11, 16): rows[y] = rows[y].substr(0, 5) + "tttt" + rows[y].substr(9)
				if diver and d == "side":
					for y in range(11, 16): rows[y] = rows[y].substr(0, 3) + "tt" + rows[y].substr(5)
				if f >= 2:    # breathing: drop the upper body onto the legs
					rows.remove_at(rows.size() - 4)
					rows.insert(0, "................")
				var frame_pal: Dictionary = pal.duplicate()
				if f == 3:
					frame_pal["E"] = pal["s"]
					frame_pal["w"] = pal["h"]
				tex["w%d%s%d" % [i, d, f]] = sprite(rows, frame_pal)

# a scalloped tile roof filling a trapezoid
func tiles(img: Image, top: int, bottom: int, l0: int, r0: int, l1: int, r1: int, c: Color) -> void:
	for y in range(top, bottom):
		var f := float(y - top) / maxi(1, bottom - top - 1)
		var a := int(lerpf(l0, l1, f))
		var b := int(lerpf(r0, r1, f))
		var row := (y - top) / 4
		for x in range(a, b):
			var k := (x + (row % 2) * 3) % 6
			var col := c
			if (y - top) % 4 == 3: col = c.darkened(0.45) if k in [0, 5] else c.darkened(0.25)
			elif (y - top) % 4 == 0: col = c.lightened(0.18)
			elif k == 0: col = c.darkened(0.3)
			elif (row * 7 + (x + (row % 2) * 3) / 6) % 5 == 0: col = c.darkened(0.12)
			img.set_pixel(x, y, col)
		img.set_pixel(a, y, INK)
		img.set_pixel(b - 1, y, INK)

func lattice(img: Image, x: int, y: int, w: int, h: int) -> void:
	block(img, Rect2i(x, y, w, h), Color("f0c060"))
	img.fill_rect(Rect2i(x, y, w, h / 2), Color("7ab0d8"))
	img.fill_rect(Rect2i(x + w / 2, y, 1, h), Color("4a2a18"))
	img.fill_rect(Rect2i(x, y + h / 2, w, 1), Color("4a2a18"))
	img.fill_rect(Rect2i(x + 1, y + 1, 2, 2), Color.WHITE)

# timber-framed house; kind picks the shop sign, awning and details
func timber_house(roof: Color, wall: Color, kind: int) -> ImageTexture:
	var img := Image.create(88, 80, false, Image.FORMAT_RGBA8)
	var wood := Color("5a3420")
	# chimney
	block(img, Rect2i(60, 4, 9, 18), Color("8a7068"))
	for y in range(8, 22, 4): img.fill_rect(Rect2i(60, y, 9, 1), Color("5e4a48"))
	block(img, Rect2i(58, 2, 13, 3), Color("6a5450"))
	# walls: plaster upper floor on a stone ground floor
	block(img, Rect2i(5, 36, 67, 43), wall)
	block(img, Rect2i(72, 38, 10, 38), wall.darkened(0.3))
	for x in [5, 26, 49, 70]: img.fill_rect(Rect2i(x, 36, 3, 16), wood)
	img.fill_rect(Rect2i(5, 44, 67, 1), wall.darkened(0.12))
	for i in 14:
		img.fill_rect(Rect2i(9 + i, 37 + i, 2, 1), wood)
		img.fill_rect(Rect2i(66 - i, 37 + i, 2, 1), wood)
	block(img, Rect2i(5, 50, 67, 2), wood)
	for y in range(67, 79, 4):
		for x in range(5, 72, 9):
			var w := mini(8, 72 - x - ((y / 4) % 2) * 3)
			if w > 1: img.fill_rect(Rect2i(x + ((y / 4) % 2) * 3, y, w, 3), Color("a8988a") if (x + y) % 3 else Color("948478"))
	# main roof and side gable
	tiles(img, 14, 38, 14, 66, 1, 76, roof)
	img.fill_rect(Rect2i(14, 12, 52, 3), roof.darkened(0.45))
	img.fill_rect(Rect2i(14, 12, 52, 1), INK)
	tiles(img, 20, 42, 68, 72, 70, 85, roof.darkened(0.3))
	img.fill_rect(Rect2i(1, 38, 76, 2), INK)
	img.fill_rect(Rect2i(6, 40, 65, 2), wall.darkened(0.3))
	# dormer window
	tiles(img, 11, 22, 31, 33, 24, 40, roof.darkened(0.12))
	block(img, Rect2i(26, 22, 12, 11), wall)
	lattice(img, 28, 23, 8, 8)
	# upper windows
	for x in [13, 53]:
		lattice(img, x, 43, 9, 6)
	# ground floor windows with shutters and flower boxes
	for x in [12, 53]:
		lattice(img, x, 54, 11, 11)
		img.fill_rect(Rect2i(x - 3, 54, 2, 11), Color("35689a") if kind % 2 else Color("3a7a50"))
		img.fill_rect(Rect2i(x + 12, 54, 2, 11), Color("35689a") if kind % 2 else Color("3a7a50"))
		block(img, Rect2i(x - 1, 66, 13, 3), Color("7a4a28"))
		for k in 6: img.fill_rect(Rect2i(x + k * 2, 65, 2, 2), [Color("e85860"), Color("50a048"), Color("f0d858")][k % 3])
	# arched door
	block(img, Rect2i(31, 58, 14, 21), Color("7a4424"))
	block(img, Rect2i(33, 55, 10, 3), Color("7a4424"))
	for x in [34, 38, 41]: img.fill_rect(Rect2i(x, 57, 1, 22), Color("5a3018"))
	img.fill_rect(Rect2i(41, 68, 2, 2), Color("f8d858"))
	img.fill_rect(Rect2i(29, 77, 18, 2), Color("c8b8a8"))
	if kind in [0, 1, 2, 6, 9]:       # striped awning over shop doors
		for x in range(27, 49):
			var col := Color("e8e0d0") if (x / 4) % 2 else roof.lightened(0.1)
			img.fill_rect(Rect2i(x, 50, 1, 5 + (1 if x % 4 in [1, 2] else 0)), col)
		img.fill_rect(Rect2i(27, 49, 22, 1), INK)
	if kind < 12 and not kind in [8, 10, 11]:  # hanging sign
		img.fill_rect(Rect2i(72, 48, 13, 1), INK)
		block(img, Rect2i(75, 51, 10, 9), Color("c89050"))
		var icon: Color = [Color("8890a4"), Color("f0e0b0"), Color("606878"), Color("40b0e0"), Color("a83848"), Color.WHITE, Color("e8a850"), Color("9a60c8"), Color.WHITE, Color("d86848"), Color.WHITE, Color.WHITE][kind]
		img.fill_rect(Rect2i(78, 53, 4, 5), icon)
		img.fill_rect(Rect2i(77, 54, 6, 3), icon)
	for i in 30:    # ivy up the corner
		var p := Vector2i(5 + randi() % 6, 56 + randi() % 22)
		img.fill_rect(Rect2i(p.x, p.y, 2, 2), Color("2c6838") if i % 3 else Color("50904a"))
	return ImageTexture.create_from_image(img)

func shut(from: String, windows: Array) -> void:
	var img: Image = tex[from].get_image()
	for w in windows:
		img.fill_rect(w, Color("5a3a24"))
		for y in range(w.position.y + 2, w.end.y, 3): img.fill_rect(Rect2i(w.position.x, y, w.size.x, 1), Color("3a2416"))
		img.fill_rect(Rect2i(w.position.x + w.size.x / 2, w.position.y, 1, w.size.y), Color("e8a848"))
	tex[from + "_n"] = ImageTexture.create_from_image(img)

func town_art() -> void:
	var img: Image
	var walls := ["e8d8b0","e0c8a0","d8d0c0","e8d0a8","d8c8b8"]
	for i in ROOFS.size():
		if ROOFS[i] == "" or SPOTS[i][2] == 7: continue
		tex["house%d" % i] = timber_house(Color(ROOFS[i]), Color(walls[i % walls.size()]), mini(i, 11))
		shut("house%d" % i, [Rect2i(28,23,8,8), Rect2i(13,43,9,6), Rect2i(53,43,9,6), Rect2i(12,54,11,11), Rect2i(53,54,11,11)])
	# our cabin: dark logs, green roof, round window and lantern
	img = Image.create(88, 80, false, Image.FORMAT_RGBA8)
	block(img, Rect2i(58, 4, 10, 30), Color("8a7068"))
	block(img, Rect2i(56, 2, 14, 4), Color("5e4a48"))
	block(img, Rect2i(10, 44, 68, 35), Color("8a5a34"))
	for y in range(48, 79, 6):
		img.fill_rect(Rect2i(10, y, 68, 2), Color("5a3420"))
		for x in [8, 77]: block(img, Rect2i(x, y - 3, 3, 4), Color("a87848"))
	tiles(img, 8, 46, 42, 46, 3, 85, Color("2f7068"))
	img.fill_rect(Rect2i(3, 46, 82, 2), INK)
	block(img, Rect2i(38, 24, 12, 12), Color("f0c060"))
	img.fill_rect(Rect2i(43, 24, 2, 12), Color("4a2a18"))
	img.fill_rect(Rect2i(38, 29, 12, 2), Color("4a2a18"))
	block(img, Rect2i(37, 57, 14, 22), Color("35689a"))
	for x in [41, 46]: img.fill_rect(Rect2i(x, 57, 1, 22), Color("24486c"))
	img.fill_rect(Rect2i(47, 68, 2, 2), Color("f8d858"))
	for x in [18, 58]:
		lattice(img, x, 54, 12, 11)
		block(img, Rect2i(x - 1, 66, 14, 3), Color("7a4a28"))
		for k in 6: img.fill_rect(Rect2i(x + k * 2, 65, 2, 2), [Color("e85860"), Color("50a048"), Color("f0d858")][k % 3])
	block(img, Rect2i(52, 52, 4, 8), Color("f8c830"))
	tex.cabin = ImageTexture.create_from_image(img)
	shut("cabin", [Rect2i(38,24,12,12), Rect2i(18,54,12,11), Rect2i(58,54,12,11)])

	img = Image.create(16, 40, false, Image.FORMAT_RGBA8)       # lamp post
	block(img, Rect2i(5, 36, 5, 3), Color("4a5878"))
	block(img, Rect2i(7, 8, 2, 28), Color("5a6888"))
	block(img, Rect2i(8, 5, 6, 2), Color("5a6888"))
	block(img, Rect2i(10, 9, 5, 2), Color("34405a"))
	block(img, Rect2i(10, 11, 5, 7), Color("a8e0ff"))
	img.fill_rect(Rect2i(11, 12, 2, 3), Color.WHITE)
	block(img, Rect2i(11, 18, 3, 2), Color("34405a"))
	tex.lamp = ImageTexture.create_from_image(img)
	img = Image.create(24, 20, false, Image.FORMAT_RGBA8)       # barrel and crate
	block(img, Rect2i(2, 4, 9, 14), Color("8a5a30"))
	for y in [6, 14]: img.fill_rect(Rect2i(2, y, 9, 2), Color("4a4858"))
	img.fill_rect(Rect2i(4, 8, 1, 6), Color("b07840"))
	block(img, Rect2i(13, 8, 10, 10), Color("b8854a"))
	for k in 10: img.fill_rect(Rect2i(13 + k, 8 + k, 1, 1), Color("6b4424"))
	img.fill_rect(Rect2i(13, 8, 10, 1), Color("d8a868"))
	tex.barrel = ImageTexture.create_from_image(img)

	tex.bush = sprite(["....gGGg....","..gGGLLGGg..",".gGLLGGGGGg.","gGGGGGGLLGGg","gGLGGrGGGGGg","gGGGGGGGGrGg",".gGGrGGGGGg.","..gggggggg.."], {"g":"1e4c34","G":"2e7848","L":"5cac58","r":"e85860"})
	tex.tree = sprite(["......gggg......","....ggGGGGgg....","...gGGLLGGGGg...","..gGLLGGGGGGGg..",".gGGGGGGGLLGGGg.",".gGGLGGGGGGGGGg.","gGGGGGGGGGGGLGGg","gGGGGLGGGGGGGGGg",".gGGGGGGGGGGGGg.","..ggGGGGGGGGgg..","....gggggggg....",".......bb.......","......bbbb......"], {"g":"183c34","G":"24604a","L":"449060","b":"5a3420"})
	tex.duck = sprite(["...yy...","..yyKyoo","..yyyy..","yyyyyyy.","yyYYyyy.",".yyyyy.."], {"y":"ffd828","Y":"e0a010","o":"f07820","K":"101018"})
	# diver holding the depth record board
	img = Image.create(30, 40, false, Image.FORMAT_RGBA8)
	var man: Image = tex["w%ddown0" % CLOTHES.size()].get_image()
	man.convert(Image.FORMAT_RGBA8)
	img.blend_rect(man, Rect2i(0, 0, man.get_width(), man.get_height()), Vector2i(6, 14))
	block(img, Rect2i(1, 1, 27, 11), Color("c89050"))
	img.fill_rect(Rect2i(3, 3, 23, 2), Color("e8b870"))
	block(img, Rect2i(6, 12, 2, 14), Color("f4bc94"))
	block(img, Rect2i(22, 12, 2, 14), Color("f4bc94"))
	tex.board = ImageTexture.create_from_image(img)

# cobbled ground, painted once
func make_ground() -> void:
	var img := Image.create(TOWN_W, 330, false, Image.FORMAT_RGBA8)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var stone := func(r: Rect2i, c: Color) -> void:
		var q := r.intersection(Rect2i(0, 0, TOWN_W, 330))
		if q.size.x < 3 or q.size.y < 3: return
		img.fill_rect(Rect2i(q.position.x + 1, q.position.y, q.size.x - 2, q.size.y), c)
		img.fill_rect(Rect2i(q.position.x, q.position.y + 1, q.size.x, q.size.y - 2), c)
		img.fill_rect(Rect2i(q.position.x + 1, q.position.y, q.size.x - 3, 1), c.lightened(0.18))
		img.fill_rect(Rect2i(q.position.x + 1, q.end.y - 1, q.size.x - 2, 1), c.darkened(0.2))
	img.fill(Color("4e5060"))
	for y in range(0, 330, 6):
		var x := -rng.randi_range(0, 5)
		while x < TOWN_W:
			var w := rng.randi_range(5, 9)
			stone.call(Rect2i(x, y, w, 5), [Color("8a8a90"), Color("7c808a"), Color("968e88"), Color("74747e")][rng.randi() % 4])
			x += w + 1
	# grass plots with stone kerbs
	for plot in [Rect2i(12,184,66,66), Rect2i(122,182,98,66), Rect2i(262,182,96,64), Rect2i(422,184,86,66), Rect2i(590,184,90,66), Rect2i(756,184,50,66), Rect2i(878,184,50,66), Rect2i(130,30,70,62), Rect2i(290,30,70,62), Rect2i(450,30,70,62), Rect2i(610,30,70,62)]:
		img.fill_rect(plot.grow(3), Color("b8aca0"))
		for x in range(plot.position.x - 3, plot.end.x + 3, 8): img.fill_rect(Rect2i(x, plot.position.y - 3, 1, plot.size.y + 6).intersection(plot.grow(3)), Color("7c7068"))
		img.fill_rect(plot, Color("4c8c48"))
		for i in plot.get_area() / 22:
			var p := Vector2i(rng.randi_range(plot.position.x, plot.end.x - 3), rng.randi_range(plot.position.y, plot.end.y - 3))
			img.fill_rect(Rect2i(p.x, p.y, 1, 3), Color("356c3c") if i % 3 else Color("74b058"))
			img.fill_rect(Rect2i(p.x + 2, p.y + 1, 1, 2), Color("64a050"))
			if i % 17 == 0: img.fill_rect(Rect2i(p.x, p.y, 2, 2), [Color("e85860"), Color("f0d858"), Color("e8e8f8")][i % 3])
	# warm flagstone streets
	var paths := [Rect2i(64,128,1420,22), Rect2i(228,128,24,202), Rect2i(80,284,1404,22), Rect2i(165,26,20,102), Rect2i(325,26,20,102), Rect2i(485,26,20,102), Rect2i(645,26,20,102), Rect2i(1145,26,20,102), Rect2i(1440,26,20,278), Rect2i(325,150,20,134), Rect2i(460,150,20,134), Rect2i(645,150,20,134), Rect2i(1145,150,20,134)]
	for p in paths: img.fill_rect(p.grow(3), Color("5c4c44"))
	for p in paths: img.fill_rect(p, Color("8a7460"))
	for p in paths:
		for y in range(p.position.y, p.end.y, 7):
			var x: int = p.position.x
			while x < p.end.x:
				var w := rng.randi_range(8, 13)
				stone.call(Rect2i(x, y, mini(w, p.end.x - x), mini(6, p.end.y - y)), [Color("c8a880"), Color("b89870"), Color("d4b890"), Color("ac9070")][rng.randi() % 4])
				x += w + 1
	# round plazas where streets meet
	for j in [Vector2(240,139), Vector2(240,295)]:
		for y in range(-24, 25):
			for x in range(-24, 25):
				var d := Vector2(x, y).length()
				if d <= 23: img.set_pixel(int(j.x) + x, int(j.y) + y, Color("5c4c44") if d > 21 or (d > 13 and d < 14.5) or d < 3 or (d > 14.5 and int(atan2(y, x) * 8 / PI + 16) % 2 == 0 and int(d) % 4 == 0) else (Color("d4b890") if d > 13 else Color("b89870")))
	# a fenced courtyard with flower beds before every house
	for spot in SPOTS:
		if spot[2] == -1: continue
		var d := Vector2i(spot[0])
		img.fill_rect(Rect2i(d.x - 34, d.y + 1, 68, 26), Color("b09c80"))
		for x in range(-34, 34, 8):
			for y in range(1, 27, 7): img.fill_rect(Rect2i(d.x + x + (y % 2) * 3, d.y + y, 6, 5), Color("c8b494") if (x + y) % 3 else Color("bca888"))
		for side in [-34, 14]:
			img.fill_rect(Rect2i(d.x + side, d.y + 16, 20, 9), Color("5c3c24"))
			for k in 8: img.fill_rect(Rect2i(d.x + side + 2 + (k % 4) * 5, d.y + 17 + (k / 4) * 4, 2, 2), [Color("e85860"), Color("f0d858"), Color("50a048"), Color("e8e8f8")][k % 4])
			for x in range(side, side + 21, 5): img.fill_rect(Rect2i(d.x + x, d.y + 23, 2, 6), Color("7a4a28"))
			img.fill_rect(Rect2i(d.x + side, d.y + 25, 21, 1), Color("a87848"))
	tex.ground = ImageTexture.create_from_image(img)

func export_sheet() -> void:
	var sheet := Image.create(512, 1536, false, Image.FORMAT_RGBA8)
	var map := {}
	var at := Vector2i(1, 1)
	var row := 0
	for name in tex:
		var img: Image = tex[name].get_image()
		img.convert(Image.FORMAT_RGBA8)
		if at.x + img.get_width() > 511:
			at = Vector2i(1, at.y + row + 1)
			row = 0
		sheet.blit_rect(img, Rect2i(0, 0, img.get_width(), img.get_height()), at)
		map[name] = [at.x, at.y, img.get_width(), img.get_height()]
		at.x += img.get_width() + 1
		row = maxi(row, img.get_height())
	DirAccess.make_dir_absolute("res://assets")
	sheet.save_png("res://assets/sprites.png")
	FileAccess.open("res://assets/sprites.json", FileAccess.WRITE).store_string(JSON.stringify(map))
	get_tree().quit()

# edit assets/sprites.png to reskin the game; the code art only fills gaps
func load_sheet() -> void:
	if not ResourceLoader.exists("res://assets/sprites.png") or not FileAccess.file_exists("res://assets/sprites.json"): return
	var sheet: Texture2D = load("res://assets/sprites.png")
	var map = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sprites.json"))
	for name in map:
		var a := AtlasTexture.new()
		a.atlas = sheet
		a.region = Rect2(map[name][0], map[name][1], map[name][2], map[name][3])
		tex[name] = a

func block(img: Image, r: Rect2i, c: Color) -> void:
	img.fill_rect(r.grow(1), INK)
	img.fill_rect(r, c)

func bricks(img: Image, r: Rect2i, c: Color) -> void:
	block(img, r, c)
	for j in range(0, r.size.y, 4):
		img.fill_rect(Rect2i(r.position.x, r.position.y+j+3, r.size.x, 1).intersection(r), c.darkened(0.35))
		for i in range((j / 4 % 2) * 4, r.size.x, 8):
			img.fill_rect(Rect2i(r.position.x+i, r.position.y+j, 1, 3).intersection(r), c.darkened(0.35))
			if randf() < 0.3: img.fill_rect(Rect2i(r.position.x+i+1, r.position.y+j, 6, 1).intersection(r), c.lightened(0.22))

func house(img: Image, x: int, ground: int) -> void:
	var walls: Color = [Color("94504a"),Color("69728a"),Color("8a7048"),Color("5c7a70"),Color("8a6a8a")].pick_random()
	var roof: Color = [Color("3c6480"),Color("8c3a4c"),Color("4f7a42"),Color("7a5a3a")].pick_random()
	var w := randi_range(5, 7) * 8
	var h := randi_range(4, 6) * 8
	var tower := randf() < 0.18
	if tower:
		w = 32
		h = 88
	var y := ground - h
	bricks(img, Rect2i(x, y, w, h), walls)
	var rh := 18
	for j in rh:
		var inset := int((rh-1-j) * (w/2.0-2) / rh)
		var line := Rect2i(x+inset-3, y-rh+j, w-2*inset+6, 1)
		img.fill_rect(line.grow_individual(1,0,1,0), INK)
		img.fill_rect(line, roof.darkened(0.25) if j % 3 == 2 else roof)
	img.fill_rect(Rect2i(x-4, y, w+8, 1), INK)
	for wy in range(y+8, ground-22, 22):
		for wx in ([x+11] if tower else [x+6, x+w-16]):
			block(img, Rect2i(wx, wy, 10, 11), Color("5a3520"))
			img.fill_rect(Rect2i(wx+1, wy+1, 8, 9), Color("ffd45a") if randf() < 0.12 else Color("0c1a2a"))
			img.fill_rect(Rect2i(wx+4, wy+1, 2, 9), Color("5a3520"))
			img.fill_rect(Rect2i(wx+1, wy+5, 8, 1), Color("5a3520"))
			img.fill_rect(Rect2i(wx-1, wy+12, 12, 2), Color("c9a06a"))
	if tower:
		block(img, Rect2i(x+8, y+40, 16, 16), Color("e8dcb0"))
		img.fill_rect(Rect2i(x+15, y+43, 2, 7), INK)
		img.fill_rect(Rect2i(x+15, y+48, 6, 2), INK)
	var dx := x + w/2 - 5
	block(img, Rect2i(dx, ground-17, 11, 17), Color("6b3f22"))
	img.fill_rect(Rect2i(dx+2, ground-15, 7, 15), Color("8f5a30"))
	img.fill_rect(Rect2i(dx+7, ground-7, 2, 2), Color("e8c060"))

func rumble(weak: float, strong: float, secs: float) -> void:
	if save.vib == 0 or "--test" in OS.get_cmdline_user_args(): return
	for j in Input.get_connected_joypads(): Input.start_joy_vibration(j, weak, strong, secs)
	if last_input == "touch": Input.vibrate_handheld(int(secs * 500))

func burst(p: Vector2, c: Color, n := 10) -> void:
	for i in n: sparks.append({"p":p, "v":Vector2.from_angle(randf()*TAU) * randf_range(20, 70), "c":c, "life":randf_range(0.3, 0.7)})

func pop(p: Vector2, words: String, c := Color("ffe060")) -> void:
	pops.append({"p":p, "s":words, "c":c, "life":1.2})

func fx_step(dt: float) -> void:
	shake = maxf(0.0, shake - dt * 12)
	position = Vector2(randf_range(-shake, shake), randf_range(-shake, shake)).round() if state == "dive" else Vector2.ZERO
	for p in sparks:
		p.p += p.v * dt
		p.life -= dt
	for p in pops:
		p.p.y -= 16 * dt
		p.life -= dt
	sparks = sparks.filter(func(p): return p.life > 0)
	pops = pops.filter(func(p): return p.life > 0)

# a landmark every 100 m or so
func make_sight(img: Image, top: int, n: int) -> void:
	var k := n % SIGHTS.size()
	var x := randi_range(60, WW - 220)
	var y := 300
	var c := Color(SIGHTS[k][1])
	if k == 0:
		block(img, Rect2i(x, y - 90, 150, 10), c)
		for i in 5:
			block(img, Rect2i(x + 6 + i*32, y - 80, 10, 80 if i != 3 else 45), c.darkened(0.2))
		block(img, Rect2i(x - 6, y, 162, 8), c.darkened(0.35))
	elif k == 1:
		block(img, Rect2i(x, y - 40, 150, 6), c)
		for i in 9:
			block(img, Rect2i(x + 12 + i*15, y - 68 + absi(i-4)*4, 4, 55 - absi(i-4)*6), c.darkened(0.1))
		block(img, Rect2i(x + 150, y - 58, 36, 30), c)
		block(img, Rect2i(x + 164, y - 50, 8, 8), INK)
	elif k == 2:
		for i in 14:
			var h := randi_range(20, 70)
			var cx := x + i*12
			for j in h: block(img, Rect2i(cx + j/8, y - j, maxi(2, 10 - j*10/h), 1), c.darkened(float(j % 9) / 30.0))
	else:
		block(img, Rect2i(x + 30, y - 100, 70, 74), c)
		block(img, Rect2i(x + 30, y - 116, 10, 18), Color("e8c040"))
		block(img, Rect2i(x + 60, y - 122, 10, 24), Color("e8c040"))
		block(img, Rect2i(x + 90, y - 116, 10, 18), Color("e8c040"))
		block(img, Rect2i(x + 42, y - 80, 14, 10), INK)
		block(img, Rect2i(x + 74, y - 80, 14, 10), INK)
		block(img, Rect2i(x + 50, y - 46, 30, 6), INK)
		block(img, Rect2i(x + 10, y - 26, 110, 26), c.darkened(0.25))
	sights.append({"p":Vector2(x + 75, top + y - 50), "c":c, "name":SIGHTS[k][0]})
	for i in 6:
		var at := Vector2(x + randf_range(0, 150), top + y - randf_range(4, 80))
		items.append({"p":at, "k":roll_kind(clampf(at.y / depth + 0.25, 0, 1)), "s":randi()%3, "memory":false})

func make_world() -> void:
	depth = 620.0 + mini(save.level, 8) * 110   # where the richest finds start, not a floor
	items.clear()
	fish.clear()
	pockets.clear()
	chunks.clear()
	sights.clear()
	sparks.clear()
	pops.clear()
	seen_sights.clear()
	make_chunk()
	make_chunk()
	# one memory per district
	items.append({"p":Vector2(randf_range(40, WW-40), depth), "memory":true, "k":-1, "s":0})
	# the customer's fish: calm schools, not too deep
	for k in wanted:
		var at := Vector2(WW/2.0 + randf_range(-130, 130), 130 + FISH[k][3] * 400 + randf_range(0, 80))
		for i in wanted[k] + 3:
			add_fish(k, at + Vector2(randf_range(-22, 22), randf_range(-14, 14)))
	if save.tut < 0:
		if event == 1 or randf() < 0.04: add_fish(7, Vector2(randf_range(40, WW-40), randf_range(depth*0.3, depth)))
		if event == 4:
			var at := Vector2(randf_range(100, WW-100), depth*0.6)
			for i in 4: items.append({"p":at + Vector2(i*14-21, 0), "k":[8,11,12,15,16].pick_random(), "s":randi()%3, "memory":false})

func make_chunk() -> void:
	var top := chunks.size() * CHUNK
	var img := Image.create(WW, CHUNK, false, Image.FORMAT_RGBA8)
	var hue := fmod(0.56 + save.level * 0.085, 1.0)
	for y in CHUNK:
		var f := (top + y) / depth
		img.fill_rect(Rect2i(0, y, WW, 1), Color.from_hsv(hue, 0.7, clampf(0.72 - f*0.6, 0.08, 0.72)))
	var sc := Color(0,0.05,0.12,1).lerp(Color.from_hsv(hue,0.6,0.35), 0.5)
	for i in 60:
		var bx := randi_range(0, WW)
		var by := randi_range(60 if top == 0 else 10, CHUNK - 60)
		img.fill_rect(Rect2i(bx, by, 16, randi_range(20, 60)), sc)
		for j in 8: img.fill_rect(Rect2i(bx+7-j, by-8+j, 2+j*2, 1), sc)
	for i in 9:
		var x := randi_range(0, WW - 60)
		var y := randi_range(150 if top == 0 else 115, CHUNK - 12)
		house(img, x, y)
		for j in 26:
			var sz := randi_range(3, 7)
			block(img, Rect2i(x + randi_range(-10, 55), y + randi_range(-2, 7), sz, sz - 1), [Color("4c5266"),Color("7a5236"),Color("5a2c34")].pick_random())
	for i in 16:
		var at := Vector2(randf_range(12, WW - 12), top + randf_range(90 if top == 0 else 0, CHUNK - 8))
		items.append({"p":at, "k":roll_kind(clampf(at.y / depth, 0, 1)), "s":randi()%3, "memory":false})
	# one air pocket per half of each slice
	for half in 2:
		pockets.append(Vector2(randf_range(30, WW - 30), top + half * CHUNK/2 + randf_range(70 if top == 0 and half == 0 else 20, CHUNK/2 - 10)))
	if randf() < 0.4:
		var wx := randi_range(20, WW - 140)
		var wy := randi_range(120, CHUNK - 30)
		for j in 22: block(img, Rect2i(wx + j, wy + j, 112 - j*2, 1), Color("6b3f22") if j % 5 else Color("3d2418"))
		block(img, Rect2i(wx + 50, wy - 34, 4, 34), Color("7a4a2a"))
		img.fill_rect(Rect2i(wx + 54, wy - 32, 22, 14), Color("b8b0a0"))
		for i in 5:
			var at := Vector2(wx + randf_range(10, 100), top + wy - 5)
			items.append({"p":at, "k":roll_kind(clampf(at.y / depth + 0.2, 0, 1)), "s":randi()%3, "memory":false})
	if save.tut < 0:
		for i in (8 if event == 3 else 3): spawn_school(top + randf_range(170 if top == 0 else 0, CHUNK))
	if chunks.size() >= 2 and chunks.size() % 2 == 0: make_sight(img, top, chunks.size() / 2 - 1)
	# a sealed hoard looks like any other crusted lump
	if save.tut < 0 and (chunks.is_empty() or randf() < 0.7 + save.charm):
		var at := Vector2(randf_range(20, WW - 20), top + randf_range(150 if top == 0 else 20, CHUNK - 20))
		items.append({"p":at, "k":roll_kind(clampf(at.y / depth, 0, 1)), "s":randi()%3, "memory":false, "chest":true, "hits":0})
	chunks.append(ImageTexture.create_from_image(img))

func add_fish(k: int, p: Vector2) -> void:
	fish.append({"p":p, "k":k, "v":Vector2(randf_range(-14, 14), 0)})

func spawn_school(y: float) -> void:
	var f := clampf(y / depth, 0, 1)
	var pool := range(7).filter(func(i): return FISH[i][3] <= f)
	var k: int = pool[maxi(0, pool.size() - 1 - randi() % 3)]
	var at := Vector2(randf_range(40, WW-40), y)
	for i in randi_range(1, 4): add_fish(k, at + Vector2(randf_range(-18,18), randf_range(-10,10)))

const PERFECT_LOOP := 110.0   # loop length that counts as small and tight

func lit_by_lamp(p: Vector2) -> bool:
	var d := p - pos
	return d.length() < reach() and face.dot(d.normalized()) > 0.85

func puffed(f: Dictionary) -> bool: return f.k == 3 and f.get("st", 0.0) > 0

# each species reacts to the diver and the lamp in its own way (indexes are FISH rows)
func fish_step(dt: float) -> void:
	for f in fish:
		var shy := 0.4 if wanted.has(f.k) else 1.0   # ordered fish stay calmer, the daily pay depends on them
		var speed := 3.0 if wanted.has(f.k) else 9.0
		if f.k == 5: speed = 16.0   # violet ray glides
		var want := Vector2(signf(f.v.x + 0.01) * speed, sin(t*2 + f.p.x*0.1) * speed * 0.4)
		var away: Vector2 = f.p - pos
		var dist := away.length()
		away = away.normalized()
		f["st"] = maxf(0.0, f.get("st", 0.0) - dt)
		f["cd"] = maxf(0.0, f.get("cd", 0.0) - dt)
		if save.tut < 0:   # the lesson keeps fish calm
			match f.k:
				0: if dist < 45: want += away * 22 * shy   # sprats scatter
				1:   # snapper bolts once, then tires
					if dist < 20 and f.cd <= 0 and not wanted.has(f.k):
						f.st = 0.5
						f.cd = 3.5
						f.v = away * 90
				3:   # puffer inflates and will not fit in the net
					if dist < 30 and f.cd <= 0:
						f.st = 2.0
						f.cd = 6.0
				7: if dist < 60: want += away * 26   # lantern koi flees
			if lit_by_lamp(f.p):
				if f.k in [2, 4]: want -= away * 14   # tang and moonfish like the light
				elif f.k in [5, 6]: want += away * 14   # ray and ghost fish shy from it
		if not (f.k == 1 and f.st > 0): f.v = f.v.lerp(want, minf(1.0, dt*2))
		f.p += f.v * dt
		if f.p.x < 10 or f.p.x > WW-10: f.v.x = -f.v.x
		f.p = Vector2(clampf(f.p.x, 10, WW-10), maxf(f.p.y, 40))

func roll_kind(f: float) -> int:
	if event == 1 and randf() < 0.5:
		var rich := range(KINDS.size()).filter(func(i): return KINDS[i][1] == 0 and KINDS[i][4] <= f + 0.25)
		if rich.size() > 0: return rich.pick_random()
	var pool := []
	for i in KINDS.size():
		var m: float = KINDS[i][4]
		if m <= f + 0.05:
			for n in (3 if f - m < 0.3 else 1): pool.append(i)
	return pool.pick_random()

# ---------- audio ----------
func wav(data: PackedFloat32Array, loop := false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(data.size() * 2)
	for i in data.size(): bytes.encode_s16(i*2, int(clampf(data[i], -1, 1) * 32000))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 16000
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_end = data.size()
	return s

func tone(buf: PackedFloat32Array, at: float, dur: float, f: float, vol: float, kind: int, slide := 0.0) -> void:
	var start := int(at * 16000)
	var n := int(dur * 16000)
	var ph := 0.0
	var v := 0.0
	for i in n:
		if start + i >= buf.size(): return
		ph = fmod(ph + (f + slide * i / n) / 16000.0, 1.0)
		if kind == 0: v = 1.0 if ph < 0.5 else -1.0       # square
		elif kind == 1: v = 1.0 if ph < 0.25 else -1.0    # pulse
		elif kind == 2: v = absf(ph - 0.5) * 4.0 - 1.0    # triangle
		elif i % 3 == 0: v = randf() * 2.0 - 1.0          # noise
		var env := minf(1.0, i / 80.0) * (1.0 - float(i) / n)
		buf[start+i] += v * vol * env

func hz(n: int) -> float:
	return 440.0 * pow(2.0, (n - 69) / 12.0)

func song(bpm: float, chords: Array, mel: Array, drums: bool, lead: int) -> AudioStreamWAV:
	var step := 60.0 / bpm / 2.0
	var buf := PackedFloat32Array()
	buf.resize(int(step * 8 * chords.size() * 16000))
	for b in chords.size():
		var ch: Array = chords[b]
		for i in 8:
			var at := step * (b*8 + i)
			tone(buf, at, step*0.95, hz(ch[0] - 12 + (12 if i % 4 == 2 else 0)), 0.16, 2)
			tone(buf, at, step*0.6, hz(ch[[0,1,2,1][i%4]] + 12), 0.035, 1)
			var n: int = mel[(b*8 + i) % mel.size()]
			if n > 0:
				var len := 1
				while len < 4 and mel[(b*8+i+len) % mel.size()] == -1: len += 1
				tone(buf, at, step*len*0.95, hz(n), 0.11, lead)
				tone(buf, at + step*0.5, step*len*0.8, hz(n), 0.03, lead)
			if drums:
				if i % 4 == 0: tone(buf, at, 0.12, 120, 0.25, 2, -90)
				if i % 4 == 2: tone(buf, at, 0.1, 100, 0.09, 3)
				if i % 2 == 1: tone(buf, at, 0.03, 100, 0.04, 3)
	return wav(buf, true)

func make_audio() -> void:
	var am := [57,60,64]; var fm := [53,57,60]; var cm := [48,52,55]; var gm := [55,59,62]; var dm := [50,53,57]; var em := [52,55,59]
	songs.menu = song(92, [am,fm,cm,gm,am,fm,dm,em], [76,-1,72,74,76,-1,81,-1, 77,-1,76,72,74,-1,-1,0, 76,-1,79,76,72,-1,74,76, 74,-1,71,-1,67,-1,-1,0, 76,-1,72,74,76,-1,81,-1, 84,-1,81,77,79,-1,76,-1, 74,-1,77,-1,81,-1,77,74, 76,-1,-1,71,68,-1,-1,0], false, 0)
	songs.dive = song(112, [dm,dm,am,am,fm,cm,dm,am], [74,0,77,0,81,-1,79,77, 76,-1,74,0,0,0,69,72, 72,-1,76,-1,81,0,79,76, 72,-1,-1,0,0,0,0,0, 77,0,81,0,84,-1,81,77, 79,-1,76,0,72,0,76,79, 81,-1,77,74,77,-1,76,74, 69,-1,-1,-1,0,0,0,0], true, 1)
	songs.shore = song(124, [cm,gm,am,fm,cm,gm,fm,cm], [72,76,79,0,84,-1,79,76, 74,79,83,0,86,-1,83,79, 76,81,84,-1,81,0,76,0, 77,-1,81,77,72,-1,0,0, 72,76,79,0,84,-1,88,-1, 86,-1,83,79,83,-1,0,0, 81,84,81,77,81,-1,79,77, 76,-1,72,-1,72,0,0,0], true, 0)
	for d in [["shoot",0.09,700.0,-500.0,0],["hit",0.07,200.0,-100.0,3],["net",0.25,300.0,600.0,1],["coin",0.18,988.0,330.0,0],["bad",0.3,160.0,-80.0,0],["hurt",0.25,220.0,-160.0,3],["click",0.05,600.0,0.0,1],["snap",0.2,900.0,-800.0,3],["win",0.5,523.0,523.0,1]]:
		var buf := PackedFloat32Array()
		buf.resize(int(d[1] * 16000))
		tone(buf, 0, d[1], d[2], 0.35, d[4], d[3])
		snd[d[0]] = wav(buf)
	music = AudioStreamPlayer.new()
	add_child(music)
	for i in 4:
		var p := AudioStreamPlayer.new()
		add_child(p)
		sfx.append(p)

# ---------- 8-bit talking ----------
var mouth: AudioStreamPlayer
var said := ""
var said_frame := -10
var lines_spoken := 0

# one short blip for every other letter, each voice at its own pitch
func babble(words: String, pitch: float) -> AudioStreamWAV:
	var letters := words.replace(" ", "").left(48)
	var count := maxi(1, letters.length() / 2)
	var buf := PackedFloat32Array()
	buf.resize(int(count * 0.065 * 16000) + 800)
	for i in count:
		var code := letters.unicode_at(mini(i * 2, letters.length() - 1)) if letters != "" else 65
		tone(buf, i * 0.065, 0.045, pitch * (1.0 + (code % 6) * 0.07), 0.16, 1)
	return wav(buf)

# call every frame a line is on screen; it speaks once, when the line appears
func voice(words: String, pitch: float) -> void:
	var now := Engine.get_process_frames()
	var fresh := words != said or now - said_frame > 3
	said = words
	said_frame = now
	if not fresh or words == "": return
	lines_spoken += 1
	if mouth == null:
		mouth = AudioStreamPlayer.new()
		add_child(mouth)
	mouth.stream = babble(words, pitch)
	mouth.volume_db = linear_to_db(maxf(save.sfx, 0.0001))
	mouth.play()

func play(name: String) -> void:
	for p in sfx:
		if not p.playing:
			p.stream = snd[name]
			p.volume_db = linear_to_db(maxf(save.sfx, 0.0001))
			p.play()
			return

func set_music() -> void:
	var want: String = {"dive":"dive","boss":"dive","pause":"dive","sort":"shore","shop":"shore","summary":"shore","shore":"shore","intro":"shore","outro":"shore","log":"shore","aqua":"shore","inside":"shore","treats":"shore","decor":"shore"}.get(state, "menu")
	music.volume_db = linear_to_db(maxf(save.music, 0.0001))
	music.stream_paused = state == "pause"
	if music.stream != songs[want] or not music.playing:
		music.stream = songs[want]
		music.play()
		music.stream_paused = state == "pause"

# ---------- flow ----------
func set_state(s: String) -> void:
	state = s
	focus = 0
	pops.clear()
	sparks.clear()
	msg_t = 0.0
	rebinding = -1
	touch_move = -1
	touch_long = -1
	mouse_net = false
	netting = false
	set_music()

func title(lv: int) -> String:
	return DISTRICTS[lv] if lv < DISTRICTS.size() else "LANDSLIDE %d" % (lv - DISTRICTS.size() + 1)

func target() -> int:
	return int(round(150.0 * pow(save.level + 1, 1.5) / 10.0)) * 10

func max_air() -> float: return 50.0 + save.tank * 12
func capacity() -> int: return 16 + save.bag * 5 + (6 if boost.get("cake", 0) else 0)
func long_net() -> bool:
	# shortcut: Shift and RT are fixed, add them to the remap list if someone asks
	if touch_long >= 0 or Input.is_physical_key_pressed(KEY_SHIFT): return true
	for j in Input.get_connected_joypads():
		if Input.get_joy_axis(j, JOY_AXIS_TRIGGER_RIGHT) > 0.4: return true
	return false

func rope_len() -> float: return (150.0 + save.net * 22) * (1.7 if long_net() else 1.0)
func reach() -> float: return (78.0 + save.lamp * 11 + (25 if boost.get("oil", 0) else 0)) * (0.7 if event == 2 else 1.0)
func gun_range() -> float: return GUNS[save.gun][4] + save.range * 7

var stowed: Array = []   # what the helper has already hauled up

func net_weight(fish_net: bool) -> int:
	var w := 0
	for i in haul:
		if i.has("fish") != fish_net: continue
		if fish_net: w += FISH[i.fish][2]
		elif not i.memory: w += KINDS[i.k][3]
	return w

# fish and finds go in separate nets, so the heavier one is the limit
func load_weight() -> int: return maxi(net_weight(true), net_weight(false))

func call_help() -> void:
	if state != "dive" or load_weight() * 10 < capacity() * 6: return
	if save.coins < 10: return say("HELP COSTS 10 COINS.")
	save.coins -= 10
	var fish_net := net_weight(true) >= net_weight(false)
	stowed += haul.filter(func(i): return i.has("fish") == fish_net)
	haul = haul.filter(func(i): return i.has("fish") != fish_net)
	overload = 0.0
	play("coin")
	say("HELPER HAULED UP YOUR %s NET." % ("FISH" if fish_net else "TREASURE"))

func start_dive() -> void:
	save.dives += 1
	if save.tut >= 5: save.tut = -1
	event = randi_range(1, 4) if save.tut < 0 and randf() < 0.3 else 0
	bonus = 0
	old_best = save.best
	quest_done = false
	beat_best = false
	make_world()
	pos = Vector2(WW/2.0, 24)
	vel = Vector2.ZERO
	face = Vector2.DOWN
	boost = {"soup":save.soup, "cake":save.cake, "oil":save.oil}
	air = max_air() + 20 * save.bread + (10 + (15 if 4 in save.decor else 0)) * save.rested
	stowed.clear()
	haul.clear(); enemies.clear(); shots.clear(); rope.clear(); bubbles.clear()
	overload = 0.0
	spawn_cd = 4.0
	for k in ["bread","charm","soup","cake","oil","rested"]: save[k] = 0
	set_state("dive")
	say(EVENTS[event] if event > 0 else "SWIM DOWN AND CIRCLE THE FINDS WITH YOUR NET.")
	if event == 4: enemies.append({"p":Vector2(items[-2].p), "k":3, "hp":30, "cool":0.0, "flash":0.0, "back":Vector2.ZERO, "guard":true})

func say(s: String) -> void:
	msg = s
	msg_t = 3.0

func fail(why: String) -> void:
	haul.clear()
	if not stowed.is_empty():
		surface()   # the helper's load still comes home
		return say(why.get_slice(".", 0) + ". THE HELPER'S LOAD IS SAFE.")
	result = why
	play("bad")
	rumble(1.0, 1.0, 0.6)
	write_save()
	if wanted.is_empty(): set_state("summary")
	else:
		got_list = {}
		outro("summary")

func surface() -> void:
	haul += stowed
	stowed = []
	var mem := haul.filter(func(i): return i.memory)
	var caught := haul.filter(func(i): return i.has("fish"))
	haul = haul.filter(func(i): return not i.memory and not i.has("fish"))
	sel = 0; crate = 0; earned = 0
	position = Vector2.ZERO
	var got := bonus
	var fresh: Array = []
	for f in caught:
		if got_list.get(f.fish, 0) < wanted.get(f.fish, 0): got_list[f.fish] = got_list.get(f.fish, 0) + 1
		else: got += FISH[f.fish][1]
		if not f.fish in save.aqua:
			save.aqua.append(f.fish)
			got += FISH[f.fish][1]
			fresh.append(FISH[f.fish][0])
	save.coins += got
	save.progress += got
	var next := "sort" if haul.size() > 0 else "shore"
	if got > 0:
		result = "%d FISH. +%d COINS" % [caught.size(), got]
		if fresh.size() > 0: result += ". NEW IN AQUARIUM: " + ", ".join(fresh)
		if next == "shore":
			next = "summary"
			if wanted.is_empty(): check_goal()
	bonus = 0
	write_save()
	if mem.size() > 0:
		story = MEMORIES[save.level % MEMORIES.size()]
		story_next = next
		if not wanted.is_empty():
			story_next = "outro"
			after_memory = next
		set_state("story")
	elif not wanted.is_empty():
		outro(next)
	else:
		set_state(next)
		if next == "sort" and got > 0: say(result)

func payout(k: int, c: int) -> int:
	var real: int = KINDS[k][1]
	var v: int = KINDS[k][2]
	if c == real: return 2 if c == 2 else v
	if c == 1 and real == 0: return v / 10
	return 0

func check_goal() -> void:
	if save.progress >= target():
		result = "%s CLEARED!" % title(save.level)
		save.level += 1
		save.progress = 0
		play("win")

func make_list() -> void:
	wanted = {}
	buyer = randi() % BUYERS.size()
	var pool := range(7).filter(func(i): return FISH[i][3] <= 0.45)
	pool.shuffle()
	var weight := 0
	for k in pool:
		var n := randi_range(1, 3)
		while n > 0 and weight + n * FISH[k][2] > 12: n -= 1
		if n > 0:
			wanted[k] = n
			weight += n * FISH[k][2]
		if wanted.size() >= 2 + mini(save.level / 2, 1): break

func list_text() -> String:
	var parts: Array = []
	for k in wanted: parts.append("%d %s" % [wanted[k], FISH[k][0]])
	return ", ".join(parts)

func daily_pay() -> int:
	return int(round(target() / 3.0 / 10.0)) * 10

# 2 = whole list, 1 = half or more, 0 = less than half
func settle(have: int, need: int) -> void:
	mood = 2 if have >= need else (1 if have * 2 >= need else 0)
	pay = [0, daily_pay() / 2, daily_pay()][mood]
	save.coins += pay
	save.progress += pay

func go_dive() -> void:
	got_list = {}
	wanted = {}
	if save.tut >= 5: save.tut = -1
	if save.tut >= 0:
		start_dive()
		return
	make_list()
	page = 0
	set_state("intro")

func outro(next: String) -> void:
	var need := 0
	var have := 0
	for k in wanted:
		need += wanted[k]
		have += got_list.get(k, 0)
	settle(have, need)
	wanted = {}
	after_outro = next
	if next != "sort": check_goal()
	scene_t = 0.0
	write_save()
	play(["bad","click","win"][mood])
	set_state("outro")

func near_spot() -> Variant:
	for spot in SPOTS:
		if hpos.distance_to(spot[0]) < (44 if spot[2] < 0 else 24): return spot
	return null

# index of an unfound egg or unsearched bush beside the diver
func near_secret() -> Variant:
	for i in EGGS.size():
		if not i in save.eggs and hpos.distance_to(EGGS[i][0]) < 16: return ["egg", i]
	for i in BUSHES.size():
		if not did("bush%d" % i) and hpos.distance_to(BUSHES[i]) < 16: return ["bush", i]
	return null

func search(found: Array) -> void:
	var got := 0
	if found[0] == "egg":
		save.eggs.append(found[1])
		got = EGGS[found[1]][1]
		say(EGGS[found[1]][2] + " +%d" % got)
		play("win")
		rumble(0.6, 0.6, 0.3)
	else:
		mark("bush%d" % found[1])
		got = randi_range(5, 30) if randf() < 0.45 else 0
		say("YOU FOUND %d COINS IN THE BUSH!" % got if got > 0 else "JUST LEAVES.")
		play("coin" if got > 0 else "click")
	save.coins += got
	write_save()

func interact() -> void:
	var found = near_secret()
	if found != null: return search(found)
	var spot = near_spot()
	if spot == null: return
	play("click")
	if spot[2] == -1: go_dive()
	elif spot[2] == 11: say("LOCKED. NOBODY ANSWERS.")
	else: enter(SPOTS.find(spot))

func enter(i: int) -> void:
	room = i
	ipos = Vector2(160, 146)
	page_line = 0
	set_state("inside")

func leave() -> void:
	hpos = SPOTS[room][0] + Vector2(0, 8)
	hdir = "down"
	set_state("shore")

# what E / A does inside, "" if nothing is in reach
func room_action() -> String:
	var id: int = SPOTS[room][2]
	if id == 7:
		return "SLEEP" if ipos.distance_to(Vector2(80, 106)) < 40 else ""
	if ipos.distance_to(Vector2(160, 92)) > 30: return ""
	return {0:"BROWSE GUNS",1:"BROWSE NETS",2:"BROWSE GEAR",3:"LOOK IN THE TANK",4:"READ THE LOGBOOK",5:"BUY FOOD",6:"SEE CURIOS",8:"BUY FURNITURE",9:"TALK",10:"TALK",12:"BUY SEEDS",13:"BUY ANIMALS",14:"REPAIR TOOLS",15:"TALK TO THE BUTCHER",16:"SEE THE CARPENTER",17:"SELL LOGS"}.get(id, "")

func use_room() -> void:
	if room_action() == "": return
	play("click")
	var id: int = SPOTS[room][2]
	match id:
		3: set_state("aqua")
		4: set_state("log")
		5, 6: set_state("treats")
		7: sleep()
		8: set_state("decor")
		9, 10:
			var who: String = "MARA" if id == 9 else "TOM"
			if not did("gift%d" % id):
				mark("gift%d" % id)
				var got := randi_range(10, 30)
				save.coins += got
				say("%s: HERE, %d COINS FOR THE ROAD." % [who, got])
				play("coin")
				write_save()
			else: say("%s: %s" % [who, VILLAGERS.pick_random()])
		_:
			shop_id = id
			shop_line = GREET[shop_id].pick_random()
			set_state("shop")

func night() -> float:
	return clampf(cos(save.clock * TAU) * 1.6 + 0.2, 0.0, 1.0)

# anything before 06:00 counts, although the sky is already getting light
func night_sleep() -> bool: return night() > 0.4 or save.clock < 0.25

func sleep() -> void:
	var was_night := night_sleep()
	save.clock = 0.3 if was_night else 0.82
	save.rested = 1
	say("GOOD MORNING! RESTED: MORE AIR NEXT DIVE." if was_night else "A NICE NAP. IT IS EVENING. RESTED!")
	play("win")
	write_save()

func buy_treat(t_: Array) -> void:
	if save[t_[0]] > 0: return say("YOU ALREADY HAVE ONE.")
	if save.coins < t_[2]:
		play("bad")
		return say("IT COSTS %d COINS." % t_[2])
	save.coins -= t_[2]
	save[t_[0]] = 1
	play("coin")
	say("%s: %s NEXT DIVE!" % [t_[1], t_[3]])
	write_save()

func buy_decor(i: int) -> void:
	if i in save.decor: return say("IT IS ALREADY IN YOUR HOUSE.")
	if save.coins < DECOR[i][1]:
		play("bad")
		return say("IT COSTS %d COINS." % DECOR[i][1])
	save.coins -= DECOR[i][1]
	save.decor.append(i)
	play("coin")
	say("THE %s IS IN YOUR HOUSE." % DECOR[i][0])
	write_save()

const FURN := {
	0: [],
	1: [],
	2: [],
	3: [["tank",52,80,28,34],["tank",240,80,28,34],["tank",52,126,28,34],["tank",240,126,28,34]],
	4: [["books",52,80,26,40],["books",242,80,26,40],["books",52,128,26,34],["desk",234,132,34,24]],
	5: [],
	6: [],
	7: [["wardrobe",240,76,28,40]],
	8: [],
	9: [["table",228,104,36,28],["plant",54,136,16,22],["books",242,80,26,18]],
	10: [["table",56,104,36,28],["barrel",250,138,16,20],["nets",246,80,22,40]],
	12: [],
	13: [],
	14: [],
	16: [],
	17: [],
	15: []}

func solid_in_room(p: Vector2) -> bool:
	var id: int = SPOTS[room][2]
	var list: Array = FURN.get(id, [])
	if id == 7: list = list + [["bed",60,72,40,42]]
	for o in list:
		if Rect2(o[1] - 4, o[2] - 2, o[3] + 8, o[4] + 4).has_point(p): return true
	return false

func furniture(o: Array) -> void:
	var x: float = o[1]
	var y: float = o[2]
	var w: float = o[3]
	var h: float = o[4]
	var wood := Color("6b3f22")
	var lite := Color("a87038")
	var iron := Color("4a4858")
	draw_rect(Rect2(x + 2, y + h, w, 3), Color(0, 0, 0, 0.3))
	match o[0]:
		"gunrack":
			box(Rect2(x, y, w, h), wood)
			for k in 4:
				draw_rect(Rect2(x + 3, y + 5 + k*10, w - 6, 2), Color("a8b0c0"))
				draw_rect(Rect2(x + 3, y + 7 + k*10, 4, 3), lite)
				draw_rect(Rect2(x + w - 4, y + 4 + k*10, 2, 4), Color("e85050"))
		"target":
			draw_circle(Vector2(x + w/2, y + 10), 10, Color.WHITE)
			draw_circle(Vector2(x + w/2, y + 10), 6, Color("c83030"))
			draw_circle(Vector2(x + w/2, y + 10), 2, Color.WHITE)
			box(Rect2(x + w/2 - 2, y + 20, 4, 4), wood)
		"nets", "ropes":
			box(Rect2(x, y, w, h), wood)
			if o[0] == "nets":
				for k in range(3, int(w), 5): draw_line(Vector2(x + k, y + 3), Vector2(x + k, y + h - 3), Color("e8d8a8"), 1)
				for k in range(3, int(h), 5): draw_line(Vector2(x + 2, y + k), Vector2(x + w - 2, y + k), Color("e8d8a8"), 1)
			else:
				for k in 2:
					for j in 3: draw_arc(Vector2(x + 8 + k*13, y + 11), 3 + j*2, 0, TAU, 12, Color("d8b878"), 1)
		"floats":
			box(Rect2(x, y, w, h), wood)
			for k in 8:
				var at := Vector2(x + 6 + (k % 2)*10, y + 7 + (k/2)*11)
				draw_circle(at, 4, Color("e85040") if k % 3 else Color("f0f0f0"))
				draw_rect(Rect2(at + Vector2(-4, 0), Vector2(8, 1)), INK)
		"suit":
			box(Rect2(x + 3, y + 14, w - 6, h - 16), Color("8a6a48"))
			draw_circle(Vector2(x + w/2, y + 9), 8, Color("d0a040"))
			draw_circle(Vector2(x + w/2, y + 9), 4, Color("80d0f0"))
		"lamps":
			box(Rect2(x, y, w, h), wood)
			for k in 3:
				draw_rect(Rect2(x, y + 13 + k*14, w, 2), lite)
				for j in 2:
					draw_circle(Vector2(x + 7 + j*12, y + 8 + k*14), 4, Color(1, 0.9, 0.4, 0.35))
					draw_rect(Rect2(x + 5 + j*12, y + 6 + k*14, 4, 6), Color("ffd850"))
		"tank":
			box(Rect2(x, y, w, h), iron)
			draw_rect(Rect2(x + 2, y + 2, w - 4, h - 10), Color("3888c8"))
			draw_rect(Rect2(x + 3, y + 3, 2, h - 14), Color(1, 1, 1, 0.4))
			var fish_tx: Texture2D = tex["f%d" % (int(x + y) % 5)]
			draw_texture(fish_tx, Vector2(x + 5 + sin(t + x + y)*5, y + 7))
		"books":
			box(Rect2(x, y, w, h), wood)
			for row in int((h - 4) / 11):
				for j in int((w - 4) / 4): draw_rect(Rect2(x + 3 + j*4, y + 4 + row*11 + (j % 3), 3, 9 - (j % 3)), Color(["a83848","386898","388850","a87828"][(j + row) % 4]))
				draw_rect(Rect2(x, y + 13 + row*11, w, 2), lite)
		"desk", "table", "block", "chair":
			box(Rect2(x, y + 4, w, 9), lite)
			for k in [x + 1, x + w - 4]: draw_rect(Rect2(k, y + 13, 3, h - 13), wood)
			if o[0] == "desk":
				box(Rect2(x + 5, y - 1, 12, 7), Color("f0e8d0"))
				box(Rect2(x + w - 9, y - 4, 3, 8), Color("ffd850"))
			elif o[0] == "table":
				for k in 2: draw_circle(Vector2(x + 9 + k*15, y + 5), 4, Color("e0a050"))
			elif o[0] == "block":
				box(Rect2(x + 4, y - 1, 10, 6), Color("d8707c"))
				box(Rect2(x + 17, y - 2, 3, 9), Color("c0c8d0"))
			else: box(Rect2(x + 2, y - 8, w - 4, 12), wood)
		"oven", "forge":
			box(Rect2(x, y, w, h), Color("a85038") if o[0] == "oven" else Color("606070"))
			for k in range(6, int(h) - 14, 7): draw_rect(Rect2(x, y + k, w, 1), Color(0, 0, 0, 0.35))
			box(Rect2(x + 6, y + h - 18, w - 12, 13), Color("180c08"))
			for k in 4: draw_circle(Vector2(x + 10 + k*5, y + h - 8 - absf(sin(t*7 + k))*4), 2.5, Color("ffa020") if k % 2 else Color("ffe060"))
		"bread":
			box(Rect2(x, y, w, h), wood)
			for k in 3:
				draw_rect(Rect2(x, y + 9 + k*9, w, 2), lite)
				for j in 3: draw_circle(Vector2(x + 6 + j*9, y + 6 + k*9), 3.5, Color("e0a048"))
		"sacks":
			for k in 3:
				var at := Vector2(x + 7 + k*8, y + 14 + (k % 2)*10)
				draw_circle(at, 9, INK)
				draw_circle(at, 8, Color("c8a870"))
				draw_rect(Rect2(at + Vector2(-3, -11), Vector2(6, 4)), Color("a8885a"))
		"case":
			box(Rect2(x, y + 12, w, h - 12), wood)
			box(Rect2(x + 2, y, w - 4, 13), Color(0.6, 0.8, 0.95, 0.55))
			draw_texture(tex["k%d" % [8,12,15,16,19][int(x + y) % 5]], Vector2(x + 9, y - 1))
		"clock":
			box(Rect2(x, y, w, h), wood)
			draw_circle(Vector2(x + 8, y + 9), 6, Color("f0e8d0"))
			draw_line(Vector2(x + 8, y + 9), Vector2(x + 8, y + 9) + Vector2.from_angle(t) * 5, INK, 1)
			draw_rect(Rect2(x + 7 + sin(t*3)*3, y + 24, 3, 8), Color("ffd850"))
		"wardrobe":
			box(Rect2(x, y, w, h), lite)
			draw_rect(Rect2(x + w/2, y + 2, 1, h - 4), INK)
			for k in [-4, 3]: draw_rect(Rect2(x + w/2 + k, y + 20, 2, 4), Color("ffd850"))
		"plant", "pots":
			for k in (1 if o[0] == "plant" else 3):
				var base := Vector2(x + 3, y + h - 10 - k*14)
				box(Rect2(base, Vector2(12, 9)), Color("b05830"))
				for j in 3: draw_circle(base + Vector2(2 + j*4, -3 - (j % 2)*3), 4, Color("389840"))
				if o[0] == "pots": draw_circle(base + Vector2(17, 2), 4, Color(["e85860","f0d858","f088b0"][k]))
		"hay":
			box(Rect2(x, y, w, h), Color("d8b048"))
			for k in range(2, int(w), 4): draw_line(Vector2(x + k, y + 2), Vector2(x + k - 2, y + h - 2), Color("f0d878"), 1)
			for k in [8, int(w) - 9]: draw_rect(Rect2(x + k, y, 2, h), Color("8a5a30"))
		"cage":
			box(Rect2(x, y, w, h), Color("382818"))
			draw_texture(tex.hen if tex.has("hen") else tex.f0, Vector2(x + 9, y + 16))
			for k in range(3, int(w), 5): draw_rect(Rect2(x + k, y, 1, h), Color("b0b8c0"))
		"trough":
			box(Rect2(x, y, w, h), wood)
			draw_rect(Rect2(x + 3, y + 3, w - 6, 5), Color("60b0e0"))
		"anvil":
			box(Rect2(x, y, w, 6), Color("9098a8"))
			box(Rect2(x + 8, y + 6, 8, 6), iron)
			box(Rect2(x + 4, y + 12, 16, 4), iron)
		"tools":
			box(Rect2(x, y, w, h), wood)
			for k in 3:
				draw_rect(Rect2(x + 4 + k*7, y + 6, 2, h - 14), lite)
				draw_rect(Rect2(x + 2 + k*7, y + 6 + k*3, 6, 5), Color("b0b8c8"))
		"meat":
			box(Rect2(x, y, w, 4), iron)
			for k in 3:
				draw_rect(Rect2(x + 5 + k*9, y + 4, 1, 6), Color("b0b8c0"))
				box(Rect2(x + 2 + k*9, y + 10, 7, 20 + (k % 2)*8), Color("c85860"))
				draw_rect(Rect2(x + 4 + k*9, y + 13, 2, 8), Color("f0b0b0"))
		"logs":
			for row in 3:
				for k in 3 - row % 2:
					var at := Vector2(x + 7 + k*11 + (row % 2)*5, y + h - 7 - row*10)
					draw_circle(at, 6, INK)
					draw_circle(at, 5, Color("8a5a30"))
					draw_circle(at, 2.5, Color("d8a868"))
		"crate":
			box(Rect2(x, y, w, h), lite)
			draw_line(Vector2(x, y), Vector2(x + w, y + h), wood, 2)
			draw_line(Vector2(x + w, y), Vector2(x, y + h), wood, 2)
		"barrel":
			box(Rect2(x, y, w, h), Color("8a5a30"))
			for k in [4, h - 6]: draw_rect(Rect2(x, y + k, w, 2), iron)

func room_step(dt: float) -> void:
	var d := input_dir()
	if d.length() > 0.2:
		hdir = facing(d)
		hstep += dt
		for axis in [Vector2(d.x, 0), Vector2(0, d.y)]:
			var to: Vector2 = ipos + axis * pace() * dt
			if Rect2(52, 80, 216, 90).has_point(to) and not Rect2(112, 70, 96, 14).has_point(to) and not solid_in_room(to): ipos = to
	else: hstep = 0.0
	if ipos.y > 164 and absf(ipos.x - 160) < 18 and d.y > 0: leave()

func bed(x: float, y: float, big: bool) -> void:
	var w := 36 if big else 26
	var quilt := Color("b83850") if big else Color("3c68b0")
	box(Rect2(x - 2, y - 8, w + 4, 12), Color("6b3f22"))             # headboard
	draw_rect(Rect2(x, y - 6, w, 3), Color("a87038"))
	for k in [x - 3, x + w]:
		box(Rect2(k, y - 11, 3, 15), Color("8a5a30"))
		box(Rect2(k, y + 34, 3, 12), Color("8a5a30"))
	box(Rect2(x, y + 4, w, 34), Color("e8e0d0"))                     # mattress
	for k in (2 if big else 1):
		box(Rect2(x + 4 + k*16, y + 6, 12 if big else 18, 8), Color.WHITE)
		draw_rect(Rect2(x + 4 + k*16, y + 12, 12 if big else 18, 2), Color("c8d0e0"))
	box(Rect2(x, y + 18, w, 22), quilt)
	draw_rect(Rect2(x, y + 18, w, 4), Color("f0e8d8"))
	for row in 2:
		for col in int(w / 8): draw_rect(Rect2(x + 3 + col*8 + row*3, y + 26 + row*7, 3, 3), quilt.lightened(0.35))
	box(Rect2(x - 2, y + 40, w + 4, 5), Color("6b3f22"))             # footboard

func box(r_: Rect2, c: Color) -> void:
	draw_rect(r_.grow(1), INK)
	draw_rect(r_, c)

func draw_room() -> void:
	draw_set_transform(Vector2.ZERO)
	draw_cam = Vector2.ZERO
	var id: int = SPOTS[room][2]
	draw_rect(Rect2(0, 0, W, H), Color("0c0810"))
	var wall := Color(["a86048","4c7890","687850","305878","785038","000000","b87048","685080","8a5a38","907050","a86878","687088","687850","a88858","686878","a86860","90683c","786048"][id] if id != 5 else "b87048")
	box(Rect2(36, 20, 248, 154), Color("3c2418"))                       # outer wall
	for x in range(36, 284, 16): draw_rect(Rect2(x, 20, 1, 8), Color("241408"))
	box(Rect2(48, 28, 224, 44), wall)                                   # back wall
	for y in range(34, 70, 8):
		draw_rect(Rect2(48, y, 224, 1), wall.darkened(0.3))
		for x in range(48 + (y % 16), 272, 20): draw_rect(Rect2(x, y - 7, 1, 7), wall.darkened(0.3))
	draw_rect(Rect2(48, 66, 224, 6), Color("5a3420"))
	for x in [48, 158, 268] if id == 7 else [48, 268]: draw_rect(Rect2(x, 28, 4, 44), Color("5a3420"))
	for y in range(72, 168, 12):                                        # plank floor
		for x in range(48, 272, 32):
			var px: int = x + (y % 24)
			var w := mini(31, 272 - px)
			if w <= 0: continue
			draw_rect(Rect2(px, y, w, 11), Color("b07c48") if (x + y) % 5 else Color("a87040"))
			draw_rect(Rect2(px, y, w, 1), Color("c89460"))
		draw_rect(Rect2(48, y + 11, 224, 1), Color("7c5030"))
		draw_rect(Rect2(48, y, y % 24, 11), Color("a87040"))
	draw_rect(Rect2(48, 72, 224, 5), Color(0, 0, 0, 0.25))
	box(Rect2(144, 166, 32, 8), Color("a8988a"))                        # doorstep
	for x in [62, 236]:
		box(Rect2(x, 34, 22, 20), Color("5a3420"))
		box(Rect2(x + 2, 36, 18, 16), Color("182050") if night() > 0.4 else Color("90d0f8"))
		draw_rect(Rect2(x + 10, 36, 2, 16), Color("5a3420"))
		draw_rect(Rect2(x + 2, 43, 18, 2), Color("5a3420"))
	for x in [96, 222]:                                                 # torches
		draw_rect(Rect2(x, 48, 3, 9), Color("4a2c18"))
		var flick := sin(t * 11 + x) * 1.5
		draw_circle(Vector2(x + 1.5, 46), 15 + flick, Color(1.0, 0.7, 0.25, 0.12))
		draw_circle(Vector2(x + 1.5, 45), 4 + flick * 0.4, Color("f89020"))
		draw_circle(Vector2(x + 1.5, 46), 2, Color("fff0a0"))
	if id != 7:
		box(Rect2(124, 108, 72, 46), Color("8c2c3c"))                    # runner rug
		draw_rect(Rect2(128, 112, 64, 38), Color("c8a048"), false, 2)
		draw_rect(Rect2(150, 123, 20, 16), Color("c8a048"))
	if id == 7:
		if 2 in save.decor:
			box(Rect2(146, 32, 28, 20), Color("e8c040"))
			draw_rect(Rect2(149, 35, 22, 14), Color("3888c8"))
		if 0 in save.decor: box(Rect2(128, 104, 64, 34), Color("a83848"))
		bed(62, 72, 4 in save.decor)
		box(Rect2(120, 62, 16, 14), Color("6b3f22"))
		if 1 in save.decor:
			box(Rect2(244, 144, 12, 12), Color("b05830"))
			draw_circle(Vector2(250, 138), 9, Color("389840"))
		if 3 in save.decor:
			draw_rect(Rect2(230, 72, 3, 30), INK)
			box(Rect2(224, 66, 15, 10), Color("ffe070"))
		if 5 in save.decor:
			box(Rect2(180, 58, 42, 24), Color("3888c8"))
			for k in 3: draw_texture(tex["f%d" % k], Vector2(182 + k*10 + sin(t + k)*3, 60 + k*5))
		if 6 in save.decor:
			box(Rect2(244, 80, 12, 14), Color("ffd020"))
			box(Rect2(247, 94, 6, 8), Color("e0a010"))
	else:
		match id:
			0:
				for k in 4: box(Rect2(96 + k*40, 30 + (k % 2)*8, 28, 4), Color("8890a4"))
			1:
				for k in 6: draw_arc(Vector2(100 + k*24, 42), 8, 0, TAU, 10, Color("e8d090"), 1)
			2:
				for k in 3: box(Rect2(104 + k*42, 30, 14, 26), Color("d4dcea"))
			3:
				box(Rect2(100, 28, 120, 34), Color("2868a8"))
				for k in save.aqua.size(): draw_texture(tex["f%d" % save.aqua[k]], Vector2(104 + (k % 4)*28 + sin(t + k)*5, 32 + (k/4)*14))
			4:
				for k in 40: box(Rect2(96 + (k % 20)*7, 30 + (k/20)*18, 5, 14), Color(["a83848","386898","388850","a87828"][k % 4]))
			6:
				for k in 5: draw_texture(tex["k%d" % [8,12,15,16,19][k]], Vector2(104 + k*24, 36))
		walker(100 + id, Vector2(160, 70), "down", false)
		box(Rect2(114, 66, 92, 16), Color("6b3f22"))
		draw_rect(Rect2(114, 66, 92, 4), Color("a87038"))
		if id == 5:
			for k in 5: box(Rect2(118 + k*18, 63, 12, 6), Color("e8a850"))
	for o in FURN.get(id, []): furniture(o)
	walker(6, ipos, hdir, hstep > 0)

func walkable(p: Vector2) -> bool:
	if Rect2(220, 320, 40, 68).has_point(p): return true    # pier
	if not Rect2(12, 8, TOWN_W - 24, 322).has_point(p): return false
	if Rect2(150, 306, 42, 16).has_point(p): return false   # fish stall
	if Rect2(FOUNTAIN - Vector2(19, 13), Vector2(38, 26)).has_point(p): return false
	for l in LAMPS:
		if Rect2(l - Vector2(5, 9), Vector2(12, 13)).has_point(p): return false
	for i in SPOTS.size():
		var spot = SPOTS[i]
		if spot[2] == -1: continue
		# houses are solid from the front and sides; only the strip behind them is free
		if Rect2(spot[0].x - 38, spot[0].y - 40, 87 if spot[2] != 7 else 80, 41).has_point(p): return false
		if i % 2 == 0 and Rect2(spot[0] + Vector2(-44, -10), Vector2(24, 17)).has_point(p): return false   # barrel and crate
	return true

func facing(v: Vector2) -> String:
	if absf(v.x) > absf(v.y): return "right" if v.x > 0 else "left"
	return "down" if v.y > 0 else "up"

func hub_step(dt: float) -> void:
	var d := input_dir()
	if d.length() > 0.2:
		hdir = facing(d)
		hstep += dt
		for axis in [Vector2(d.x, 0), Vector2(0, d.y)]:
			var to: Vector2 = hpos + axis * pace() * dt
			if walkable(to): hpos = to
	else: hstep = 0.0
	if d.y < -0.6 and absf(d.x) < 0.5:
		for i in SPOTS.size():
			var door_at: Vector2 = SPOTS[i][0]
			if SPOTS[i][2] == -1 or absf(hpos.x - door_at.x) > 11 or hpos.y < door_at.y or hpos.y > door_at.y + 5: continue
			if SPOTS[i][2] != 11: return enter(i)
			if msg_t <= 0: say("LOCKED. NOBODY ANSWERS.")
	var awake := Rect2(hub_cam(), Vector2(W, H)).grow(24)
	for w in walkers:
		if not awake.has_point(w.p): continue
		if w.p.distance_to(hpos) < 26:
			w.v = Vector2.ZERO
			w.d = facing(hpos - w.p)
			continue
		w.wait -= dt
		if w.wait <= 0:
			w.wait = randf_range(0.8, 2.5)
			w.v = [Vector2.ZERO, Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN].pick_random() * 20
			w.line = randi() % VILLAGERS.size()
			if w.v != Vector2.ZERO: w.d = facing(w.v)
		var to: Vector2 = w.p + w.v * dt
		if walkable(to) and to.y < 320 and to.y > 40: w.p = to
		else: w.v = Vector2.ZERO

func drop_in(c: int) -> void:
	if haul.is_empty(): return
	sel = clampi(sel, 0, haul.size()-1)
	var i = haul[sel]
	if i.has("chest"): return crack()
	var got := payout(i.k, c)
	var right: bool = c == KINDS[i.k][1]
	earned += got
	save.coins = maxi(0, save.coins + got)
	save.progress = maxi(0, save.progress + got)
	var bonus_note := log_find(i.k)
	say("%s: %s %d%s" % [KINDS[i.k][0], "RIGHT!" if right else "WRONG.", got, bonus_note])
	play("coin" if right else "bad")
	pop(Vector2(60 + c*98, 108), "+%d" % got)
	rumble(0.4 if right else 0.0, 0.0 if right else 0.5, 0.15)
	next_find()
	if bonus_note != "" and state == "summary": result += bonus_note
	write_save()

# every 5th new find in the logbook (and the last one) pays a bonus
func log_milestone() -> int: return mini(KINDS.size(), (save.log.size() / 5 + 1) * 5)
func log_reward(n: int) -> int: return 10 * n

func log_find(k: int) -> String:
	if k in save.log: return ""
	var goal := log_milestone()
	save.log.append(k)
	if save.log.size() != goal: return ""
	save.coins += log_reward(goal)
	return ". LOGBOOK +%d" % log_reward(goal)

func next_line() -> String:
	if save.log.size() < KINDS.size():
		var goal := log_milestone()
		return "NEW FINDS TO LOGBOOK BONUS: %d (+%d)" % [goal - save.log.size(), log_reward(goal)]
	return "%d MORE TO CLEAR %s" % [target() - save.progress, title(save.level)]

func crack() -> void:
	var i = haul[sel]
	i.hits += 1
	play("hit")
	rumble(0.3, 0.3 * i.hits, 0.15)
	burst(Vector2(214, 40), Color("c8b890"), 6 * i.hits)
	if i.hits < 3: return
	var got: int = randi_range(30, 90) + save.level * 20
	save.coins += got
	save.progress += got
	earned += got
	play("win")
	rumble(1.0, 1.0, 0.4)
	burst(Vector2(214, 40), Color("ffd850"), 30)
	pop(Vector2(214, 60), "SEALED HOARD! +%d" % got)
	next_find()
	write_save()

func next_find() -> void:
	haul.remove_at(sel)
	sel = clampi(sel, 0, maxi(0, haul.size()-1))
	if haul.is_empty():
		result = "SOLD FOR %d COINS" % earned
		check_goal()
		set_state("summary")
	write_save()

func rinse() -> void:
	if haul.is_empty(): return
	for i in haul:
		if not i.has("chest"): i.clean = true
	play("net")
	burst(Vector2(214, 40), Color("a8e8ff"), 14)

func buy(i: int) -> void:
	var u = UPS[i]
	var price := up_price(i)
	if save.coins < price and save[u[0]] < u[3]: shop_line = BROKE.pick_random()
	if save[u[0]] >= u[3] or save.coins < price: return play("bad")
	shop_line = BOUGHT[u[0]].pick_random()
	save.coins -= price
	save[u[0]] += 1
	play("coin")
	write_save()

func up_price(i: int) -> int:
	return int(UPS[i][2] * pow(1.55, save[UPS[i][0]]))

func gun_button(i: int) -> void:
	if not i in save.guns:
		if save.coins < GUNS[i][1]:
			shop_line = BROKE.pick_random()
			return play("bad")
		save.coins -= GUNS[i][1]
		save.guns.append(i)
	save.gun = i
	shop_line = BOUGHT["gun%d" % i][0]
	play("coin")
	write_save()

# ---------- dive ----------
# Shift or the left trigger runs
func running() -> bool:
	if Input.is_physical_key_pressed(KEY_SHIFT): return true
	for j in Input.get_connected_joypads():
		if Input.get_joy_axis(j, JOY_AXIS_TRIGGER_LEFT) > 0.4: return true
	return false

func pace() -> float: return 128.0 if running() else 72.0

func input_dir() -> Vector2:
	var d := Vector2.ZERO
	var k: Array = save.keys
	var arrows := [KEY_UP, KEY_DOWN, KEY_LEFT, KEY_RIGHT]
	var dirs := [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]
	for i in 4:
		if Input.is_physical_key_pressed(k[i]) or Input.is_physical_key_pressed(arrows[i]): d += dirs[i]
	for j in Input.get_connected_joypads():
		var stick := Vector2(Input.get_joy_axis(j, JOY_AXIS_LEFT_X), Input.get_joy_axis(j, JOY_AXIS_LEFT_Y))
		if stick.length() > 0.25: d += stick * save.sens
		for i in 4:
			if Input.is_joy_button_pressed(j, save.pad[i]): d += dirs[i]
	if touch_move >= 0 and touch_vec.length() > 3: d += touch_vec * save.sens / 18.0
	return d.limit_length(1.0)

func net_held() -> bool:
	if last_input == "touch" or mouse_net or long_net() or Input.is_physical_key_pressed(save.keys[4]): return true
	for j in Input.get_connected_joypads():
		if Input.is_joy_button_pressed(j, save.pad[4]): return true
	return false

func cut() -> void:
	if haul.is_empty(): return
	haul.clear()
	rope.clear()
	overload = 0.0
	play("snap")
	rumble(0.8, 0.4, 0.25)
	say("YOU CUT THE LOAD LOOSE.")

func cam() -> Vector2:
	return Vector2(clampf(pos.x - W/2.0, 0, WW - W), maxf(pos.y - H/2.0, -30)).round()

func lit(p: Vector2) -> bool:
	var d := p - pos
	return d.length() < 24 or (d.length() < reach() and d.normalized().dot(face) > 0.8)

func _process(delta: float) -> void:
	t += delta
	msg_t -= delta
	scene_t += delta
	fx_step(minf(delta, 0.05))
	if state == "dive": dive_step(minf(delta, 0.05))
	elif state == "shore": hub_step(minf(delta, 0.05))
	elif state == "inside": room_step(minf(delta, 0.05))
	elif state == "boss": fight.step(minf(delta, 0.05))
	if state in ["shore","inside","dive"]: save.clock = fposmod(save.clock + delta / DAY_SECONDS, 1.0)
	if save.tut >= 0: tut_step()
	var diving := state == "dive" or state == "pause"
	dark.visible = diving
	if diving:
		var m: ShaderMaterial = dark.material
		m.set_shader_parameter("p", pos - cam())
		m.set_shader_parameter("dir", face)
		m.set_shader_parameter("reach", reach())
		m.set_shader_parameter("depth_dark", clampf((pos.y - 40) / 380.0, 0.6 if event == 2 else 0.0, 0.95))
	queue_redraw()
	hud.queue_redraw()

func dive_step(dt: float) -> void:
	var d := input_dir()
	var heavy := 1.0 - 0.4 * minf(1.0, float(load_weight()) / capacity())
	vel = vel.lerp(d * (58.0 + save.fins * 7) * (1.2 if boost.get("soup", 0) else 1.0) * (1.3 if d.y < -0.3 else 1.0) * heavy * (0.75 if long_net() else 1.0), minf(1.0, dt*6))
	if overload > 0:
		overload -= dt
		vel = Vector2(vel.x * 0.5, 45)
		if overload <= 0: return fail("THE LOAD DRAGGED YOU DOWN. HAUL LOST.")
	pos += vel * dt
	pos.x = clampf(pos.x, 8, WW-8)
	pos.y = maxf(pos.y, 4)
	if pos.y + 250 > chunks.size() * CHUNK: make_chunk()
	var metres := int(pos.y / 8)
	if metres > save.best:
		save.best = metres
		if not beat_best and old_best > 20:
			beat_best = true
			say("NEW DEPTH RECORD!")
			play("win")
			rumble(0.7, 0.3, 0.3)
	for g in sights:
		if not g.name in seen_sights and g.p.distance_to(pos) < 130:
			seen_sights.append(g.name)
			say("YOU FOUND " + g.name)
			play("win")
	beat -= dt
	if air < 10 and beat <= 0:
		beat = 1.0
		rumble(0.0, 0.5, 0.12)
	for p in pockets:
		if p.distance_to(pos) < 14:
			pockets.erase(p)
			air = maxf(air, minf(max_air(), air + 15))
			rumble(0.3, 0.0, 0.15)
			burst(p, Color("c8f4ff"), 16)
			play("net")
			say("AIR POCKET! +15S")
			break
	if d.length() > 0.2: face = face.slerp(d.normalized(), minf(1.0, dt*9*save.sens)) if face.dot(d.normalized()) > -0.99 else d.normalized()
	if mouse_aim:
		var m := get_viewport().get_mouse_position() + cam() - pos
		if m.length() > 4: face = Vector2.from_angle(lerp_angle(face.angle(), m.angle(), minf(1.0, dt*14*save.sens)))
	for j in Input.get_connected_joypads():
		var r := Vector2(Input.get_joy_axis(j, JOY_AXIS_RIGHT_X), Input.get_joy_axis(j, JOY_AXIS_RIGHT_Y))
		if r.length() > 0.4:
			mouse_aim = false
			face = Vector2.from_angle(lerp_angle(face.angle(), r.angle(), minf(1.0, dt*10*save.sens)))
	air -= dt
	if save.tut >= 0: air = maxf(air, max_air() * 0.3)
	hurt -= dt
	if air <= 0: return fail("OUT OF AIR. HAUL LOST.")
	if pos.y < 14 and d.y < 0: return surface()
	if randf() < dt*3: bubbles.append(pos + Vector2(6*signf(face.x), -6))
	for i in bubbles.size(): bubbles[i] += Vector2(sin(t*5+i)*4, -24) * dt
	bubbles = bubbles.filter(func(b): return b.y > pos.y - 80 and b.y > 0)
	# net
	netting = net_held() and overload <= 0
	if netting:
		if rope.is_empty() or rope[-1].distance_to(pos) > 4:
			rope.append(pos)
			var total := 0.0
			for i in range(rope.size()-1, 0, -1):
				total += rope[i].distance_to(rope[i-1])
				if total > rope_len():
					rope = rope.slice(i)
					break
			var loop := find_loop(rope)
			if loop.size() > 2: catch_in(loop)
	else:
		rope.clear()
	fish_step(dt)
	enemy_step(dt)

func find_loop(pts: Array) -> PackedVector2Array:
	var n := pts.size()
	if n < 6: return PackedVector2Array()
	var a: Vector2 = pts[n-2]
	var b: Vector2 = pts[n-1]
	for i in range(n-5, -1, -1):
		var hit = Geometry2D.segment_intersects_segment(a, b, pts[i], pts[i+1])
		if hit != null or b.distance_to(pts[i]) < 10:
			return PackedVector2Array(pts.slice(i+1, n))
	return PackedVector2Array()

func quest_need() -> int:
	var n := 0
	for k in wanted: n += wanted[k]
	return n

func caught_of(k: int) -> int:
	return haul.filter(func(i): return i.has("fish") and i.fish == k).size()

func quest_have() -> int:
	var n := 0
	for k in wanted: n += mini(caught_of(k), wanted[k])
	return n

func catch_in(loop: PackedVector2Array) -> void:
	var got: Array = items.filter(func(i): return Geometry2D.is_point_in_polygon(i.p, loop))
	var netted: Array = fish.filter(func(f):
		if puffed(f): return false
		if Geometry2D.is_point_in_polygon(f.p, loop): return true
		for q in loop:
			if q.distance_to(f.p) < 10: return true
		return false)
	rope.clear()
	var n := got.size() + netted.size()
	if n == 0:
		if fish.any(func(f): return puffed(f) and Geometry2D.is_point_in_polygon(f.p, loop)): say("PUFFED UP! WAIT FOR IT TO SHRINK.")
		return
	var length := 0.0
	for i in loop.size(): length += loop[i].distance_to(loop[(i + 1) % loop.size()])
	var perfect := 0
	if length <= PERFECT_LOOP:
		for f in netted:
			if Geometry2D.is_point_in_polygon(f.p, loop): perfect += FISH[f.k][1] / 2
	for i in got: burst(i.p, Color("ffd850"), 8)
	for f in netted:
		burst(f.p, Color(FISH[f.k][4]), 8)
		pop(f.p, "+%d" % FISH[f.k][1])
	shake = minf(4.0, 1.0 + n * 0.5)
	rumble(0.5, minf(1.0, n * 0.2), 0.12 + n * 0.02)
	for f in netted:
		fish.erase(f)
		haul.append({"fish":f.k, "k":-1, "memory":false})
	if n >= 3:
		var extra := n * 5 * (3 if event == 2 else 1)
		bonus += extra
		say("COMBO X%d! +%d AT THE SURFACE" % [n, extra])
	if perfect > 0:
		bonus += perfect
		pop(pos + Vector2(0, -14), "PERFECT! +%d" % perfect, Color("80ffc0"))
		say("PERFECT CATCH! +%d AT THE SURFACE" % perfect if n < 3 else "PERFECT COMBO X%d! +%d AT THE SURFACE" % [n, perfect + n * 5 * (3 if event == 2 else 1)])
	for i in got:
		items.erase(i)
		haul.append(i)
		if i.memory: say("A GLOWING MEMORY! BRING IT UP.")
	play("net")
	if not quest_done and not wanted.is_empty() and quest_have() >= quest_need():
		quest_done = true
		say("DAILY LIMIT COMPLETE! SWIM UP TO GET PAID.")
		play("win")
		rumble(0.8, 0.8, 0.4)
	if load_weight() > capacity():
		overload = 1.6
		play("bad")

func enemy_step(dt: float) -> void:
	var deep: float = minf(pos.y / depth, 2.0)
	spawn_cd -= dt
	if save.tut < 0 and spawn_cd <= 0 and pos.y > 120 and enemies.size() < 3 + mini(save.level, 5):
		spawn_cd = maxf(1.2, 4.5 - deep*2 - save.level*0.25)
		var kind := 0
		var r: float = randf() + deep * 0.6 + save.level * 0.1
		if r > 1.7: kind = 3
		elif r > 1.3: kind = 2
		elif r > 0.95: kind = 1
		var side := -1.0 if randf() < 0.5 else 1.0
		enemies.append({"p":pos + Vector2(side*190, randf_range(-60,70)), "k":kind, "hp":[1,3,7,16][kind] + save.level/2, "cool":0.0, "flash":0.0, "back":Vector2.ZERO})
	for e in enemies:
		var sp: float = [30,26,20,34][e.k]
		var to: Vector2 = pos - e.p
		if e.has("guard"):
			e.wait = e.get("wait", 0.0) - dt
			if e.wait > 0: continue
			if to.length() < 40 and save.tut < 0: return boss_start(e)
		if e.has("guard") and to.length() > 120: continue
		e.back = e.back.lerp(Vector2.ZERO, dt*3)
		e.p += (to.normalized() * sp + e.back) * dt
		e.cool -= dt
		e.flash -= dt
		if to.length() < [9,11,12,18][e.k] and e.cool <= 0:
			e.cool = 1.6
			e.back = -to.normalized() * 90
			air -= [4,6,9,14][e.k]
			shake = 4.0
			rumble(0.6, 1.0, 0.3)
			pop(pos, "-%dS" % [4,6,9,14][e.k], Color("ff6060"))
			hurt = 0.3
			play("hurt")
	enemies = enemies.filter(func(e): return e.hp > 0 and (e.has("guard") or e.p.distance_to(pos) < 300))
	# auto gun: only shoots what the lamp shows
	fire_cd -= dt
	var g = GUNS[save.gun]
	if fire_cd <= 0:
		var best = null
		for e in enemies:
			var dist: float = e.p.distance_to(pos)
			if not e.has("guard") and dist < gun_range() and lit(e.p) and (best == null or dist < best.p.distance_to(pos)): best = e
		if best != null:
			fire_cd = 1.0 / (g[2] * (1.0 + save.rate * 0.12))
			var a: float = (best.p - pos).angle()
			for i in g[5]:
				shots.append({"p":pos, "v":Vector2.from_angle(a + (i - (g[5]-1)/2.0)*0.16) * 190, "life":gun_range()/170.0, "dmg":g[3] + save.dmg * (1 if save.gun < 3 else 2)})
			play("shoot")
	for s in shots:
		s.p += s.v * dt
		s.life -= dt
		for e in enemies:
			if s.life > 0 and e.hp > 0 and not e.has("guard") and e.p.distance_to(s.p) < [7,10,10,16][e.k]:
				e.hp -= s.dmg
				e.flash = 0.1
				e.back = s.v * 0.25
				s.life = 0
				play("hit")
	shots = shots.filter(func(s): return s.life > 0)

# ---------- boss ----------
var boss_foe: Dictionary = {}

func boss_start(e: Dictionary) -> void:
	boss_foe = e
	fight = BOSS.new(self)
	shots.clear()
	set_state("boss")
	say("A HUGE SHARK! TIE IT UP BEFORE YOUR AIR RUNS OUT.")

func boss_end() -> void:
	set_state("dive")
	position = Vector2.ZERO

func boss_won() -> void:
	var prize: int = 200 + 100 * save.level
	enemies.erase(boss_foe)
	save.coins += prize   # not through bonus: the market cap must not eat a boss prize
	boss_end()
	say("THE SHARK GIVES UP! +%d COINS" % prize)
	write_save()

func boss_flee() -> void:
	air -= 5
	boss_foe.wait = 8.0
	boss_end()
	if air <= 0: fail("OUT OF AIR. HAUL LOST.")

func boss_lost() -> void:
	boss_end()
	fail("THE SHARK DRAGGED YOU OFF. HAUL LOST.")

func boss_demo() -> void:
	save.tut = -1
	start_dive()
	boss_start({"p":pos, "k":3, "hp":30, "guard":true})

# ---------- tutorial ----------
# 0 shore, 1 swim, 2 net, 3 gun, 4 surface, 5 rinse, 6 crate, 7 shop button, 8 shop, -1 done
func tut_set(n: int) -> void:
	if save.tut == n: return
	save.tut = n
	if n == 3:
		enemies = [{"p":pos + Vector2(120 if pos.x < WW - 140 else -120, 0),"k":0,"hp":2,"cool":0.0,"flash":0.0,"back":Vector2.ZERO}]
	write_save()

func tut_step() -> void:
	match save.tut:
		0: if state == "dive": tut_set(1)
		1: if state == "dive" and pos.y > 100: tut_set(2)
		2: if haul.size() > 0: tut_set(3)
		3: if enemies.is_empty(): tut_set(4)
		4:
			if state == "sort": tut_set(5)
			elif state == "story" and story_next == "sort": pass
		5: if state == "sort" and haul.size() > 0 and haul[sel].has("clean"): tut_set(6)
		6: if state == "summary" or (state == "sort" and earned != 0): tut_set(7)
		7: if state == "shop" or (state == "inside" and SPOTS[room][2] <= 2): tut_set(8)
		8: if not state in ["shop", "inside"]: tut_set(-1)
	# a lost or abandoned dive starts the lesson again
	if save.tut >= 1 and save.tut <= 4 and state in ["shore","summary"]: tut_set(0)
	if save.tut in [5,6] and state in ["shore","summary"]: tut_set(7)

func tut_text() -> String:
	var touch := last_input == "touch"
	var pad := last_input == "pad"
	match save.tut:
		0: return "WELCOME! STAND AT THE END OF THE PIER AND DIVE." if state == "shore" else ""
		1: return "DRAG TO SWIM DOWN." if touch else ("SWIM DOWN WITH THE LEFT STICK. RIGHT STICK TURNS THE LAMP." if pad else "SWIM DOWN WITH WASD. THE MOUSE TURNS YOUR LAMP.")
		2: return "SWIM A FULL CIRCLE AROUND A LUMP." if touch else ("HOLD A AND CIRCLE A LUMP." if pad else "HOLD CLICK OR SPACE AND SWIM A CIRCLE AROUND A LUMP.")
		3: return "A PIRANHA! SHINE YOUR LAMP ON IT. YOUR GUN FIRES ITSELF."
		4: return "NET BAR = WEIGHT. AIR BAR = TIME. NOW SWIM UP TO THE TOP."
		5: return "YOUR FIND IS CRUSTED. PICK IT AND RINSE IT." if state == "sort" else ""
		6: return "READ THE CLUE AND WEIGHT, THEN PICK A CRATE."
		7: return "REACH THE GOAL TO CLEAR THE DISTRICT. NOW WALK UP TO A SHOP DOOR." if state == "shore" else ""
		8: return "BUY AIR, NETS AND GUNS. PRESS BACK WHEN DONE."
	return ""

func tut_rects() -> Array:
	match state:
		"dive": return [Rect2(30,36,260,22), Rect2(268,61,22,11)]
		"sort": return [Rect2(14,150,262,20), Rect2(280,154,26,12)]
		"shop": return [Rect2(12,157,160,16), Rect2(284,156,22,14)]
		_: return [Rect2(40,28,240,22), Rect2(286,32,26,12)]

func draw_tutorial() -> void:
	var s := tut_text()
	if s == "" or not state in ["dive","sort","shore","shop"]: return
	var rs := tut_rects()
	var box: Rect2 = rs[0]
	panel(box, Color("1a2038"))
	var chars := int(box.size.x / 4) - 3
	para(s, box.get_center().x, box.position.y + (box.size.y/2 - (7 if s.length() > chars else 3)), chars, Color("ffe060"))
	btn(rs[1], "SKIP", tut_set.bind(-1))

# ---------- drawing ----------
func put(name: String, x: float, y: float, cx: float, flip := 1.0) -> void:
	var tx: Texture2D = tex[name]
	draw_set_transform(Vector2(roundf(x - cx), y), 0, Vector2(flip, 1))
	draw_texture(tx, Vector2(-tx.get_width()/2.0, -tx.get_height()))
	draw_set_transform(Vector2(-cx, 0))

func hub_cam() -> Vector2:
	return Vector2(clampf(hpos.x - W/2.0, 0, TOWN_W - W), clampf(hpos.y - H/2.0, -262, 404 - H)).round()

func walker(c: int, p: Vector2, d: String, moving: bool) -> void:
	var f := int(t * 6) % 2
	if not moving:
		var beat_at := fmod(t + c * 0.41, 3.2)
		f = 3 if beat_at > 3.05 else (2 if fmod(beat_at, 1.1) > 0.6 else 0)
	var flip := d == "left" or (moving and d in ["up","down"] and int(t * 3) % 2 == 1)
	var tx: Texture2D = tex["w%d%s%d" % [c, "side" if d in ["left","right"] else d, f]]
	draw_rect(Rect2(p.x - 5, p.y - 2, 10, 3), Color(0,0,0,0.25))
	draw_set_transform(p.round() - draw_cam, 0, Vector2(-1 if flip else 1, 1))
	draw_texture(tx, Vector2(-tx.get_width()/2.0, -tx.get_height() + 1))
	draw_set_transform(-draw_cam)

var draw_cam := Vector2.ZERO

func view_rect(cam_at: Vector2) -> Rect2:
	return Rect2(cam_at, Vector2(W, H)).grow_individual(48, 16, 48, 100)

func draw_ground(cam_at: Vector2) -> void:
	draw_cam = cam_at
	draw_set_transform(-cam_at)
	var part := view_rect(cam_at).intersection(Rect2(Vector2.ZERO, tex.ground.get_size()))
	draw_texture_rect_region(tex.ground, part, part)
	draw_rect(Rect2(0,330,TOWN_W,4), Color("c8bcac"))
	draw_rect(Rect2(0,334,TOWN_W,6), Color("7c7068"))
	draw_rect(Rect2(0,340,TOWN_W,64), Color("24507c"))
	draw_rect(Rect2(0,340,TOWN_W,5), Color("183a5c"))
	for i in 90:
		var wp := Vector2(fmod(i*97.0 + t*6, TOWN_W), 346 + (i*29) % 54)
		draw_rect(Rect2(wp, Vector2(7 + sin(t*2 + i)*3,1)), Color("5c90c0"))
	draw_rect(Rect2(216,322,48,70), INK)
	for y in range(324, 390, 8):
		draw_rect(Rect2(218, y, 44, 7), Color("9a6a40"))
		draw_rect(Rect2(218, y, 44, 1), Color("c09060"))
	for x in [214, 262]:
		for y in [336, 362, 386]: draw_rect(Rect2(x, y - 6, 4, 10), Color("4a2c18"))

func image_at(name: String, base: Vector2, alpha := 1.0) -> void:
	var tx: Texture2D = tex[name]
	draw_texture(tx, (base - Vector2(tx.get_width()/2.0, tx.get_height())).round(), Color(1,1,1,alpha))

# everything with height is drawn back to front, so things can hide behind other things
func town_extras(_list: Array) -> void: pass

func draw_town(cam_at: Vector2, people: Array) -> void:
	draw_ground(cam_at)
	var list: Array = []
	for spot in SPOTS:
		if spot[2] != -1:
			var door: Vector2 = spot[0]
			var behind := state == "shore" and Rect2(door.x - 40, door.y - 82, 92, 43).has_point(hpos)
			list.append([door.y, ("cabin" if spot[2] == 7 else "house%d" % SPOTS.find(spot)) + ("_n" if night() > 0.55 else ""), door + Vector2(6 if spot[2] != 7 else 0, 0), 0.5 if behind else 1.0])
	for i in BUSHES.size(): list.append([BUSHES[i].y + 4, "bush", BUSHES[i] + Vector2(0, 6), 1.0])
	list.append([FOUNTAIN.y + 10, "fountain", FOUNTAIN, 1.0])
	for i in 8:
		for x in [6, TOWN_W - 6]: list.append([70.0 + i*34, "tree", Vector2(x, 70 + i*34), 1.0])
	for i in EGGS.size():
		if not i in save.eggs: list.append([EGGS[i][0].y, "egg", EGGS[i][0], 1.0])
	list.append([320.0, "stall", Vector2(170, 320), 1.0])
	for p in LAMPS: list.append([p.y, "lamp", p, 1.0])
	for i in SPOTS.size():
		if SPOTS[i][2] != -1 and i % 2 == 0: list.append([SPOTS[i][0].y + 3, "barrel", SPOTS[i][0] + Vector2(-32, 3), 1.0])
	for p in people: list.append([p[1].y, "who", p, 1.0])
	town_extras(list)
	list.sort_custom(func(a, b): return a[0] < b[0])
	var view := view_rect(cam_at)
	for o in list:
		if not view.has_point(o[2][1] if o[1] == "who" else o[2]): continue
		match o[1]:
			"who": walker(o[2][0], o[2][1], o[2][2], o[2][3])
			"egg": if fmod(t + o[2].x, 1.6) < 0.25: draw_rect(Rect2(o[2] - Vector2(1,1), Vector2(3,3)), Color.WHITE)
			"stall":
				walker(130, o[2] + Vector2(0, -8), "down", false)
				for x in [-20, 19]: draw_rect(Rect2(o[2] + Vector2(x, -42), Vector2(2, 42)), INK)
				for j in 5: draw_rect(Rect2(o[2] + Vector2(-20 + j*8, -46), Vector2(8, 10)), Color("d8502c") if j % 2 == 0 else Color("eeeeee"))
				draw_rect(Rect2(o[2] + Vector2(-21,-12), Vector2(42,13)), INK)
				draw_rect(Rect2(o[2] + Vector2(-20,-11), Vector2(40,11)), Color("9a5c34"))
				for k in 3: draw_texture(tex["f%d" % k], o[2] + Vector2(-19 + k*13, -16))
			"call": o[3].call()
			"fountain":
				var at: Vector2 = o[2]
				draw_circle(at + Vector2(0, 2), 20, INK)
				draw_circle(at + Vector2(0, 2), 19, Color("a8a0a8"))
				draw_circle(at, 15, Color("3c78b0"))
				for k in 3: draw_arc(at, 3 + fmod(t*8 + k*4, 12), 0, TAU, 20, Color(0.75, 0.9, 1.0, 0.6), 1)
				draw_rect(Rect2(at + Vector2(-4, -18), Vector2(8, 18)), INK)
				draw_rect(Rect2(at + Vector2(-3, -17), Vector2(6, 16)), Color("c8c0c8"))
				draw_rect(Rect2(at + Vector2(-7, -20), Vector2(14, 4)), Color("a8a0a8"))
				for k in 10:
					var f_ := fmod(t*1.6 + k*0.1, 1.0)
					var side := 1.0 if k % 2 else -1.0
					draw_rect(Rect2(at + Vector2(side * f_ * 11, -22 - sin(f_*PI)*7 + f_*20), Vector2(1, 2)), Color("d8f0ff"))
			_: image_at(o[1], o[2], o[3])

func draw_scene() -> void:
	var at := Vector2(40, 184)
	var walk := minf(1.0, scene_t / 1.6)
	var sit := Vector2(204, 316)
	var people: Array = []
	if state == "intro":
		var p := Vector2(228, 244).lerp(Vector2(226, 310), walk)
		people = [[6, sit, "right", false], [200 + buyer, p, "down", walk < 1.0]]
	else:
		var p := Vector2(228, 316)
		var leaving := mood < 2 and scene_t > 3
		if mood == 2: p.y -= absf(sin(scene_t*8))*14
		elif mood == 0 and not leaving: p.x += sin(scene_t*30)*2
		if leaving: p.y -= (scene_t-3)*40
		people = [[6, sit, "right", false], [200 + buyer, p, "up" if leaving else "left", leaving]]
	draw_town(at, people)
	if mood == 2:
		for i in 6: draw_rect(Rect2(228 + sin(scene_t*3+i)*22, 280 + fmod(i*13 - scene_t*20, 30), 2, 2), Color("ffd850"))

func _draw() -> void:
	if state == "shore":
		var people: Array = walkers.filter(func(w): return not w.get("gone", false)).map(func(w): return [w.c, w.p, w.d, w.v != Vector2.ZERO])
		people.append([6, hpos, hdir, hstep > 0])
		draw_town(hub_cam(), people)
		draw_set_transform(Vector2.ZERO)
		return
	if state == "boss":
		fight.draw_world(self)
		draw_set_transform(Vector2.ZERO)
		return
	if state == "inside":
		draw_room()
		draw_set_transform(Vector2.ZERO)
		return
	if state in ["intro","outro"]:
		draw_scene()
		draw_set_transform(Vector2.ZERO)
		return
	var diving := state == "dive" or state == "pause"
	var c := cam() if diving else Vector2(80, 60 + (sin(t*0.15)+1) * 90)
	if state in ["sort","shop","log","summary","aqua","treats","decor"]: c = Vector2(80, -112)
	draw_set_transform(-c)
	if c.y < 0:
		draw_rect(Rect2(0, c.y, WW, -c.y), Color("7ec8e8"))
		draw_circle(Vector2(c.x+260, c.y+30), 12, Color("fff2a0"))
		for i in 5:
			var cx := fmod(i*97 + t*4, WW+60) - 40
			draw_rect(Rect2(cx, c.y+20+i*9%40, 30, 6), Color.WHITE)
			draw_rect(Rect2(cx+6, c.y+16+i*9%40, 16, 4), Color.WHITE)
	for i in chunks.size(): draw_texture(chunks[i], Vector2(0, i * CHUNK))
	for x in range(0, WW, 16):
		draw_rect(Rect2(x, sin(t*2 + x*0.05)*2 - 2, 14, 3), Color("d8f4ff"))
	# boat
	var by := sin(t*2)*1.5
	draw_rect(Rect2(WW/2.0-30, by-10, 60, 10), INK)
	draw_rect(Rect2(WW/2.0-28, by-9, 56, 7), Color("9a5c34"))
	draw_rect(Rect2(WW/2.0-2, by-34, 3, 24), Color("6b3f22"))
	draw_rect(Rect2(WW/2.0+1, by-33, 14, 9), Color("d8502c"))
	if not diving:
		draw_set_transform(Vector2.ZERO)
		return
	for i in items:
		if i.memory:
			var r: float = 4 + sin(t*4)
			draw_circle(i.p, r+3, Color(0.6,1,1,0.3))
			draw_circle(i.p, r, Color("c8fffa"))
		else:
			var tx: Texture2D = tex["lump%d" % i.s]
			draw_texture(tx, i.p - tx.get_size()/2)
	for f in fish:
		var ft: Texture2D = tex["f%d" % f.k]
		var big := 1.8 if puffed(f) else 1.0
		draw_set_transform(f.p.round() - c, 0, Vector2(big if f.v.x >= 0 else -big, big))
		var faint: bool = f.k == 6 and not lit_by_lamp(f.p)   # ghost fish fades in the dark
		draw_texture(ft, -ft.get_size()/2, Color(1, 1, 1, 0.25 if faint else 1.0))
	draw_set_transform(-c)
	if event == 1:
		for i in 40: draw_rect(Rect2(fmod(i*73.0, WW), fmod(i*131.0 + t*12, maxf(depth, pos.y + 100)), 2, 2), Color("ffd850"))
	for b in bubbles: draw_rect(Rect2(b, Vector2(2,2)), Color(0.8,0.95,1,0.6))
	var frac := float(load_weight()) / capacity()
	var rc := Color("e8d090") if frac < 0.6 else (Color("ffb020") if frac < 0.85 else Color("ff4040"))
	if rope.size() > 1:
		draw_polyline(PackedVector2Array(rope + [pos]), rc, 1.0)
	if haul.size() > 0:
		var bag := pos - face*16 + Vector2(0, 8)
		draw_line(pos, bag, rc, 1.0)
		var rad: float = 4 + mini(haul.size(), 12) * 0.6
		draw_circle(bag, rad, Color(0.35,0.28,0.2,0.9))
		draw_arc(bag, rad, 0, TAU, 12, rc, 1.0)
	var dt: Texture2D = tex["diver%d" % (int(t*(8 if vel.length() > 10 else 2)) % 2)]
	draw_set_transform(pos.round() - c, 0, Vector2(-1 if face.x < -0.1 else 1, 1))
	draw_texture(dt, -dt.get_size()/2, Color(1,0.4,0.4) if hurt > 0 else Color.WHITE)
	for e in enemies:
		draw_set_transform(e.p.round() - c, 0, Vector2(-1 if e.p.x > pos.x else 1, 1))
		BOSS.critter(self, ["finling","eelet","lantern","sharkling"][e.k], Vector2.ZERO, [6.0,8.0,9.0,13.0][e.k], t, e.flash > 0)
	draw_set_transform(-c)
	for s in shots: draw_line(s.p, s.p - s.v.normalized()*5, Color("fff6a8"), 1.5)
	draw_set_transform(Vector2.ZERO)

# ---------- hud ----------
func text(s: String, x: float, y: float, c := Color.WHITE, k := 1, center := false) -> void:
	if center: x -= (s.length()*4 - 1) * k / 2.0
	x = roundf(x)
	for pass_ in 2:
		var cx := x
		for ch in s:
			if FONT.has(ch):
				for row in 5:
					var bits := int(FONT[ch][row])
					for col in 3:
						if bits & (4 >> col):
							hud.draw_rect(Rect2(cx + col*k + (1-pass_), y + row*k + (1-pass_), k, k), INK if pass_ == 0 else c)
			cx += 4*k

func para(s: String, x: float, y: float, chars: int, c := Color.WHITE) -> void:
	var line := ""
	for word in s.split(" "):
		if line.length() + word.length() + 1 > chars:
			text(line, x, y, c, 1, true)
			y += 8
			line = ""
		line += ("" if line == "" else " ") + word
	text(line, x, y, c, 1, true)

func panel(r: Rect2, c := Color("2a3350")) -> void:
	hud.draw_rect(r.grow(2), INK)
	hud.draw_rect(r, Color("8a7048"))
	hud.draw_rect(r.grow(-2), c)

func btn(r: Rect2, label: String, action: Callable, on := false) -> void:
	var f := buttons.size() == focus and last_input != "touch" and (state != "sort" or last_input == "pad")
	panel(r, Color("7a5a2a") if on else (Color("4a5a8a") if f else Color("2a3350")))
	text(label, r.get_center().x, r.get_center().y - 2, Color("ffe060") if f or on else Color.WHITE, 1, true)
	buttons.append({"r":r, "a":action})

func logo(y: float) -> void:
	var bob := sin(t*1.5)*1.5
	text("LAMPLIGHT", 160, y+bob+2, Color("7a3c12"), 5, true)
	text("LAMPLIGHT", 160, y+bob, Color("ffd850"), 5, true)
	text("DEEP", 160, y+31+bob+2, Color("16486c"), 6, true)
	text("DEEP", 160, y+31+bob, Color("84e4f0"), 6, true)

func pad_name(b: int) -> String:
	var n := {0:"A",1:"B",2:"X",3:"Y",4:"BACK",6:"START",7:"L3",8:"R3",9:"LB",10:"RB",11:"D-UP",12:"D-DOWN",13:"D-LEFT",14:"D-RIGHT"}
	return n.get(b, "B%d" % b)

func bubble(s: String, x: float) -> void:
	voice(s, 330.0 + (s.length() % 7) * 45.0)
	var left := clampf(x - 70, 4, W - 144)
	panel(Rect2(left, 40, 140, 28), Color("1a2038"))
	para(s, left + 70, 47, 32)

func bar(x: float, y: float, f: float, c: Color) -> void:
	hud.draw_rect(Rect2(x-1, y-1, 62, 7), INK)
	hud.draw_rect(Rect2(x, y, 60*clampf(f,0,1), 5), c)

func draw_hud() -> void:
	buttons.clear()
	draw_screen()
	if save.tut >= 0: draw_tutorial()
	var off := cam() if state == "dive" else Vector2.ZERO
	if last_input == "touch" and (state in ["dive","shore","inside"] or state == "boss" and fight.phase == "fight"):
		var centre := touch_from if touch_move >= 0 else Vector2(44, 136)
		hud.draw_circle(centre, 22, Color(1, 1, 1, 0.12))
		hud.draw_arc(centre, 22, 0, TAU, 32, Color(1, 1, 1, 0.55), 1.5)
		hud.draw_circle(centre + (touch_vec.limit_length(18) if touch_move >= 0 else Vector2.ZERO), 9, Color(1, 1, 1, 0.7))
	for p in sparks: hud.draw_rect(Rect2((p.p - off).round(), Vector2(2,2)), p.c)
	for p in pops: text(p.s, p.p.x - off.x, p.p.y - off.y, p.c, 1, true)

func draw_screen() -> void:
	match state:
		"boss":
			fight.draw_top(hud)
			var w: Dictionary = fight.words
			text("%s %d" % [w.health, maxi(0, ceili(fight.health()))], 6, 5, Color("80e0ff"))
			bar(6, 13, clampf(fight.health() / fight.max_health(), 0, 1), Color("80e0ff"))
			text("%s %d/%d" % [w.bar, fight.rope, fight.need], 268, 5, Color("e8c275"))
			bar(272, 13, float(fight.rope) / fight.need, Color("e8c275"))
			if msg_t > 0:
				hud.draw_rect(Rect2(0, 20, W, 10), Color(0.04, 0.07, 0.13, 0.8))
				text(msg, 160, 22, Color("ffe060"), 1, true)
			if fight.phase == "you":
				hud.draw_rect(Rect2(0, 36, W, 110), Color(0, 0, 0, 0.55))
				text("PICK A REWARD!", 160, 44, Color("ffe060"), 1, true)
				var cards := [["lamp", w.slow, "SLOW FOES"], ["haul", w.fast, "+1 SHOT" if fight.flies() else "+REACH"], ["power", "POWER", "+1 DAMAGE"], ["breathe", w.rest, "HEAL 15"]]
				for i in cards.size():
					var r := Rect2(8 + i * 78, 58, 70, 62)
					btn(r, cards[i][1], fight.choose.bind(cards[i][0]))
					text(cards[i][2], r.get_center().x, r.end.y - 14, Color("80e0ff"), 1, true)
				btn(Rect2(130,128,60,13), w.quit, boss_flee)
			elif fight.paused:
				text("PAUSED (ESC)", 160, 80, Color.WHITE, 1, true)
				btn(Rect2(130,100,60,15), w.quit, boss_flee)
			elif fight.phase == "fight":
				text("THE BOSS IS HERE!" if fight.arrived() else "SURVIVE THE WAVE, GRAB THE GEMS", 160, 160, Color.WHITE, 1, true)
		"menu":
			logo(9)
			btn(Rect2(110,80,100,14), "PLAY" if save.dives == 0 else "CONTINUE", func():
				if save.seen: set_state("shore")
				else:
					story = "THE SEA TOOK YOUR TOWN IN ONE NIGHT. YOU HAVE A LAMP, A ROPE NET AND AN OLD SPEARGUN. DIVE, BRING UP WHAT YOU CAN, AND FIND OUT WHY IT SANK."
					story_next = "shore"
					save.seen = true
					set_state("story"))
			btn(Rect2(110,97,100,14), "HOW TO PLAY", func(): set_state("help"))
			btn(Rect2(110,114,100,14), "OPTIONS", func(): set_state("options"))
			btn(Rect2(110,131,100,14), "CREDITS", func(): set_state("credits"))
			if not OS.has_feature("web"): btn(Rect2(110,148,100,14), "QUIT", func(): get_tree().quit())
		"story":
			panel(Rect2(40,40,240,90))
			text("A MEMORY" if save.dives > 0 else "THE DROWNED TOWN", 160, 50, Color("ffd850"), 1, true)
			para(story, 160, 66, 52)
			voice(story, 300.0)
			btn(Rect2(130,112,60,13), "NEXT", func():
				if story_next == "outro": outro(after_memory)
				else: set_state(story_next))
		"help":
			panel(Rect2(14,12,292,156))
			var lines := ["SWIM DOWN AND CIRCLE FINDS WITH YOUR NET.","TOO HEAVY? PRESS CUT FAST OR SINK.","SWIM UP TO THE TOP TO KEEP YOUR HAUL.","YOUR GUN ONLY SHOOTS WHAT THE LAMP SHOWS.","ON SHORE: RINSE, THEN PICK A CRATE.","TREASURE, SCRAP OR JUNK. LEARN THE CLUES!","NET THE BUYER'S GLOWING FISH. CATCH 3+ FOR A COMBO.","PC: WASD SWIM, MOUSE AIMS THE LAMP","CLICK/SPACE: NET  SHIFT: LONG NET  C: CUT","PAD: A NET, RT LONG NET, B CUT","PHONE: DRAG TO SWIM, NET IS ALWAYS OUT"]
			for i in lines.size(): text(lines[i], 160, 20+i*11, Color.WHITE, 1, true)
			btn(Rect2(90,148,60,13), "BACK", func(): set_state("menu"))
			btn(Rect2(160,148,80,13), "TUTORIAL", func():
				save.tut = 0
				save.seen = true
				set_state("shore"))
		"credits":
			panel(Rect2(50,30,220,120))
			var lines := ["LAMPLIGHT DEEP","","GAME IDEA AND DIRECTION: JRJOPHY","CODE, ART AND MUSIC: CLAUDE","MADE WITH GODOT ENGINE (MIT LICENCE)","(C) 2014-PRESENT GODOT CONTRIBUTORS"]
			for i in lines.size(): text(lines[i], 160, 42+i*12, Color("ffd850") if i == 0 else Color.WHITE, 1, true)
			btn(Rect2(130,128,60,13), "BACK", func(): set_state("menu"))
		"options":
			panel(Rect2(10,6,300,168))
			text("OPTIONS", 160, 11, Color("ffd850"), 2, true)
			btn(Rect2(214,25,86,13), "SENS: %d%%" % int(round(save.sens*100)), func():
				save.sens = 0.5 if save.sens > 1.95 else save.sens + 0.25
				write_save())
			for i in 2:
				var k: String = ["music","sfx"][i]
				btn(Rect2(20+i*97,25,90,13), "%s: %d%%" % [k.to_upper(), int(round(save[k]*100))], func():
					save[k] = 0.0 if save[k] > 0.95 else minf(1.0, save[k] + 0.1)
					set_music()
					play("coin")
					write_save())
			if last_input == "touch":
				text("TOUCH: DRAG TO SWIM. NET IS AUTOMATIC.", 160, 80, Color.WHITE, 1, true)
			else:
				text("SELECT A CONTROL, THEN PRESS THE NEW ONE", 160, 43, Color("a8c0e0"), 1, true)
				for i in ACTIONS.size():
					var y := 52 + i*14
					text(ACTIONS[i].to_upper(), 40, y+4)
					btn(Rect2(90,y,100,11), "..." if rebinding == i and not rebind_pad else OS.get_keycode_string(save.keys[i]).to_upper(), func(): rebinding = i; rebind_pad = false)
					btn(Rect2(198,y,90,11), "..." if rebinding == i and rebind_pad else "PAD " + pad_name(save.pad[i]), func(): rebinding = i; rebind_pad = true)
			btn(Rect2(17,155,68,13), "FULLSCREEN", func():
				var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN))
			btn(Rect2(90,155,68,13), "RESET KEYS", func():
				save.keys = DEF_KEYS.duplicate()
				save.pad = DEF_PAD.duplicate()
				write_save())
			btn(Rect2(163,155,68,13), "VIBE: %s" % ("ON" if save.vib else "OFF"), func():
				save.vib = 1 - save.vib
				rumble(0.6, 0.6, 0.3)
				write_save())
			btn(Rect2(236,155,68,13), "BACK", func(): set_state("menu"))
		"inside":
			text(SPOTS[room][1], 160, 7, Color("ffd850"), 2, true)
			var keeper: String = {0:KEEPERS[0], 1:KEEPERS[1], 2:KEEPERS[2], 3:"KEEPER NEMI", 4:"LIBRARIAN ORLA", 5:"BAKER ANA", 6:"MADAME VELL", 8:"CARPENTER JOSS", 9:"MARA", 10:"TOM", 12:"SOWER WREN", 13:"DEALER HOB", 14:"SMITH AGNA", 15:"BUTCHER ROLF", 16:"CARPENTER ODA", 17:"MILLER BRAM"}.get(SPOTS[room][2], "")
			if keeper != "": text(keeper, 160, 86, Color.WHITE, 1, true)
			text("COINS %d" % save.coins, 4, 4)
			btn(Rect2(276,4,40,13), "EXIT", leave)
			if room_action() != "": btn(Rect2(100,146,120,16), room_action(), use_room)
			if msg_t > 0:
				panel(Rect2(20,100,280,13), Color("1a2038"))
				text(msg, 160, 104, Color("ffe060"), 1, true)
			if SPOTS[room][2] == 6 and msg_t <= 0: text("ONE-DIVE LUCKY THINGS SOLD HERE", 160, 24, Color.WHITE, 1, true)
			text("WALK DOWN THROUGH THE DOOR TO LEAVE", 160, 172, Color("a8c0e0"), 1, true)
		"treats", "decor":
			panel(Rect2(30,8,260,164))
			text("%s   COINS %d" % [SPOTS[room][1], save.coins], 160, 14, Color("ffd850"), 1, true)
			if state == "treats":
				var list: Array = TREATS[SPOTS[room][2]]
				for i in list.size():
					var it: Array = list[i]
					btn(Rect2(44,28+i*24,232,20), "%s  %s  %s" % [it[1], it[3], "HAVE" if save[it[0]] else "$%d" % it[2]], buy_treat.bind(it))
			else:
				for i in DECOR.size():
					btn(Rect2(44,26+i*16,232,13), "%s  %s" % [DECOR[i][0], "OWNED" if i in save.decor else "$%d" % DECOR[i][1]], buy_decor.bind(i))
			if msg_t > 0: text(msg, 160, 141, Color("ffe060"), 1, true)
			btn(Rect2(130,152,60,13), "BACK", func(): set_state("inside"))
		"shore":
			var at := hub_cam()
			var dusk := night()
			hud.draw_rect(Rect2(0, 0, W, H), Color(0.04, 0.05, 0.22, 0.6 * dusk))
			for p in LAMPS:
				var head: Vector2 = p - at + Vector2(4, -25)
				for k in 5: hud.draw_circle(p - at + Vector2(3, 2), 12 + k*9, Color(1.0, 0.82, 0.45, 0.085 * dusk))
				for k in 4: hud.draw_circle(head, 4 + k*5, Color(1.0, 0.9, 0.6, (0.04 + 0.34 * dusk) / (k + 1)))
			for spot in SPOTS:
				if spot[2] == -1: continue
				var sp: Vector2 = spot[0] - at + Vector2(0, -46)
				if Rect2(20, 26, 280, 150).has_point(sp): text(spot[1], sp.x, sp.y, Color("ffe060"), 1, true)
			if show_goal: text("%s %d/%d" % [title(save.level), save.progress, target()], 200, 7, Color("ffd850"), 1, true)
			btn(Rect2(276,4,40,13), "MENU", func(): set_state("menu"))
			for w in walkers:
				if not w.get("gone", false) and w.p.distance_to(hpos) < 26: bubble(VILLAGERS[w.line], w.p.x - at.x)
			var secret = near_secret()
			var spot = near_spot()
			if secret != null: btn(Rect2(110,142,100,16), "SEARCH", interact)
			elif spot != null:
				var words: String = ("PRESS X TO DIVE" if last_input != "touch" else "DIVE") if spot[2] == -1 else ("KNOCK" if spot[2] == 11 else "ENTER " + spot[1])
				btn(Rect2(100,142,120,16), words, interact)
			if msg_t > 0:
				panel(Rect2(20,30,280,13), Color("1a2038"))
				text(msg, 160, 34, Color("ffe060"), 1, true)
			if last_input == "touch": text("DRAG TO WALK", 160, 168, Color.WHITE, 1, true)
			elif not thumbs: text("WALK: WASD OR STICK (RUN: SHIFT / LT)    ENTER: SPACE OR A", 160, 168, Color.WHITE, 1, true)
		"intro":
			var who: String = BUYERS[buyer]
			if scene_t > 1.6:
				panel(Rect2(30,12,260,52))
				text(who, 160, 17, Color("ffd850"), 1, true)
				para("MORNING, DIVER! GOT A MOMENT? I NEED FISH TODAY." if page == 0 else "BRING ME %s. ALL OF IT PAYS %d. THEY WILL GLOW FOR YOU." % [list_text(), daily_pay()], 160, 28, 58)
				voice("ASK%d %d" % [buyer, page], 300.0 + buyer * 55.0)
				btn(Rect2(130,68,60,13), "NEXT" if page == 0 else "DIVE!", func():
					if page == 0: page = 1
					else: start_dive())
		"outro":
			panel(Rect2(30,12,260,52))
			text(BUYERS[buyer], 160, 17, Color("ffd850"), 1, true)
			para(["WHAT IS THIS?! #$*@&! YOU CALL THAT FISHING? *#@$!","OKAY. HALF IS HALF. BYE.","YES YES YES! EVERY SINGLE ONE! HAPPY HAPPY HAPPY!"][mood], 160, 28, 58)
			voice(["WHAT IS THIS YOU CALL THAT FISHING", "OKAY HALF IS HALF BYE", "YES YES YES EVERY SINGLE ONE HAPPY HAPPY"][mood], 300.0 + buyer * 55.0)
			text("YOU EARNED %d" % pay, 160, 54, Color("ffe060"), 1, true)
			btn(Rect2(130,68,60,13), "OK", func():
				set_state(after_outro))
		"shop":
			panel(Rect2(6,4,308,172))
			text("%s   COINS %d" % [KEEPERS[shop_id], save.coins], 160, 9, Color("ffd850"), 1, true)
			hud.draw_texture_rect(tex["man%d" % shop_id], Rect2(16,18,28,32), false)
			panel(Rect2(52,20,254,28), Color("1a2038"))
			para(shop_line, 179, 27, 58)
			voice(shop_line, 240.0 + shop_id * 60.0)
			var row := 0
			for i in UPS.size():
				if not UPS[i][0] in [["dmg","rate","range"],["net","bag"],["tank","fins","lamp"]][shop_id]: continue
				var u = UPS[i]
				var full: bool = save[u[0]] >= u[3]
				btn(Rect2(14,56+row*22,142,18), "%s %d  %s" % [u[1], save[u[0]], "MAX" if full else "$%d" % up_price(i)], buy.bind(i))
				row += 1
			if shop_id == 0:
				for i in GUNS.size():
					var own: bool = i in save.guns
					btn(Rect2(164,56+i*22,142,18), "%s %s" % [GUNS[i][0], ("" if own else "$%d" % GUNS[i][1])], gun_button.bind(i), save.gun == i)
			btn(Rect2(196,156,80,14), "BACK", func(): set_state("inside"))
		"aqua":
			panel(Rect2(6,4,308,172), Color("14466a"))
			text("AQUARIUM  %d/%d" % [save.aqua.size(), FISH.size()], 160, 9, Color("ffd850"), 1, true)
			for i in FISH.size():
				var at := Vector2(50 + (i%4)*72, 46 + (i/4)*56)
				if i in save.aqua:
					var ft: Texture2D = tex["f%d" % i]
					var sway := Vector2(sin(t + i*2)*10, sin(t*2 + i)*3)
					hud.draw_texture_rect(ft, Rect2((at + sway - ft.get_size()).round(), ft.get_size()*2), false)
					text(FISH[i][0], at.x, at.y+18, Color.WHITE, 1, true)
				else:
					text("? ? ?", at.x, at.y, Color("70a0c0"), 1, true)
			btn(Rect2(130,157,60,13), "BACK", func(): set_state("inside"))
		"log":
			panel(Rect2(6,4,308,172))
			text("LOGBOOK  %d/%d" % [save.log.size(), KINDS.size()], 160, 9, Color("ffd850"), 1, true)
			for i in KINDS.size():
				var x := 14 + (i/10)*150
				var y := 20 + (i%10)*13
				if i in save.log:
					hud.draw_texture(tex["k%d" % i], Vector2(x, y-2))
					text("%s - %s %d" % [KINDS[i][0], ["TREAS","SCRAP","JUNK"][KINDS[i][1]], KINDS[i][2]], x+14, y+1)
				else:
					text("? ? ?", x+14, y+1, Color("70809a"))
			btn(Rect2(130,157,60,13), "BACK", func(): set_state("inside"))
		"sort":
			panel(Rect2(8,4,304,172))
			text("SORT YOUR HAUL    COINS %d" % save.coins, 160, 9, Color("ffd850"), 1, true)
			var first: int = (sel/12)*12
			for n in range(first, mini(first+12, haul.size())):
				var i = haul[n]
				var r := Rect2(14 + ((n-first)%4)*26, 20 + ((n-first)/4)*26, 22, 22)
				panel(r, Color("7a5a2a") if n == sel else Color("2a3350"))
				if last_input == "pad" and buttons.size() == focus: hud.draw_rect(r, Color("ffe060"), false, 1)
				var tx: Texture2D = tex["k%d" % i.k] if i.has("clean") else tex["lump%d" % i.s]
				hud.draw_texture(tx, (r.get_center() - tx.get_size()/2).round())
				buttons.append({"r":r, "a":func(): sel = n})
			var it = haul[sel]
			panel(Rect2(122,20,184,74), Color("1a2038"))
			var big: Texture2D = tex["k%d" % it.k] if it.has("clean") else tex["lump%d" % it.s]
			hud.draw_texture_rect(big, Rect2(Vector2(214,37) - big.get_size(), big.get_size()*2), false)
			if it.has("chest"):
				text("SEALED TIGHT! CRACK IT %d MORE." % (3 - it.hits), 214, 58, Color("ffe060"), 1, true)
				btn(Rect2(184,72,60,14), "CRACK", crack)
			elif it.has("clean"):
				text(KINDS[it.k][0] if it.k in save.log else "UNKNOWN FIND", 214, 52, Color("ffe060"), 1, true)
				para(KINDS[it.k][5], 214, 62, 42)
				text("WEIGHT %d" % KINDS[it.k][3], 214, 84, Color("a8c0e0"), 1, true)
			else:
				text("CRUSTED. RINSE IT TO SEE.", 214, 58, Color.WHITE, 1, true)
				btn(Rect2(179,72,70,14), "RINSE ALL", rinse)
			for c in 3:
				btn(Rect2(14+c*98,112,92,34), ["TREASURE","SCRAP","JUNK"][c], drop_in.bind(c), crate == c and last_input in ["key","mouse"])
			if msg_t > 0: text(msg, 160, 101, Color("ffe060"), 1, true)
			var hint: String = {"touch":"TAP A FIND, RINSE, TAP A CRATE","pad":"STICK/D-PAD MOVE   A SELECT   X RINSE"}.get(last_input, "Q/E FIND  R RINSE  A/D CRATE  SPACE DROP")
			text(hint, 160, 160, Color("a8c0e0"), 1, true)
		"summary":
			panel(Rect2(50,45,220,80))
			para(result, 160, 60, 48, Color("ffd850"))
			text("GOAL %d/%d   COINS %d" % [save.progress, target(), save.coins], 160, 82, Color.WHITE, 1, true)
			text(next_line(), 160, 91, Color("80e8a0"), 1, true)
			btn(Rect2(120,100,80,15), "CONTINUE", func(): set_state("shore"))
		"dive", "pause":
			text("AIR", 4, 4)
			bar(20, 4, air/max_air(), Color("40d8f0") if air > 12 or int(t*4)%2 == 0 else Color("ff4040"))
			text("%dS" % int(ceil(air)), 84, 4)
			var w := load_weight()
			text("NET", 4, 13)
			bar(20, 13, float(w)/capacity(), Color("e8c060") if w < capacity()*0.85 else Color("ff4040"))
			text("%d/%d" % [w, capacity()], 84, 13)
			text("%dM" % int(pos.y/8), 290, 4)
			var ly := 24
			var counts := {}
			if not wanted.is_empty():
				var full := quest_have() >= quest_need()
				text("DAILY LIMIT COMPLETE!" if full else "DAILY %d/%d" % [quest_have(), quest_need()], 200, 4, Color("80f080") if full else Color.WHITE, 1, true)
			text("GOAL %d/%d" % [save.progress, target()], 200, 12, Color("a8c0e0"), 1, true)
			for i in haul:
				if i.has("fish"): counts[i.fish] = counts.get(i.fish, 0) + 1
			for k in wanted:
				text("%s %d/%d" % [FISH[k][0], mini(counts.get(k, 0), wanted[k]), wanted[k]], 4, ly, Color("fff6a0"))
				ly += 8
			for g in sights:
				var gp: Vector2 = (g.p - cam()).round()
				for i in 9:
					var off := Vector2(sin(i*2.3 + t*0.7)*80, cos(i*3.1 + t)*45)
					hud.draw_rect(Rect2(gp + off.round(), Vector2(2,2)), Color(g.c, 0.5 + 0.4*sin(t*4+i)))
			if old_best > 20:
				var bp: Vector2 = Vector2(WW/2.0 + 85, old_best * 8 - 16 + sin(t*2)*3) - cam()
				hud.draw_texture(tex.board, (bp - Vector2(15, 5)).round())
				if Rect2(-20, 0, 360, 180).has_point(bp): text("BEST %dM" % old_best, bp.x, bp.y, INK, 1, true)
			for p in pockets:
				var sp: Vector2 = (p - cam()).round()
				for i in 3: hud.draw_arc(sp + Vector2(sin(t*3+i*2)*4, -fmod(t*9+i*7, 20)+8), 2.5, 0, TAU, 8, Color(0.75,0.97,1,0.7), 1)
			var near = null
			for f in fish:
				if wanted.has(f.k) and counts.get(f.k, 0) < wanted[f.k] and (near == null or f.p.distance_to(pos) < near.p.distance_to(pos)): near = f
			if near != null and near.p.distance_to(pos) > 80:
				var a: float = (near.p - pos).angle()
				var tip := pos - cam() + Vector2.from_angle(a) * 46
				hud.draw_colored_polygon(PackedVector2Array([tip + Vector2.from_angle(a)*7, tip + Vector2.from_angle(a+2.4)*5, tip + Vector2.from_angle(a-2.4)*5]), Color("ffe060"))
			for f in fish:
				if wanted.has(f.k) and counts.get(f.k, 0) < wanted[f.k] and f.p.distance_to(pos) < 100:
					hud.draw_circle((f.p - cam()).round(), 9, Color(1,0.95,0.55,0.22 + 0.1*sin(t*6)))
					var ft: Texture2D = tex["f%d" % f.k]
					var sz: Vector2 = ft.get_size() * (1.8 if puffed(f) else 1.0)
					hud.draw_texture_rect(ft, Rect2((f.p - cam() - sz/2).round(), sz), false, Color(1,1,0.7))
			if msg_t > 0 and save.tut < 0: text(msg, 160, 44, Color("ffe060"), 1, true)
			if pos.y < 90 and haul.size() > 0: text("SWIM UP TO SURFACE", 160, 40, Color.WHITE, 1, true)
			if overload > 0:
				text("TOO HEAVY!", 160, 60, Color("ff4040"), 3, true)
				btn(Rect2(130,82,60,20), "CUT!", cut)
			if last_input == "touch" and state == "dive":
				hud.draw_circle(Vector2(285,145), 20, Color(1,0.85,0.4,0.6 if touch_long >= 0 else 0.3))
				text("LONG", 285, 143, Color.WHITE, 1, true)
				panel(Rect2(285,20,26,12))
				text("II", 298, 23, Color.WHITE, 1, true)
				if haul.size() > 0:
					hud.draw_circle(Vector2(246,158), 13, Color(1,0.3,0.3,0.4))
					text("CUT", 246, 156, Color.WHITE, 1, true)
			if state == "pause":
				panel(Rect2(100,50,120,70))
				text("PAUSED", 160, 57, Color("ffd850"), 2, true)
				btn(Rect2(115,76,90,14), "RESUME", func(): set_state("dive"))
				btn(Rect2(115,96,90,14), "GIVE UP DIVE", fail.bind("YOU LEFT THE DIVE. HAUL LOST."))

# ---------- input ----------
func press(p: Vector2) -> bool:
	for i in buttons.size():
		if buttons[i].r.has_point(p):
			focus = i
			play("click")
			buttons[i].a.call()
			return true
	return false

func move_focus(d: Vector2) -> void:
	if buttons.is_empty(): return
	focus = clampi(focus, 0, buttons.size()-1)
	var from: Vector2 = buttons[focus].r.get_center()
	var best := -1
	var score := 1e9
	for i in buttons.size():
		var v: Vector2 = buttons[i].r.get_center() - from
		var along := v.dot(d)
		if along > 1:
			var s := along + absf(v.dot(d.orthogonal())) * 2
			if s < score:
				score = s
				best = i
	if best >= 0:
		focus = best
		play("click")

func nav(d: Vector2) -> void:
	if state == "sort" and last_input != "pad":
		if d.x != 0: crate = wrapi(crate + int(d.x), 0, 3)
		elif haul.size() > 0: sel = wrapi(sel + int(d.y), 0, haul.size())
		play("click")
	else:
		move_focus(d)

func accept() -> void:
	if state == "sort" and last_input != "pad": drop_in(crate)
	elif focus < buttons.size():
		play("click")
		buttons[focus].a.call()

func back() -> void:
	match state:
		"dive": set_state("pause")
		"boss": fight.paused = not fight.paused
		"pause": set_state("dive")
		"options","credits","help": set_state("menu")
		"shop","log","aqua","treats","decor": set_state("inside")
		"inside": leave()
		"shore": set_state("menu")

var stick_held := [false, false]
var nav_at := 0

func _input(ev: InputEvent) -> void:
	if ev is InputEventKey or ev is InputEventJoypadButton:
		if rebinding >= 0 and ev.pressed:
			var is_pad := ev is InputEventJoypadButton
			if is_pad == rebind_pad:
				if is_pad: save.pad[rebinding] = ev.button_index
				else: save.keys[rebinding] = ev.physical_keycode
				write_save()
			rebinding = -1
			return
	if ev is InputEventScreenTouch or ev is InputEventScreenDrag:
		last_input = "touch"
		if state in ["dive","shore","inside","boss"]: dive_touch(ev)
	elif ev is InputEventMouseButton and ev.device != InputEvent.DEVICE_ID_EMULATION:
		last_input = "mouse"
		mouse_aim = true
		if ev.button_index == MOUSE_BUTTON_LEFT:
			if ev.pressed: mouse_net = not press(ev.position) and state == "dive"
			else: mouse_net = false
		elif ev.button_index == MOUSE_BUTTON_RIGHT: mouse_net = ev.pressed and state == "dive"
	elif ev is InputEventMouseMotion and ev.device != InputEvent.DEVICE_ID_EMULATION:
		mouse_aim = true
		last_input = "mouse"
	elif ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed and state != "dive":
		press(ev.position)
	elif ev is InputEventKey and ev.pressed and not ev.echo:
		last_input = "key"
		var k: int = ev.physical_keycode
		if k == save.keys[6] or k == KEY_ESCAPE: back()
		elif state == "dive":
			if k == save.keys[5]: cut()
			elif k == KEY_T: tut_set(-1)
		elif state == "inside":
			if k in [KEY_SPACE, KEY_ENTER, KEY_E, KEY_X]: use_room()
		elif state == "shore":
			if k in [KEY_SPACE, KEY_ENTER, KEY_E] or (k == KEY_X and near_spot() != null): interact()
		elif state == "sort" and k in [KEY_Q, KEY_W, KEY_UP]: nav(Vector2.UP)
		elif state == "sort" and k in [KEY_E, KEY_S, KEY_DOWN]: nav(Vector2.DOWN)
		elif state == "sort" and k == KEY_R: rinse()
		elif k in [save.keys[0], KEY_UP]: nav(Vector2.UP)
		elif k in [save.keys[1], KEY_DOWN]: nav(Vector2.DOWN)
		elif k in [save.keys[2], KEY_LEFT]: nav(Vector2.LEFT)
		elif k in [save.keys[3], KEY_RIGHT]: nav(Vector2.RIGHT)
		elif k in [KEY_SPACE, KEY_ENTER]: accept()
	elif ev is InputEventJoypadButton and ev.pressed:
		last_input = "pad"
		mouse_aim = false
		var b: int = ev.button_index
		if b == save.pad[6]: back()
		elif state == "dive":
			if b == save.pad[5]: cut()
			elif b == JOY_BUTTON_BACK: tut_set(-1)
		elif state == "inside":
			if b in [JOY_BUTTON_A, JOY_BUTTON_X]: use_room()
			elif b == JOY_BUTTON_B: leave()
		elif state == "shore":
			if b == JOY_BUTTON_A or (b == JOY_BUTTON_X and near_spot() != null): interact()
			elif b == JOY_BUTTON_B: back()
		elif b == JOY_BUTTON_A: accept()
		elif b == JOY_BUTTON_B: back()
		elif state == "sort" and b == JOY_BUTTON_X: rinse()
		elif state == "sort" and b == JOY_BUTTON_LEFT_SHOULDER: nav(Vector2.UP)
		elif state == "sort" and b == JOY_BUTTON_RIGHT_SHOULDER: nav(Vector2.DOWN)
		elif b >= JOY_BUTTON_DPAD_UP and b <= JOY_BUTTON_DPAD_RIGHT and Time.get_ticks_msec() - nav_at > 180:
			nav_at = Time.get_ticks_msec()
			nav([Vector2.UP,Vector2.DOWN,Vector2.LEFT,Vector2.RIGHT][b - JOY_BUTTON_DPAD_UP])
	elif ev is InputEventJoypadMotion and not state in ["dive","shore","inside"] and ev.axis <= JOY_AXIS_LEFT_Y:
		if absf(ev.axis_value) > 0.6 and not stick_held[ev.axis] and Time.get_ticks_msec() - nav_at > 250:
			stick_held[ev.axis] = true
			nav_at = Time.get_ticks_msec()
			last_input = "pad"
			nav(Vector2(signf(ev.axis_value), 0) if ev.axis == JOY_AXIS_LEFT_X else Vector2(0, signf(ev.axis_value)))
		elif absf(ev.axis_value) < 0.3:
			stick_held[ev.axis] = false

func dive_touch(ev: InputEvent) -> void:
	var p: Vector2 = ev.position
	if ev is InputEventScreenDrag:
		if ev.index == touch_move: touch_vec = p - touch_from
	elif ev.pressed and state in ["shore","inside","boss"]:
		touch_move = ev.index
		touch_from = p
		touch_vec = Vector2.ZERO
	elif ev.pressed:
		if save.tut >= 0 and tut_text() != "" and tut_rects()[1].grow(5).has_point(p): tut_set(-1)
		elif Rect2(278,14,42,24).has_point(p): set_state("pause")
		elif overload > 0 and Rect2(120,74,80,36).has_point(p): cut()
		elif p.distance_to(Vector2(285,145)) < 26: touch_long = ev.index
		elif p.distance_to(Vector2(246,158)) < 16: cut()
		else:
			touch_move = ev.index
			touch_from = p
			touch_vec = Vector2.ZERO
	else:
		if ev.index == touch_move: touch_move = -1
		if ev.index == touch_long: touch_long = -1

# ---------- checks ----------
func draw_probe(i: int) -> void:
	room = i
	queue_redraw()

func self_test() -> void:
	save.tut = -1
	var probe := "user://selftest.json"
	for n in 2: store_save(probe, {"n": n})
	var ok_save: bool = int(read_save(probe).n) == 1
	FileAccess.open(probe, FileAccess.WRITE).store_string('{"n": ')   # cut off mid-write
	ok_save = ok_save and int(read_save(probe).n) == 0
	store_save(probe, {"n": 2})   # the damaged file must not replace the good backup
	ok_save = ok_save and int(read_save(probe).n) == 2 and int(parsed(probe + ".bak").n) == 0
	DirAccess.remove_absolute(probe)
	ok_save = ok_save and has_save(probe) and int(read_save(probe).n) == 0
	DirAccess.remove_absolute(probe + ".bak")
	var sq: Array = []
	for p in [Vector2(0,0),Vector2(10,0),Vector2(20,0),Vector2(20,10),Vector2(20,20),Vector2(10,20),Vector2(0,20),Vector2(0,10),Vector2(0,2)]: sq.append(p)
	var ok := ok_save and find_loop(sq).size() > 2 and find_loop(sq.slice(0,6)).is_empty()
	ok = ok and payout(12,0) == 120 and payout(13,0) == 0 and payout(0,0) == 0 and payout(12,1) == 12 and payout(1,2) == 2
	start_dive()
	items = [{"p":Vector2(10,10),"k":12,"s":0,"memory":false}]
	catch_in(find_loop(sq))
	ok = ok and haul.size() == 1
	set_state("sort"); sel = 0; var before: int = save.coins; drop_in(0)
	ok = ok and save.coins == before + 120 and state == "summary"
	var kept: Array = save.log; save.log = [0,1,2,3]; before = save.coins
	ok = ok and log_find(3) == "" and log_find(4) != "" and save.coins == before + 50 and log_milestone() == 10
	save.log = kept
	start_dive(); air = 0.01; dive_step(0.05)
	ok = ok and state == "summary" and haul.is_empty()
	start_dive()
	for i in 12: haul.append({"k":9,"s":0,"memory":false})
	overload = 0.01; dive_step(0.05)
	ok = ok and state == "summary"
	# a later tutorial step must not switch off the air limit
	save.tut = 7; start_dive(); var a0 := air; dive_step(0.05)
	ok = ok and save.tut == -1 and air < a0
	# tutorial walks through every step
	save.tut = 0; set_state("shore"); start_dive(); tut_step()
	pos.y = 120; tut_step()
	haul.append({"k":0,"s":0,"memory":false}); tut_step()
	ok = ok and save.tut == 3 and enemies.size() == 1
	enemies.clear(); tut_step(); surface(); tut_step(); rinse(); tut_step()
	drop_in(1); tut_step(); set_state("shore"); tut_step(); set_state("shop"); tut_step(); set_state("shore"); tut_step()
	ok = ok and save.tut == -1
	# fish, combo, aquarium, customer pay
	start_dive()
	items = []
	event = 0   # black water triples the combo bonus
	fish = []
	for i in 3: add_fish(0, Vector2(10,10))
	save.aqua = []; wanted = {}
	catch_in(find_loop(sq))
	ok = ok and haul.size() == 3 and bonus == 15 + 3*3   # combo plus a perfect catch
	var coins0: int = save.coins
	save.level = 9; surface()
	ok = ok and save.coins == coins0 + 15 + 9 + 6*3 + 6 and save.aqua == [0] and state == "summary"
	# fish behaviour: puffer is safe while inflated, snapper bolts, lamp pulls and pushes
	start_dive(); items = []; fish = []; save.tut = -1; wanted = {}
	pos = Vector2(100, 200); face = Vector2.RIGHT
	add_fish(3, pos + Vector2(10, 0)); fish_step(0.05); haul.clear(); catch_in(PackedVector2Array([pos+Vector2(-40,-40), pos+Vector2(40,-40), pos+Vector2(40,40), pos+Vector2(-40,40)]))
	ok = ok and puffed(fish[0]) and haul.is_empty()
	for i in 50: fish_step(0.05)
	ok = ok and not puffed(fish[0])
	fish = []; add_fish(1, pos + Vector2(10, 0)); fish_step(0.05)
	ok = ok and fish[0].v.x > 80
	for k in [2, 6]:
		fish = []; add_fish(k, pos + Vector2(60, 0)); fish[0].v = Vector2.ZERO
		for i in 10: fish_step(0.05)
		ok = ok and (fish[0].p.x < 160 if k == 2 else fish[0].p.x > 160)
	for c in [[4,4,2],[2,4,1],[1,4,0]]:
		save.coins = 0
		settle(c[0], c[1])
		ok = ok and mood == c[2] and save.coins == [0, daily_pay()/2, daily_pay()][mood]
	go_dive(); ok = ok and state == "intro" and not wanted.is_empty()
	start_dive(); air = 0.01; dive_step(0.05)
	ok = ok and state == "outro" and mood == 0
	set_state("shore"); hpos = SPOTS[2][0]; interact()
	ok = ok and walkable(Vector2(240,368)) and walkable(Vector2(240,120)) and walkable(Vector2(80,55)) and not walkable(Vector2(80,90)) and not walkable(Vector2(100,370)) and not walkable(FOUNTAIN) and not walkable(LAMPS[0])
	ok = ok and state == "inside" and room == 2
	ipos = Vector2(160, 92); use_room()
	ok = ok and state == "shop" and shop_id == 0
	back(); ok = ok and state == "inside"; leave()
	ok = ok and walkable(Vector2(80,50)) and not walkable(Vector2(44,90)) and not walkable(Vector2(118,80))
	save.coins = 1000; save.decor = []; buy_decor(4); enter(8); ipos = Vector2(78, 100); save.clock = 0.0; use_room()
	ok = ok and save.decor == [4] and save.rested == 1 and night() < 0.5
	buy_treat(TREATS[5][2]); wanted = {}; start_dive()
	ok = ok and capacity() == 16 + save.bag * 5 + 6 and air == max_air() + 25 and save.cake == 0
	boost = {}
	for i in SPOTS.size():
		if SPOTS[i][2] in [-1, 11, 18, 19, 20]: continue
		enter(i); ipos = Vector2(78, 100) if SPOTS[i][2] == 7 else Vector2(160, 92); use_room(); draw_probe(i)
	save.eggs = []; save.coins = 0; hpos = EGGS[0][0]; set_state("shore"); interact(); interact()
	ok = ok and save.coins == 150 and save.eggs == [0]
	set_state("pause"); ok = ok and music.stream_paused
	set_state("shore"); ok = ok and not music.stream_paused
	# endless sea, air pockets, calm fish, one stick push is one menu step
	start_dive(); pos.y = 3000; air = 20; dive_step(0.05)
	for i in 8: dive_step(0.05)
	ok = ok and chunks.size() > 2 and pos.y > 2900
	pockets.append(pos); air = 20; dive_step(0.01)
	ok = ok and air > 30
	set_state("menu"); nav_at = -1000; focus = 0; buttons = [{"r":Rect2(0,0,10,10)},{"r":Rect2(0,20,10,10)},{"r":Rect2(0,40,10,10)}]
	for v in [[1,1.0],[0,0.0],[1,1.0],[0,0.1],[1,0.9]]:
		var ev := InputEventJoypadMotion.new(); ev.axis = v[0]; ev.axis_value = v[1]; _input(ev)
	ok = ok and focus == 1
	# rinse all, sealed hoard, depth record, landmarks
	wanted = {}; start_dive()
	haul = [{"k":0,"s":0,"memory":false},{"k":1,"s":0,"memory":false},{"k":12,"s":0,"memory":false,"chest":true,"hits":0}]
	set_state("sort"); rinse()
	ok = ok and haul[0].has("clean") and haul[1].has("clean") and not haul[2].has("clean")
	sel = 2; var c0: int = save.coins; crack(); drop_in(0); crack()
	ok = ok and haul.size() == 2 and save.coins > c0
	start_dive(); save.best = 0
	pos.y = 900; air = 30
	for i in 6: dive_step(0.05)
	ok = ok and save.best >= 110 and sights.size() > 0
	for e in range(1, 5):
		event = e
		make_world()
	event = 0
	# shark fight: knots win it, running out of air loses it
	wanted = {}; start_dive(); enemies = [{"p":pos,"k":3,"hp":30,"cool":0.0,"flash":0.0,"back":Vector2.ZERO,"guard":true}]
	save.tut = -1; enemy_step(0.01)
	ok = ok and state == "boss"
	var rich: int = save.coins
	fight.goons = [{"p":fight.p + Vector2(30, 0), "hp":1, "k":"puffer", "wait":0.0, "flash":0.0}]
	for i in 30: fight.step(0.01)
	ok = ok and fight.gems.size() + fight.xp > 0   # the gun kills and the kill pays
	fight.xp = fight.LEVEL - 1; fight.drop(fight.p); fight.step(0.01)
	ok = ok and fight.phase == "you"
	fight.choose("haul")
	ok = ok and fight.phase == "fight" and fight.extra == 1
	fight.hit(fight.need); fight.step(0.01)
	ok = ok and fight.phase == "won"
	for i in 40:
		if state == "boss": fight.step(0.05)
	ok = ok and state == "dive" and enemies.is_empty() and save.coins == rich + 200 + 100 * save.level
	boss_start({}); air = 0.0; fight.step(0.01)
	ok = ok and state != "boss" and state != "dive" and haul.is_empty()
	print("SELFTEST ", "PASS" if ok else "FAIL")
	get_tree().quit(0 if ok else 1)

func screenshots() -> void:
	save.seen = true
	save.tut = -1
	for s in ["boss","lunge"]:
		if s == "aqua": save.aqua = [0,1,2,3,4,6,7]
		if s == "shore":
			save.tut = -1
			hpos = Vector2(720, 130)
			save.clock = 0.0
		if s == "intro":
			make_list()
			page = 1
			scene_t = 2.0
		if s == "home":
			save.decor = [0,1,2,3,4,5,6]
			enter(8)
		if s == "bake": enter(6)
		if s == "shop": shop_line = GREET[0][0]
		if s == "boss":
			boss_demo()
			fight.elapsed = 8.0
			for i in 7: fight.add_goon()
			for i in 4: fight.goons[i].wait = 0.0
		elif s == "lunge":
			fight.elapsed = fight.WAVE
			fight.boss = fight.p + Vector2(80, 10)
			fight.turn = 3.3
		elif s == "dive":
			start_dive()
			for i in 4: add_fish(2, Vector2(185+i*12, 232+i*5))
			for i in 2: make_chunk()
			old_best = 130
			pos = sights[0].p + Vector2(-60, 20); face = Vector2(1, -0.2).normalized()
			enemies = [{"p":Vector2(215,262),"k":1,"hp":3,"cool":0.0,"flash":0.0,"back":Vector2.ZERO}]
		elif s == "sort":
			haul = [{"k":12,"s":0,"memory":false,"clean":true},{"k":1,"s":1,"memory":false},{"k":3,"s":2,"memory":false}]
			sel = 0
			set_state(s)
		elif not s in ["home","bake"]: set_state(s)
		if s == "intro": scene_t = 2.0
		await get_tree().create_timer(0.3).timeout
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://shot_%s.png" % s)
	get_tree().quit()

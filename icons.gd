extends RefCounted
# A 16x14 picture for everything on sale. main.gd's sprite() adds the dark outline.

const PAL := {"w":"ffffff","l":"c8d0e0","g":"8890a4","d":"4a4858","k":"181020","b":"a86830","B":"6b3f22","t":"e0b070","y":"f8d048","o":"f08830","r":"d8404c","R":"982838","G":"58b048","D":"2f7038","u":"4890e0","U":"2a4a90","p":"e890b8","P":"9858c0","c":"70e0e8","s":"f0b48a"}

const ART := {
	"scarecrow": [".....yyyyyy.....","....yyyyyyyy....",".....tttttt.....",".....tkttkt.....","......tttt......","..bbbrrrrrrbbb..",".y...rrrrrr...y.","......rrrr......",".......bb.......",".......bb.......",".......bb......."],
	"sprinkler": ["..u..........u..","....u..uu..u....",".u....u..u....u.","...u........u...","......llll......",".......ll.......",".......gg.......",".......gg.......",".....dddddd....."],
	"compost": ["................","....G..GG.......","..GGbGbbGGbG....",".bbbbbbbbbbbbb..",".BtBtBtBtBtBtB..",".BtBtBtBtBtBtB..",".BtBtBtBtBtBtB..",".BBBBBBBBBBBBB.."],
	"bone": ["................","..ww........ww..",".wwww......wwww.",".wwwwwwwwwwwwww.","..wwwwwwwwwwww..",".wwwwwwwwwwwwww.",".wwww......wwww.","..ww........ww.."],
	"play": ["................","....GG..........","....GGGG........","....GGGGGG......","....GGGGGGGG....","....GGGGGGGGGG..","....GGGGGGGG....","....GGGGGG......","....GGGG........","....GG.........."],
	"gear": ["......ll........","..ll..ll..ll....","..llllllllll....","...lllddlll.....",".lllld..dllll...",".lllld..dllll...","...lllddlll.....","..llllllllll....","..ll..ll..ll....","......ll........"],
	"info": [".....uuuu.......","...uuuuuuuu.....","..uuuuwwuuuu....","..uuuuuuuuuu....","..uuuwwwuuuu....","..uuuuwwuuuu....","..uuuuwwuuuu....","..uuuwwwwuuu....","...uuuuuuuu.....",".....uuuu......."],
	"quit": ["................","..rr......rr....","..rrr....rrr....","...rrr..rrr.....","....rrrrrr......",".....rrrr.......","....rrrrrr......","...rrr..rrr.....","..rrr....rrr....","..rr......rr...."],
	"tank": [".....ll.........","....dggd........","...uuuuuu.......","..uwuuuuUU......","..uwuuuuUU......","..uwuuuuUU......","..uuuuuuUU......","..yyyyyyyy......","..uwuuuuUU......","..uuuuuuUU......","...uuuuUU......."],
	"fins": ["..kk........kk..",".GGGG......GGGG.",".GGGG......GGGG.",".GwGG......GwGG.","..GG........GG..","..GG........GG..",".GGGG......GGGG.","GGGGGG....GGGGGG","GDGGDG....GDGGDG","D.DD.D....D.DD.D"],
	"net": ["....bbbbbb......","..bbl.l.l.bb....",".bl.l.l.l.l.b...",".b.l.l.l.l.lb...",".bl.l.l.l.l.b...","..bbl.l.l.bb....","....bbbbbb......","..........bb....","...........bb...","............bb.."],
	"bag": ["......BB........",".....B..B.......","....tttttt......","...t.B.B.Bt.....","..tB.B.B.B.t....","..t.B.B.B.Bt....","..tB.B.B.B.t....","..t.B.B.B.Bt....","...tB.B.B.t.....","....tttttt......"],
	"lamp": ["......dd........",".....d..d.......","....dddddd......","...dyyyyyyd.....","...dywwyyyd.....","...dywyyoyd.....","...dyyyooyd.....","...dyyooyyd.....","....dddddd......","...dddddddd....."],
	"dmg": [".............ww.","...........wwlw.","..........wllw..",".........gllw...","........bgg.....",".......bb.......","......bb........",".r...bb.....r...","..r.bb....rr....","...bb..........."],
	"rate": ["....yy...yy.....","....yy...yy.....","...yyw..yyw.....","...yy...yy......","..yy...yy.......","..yy...yy.......",".gg...gg........",".gg...gg........","gg...gg........."],
	"range": ["......rrrr......","....rrwwwwrr....","...rwwrrrrwwr...","...rwrrwwrrwr...","..rwrrwrrwrrwr..","...rwrrwwrrwr...","...rwwrrrrwwr...","....rrwwwwrr....","......rrrr......"],
	"gun0": ["................","...........l....","llllllllllllww..","..ddddddd..l....","..bbbbd.........","..bbb..........."," .bb............"],
	"gun1": ["...........l....","llllllllllllww..","..ddddddd..l....","llllllllllllww..","..bbbbd....l....","..bbb...........","..bb............"],
	"gun2": ["..............ww","............ll..","..ddddddddll....","..ddddddddllllww","..bbbbddddll....","..bbb.......ll..","..bb..........ww"],
	"gun3": ["..........y.....",".........yy.....","llllllll.yy..y..","..ddddddyyyyyy..","..uuuuuu...yy.y.","..bbb......y....","..bb......y....."],
	"bread": ["................","....tttttttt....","..ttbbbbbbbbtt..",".tbbwbbwbbwbbbt.",".bbwbbwbbwbbbbb.",".bbbbbbbbbbbbbb.",".BbbbbbbbbbbbbB.","..BBBBBBBBBBBB.."],
	"soup": ["....w....w......",".....w....w.....","....w....w......","..llllllllllll..","..GGDGGGGDGGGG..","..uuuuuuuuuuuu..","...uwuuuuuuuu...","....uuuuuuuu....",".....UUUUUU....."],
	"cake": [".......r........","......rrr.......","....wwwwwwww....","...wwwwwwwwww...","...yywyywyywy...","...tttttttttt...","...yyyyyyyyyy...","...tttttttttt...","..llllllllllll.."],
	"charm": [".....GG..GG.....","....GGGGGGGG....","....GGGwGGGG....",".....GGGGGG.....","....GGGGGGGG....","....GGGGGGGG....",".....GG..GG.....","........D.......",".........D......"],
	"oil": ["......BB........","......ll........","......ll........",".....llll.......","....lyyyyl......","....lywyyl......","....lyyyyl......","....lyyooyl.....","....llllll......"],
	"rug": ["y.y.y.y.y.y.y.y.","rrrrrrrrrrrrrrrr","rRyyyyyyyyyyyyRr","rRyrrrrrrrrrryRr","rRyrrrPPPPrrryRr","rRyrrrrrrrrrryRr","rRyyyyyyyyyyyyRr","rrrrrrrrrrrrrrrr","y.y.y.y.y.y.y.y."],
	"pot_plant": ["......GG........","...GG.GG.GG.....","..GGGGGGGGGG....","...GGGDGGGG.....",".....GDG........","...oooooooo.....","....oooooo......","....oooooo......",".....oooo......."],
	"painting": ["yyyyyyyyyyyyyy..","yccccccccccccy..","yccccccccyyccy..","ycccGccccyyccy..","yccGGGcccccccy..","ycGGGGGcGGcccy..","yGGGGGGGGGGGGy..","yuuuuuuuuuuuuy..","yyyyyyyyyyyyyy.."],
	"floor_lamp": ["....yyyyyy......","...yyyyyyyy.....","..yywyyyyyyy....",".......d........",".......d........",".......d........",".......d........",".......d........",".....ddddd......"],
	"big_bed": ["B..............B","Bwwww..........B","BwwwwrrrrrrrrrrB","Brrrrryrrryrrr.B","BrrrrrrrrrrrrrrB","BBBBBBBBBBBBBBBB","B..............B"],
	"fish_tank": ["dddddddddddddddd","dccccccccccccccd","dcoocccccccccccd","dooooccccccppccd","dcoocccccccppppd","dcccccGccccppccd","dcGcccGccccccccd","dyyyyyyyyyyyyyyd","dddddddddddddddd"],
	"gold_trophy": ["..yyyyyyyyyyy...","y.ywyyyyyyyy.y..","y.ywyyyyyyyy.y..",".yyyyyyyyyyyy...","....yyyyyy......","......yy........","......yy........","....yyyyyy......","....BBBBBB......"],
	"carrot": ["....wwwwwwww....","....wGGwGGww....","....wwGGGwww....","....wwooooww....","....wwooooww....","....wwwoowww....","....wwwoowww....","....wwwwwwww....","....BBBBBBBB...."],
	"potato": ["....wwwwwwww....","....wwwwwwww....","....wwttttww....","....wttttbtw....","....wtbttttw....","....wwttttww....","....wwwwwwww....","....wwwwwwww....","....BBBBBBBB...."],
	"tomato": ["....wwwwwwww....","....wwwGGwww....","....wwrGGrww....","....wrrrrrrw....","....wrwrrrrw....","....wwrrrrww....","....wwwwwwww....","....wwwwwwww....","....BBBBBBBB...."],
	"cabbage": ["....wwwwwwww....","....wwGGGGww....","....wGDGGDGw....","....wGGDDGGw....","....wGDGGDGw....","....wwGGGGww....","....wwwwwwww....","....wwwwwwww....","....BBBBBBBB...."],
	"flower_seeds": ["....wwwwwwww....","....wwpwwpww....","....wpypwpyw....","....wwpwwpww....","....wwGwwGww....","....wwGGwGww....","....wwwGGwww....","....wwwwwwww....","....BBBBBBBB...."],
	"fertiliser": [".....tttt.......","....tttttt......","...bbbbbbbb.....","...bBBBBBBb.....","...bBGGwBBb.....","...bBwGGBBb.....","...bBBDBBBb.....","...bBBBBBBb.....","...bbbbbbbb....."],
	"animal_feed": ["..y..y..y..y....","...yy.yy.yy.....","....tttttttt....","...bbbbbbbbbb...","...bttttttttb...","...btyyttyytb...","...bttttttttb...","...bbbbbbbbbb..."],
	"horse_feed": ["................",".y.y.y..y.y.y...","yyyyyyyyyyyyyy..","yytyyytyyytyyy..","BBBBBBBBBBBBBB..","yyyytyyyytyyyy..","BBBBBBBBBBBBBB..","yytyyytyyytyyy..","yyyyyyyyyyyyyy.."],
	"horse": ["...........B.B..","..........BbbB..",".........BBbkbb.",".........Bbbbbbb","....bbbbbbbb.ttt","..BBbbbbbbbb....",".BBbbbbbbbbb....",".B.bb....bb.....",".B.b.b...b.b....","...B.B...B.B...."],
	"wagon": ["................","bbbbbbbbbbbbbb..","btttttttttttbb..","bbbbbbbbbbbbbb..","btttttttttttbbBB","bbbbbbbbbbbbbb..","..ddd......ddd..",".dgggd....dgggd.",".dgkgd....dgkgd.","..ddd......ddd.."],
	"hoe": ["..........ggggg.",".........gllllg.",".........bg...g.","........bb......",".......bb.......","......bb........",".....bb.........","....bb..........","...bb...........","..BB............"],
	"can": ["................",".....dddd.......","....d....d......","..uuuuuuuu....l.","d.uwuuuuuu...ll.","d.uwuuuuuuu.uu..","d.uuuuuuuuuuu...",".duuuuuuuu......","..uuuuuuuu......","..UUUUUUUU......"],
	"sickle": [".....llllll.....","...llwwwwwll....","..lw......wll...",".lw.........l...",".lw.............",".lw.............","..lw............","...llw..........",".....bbB........","......bbbB......"],
	"hammer": ["....dddddddd....","....dllllllg....","....dggggggg....","....dddbbddd....",".......bb.......",".......bb.......",".......bb.......",".......bb.......",".......BB......."],
	"axe": ["......gggg......",".....glllbg.....","....gwllbbgg....","....gwllbbgg....",".....gllbbg.....","......ggbb......","........bb......","........bb......","........bb......","........BB......"],
	"guard": ["..dddddddddd....","..dllllllllld...","..dluuuuuuld....","..dluuyyuuld....","..dluyyyyuld....","..dluuyyuuld....","...dluuuuld.....","....dluuld......",".....dlld.......","......dd........"],
	"pen": ["................",".B...B...B...B..",".b...b...b...b..","bbbbbbbbbbbbbbbb",".b...b...b...b..","bbbbbbbbbbbbbbbb",".b...b...b...b..",".b...b...b...b..","GGGGGGGGGGGGGGGG"],
	"cheese": ["................","..........yyyy..",".......yyyyyyy..","....yyyyyByyyy..",".yyyyyyyyyyyyy..",".oooooooooooooo.",".oyyooooooooooo.",".ooooooooyyoooo.",".oooooooooooooo."],
	"meat_room": ["................",".....rrrrrr.....","...rrrrrrrrrr...","..rrwwrrrrrrrr..","..rwwwwrrrrrrr..","..rrwwrrrrrrrww.","...rrrrrrrrrrww.",".....RRRRRR.ww..","..............."],
	"sell_logs": ["....bbbbbbbb....","...tbBbbbbBbb...","...tbbbbbbbbb...","....bbbbbbbb....",".bbbbbbb.bbbbbbb","tbBbbbbbtbbbbBbb","tbbbbbbbtbbbbbbb",".bbbbbbb.bbbbbbb"]}

# the words on a stand, turned into one of the pictures above
static func key_for(label: String) -> String:
	for pair in [["AIR TANK","tank"],["FINS","fins"],["NET SIZE","net"],["NET STRENGTH","bag"],["LAMP OIL","oil"],["FLOOR LAMP","floor_lamp"],["GUN DAMAGE","dmg"],["FIRE RATE","rate"],["GUN RANGE","range"],["SPEARGUN","gun0"],["TWIN","gun1"],["SCATTER","gun2"],["SHOCK","gun3"],["LAMP","lamp"],
			["FISH BREAD","bread"],["SOUP","soup"],["HONEY CAKE","cake"],["CHARM","charm"],["RUG","rug"],["POT PLANT","pot_plant"],["PAINTING","painting"],["BIG BED","big_bed"],["FISH TANK","fish_tank"],["TROPHY","gold_trophy"],
			["FLOWER","flower_seeds"],["CARROT","carrot"],["POTATO","potato"],["TOMATO","tomato"],["CABBAGE","cabbage"],["FERTIL","fertiliser"],["HORSE FEED","horse_feed"],["ANIMAL FEED","animal_feed"],["HORSE","horse"],["WAGON","wagon"],["SCARECROW","scarecrow"],["SPRINKLER","sprinkler"],["COMPOST","compost"],["BONE","bone"],
			["HOE","hoe"],["REPAIR CAN","can"],["SICKLE","sickle"],["HAMMER","hammer"],["AXE","axe"],["GUARD","guard"],["PEN","pen"],["CHEESE","cheese"],["MEAT","meat_room"],["LOGS","sell_logs"]]:
		if pair[0] in label: return pair[1]
	return ""

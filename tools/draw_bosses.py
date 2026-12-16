# 2D pixel art for the arena bosses: python tools/draw_bosses.py -> assets/bosses.png
# Cell 88x80, (0,0) at pixel (44,44): (0,0) is the boss position, all face left. Columns: 4 animation frames.
# Rows: shark, shark charging, dove, dove charging, eagle, ..., wolf, wolf charging.
import math, os
from PIL import Image, ImageDraw, ImageChops, ImageFilter
W,H,OX,OY=88,80,44,44
def c(h): return tuple(int(h[i:i+2],16) for i in (0,2,4))+(255,)
INK,WHITE,GOLD,RED,MOUTH,PINK=c('1a1422'),c('f4f1e4'),c('ffd45e'),c('ff4030'),c('5a1622'),c('b86058')
img=None
def P(pts): return [(x+OX,y+OY) for x,y in pts]
def layer(shapes,line=True):
    """one body part: flat fills clipped to its outline, then its own ink edge"""
    l=Image.new('RGBA',(W,H)); base=Image.new('L',(W,H))
    ImageDraw.Draw(base).polygon(P(shapes[0][0]),fill=255)
    ImageDraw.Draw(l).polygon(P(shapes[0][0]),fill=shapes[0][1])
    for pts,col in shapes[1:]:
        t=Image.new('RGBA',(W,H)); ImageDraw.Draw(t).polygon(P(pts),fill=col)
        l.paste(t,(0,0),ImageChops.multiply(t.getchannel('A'),base))
    if line:
        a=l.getchannel('A'); l.paste(INK,(0,0),ImageChops.subtract(a.filter(ImageFilter.MaxFilter(3)),a))
    img.alpha_composite(l)
def rect(x,y,w,h,col): ImageDraw.Draw(img).rectangle([x+OX,y+OY,x+OX+w-1,y+OY+h-1],fill=col)
def eye(x,y,angry):
    rect(x-1,y-1,7,6,INK); rect(x,y,5,4,RED if angry else GOLD); rect(x+1,y,2,4,INK); rect(x,y,1,1,WHITE)
def brow(x,y,col): layer([([(x-4,y-5),(x-1,y-6),(x+9,y-1),(x+8,y+1),(x-3,y-2)],col)],False)
def tooth(x,y,h,w=3): layer([([(x,y),(x+w-1,y),(x+w//2,y+h)],WHITE)])

def wolf(f,a):
    DEEP,DARK,MID,LIT,HI=c('343a4c'),c('464e64'),c('525a72'),c('626c86'),c('8890a8')
    s=math.sin(f*math.pi/2); j=5 if a else 0
    def leg(x,d,col,near):
        layer([([(x,6),(x+9,6),(x+7,18),(x+9+d,22),(x+7+d,28),(x-2+d,28),(x-1+d,24),(x+2+d,22),(x+1,16)],col)]+([([(x+1,7),(x+8,7),(x+4,14),(x+2,14)],LIT)] if near else []))
        if near:
            for k in (0,3,6): rect(x-1+d+k,27,2,1,WHITE)
    leg(-6,round(-3*s),DEEP,False); leg(22,round(3*s),DEEP,False)
    w=round(2*s)
    layer([([(22,-2),(27,-10+w),(33,-18+w),(39,-21+w),(36,-15+w),(39,-13+w),(35,-9+w),(37,-6+w),(30,0),(24,6)],MID),
           ([(35,-20+w),(39,-21+w),(36,-15+w),(39,-13+w),(34,-12+w)],c('b0b8cc'))])
    body=[(-8,-12),(-3,-18),(0,-14),(5,-19),(8,-14),(15,-16),(17,-11),(24,-10),(30,-2),(29,8),(23,14),(18,11),(12,17),(8,13),(0,18),(-8,12),(-12,0)]
    layer([(body,MID),([(-9,-12),(5,-16),(15,-13),(26,-7),(14,-6),(8,-10),(0,-7),(-6,-9)],LIT),
           ([(-14,5),(-2,9),(10,7),(22,8),(32,2),(32,22),(-14,22)],DARK)])
    leg(16,round(-3*s),MID,True); leg(-12,round(3*s),MID,True)
    layer([([(-22,-20),(-18,-37),(-12,-21)],DARK),([(-20,-24),(-18,-32),(-15,-24)],MOUTH)])   # far ear
    layer([([(-12,-20),(-3,-19),(0,-12),(-4,-12),(3,-4),(-3,-3),(0,6),(-7,3),(-9,11),(-14,6),(-20,8)],LIT),
           ([(-6,-6),(3,-4),(-3,-3),(0,6),(-7,3),(-9,11),(-14,6),(-8,0)],MID)])                 # mane
    layer([([(-35,0),(-15,-1),(-13,6),(-20,11+j),(-33,9+j)],MOUTH)])
    layer([([(-32,7+j),(-25,9+j),(-18,7+j),(-13,2),(-11,7),(-18,13+j),(-27,14+j),(-32,11+j)],DARK)])
    for x,h in ((-31,3),(-27,3),(-23,3)): tooth(x,8+j-h,h)
    layer([([(-38,-9),(-33,-11),(-27,-12),(-24,-19),(-18,-23),(-10,-22),(-5,-16),(-7,-10),(-3,-5),(-9,-5),(-7,1),(-13,0),(-16,-1),(-34,1),(-37,-1)],LIT),
           ([(-27,-12),(-22,-19),(-11,-21),(-8,-18),(-18,-16),(-22,-12),(-33,-9)],HI),
           ([(-37,-2),(-28,-3),(-18,-2),(-12,-5),(-6,-4),(-8,3),(-34,3)],c('b0b8cc'))])
    rect(-39,-9,5,5,INK); rect(-37,-8,2,1,HI)
    for x,h in ((-35,6),(-30,3),(-26,3),(-22,4)): tooth(x,1,h)
    eye(-24,-13,a); brow(-24,-13,DEEP)
    layer([([(-18,-20),(-13,-39),(-8,-29),(-10,-27),(-5,-18)],LIT),([(-15,-23),(-13,-32),(-8,-21)],PINK)])

def shark(f,a):
    DARK,MID,LIT,BELLY,SHADE=c('3f5872'),c('5a7896'),c('86a9c4'),c('d4e0e8'),c('93a9bb')
    s=math.sin(f*math.pi/2); w=round(3*s); j=6 if a else 0
    layer([([(20,-3),(30,-14+w),(39,-25+w),(36,-6+w),(33,1+w),(38,19+w),(31,15+w),(20,6)],DARK),([(31,-13+w),(38,-23+w),(36,-8+w)],MID)])
    layer([([(-2,-17),(8,-30),(17,-35),(16,-24),(20,-14)],DARK),([(0,-18),(9,-29),(14,-31),(9,-20)],MID)])
    body=[(-38,-2),(-34,-10),(-24,-17),(-8,-20),(8,-17),(18,-10),(28,-3),(28,3),(18,10),(4,16),(-14,17),(-28,12)]
    layer([(body,MID),([(-36,-9),(-24,-16),(-8,-19),(8,-16),(18,-9),(4,-12),(-10,-13),(-26,-10)],DARK),
           ([(-30,-12),(-12,-16),(6,-13),(-10,-12),(-26,-8)],LIT),
           ([(-40,1),(-20,2),(-4,-1),(10,3),(30,1),(30,22),(-40,22)],BELLY),([(-24,13),(0,12),(22,8),(20,22),(-24,22)],SHADE)])
    for x in (-8,-3,2): rect(x,-8,1,9,DARK)
    layer([([(-36,2),(-20,4),(-10,1),(-13,9+j),(-22,12+j),(-31,9+j)],MOUTH)])
    for x in (-34,-29,-24,-19,-14): tooth(x,2+(x>-20),4,4)
    for x in (-30,-25,-20,-16): layer([([(x,10+j),(x+3,10+j),(x+1,6+j)],WHITE)])
    layer([([(-32,9+j),(-22,12+j),(-13,9+j),(-10,11),(-20,17+j),(-28,15+j)],BELLY)])
    layer([([(-4,7),(8,9),(16,20+w),(18,27+w),(6,21),(-2,14)],DARK)])
    eye(-26,-9,a); brow(-26,-9,c('2b4058'))
    rect(-35,-4,2,1,INK)

def bird(f,a,back,body,lit,shade,head,hlit,beak,bshade,feet):
    # in flight: wings beat from high up (1) to below the body (-0.6), legs tucked behind
    beat=(1,0.35,-0.6,0.35)[f]; j=5 if a else 0
    def wing(dx,dy,col,edge):
        def m(pts): return [(x+dx,round(-3+(y+3)*beat)+dy) for x,y in pts]
        layer([(m([(-4,-6),(4,-22),(14,-35),(17,-28),(22,-30),(22,-22),(27,-21),(23,-13),(27,-10),(18,-3),(6,3)]),col),
               (m([(0,-6),(8,-20),(14,-29),(12,-16),(6,-5)]),edge)])
    wing(6,1,back,back)
    layer([([(18,0),(30,-6),(39,-5),(35,-1),(39,3),(34,6),(36,11),(27,11),(18,10)],head),([(24,4),(39,3),(34,6),(36,11),(27,11)],shade)])
    for x,y in ((2,15),(9,13)):
        layer([([(x,y),(x+5,y),(x+14,y+6),(x+18,y+5),(x+17,y+9),(x+11,y+10),(x,y+5)],feet)])
        rect(x+17,y+10,2,1,INK)
    layer([([(-16,-4),(-6,-10),(8,-9),(20,-2),(23,8),(15,17),(0,20),(-13,15),(-19,5)],body),
           ([(-13,-5),(-5,-9),(7,-8),(16,-3),(2,-4),(-8,-1)],lit),([(-20,9),(-4,14),(12,12),(24,6),(24,24),(-20,24)],shade)])
    layer([([(-35,-7),(-24,-8),(-22,-2),(-27,3+j),(-31,5+j),(-30,0)],bshade)])
    if a: layer([([(-32,-7),(-23,-6),(-25,2)],MOUTH)])
    layer([([(-28,-12),(-23,-22),(-14,-25),(-5,-21),(-2,-12),(-4,-4),(-8,-1),(-11,-5),(-15,0),(-18,-4),(-24,-3),(-27,-6)],head),
           ([(-25,-18),(-20,-23),(-13,-24),(-8,-21),(-18,-19),(-24,-13)],hlit)])
    layer([([(-25,-14),(-34,-12),(-39,-8),(-39,-1),(-36,-4),(-31,-5),(-25,-5)],beak),([(-33,-12),(-28,-13),(-27,-10),(-35,-9)],c('fff0a0'))])
    eye(-21,-15,a); brow(-21,-15,shade)
    wing(0,6,body,lit)

def dove(f,a):
    bird(f,a,c('a8b0c8'),c('d8dce8'),c('f4f6fc'),c('b0b8cc'),c('eef0fa'),c('ffffff'),c('f0a040'),c('c87828'),c('b86058'))
    layer([([(-23,-23),(-25,-37),(-19,-30),(-14,-39),(-10,-30),(-4,-36),(-5,-23),(-14,-25)],GOLD),([(-23,-27),(-5,-27),(-5,-23),(-23,-23)],c('c89030'))])
    rect(-15,-28,3,3,c('e04860')); rect(-21,-28,2,2,c('60c0f0')); rect(-9,-28,2,2,c('60c0f0'))

def eagle(f,a):
    bird(f,a,c('4a2e1a'),c('6a4020'),c('8a5830'),c('4a2a18'),c('e4dccc'),c('ffffff'),c('f0c030'),c('b88818'),c('f0c030'))
    layer([([(-14,-24),(-4,-28),(-6,-23),(4,-22),(-3,-18),(2,-13),(-6,-13)],c('f0ece0'))])

sheet=Image.new('RGBA',(W*4,H*8))
for k,draw in enumerate((shark,dove,eagle,wolf)):
    for a in (0,1):
        for f in range(4):
            img=Image.new('RGBA',(W,H)); draw(f,a)
            box=img.getbbox()
            assert box[0]>0 and box[1]>0 and box[2]<W and box[3]<H, (draw.__name__,f,a,box)
            sheet.paste(img,(f*W,(k*2+a)*H))
sheet.save(os.path.join(os.path.dirname(os.path.abspath(__file__)),'..','assets','bosses.png'))

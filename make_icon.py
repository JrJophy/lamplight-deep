from PIL import Image, ImageDraw
i = Image.new("RGBA", (32, 32), "#0c2744"); d = ImageDraw.Draw(i, "RGBA")
d.rectangle([0,0,31,11], "#123a5a"); d.rectangle([0,24,31,31], "#071729")
g = Image.new("RGBA", i.size); ImageDraw.Draw(g).polygon([(18,8),(32,0),(32,20)], (255,226,120,90)); i.alpha_composite(g)
def disc(c, x, y, r):
    for a in range(32):
        for b in range(32):
            if (a+.5-x)**2+(b+.5-y)**2 <= r*r: i.putpixel((a,b), Image.new("RGBA",(1,1),c).getpixel((0,0)))
def box(c,x,y,w,h): d.rectangle([x,y,x+w-1,y+h-1], c)
disc("#16101f",15,18,12); disc("#9a5a1c",15,18,11); disc("#e8a83a",14,17,10); disc("#ffd66a",11,13,3)
box("#16101f",5,27,21,5); box("#c07c28",6,28,19,4); box("#ffd66a",6,28,19,1)
for x in (8,15,22): box("#5a3210",x,30,2,2)
disc("#16101f",17,19,7); disc("#c9d2de",17,19,6); disc("#1f6a92",17,19,5); disc("#7ee6f2",16,18,3.5); box("#ffffff",14,16,2,2)
box("#16101f",11,3,10,8); box("#8a93a6",12,4,6,6); box("#c9d2de",12,4,6,2); box("#fff6a8",18,4,2,6)
big = lambda n: i.resize((n,n), Image.NEAREST)
big(256).save("icon.png")
for n in (144,180,512): i.resize((512,512), Image.NEAREST).resize((n,n), Image.LANCZOS).save(f"icon{n}.png")
big(256).save("icon.ico", sizes=[(s,s) for s in (16,32,48,64,128,256)])

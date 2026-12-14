"""Bake Vector City's emissive artwork and tileable material channels offline."""
from pathlib import Path
import math
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

out = Path("assets/neon")
out.mkdir(exist_ok=True)
rng = np.random.default_rng(4707)
ice, jade, blue, fire, gold, snow = "#98ffff","#28dfda","#2861b6","#ff236b","#ffb33a","#ffe9da"

def board(w,h):
    global img,d
    img = Image.new("RGB",(w,h),"#04091a")
    d = ImageDraw.Draw(img)

def emit(name,power=.75):
    rgb = np.asarray(img).astype(float)
    for radius,weight in [(4,.48),(15,.52),(52,.53)]:
        rgb += power*weight*np.asarray(img.filter(ImageFilter.GaussianBlur(radius)))
    Image.fromarray(rgb.clip(0,255).astype('uint8')).save(out/(name+'.png'),optimize=True)

def type_at(x,y,t,size,color,anchor='mm'):
    font = ImageFont.truetype('assets/fonts/russoone.ttf',size)
    d.text((x,y),t,color,font,anchor)

def stripe(x,y,num,c):
    for i in range(num):
        a=x+14*i
        d.polygon([(a,y+19),(a+7,y),(a+14,y),(a+7,y+19)],c)

# Pirate station on the south wall. A mirrored, three-eyed arctic fox.
board(512,896)
for i in range(13):
    d.arc((53+i*3,161+i*3,459-i*3,567-i*3),-15,195,fire,1)
for i in range(0,310,9):
    d.line((48,230+i,465,230+i),"#701449",3)
for sign in [1,-1]:
    def mirrored(a): return [(256+x*sign,y) for x,y in a]
    def path(a,c,w): d.line(mirrored(a),c,w,joint="curve")
    path([(4,30),(164,30),(231,97),(231,826),(193,864),(5,864)],fire,6)
    path([(229,56),(229,30),(205,30)],ice,4)
    head=[(0,288),(63,258),(181,125),(172,302),(154,338),(181,368),(107,454),(82,454),(0,542)]
    d.polygon(mirrored(head),'#0a0c27')
    path(head,'#ffb4bc',6)
    path([(82,275),(159,174),(145,293),(124,324)],fire,10)
    path([(0,319),(44,286),(90,281)],fire,4)
    d.polygon(mirrored([(24,381),(68,355),(136,342),(91,399),(37,412),(63,385),(95,380),(103,368)]),ice)
    path([(22,374),(61,330),(130,317)],fire,6)
    path([(55,438),(116,405),(142,377)],fire,6)
    path([(15,482),(53,449),(57,428)],fire,6)
    path([(0,490),(20,469),(0,469)],snow,5)
    path([(0,502),(33,473)],ice,3)
    path([(0,297),(22,319),(0,345)],ice,5)
    path([(53,530),(173,493),(195,471)],fire,3)
    path([(71,544),(154,524)],fire,3)
    path([(156,552),(179,577),(38,577)],ice,3)
type_at(256,96,"98.7    /    FM",38,ice)
type_at(256,660,"ЛИСА",121,fire)
type_at(256,752,"НОЧНОЕ РАДИО",43,snow)
stripe(86,806,24,fire)
emit("lisa",1.24)

board(512,896)
d.rounded_rectangle((24,25,488,871),24,"#041426",jade,4)
type_at(256,100,'СЕКТОР    07',51,ice)
d.line((60,153,452,153),jade,5)
type_at(256,240,"Э Т А Ж",60,blue)
type_at(254,439,'47',314,ice)
for y in [659,728]:
    d.line([(112,y+54),(256,y-12),(400,y+54)],gold,22,joint='curve')
stripe(70,811,26,jade)
emit("level")

board(512,896)
type_at(48,64,"V / 07",80,gold,'lm')
type_at(456,65,"МЕТРО",32,ice,'rm')
for y in range(142,764,24):
    for x in range(45,459,24):
        d.rectangle((x,y,x+2,y+2),blue)
for col,pts in [(jade,[(52,188),(262,398),(262,579),(183,658),(183,759)]),(fire,[(459,275),(385,349),(141,349),(56,434),(56,634)]),(gold,[(56,738),(330,464),(421,464),(462,505)]),(blue,[(94,143),(324,143),(387,206),(387,604),(268,723)])]:
    d.line(pts,col,9,joint='curve')
    for x,y in pts:
        d.ellipse((x-10,y-10,x+10,y+10),'#0c1826',col,5)
for u in [349,532]:
    d.ellipse((244,u-18,280,u+18),'#0b1020',snow,7)
type_at(256,821,"СЕДЬМОЙ ШЛЮЗ",43,snow)
emit('metro')

board(768,320)
for y in range(58,288,22): d.line((32,y,736,y),'#102e45',1)
for x in range(32,736,32): d.line((x,58,x,286),'#103549',1)
type_at(29,30,"S Y N T E K   /   07",26,ice,'lm')
type_at(738,30,"●  RX   0.47",23,fire,'rm')
for i in range(112):
    x=49+i*6
    h=(13+66*math.sin(i*.091)**6+41*math.sin(i*.18)**8)*rng.uniform(.25,1.3)
    d.line((x,166-h,x,166+h),ice if i<72 else fire,3)
stripe(31,278,10,fire)
type_at(736,288,"СТАНЦИЯ  047",20,ice,'rm')
emit("wave")

# A compact RGB material texture. R = roughness, G = etched details, B = scratches.
s=512
def octave(w,h):
    a=rng.normal(size=(h,w))
    a=Image.fromarray(np.tile(a,(3,3)).astype('float32'))
    return np.array(a.resize((3*s,3*s),Image.Resampling.BICUBIC))[s:2*s,s:2*s]
r=129+32*octave(6,7)+21*octave(23,21)+16*octave(47,64)+11*octave(188,155)+9*octave(512,512)
g=Image.new("L",(s,s))
d=ImageDraw.Draw(g)
for z in [0,256]:
    d.line([(8,238+z),(26,220+z),(253,220+z),(272,239+z),(480,239+z)],108,2)
    d.line([(12,5+z),(326,5+z),(347,26+z),(489,26+z)],80,2)
    for x in [15,492]:
        for y in [23,201]: d.ellipse((x-5,y+z-5,x+5,y+z+5),32,221,2)
    for x in range(362,459,9):
        d.line((x,19+z,x+5,9+z),184,4)
    d.line((136,17+z,170,17+z),187,4)
    for i in range(8): d.line((276+i*6,229+z,276+i*6,237+z),126,2)
b=Image.new('L',(s,s))
d=ImageDraw.Draw(b)
for i in range(800):
    x,y=rng.integers(0,s,2)
    d.line((x,y,x+rng.integers(-23,23),y+rng.integers(-5,5)),int(rng.integers(30,154)))
Image.merge('RGB',(Image.fromarray(r.clip(0,255).astype('uint8')),g,b)).save(out/'alloy.png')

# Window advertising and the courier's shift record.
board(384,896)
d.rounded_rectangle((14,8,368,887),27,"#290627",fire,12)
for i,ch in enumerate('НЕОН'):
    type_at(192,139+i*194,ch,200,'#ff4389')
type_at(192,828,'24  /  7',76,snow)
emit('avenue',1.45)
board(512,896)
for i in range(10): d.line((27,160+i*33,484,160+i*33),'#173548',2)
for i in range(27,487,33): d.line((i,160,i,466),'#173548',2)
for i in range(6):
    d.arc((60+i*7,138+i*7,457-i*7,535-i*7),0,356,blue,3)
for i in range(3):
    x=97+i*86
    d.polygon([(x,239),(x+50,239),(x+109,319),(x+41,426),(x-11,426),(x+54,319)],gold)
d.line((30,552,480,552),gold,5)
type_at(257,80,'SYNTEK',90,snow)
type_at(256,618,'КУРЬЕР  /  047',52,gold)
type_at(256,705,'СМЕНА    03',58,ice)
for i in range(32,484,7): d.line((i,774,i,841),ice,int(rng.integers(1,6)))
emit('shift')

# Lower city shop headers and wayfinding.
for key,brand,subtitle,col in [
 ('soup','ПАР','ЛАПША   /   24',fire),('record','ЭХО','ВИНИЛ   33⅓',ice),
 ('dock','ШЛЮЗ  07','ВЫДАЧА',gold),('night','СМЕНА','МАРКЕТ',jade),
 ('line','МЕТРО','ЛИНИЯ  3',gold),('clinic','ИМПУЛЬС','МЕДТЕХ',fire)]:
    board(960,160)
    d.rounded_rectangle((6,6,953,153),20,None,col,4)
    for i in [0,1,2]:
        d.line([(36+i*19,110),(72+i*19,47)],col,10)
    type_at(164,76,brand,92 if len(brand)<6 else 82,col,"lm")
    type_at(914,83,subtitle.replace('⅓',''),34,snow,"rm")
    emit(key,1.14)
board(448,896)
d.rounded_rectangle((12,12,435,882),29,None,gold,9)
type_at(224,102,'S Y N T E K',54,snow)
type_at(222,332,'07',254,gold)
for i in range(3):
    y=495+i*98
    d.line([(71,y),(224,y+91),(376,y)],gold,30,joint='curve')
type_at(224,824,'ВЫДАЧА',57,snow)
emit('pickup')

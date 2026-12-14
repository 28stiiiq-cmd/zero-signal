"""Street 7. All sets and props are built locally in metres."""
from surface import Mesh, pi, tau, sin, cos, np
from random import Random
rng=Random(704)
ink,deep,blue,metal,steel,cream='101524','19243a','263f58','365068','637888','ccc8b7'
red,teal,amber,white,violet='ff165c','27fcff','ff992a','fff4cc','bb54fd'
def start():
    global m,b,p,l,o
    m=Mesh()
    b,p,l,o=m.bevel,m.path,m.loft,m.oval
def block(x,y,z,w,h,d,c,r=.055):
    b((x,y,z),(w,h,d),r,c,res=1)
def tube(a,e,r,c):
    p([a,e],r,c,8)
def hoop(x,y,z,r,c,w=.04):
    p([(x+cos(t)*r,y,z+sin(t)*r) for t in np.linspace(0,tau,28)],w,c,6)
def wire(a,e,drop,c=ink,r=.022):
    p([a*(1-t)+e*t-[0,4*t*(1-t)*drop,0] for t in np.linspace(0,1,13)],r,c,5)
start()
# Outer district, varied corner radii and crowns. A facade shader lights the windows.
m.group("Horizon")
for ring,count,radius in [(0,42,49),(1,36,73)]:
    for j in range(count):
        a=(j+.45*ring)*tau/count
        x,z=radius*sin(a),radius*cos(a)
        h=rng.uniform(14,53)+(j%4)*4
        w=rng.uniform(3.1,5.3)
        tint=rng.choice([ink,deep,blue,metal])
        l([(-1,w,w),(h-3,w,w),(h-2.7,w*.83,w*.83),(h,w*.83,w*.83)],tint,12,.24 if j%3 else .84,center=(x,0,z))
        block(x,h,z,w,1.8,w,deep)
        if j%2:
            tube((x,h,z),(x,h+5,z),.1,steel)
            block(x,h+5,z,.23,.32,.23,red)
        if j%3==0: hoop(x,h-1,z,w*.85,teal if j%2 else red,.09)
# Neon storefronts, with an open cross street at z=-3.
for side in [-1,1]:
    for j,cz in enumerate([-18,-11,2.4,8.4,14.4]):
        m.transform((side*6.92,0,cz),(0,-side*pi/2,0))
        c=[teal,amber,red,teal,amber][(j+side)%5]
        m.group("Skyline")
        h=12+((j*7+side)%11)
        block(0,h*.5,-4,6.2,h,7.8,deep if j%2 else blue,.22)
        block(0,h+3,-5,5.8,6,5.5,metal,.4)
        block(0,h+6.6,-5,3.8,1.2,3.5,ink)
        m.group("Arcade")
        block(0,2.08,0,5.96,4.16,.5,deep)
        for k in range(-2,3):
            block(k*1.03,1.77,.27,.99,2.66,.14,blue)
            block(k*1.03,1.77,.36,.91,2.48,.06,'183e59' if k!=0 else ink)
            for y in [.62,2.82]: block(k*1.03,y,.404,.85,.042,.044,c)
            for a in range(3): block(k*1.03,.86+a*.12,.397,.91,.036,.042,metal)
        for s in [-1,1]:
            x=s*2.83
            tube((x,.03,.38),(x,4.18,.38),.175,metal)
            for y in [.26,2.76,3.64]: tube((x,y,.38),(x,y+.16,.38),.208,ink)
            tube((x,.58,.551),(x,2.54,.551),.029,c)
            p([(x*.8,2.37,.35),(x*.8,2.53,.61),(x*.8,3.06,1.01)],.056,metal)
        block(0,3.22,.65,6.,.27,1.61,ink)
        block(0,3.21,1.454,5.92,.083,.061,c)
        block(0,3.76,.49,5.72,.92,.28,ink)
        for k in range(3):
            block(0,4.36+k*.093,.29,5.8,.062,.5,metal)
        for floor in range(5,int(h),4):
            block(0,floor,.03,6,.42,.8,ink)
            block(-.82,floor+.12,.46,3.94,.055,.05,c)
            block(1.81,floor+1.01,.32,1.73,1.32,.68,metal)
            for k in range(6): block(1.81,floor+.59+k*.166,.677,1.56,.082,.07,ink)
        if (j+side)%2:
            for k in range(-2,3):
                x=k*.96
                tube((x,3.12,1.163),(x,2.73,1.163),.013,ink)
                o((x,2.62,1.163),(.35,.52,.35),amber,k=.72,h=5,n=10)
                for y in [2.4,2.84]: tube((x,y,1.163),(x,y+.057,1.163),.15,ink)
        m.transform()
    m.group("Arcade")
    # Railings end where traffic crosses the avenue.
    for z in [-6.,.05]:
        for x in [2.9,4.1,5.3]:
            tube((x*side,0,z),(x*side,.84,z),.101,metal)
            tube((x*side,.61,z),(x*side,.74,z),.108,amber)
    for z in [4.5,-8.7,-15.8]:
        x=side*5.35
        p([(x,.04,z),(x,3.44,z),(x-.22*side,3.94,z),(x-1.08*side,4.24,z),(x-1.96*side,4.24,z)],.079,steel,8)
        tube((x,.06,z),(x,1.09,z),.185,metal)
        for y in [.67,.81]: tube((x,y,z),(x,y+.056,z),.19,teal)
        block(x-1.61*side,4.15,z,1.38,.14,.37,ink)
        block(x-1.61*side,4.067,z,1.27,.064,.305,white)
    for j in range(8):
        x=side*(11+j*5.9)
        for z in [-10,4]:
            h=rng.uniform(12,39)
            m.group('Skyline')
            block(x,h*.5,z,5.89,h,6.2,blue if j%2 else deep,.21)
            m.group('Arcade')
            for k in [3.8,6.3,12.6]:
                block(x,k,z,6,.14,6.54,amber if j%3 else teal)
    for z in [13.,-16.5]:
        # Exterior expansion joints and public utilities.
        for i in range(3):
            x=side*(5.72-i*.16)
            p([(x,0,z),(x,3.8,z),(x+side*.38,4.7,z),(x+side*.38,8,z)],.062,steel,7)
# Rear residential tower and lift gates.
m.group('Skyline')
for x in range(-3,4):
    block(6.5*x,12,18,6.48,25,5,blue if x%2 else ink,.16)
for j in range(-2,3):
    block(j*7.9,9,-29,7.7,18+abs(j)*3,8,blue,.28)
m.group('Arcade')
for s in [-1,0,1]:
    x=4*s
    block(x,2.2,14.5,4,4.4,.72,metal)
    block(x,1.56,14.12,2.76,3.13,.14,ink,.19)
    for k in [-1,1]:
        block(x+k*.61,1.42,14.,1.16,2.8,.16,blue)
        block(x+k*1.34,1.62,13.91,.068,2.92,.1,amber if s else teal)
    block(x,3.14,13.91,2.79,.084,.085,amber if s else teal)
# Short, independent service and stair lanes that meet at the tram stop.
for s in [-1,1]:
    x=s*2.36
    block(x,1.29,10.48,.77,2.58,4.48,deep,.18)
    block(x,2.56,10.48,.86,.12,4.56,amber if s<0 else teal)
    for z in [8.52,10,11.9]:
        tube((x,2.64,z),(x,3.4,z),.065,metal)
    block(x,3.41,10.41,1.01,.14,4.56,deep)
    for y in [.34,.53,1.91]: block(x,y,10.48,.815,.064,4.52,metal)
# Overhead high line and its supports.
for z in [-9.46,-10.65]:
    block(0,6.56,z,70,.46,.39,deep)
    block(0,6.52,z+.211,70,.057,.076,teal)
block(0,6.95,-10,70,.42,2.94,metal)
for x in range(-27,29,11):
    p([(x,.01,-10),(x,5.45,-10),(x-1.2,6.44,-10)],.43,metal,8)
    p([(x,4.86,-10),(x+1.2,6.44,-10)],.34,metal,8)
    for y in [1.71,5.2]: tube((x,y,-10),(x,y+.117,-10),.45,amber)
for j in range(14):
    z=rng.uniform(-18,10)
    wire(np.array([-6.5,rng.uniform(6,12),z]),np.array([6.5,rng.uniform(6,12),z+rng.uniform(-3,3)]),rng.uniform(.72,2.1))
# Night market. Broken runs of thermal duct, service gantries and suspended festoons.
m.group("Market")
for side in [-1,1]:
    for j in range(3):
        x=side*(5.63-.23*j)
        y=5.1+.19*j
        p([(x,9.3,-17),(x,y+.6,-17),(x,y,-16.3),(x,y,-7.2),(x,y+.5,-6.6),
           (x,8.9,-6.6),(x,9.3,-6),(x,9.3,.52),(x,8.84,1.1),(x,y,1.1),(x,y-.35,1.56),(x,y-.35,12.7)],.142-j*.023,[steel,ink,'ac4125'][j],8)
        for z in [-15,-13,-10,-8,2,4,8,11]:
            h=y if z<0 else y-.35
            tube((x,h,z),(x,h,z+.095),.17-j*.023,ink)
    for z in [-14.,-7.65,2.1,7.]:
        x=side*5.73
        block(x,6.42,z,1.76,.17,3.83,deep)
        for y in [6.9,7.39]:
            tube((side*4.9,y,z-1.88),(side*4.9,y,z+1.88),.035,steel)
        for i in range(7):
            a=z-1.87+i*.622
            tube((side*4.9,6.49,a),(side*4.9,7.44,a),.031,metal)
    # Signal hoods on opposite corners of the crossing.
    x=side*5.3
    z=.05 if side<0 else -6
    p([(x,.86,z),(x,3.42,z),(x-side*.47,3.93,z),(x-side*2.35,3.93,z)],.075,'bf6e21',8)
    block(x-side*1.86,3.66,z,1.34,.56,.42,ink,.12)
    for k in range(3):
        a=x-side*1.86+(k-1)*.41
        tube((a,3.66,z-.235),(a,3.66,z+.235),.16,[red,metal,deep][k])
    for k in range(6):
        tube((x,1.06+k*.17,z),(x,1.15+k*.17,z),.083,ink)
# Uneven strings of warm bulbs across the pedestrian zones.
for z,top,drop in [(-14.35,5.2,.96),(-7.3,5.57,.97),(2.21,6.1,1.28),(7.7,6.72,1.57)]:
    wire(np.array([-6.,top,z]),np.array([6.,top-.63,z+1.85]),drop,ink,.027)
    for j in range(1,18):
        t=j/18
        x,y,a=12*t-6,top-.63*t-4*t*(1-t)*drop,z+t*1.85
        tube((x,y,a),(x,y-.115,a),.045,ink)
        o((x,y-.144,a),(.136,.172,.136),white if j%3 else amber,n=8,h=4)
# Noodle counters with vent stacks, steamers, crockery and fabric shop curtains.
for side,z in [(-1,2.4),(1,-14.5)]:
    m.transform((side*6.92,0,z),(0,-side*pi/2,0))
    block(0,.52,.76,4.76,1.04,.64,ink,.1)
    block(0,1.04,.89,4.91,.132,.69,'ba6135')
    for j in range(13):
        block((j-6)*.35,.55,1.092,.27,.68,.054,'864326')
    block(0,.94,1.104,4.59,.041,.046,amber)
    for x in [-1.88,-1.45,-1.02,1.6]:
        l([(1.1,.07,.07),(1.18,.142,.142),(1.22,.15,.15)],cream,10,center=(x,0,.92))
        tube((x-.04,1.19,.88),(x+.135,1.455,.87),.011,red)
    for i in range(3):
        tube((.82,1.1+i*.141,.88),(.82,1.23+i*.141,.88),.262,steel)
    for j in range(8):
        x=(j-3.5)*.597
        block(x,2.28,.81,.56,.94,.045,'962738' if j%2 else 'b73427')
        block(x,1.91,.839,.53,.031,.026,cream)
        tube((x,2.27,.848),(x,2.27,.869),.143,cream)
    m.transform()
# Portal at the far end of the market.
m.group('Dock')
block(0,2.4,-20.4,13.85,4.8,1.66,deep,.26)
for x in [-5,-3,3,5]:
    block(x,2.05,-19.58,1.87,3.9,.45,metal)
    for i in range(11): block(x,.55+.26*i,-19.32,1.56,.14,.1,ink)
for side in [-1,1]:
    x=side*1.98
    p([(x,.04,-19.23),(x,3.23,-19.23),(side*1.55,3.71,-19.23),(0,3.71,-19.23)],.12,amber,10)
    block(.94*side,1.6,-19.43,1.74,3.14,.33,blue)
    for j in range(5): block((.25+.29*j)*side,.37,-19.23,.14,.29,.12,amber)
block(0,4.33,-18.96,8.39,.31,2.39,metal)
block(0,4.18,-17.74,8.42,.09,.13,amber)
l([(0,.64,.56),(.18,.67,.59),(.42,.43,.38),(1.05,.37,.31),(1.23,.61,.54),(1.36,.62,.56)],metal,16,.47,center=(0,0,-17.94))
for y in [.28,1.31]: hoop(0,y,-17.94,.66,amber,.028)
m.save('district')
# Wheel pods, glazing, luminous chassis and rear light bar.
start()
l([(.2,.82,1.94),(.36,.99,2.26),(.64,.99,2.26),(.8,.96,2.02),(.88,.9,1.75)],metal,16,.38)
l([(.83,.88,1.5,0,.24),(1.36,.7,.91,0,.47),(1.4,.69,.8,0,.46)],'072942',16,.42)
block(0,1.41,.4,1.37,.063,1.71,steel)
for s in [-1,1]:
    block(.55*s,.68,-2.208,.68,.114,.11,white)
    block(.52*s,.65,2.212,.81,.115,.115,red)
    block(.988*s,.47,0,.05,.058,3.93,teal)
    for z in [-1.34,1.37]:
        for x,r,col in [(.937,.369,ink),(1.041,.232,metal),(1.068,.15,teal)]:
            tube((s*(x-.059),.372,z),(s*(x+.053),.372,z),r,col)
    block(s*.903,1.016,.26,.064,.067,2.52,ink)
    block(s*.891,.798,.02,.061,.084,3.54,amber)
    for z in [-.95,.28,1.26]:
        p([(s*.88,.87,z),(s*.672,1.38,z+.12)],.045,metal,6)
    block(s*1.04,.96,-.95,.23,.093,.142,steel)
    for z in [-1.34,1.37]:
        tube((s*1.095,.372,z),(s*1.14,.372,z),.106,ink)
block(0,1.53,.21,.63,.17,.34,amber)
for j in range(3): block(0,.35+j*.067,-2.243,1.24,.037,.081,ink)
m.save('cab')
start()
l([(.03,.61,2.39),(.34,1.12,2.72),(.56,1.17,2.36),(.76,.86,1.75)],deep,18,.63)
o((0,.63,-.33),(1.61,1.28,3.34),'193854',n=16,h=7)
for side in [-1,1]:
    p([(side*.24,.34,-2.7),(side*.9,.4,-1.69),(side*1.12,.41,.27),(side*.87,.51,1.89)],.047,teal)
    for z in [-1.24,1.32]:
        x=side*1.29
        tube((side*.67,.33,z),(x,.33,z),.16,metal)
        tube((x,.16,z),(x,.52,z),.46,blue)
        for y in [.126,.493]: hoop(x,y,z,.462,teal,.052)
        tube((x,.08,z),(x,.14,z),.32,white)
    p([(side*.74,.51,1.42),(side*1.24,1.35,2.12),(side*.82,.42,2.49)],.123,steel,6)
block(0,.47,2.41,1.49,.109,.13,red)
m.save('skimmer')
start()
o((0,0,0),(.68,.35,.55),deep,k=.55)
for s in [-1,1]:
    for q in [-1,1]:
        x,z=s*.47,q*.33
        tube((0,0,0),(x,.076,z),.046,steel)
        hoop(x,.074,z,.213,teal,.027)
        hoop(x,.08,z,.174,metal,.028)
        tube((x,.04,z),(x,.118,z),.051,ink)
block(0,0,-.268,.39,.066,.059,amber)
block(0,-.25,0,.37,.28,.31,amber)
m.save('drone')

# Raincoat and articulated legs are separate meshes, pivoted at hip height.
start()
for s in [-1,1]:
    m.group('Left' if s<0 else 'Right')
    x=s*.112
    l([(-.801,.058,.081,x,0),(-.59,.065,.09,x,0),(-.48,.078,.093,x,-.02),(-.39,.084,.093,x,-.02),(0,.105,.106,x,0)],deep,10)
    o((x,-.842,-.043),(.16,.14,.29),ink,n=10,k=.56,h=5)
    o((x,-.889,-.05),(.163,.035,.28),steel,n=8,k=.5,h=4)
m.group('Body')
l([(.607,.28,.218),(.818,.257,.185),(1.142,.19,.143),(1.381,.234,.146),(1.437,.155,.137),(1.474,.084,.096)],'654973',14,.78)
l([(.645,.279,.219),(.677,.276,.218)],cream,14,.78)
for s in [-1,1]:
    p([(s*.112,1.404,.11),(s*.148,1.283,.182),(s*.183,.833,.146),(s*.195,.623,.181)],.019,ink,6)
    p([(s*.21,.827,.103),(s*.228,.787,-.087),(s*.184,1.014,-.079)],.023,deep,5)
o((0,1.607,-.136),(.224,.073,.059),'0a1021',n=10,h=4)
block(0,1.612,-.165,.139,.014,.013,teal)
o((0,1.606,-.023),(.226,.292,.239),'b2755e',n=12,h=7)
o((0,1.675,.019),(.308,.313,.309),'654973',n=12,h=7)
o((0,1.572,-.117),(.19,.109,.081),ink,n=10,h=6)
o((0,1.455,0),(.39,.164,.39),deep,n=14,h=6)
block(0,1.192,.174,.307,.399,.139,metal)
block(0,1.241,.252,.24,.033,.019,amber)
p([(-.17,1.348,0),(-.287,1.11,0),(-.28,.884,-.09)],.085,'654973',9)
p([(.16,1.35,0),(.289,1.157,-.04),(.24,1.39,-.238)],.082,'654973',9)
tube((.235,1.29,-.238),(.235,2.25,-.238),.014,ink)
o((.237,1.406,-.238),(.093,.14,.113),ink,n=9,h=4)
for a in np.linspace(0,tau,13)[:-1]:
    p([(.235+r*cos(a),h,-.238+r*sin(a)) for r,h in [(0,2.24),(.48,2.14),(.825,1.912)]],.008,steel,4)
hoop(.235,1.912,-.238,.828,teal,.011)
m.group('Canopy')
l([(1.913,.828,.828),(2.14,.48,.48),(2.24,.013,.013)],teal,12,center=(.235,0,-.238))
m.save('walker')
start()
for i in [-1,0,1]:
    x=i*7.9
    block(x,1.24,0,7.76,2.44,2.17,deep,.38)
    for k in range(-3,4):
        block(x+k,1.39,1.08,.88,.84,.062,white if (i+k)%4 else teal,.03)
    block(x,.65,1.087,7.3,.102,.056,red)
    block(x,.19,1.09,7.28,.069,.043,teal)
m.save('tram')

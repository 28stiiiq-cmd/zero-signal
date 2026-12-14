"""Interior sets. Shared fabrication profiles for the residential block."""
from surface import Mesh, sin, cos, pi, tau, np
night='0e1627'
steel='41536d'
metal='26354a'
trim='718097'
ceramic='c0c6c5'
amber='ffac3a'
signal='61fff8'
heat='ffda88'
blue='23516b'
wood='a96843'

def ring(pos,r,minor,col,orient='xz',end=tau,begin=0,steps=40):
    x,y,z=pos
    pts=[]
    for a in np.linspace(begin,end,steps+1):
        u,v=r*cos(a),r*sin(a)
        pts.append((x+u,y,z+v) if orient=='xz' else (x+u,y+v,z))
    p(pts,minor,col,6)

def frame(x,y,z,w,h,r,t,col):
    pts=[]
    for i in range(4):
        a=i*pi/2
        for angle in np.linspace(a,a+pi/2,8):
            dx=(w/2-r)*(1 if i in (0,3) else -1)
            dy=(h/2-r)*(1 if i in (0,1) else -1)
            pts.append((x+dx+r*cos(angle),y+dy+r*sin(angle),z))
    p(pts+[pts[0]],t,col,8)

def cable(x,y,z,key):
    p([(x,y,z),(x+.12,y-.26,z+.1),(x+.31,y-.46,z+.16),(x+.51,y-.58,z+.16),(x+.86,y-.61,z+.15),(x+1.28,y-.29,z),(x+1.57,y,z-.03)],.019,key)

def plant(x,y,z,scale):
    l([(y,.12*scale,.12*scale,x,z),(y+scale*.23,.17*scale,.17*scale,x,z),(y+scale*.29,.16*scale,.16*scale,x,z)],'b86e4a',14)
    l([(y+.262*scale,.176*scale,.176*scale,x,z),(y+scale*.284,.178*scale,.178*scale,x,z)],'eca965',14)
    for i in range(15):
        u=i*2.39
        h=.34+.17*cos(i*.7)
        k=.25-.14*cos(i*.7)
        pts=[(x+cos(u)*k*t*scale,y+(.28+h*(1-(1-t*1.35)**2))*scale,z+sin(u)*k*t*scale) for t in (0,.23,.54,.88,1.08)]
        p(pts,[(w*scale,.013*scale) for w in (.01,.035,.063,.042,.001)],['28746c','55ad81','96c56c'][i%3],6,ref=(cos(u),0,sin(u)))

def lamp(x,y,z):
    p([(x,3.54,z),(x,y+.1,z)],.013,night)
    l([(y-.13,.253,.253,x,z),(y-.08,.247,.247,x,z),(y+.05,.14,.14,x,z),(y+.09,.07,.07,x,z),(y+.16,.05,.05,x,z)],wood,22)
    ring((x,y-.13,z),.24,.014,amber)
    o((x,y-.139,z),(.46,.13,.46),heat,n=20)

def gate(col):
    for w,h,r,d,z,c in [(2.8,3.3,.52,.085,.12,night),(2.6,3.1,.45,.042,.164,steel),(2.44,2.94,.39,.031,.18,col),(2.32,2.82,.33,.06,.182,night)]:
        frame(0,1.34,z,w,h,r,d,c)
    for s in [-1,1]:
        b((.55*s,1.29,.135),(1.085,2.58,.096),.045,steel)
        b((.55*s,1.22,.19),(.95,1.86,.057),.026,metal)
        b((.55*s,1.36,.222),(.82,1.44,.05),.022,'34465b')
        for q in range(5): b((.55*s,.51+q*.067,.252),(.62,.031,.02),.007,night)
        b((.32*s,1.8,.26),(.12,.48,.034),.014,night)
        b((.32*s,1.81,.281),(.056,.35,.017),.008,col)
        b((.94*s,1.4,.259),(.04,1.3,.018),.008,trim)
        for q in range(6): b((s*(.24+.12*q),.158,.205),(.043,.16,.03),.007,amber,(0,0,-.52))
    b((0,2.456,.227),(.51,.227,.091),.04,night)
    for s in [-1,1]: b((s*.062,2.442,.279),(.16,.038,.02),.006,col,(0,0,-s*.59))
    b((1.56,1.32,.19),(.224,.558,.142),.06,night)
    for i in [0,1]:
        ring((1.56,1.26+i*.18,.267),.067,.01,col,'xy',steps=18)
    b((0,.026,.29),(2.47,.05,.53),.025,trim)

def shell(hall):
    m.group('Deck')
    b((0,-.08,0),(9.22,.14,7.24),.03,night)
    for i in range(12):
        c=['34475b','324459','35495d'][i%3] if hall else ['674b45','714f43','604742','775646'][i%4]
        b((0,-.036,i*.6-3.3),(9.1,.075,.592),.015,c,res=1)
        for j in [-1,1]:
            x=2.06*j+.74*(i%3)-.74
            b((x,.001,i*.6-3.3),(.009,.004,.58),.001,night,res=1)
    m.group('Roof')
    b((0,3.65,0),(9.4,.2,7.3),.08,night)
    for i in [-2,0,2]:
        b((0,3.48,i),(8.86,.22,.21),.09,metal)
        b((0,3.363,i),(4,.027,.059),.01,'76949c')
    for key,x,z,a,w in [('North',0,-3.54,0,9.12),('South',0,3.54,pi,9.12),('East',4.54,0,-pi/2,7.12),('West',-4.54,0,pi/2,7.12)]:
        m.group(key)
        m.transform((x,0,z),(0,a,0))
        b((0,1.78,-.108),(w,3.65,.24),.091,metal)
        for i in [-1,1]:
            b((i*w*.488,1.75,.082),(.23,3.5,.23),.092,night)
            p([(i*w*.472,.14,.164),(i*w*.472,3.36,.164)],.028,steel)
        for y,r,tint in [(.12,.102,night),(.271,.025,steel),(3.43,.146,night),(3.26,.044,steel)]:
            p([(-w/2,y,.07),(w/2,y,.07)],r,tint,10)
        for i in range(-2,3):
            b((i*w*.184,1.74,.026),(w*.18,2.89,.036),.015,'2e4158',res=1)
        # Service conduits attached to the wall groups for correct cutaways.
        if key in ['West','East'] or hall:
            for i in [0,1]:
                y=3.08+i*.105
                p([(-w*.48,y,.145),(w*.48,y,.145)],.038,steel if i else night)
            for x1 in range(-3,4):
                b((x1,3.126,.157),(.061,.244,.09),.02,trim)
            for k in range(3):
                x1=-w*.442+k*w*.3
                p([(x1,.245,.144),(x1+w*.253,.245,.144)],.013,signal if key=='East' else 'ff2168')
        if hall:
            if key in ['North','South']:
                gate(signal if key=='North' else amber)
                for side in [-1,1]:
                    for i in range(3):
                        x1=side*(3.25+.147*i)
                        r=.061 if i else .084
                        p([(x1,.09,.16),(x1,2.52,.16),(x1+.165*side,2.77,.16),(x1+.165*side,3.46,.16)],r,steel if i else night,10)
                        for y in [.54,2.22]:
                            o((x1,y,.16),(r*2.35,.098,r*2.35),trim,k=.49,n=12,h=4)
                    # Backplane under each advertising panel.
                    sx=2.48 if side>0 else -2.32
                    frame(sx,1.66,.135,1.383,2.379,.067,.038,night)
                    for i in range(6):
                        b((sx-.52+i*.111,.412,.141),(.043,.081,.033),.009,amber,(0,0,-.48))

            else:
                for i in [-2,0,2]:
                    frame(i,1.64,.1,1.8,2.48,.29,.052,night)
                    for j in range(7):
                        b((i,.76+j*.22,.091),(1.42,.09,.102),.043,steel)
                    b((i,2.37,.12),(1.21,.074,.035),.01,amber)
        elif key=='East':
            m.pivot[2]=1.46
            gate(amber)
            m.pivot[2]=0
            for i in [0,1]:
                cable(-3.06,3.27+i*.14,.25,night if not i else steel)
            for i in range(11):
                b((-1.9,.61+i*.187,.149),(1.79,.084,.144),.04,wood)
        elif key=='West':
            for j in range(2):
                b((-2.38,1.49,.117+j*.073),(1.41-.19*j,2.51-.16*j,.09),.043,night if not j else '76acbc')
            frame(-2.38,1.49,.24,1.16,2.29,.31,.019,heat)
            for i in [0,1]:
                b((-2.39+i*.21,1.6,.247),(.04+i*.06,1.58,.012),.005,'a9c5cc',(0,0,-.24))
            cable(-1.17,3.34,.21,night)
            cable(-.88,3.48,.24,steel)
            for j in range(12):
                b((1.65+j*.131,1.7,.12),(.076,2.75,.11),.033,wood)
        elif key=='North':
            frame(-.61,1.978,.139,5.84,2.54,.29,.12,night)
            frame(-.61,1.978,.229,5.77,2.51,.19,.031,trim)
            for dx in [-2.26,1,1.98]:
                b((dx,1.93,.185),(.063,2.56,.116),.028,night)
            for j in range(6):
                b((-.61,3.21-j*.081,.32),(5.85,.049,.153),.016,steel,(.33,0,0))
            b((-.61,.718,.191),(6.1,.115,.382),.053,wood)
            for x0 in [-3.88,3.67]:
                for j in range(3):
                    p([(x0+j*.105,.1,.132),(x0+j*.105,3.49,.132)],.041,trim if j==1 else night)
            for i in range(3): cable(2.36,3.24+i*.1,.28,night)
            p([(-3.34,.682,.394),(1.96,.682,.394)],.012,signal)
            lamp(-3.64,2.12,.84)
            plant(-1.33,.79,.27,.68)
            b((3.11,2.45,.24),(1.39,.075,.37),.031,wood)
            for j in range(7):
                h=.28+.034*(j%3)
                b((2.61+j*.1,2.49+.5*h,.221),(.084,h,.177),.016,[rust,steel,ceramic][j%3])
            plant(3.54,2.49,.22,.73)
        else:
            for x0 in [-2.75,-1.62,-.49]:
                b((x0,1.45,.23),(1.074,2.86,.38),.104,steel)
                frame(x0,1.45,.43,.93,2.59,.18,.018,night)
                for j in range(6):
                    b((x0,2.03+j*.071,.437),(.63,.041,.018),.008,night)
                b((x0+.29,1.28,.44),(.065,.48,.047),.021,amber)
            cable(.44,3.25,.25,night)
            lamp(2.37,2.15,.42)
            plant(3.71,0,.62,1.92)
        m.transform()

def bed():
    m.group('Bed')
    m.transform((-2.87,0,-1.85))
    b((0,.214,0),(1.97,.386,2.67),.172,wood)
    b((0,.317,0),(2.042,.124,2.692),.06,night)
    b((0,.515,0),(2.044,.32,2.68),.15,ceramic)
    for s in [-1,1]:
        o((s*.462,.738,-.866),(.924,.279,.627),'cfced0',(-.12,s*.115,s*.042),k=.6,n=24,h=12)
    def quilt(x,y,z,t):
        return x, y+.037*cos(x*8+z*2)+.018*sin(z*9+x*3)+.011*sin(17*x-5*z),z+.056*sin(x*5.2)
    o((0,.655,.362),(2.174,.299,2.023),'527395',k=.34,n=56,h=18,warp=quilt)
    o((0,.754,-.551),(2.19,.202,.348),'7d9bb2',k=.46,n=42,h=10,warp=quilt)
    for i in range(2): o((0,.713,1.127-i*.147),(2.198,.248,.096 if not i else .048),'db824c',k=.37,n=36,h=8,warp=quilt)
    m.transform()
    m.group('Table')
    m.transform((-3.731,0,.38))
    l([(0,.423,.423),(.09,.47,.47),(.16,.436,.436),(.21,.349,.349),(.794,.349,.349),(.842,.405,.405)],metal,24)
    for i in range(4): ring((0,.299+i*.13,0),.35,.014,steel,steps=24)
    o((0,.887,0),(1.088,.107,1.088),wood,k=.65,n=28,h=6)
    b((0,1.227,0),(.68,.553,.075),.035,ceramic,(-.13,0,0))
    b((0,1.249,.055),(.601,.424,.028),.012,blue,(-.13,0,0))
    for s in [-1,1]:
        o((s*.116,1.164,.092),(.22,.176,.025),rust if s<0 else trim)
        o((s*.116,1.278+s*.028,.081),(.168,.181,.036),night)
        o((s*.116,1.259+s*.028,.099),(.122,.124,.026),'efb788')
    plant(.324,.948,.021,.64)
    m.transform()

def desk():
    m.group('Desk')
    m.transform((2.612,0,-2.772))
    for s in [-1,1]:
        for q in [-1,1]:
            p([(s*1.04,.04,.418*q),(s*.996,.15,.4*q),(s*.86,.816,.3*q)],.065,steel)
        b((s*1.04,.046,0),(.196,.084,1.014),.039,night)
    b((0,.825,0),(2.726,.152,1.147),.075,wood)
    b((0,.767,0),(2.669,.089,1.089),.04,night)
    b((0,.785,.558),(2.356,.017,.031),.008,amber)
    o((0,.93,-.185),(.709,.06,.399),steel,k=.55)
    p([(0,.916,-.23),(0,1.379,-.283)],.093,metal)
    b((0,1.521,-.196),(1.84,.889,.159),.079,night)
    b((0,1.521,-.111),(1.709,.773,.03),.014,'12364e')
    frame(0,1.521,-.083,1.663,.733,.081,.013,signal)
    for i in range(33):
        x=(i-16)*.042
        h=.035+.48*abs(cos(6*x)*cos(i*1.89))*(1-abs(x))
        b((x,1.52,-.082),(.023,h,.018),.008,signal,res=1)
    for j in range(4):
        b((-.657+j*.073,1.795,-.076),(.053,.018,.012),.005,amber)
        b((.596+j*.051,1.24,-.076),(.031,.012,.012),.005,signal)
    b((0,.937,.309),(1.003,.064,.305),.03,night)
    for i in range(13):
        for j in range(3):
            b((i*.069-.414,.974,.219+.076*j),(.062,.025,.067),.008,trim if j else blue,res=1)
    for x in [-1.079,1.079]:
        b((x,1.156,-.1),(.26,.521,.31),.064,night)
        ring((x,1.093,.055),.091,.011,steel,'xy',steps=18)
        ring((x,1.313,.055),.039,.006,amber,'xy',steps=15)
    p([(1,.828,.219),(1.334,.752,0),(1.474,.351,-.21),(1.471,.071,-.317),(1.32,.031,-.511),(.75,.042,-.61)],.022,night)
    l([(.9,.086,.086,.963,.309),(1.088,.103,.103,.963,.309)],ceramic,16)
    ring((.968,1.089,.309),.104,.008,night,steps=16)
    ring((1.063,1.011,.303),.063,.014,ceramic,'xy',steps=16)
    m.transform()

def landing():
    m.group('Deck')
    for s in [-1,1]:
        for i in range(8):
            b((.33*s,.009,-2.14+i*.68),(.622,.008,.061),.003,trim,(0,-s*.49,0),res=1)
        b((1.47*s,.009,0),(.052,.009,6.65),.004,signal)
        b((1.67*s,.009,0),(.014,.009,6.65),.004,steel)
    for s in [-1,1]:
        m.group('East' if s==1 else 'West')
        for z in [-2,0,2]:
            for dx,r,col in [(0,.28,night),(-.116,.162,steel),(-.24,.054,amber)]:
                p([((3.38+dx)*s,.032,z),((3.38+dx)*s,2.156,z),((3.316+dx)*s,2.49,z),((3.04+dx)*s,2.81,z),((2.69+dx)*s,3.16,z),((2.54+dx)*s,3.48,z)],r,col,12)
            for i in range(7):
                theta = -pi*.5-.20+i*.18
                x = (3.38+cos(theta)*.279)*s
                b((x,1.935,z-sin(theta)*.28),(.032,.122,.023),.006,trim,(0,s*theta,.19))
            for y in [.25,.41,2.08]:
                ring((3.38*s,y,z),.28,.049,trim,steps=20)
        m.group('Roof')
        for row in [-2,0,2]:
            for i in [0,1,2]:
                path=[(s*(1.9+.08*i),3.29,row-1.11),(s*2.41,2.92+i*.097,row-.92),(s*2.93,2.62+i*.11,row-.46),(s*3.1,2.48+i*.13,row)]
                p(path,.018 if i else .031,night if i else steel)
        for j in range(3):
            p([(s*(1.71+j*.27),3.24,-3.44),(s*(1.71+j*.27),3.24,3.44)],.112,steel if j!=1 else night,12)

rust='b65035'
for hall in (False,True):
    m=Mesh()
    l,p,o,b=m.loft,m.path,m.oval,m.bevel
    shell(hall)
    if hall:
        landing()
    else:
        bed()
        desk()
        m.group('Deck')
        l([(.009,1.55,1.55,0,.62),(.027,1.55,1.55,0,.62)],'263850',64)
        for rad,th,col in [(1.46,.014,'cc8052'),(1.412,.01,trim),(1.038,.016,steel),(.4,.014,trim)]: ring((0,.029,.62),rad,th,col,steps=64)
        for j in range(5): ring((0,.029,.62),1.27,.033,steel,end=j*1.257+1.024,begin=j*1.257,steps=16)
    m.save('landing' if hall else 'studio')

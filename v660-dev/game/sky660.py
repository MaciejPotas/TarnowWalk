"""Portable scalar bake of WIP64x twilight. Python RNG for noise lattice.
The rendered panorama is checked into k63/dusk.rgba. Regenerate with python game/sky660.py.
"""
from pathlib import Path
from array import array
import math,random,functools,hashlib
WIDTH,HEIGHT=1536,768
def clip(v,a,b):return max(a,min(b,v))
@functools.lru_cache(None)
def lattice(w,h,seed):
    rng=random.Random(seed)
    return array("f",(rng.random() for _ in range((h+1)*w)))
def noise(x,y,w,h,seed):
    grid=lattice(w,h,seed)
    x*=w;y=clip(y*h,0.,h-.000001)
    i,j=math.floor(x),int(y)
    a=x-i;b=y-j
    a*=a*(3-2*a);b*=b*(3-2*b)
    left=j*w+i%w;right=j*w+(i+1)%w
    return (grid[left]*(1-a)+grid[right]*a)*(1-b)+(grid[left+w]*(1-a)+grid[right+w]*a)*b
def sample(x,y):
    lon = 2*math.pi*x
    # Project view directions onto two cloud decks at different heights.
    # Limit the far field at grazing angles so its wrinkles do not alias.
    angle = math.pi*(.5-y)
    reach = math.cos(angle)/math.sqrt(.016 + math.sin(angle)**2)
    u, v = reach*math.cos(lon), reach*math.sin(lon)

    def field(a, b, frequency, seed):
        # The offsets keep the sample domain inside the noise lattice.
        return noise(.5+a/24., .5+b/24., frequency, frequency, seed)-.5
    warp = field(u, v, 18, 497)
    p = .82*u + .23*v + .34*warp
    q = -.30*u + 1.08*v + .20*field(v, u, 22, 784)
    cloud = 0.
    for i, amplitude in enumerate((.47,.31,.184,.128,.077,.037)):
        cloud += amplitude*field(p, q, 73<<i, 6507+i)
    # Wisps above the lower deck cross it at an angle. A low sun colours
    # their underside while the dense centre of a cloud remains blue.
    wisps = field(.55*u+.46*v, .53*v-.81*u, 142, 928)
    thin = field(.71*u+.3*v, v-.36*u, 313, 342)
    # The upper sheet is softer and broader. Sample the lower sheet
    # towards the sun for self-shadowing and a thin pink sunward rim.
    sun = (.5+.5*math.cos(lon-1.855))**4
    high = noise(x, y+.018*warp, 24, 76, 5287)-.5
    volume = cloud+.145*wisps+.09*thin+.11*high
    thickness=clip(.45+2.55*volume,0.,1.)
    breaks=thickness*thickness*(3.-2.*thickness)
    facing=field(p-.074,q+.039,73,6507)
    edge=clip(.38+2.8*(.47*facing+.15*wisps-volume),0.,1.)
    rim=math.exp(-((volume+.044)/.074)**2)*(.33+.67*edge)
    glow=math.exp(-((angle-.208)/.176)**2)*sun*(.57+.45*rim+.17*thin)
    light=clip(1.02*cloud+.41*wisps+.24*thin+.296*high+.175*rim-.057,-.37,.45)
    # Retain a colder base in the blue gaps and soften the wisps near
    # the horizon. Everything is baked once, no extra shader reads.
    pole = min(1.,y*5.)
    # In the upper half, return more blue-hour colour between the
    # clouds. Keep the wash at low altitude close to the setting sun.
    rise = clip((angle-.28)/.43,0.,1.)
    rise = rise*rise*(3.-2.*rise)
    cold = rise*(1.-.8*sun)
    alpha = clip(.59+.225*breaks+.12*glow+.033*cold,.0,.97)*pole
    light = light*(.73+.54*rise)
    light += .12*rise*field(p*.67,q*.47,54,372)
    light *= 1.-.18*sun
    # Sky behind the clouds deepens away from the setting sun.
    # A thin upper deck moderates the white edge of the low clouds.
    # All fields are periodic in azimuth, including the sun-facing falloff.
    upper=clip((angle-.24)/.28,0.,1.)
    upper=upper*upper*(3.-2.*upper)
    shelter=(.5-.5*math.cos(lon-1.855))**.81
    band=upper*(1.-min(1.,abs(angle-.52)*.69))
    cold_sky=shelter*band
    stream=field(p+.076*warp,q*1.36,171,3271)
    streak=field(.67*p+.31*q,.17*p+1.53*q,286,9625)
    filament=.48*stream+.28*streak+.24*thin
    trough=clip(.51-.9*cloud-.38*wisps,.0,1.)
    depth=upper*(.052+.11*sun)*trough
    alpha=min(.97,alpha+pole*(.485*cold_sky+depth))
    light=light*(1.+.67*upper*sun-.58*cold_sky)+.11*filament*upper
    light+=upper*(.056-.325*cold_sky-.124*sun)
    # Sunlight diffused through the high, thinner sheet.
    scatter = (.5+.5*math.cos(lon-2.36))**8
    light+=upper*scatter*(.271+.038*breaks+.081*filament-.53*light)
    glow*=1.-.087*upper
    # Scattering through thin ice on the sunward deck. Keep the
    # streaks, but reduce cyan in the bright, translucent gaps.
    veil = scatter*upper
    sun_rim = clip(.85*sun+.52*scatter,0.,1.)
    sun_rim = sun_rim * clip(angle/.24,0.,1.)
    light += veil*(.075-.112*light)
    light -= .12*cold_sky*(1.-scatter)
    glow *= 1.+.065*sun
    return (int(clip(4+209*light+312*glow-17*rise+34*sun_rim*upper+4*sun_rim,0,255)),
            int(clip(24+175*light+106*glow+6*rise,0,255)),
            int(clip(45+130*light-32*glow+4*rise,0,255)),int(255*alpha))
if __name__=="__main__":
    data=bytearray(WIDTH*HEIGHT*4)
    for j in range(HEIGHT//2):
        for i in range(WIDTH):
            k=(j*WIDTH+i)*4
            data[k:k+4]=bytes(sample((i+.5)/WIDTH,(j+.5)/HEIGHT))
    dst=Path(__file__).parent/"k63/dusk.rgba"
    dst.write_bytes(data)
    print(dst,hashlib.sha256(data).hexdigest())


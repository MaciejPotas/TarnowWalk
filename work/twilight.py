"""Generate the equirectangular cloud layer from periodic noise at pack time."""
import numpy as np

WIDTH, HEIGHT = 1536, 768

def noise(x, y, width, height, seed):
    # Wrap in azimuth, clamp in altitude. Cubic interpolation makes the
    # panorama continuous across the meridian, also in its first derivative.
    rng = np.random.Generator(np.random.PCG64(seed))
    lattice = rng.random((height + 1, width))
    ox, oy = x * width, np.clip(y * height, 0, height - 1e-6)
    i, j = np.floor(ox).astype(int), np.floor(oy).astype(int)
    a, b = ox - i, oy - j
    a, b = a*a*(3-2*a), b*b*(3-2*b)
    left, right = i % width, (i+1) % width
    lo = lattice[j, left]*(1-a) + lattice[j, right]*a
    hi = lattice[j+1, left]*(1-a) + lattice[j+1, right]*a
    return lo*(1-b) + hi*b

def cloud_bytes():
    sky = np.zeros((HEIGHT, WIDTH, 4), dtype=np.uint8)
    x = (np.arange(WIDTH)[None, :] + .5)/WIDTH
    y = (np.arange(HEIGHT//2)[:, None] + .5)/HEIGHT
    lon = 2*np.pi*x
    # Project view directions onto two cloud decks at different heights.
    # Limit the far field at grazing angles so its wrinkles do not alias.
    angle = np.pi*(.5-y)
    reach = np.cos(angle)/np.sqrt(.016 + np.sin(angle)**2)
    u, v = reach*np.cos(lon), reach*np.sin(lon)

    def field(a, b, frequency, seed):
        # The offsets keep the sample domain inside the noise lattice.
        return noise(.5+a/24., .5+b/24., frequency, frequency, seed)-.5
    warp = field(u, v, 18, 497)
    p = .82*u + .23*v + .34*warp
    q = -.30*u + 1.08*v + .20*field(v, u, 22, 784)
    cloud = np.zeros_like(u)
    for i, amplitude in enumerate((.47,.31,.184,.128,.077,.037)):
        cloud += amplitude*field(p, q, 73<<i, 6507+i)
    # Wisps above the lower deck cross it at an angle. A low sun colours
    # their underside while the dense centre of a cloud remains blue.
    wisps = field(.55*u+.46*v, .53*v-.81*u, 142, 928)
    thin = field(.71*u+.3*v, v-.36*u, 313, 342)
    # The upper sheet is softer and broader. Sample the lower sheet
    # towards the sun for self-shadowing and a thin pink sunward rim.
    sun = (.5+.5*np.cos(lon-1.855))**4
    high = noise(x, y+.018*warp, 24, 76, 5287)-.5
    volume = cloud+.145*wisps+.09*thin+.11*high
    thickness=np.clip(.45+2.55*volume,0.,1.)
    breaks=thickness*thickness*(3.-2.*thickness)
    facing=field(p-.074,q+.039,73,6507)
    edge=np.clip(.38+2.8*(.47*facing+.15*wisps-volume),0.,1.)
    rim=np.exp(-((volume+.044)/.074)**2)*(.33+.67*edge)
    glow=np.exp(-((angle-.208)/.176)**2)*sun*(.57+.45*rim+.17*thin)
    light=np.clip(1.02*cloud+.41*wisps+.24*thin+.296*high+.175*rim-.057,-.37,.45)
    # Retain a colder base in the blue gaps and soften the wisps near
    # the horizon. Everything is baked once, no extra shader reads.
    pole = np.minimum(1.,y*5.)
    # In the upper half, return more blue-hour colour between the
    # clouds. Keep the wash at low altitude close to the setting sun.
    rise = np.clip((angle-.28)/.43,0.,1.)
    rise = rise*rise*(3.-2.*rise)
    cold = rise*(1.-.8*sun)
    alpha = np.clip(.59+.225*breaks+.12*glow+.033*cold,.0,.97)*pole
    light = light*(.73+.54*rise)
    light += .12*rise*field(p*.67,q*.47,54,372)
    light *= 1.-.18*sun
    # Sky behind the clouds deepens away from the setting sun.
    # A thin upper deck moderates the white edge of the low clouds.
    # All fields are periodic in azimuth, including the sun-facing falloff.
    upper=np.clip((angle-.24)/.28,0.,1.)
    upper=upper*upper*(3.-2.*upper)
    shelter=(.5-.5*np.cos(lon-1.855))**.81
    band=upper*(1.-np.minimum(1.,np.abs(angle-.52)*.69))
    cold_sky=shelter*band
    stream=field(p+.076*warp,q*1.36,171,3271)
    streak=field(.67*p+.31*q,.17*p+1.53*q,286,9625)
    filament=.48*stream+.28*streak+.24*thin
    trough=np.clip(.51-.9*cloud-.38*wisps,.0,1.)
    depth=upper*(.052+.11*sun)*trough
    alpha=np.minimum(.97,alpha+pole*(.485*cold_sky+depth))
    light=light*(1.+.67*upper*sun-.58*cold_sky)+.11*filament*upper
    light+=upper*(.056-.325*cold_sky-.124*sun)
    # Sunlight diffused through the high, thinner sheet.
    scatter = (.5+.5*np.cos(lon-2.36))**8
    light+=upper*scatter*(.271+.038*breaks+.081*filament-.53*light)
    glow*=1.-.087*upper
    # Scattering through thin ice on the sunward deck. Keep the
    # streaks, but reduce cyan in the bright, translucent gaps.
    veil = scatter*upper
    sun_rim = np.clip(.85*sun+.52*scatter,0.,1.)
    sun_rim = sun_rim * np.clip(angle/.24,0.,1.)
    light += veil*(.075-.112*light)
    light -= .12*cold_sky*(1.-scatter)
    glow *= 1.+.065*sun
    top = sky[:HEIGHT//2]
    top[:,:,0] = np.clip(4+209*light+312*glow-17*rise+34*sun_rim*upper+4*sun_rim,0,255)
    top[:,:,1] = np.clip(24+175*light+106*glow+6*rise,0,255)
    top[:,:,2] = np.clip(45+130*light-32*glow+4*rise,0,255)
    top[:,:,3] = 255*alpha
    return sky.tobytes()

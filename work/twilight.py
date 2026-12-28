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
    rim = np.exp(-((cloud+.064)/.105)**2)
    breaks = np.clip(.46+cloud*2.7+.23*wisps,.0,1.)
    sun = (.5+.5*np.cos(lon-1.855))**4
    belt = np.exp(-((angle-.236)/.162)**2)*sun
    glow = belt*(.63+.32*rim+.18*thin)
    high = noise(x, y+.018*warp, 24, 76, 5287)-.5
    light = np.clip(.73*cloud+.25*wisps+.13*thin+.093*rim+.25*high-.026, -.3,.37)
    # The sky blends a translucent layer. Fade all azimuthal
    # structure near the pole and the highest frequencies at the horizon.
    pole = np.minimum(1.,y*5.)
    alpha = np.clip(.56+.29*breaks+.18*glow,.0,.94)*pole
    top = sky[:HEIGHT//2]
    top[:,:,0] = np.clip(21+257*light+212*glow,0,255)
    top[:,:,1] = np.clip(39+218*light+73*glow,0,255)
    top[:,:,2] = np.clip(73+187*light-32*glow,0,255)
    top[:,:,3] = 255*alpha
    return sky.tobytes()

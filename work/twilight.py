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
    altitude = .5-y
    stretch = y + .006*np.sin(lon*4) + .020*noise(x, y, 16, 11, 323)
    haze = np.zeros_like(stretch)
    for i, amplitude in enumerate((.20, .21, .22, .16, .116, .085, .042)):
        haze += amplitude*(noise(x, stretch, 17<<i, 30<<i, 6507+i) - .5)
    streaks = noise(x, stretch, 41, 106, 653)
    # Broad shadows between broken cloud shelves, with bright, thinner
    # fringes. Keep the warm strip restricted to the side facing sunset.
    bank = noise(x+.013*haze, stretch+.023*haze, 10, 21, 710)-.5
    light = np.clip(.39*bank + .77*haze + .06*(streaks-.5), -.38, .44)
    coverage = np.clip(.42+.96*haze+.23*(streaks-.5), .046, .83)
    # A thin peach horizon under cooler cirrus. Fade both at the zenith.
    belt = np.exp(-((altitude-.070)/.062)**2) * (.5+.5*np.cos(lon-1.855))**4
    glow = belt*(.74+.26*streaks)
    alpha = np.minimum(.88,coverage + .58*glow)*np.clip(y*5,0,1)
    top = sky[:HEIGHT//2]
    top[:,:,0] = np.clip(46+206*light+183*glow,0,255)
    top[:,:,1] = np.clip(68+185*light+57*glow,0,255)
    top[:,:,2] = np.clip(104+156*light-21*glow,0,255)
    top[:,:,3] = 255*alpha
    return sky.tobytes()

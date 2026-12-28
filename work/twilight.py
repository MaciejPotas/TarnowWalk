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
    for i, amplitude in enumerate((.27, .23, .20, .14, .096, .065, .038)):
        haze += amplitude*(noise(x, stretch, 11<<i, 23<<i, 6507+i) - .5)
    streaks = noise(x, stretch, 27, 119, 653)
    coverage = np.clip(.25+1.57*haze+.20*(streaks-.5), .01, .76)
    # A thin peach horizon under cooler cirrus. Fade both at the zenith.
    belt = np.exp(-((altitude-.049)/.066)**2) * (.5+.5*np.cos(lon-1.92))**4
    glow = belt*(.74+.26*streaks)
    alpha = np.minimum(.88,coverage + .38*glow)*np.clip(y*5,0,1)
    top = sky[:HEIGHT//2]
    top[:,:,0] = np.clip(115+64*haze+132*glow,0,255)
    top[:,:,1] = np.clip(155+48*haze+36*glow,0,255)
    top[:,:,2] = np.clip(213+32*haze-54*glow,0,255)
    top[:,:,3] = 255*alpha
    return sky.tobytes()

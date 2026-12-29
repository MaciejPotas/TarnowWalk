"""Check restaurant lamps and place settings in actual Godot captures.

python work/tests/restaurant_probe.py frames/static [frames/walk-side]

Needs Pillow and NumPy. Uses camera metadata to project the three tables,
pendant and the top of the palm onto their respective pixels. A changing
view can hide an object behind a mullion, so the walk checks the group
over several samples instead of requiring a clear view in every frame.
"""
from pathlib import Path
import argparse
import json
import math
import numpy as np
from PIL import Image


class View:
    def __init__(self, path, meta):
        self.pos=np.asarray(meta['position'])
        self.pitch,self.yaw,_=meta['rotation_rad']
        self.width,self.height=meta['actual_size']
        self.scale=self.height/540.
        self.focal=.5*self.height/math.tan(.5*math.radians(meta['fov']))
        with Image.open(path) as image:
            if image.size!=(self.width,self.height):
                raise ValueError(f'Native resolution required for {path}')
            self.rgb=np.asarray(image.convert('RGB'),dtype=np.float32)
        self.light=self.rgb@np.array([.2126,.7152,.0722])

    def project(self,x,y,z):
        dx,dy,dz=np.array([-13.21701-.4637*x-.886*z,y,-6.29687-.886*x+.4637*z])-self.pos
        right=dx*math.cos(self.yaw)-dz*math.sin(self.yaw)
        forward=-dx*math.sin(self.yaw)-dz*math.cos(self.yaw)
        up=dy*math.cos(self.pitch)-forward*math.sin(self.pitch)
        depth=dy*math.sin(self.pitch)+forward*math.cos(self.pitch)
        if depth<=0:
            raise ValueError('Camera does not face the restaurant')
        return (round(.5*self.width+right*self.focal/depth),
                round(.5*self.height-up*self.focal/depth))

    def patch(self,point,width,height):
        x,y=self.project(*point)
        w,h=round(width*self.scale),round(height*self.scale)
        if not (w<x<self.width-w and h<y<self.height-h):
            raise ValueError('Expected object outside survey view')
        return self.rgb[y-h:y+h+1,x-w:x+w+1]


def settings(view):
    # Centre of the linen, on the face visible from Krakowska.
    # Rotate each sample around its own tabletop just as in the room.
    samples=[(2.18,9.46,-.113,.41),(1.661,5.732,.351,.516),(1.381,3.467,-.207,.41)]
    colours=[]
    for x,z,angle,radius in samples:
        panel=view.patch((x-radius*math.cos(angle),.774,z+radius*math.sin(angle)),4,4)
        colours.append(np.median(panel,axis=(0,1)))
    cream,jade,wine=colours
    # Red/green differences are relative to the neighbouring linen.
    # Reject a uniformly tinted room or a camera looking into a frame.
    rg=np.array([p[0]-p[1] for p in colours])
    valid=(cream[1]>75 and jade[1]>59 and wine[0]>67 and
           rg[0]-rg[1]>13 and rg[2]-rg[0]>16)
    return bool(valid),np.rint(colours).astype(int).tolist()


def cord(view):
    # Compare projections of the chain and the ceiling cup against
    # the nearby wall. The top and the length must both be visible.
    contrast=[]
    for y in np.linspace(2.481,3.665,29):
        x,t=view.project(2.173,y,5.529)
        s=max(1,round(view.scale))
        centre=view.light[t,x-2*s:x+2*s+1]
        sides=view.light[t,[x-7*s,x+7*s]]
        contrast.append(float(np.mean(sides)-centre.min()))
    cup=view.patch((2.173,3.752,5.529),17,4)
    cup_i=cup@[.2126,.7152,.0722]
    strength=float(np.median(cup_i)-np.percentile(cup_i,12))
    return sum(c>13 for c in contrast),strength


def lone_tip(view):
    # A narrow, isolated vertical stroke above the palm in view 29
    # indicates an edge-on leaf detached from the crown. Wide leaves
    # crossing the sample do not trigger this check.
    x,y=view.project(3.7,1.81,10.91)
    s=max(1,round(view.scale))
    roi=view.light[y-round(55*view.scale):y-round(17*view.scale),x-15*s:x+16*s]
    dark=roi<np.median(roi,axis=1,keepdims=True)-10
    longest=0
    for col in range(5*s,dark.shape[1]-5*s):
        hits=dark[:,col]&~dark[:,col-2*s]&~dark[:,col+2*s]
        bounds=np.flatnonzero(np.diff(np.r_[False,hits,False]))
        if len(bounds):longest=max(longest,int(np.max(bounds[1::2]-bounds[::2])))
    return longest/view.scale


def main():
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('static',type=Path)
    parser.add_argument('walk',type=Path,nargs='?')
    args=parser.parse_args()
    survey={}
    for line in (args.static/'views.jsonl').read_text().splitlines():
        v=json.loads(line)
        number=v['id'].split('-')[0]
        if number in ('29','47','48'):
            survey[number]=View(args.static/(v['id']+'.png'),v)
    checks=[]
    check,swatches=settings(survey['48'])
    checks.append((check,f'48 distinct linen colours {swatches}'))
    chain,cup=cord(survey['47'])
    checks.append((chain>=23 and cup>14,f'47 cord sample contrasts {chain}/29, ceiling cup {cup:.1f}'))
    tip=lone_tip(survey['29'])
    checks.append((tip<8.,f'29 isolated palm stroke {tip:.1f} pixels at 540p'))
    if args.walk:
        seen=[]
        for line in (args.walk/'motion.jsonl').read_text().splitlines():
            v=json.loads(line)
            if v.get('route')=='batorego' and v['tick'] in range(130,181,10):
                frame=View(args.walk/f"walk-{v['tick']:03}.png",v)
                valid,colours=settings(frame)
                print(v['tick'],colours)
                if valid:seen.append(v['tick'])
        checks.append((len(set(seen))>=2,f'Three table linens visible together during walk {seen}'))
    for ok,note in checks:print('PASS' if ok else 'FAIL',note)
    return int(any(not ok for ok,_ in checks))


if __name__=='__main__':
    raise SystemExit(main())

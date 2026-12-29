"""Select unobstructed inspection directions from the measured wall planes."""
import json,math
from footing_angles import inside
from post_clearance import terrain

# References to the original measured faces, before subdivision.
TARGETS=[
   [160,161],[184,181],[95],[189],[226,227],[720],[537],[523],[561],[609],[374],[494],[732],
   ['f224'],['f45'],[434],[72],[737],[172,174],
]

def clip(q0,q1,rings):
    v=q1-q0
    hit=1.
    for ring in rings:
        for a,b in zip(ring,ring[1:]+ring[:1]):
            u=(a-q0)/v
            s=(b-a)/v
            if abs(s.imag)<1e-8:continue
            ratio=-u.imag/s.imag
            if .0<=ratio<=1.:
                d=(u+s*ratio).real
                if .0<=d<hit:hit=d
    return hit

def cameras(root,source,control):
    height=terrain(root)
    rings={r[0]:[complex(*p) for p in r[1]]for r in json.loads((root/'v660'/'parcels.json').read_bytes())}
    original={key:json.loads((source/'v660'/(key+'.json')).read_bytes())for key in ('elevations','facets')}
    result={}
    for ids in TARGETS:
        group=[original['facets'][int(idx[1:])] if type(idx)==str else original['elevations'][idx] for idx in ids]
        code=group[0][0]
        if control and code not in control:continue
        output=[]
        for j,(u,tilt,eye,aim,fov) in enumerate(((.5,0.,.28,.47,66),(.38,-.44,.63,.69,69),(.64,.62,.34,.47,74),(.55,.12,.87,.8,57),(.49,-.13,1.44,.49,62))):
            k,x,z,x1,z1,nx,nz,grade,high,_=group[j%len(group)]
            assert code==k
            a,b=complex(x,z),complex(x1,z1)
            axis=(b-a)/abs(b-a)
            n=complex(nx,nz)
            target=a+u*(b-a)
            if inside(target+n*.127,rings[k]):n=-n
            start=target+n*.128
            nearby=[ring for ring in rings.values() if any(abs(q-target)<48 for q in ring)]
            goal=max(5.5,min(max(high-grade,abs(b-a)*.64)+1.2,21.))
            if j==3:goal=min(8.4,goal*.72)
            best,source_pos=-1,None
            for turn in [0.,-.25,.25,-.6,.6,-1.15,1.15]:
                ray=start+(n+axis*(tilt+turn))*goal
                limit=clip(start,ray,nearby)
                p=start+(ray-start)*max(.035,limit-(.59/abs(ray-start) if limit<1 else 0.))
                score=abs(p-target)*(1-.23*abs(turn)-.26*abs(tilt+turn))
                if score>best:best,source_pos=score,p
            p=source_pos
            grade=height(start.real,start.imag)
            eye_y=max(height(p.real,p.imag)+1.57,grade+eye*(high-grade))
            if j==4:eye_y=max(high+3.75,eye_y)
            output.append([round(x,4)for x in [p.real,eye_y,p.imag,start.real,grade+aim*(high-grade),start.imag,fov]])
        result[code]=output
    return result,rings

if __name__=='__main__':
    from evidence import src
    result,rings=cameras(src,src,None)
    for code,views in result.items():
        d=[round(math.hypot(x-x1,z-z1),2)for x,y,z,x1,y1,z1,fov in views]
        blocked=[[k for k,r in rings.items() if inside(complex(x,z),r)]for x,y,z,*_ in views]
        print(code,d,blocked if any(blocked) else '')

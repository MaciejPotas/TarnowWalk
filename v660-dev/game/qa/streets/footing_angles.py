"""Additional QA viewpoints near the foot of the slopes. World space, metres."""
import json,math
from post_clearance import terrain,segment

# Wall index, position along the edge, normal standoff, lateral offset,
# eye height, aim height above finished pavement and vertical field of view.
ANGLES={
'DC4C':[(10,.36,9.3,.04,1.58,2.4,68),(9,.65,6.,-2.,1.16,2.85,78),(11,.3,5.,1.,1.63,2.53,72),(10,.17,3.8,.18,.79,2.29,81),(12,.21,6.,1.4,1.66,2.23,74)],
'E162':[(3,.47,8.4,.15,1.63,3.47,66),(2,.75,9.24,2.1,1.31,3.12,66),(4,.32,9.,-3.,1.66,2.93,71),(3,.16,4.2,0.,.77,1.75,61),(10,.26,6.,-2.,1.59,2.07,67)],
'DC4D':[(8,.5,8.,0.,1.69,2.19,64),(8,.16,6.,1.,1.55,2.,64),(8,.8,4.9,-1.,1.31,1.94,58),(8,.53,4.,0.,.9,1.82,58),(8,.32,5.,-.93,1.62,1.88,61)],
'DD52':[(2,.53,3.54,.18,1.22,.92,64),(2,.18,3.,.78,.74,.85,63),(2,.79,3.11,-.95,1.04,.84,61),(2,.36,2.4,.15,.55,.49,71),(2,.22,2.37,1.8,.67,.67,65)],
'DC44':[(1,.52,3.4,.18,1.15,.84,61),(1,.19,2.8,-1.,.79,.93,61),(1,.83,3.1,-.77,1.08,.88,57),(1,.47,1.8,.13,.56,.52,72),(1,.15,2.4,1.7,.67,.67,65)],
'D6B0':[(1,.17,3.82,0.,1.62,1.29,67),(0,.5,1.3,0.,.59,.48,69),(1,.69,3.08,.74,.91,.63,62),(1,.13,2.13,-.04,.36,.37,61),(3,.42,4.12,-.9,1.25,1.02,68)],
'12D5':[(0,.48,6.8,-.4,1.65,1.63,63),(0,.24,4.,.7,1.32,1.32,60),(0,.73,3.3,-.89,.75,.66,63),(0,.537,2.8,0.,.54,.78,64),(0,.85,4.,1.2,1.62,1.2,70)]
}

def inside(p,ring):
    return sum((a.imag>p.imag)!=(b.imag>p.imag) and p.real<a.real+(p.imag-a.imag)*(b.real-a.real)/(b.imag-a.imag)
               for a,b in zip(ring,ring[1:]+ring[:1]))%2==1

def cameras(root):
    height=terrain(root)
    rings={r[0]:[complex(*p) for p in r[1]] for r in json.loads((root/'v660'/'parcels.json').read_bytes())}
    result={}
    for code,rows in ANGLES.items():
        ring=rings[code]
        result[code]=[]
        for edge,t,standoff,side,eye,aim,fov in rows:
            a,b=ring[edge-1],ring[edge]
            target=a+t*(b-a)
            u=(b-a)/abs(b-a)
            n=u*1j
            if inside(target+n*.02,ring):n=-n
            start=target+n*standoff+u*side
            next_to=target+n*.29
            p=[start.real,height(start.real,start.imag)+eye,start.imag,target.real,
                (-1.59 if code=='12D5' and .39<t<.52 else height(next_to.real,next_to.imag))+aim,target.imag,fov]
            result[code].append([round(v,5) for v in p])
    return result,rings

def stage(root):
    result,_=cameras(root)
    path=root/'v660'/'views.gd'
    text=path.read_text(encoding="utf-8")
    marker='   var ray=PhysicsRayQueryParameters3D.create(p+Vector3.UP*13.,p-Vector3.UP*24.,1)'
    done='   c.reset_physics_interpolation()'
    insert='''   var profile_cameras=%s
   var shot=profile_cameras[r[0]][j]
   var key="views/"+r[0]+"-"+["grade","lowLeft","lowRight","detailLow","controlLow"][j]
   c.global_position=Vector3(shot[0],shot[1],shot[2])
   c.look_at(Vector3(shot[3],shot[4],shot[5]))
   c.fov=shot[6]
''' % json.dumps(result)
    text=text[:text.index(marker)]+insert+text[text.index(done,text.index(marker)):]
    path.write_text(text,encoding="utf-8")
    return result

if __name__=='__main__':
    from evidence import src
    result,rings=cameras(src)
    for code,items in result.items():
        for i,p in enumerate(items):
            source=complex(p[0],p[2])
            target=complex(p[3],p[5])
            crossed={name for name,ring in rings.items() if any(abs(q-source)<35 for q in ring)
                     if any(inside(source+(target-source)*(k/25),ring) for k in range(25))}
            print(code,i,round(p[1],2),round(p[4],2),sorted(crossed))

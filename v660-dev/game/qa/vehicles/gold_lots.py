"""Goldhammera, northern frontage. Roof tracing and clearance check.
Source: Targeo over GUGiK orthophotography. Reference views correspond
to 5 and 10 on Goldhammera. Boundary and height estimates are approximate.
The adjoining surveyed GML lots are retained without duplicating them.
"""
from pathlib import Path
import math,json
from east_overlap import overlap

base=Path(__file__).parent
source='https://mapa.targeo.pl/goldhammera-eliasza-5--ul/tarnow-33-100/ulica'
aerial='https://k20.targeo.pl/i/cache/static/budyneksat/go/tarnow%2B33-100%2Cgoldhammera_eliasza%2C5.jpg'
# Weighted conformal registration on roof/map points.
refs=[(411,436,279.88,-249),(439,436,290.34,-246.76),(472,267,302.96,-315.99),(461,333,298.46,-290.12),
(312,184,238.18,-343.34),(347,225,254.73,-329.48),(347,161,256.26,-352.2),(441,288,289.43,-303.61),(452,235,293.41,-326.23)]
n=len(refs)
origin=sum(complex(a,b) for a,b,x,y in refs)/n
target=sum(complex(x,y) for a,b,x,y in refs)/n
factor=sum((complex(a,b)-origin).conjugate()*(complex(x,y)-target) for a,b,x,y in refs)/sum(abs(complex(a,b)-origin)**2 for a,b,x,y in refs)
def at(u,v):
 p=(complex(u,v)-origin)*factor+target
 return [round(p.real,3),round(p.imag,3)]

# Standalone footprint proposals for the generated inventory.
# Facing the OSM road, digitization is snapped to surveyed party walls,
# preserving at least 1.4 metres to the footway axes wherever possible.
lots=[]
def plot(n,r,levels,eave,rise,hue,style,addr=''):
 lots.append(['twGH%02d'%n,r,0,eave,round(eave+rise,2),levels,'PLAN',addr,[],hue,style,source])

# The red block and its perpendicular back wing around a
# court. GUGiK E09D and DC91 already contain its southern neighbours.
plot(1,[[293.125,-326.272], [296.362,-346.952], [282.194,-349.16], [279.75,-328.22]],
     3,12.58,4.41,'e5dac9','cornice')
plot(2,[[282.194,-349.16],[273.84,-349.9],[272.49,-340.09],[281.147,-341.093]],
     3,12.54,4.12,'e0d1b6','stone')
# East side, next to DABC. Western eaves adjusted toward the property
# side of the OSM pavement 926389941.
plot(3,[[308.91,-342.74],[302.96,-315.99],[303.32,-315.93],[314.83,-314.03],[316.92,-313.58],[322.91,-340.137]],
     3,11.31,3.8,'cea675','cornice')
plot(4,[[314.34,-368.827],[308.91,-342.74],[322.91,-340.137],[327.73,-365.796]],
     4,13.93,2.52,'ddc2ae','modern')
plot(5,[[319.496,-391.233],[314.34,-368.827],[327.73,-365.796],[331.357,-387.964]],
     4,13.04,3.11,'d4c197','stone')
# South side of the east-west avenue. Courtyard entrances and passages
# left clear on the orthophoto. The block at u=239..333, v=20..80
# has multiple roof planes, and a stepped southern wing.
plot(6,[[242.042,-405.61],[221.051,-409.049],[219.711,-393.262],[228.995,-392.615],[228.831,-384.263],[240.403,-383.106]],
     3,12.045,3.84,'d6b898','cornice')

def verify(root):
 parcels=json.loads((root/'v660/parcels.json').read_bytes())
 ways=json.loads((root/'v660/ways.json').read_bytes())
 def pts(r):return [complex(x,z) for x,z in r]
 def edges(v):return list(zip(v,v[1:]))
 def distance(c,e):
  a,b=e
  u=max(0,min(1,((b-a).conjugate()*(c-a)).real/max(1e-8,abs(b-a)**2)))
  return abs(a+(b-a)*u-c)
 for i,(name,ring,*_) in enumerate(lots):
  print(name,ring)
  p=pts(ring)
  for key,other,*_ in parcels+lots[:i]:
   if key.startswith("twGH") and not key<name:continue
   if not any(170<x<375 and -480<z<-224 for x,z in other):continue
   a=overlap(p,pts(other))
   if a>.0001:raise ValueError((name,key,a))
  for key,row in ways.items():
   if not any(180<x<370 and -490<z<-225 for x,z in row[2]):continue
   q=pts(row[2])
   v=min(min(distance(c,e) for c in p for e in edges(q)),min(distance(c,e) for c in q for e in edges(p+[p[0]])))
   if v<7:print(key,row[1],round(v,2))

if __name__=="__main__":
 import sys
 root=Path(sys.argv[1]) if len(sys.argv)>1 else base.parents[1]
 verify(root)
 Path(__file__).with_suffix('.json').write_text(json.dumps(lots,separators=(',',':')),encoding='utf-8')


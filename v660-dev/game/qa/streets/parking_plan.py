"""Targowa field check. Only the limits of the street-side parking zone
come from OSM. Individual parallel stalls are an in-game layout proposal.
"""
from pathlib import Path
import math,json,xml.etree.ElementTree as ET
from evidence import src
from post_clearance import segment

PARK='1009182540'
TRUNK='212696587'
SLOT=[142.25,-1.09,43.82,-2.164,5]
BAYS=[((133.48,37.895),(.82987215,.55795359),1.16,6.28,4),
      ((156.995,53.705),(.78548091,.61888589),1.12,6.05,3)]
def positions(root):
    data=ET.parse(src.parent/'ref/TarnowWalk/geodata/rynek/market-source.osm').getroot()
    nodes={n.get('id'):[float(n.get(k)) for k in ('lon','lat')] for n in data.findall('node')}
    def poly(way):
        w=data.find(f"way[@id='{way}']")
        return [nodes[n.get('ref')] for n in w.findall('nd')],{t.get('k'):t.get('v') for t in w.findall('tag')}
    points,_=poly(TRUNK)
    way=json.loads((root/'v660'/'ways.json').read_bytes())[TRUNK][2]
    def xy(p):return complex((p[0]-points[2][0])*71680,-(p[1]-points[2][1])*111226)
    orient=(complex(*way[3])-complex(*way[2]))/xy(points[3])
    def local(p):
        a=complex(*way[2])+xy(p)*orient
        return [a.real,a.imag]
    assert len(way)==len(points) and max(math.dist(local(a),b) for a,b in zip(points,way))<.015
    shape,tags=poly(PARK)
    assert tags['amenity']=='parking' and tags['parking']=='street_side'
    return [local(p) for p in shape]

def survey(root):
    ring=positions(root)
    assert ring[0]==ring[-1]
    def distance(xz):
        x,z=xz
        count=0
        for a,b in zip(ring,ring[1:]):
            if (a[1]>z)!=(b[1]>z) and x<(b[0]-a[0])*(z-a[1])/(b[1]-a[1])+a[0]:count+=1
        assert count%2==1,(x,z,'outside parking area')
        return min(segment(a,b,xz)[0] for a,b in zip(ring,ring[1:]))
    corners=[]
    x,_,z,yaw,_=SLOT
    c,s=math.cos(yaw),math.sin(yaw)
    for i in [-.96,.96]:
        for j in [-2.355,2.355]:corners.append([x+c*i+s*j,z-s*i+c*j])
    min_car=min(distance(p) for p in corners)
    bays=[]
    for (x,z),(dx,dz),offset,pitch,n in BAYS:
        for i in range(n):
            pts=[[x+dx*t-dz*side,z+dz*t+dx*side] for side in (-1.10,1.30)
                 for t in (offset+pitch*i,offset+pitch*(i+1))]
            gap=min(distance(p) for p in pts)
            bays.append(dict(corners=pts,min_boundary_gap=gap))
    return dict(parking=PARK,street=TRUNK,osm_polygon=ring,proposed_stalls=bays,
                min_boundary_gap=min(s['min_boundary_gap'] for s in bays),vehicle_corners=corners,
                min_car_boundary_gap=min_car,position=SLOT)

# The district already contains the paved pedestrian material, with a threshold
# on the shop side. Add a worn marking in the original shader, before snow.
def paint(text):
    marker=' base=mix(base,blocks*.526,gutter*.89);'
    assert text.count(marker)==1 and 'OSM 1009182540' not in text
    code="""
 // Targowa. OSM 1009182540 defines the two spans of street-side parking.
 // The seven parallel spaces are an estimate within the surveyed outline.
 if(p.x>132.0 && p.x<174.0 && p.y>36.0 && p.y<69.0){
  float parking_line=0.0;
  for(int section=0;section<2;section++){
   vec2 axis_p=section==0?vec2(.82987215,.55795359):vec2(.78548091,.61888589);
   vec2 start_p=section==0?vec2(133.48,37.895):vec2(156.995,53.705);
   float pitch_p=section==0?6.28:6.05;
   float count_p=section==0?4.0:3.0;
   float u=dot(p-start_p,axis_p)-(section==0?1.16:1.12);
   float v=dot(p-start_p,vec2(-axis_p.y,axis_p.x))-.10;
   float stroke_p=strip(abs(v)-1.138,.056,pix);
   float cap_p=strip(abs(u-.5*pitch_p*count_p)-.5*pitch_p*count_p,.056,pix);
   float split_p=strip((fract(u/pitch_p+.5)-.5)*pitch_p,.056,pix);
   float arm_p=smoothstep(.48-pix,.48+pix,abs(v));
   float span_p=strip(u-.5*pitch_p*count_p,.5*pitch_p*count_p+.056,pix);
   float cross_p=max(cap_p,split_p*arm_p)*strip(v,1.194,pix);
   parking_line=max(parking_line,span_p*max(stroke_p,cross_p));
  }
  base=mix(base,vec3(.813,.784,.708)*(.85+.23*grain.a),parking_line*wear);
  paint=max(paint,parking_line);
 }
"""
    return text.replace(marker,marker+code)

if __name__=='__main__':print(json.dumps(survey(src),indent=2))

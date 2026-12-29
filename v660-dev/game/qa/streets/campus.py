"""Additional western OSM lines near the school, beyond the original selection."""
from pathlib import Path
import math,xml.etree.ElementTree as ET,hashlib
from functools import lru_cache

ROADS=('1524548541','190237326','1443037299')
FOOT=('999267226','999267227','999267228','999267235')
STAIR=['SP 3','steps',[[-124.806,-139.759],[-118.472,-139.611]],'paving_stones']

def project(n):
    x=(float(n.attrib['lon'])-20.985)*71648.9
    y=(float(n.attrib['lat'])-50.0118)*111175
    return [round(.9992*x-.02653*y,3),round(-.9992*y-.02653*x,3)]

@lru_cache(maxsize=1)
def source():
    gis=Path(__file__).resolve().parents[3]/'ref'/'TarnowWalk'/'geodata'
    axes={}; metadata={}
    for name in ['district.osm','east.osm']:
        raw=(gis/name).read_bytes()
        doc=ET.fromstring(raw)
        nodes={e.attrib['id']:project(e) for e in doc.findall('node')}
        tagged={}
        for w in doc.findall('way'):
            key=w.attrib['id']
            if key not in ROADS+FOOT:continue
            shape=[nodes[n.attrib['ref']] for n in w.findall('nd')]
            tags={n.attrib['k']:n.attrib['v'] for n in w.findall('tag')}
            axis=[tags.get('name',''),tags['highway'],shape,tags.get('surface','')]
            if key in axes and axes[key]!=axis:raise ValueError('OSM extracts differ on '+key)
            axes[key]=axis
            tagged[key]=tags
        metadata[name]={'sha256':hashlib.sha256(raw).hexdigest(),'lines':tagged}
    if set(axes)!=set(ROADS+FOOT):raise ValueError('Incomplete OSM data')
    return axes,metadata

def network(ways,stair):
    axes,_=source()
    for key,line in axes.items():
        if key in ways and ways[key]!=line:raise ValueError('Base geometry changed on '+key)
        ways[key]=line
    if stair:ways['SchoolSteps']=STAIR
    return ways

if __name__=='__main__':
    import json
    src=Path(__file__).resolve().parents[2]
    ways=network(json.loads((src/'v660'/'ways.json').read_bytes()),True)
    print(len(ways),sorted(source()[0]))
"""Mark a verified service drop-off at a school wall or entry onto a footbridge."""
import hashlib,math,xml.etree.ElementTree as ET
from functools import lru_cache
from pathlib import Path
from evidence import src

@lru_cache(maxsize=1)
def school():
    source=src.parent/'ref'/'TarnowWalk'/'geodata'/'east.osm'
    extract=not source.is_file()
    if extract:source=Path(__file__).with_name('school_node.osm')
    if not source.is_file():return {}
    raw=source.read_bytes()
    if extract:
        raw=raw.replace(b'\r\n',b'\n')
        if hashlib.sha256(raw).hexdigest()!='93fad26ee4cdf78dc02447031d5cba7ace6e876a628572e982ce3c23834521a2':return {}
    root=ET.fromstring(raw)
    node='9512080355'
    users={way.get('id'):way for way in root.iter('way') if any(nd.get('ref')==node for nd in way.iter('nd'))}
    if set(users)!={'1032365469','221183089'}:return {}
    road=users['1032365469']
    wall=users['221183089']
    if road.findall('nd')[-1].get('ref')!=node or wall.find("tag[@k='building'][@v='school']") is None:return {}
    if road.find("tag[@k='highway'][@v='service']") is None or road.find("tag[@k='tunnel']") is not None:return {}
    point=root.find(f"node[@id='{node}']")
    if point is None or point.get('lat')!='50.0102382' or point.get('lon')!='20.9851633':return {}
    return {'way':road.get('id'),'wall_way':wall.get('id'),'node':node,'owner':'Lot_0F7E',
            'map_position':[16.297,173.184],'source_sha256':root.get('source_sha256') if extract else hashlib.sha256(raw).hexdigest()}

def stop_for(key,line,mode,reverse):
    if mode!='car':return {}
    if key=='P3' and math.dist(line[-1],[446.24,160.8])<.001:
        return {'way':'P3','owner':'Kladka','map_position':[446.24,160.8],
                'bridge':'P8','departure':bool(reverse)}
    if key!='1032365469':return {}
    info=school()
    if not info or math.dist(line[-1],info['map_position'])>.001:return {}
    return {**info,'departure':bool(reverse)}
